// Pictures of the Attendance list and a person's month, for the owner to
// look at. Writes PNGs to build/shots/ (not a test of behaviour).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:provider/provider.dart';

class _Shops extends ShopRepository {
  _Shops(this.members);
  final List<ShopMember> members;

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) => Stream.value(members);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _fonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest) {
    final loader = FontLoader((f as Map)['family'] as String);
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load((a as Map)['asset'] as String));
    }
    await loader.load();
  }
}

var _n = 0;
Punch _p(String uid, PunchKind k, DateTime at, {String source = 'self'}) =>
    Punch(id: 'p${_n++}', uid: uid, kind: k, at: at, source: source);

void main() {
  setUpAll(_fonts);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime at(DateTime d, int h, int m) => DateTime(d.year, d.month, d.day, h, m);

  List<Punch> month(String uid, {required int lateEvery, int skip = 0}) => [
    for (var d = 1; d < now.day; d++)
      if (d != skip &&
          DateTime(now.year, now.month, d).weekday != DateTime.sunday) ...[
        _p(
          uid,
          PunchKind.pin,
          at(DateTime(now.year, now.month, d), 10, d % lateEvery == 0 ? 14 : 0),
        ),
        _p(
          uid,
          PunchKind.pout,
          at(
            DateTime(now.year, now.month, d),
            d % 5 == 0 ? 17 : 18,
            d % 5 == 0 ? 40 : 0,
          ),
        ),
      ],
  ];

  final seed = [
    ...month('ravi', lateEvery: 3, skip: 2),
    ...month('priya', lateEvery: 7),
    _p('ravi', PunchKind.pin, at(today, 10, 12)),
    _p('priya', PunchKind.pin, at(today, 9, 58)),
    _p('priya', PunchKind.pout, at(today, 9, 59).add(const Duration(hours: 1))),
    // A day with a punch in and no punch out.
    _p(
      'ravi',
      PunchKind.pin,
      at(DateTime(now.year, now.month, 2), 1, 7),
      source: 'request',
    ),
  ];
  final members = [
    const ShopMember(uid: 'ravi', role: ShopRole.staff, name: 'Ravi Kumar'),
    const ShopMember(uid: 'priya', role: ShopRole.staff, name: 'Priya S'),
    const ShopMember(uid: 'mani', role: ShopRole.staff, name: 'Mani'),
  ];

  Future<void> pumpApp(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(824, 1784);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final auth = AuthState();
    await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
    final store = InMemoryAttendanceStore(
      initialRules: const AttendanceRules(
        opensAt: '10:00',
        closesAt: '18:00',
        graceMin: 5,
        lateRule: LateRule.perMinute,
        weeklyOff: [7],
      ),
      seed: seed,
    );
    final salary = InMemorySalaryStore(
      rates: const {
        'ravi': PayRate(uid: 'ravi', basis: PayBasis.monthly, rate: 15000),
        'priya': PayRate(uid: 'priya', basis: PayBasis.daily, rate: 600),
        'mani': PayRate(uid: 'mani', basis: PayBasis.monthly, rate: 12000),
      },
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<AttendanceRepository>.value(value: store),
            ChangeNotifierProvider<SalaryRepository>.value(value: salary),
            ChangeNotifierProvider<ExpenseRepository>.value(
              value: InMemoryExpenseStore(seed: const []),
            ),
            ChangeNotifierProvider<ShopRepository>.value(
              value: _Shops(members),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: GreenWhitePage.theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              appBar: AppBar(title: const Text('Attendance')),
              body: page,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('the owner list', (tester) async {
    await pumpApp(tester, const AttendanceScreen());
    await shot(tester, '1-attendance-list');
  });

  testWidgets('a person\'s month', (tester) async {
    await pumpApp(
      tester,
      const MonthSheetScreen(uid: 'ravi', name: 'Ravi Kumar'),
    );
    await shot(tester, '2-month-top');
    // A late day, then the day with no punch out.
    final late = [for (var d = 3; d < now.day; d += 3) d]
        .where((d) => DateTime(now.year, now.month, d).weekday != 7)
        .firstOrNull;
    if (late != null) {
      await tester.tap(find.byKey(Key('cal-day-$late')));
      await tester.pumpAndSettle();
      await shot(tester, '3-month-late-day');
    }
    await tester.tap(find.byKey(const Key('cal-day-2')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await shot(tester, '4-month-open-day-and-summary');
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await shot(tester, '5-month-pay');
  });
}
