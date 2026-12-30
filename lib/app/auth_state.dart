import '../domain/common/initials.dart';
import '../domain/service/repair_history.dart';
import '../data/google_in_app.dart';
import '../data/firestore_errors.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/firestore_paths.dart';
import '../ui/widgets/shop_ui.dart' show SearchMemory;
import '../domain/attendance/salary.dart' show invitePayId;
import '../domain/shops/account_photo.dart';
import '../domain/shops/membership.dart';
import '../domain/shops/permissions.dart';

/// WHO IS SIGNED IN, AND WHICH SHOP THEY ARE IN
///
/// The app is sold to many mobile shops, so "signed in" is only half the
/// question. A person with an account but no shop can see nothing: every
/// collection in this app lives under one shop, and until we know which, there
/// is nothing to show them. That is why [shopId] sits beside [signedIn] here
/// rather than somewhere deeper — the router needs both to decide where
/// somebody lands.
///
/// **Resolving the shop is part of loading.** The router must not bounce
/// somebody to "create a shop" in the half-second between Firebase restoring
/// their session and Firestore saying which shop they belong to. [loading]
/// stays true across both.
///
/// **An invite is claimed on sign-in.** A shop owner invites staff by email
/// before that person has an account, so there is no uid to grant anything to.
/// The invite waits under the shop, keyed by email; the first time that person
/// signs in, [_resolveShop] finds it and writes their membership. That is the
/// only moment a uid and the invited email both exist.
///
/// This class keeps a **local mode** for tests and for a device that cannot
/// reach Firebase: constructed without a [FirebaseAuth], [signInLocally] works
/// exactly as it did before there was a backend, so every role rule can still
/// be walked offline.
enum Role { admin, staff, technician }

/// The app's role for a stored shop role.
Role roleOfShop(ShopRole r) => switch (r) {
  ShopRole.admin => Role.admin,
  ShopRole.staff => Role.staff,
  ShopRole.technician => Role.technician,
};

class ShopUser {
  const ShopUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.isOwner = false,
    this.photo = '',
  });

  /// Their Google picture; empty for somebody who signs in with a password.
  final String photo;

  final String uid;
  final String email;
  final String name;
  final Role role;

  /// Created the shop (or took it over). Can do everything; the role
  /// switches never apply to the owner (permissions.dart).
  final bool isOwner;

  bool get isAdmin => role == Role.admin;

  ShopRole get shopRole => switch (role) {
    Role.admin => ShopRole.admin,
    Role.staff => ShopRole.staff,
    Role.technician => ShopRole.technician,
  };

  /// For the avatar. Two letters at most, and never empty — a user whose
  /// profile has no name still has an email.
  /// The name, or the part of the email before the @ when no name was given.
  String get label =>
      name.trim().isNotEmpty ? name.trim() : email.split('@').first;

  String get initials {
    return initialsOf(name.trim().isNotEmpty ? name : email.split('@').first);
  }
}

/// Why a sign-in or sign-up was refused, in the shop's words rather than
/// Firebase's.
///
/// Anything not in this map falls through to [humanAuthMessage], which never
/// shows Firebase's own text. On a real device an unmapped failure came back
/// with `message` set to
/// `dev.flutter.pigeon.firebase_auth_platform_interface...` — a plugin channel
/// name, printed in red to a shop owner. Firebase's `message` is written for
/// whoever wrote the plugin, and is not safe to show to anybody else.
const Map<String, String> kAuthMessages = {
  'invalid-email': 'That is not an email address',
  'user-disabled': 'That account has been disabled',
  'user-not-found': 'No account with that email — sign up instead',
  'wrong-password': 'Wrong password',
  'invalid-credential': 'That email and password do not match an account',
  'email-already-in-use': 'There is already an account with that email',
  'weak-password': 'That password is too short — use at least six characters',
  'network-request-failed':
      'Could not reach the server. Check the shop\'s internet.',
  'too-many-requests': 'Too many attempts. Wait a minute and try again.',
  'missing-email': 'Enter your email',
  'missing-password': 'Enter your password',
  'internal-error': 'Something went wrong. Check the email and password.',
  'channel-error': 'Fill in every field',
  'operation-not-allowed': 'Email sign-in is not switched on for this app yet',
};

/// Deleting a Google login: the Google sheet was closed, nothing deleted.
const kGoogleCheckClosed =
    'The Google check was closed, so nothing was deleted';

