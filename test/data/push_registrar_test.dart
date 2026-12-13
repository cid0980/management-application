// The phone files its push registration under the shop, or the server has
// nobody to send to. Until 2026-12-13 the app waited for an Installation ID
// event that never came (FID mode is not switched on, and on Android sends
// to an FID come back "not registered"), so no phone in any shop was on file
// and nothing was ever sent. The registration token is asked for directly.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/push/push_registrar.dart';

class _Phone {
  _Phone({this.token, this.kept = '', this.failSave = false});

  String? token;
  String kept;
  bool failSave;
  bool tokenFails = false;
  final refreshed = StreamController<String>.broadcast();
  final saved = <String>[];
  final removed = <String>[];

  PushRegistrar registrar() => PushRegistrar(
    currentToken: () async {
      if (tokenFails) throw Exception('SERVICE_NOT_AVAILABLE');
      return token;
    },
    tokenRefreshed: refreshed.stream,
    save: (t) async {
      if (failSave) throw Exception('offline');
      saved.add(t);
    },
    remove: (t) async => removed.add(t),
    lastFiled: () async => kept,
    remember: (t) => kept = t,
  );
}

void main() {
  test(
    'files the token Firebase gives, with no event from Firebase at all',
    () async {
      final phone = _Phone(token: 'inst:APA91bNEW');
      final r = phone.registrar();
      await r.start();
      expect(phone.saved, ['inst:APA91bNEW']);
      expect(r.filed, 'inst:APA91bNEW');
      expect(phone.kept, 'inst:APA91bNEW');
    },
  );

  test('the token kept from last time is filed again first, so a phone '
      'whose registration was taken off comes back', () async {
    final phone = _Phone(token: 'inst:APA91bSAME', kept: 'inst:APA91bSAME');
    final r = phone.registrar();
    await r.start();
    expect(phone.saved, ['inst:APA91bSAME'], reason: 'filed once, not twice');
    expect(r.filed, 'inst:APA91bSAME');
  });

  test(
    'offline: Firebase gives no token just now, the kept one stays filed',
    () async {
      final phone = _Phone(kept: 'inst:APA91bOLD')..tokenFails = true;
      final r = phone.registrar();
      await r.start();
      expect(phone.saved, ['inst:APA91bOLD']);
      expect(r.filed, 'inst:APA91bOLD');
    },
  );

  test('an Installation ID kept by the older app is not filed again: the '
      'server would send to it and get "not registered"', () async {
    final phone = _Phone(
      token: 'inst:APA91bNEW',
      kept: 'cXbm1H3iQ0eQ7pYk2LmNoP',
    );
    final r = phone.registrar();
    await r.start();
    expect(phone.saved, ['inst:APA91bNEW']);
    expect(phone.removed, isEmpty);
    expect(r.filed, 'inst:APA91bNEW');
  });

  test(
    'a token that changes is filed, and the one it replaces taken off',
    () async {
      final phone = _Phone(token: 'inst:APA91bA');
      final r = phone.registrar();
      var told = 0;
      await r.start(changed: () => told++);
      phone.refreshed.add('inst:APA91bB');
      await pumpEventQueue();
      expect(phone.saved, ['inst:APA91bA', 'inst:APA91bB']);
      expect(phone.removed, ['inst:APA91bA']);
      expect(r.filed, 'inst:APA91bB');
      expect(phone.kept, 'inst:APA91bB');
      expect(told, 2);
    },
  );

  test('a save that fails leaves nothing marked as filed', () async {
    final phone = _Phone(token: 'inst:APA91bA', failSave: true);
    final r = phone.registrar();
    await r.start();
    expect(r.filed, isNull);
    expect(phone.kept, '', reason: 'tried again next time the app starts');
  });

  test(
    'after sign-out a late token is not filed for the person who left',
    () async {
      final phone = _Phone(token: 'inst:APA91bA');
      final r = phone.registrar();
      await r.start();
      await r.close();
      phone.refreshed.add('inst:APA91bB');
      await pumpEventQueue();
      expect(phone.saved, ['inst:APA91bA']);
    },
  );
}
