/// CREATING A SHOP, AND DECIDING WHO WORKS THERE
///
/// This is the only file that writes outside a single shop's document, because
/// creating one and inviting somebody to one are the two things that cannot be
/// done from inside it.
///
/// **A shop is created in one batch.** The shop document, the owner's
/// membership and the owner's user pointer are written together. Separately,
/// a failure halfway leaves a shop nobody is a member of — invisible to its
/// own creator and impossible to fix from the app.
///
/// **An invite is written twice, on purpose.** The shop keeps its own copy so
/// the owner can see who is outstanding; a pointer at `invites/{email}` is
/// what the invited person can actually find, because on their first sign-in
/// they know their email and nothing else. See `firestore_paths.dart`.
library;

import 'firestore_errors.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/attendance/salary.dart';
import '../domain/shops/membership.dart';
import '../domain/shops/shop.dart';
import 'firestore_paths.dart';
import 'offline_write.dart' show NeedsInternet, ShopOnline;
import '../domain/settings/shop_settings.dart' show ShopSettings;

class ShopResult {
  const ShopResult.ok(this.shop) : error = null, refusal = null;

  const ShopResult.failed(this.error) : shop = null, refusal = null;

  ShopResult.refused(MembershipRefusal this.refusal)
    : shop = null,
      error = null;

  final Shop? shop;
  final String? error;
  final MembershipRefusal? refusal;

  bool get ok => shop != null;
  String? get message =>
      error ?? (refusal == null ? null : kMembershipMessages[refusal]);
}

class MemberResult {
  const MemberResult.ok() : refusal = null, error = null;
  MemberResult.refused(MembershipRefusal this.refusal) : error = null;
  const MemberResult.failed(this.error) : refusal = null;

  final MembershipRefusal? refusal;
  final String? error;

  bool get ok => refusal == null && error == null;
  String? get message =>
      error ?? (refusal == null ? null : kMembershipMessages[refusal]);
}

abstract class ShopRepository extends ChangeNotifier {
  /// Create a shop and make [ownerUid] its admin. [language] (a code,
  /// `ta`) is filed in the new shop's settings before this returns, so the
  /// first screen of the shop is already in it.
  Future<ShopResult> createShop({
    required Shop shop,
    required String ownerUid,
    required String ownerEmail,
    String ownerName,
    String language,
  });

  Future<Shop?> load(String shopId);

  Future<ShopResult> updateShop(Shop shop);

  /// Everyone who works at this shop.
  Stream<List<ShopMember>> watchMembers(String shopId);

  /// Invites sent but not yet claimed.
  Stream<List<ShopInvite>> watchInvites(String shopId);

  /// People who have left (owner only): their month and pay can still be
  /// opened. Empty where it is not kept.
  Stream<List<FormerMember>> watchFormerMembers(String shopId) =>
      Stream.value(const <FormerMember>[]);

  /// Invites [email]. [pay], when given, is the pay and hours the person
  /// will have from the day they join (see "Pay set on an invite" in
  /// salary.dart): saved together with the invite, or neither is.
  Future<MemberResult> invite({
    required String shopId,
    required String shopName,
    required String email,
    required ShopRole role,
    required ShopMember? actor,
    required List<ShopMember> existing,
    PayRate? pay,
    bool? canManage,
  });

  Future<MemberResult> withdrawInvite({
    required String shopId,
    required String email,
    required ShopMember? actor,
    bool? canManage,
  });

  Future<MemberResult> setRole({
    required String shopId,
    required ShopMember target,
    required ShopRole role,
    required ShopMember? actor,
    required List<ShopMember> allMembers,
    bool? canManage,
  });

  Future<MemberResult> removeMember({
    required String shopId,
    required ShopMember target,
    required ShopMember? actor,
    required List<ShopMember> allMembers,
    bool? canManage,
  });
}