/// Deleting a Google login: another Google account was picked.
const kGoogleWrongAccount =
    'Pick the same Google account you sign in with to delete it';

/// What to say when "Continue with Google" fails: never Firebase's wording.
String googleErrorFor(String code) {
  debugPrint('Google sign-in refused: $code');
  return switch (code) {
    'operation-not-allowed' =>
      'Google sign-in is not switched on for this app yet',
    'account-exists-with-different-credential' => 'That email already has an account with a password — sign in with the password',
    'network-request-failed' => kAuthMessages['network-request-failed']!,
    'user-disabled' => kAuthMessages['user-disabled']!,
    // The code goes with it so a report says WHY (a fingerprint the console
    // does not know, a missing provider, ...), not just that it failed.
    _ => 'Google sign-in did not finish. Try again. (code: $code)',
  };
}

/// What to show for a Firebase code this app does not know.
///
/// Deliberately never `e.message`: see the note above [kAuthMessages]. The
/// code is appended in small print because it is the only thing that makes a
/// support conversation possible, but the sentence in front of it is the
/// part a shop owner needs.
String humanAuthMessage(String code, {required bool signingUp}) {
  // The code goes to the debug log, not the screen: it means nothing to
  // the person signing in.
  debugPrint('Sign-in refused: $code');
  return signingUp
      ? 'Could not create the account. Check the email and password, then try again.'
      : 'Could not sign in. Check the email and password, then try again.';
}

class AuthState extends ChangeNotifier {
  AuthState({this.auth, this.firestore}) {
    final a = auth;
    if (a != null) {
      // Starts true: the session may be restoring, and bouncing somebody to
      // the login screen in that window throws out a user who is in fact
      // signed in.
      _loading = true;
      _subscription = a.authStateChanges().listen(_onAuthChanged);
    }
  }

  /// Null in local mode — see the class note.
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  ShopUser? _user;
  String? _shopId;
  String? _shopName;
  bool _loading = false;
  String? _error;
  StreamSubscription<User?>? _subscription;

  /// This person's own member document, watched while signed in: a role
  /// changed by the owner (or by themselves) takes effect on this phone at
  /// once, not at the next sign-in (bug report 3, #1). Removed from the shop:
  /// the shop goes too.
  StreamSubscription<Object?>? _memberWatch;

  /// The owner's role switches, watched while signed in, so a switch the
  /// owner changes reaches every phone at once (or when it is next online).
  StreamSubscription<Object?>? _rolesWatch;
  RolePermissions _roles = RolePermissions.starting;

  /// Whether this phone has read the switches at all. Until it has, a
  /// non-owner gets Staff's start values: the least, never a guess upwards.
  /// Local mode has nothing to read and uses the start values of the role.
  bool _rolesKnown = false;

  ShopUser? get user => _user;

  /// The switches as saved (start values where nothing was saved).
  RolePermissions get roles => _roles;

  /// Whether the signed-in person may do [p].
  ///
  /// The owner always may. Everyone else gets their role's switch. "See cost
  /// and profit" for Staff reads [staffSeeCosts] (the shop's old Settings
  /// switch) until the owner sets it on the roles page: ask through
  /// `canSeeMargins` in margins.dart, which passes it.
  bool can(Perm p, {bool staffSeeCosts = false}) {
    final u = _user;
    // Nobody signed in sees no shop screens (the router); a screen pumped
    // that way in a test is staff, as `isAdmin` false always meant.
    if (u == null) {
      return RolePermissions.starting.allows(
        ShopRole.staff,
        p,
        staffSeeCosts: staffSeeCosts,
      );
    }
    if (u.isOwner) return true;
    final known = _rolesKnown || isLocal;
    final role = known ? u.shopRole : ShopRole.staff;
    return _roles.allows(role, p, staffSeeCosts: staffSeeCosts);
  }

  /// The signed-in person owns the shop: only they set the role switches.
  bool get isOwner => _user?.isOwner ?? false;

  /// What the shop's stores depend on: which data this phone may load. A
  /// change rebuilds them (main.dart), so a switch turned on or off loads
  /// or drops salary, supplier and attendance data at once.
  String get accessKey {
    final u = _user;
    if (u == null) return '-';
    return [
      u.role.name,
      for (final p in const [
        Perm.salary,
        Perm.suppliers,
        Perm.attendanceAll,
        Perm.expenseEdit,
      ])
        can(p) ? '1' : '0',
    ].join();
  }

