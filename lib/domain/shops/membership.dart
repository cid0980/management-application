/// WHO WORKS AT A SHOP, AND WHAT THEY MAY DO
///
/// The app's two roles — admin and staff — were always per shop; they just had
/// nowhere to live while there was only one shop. A member record is what
/// makes them real: it says this uid works at this shop, with this role.
///
/// **The owner cannot be removed or demoted.** A shop whose last admin has
/// been taken off it is a shop nobody can administer, and the only fix is
/// somebody with database access. Every other member can be removed.
///
/// **An invite is keyed by email, not by uid**, because the person being
/// invited has not signed up yet — there is no uid to key on. The invite is
/// claimed on their first sign-in, which is the moment a uid first exists.
library;

import 'account_photo.dart';
import '../common/email.dart';
import '../common/dates.dart';

/// The role inside one shop. Admin and staff are the two the app has always
/// had; technician was added with the role switches (owner, 2026-12-28).
/// What each role may do is in permissions.dart.
enum ShopRole { admin, staff, technician }

const Map<ShopRole, String> kShopRoleLabels = {
  ShopRole.admin: 'Owner / admin',
  ShopRole.staff: 'Staff',
  ShopRole.technician: 'Technician',
};

/// Read a stored role.
///
/// Anything unrecognised reads as **staff**, which is the reading that grants
/// least. A corrupt or future role value must never quietly hand somebody
/// admin over a shop's takings.
ShopRole roleFrom(Object? raw) => switch (raw?.toString()) {
  'admin' => ShopRole.admin,
  'technician' => ShopRole.technician,
  _ => ShopRole.staff,
};

/// Someone who has left the shop (removed, or deleted their own account).
/// Only what the owner needs to open their month again and settle their pay.
class FormerMember {
  const FormerMember({
    required this.uid,
    this.name = '',
    this.email = '',
    this.leftAt,
    this.joinedAt,
  });

  final String uid;
  final String name;
  final String email;
  final DateTime? leftAt;
  final DateTime? joinedAt;

  /// Never blank, like [ShopMember.label]. Empty when nothing is known
  /// about them (a person removed before this was kept): the page says so.
  String get label => name.trim().isNotEmpty
      ? name.trim()
      : (email.isNotEmpty ? email.split('@').first : '');

  static FormerMember fromMap(String uid, Map<String, Object?> map) =>
      FormerMember(
        uid: uid,
        name: (map['name'] ?? '').toString().trim(),
        email: (map['email'] ?? '').toString().trim().toLowerCase(),
        leftAt: normalizeDate(map['leftAt']),
        joinedAt: normalizeDate(map['joinedAt']),
      );

  /// What is written when [member] leaves.
  static Map<String, Object?> recordOf(ShopMember member, DateTime now) => {
    'name': member.name,
    'email': member.email,
    'role': member.role.name,
    'leftAt': now.toIso8601String(),
    'joinedAt': member.addedAt?.toIso8601String(),
  };
}

class ShopMember {
  const ShopMember({
    required this.uid,
    required this.role,
    this.email = '',
    this.name = '',
    this.isOwner = false,
    this.addedAt,
    this.photo = '',
  });

  final String uid;
  final ShopRole role;
  final String email;
  final String name;

  /// Their Google picture ([accountPhoto]); empty when there is none.
  final String photo;

  /// Created the shop. Protected — see the library note.
  final bool isOwner;

  final DateTime? addedAt;

  bool get isAdmin => role == ShopRole.admin;

  /// What to show in a members list. Never blank: somebody who signed up and
  /// has not set a name still has an email.
  /// An email is shown as the part before the @ ("asencid07"), so it never
  /// breaks across two lines on a card (report #18).
  String get label => name.trim().isNotEmpty
      ? name.trim()
      : (email.isNotEmpty ? email.split('@').first : uid);

  static ShopMember fromMap(String uid, Map<String, Object?> map) => ShopMember(
    uid: uid,
    role: roleFrom(map['role']),
    email: (map['email'] ?? '').toString().trim().toLowerCase(),
    name: (map['name'] ?? '').toString().trim(),
    isOwner: map['isOwner'] == true,
    addedAt: normalizeDate(map['addedAt']),
    photo: accountPhoto(map['photoUrl']),
  );

  Map<String, Object?> toMap() => {
    'role': role.name,
    'email': email,
    'name': name,
    'isOwner': isOwner,
    if (photo.isNotEmpty) 'photoUrl': photo,
    'addedAt': addedAt?.toIso8601String(),
  };
}

/// A staff member invited by email who has not signed up yet.
class ShopInvite {
  const ShopInvite({
    required this.email,
    required this.role,
    this.shopId = '',
    this.shopName = '',
    this.invitedBy = '',
    this.invitedAt,
  });

  final String email;
  final ShopRole role;

  /// Carried on the invite so a signing-in user can find their shop from the
  /// invite alone, without being allowed to read the whole shops collection.
  final String shopId;
  final String shopName;

  final String invitedBy;
  final DateTime? invitedAt;

  static ShopInvite fromMap(String email, Map<String, Object?> map) =>
      ShopInvite(
        email: email,
        role: roleFrom(map['role']),
        shopId: (map['shopId'] ?? '').toString(),
        shopName: (map['shopName'] ?? '').toString(),
        invitedBy: (map['invitedBy'] ?? '').toString(),
        invitedAt: normalizeDate(map['invitedAt']),
      );

