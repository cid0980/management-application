// Home never overflows: every language, the narrowest phones, the owner's
// money rows and staff's. (It held the Today card's back side until the
// owner dropped the turn-over on 2026-12-07.)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/dashboard/dashboard_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() {
  for (final lang in ['en', 'ta', 'hi']) {
    for (final width in [320.0, 360.0]) {
      for (final admin in [true, false]) {
        testWidgets('Home, $lang at $width wide, ${admin ? 'owner' : 'staff'}: '
            'no overflow', (tester) async {
          tester.view.physicalSize = Size(width, 2400);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          final auth = AuthState();
          await auth.signInLocally(
            email: 'o@shop.com',
            role: admin ? Role.admin : Role.staff,
          );
          final customers = InMemoryCustomerStore(seed: const []);
          final service = InMemoryServiceStore(seed: const []);
          final products = InMemoryProductStore(seed: const []);
          final stock = InMemorySecondHandStore(seed: const []);
          final sales = InMemorySalesStore(
            seed: const [],
            stock: stock,
            products: products,
            customers: customers,
          );
          final enquiries = InMemoryEnquiryStore(seed: const []);
          for (final d in [
            auth,
            customers,
            service,
            products,
            stock,
            sales,
            enquiries,
          ]) {
            addTearDown(d.dispose);
          }
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<AuthState>.value(value: auth),
                ChangeNotifierProvider<CustomerRepository>.value(
                  value: customers,
                ),
                ChangeNotifierProvider<ServiceRepository>.value(value: service),
                ChangeNotifierProvider<ProductRepository>.value(
                  value: products,
                ),
                ChangeNotifierProvider<SecondHandRepository>.value(
                  value: stock,
                ),
                ChangeNotifierProvider<SalesRepository>.value(value: sales),
                ChangeNotifierProvider<EnquiryRepository>.value(
                  value: enquiries,
                ),
              ],
              child: MaterialApp(
                locale: Locale(lang),
                theme: AppTheme.light(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const Scaffold(body: DashboardScreen()),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // With the amounts hidden as well: the dots are wider than some
          // amounts.
          await tester.tap(find.byKey(const Key('home-hide-money')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
