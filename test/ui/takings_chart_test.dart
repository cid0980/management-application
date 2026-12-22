import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fm_shop/domain/reports/sales_breakdown.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/reports/report_parts.dart';

void main() {
  // B-4: a later day picked, then a shorter period: it looked for a column
  // that was no longer there.
  testWidgets('a shorter period after a later day was tapped', (tester) async {
    Widget chart(int days) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TakingsChart(
            days: [
              for (var d = 1; d <= days; d++)
                DayTakings(DateTime(2026, 11, d), d * 100, 1),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(chart(30));
    await tester.pumpAndSettle();
    final bars = tester.getRect(find.byKey(const Key('report-day-bars')));
    await tester.tapAt(bars.centerRight - const Offset(4, 0));
    await tester.pumpAndSettle();
    await tester.pumpWidget(chart(3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