  /// The owner turns [p] on or off for [role]. Written at once on this
  /// phone and sent when there is internet; only the owner's write is
  /// accepted (firestore.rules).
  Future<String?> setRolePermission(ShopRole role, Perm p, bool value) async {
    if (!isOwner) return kMembershipMessages[MembershipRefusal.adminOnly];
    _roles = _roles.withValue(role, p, value);
    notifyListeners();
    final db = firestore;
    final shopId = _shopId;
    if (db == null || shopId == null) return null;
    final ref = ShopScope(shopId: shopId, firestore: db).roles;
    // Not awaited past the local write: offline, the write waits on the
    // phone and the switch already shows the new value.
    unawaited(
      ref
          .set({
            role.name: {p.name: value},
            'updatedAt': DateTime.now().toIso8601String(),
            'updatedBy': _user?.uid ?? '',
          }, SetOptions(merge: true))
          .catchError((Object _) {}),
    );
    return null;
  }

  /// Puts every switch of [role] back to its start value.
  /// [staffSeeCosts] is the shop's old Settings switch, Staff's start value
  /// for "See cost and profit".
  Future<String?> resetRole(ShopRole role, {bool staffSeeCosts = false}) async {
    if (!isOwner) return kMembershipMessages[MembershipRefusal.adminOnly];
    final values = {
      for (final p in Perm.values)
        p: p == Perm.seeCosts && role == ShopRole.staff
            ? staffSeeCosts
            : startValue(role, p),
    };
    var next = _roles;
    for (final e in values.entries) {
      next = next.withValue(role, e.key, e.value);
    }
    _roles = next;
    notifyListeners();
    final db = firestore;
    final shopId = _shopId;
    if (db == null || shopId == null) return null;
    final ref = ShopScope(shopId: shopId, firestore: db).roles;
    unawaited(
      ref
          .set({
            role.name: RolePermissions.roleMap(values),
            'updatedAt': DateTime.now().toIso8601String(),
            'updatedBy': _user?.uid ?? '',
          }, SetOptions(merge: true))
          .catchError((Object _) {}),
    );
    return null;
  }

  void _watchRoles(ShopScope scope) {
    _rolesWatch?.cancel();
    _rolesWatch = scope.roles.snapshots().listen((snap) {
      _roles = RolePermissions.fromMap(snap.data());
      _rolesKnown = true;
      notifyListeners();
    }, onError: (_) {});
  }

  /// The app could not find out which shop this login belongs to (no
  /// connection, a timeout, an error): a third answer, apart from "has a
  /// shop" and "has none". While it is true the app shows "Cannot reach the
  /// server", never the set-up form (fix prompt 113, A2).
  bool _cannotFindOut = false;
  bool get cannotFindOut => _cannotFindOut;

  /// Tries again on its own while [cannotFindOut].
  Timer? _retryTimer;

  /// The name typed at sign-up. Firebase fires the signed-in event before
  /// updateDisplayName lands, so the member document was written with no
  /// name and the Staff page showed the email (report 2 #6).
  String _signUpName = '';

  /// Whose name [_signUpName] is. A name typed at Create account belongs to
  /// that email only: it was once written into the next account that signed
  /// in on the same phone (fix prompt 108, A1).
  String _signUpEmail = '';

  String _knownName(User u) {
    final mine =
        _signUpName.isNotEmpty &&
        _signUpEmail.isNotEmpty &&
        normalizeEmail(u.email) == _signUpEmail;
    return mine ? _signUpName : (u.displayName ?? '').trim();
  }

  /// The picture on their Google account. The Google sign-in's own copy
  /// first: an account made with a password and joined to Google later has
  /// none of its own.
  static String _photoOf(User u) {
    for (final p in u.providerData) {
      if (p.providerId == 'google.com') {
        final photo = accountPhoto(p.photoURL);
        if (photo.isNotEmpty) return photo;
      }
    }
    return accountPhoto(u.photoURL);
  }

  void _forgetSignUp() {
    _signUpName = '';
    _signUpEmail = '';
  }

  /// No name on this account (signed up before names were kept, or by a
  /// path that had no name box): the app asks for one.
  bool get needsName => _user != null && _user!.name.trim().isEmpty;

