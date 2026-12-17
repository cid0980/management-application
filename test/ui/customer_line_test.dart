import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';

import '../customer_pick.dart';
import 'repair_intake_test.dart' show form, show;

/// The app's own font: the test font is twice as wide.
Future<void> loadInter() async {
  final all = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final f in all as List) {
    if ((f as Map)['family'] != 'Inter') continue;
    final loader = FontLoader('Inter');
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load((a as Map)['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(loadInter);

  for (final (who, oneLine) in [
    // Seen broken in two on the owner's phone, 2026-12-17.
    ('ZZTEST B', true),
    ('Venkatasubramanian Krishnamoorthy', false),
  ]) {
    testWidgets('a picked customer, $who: '
        '${oneLine ? 'one line' : 'two, with no loose dot'}', (tester) async {
      await show(
        tester,
        Theme(data: AppTheme.light(), child: form),
        size: const Size(384, 3000),
      );
      await addCustomer(tester, 'service', phone: '9876500002', name: who);
      final card = find.byKey(const Key('service-customer-card'));
      Finder words(String s) =>
          find.descendant(of: card, matching: find.text(s));
      final apart =
          tester.getCenter(words('9876500002')).dy -
          tester.getCenter(words(who)).dy;
      expect(apart, oneLine ? lessThan(2) : greaterThan(10));
      expect(words(' · '), oneLine ? findsOneWidget : findsNothing);
      expect(find.byKey(const Key('service-customer-edit')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