class FirestoreShopStore extends ChangeNotifier implements ShopRepository {
  FirestoreShopStore({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  ShopScope _scope(String shopId) => ShopScope(shopId: shopId, firestore: _db);

  @override
  Future<ShopResult> createShop({
    required Shop shop,
    required String ownerUid,
    required String ownerEmail,
    String ownerName = '',
    String language = '',
  }) async {
    final validation = validateShop(shop);
    if (!validation.isValid) {
      return ShopResult.failed(validation.errors.values.first);
    }

    // A readable id with a short unique suffix. Readable because it turns up
    // in support conversations and in the console.
    final suffix = _db.collection(kShopsCollection).doc().id.substring(0, 5);
    final shopId = shopIdFrom(shop.name, suffix: suffix.toLowerCase());
    final scope = _scope(shopId);
    final now = DateTime.now();

    final stored = Shop(
      id: shopId,
      name: shop.name.trim(),
      ownerUid: ownerUid,
      phone: shop.phone,
      address: shop.address,
      gstin: shop.gstin,
      createdAt: now,
      updatedAt: now,
    );

    // A login whose profile already points at a shop it belongs to must not
    // make a second one: asked of the SERVER (not the cache), and a server
    // that cannot be reached means "not created", never "go ahead" (fix
    // prompt 113, A2). A stale pointer (the person was removed) is allowed.
    try {
      final profile = await userDoc(
        _db,
        ownerUid,
      ).get(const GetOptions(source: Source.server));
      final existing = (profile.data()?['shopId'] ?? '').toString();
      if (existing.isNotEmpty) {
        final member = await _scope(existing).members
            .doc(ownerUid)
            .get(const GetOptions(source: Source.server));
        if (member.exists) {
          return ShopResult.failed(
            'You already have a shop. Sign out and sign in again to open it.',
          );
        }
      }
    } catch (_) {
      return ShopResult.failed(
        'Cannot reach the server, so the shop was not created. '
        'Try again when the connection is back.',
      );
    }

    try {
      // One batch. Half of this would be a shop its own creator cannot see.
      final batch = _db.batch();
      batch.set(scope.shop, stored.toMap());
      batch.set(
        scope.members.doc(ownerUid),
        ShopMember(
          uid: ownerUid,
          role: ShopRole.admin,
          email: normalizeEmail(ownerEmail),
          name: ownerName.trim(),
          // Protected from here on: the shop cannot be left without an admin.
          isOwner: true,
          addedAt: now,
        ).toMap(),
      );
      batch.set(userDoc(_db, ownerUid), {
        'shopId': shopId,
        'email': normalizeEmail(ownerEmail),
        'joinedAt': now.toIso8601String(),
      });
      await batch.commit();
    } catch (e) {
      return ShopResult.failed('Could not create the shop. ${plainError(e)}');
    }
    // The language picked on the form, with the starting lists — what the
    // settings page would file for a new shop anyway. After the batch, not
    // in it: the rules ask whether the writer is the shop's admin, and
    // inside the batch the member record is not there yet. (It used to be
    // saved from the form into the stand-in settings that exist before a
    // shop does, and was thrown away with them: the app came back in
    // English.) A failure here leaves a shop that works, in English.
    if (language.trim().isNotEmpty) {
      try {
        await localWrite(
          scope.settings.set(
            ShopSettings.initial().copyWith(language: language.trim()).toMap(),
          ),
        );
      } catch (_) {}
    }
    return ShopResult.ok(stored);
  }

  @override
  Future<Shop?> load(String shopId) async {
    final doc = await _scope(shopId).shop.get();
    return doc.exists ? Shop.fromMap(shopId, doc.data()!) : null;
  }

  @override
  Future<ShopResult> updateShop(Shop shop) async {
    final validation = validateShop(shop);
    if (!validation.isValid) {
      return ShopResult.failed(validation.errors.values.first);
    }
    try {
      final updated = shop.copyWith(updatedAt: DateTime.now());
      // Merged, so the owner and createdAt written at creation survive an
      // edit that does not mention them.
      await _sent(
        () => _scope(
          shop.id,
        ).shop.set(updated.toMap(), SetOptions(merge: true)),
      );
      return ShopResult.ok(updated);
    } catch (e) {
      return ShopResult.failed('Could not save the shop. ${plainError(e)}');
    }
  }

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) => _scope(shopId).members
      .snapshots()
      .map(
        (s) => [
          for (final doc in s.docs) ShopMember.fromMap(doc.id, doc.data()),
        ],
      );

  @override
  Stream<List<FormerMember>> watchFormerMembers(String shopId) => _scope(shopId)
      .formerMembers
      .snapshots()
      .map(
        (s) => [
          for (final doc in s.docs) FormerMember.fromMap(doc.id, doc.data()),
        ],
      );

  @override
  Stream<List<ShopInvite>> watchInvites(String shopId) => _scope(shopId).invites
      .snapshots()
      .map(
        (s) => [
          for (final doc in s.docs) ShopInvite.fromMap(doc.id, doc.data()),
        ],
      );

  @override
  Future<MemberResult> invite({
    required String shopId,
    required String shopName,
    required String email,
    required ShopRole role,
    required ShopMember? actor,
    required List<ShopMember> existing,
    PayRate? pay,
    bool? canManage,
  }) async {
    final block = inviteBlockFor(
      actor: actor,
      email: email,
      existing: existing,
      canManage: canManage,
      role: role,
    );
    if (block != null) return MemberResult.refused(block);

    final key = normalizeEmail(email);
    final waitingPay = _scope(shopId).payRates.doc(invitePayId(key));
    final invite = ShopInvite(
      email: key,
      role: role,
      shopId: shopId,
      shopName: shopName,
      invitedBy: actor?.uid ?? '',
      invitedAt: DateTime.now(),
    );

    try {
      // Both copies, in one batch — see the library note on why there are two.
      // The pay goes in the same batch: an invite saved without the pay the
      // owner typed would look done and pay nothing.
      final batch = _db.batch();
      batch.set(_scope(shopId).invite(key), invite.toMap());
      batch.set(pendingInvite(_db, key), invite.toMap());
      if (pay != null) {
        batch.set(waitingPay, pay.copyFor(invitePayId(key)).toMap());
      }
      await _sent(batch.commit);
    } catch (e) {
      return MemberResult.failed('Could not send the invite. ${plainError(e)}');
    }
    // The same address invited again without pay: pay left from the first
    // invite must not be handed to them. Not in the batch, because a shop
    // with attendance switched off may not touch pay at all (firestore.rules)
    // and that must not stop the invite.
    if (pay == null) await _quietly(waitingPay.delete());
    return const MemberResult.ok();
  }

  /// Who may work in the shop, and its own details, are changed only when the
  /// server has it: "removed" must never be said of somebody who still gets
  /// in. Without internet it says so at once instead of waiting for ever
  /// (B-21).
  static Future<void> _sent(Future<void> Function() write) async {
    if (ShopOnline.isOffline) throw const NeedsInternet(kErrNoInternet);
    await write().timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw const NeedsInternet(kErrNoInternet),
    );
  }

