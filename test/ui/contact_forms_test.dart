// Add and Edit forms for suppliers and outside labour people, the usual
// prices kept for outside work, and swipe to call on their cards
// (owner, 2026-12-22).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/settings/option_learning.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/settings/usual_prices.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/usual_prices_section.dart';
import 'package:fm_shop/ui/screens/suppliers/suppliers_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:fm_shop/ui/widgets/contact_person_form.dart';
import 'package:fm_shop/ui/widgets/usual_price.dart';
import 'package:provider/provider.dart';

Future<InMemorySettingsStore> _host(
  WidgetTester tester,
  Widget home, {
  InMemorySettingsStore? settings,
}) async {
  tester.view.physicalSize = const Size(600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  final store = InMemorySupplierStore();
  final s = settings ?? InMemorySettingsStore();
  for (final d in [auth, store, s]) {
    addTearDown(d.dispose);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SupplierRepository>.value(value: store),
        ChangeNotifierProvider<SettingsRepository>.value(value: s),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return s;
}

/// A page with one button that opens [open].
Widget _opener(Future<void> Function(BuildContext) open) => Scaffold(
  body: Builder(
    builder: (context) => Center(
      child: FilledButton(
        key: const Key('open'),
        onPressed: () => open(context),
        child: const Text('Open'),
      ),
    ),
  ),
);

void main() {
  group('the supplier form', () {
    testWidgets('adds a supplier with a number; the card shows '
        'them before anything is bought', (t) async {
      final settings = await _host(t, const SuppliersScreen());
      await t.tap(find.byKey(const Key('suppliers-add')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('contact-name')), 'Zen Parts');
      await t.enterText(find.byKey(const Key('contact-phone')), '9876543210');
      // The note is asked on an edit only (owner, 2026-12-29).
      expect(find.byKey(const Key('contact-note')), findsNothing);
      await t.tap(find.byKey(const Key('contact-save')));
      await t.pumpAndSettle();

      expect(
        settings.settings.list(OptionKind.suppliers).values,
        contains('Zen Parts'),
      );
      expect(settings.settings.supplierPhone('zen parts'), '9876543210');
      expect(find.byKey(const Key('supplier-Zen Parts')), findsOneWidget);
      expect(
        find.byKey(const Key('supplier-contact-Zen Parts')),
        findsOneWidget,
      );
      // With a number the card slides: right to call, left for WhatsApp.
      expect(find.byKey(const Key('swipe-supplier-Zen Parts')), findsOneWidget);
    });

    testWidgets('the same name twice is stopped', (t) async {
      final settings = InMemorySettingsStore();
      await settings.append(
        const OptionAdditions(
          values: {
            OptionKind.suppliers: ['Kumar Traders'],
          },
        ),
      );
      await _host(t, const SuppliersScreen(), settings: settings);
      await t.tap(find.byKey(const Key('suppliers-add')));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const Key('contact-name')),
        'kumar  traders',
      );
      await t.tap(find.byKey(const Key('contact-save')));
      await t.pumpAndSettle();
      expect(find.textContaining('already on your list'), findsOneWidget);
      expect(settings.settings.list(OptionKind.suppliers).values.length, 1);
    });

    testWidgets('a wrong number is stopped, an empty one is fine', (t) async {
      final settings = await _host(t, _opener((c) => addOrEditSupplier(c)));
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('contact-name')), 'Arun Spares');
      await t.enterText(find.byKey(const Key('contact-phone')), '12');
      await t.tap(find.byKey(const Key('contact-save')));
      await t.pumpAndSettle();
      expect(find.text('Enter a valid mobile number'), findsOneWidget);
      await t.enterText(find.byKey(const Key('contact-phone')), '');
      await t.tap(find.byKey(const Key('contact-save')));
      await t.pumpAndSettle();
      expect(
        settings.settings.list(OptionKind.suppliers).values,
        contains('Arun Spares'),
      );
      expect(settings.settings.supplierPhone('Arun Spares'), '');
    });
  });

  group('the outside person form', () {
    testWidgets('edit keeps the name, loads the number and note, and saves a '
        'change and a clear', (t) async {
      final settings = InMemorySettingsStore();
      await settings.addOption(OptionKind.outsideLabour, 'Raju');
      await settings.setLabourPhone('Raju', '9876543210');
      await settings.setLabourNote('Raju', 'Near the bus stand');
      await _host(
        t,
        _opener((c) => addOrEditOutsidePerson(c, name: 'Raju')),
        settings: settings,
      );
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      // The name is the link to old jobs, so it is shown, not a box.
      expect(find.byKey(const Key('contact-name')), findsNothing);
      expect(find.byKey(const Key('contact-name-fixed')), findsOneWidget);
      expect(
        t
            .widget<TextField>(find.byKey(const Key('contact-phone')))
            .controller!
            .text,
        '9876543210',
      );
      expect(
        t
            .widget<TextField>(find.byKey(const Key('contact-note')))
            .controller!
            .text,
        'Near the bus stand',
      );
      await t.enterText(find.byKey(const Key('contact-phone')), '9123456780');
      await t.enterText(find.byKey(const Key('contact-note')), '');
      await t.tap(find.byKey(const Key('contact-save')));
      await t.pumpAndSettle();
      expect(settings.settings.labourPhone('Raju'), '9123456780');
      expect(settings.settings.labourNote('Raju'), '');
      expect(settings.settings.list(OptionKind.outsideLabour).values, ['Raju']);
    });
  });

  group('usual prices on an outside person', () {
    testWidgets('added, changed and taken off on their card', (t) async {
      final settings = await _host(
        t,
        const Scaffold(body: UsualPricesSection(person: 'Raju')),
      );
      expect(
        find.text(
          'No usual prices yet. Add one here, or the app '
          'remembers one from a repair.',
        ),
        findsOneWidget,
      );
      await t.tap(find.byKey(const Key('usual-price-add-Raju')));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const Key('usual-price-problem')),
        'Display change',
      );
      await t.enterText(find.byKey(const Key('usual-price-amount')), '1500');
      await t.tap(find.byKey(const Key('usual-price-save')));
      await t.pumpAndSettle();
      expect(
        usualPriceFor(settings.settings.usualPricesOf('Raju'), [
          'Display change',
        ]),
        1500,
      );
      expect(find.text('₹1,500'), findsOneWidget);

      // Changed: the price is never fixed.
      await t.tap(find.byKey(const Key('usual-price-display change')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('usual-price-amount')), '1700');
      await t.tap(find.byKey(const Key('usual-price-save')));
      await t.pumpAndSettle();
      expect(
        usualPriceFor(settings.settings.usualPricesOf('Raju'), [
          'Display change',
        ]),
        1700,
      );

      // Taken off.
      await t.tap(find.byKey(const Key('usual-price-display change')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('usual-price-remove')));
      await t.pumpAndSettle();
      expect(settings.settings.usualPricesOf('Raju'), isEmpty);
    });

    testWidgets('a price needs a problem and an amount', (t) async {
      final settings = await _host(
        t,
        const Scaffold(body: UsualPricesSection(person: 'Raju')),
      );
      await t.tap(find.byKey(const Key('usual-price-add-Raju')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('usual-price-save')));
      await t.pumpAndSettle();
      expect(find.text('Type the problem'), findsOneWidget);
      expect(find.text('Type a price'), findsOneWidget);
      expect(settings.settings.usualPricesOf('Raju'), isEmpty);
    });
  });

  group('the usual price on a repair', () {
    Widget box({
      required String cost,
      bool? keep,
      ValueChanged<bool>? onKeep,
      ValueChanged<num>? onUse,
    }) => Scaffold(
      body: UsualPriceBox(
        person: 'Raju',
        problems: const ['Display change'],
        cost: cost,
        keep: keep,
        onKeepChanged: onKeep ?? (_) {},
        onUse: onUse ?? (_) {},
      ),
    );

    testWidgets('shows what they usually charge, and Use puts it in', (
      t,
    ) async {
      final settings = InMemorySettingsStore();
      await settings.setLabourPrice('Raju', 'Display change', 1500);
      num? used;
      await _host(
        t,
        box(cost: '', onUse: (v) => used = v),
        settings: settings,
      );
      expect(
        find.text('Usually ₹1,500 with Raju for Display change.'),
        findsOneWidget,
      );
      expect(find.textContaining('₹1,500'), findsWidgets);
      await t.tap(find.byKey(const Key('usual-price-use')));
      expect(used, 1500);
    });

    testWidgets('the same price typed: no Use, nothing to keep', (t) async {
      final settings = InMemorySettingsStore();
      await settings.setLabourPrice('Raju', 'Display change', 1500);
      await _host(t, box(cost: '1500'), settings: settings);
      expect(find.byKey(const Key('usual-price-use')), findsNothing);
      expect(find.byKey(const Key('usual-price-keep')), findsNothing);
    });

    testWidgets('a first price is offered to keep, ticked', (t) async {
      await _host(t, box(cost: '1200'));
      final tick = t.widget<CheckboxListTile>(
        find.byKey(const Key('usual-price-keep')),
      );
      expect(tick.value, isTrue);
    });

    testWidgets('another price than the usual one starts unticked', (t) async {
      final settings = InMemorySettingsStore();
      await settings.setLabourPrice('Raju', 'Display change', 1500);
      await _host(t, box(cost: '1800'), settings: settings);
      final tick = t.widget<CheckboxListTile>(
        find.byKey(const Key('usual-price-keep')),
      );
      expect(tick.value, isFalse);
    });

    test('kept after the save only when ticked', () async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      // First time: kept without touching the tick.
      await keepUsualPriceIfTicked(
        settings,
        person: 'Raju',
        problems: const ['Display change'],
        price: 1500,
        keep: null,
      );
      expect(
        usualPriceFor(settings.settings.usualPricesOf('Raju'), [
          'Display change',
        ]),
        1500,
      );
      // A different price on one job, tick left off: the usual one stays.
      await keepUsualPriceIfTicked(
        settings,
        person: 'Raju',
        problems: const ['Display change'],
        price: 1800,
        keep: null,
      );
      expect(
        usualPriceFor(settings.settings.usualPricesOf('Raju'), [
          'Display change',
        ]),
        1500,
      );
      // Ticked: the new one is kept.
      await keepUsualPriceIfTicked(
        settings,
        person: 'Raju',
        problems: const ['Display change'],
        price: 1800,
        keep: true,
      );
      expect(
        usualPriceFor(settings.settings.usualPricesOf('Raju'), [
          'Display change',
        ]),
        1800,
      );
      // No person, or no problem: nothing kept.
      await keepUsualPriceIfTicked(
        settings,
        person: '',
        problems: const ['Battery'],
        price: 400,
        keep: true,
      );
      await keepUsualPriceIfTicked(
        settings,
        person: 'Mani',
        problems: const [],
        price: 400,
        keep: true,
      );
      expect(settings.settings.usualPricesOf('Mani'), isEmpty);
      expect(settings.settings.labourPrices.keys, ['raju']);
    });

    testWidgets('an empty box is filled with the usual price, a typed one '
        'is left', (t) async {
      final settings = InMemorySettingsStore();
      await settings.setLabourPrice('Raju', 'Display change', 1500);
      final cost = TextEditingController();
      addTearDown(cost.dispose);
      late BuildContext ctx;
      await _host(
        t,
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
        settings: settings,
      );
      expect(
        fillUsualPrice(
          ctx,
          person: 'Raju',
          problems: const ['Display change'],
          cost: cost,
        ),
        isTrue,
      );
      expect(cost.text, '1500');
      cost.text = '900';
      expect(
        fillUsualPrice(
          ctx,
          person: 'Raju',
          problems: const ['Display change'],
          cost: cost,
        ),
        isFalse,
      );
      expect(cost.text, '900');
    });
  });
}