  Map<String, Object?> toMap() => {
    'role': role.name,
    'shopId': shopId,
    'shopName': shopName,
    'invitedBy': invitedBy,
    'invitedAt': invitedAt?.toIso8601String(),
  };
}

/// Why a membership change was refused.
enum MembershipRefusal {
  /// Only an admin hands out or changes access.
  adminOnly,

  /// The owner is protected. A shop with no admin cannot be administered.
  cannotChangeOwner,

  /// Removing yourself as the last admin leaves the same problem.
  lastAdmin,

  /// Not an email address.
  notAnEmail,

  /// That person is already in this shop.
  alreadyMember,
}

const Map<MembershipRefusal, String> kMembershipMessages = {
  MembershipRefusal.adminOnly: 'Only an admin can change who works here',
  MembershipRefusal.cannotChangeOwner:
      "The shop's owner cannot be removed or changed to staff",
  MembershipRefusal.lastAdmin:
      'That would leave the shop with no admin — make somebody else an admin '
      'first',
  MembershipRefusal.notAnEmail: 'That is not an email address',
  MembershipRefusal.alreadyMember: 'That person already works here',
};

/// Whether [actor] may invite somebody at [email].
///
/// [canManage] is the actor's "Add or remove people" switch; left out, it is
/// whether they are an admin (as before the switches). [role] is the role
/// being given: only the owner or an admin makes somebody an admin.
MembershipRefusal? inviteBlockFor({
  required ShopMember? actor,
  required String email,
  required Iterable<ShopMember> existing,
  bool? canManage,
  ShopRole role = ShopRole.staff,
}) {
  if (actor == null || !(canManage ?? actor.isAdmin)) {
    return MembershipRefusal.adminOnly;
  }
  if (role == ShopRole.admin && !actor.isAdmin && !actor.isOwner) {
    return MembershipRefusal.adminOnly;
  }
  if (!looksLikeEmail(email)) return MembershipRefusal.notAnEmail;
  final key = email.trim().toLowerCase();
  if (existing.any((m) => m.email == key)) {
    return MembershipRefusal.alreadyMember;
  }
  return null;
}

/// Whether [actor] may remove [target] from the shop.
MembershipRefusal? removeBlockFor({
  required ShopMember? actor,
  required ShopMember target,
  required Iterable<ShopMember> allMembers,
  bool? canManage,
}) {
  if (actor == null || !(canManage ?? actor.isAdmin)) {
    return MembershipRefusal.adminOnly;
  }
  if (target.isOwner) return MembershipRefusal.cannotChangeOwner;
  // Somebody who is not an admin cannot take an admin off the shop.
  if (target.isAdmin && !actor.isAdmin && !actor.isOwner) {
    return MembershipRefusal.adminOnly;
  }
  if (target.isAdmin && _adminCount(allMembers) <= 1) {
    return MembershipRefusal.lastAdmin;
  }
  return null;
}

/// Whether [me] may leave the shop by deleting their own account.
///
/// Google Play requires that anybody who can sign up can delete their account
/// from inside the app. The one thing that must not happen on the way out is
/// a shop left with staff and no admin — nobody could invite, change roles or
/// read the reports again. So the last admin of a shop that still has other
/// people in it is asked to make somebody else an admin first. The last person
/// of all may leave: there is nobody left to strand.
MembershipRefusal? leaveBlockFor({
  required ShopMember me,
  required Iterable<ShopMember> allMembers,
}) {
  final others = allMembers.where((m) => m.uid != me.uid);
  if (me.isAdmin && others.isNotEmpty && !others.any((m) => m.isAdmin)) {
    return MembershipRefusal.lastAdmin;
  }
  return null;
}

/// Who takes the shop over when its owner [me] leaves: another admin, the
/// longest-standing first. Null when there is none (leaveBlockFor then
/// refuses, or [me] is the last person of all).
ShopMember? nextOwnerFor(ShopMember me, Iterable<ShopMember> allMembers) {
  final admins = allMembers.where((m) => m.uid != me.uid && m.isAdmin).toList()
    ..sort(
      (a, b) =>
          (a.addedAt ?? DateTime(2100)).compareTo(b.addedAt ?? DateTime(2100)),
    );
  return admins.isEmpty ? null : admins.first;
}

/// Whether [actor] may change [target]'s role to [role].
MembershipRefusal? roleChangeBlockFor({
  required ShopMember? actor,
  required ShopMember target,
  required ShopRole role,
  required Iterable<ShopMember> allMembers,
  bool? canManage,
}) {
  if (actor == null || !(canManage ?? actor.isAdmin)) {
    return MembershipRefusal.adminOnly;
  }
  if (target.isOwner) return MembershipRefusal.cannotChangeOwner;
  // Only the owner or an admin makes or unmakes an admin, so a switch can
  // never let somebody give themselves or anyone else more than they have.
  final actorIsAdmin = actor.isAdmin || actor.isOwner;
  if ((role == ShopRole.admin || target.isAdmin) && !actorIsAdmin) {
    return MembershipRefusal.adminOnly;
  }
  // Demoting the only remaining admin is the same problem as removing them.
  if (target.isAdmin &&
      role != ShopRole.admin &&
      _adminCount(allMembers) <= 1) {
    return MembershipRefusal.lastAdmin;
  }
  return null;
}

int _adminCount(Iterable<ShopMember> members) =>
    members.where((m) => m.isAdmin).length;

/// Whether this could be an email — the app's one rule (common/email.dart),
/// the same as a customer's email.
bool looksLikeEmail(String? value) => isEmailAddress(value);