  /// A write whose failure changes nothing for the person: tried, and
  /// forgotten if refused or slow.
  static Future<void> _quietly(Future<void> write) async {
    try {
      await write.timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  @override
  Future<MemberResult> withdrawInvite({
    required String shopId,
    required String email,
    required ShopMember? actor,
    bool? canManage,
  }) async {
    if (actor == null || !(canManage ?? actor.isAdmin)) {
      return MemberResult.refused(MembershipRefusal.adminOnly);
    }
    final key = normalizeEmail(email);
    try {
      final batch = _db.batch();
      batch.delete(_scope(shopId).invite(key));
      // The pointer especially: left behind, it would still let that address
      // join after the owner thought they had withdrawn it.
      batch.delete(pendingInvite(_db, key));
      await _sent(batch.commit);
    } catch (e) {
      return MemberResult.failed(
        'Could not withdraw the invite. ${plainError(e)}',
      );
    }
    // And the pay set on it, so a later invite to the same address does not
    // inherit it (outside the batch for the reason given in [invite]).
    await _quietly(_scope(shopId).payRates.doc(invitePayId(key)).delete());
    return const MemberResult.ok();
  }

  @override
  Future<MemberResult> setRole({
    required String shopId,
    required ShopMember target,
    required ShopRole role,
    required ShopMember? actor,
    required List<ShopMember> allMembers,
    bool? canManage,
  }) async {
    final block = roleChangeBlockFor(
      actor: actor,
      target: target,
      role: role,
      allMembers: allMembers,
      canManage: canManage,
    );
    if (block != null) return MemberResult.refused(block);
    try {
      await _sent(
        () => _scope(
          shopId,
        ).members.doc(target.uid).update({'role': role.name}),
      );
      return const MemberResult.ok();
    } catch (e) {
      return MemberResult.failed('Could not change the role. ${plainError(e)}');
    }
  }

  @override
  Future<MemberResult> removeMember({
    required String shopId,
    required ShopMember target,
    required ShopMember? actor,
    required List<ShopMember> allMembers,
    bool? canManage,
  }) async {
    final block = removeBlockFor(
      actor: actor,
      target: target,
      allMembers: allMembers,
      canManage: canManage,
    );
    if (block != null) return MemberResult.refused(block);
    try {
      final batch = _db.batch();
      // Kept first, so the owner can still open their month and pay them.
      batch.set(
        _scope(shopId).formerMembers.doc(target.uid),
        FormerMember.recordOf(target, DateTime.now()),
      );
      batch.delete(_scope(shopId).members.doc(target.uid));
      // Their pointer goes too, or their next sign-in sends them back into a
      // shop they have been removed from.
      batch.delete(userDoc(_db, target.uid));
      await _sent(batch.commit);
      return const MemberResult.ok();
    } catch (e) {
      return MemberResult.failed('Could not remove them. ${plainError(e)}');
    }
  }
}