  /// Sets the signed-in person's own name: on the account, and on their
  /// member record (the rules let a person change only their own name).
  Future<void> setMyName(String name) async {
    final n = name.trim();
    final current = _user;
    if (n.isEmpty || current == null) return;
    try {
      await auth?.currentUser?.updateDisplayName(n);
    } catch (_) {}
    final db = firestore;
    final shopId = _shopId;
    if (db != null && shopId != null) {
      try {
        await ShopScope(
          shopId: shopId,
          firestore: db,
        ).members.doc(current.uid).update({'name': n});
      } catch (_) {}
    }
    _user = ShopUser(
      uid: current.uid,
      photo: current.photo,
      email: current.email,
      name: n,
      role: current.role,
      isOwner: current.isOwner,
    );
    notifyListeners();
  }

  /// Every change tells the repair history who is making changes on this
  /// phone ("Ready · by Suresh").
  @override
  void notifyListeners() {
    final u = _user;
    HistoryActor.set(
      u?.uid ?? '',
      u == null
          ? ''
          : u.name.trim().isNotEmpty
          ? u.name.trim()
          : u.email.split('@').first,
    );
    super.notifyListeners();
  }

  bool get loading => _loading;
  bool get signedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Null when this person has an account but no shop yet. The router sends
  /// them to create one.
  String? get shopId => _shopId;
  String? get shopName => _shopName;

  /// Signed in, and we know which shop. The only state in which the app's
  /// screens have anything to show.
  bool get hasShop => signedIn && (_shopId ?? '').isNotEmpty;

  /// The last sign-in or sign-up failure, in the shop's words.
  String? get error => _error;

  /// True when there is no Firebase behind this — tests, and a device that
  /// could not reach it at startup.
  bool get isLocal => auth == null;

  @override
  void dispose() {
    _subscription?.cancel();
    _memberWatch?.cancel();
    _rolesWatch?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }

  /// A read that may say a document is not there only when the SERVER said
  /// so. The phone's cache can hold a document, but its silence proves
  /// nothing: an absence is asked again of the server, and a server that
  /// cannot be reached is an error, not "none" (fix prompt 113, A2).
  Future<DocumentSnapshot<Map<String, dynamic>>> _sure(
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    final first = await ref.get();
    if (first.exists || !first.metadata.isFromCache) return first;
    return ref.get(const GetOptions(source: Source.server));
  }

  /// Asked again, by the person ("Try again") or by the timer.
  Future<void> retrySignIn() async {
    final current = auth?.currentUser;
    if (current == null) return;
    await _resolveShop(current);
    notifyListeners();
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    if (!_cannotFindOut) return;
    _retryTimer = Timer(const Duration(seconds: 8), () async {
      if (!_cannotFindOut) return;
      await retrySignIn();
    });
  }

