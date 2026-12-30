// Fix prompt 113, A2: signing in has three answers, not two: "this login has a
// shop", "has none", and "could not find out". A failed or cached read is the
// third, never the second. The set-up form (with "Create the shop" and
// "Delete my account") is only for the second.
// The fakes below stand in for Firestore's sealed classes on purpose: a test
// that makes the server answer, or fail, as a script says.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/app/router.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/shops/shop.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

// ----- a Firestore that answers from a script -----------------------------

class _Meta implements SnapshotMetadata {
  _Meta(this.isFromCache);
  @override
  final bool isFromCache;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Snap implements DocumentSnapshot<Map<String, dynamic>> {
  _Snap(this._data, {required bool fromCache}) : metadata = _Meta(fromCache);
  final Map<String, dynamic>? _data;
  @override
  final SnapshotMetadata metadata;
  @override
  bool get exists => _data != null;
  @override
  Map<String, dynamic>? data() => _data;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// What the script is asked: the document's path and whether the SERVER was
/// asked for. It returns a snapshot, or throws.
typedef _Script = _Snap Function(String path, bool server);

class _Doc implements DocumentReference<Map<String, dynamic>> {
  _Doc(this._path, this._script);
  final String _path;
  final _Script _script;
  @override
  String get path => _path;
  @override
  String get id => _path.split('/').last;
  @override
  CollectionReference<Map<String, dynamic>> collection(String p) =>
      _Col('$_path/$p', _script);
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => _script(_path, options?.source == Source.server);
  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Col implements CollectionReference<Map<String, dynamic>> {
  _Col(this._path, this._script);
  final String _path;
  final _Script _script;
  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Doc('$_path/${id ?? 'newdoc1234'}', _script);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Db implements FirebaseFirestore {
  _Db(this.script);
  _Script script;
  final asked = <String>[];
  @override
  CollectionReference<Map<String, dynamic>> collection(String p) =>
      _Col(p, (path, server) {
        asked.add('${server ? 'server' : 'any'} $path');
        return script(path, server);
      });
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

FirebaseException get _unavailable =>
    FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');

// ----- a signed-in account --------------------------------------------------

class _User implements User {
  @override
  String get uid => 'owner-1';
  @override
  String? get email => 'owner@shop.com';
  @override
  String? get displayName => 'Owner';
  // Signed in with a password: no Google picture.
  @override
  List<UserInfo> get providerData => const [];
  @override
  String? get photoURL => null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Auth implements FirebaseAuth {
  final changes = StreamController<User?>.broadcast();
  final user = _User();
  @override
  Stream<User?> authStateChanges() => changes.stream;
  @override
  User? get currentUser => user;
  @override
  Future<void> signOut() async => changes.add(null);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

_Snap _has(Map<String, dynamic> d, {bool cache = false}) =>
    _Snap(d, fromCache: cache);
_Snap _missing({bool cache = false}) => _Snap(null, fromCache: cache);

/// A shop that exists: the profile points to it, the person is its admin.
_Snap _shopWorld(String path, bool server) {
  if (path.startsWith('users/')) return _has({'shopId': 'shop-1'});
  if (path.endsWith('/members/owner-1')) {
    return _has({'role': 'admin', 'email': 'owner@shop.com', 'isOwner': true});
  }
  if (path == 'shops/shop-1') return _has({'name': 'Asen Mobiles'});
  return _missing();
}

/// Signs in. Inside a widget test, pass its [tester]: time there is fake, so
/// the event queue is drained by pumping.
Future<(AuthState, _Db, _Auth)> _signIn(
  _Script script, {
  WidgetTester? tester,
}) async {
  final db = _Db(script);
  final fa = _Auth();
  final state = AuthState(auth: fa, firestore: db);
  addTearDown(state.dispose);
  fa.changes.add(fa.user);
  if (tester == null) {
    await pumpEventQueue();
  } else {
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }
  return (state, db, fa);
}

void main() {
  group('the profile read', () {
    test('a read that fails is "could not find out", not "no shop", and the '
        'next try opens the shop', () async {
      var up = false;
      final (auth, _, _) = await _signIn((path, server) {
        if (!up) throw _unavailable;
        return _shopWorld(path, server);
      });
      expect(auth.signedIn, isTrue);
      expect(auth.cannotFindOut, isTrue);
      expect(auth.hasShop, isFalse);

      up = true;
      await auth.retrySignIn();
      expect(auth.cannotFindOut, isFalse);
      expect(auth.hasShop, isTrue);
      expect(auth.shopName, 'Asen Mobiles');
      expect(auth.isAdmin, isTrue);
    });

    test('the phone\'s cache saying "nothing" is asked again of the server; '
        'a server that cannot be reached is not "none"', () async {
      final (auth, db, _) = await _signIn((path, server) {
        if (server) throw _unavailable;
        return _missing(cache: true);
      });
      expect(auth.cannotFindOut, isTrue);
      expect(db.asked, contains('server users/owner-1'));
    });

    test(
      'only the server\'s own "nothing" is believed: the set-up page',
      () async {
        final (auth, _, _) = await _signIn((path, server) {
          if (path.startsWith('users/')) return _missing(cache: !server);
          // No invite waiting either, said by the server.
          return _missing(cache: !server);
        });
        expect(auth.cannotFindOut, isFalse);
        expect(auth.hasShop, isFalse);
        expect(auth.signedIn, isTrue);
      },
    );
  });

  group('the member read', () {
    test('a failed member read is "could not find out"', () async {
      final (auth, _, _) = await _signIn((path, server) {
        if (path.contains('/members/')) throw _unavailable;
        return _shopWorld(path, server);
      });
      expect(auth.cannotFindOut, isTrue);
      expect(auth.hasShop, isFalse);
    });

    test('a member missing in the cache is asked of the server', () async {
      final (auth, db, _) = await _signIn((path, server) {
        if (path.contains('/members/')) {
          if (server) throw _unavailable;
          return _missing(cache: true);
        }
        return _shopWorld(path, server);
      });
      expect(auth.cannotFindOut, isTrue);
      expect(db.asked, contains('server shops/shop-1/members/owner-1'));
    });

    test('removed from the shop (the server says so): no shop, the usual '
        'set-up', () async {
      final (auth, _, _) = await _signIn((path, server) {
        if (path.contains('/members/')) return _missing();
        return _shopWorld(path, server);
      });
      expect(auth.cannotFindOut, isFalse);
      expect(auth.hasShop, isFalse);
    });

    test(
      'a shop name that cannot be read does not stop them getting in',
      () async {
        final (auth, _, _) = await _signIn((path, server) {
          if (path == 'shops/shop-1') throw _unavailable;
          return _shopWorld(path, server);
        });
        expect(auth.hasShop, isTrue);
        expect(auth.cannotFindOut, isFalse);
      },
    );
  });

  testWidgets('it tries again by itself when the connection is back', (
    tester,
  ) async {
    var up = false;
    final (auth, _, _) = await _signIn((path, server) {
      if (!up) throw _unavailable;
      return _shopWorld(path, server);
    }, tester: tester);
    expect(auth.cannotFindOut, isTrue);
    up = true;
    await tester.pump(const Duration(seconds: 9));
    await tester.pump();
    expect(auth.hasShop, isTrue);
    unawaited(auth.signOut());
    await tester.pump();
  });

  group('the page', () {
    Future<GoRouterHolder> pump(WidgetTester tester, AuthState auth) async {
      tester.view.physicalSize = const Size(500, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final router = buildRouter(auth);
      await tester.pumpWidget(
        ChangeNotifierProvider<AuthState>.value(
          value: auth,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return GoRouterHolder(router);
    }

    testWidgets('"Cannot reach the server", never the set-up form', (
      tester,
    ) async {
      final (auth, _, _) = await _signIn(
        (p, s) => throw _unavailable,
        tester: tester,
      );
      await pump(tester, auth);
      expect(find.byKey(const Key('cannot-reach-title')), findsOneWidget);
      expect(find.text('Cannot reach the server'), findsOneWidget);
      expect(find.text('Create the shop'), findsNothing);
      expect(find.text('Delete my account'), findsNothing);
      expect(find.byKey(const Key('cannot-reach-retry')), findsOneWidget);
      expect(find.byKey(const Key('cannot-reach-signout')), findsOneWidget);
      // Leaves the retry timer behind otherwise.
      await tester.tap(find.byKey(const Key('cannot-reach-signout')));
      await tester.pumpAndSettle();
    });

    testWidgets('"Try again" with the connection back goes on from there: '
        'the server says there is no shop, so now the set-up page', (
      tester,
    ) async {
      var up = false;
      final (auth, _, _) = await _signIn((p, s) {
        if (!up) throw _unavailable;
        return _missing(); // the server's own "nothing"
      }, tester: tester);
      final holder = await pump(tester, auth);
      expect(find.byKey(const Key('cannot-reach-title')), findsOneWidget);
      up = true;
      await tester.tap(find.byKey(const Key('cannot-reach-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cannot-reach-title')), findsNothing);
      expect(auth.cannotFindOut, isFalse);
      expect(
        holder.router.routeInformationProvider.value.uri.path,
        '/shop/new',
      );
      unawaited(auth.signOut());
      await tester.pumpAndSettle();
    });
  });

  group('"Create the shop"', () {
    test('is refused for a login whose profile points at a shop it belongs '
        'to', () async {
      final db = _Db((path, server) {
        if (!server) return _missing(cache: true);
        if (path.startsWith('users/')) return _has({'shopId': 'shop-1'});
        if (path.contains('/members/')) return _has({'role': 'admin'});
        return _missing();
      });
      final r = await FirestoreShopStore(firestore: db).createShop(
        shop: const Shop(id: '', name: 'Second shop', ownerUid: 'owner-1'),
        ownerUid: 'owner-1',
        ownerEmail: 'owner@shop.com',
      );
      expect(r.ok, isFalse);
      expect(r.message, contains('You already have a shop'));
    });

    test('is refused when the server cannot be reached', () async {
      final db = _Db((p, s) => throw _unavailable);
      final r = await FirestoreShopStore(firestore: db).createShop(
        shop: const Shop(id: '', name: 'Second shop', ownerUid: 'owner-1'),
        ownerUid: 'owner-1',
        ownerEmail: 'owner@shop.com',
      );
      expect(r.ok, isFalse);
      expect(r.message, contains('Cannot reach the server'));
    });

    test('a stale pointer (they were removed) does not block it', () async {
      final db = _Db((path, server) {
        if (path.startsWith('users/')) return _has({'shopId': 'old-shop'});
        return _missing();
      });
      final r = await FirestoreShopStore(firestore: db).createShop(
        shop: const Shop(id: '', name: 'Second shop', ownerUid: 'owner-1'),
        ownerUid: 'owner-1',
        ownerEmail: 'owner@shop.com',
      );
      // It got past both checks and reached the write (the fake has none).
      expect(r.message, isNot(contains('already have a shop')));
      expect(r.message, isNot(contains('Cannot reach the server')));
    });
  });
}

class GoRouterHolder {
  GoRouterHolder(this.router);
  final dynamic router;
}
