// Suppliers: what was bought, what was paid, what is still owed — typed in
// here, or made by receiving stock with its cost.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/settings/option_learning.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/suppliers/suppliers_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';

SupplierPurchase _bought(String id, String supplier, num amount, num paid) =>
    SupplierPurchase(
      id: id,
      supplier: supplier,
      amount: amount,
      boughtAt: DateTime(2026, 12, 1),
      invoiceNo: 'INV-$id',
      payments: [
        if (paid > 0)
          SupplierPayment(
            amount: paid,
            method: 'Cash',
            at: DateTime(2026, 12, 1),
          ),
      ],
    );

Future<InMemorySupplierStore> _pump(
  WidgetTester tester, {
  List<SupplierPurchase> seed = const [],
}) async {
  tester.view.physicalSize = const Size(600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  final store = InMemorySupplierStore(seed: seed);
  final settings = InMemorySettingsStore();
  await settings.append(
    const OptionAdditions(
      values: {
        OptionKind.suppliers: ['Kumar Traders'],
      },
    ),
  );
  for (final d in [auth, store, settings]) {
    addTearDown(d.dispose);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SupplierRepository>.value(value: store),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SuppliersScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('says nothing is owed when there are no purchases', (t) async {
    await _pump(t);
    expect(find.byKey(const Key('suppliers-none')), findsOneWidget);
    expect(find.text('Nothing owed to suppliers'), findsOneWidget);
  });

  testWidgets('the total owed adds every supplier; each card has its numbers', (
    t,
  ) async {
    await _pump(
      t,
      seed: [
        _bought('1', 'Ritchie Mobiles', 1000, 400),
        _bought('2', 'Kumar Traders', 500, 0),
      ],
    );
    final total = find.byKey(const Key('suppliers-total'));
    expect(
      find.descendant(of: total, matching: find.textContaining('₹1,100')),
      findsOneWidget,
    );
    final ritchie = find.byKey(const Key('supplier-Ritchie Mobiles'));
    expect(
      find.descendant(of: ritchie, matching: find.text('₹600')),
      // The owed figure, and what is due on its one purchase.
      findsNWidgets(2),
    );
    expect(find.byKey(const Key('supplier-Kumar Traders')), findsOneWidget);
  });

  testWidgets('a new purchase with part paid now is owed the rest', (t) async {
    final store = await _pump(t);
    await t.tap(find.byKey(const Key('suppliers-new')));
    await t.pumpAndSettle();

    // Nothing filled: the sheet says what is missing and saves nothing.
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();
    expect(store.purchases, isEmpty);
    expect(find.byKey(const Key('purchase-amount')), findsOneWidget);

    await t.tap(
      find.byKey(const Key('option-purchase-supplier-Kumar Traders')),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-amount')), '2000');
    await t.enterText(find.byKey(const Key('purchase-paid')), '500');
    await t.tap(find.byKey(const Key('purchase-method-UPI')));
    await t.enterText(find.byKey(const Key('purchase-invoice')), 'KT-77');
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();

    final p = store.purchases.single;
    expect(p.supplier, 'Kumar Traders');
    expect(p.amount, 2000);
    expect(p.paid, 500);
    expect(p.due, 1500);
    expect(p.invoiceNo, 'KT-77');
    expect(p.payments.single.method, 'UPI');
    expect(find.byKey(const Key('supplier-Kumar Traders')), findsOneWidget);
  });

  testWidgets('paying more than was bought now is refused on the sheet', (
    t,
  ) async {
    final store = await _pump(t);
    await t.tap(find.byKey(const Key('suppliers-new')));
    await t.pumpAndSettle();
    await t.tap(
      find.byKey(const Key('option-purchase-supplier-Kumar Traders')),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-amount')), '1000');
    await t.enterText(find.byKey(const Key('purchase-paid')), '1500');
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();
    expect(store.purchases, isEmpty);
    expect(find.byKey(const Key('purchase-save')), findsOneWidget);
  });

  testWidgets('paying off what is left settles the purchase', (t) async {
    final store = await _pump(
      t,
      seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)],
    );
    await t.tap(find.byKey(const Key('purchase-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-pay')));
    await t.pumpAndSettle();
    // Offered the whole of what is left.
    final field = t.widget<TextField>(find.byKey(const Key('pay-amount')));
    expect(field.controller!.text, '600');
    await t.tap(find.byKey(const Key('pay-method-UPI')));
    await t.tap(find.byKey(const Key('pay-save')));
    await t.pumpAndSettle();
    expect(store.byId('1')!.settled, isTrue);
    expect(store.byId('1')!.payments.last.method, 'UPI');
    expect(find.text('Nothing owed to suppliers'), findsOneWidget);
  });

  testWidgets('a payment bigger than what is owed is refused', (t) async {
    final store = await _pump(
      t,
      seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)],
    );
    await t.tap(find.byKey(const Key('purchase-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-pay')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('pay-amount')), '700');
    await t.tap(find.byKey(const Key('pay-save')));
    await t.pumpAndSettle();
    expect(store.byId('1')!.due, 600);
    expect(find.byKey(const Key('pay-save')), findsOneWidget);
  });
}