  Future<void> _onAuthChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _user = null;
      _shopId = null;
      _shopName = null;
      _rolesWatch?.cancel();
      _roles = RolePermissions.starting;
      _rolesKnown = false;
      _loading = false;
      _cannotFindOut = false;
      _retryTimer?.cancel();
      notifyListeners();
      return;
    }

    // Still loading: we have an account but not yet a shop, and the router
    // must not act on half the answer.
    _loading = true;
    notifyListeners();

    await _resolveShop(firebaseUser);

    _loading = false;
    notifyListeners();
  }

  /// Find which shop this person belongs to, claiming an invite if one is
  /// waiting for their email.
  Future<void> _resolveShop(User firebaseUser) async {
    final db = firestore;
    if (db == null) {
      _user = _localUser(
        firebaseUser.email ?? '',
        Role.admin,
        firebaseUser.uid,
      );
      return;
    }

    try {
      final profile = await _sure(userDoc(db, firebaseUser.uid));
      final storedShopId = (profile.data()?['shopId'] ?? '').toString();
      _cannotFindOut = false;
      _error = null;

      if (storedShopId.isNotEmpty) {
        await _loadMembership(db, firebaseUser, storedShopId);
        return;
      }

      // No shop yet. An invite may be waiting under the email they signed up
      // with — this is the first moment a uid exists to grant it to.
      final claimed = await _claimInvite(db, firebaseUser);
      if (!claimed) {
        // An account with no shop. Real, and the router sends them to create
        // one rather than to an empty dashboard.
        _user = ShopUser(
          uid: firebaseUser.uid,
          photo: _photoOf(firebaseUser),
          email: firebaseUser.email ?? '',
          name: _knownName(firebaseUser),
          role: Role.admin,
        );
        _shopId = null;
        _shopName = null;
      }
    } catch (e) {
      // Signed in, but the read failed: the app does not know whether this
      // login has a shop. That is NOT "no shop": the router shows "Cannot
      // reach the server" (never the set-up form, which offers "Create the
      // shop" and "Delete my account" to the owner of a shop) and this tries
      // again by itself. Nothing is guessed upwards either: no role is
      // granted on a failed read.
      _cannotFindOut = true;
      _error = 'Could not read your shop. ${plainError(e)}';
      _user = ShopUser(
        uid: firebaseUser.uid,
        photo: _photoOf(firebaseUser),
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? '',
        role: Role.staff,
      );
      _shopId = null;
      _shopName = null;
      _scheduleRetry();
    }
  }

  Future<void> _loadMembership(
    FirebaseFirestore db,
    User firebaseUser,
    String shopId,
  ) async {
    final scope = ShopScope(shopId: shopId, firestore: db);
    final memberDoc = await _sure(scope.members.doc(firebaseUser.uid));
    final member = memberDoc.exists
        ? ShopMember.fromMap(firebaseUser.uid, memberDoc.data()!)
        : null;

    // A profile that points at a shop they are not a member of is a stale
    // pointer — somebody removed them. Treated as having no shop.
    if (member == null) {
      _shopId = null;
      _shopName = null;
      _user = ShopUser(
        uid: firebaseUser.uid,
        photo: _photoOf(firebaseUser),
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? '',
        role: Role.staff,
      );
      return;
    }

    // A member written with no name gets the one they signed up with. The
    // rules let a person change only their own name.
    var name = member.name;
    final known = _knownName(firebaseUser);
    if (name.isEmpty && known.isNotEmpty) {
      name = known;
      try {
        await scope.members.doc(firebaseUser.uid).update({'name': known});
      } catch (_) {
        // Shown from this phone anyway; the next sign-in tries again.
      }
    }

    // Their picture, for the staff and attendance pages on the others'
    // phones. Not waited for: signing in never stands still for it.
    final photo = _photoOf(firebaseUser);
    if (photo != member.photo) {
      unawaited(
        scope.members
            .doc(firebaseUser.uid)
            .update({'photoUrl': photo})
            .catchError((Object _) {}),
      );
    }

    _watchMember(scope, firebaseUser);

    // The role switches: read once before the app opens (from the phone's
    // copy when offline), then watched.
    try {
      final r = await scope.roles.get().timeout(const Duration(seconds: 6));
      _roles = RolePermissions.fromMap(r.data());
      _rolesKnown = true;
    } catch (_) {
      // Unknown until the watch hears: Staff's start values meanwhile.
    }
    _watchRoles(scope);

    // The shop's name is only shown; membership is already known, so a
    // failed read of it does not stop the person getting in.
    String shopName = '';
    try {
      shopName = ((await scope.shop.get()).data()?['name'] ?? '').toString();
    } catch (_) {}
    _shopId = shopId;
    _shopName = shopName;
    _user = ShopUser(
      uid: firebaseUser.uid,
      photo: _photoOf(firebaseUser),
      email: firebaseUser.email ?? member.email,
      name: name,
      role: roleOfShop(member.role),
      isOwner: member.isOwner,
    );
  }

  void _watchMember(ShopScope scope, User firebaseUser) {
    _memberWatch?.cancel();
    _memberWatch = scope.members.doc(firebaseUser.uid).snapshots().listen(
      (snap) {
        final current = _user;
        if (current == null || current.uid != firebaseUser.uid) return;
        if (!snap.exists) {
          // Removed from the shop while signed in.
          _shopId = null;
          _shopName = null;
          _user = ShopUser(
            uid: current.uid,
            photo: current.photo,
            email: current.email,
            name: current.name,
            role: Role.staff,
          );
          notifyListeners();
          return;
        }
        final member = ShopMember.fromMap(firebaseUser.uid, snap.data()!);
        final role = roleOfShop(member.role);
        if (role == current.role && member.isOwner == current.isOwner) return;
        _user = ShopUser(
          uid: current.uid,
          photo: current.photo,
          email: current.email,
          name: current.name,
          role: role,
          isOwner: member.isOwner,
        );
        notifyListeners();
      },
      // A failed watch keeps the role read at sign-in; the rules still
      // refuse what an admin-only write would do.
      onError: (_) {},
    );
  }

  /// Claim an invite waiting for this person's email, if there is one.
  ///
  /// Returns whether a shop was joined.
  Future<bool> _claimInvite(FirebaseFirestore db, User firebaseUser) async {
    final email = normalizeEmail(firebaseUser.email);
    if (email.isEmpty) return false;

    // Found at a path computed from their own email. Searching the shops
    // collection is not an option for somebody who may read none of it.
    final pending = await _sure(pendingInvite(db, email));
    if (!pending.exists) return false;

    final invite = ShopInvite.fromMap(email, pending.data()!);
    if (invite.shopId.isEmpty) return false;

    final scope = ShopScope(shopId: invite.shopId, firestore: db);
    final member = ShopMember(
      uid: firebaseUser.uid,
      role: invite.role,
      email: email,
      name: _knownName(firebaseUser),
      addedAt: DateTime.now(),
      photo: _photoOf(firebaseUser),
    );

    await scope.members.doc(firebaseUser.uid).set(member.toMap());
    await userDoc(db, firebaseUser.uid).set({
      'shopId': invite.shopId,
      'email': email,
      'joinedAt': DateTime.now().toIso8601String(),
    });
    await _takeInvitePay(scope, firebaseUser.uid, email);
    // Both copies have done their job. Left in place, the pointer would be
    // claimed again by anybody who later signed up with the same address.
    await pending.reference.delete();
    await scope.invite(email).delete();

    await _loadMembership(db, firebaseUser, invite.shopId);
    return true;
  }

  /// The pay and hours the owner set on the invite become this person's own,
  /// so they can punch in on their first day (a punch needs their pay).
  ///
  /// Copied exactly as the owner saved it: firestore.rules lets a joining
  /// person create their own pay only as a copy of the pay waiting for their
  /// email, and only while they have none. Anything that goes wrong here
  /// (rules not yet deployed, attendance switched off, no signal) does not
  /// stop them joining: the owner's phone hands the pay over the next time
  /// it opens the staff or pay pages (SalaryRepository.applyInvitePay).
  static Future<void> _takeInvitePay(
    ShopScope scope,
    String uid,
    String email,
  ) async {
    const wait = Duration(seconds: 8);
    try {
      final waiting = scope.payRates.doc(invitePayId(email));
      final pay = await waiting.get().timeout(wait);
      final data = pay.data();
      if (!pay.exists || data == null) return;
      await scope.payRates.doc(uid).set(data).timeout(wait);
      await waiting.delete().timeout(wait);
    } catch (_) {
      // Left for the owner's phone, as above.
    }
  }

  /// Create an account. The person then creates their shop.
  Future<bool> signUp({
    required String email,
    required String password,
    String name = '',
  }) async {
    final a = auth;
    if (a == null) return false;
    // Checked here rather than left to Firebase: the code it returns for an
    // empty field is the least useful one it has.
    final blank = _blankFieldMessage(email, password);
    if (blank != null) {
      _error = blank;
      notifyListeners();
      return false;
    }
    _error = null;
    _loading = true;
    _signUpName = name.trim();
    _signUpEmail = normalizeEmail(email);
    notifyListeners();
    try {
      final credential = await a.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Stored with the account at once, so it is still there the day this
      // person signs in to join a shop.
      if (name.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(name.trim());
      }
      // authStateChanges fires and resolves the shop; nothing more here.
      return true;
    } on FirebaseAuthException catch (e) {
      _forgetSignUp();
      _error =
          kAuthMessages[e.code] ?? humanAuthMessage(e.code, signingUp: true);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final a = auth;
    if (a == null) return false;
    final blank = _blankFieldMessage(email, password);
    if (blank != null) {
      _error = blank;
      notifyListeners();
      return false;
    }
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      await a.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _error =
          kAuthMessages[e.code] ?? humanAuthMessage(e.code, signingUp: false);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// "Continue with Google": on Android the phone's own Google account sheet,
  /// over the app (google_in_app.dart); where that cannot run yet, Firebase's
  /// sign-in page for Google in the phone's browser, then back here signed in. The same account the shop
  /// already has when the Google email matches an existing login of that
  /// email; a new person simply has no shop yet and goes on to "Set up your
  /// shop" like anyone new.
  ///
  /// Needs Google switched on under Authentication > Sign-in method in the
  /// Firebase console; until then the person is told so, not shown a code.
  /// Closing the Google page is not an error.
  Future<bool> signInWithGoogle() async {
    final a = auth;
    if (a == null) return false;
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      final inApp = await inAppGoogleSignIn();
      switch (inApp.outcome) {
        case InAppGoogleOutcome.token:
          await a.signInWithCredential(
            GoogleAuthProvider.credential(idToken: inApp.idToken),
          );
        case InAppGoogleOutcome.canceled:
          _loading = false;
          notifyListeners();
          return false;
        case InAppGoogleOutcome.unavailable:
          await a.signInWithProvider(GoogleAuthProvider()..addScope('email'));
      }
      return true;
    } on FirebaseAuthException catch (e) {
      const closed = {
        'canceled',
        'cancelled',
        'popup-closed-by-user',
        'web-context-canceled',
        'web-context-cancelled',
        'cancelled-popup-request',
        'user-cancelled',
      };
      _error = closed.contains(e.code) ? null : googleErrorFor(e.code);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    await auth?.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    _forgetSignUp();
    // The next Google sign-in on this phone asks which account again.
    await inAppGoogleSignOut();
    // The next person to sign in on this phone starts with empty search boxes.
    SearchMemory.clear();
    await _memberWatch?.cancel();
    _memberWatch = null;
    final a = auth;
    if (a != null) {
      await a.signOut();
      return;
    }
    _user = null;
    _shopId = null;
    _shopName = null;
    _cannotFindOut = false;
    _retryTimer?.cancel();
    notifyListeners();
  }

  /// Deletes the signed-in person's account, from inside the app.
  ///
  /// Google Play requires this for any app with sign-up. Order matters:
  ///
  /// 1. **Password again first.** Firebase refuses to delete an account that
  ///    signed in a while ago, and asking up front is better than failing
  ///    half-way.
  /// 2. **Leave the shop** — their membership and their pointer to it — unless
  ///    they are the last admin of a shop with other people in it
  ///    ([leaveBlockFor]).
  /// 3. **Delete the login.**
  ///
  /// The shop's own records (stock, bills, customers) are the business's and
  /// stay with the shop. Returns null when done, otherwise what went wrong.
  /// In local mode there is no account, so this just signs out.
  /// Who else is in this shop, for the Delete my account sheet: it warns
  /// the last person that the shop will be left with nobody, and tells an
  /// owner who takes the shop over (report 3 #2). Null when unknown.
  Future<List<ShopMember>?> shopMembers() async {
    final db = firestore;
    final shopId = _shopId;
    if (db == null || shopId == null) return null;
    try {
      final snap = await ShopScope(shopId: shopId, firestore: db).members.get();
      return [for (final d in snap.docs) ShopMember.fromMap(d.id, d.data())];
    } catch (_) {
      return null;
    }
  }

  /// Whether this login has a password to confirm a deletion with. A login
  /// made with "Continue with Google" has none: it confirms with Google.
  /// True when there is no Firebase (the app on its own, tests).
  bool get signsInWithPassword {
    final current = auth?.currentUser;
    if (current == null) return true;
    final providers = current.providerData.map((p) => p.providerId).toSet();
    return providers.contains('password') ||
        !providers.contains(GoogleAuthProvider.PROVIDER_ID);
  }

  Future<String?> deleteAccount({String password = ''}) async {
    final a = auth;
    final db = firestore;
    if (a == null || db == null) {
      await signOut();
      return null;
    }
    final current = a.currentUser;
    if (current == null) return 'Nobody is signed in.';

    final email = current.email;
    try {
      if (!signsInWithPassword) {
        // A Google login has no password: Firebase asks for a fresh Google
        // sign-in before it deletes. Without this, a Google user typed
        // something, was told "That password is not right", and could never
        // delete the account (a Google Play requirement).
        final inApp = await inAppGoogleSignIn();
        switch (inApp.outcome) {
          case InAppGoogleOutcome.token:
            await current.reauthenticateWithCredential(
              GoogleAuthProvider.credential(idToken: inApp.idToken),
            );
          case InAppGoogleOutcome.canceled:
            return kGoogleCheckClosed;
          case InAppGoogleOutcome.unavailable:
            await current.reauthenticateWithProvider(
              GoogleAuthProvider()..addScope('email'),
            );
        }
      } else if (email != null && email.isNotEmpty) {
        await current.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: password),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!signsInWithPassword) {
        const closed = {
          'canceled',
          'cancelled',
          'web-context-canceled',
          'web-context-cancelled',
          'user-cancelled',
        };
        if (closed.contains(e.code)) return kGoogleCheckClosed;
        // A different Google account was picked than this login's.
        if (e.code == 'user-mismatch') return kGoogleWrongAccount;
        return googleErrorFor(e.code);
      }
      // Only the password was typed here: say that, not "email and
      // password" (fix prompt 108, A8).
      if (const {
        'wrong-password',
        'invalid-credential',
        'invalid-login-credentials',
      }.contains(e.code)) {
        return 'That password is not right';
      }
      return kAuthMessages[e.code] ??
          humanAuthMessage(e.code, signingUp: false);
    }

    try {
      final batch = db.batch();
      final shopId = _shopId;
      if (shopId != null) {
        final scope = ShopScope(shopId: shopId, firestore: db);
        final snap = await scope.members.get();
        final members = [
          for (final d in snap.docs) ShopMember.fromMap(d.id, d.data()),
        ];
        for (final me in members.where((m) => m.uid == current.uid)) {
          final block = leaveBlockFor(me: me, allMembers: members);
          if (block != null) return kMembershipMessages[block];
          // The owner leaving a shop that still has an admin hands it over,
          // so the shop never names somebody who is gone (report 3 #2).
          final heir = me.isOwner ? nextOwnerFor(me, members) : null;
          if (heir != null) {
            batch.update(scope.members.doc(heir.uid), {'isOwner': true});
            batch.update(scope.shop, {'ownerUid': heir.uid});
          }
          // So the owner can still open this person's month and pay them.
          batch.set(
            scope.formerMembers.doc(me.uid),
            FormerMember.recordOf(me, DateTime.now()),
          );
          batch.delete(scope.members.doc(me.uid));
        }
      }
      batch.delete(userDoc(db, current.uid));
      await batch.commit();
      await current.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      return kAuthMessages[e.code] ??
          humanAuthMessage(e.code, signingUp: false);
    } catch (e) {
      return 'Could not delete the account. ${plainError(e)}';
    }
  }

  /// The shop's name changed in Settings: show the new one everywhere at once.
  void renameShop(String name) {
    if (_shopName == name) return;
    _shopName = name;
    notifyListeners();
  }

  /// Called once a shop has been created, so the router can move on without
  /// waiting for another round trip.
  void attachShop({required String shopId, required String shopName}) {
    _shopId = shopId;
    _shopName = shopName;
    final current = _user;
    if (current != null) {
      // Whoever created the shop is its admin and owner by definition.
      _user = ShopUser(
        uid: current.uid,
        photo: current.photo,
        email: current.email,
        name: current.name,
        role: Role.admin,
        isOwner: true,
      );
      _rolesKnown = true;
      final db = firestore;
      if (db != null) _watchRoles(ShopScope(shopId: shopId, firestore: db));
    }
    notifyListeners();
  }

  static String? _blankFieldMessage(String email, String password) {
    if (email.trim().isEmpty && password.isEmpty) return 'Fill in every field';
    if (email.trim().isEmpty) return 'Enter your email';
    if (password.isEmpty) return 'Enter your password';
    return null;
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  /// LOCAL MODE — no Firebase behind it.
  ///
  /// Used by the widget tests, and by a device that could not reach Firebase
  /// at startup, so every role rule can still be walked. It grants a shop id
  /// too, because otherwise the router would send a local session to the
  /// create-a-shop screen forever.
  Future<void> signInLocally({
    required String email,
    required Role role,
    String shopId = 'local-shop',
  }) async {
    _loading = true;
    notifyListeners();
    _user = _localUser(email, role, 'local-${role.name}');
    _shopId = shopId;
    _shopName = 'Local shop';
    _loading = false;
    notifyListeners();
  }

  /// A local admin is the shop's owner: there is nobody else to be.
  ShopUser _localUser(String email, Role role, String uid) => ShopUser(
    uid: uid,
    email: email,
    name: email.split('@').first,
    role: role,
    isOwner: role == Role.admin,
  );
}
