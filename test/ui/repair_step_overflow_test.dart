// The repair page's one big button and "More" fit every language, every state
// and the narrowest phones.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/service_detail_screen.dart';
import 'package:provider/provider.dart';

void main() {
  for (final lang in ['en', 'ta', 'hi']) {
    for (final width in [320.0, 360.0]) {
      for (final status in [
        'Received',
        'In Progress',
        'Parts Awaiting',
        'Awaiting Customer Approval',
        'Ready',
        'Completed',
      ]) {
        testWidgets('$status, $lang at $width wide: no overflow', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 2400);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          final service = InMemoryServiceStore(
            seed: [
              ServiceOrder(
                id: 'a',
                orderNumber: 'SO-1',
                customerName: 'Ramesh K',
                customerPhone: '9876543210',
                brand: 'Samsung',
                model: 'Galaxy M14',
                complaints: const ['Not charging'],
                estimatedPrice: 1400,
                status: status,
                finalPrice: status == 'Completed' ? 1800 : null,
                receivedAt: DateTime(2026, 3, 1),
                expectedCompletionAt: DateTime(2026, 12, 20),
              ),
            ],
            counter: InMemoryCounter(),
            today: DateTime(2026, 3, 4),
          );
          final customers = InMemoryCustomerStore();
          final settings = InMemorySettingsStore();
          final auth = AuthState();
          await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
          addTearDown(service.dispose);
          addTearDown(customers.dispose);
          addTearDown(settings.dispose);
          addTearDown(auth.dispose);
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<AuthState>.value(value: auth),
                ChangeNotifierProvider<SettingsRepository>.value(
                  value: settings,
                ),
                ChangeNotifierProvider<ServiceRepository>.value(value: service),
                ChangeNotifierProvider<CustomerRepository>.value(
                  value: customers,
                ),
                Provider<DraftStore>.value(value: InMemoryDraftStore()),
              ],
              child: MaterialApp(
                locale: Locale(lang),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const ServiceDetailScreen(id: 'a'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('repair-more')), findsOneWidget);
          // The sheet too.
          await tester.tap(find.byKey(const Key('repair-more')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
