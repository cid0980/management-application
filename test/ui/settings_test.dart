import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations_en.dart';
import 'package:fm_shop/ui/widgets/page_top.dart';
import 'package:fm_shop/ui/shell/page_intro.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart' show SearchMemory;
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/printing/label_printer_prefs.dart';
import 'package:fm_shop/domain/printing/sticker_commands.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/ratings/rating_parts.dart';
import 'package:fm_shop/domain/settings/option_set.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/ui/screens/settings/settings_screen.dart';
import 'package:fm_shop/domain/settings/after_saving.dart';

/// One Settings page, or the menu when [screen] is not given.
Future<InMemorySettingsStore> pumpSettings(
  WidgetTester tester, {
  ShopSettings? seed,
  Widget screen = const SettingsScreen(),
  InMemorySettingsStore? custom,
}) async {
  tester.view.physicalSize = const Size(560, 6000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final store =
      custom ??
      InMemorySettingsStore(
        seed:
            seed ??
            ShopSettings(
              lists: {
                OptionKind.brands: OptionSet(['Samsung', 'Apple']),
                OptionKind.colours: OptionSet(['Black']),
              },
              modelsByBrand: {
                'samsung': OptionSet(['Galaxy A54']),
              },
              preDeliveryChecklist: OptionSet([
                'Display OK',
                'Charging tested',
              ]),
            ),
      );
  addTearDown(store.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider<SettingsRepository>.value(
      value: store,
      child: MaterialApp(home: Scaffold(body: screen)),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

/// Settings whose writes are refused, and that can still be loading.
class _RefusingSettings extends InMemorySettingsStore {
  _RefusingSettings({super.seed});
  bool stillLoading = false;
  bool refuse = false;
  int writes = 0;

  void loaded() {
    stillLoading = false;
    notifyListeners();
  }

  @override
  bool get loading => stillLoading;

  static const _no = OptionWriteResult.failed(
    'Could not save. Not allowed. Ask the shop owner to check your access.',
  );

  @override
  Future<OptionWriteResult> setRewards({
    required num every,
    required num points,
    required num value,
  }) async {
    writes++;
    if (refuse) return _no;
    return super.setRewards(every: every, points: points, value: value);
  }

  @override
  Future<OptionWriteResult> setCardCharges({
    required num debitPct,
    required num creditPct,
    required bool refundOnCancel,
  }) async {
    writes++;
    if (refuse) return _no;
    return super.setCardCharges(
      debitPct: debitPct,
      creditPct: creditPct,
      refundOnCancel: refundOnCancel,
    );
  }
}

const brandsPage = SettingsPageScreen(page: SettingsPage.brands);
const coloursPage = SettingsPageScreen(page: SettingsPage.colours);
const checklistPage = SettingsPageScreen(page: SettingsPage.checklist);

Future<void> addVia(WidgetTester tester, String fieldKey, String value) async {
  final field = find.byKey(Key(fieldKey));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, value);
  await tester.tap(find.byKey(Key('$fieldKey-go')));
  await tester.pumpAndSettle();
}

void main() {
  // Owner, 2026-12-22: rupees per star count for the staff member of the
  // repair. Empty is nothing; a save counts for ratings from then on.
  testWidgets('the rating rewards page saves an amount per star, and loads '
      'it back', (tester) async {
    final store = await pumpSettings(
      tester,
      screen: const SettingsPageScreen(page: SettingsPage.ratingRewards),
    );
    expect(find.text('Off: no reward for any rating'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('rating-reward-5')), '50');
    await tester.enterText(find.byKey(const Key('rating-reward-4')), '20');
    await tester.pumpAndSettle();
    expect(find.text('5 stars ₹50, 4 stars ₹20'), findsOneWidget);
    final save = find.byKey(const Key('rating-reward-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.settings.ratingRewardAmounts, [0, 0, 0, 20, 50]);
    expect(store.settings.ratingRewards, hasLength(1));

    // Opened again: the boxes show what was saved.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsRepository>.value(
        value: store,
        child: const MaterialApp(
          home: Scaffold(
            body: SettingsPageScreen(page: SettingsPage.ratingRewards),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    String text(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    expect(text('rating-reward-5'), '50');
    expect(text('rating-reward-4'), '20');
    expect(text('rating-reward-1'), '');
  });

  // Owner, 2026-12-22: the card charge rates, and whether a cancel gives
  // the charge back, are the owner's to set.
  // The usual way to pay (owner, 2026-12-29): the owner's one choice, where
  // every pay box starts. Pick each time is how every shop starts.
  testWidgets('the usual way to pay is saved and read back', (tester) async {
    final store = await pumpSettings(
      tester,
      screen: const SettingsPageScreen(page: SettingsPage.usualPay),
    );
    UsualPayTiles row() =>
        tester.widget<UsualPayTiles>(find.byKey(const Key('usual-pay')));
    expect(row().selected, '');
    expect(find.text('Pick each time'), findsOneWidget);
    expect(find.text('Debit card'), findsOneWidget);
    expect(find.text('Credit card'), findsOneWidget);
    await tester.tap(find.byKey(const Key('usual-pay-UPI')));
    await tester.pumpAndSettle();
    // Nothing is saved until Save.
    expect(store.settings.usualPay, '');
    final save = find.byKey(const Key('usual-pay-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.settings.usualPay, 'UPI');
    expect(find.text('Saved'), findsOneWidget);
    expect(row().selected, 'UPI');
    // Back to pick each time.
    await tester.tap(find.byKey(const Key('usual-pay-none')));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.settings.usualPay, '');
  });

  testWidgets('the usual way to pay opens on what was saved, and the menu '
      'says it first in Money', (tester) async {
    await pumpSettings(
      tester,
      seed: ShopSettings(usualPay: 'Debit'),
      screen: const SettingsPageScreen(page: SettingsPage.usualPay),
    );
    expect(
      tester
          .widget<UsualPayTiles>(find.byKey(const Key('usual-pay')))
          .selected,
      'Debit',
    );
    await pumpSettings(
      tester,
      seed: ShopSettings(usualPay: 'Debit'),
      screen: const SettingsScreen(group: SettingsGroup.money),
    );
    final row = find.byKey(const Key('settings-usualPay'));
    expect(
      find.descendant(of: row, matching: find.text('Usual way to pay')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('Debit card')),
      findsOneWidget,
    );
    // First in the Money group: over Discounts.
    expect(
      tester.getTopLeft(row).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('settings-discounts'))).dy,
      ),
    );
  });

  testWidgets('with none set the menu says Pick each time', (tester) async {
    await pumpSettings(
      tester,
      screen: const SettingsScreen(group: SettingsGroup.money),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-usualPay')),
        matching: find.text('Pick each time'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the card charge page saves both rates and the cancel choice', (
    tester,
  ) async {
    final store = await pumpSettings(
      tester,
      screen: const SettingsPageScreen(page: SettingsPage.cardCharge),
    );
    expect(find.text('No card charge'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('card-debit-pct')), '2.5');
    await tester.enterText(find.byKey(const Key('card-credit-pct')), '1.5');
    await tester.pumpAndSettle();
    expect(find.text('A ₹10,000 bill becomes'), findsOneWidget);
    expect(find.text('₹10,250'), findsOneWidget);
    expect(find.text('₹10,150'), findsOneWidget);
    await tester.tap(find.byKey(const Key('card-charge-refund')));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('card-charge-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.settings.cardDebitPct, 2.5);
    expect(store.settings.cardCreditPct, 1.5);
    expect(store.settings.cardChargeRefund, isFalse);
  });

  testWidgets('the card charge page loads what was saved, and a box '
      'emptied saves as no charge', (tester) async {
    final store = await pumpSettings(
      tester,
      seed: ShopSettings(
        cardDebitPct: 2.5,
        cardCreditPct: 1.5,
        cardChargeRefund: false,
      ),
      screen: const SettingsPageScreen(page: SettingsPage.cardCharge),
    );
    String text(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    expect(text('card-debit-pct'), '2.5');
    expect(text('card-credit-pct'), '1.5');
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('card-charge-refund')))
          .value,
      isFalse,
    );
    await tester.enterText(find.byKey(const Key('card-credit-pct')), '');
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('card-charge-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.settings.cardDebitPct, 2.5);
    expect(store.settings.cardCreditPct, 0);
    expect(store.settings.cardChargeRefund, isFalse);
  });

  testWidgets('Wallet points and Card charge say a refused save, never '
      '"Saved" (bug review 51)', (tester) async {
    final store = _RefusingSettings()..refuse = true;
    await pumpSettings(
      tester,
      custom: store,
      screen: const SettingsPageScreen(page: SettingsPage.rewards),
    );
    await tester.enterText(find.byKey(const Key('reward-every')), '100');
    final save = find.byKey(const Key('reward-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.writes, 1);
    expect(find.text('Saved'), findsNothing);
    expect(find.textContaining('Not allowed'), findsOneWidget);
  });

  testWidgets('After saving: a tab for each, kept as it is tapped, and a '
      'part of a message is on or off', (tester) async {
    final store = await pumpSettings(
      tester,
      screen: const SettingsPageScreen(page: SettingsPage.afterSaving),
    );
    expect(find.byKey(const Key('after-repairLink-ask')), findsNothing);
    await tester.tap(find.byKey(const Key('after-repairPrint-auto')));
    await tester.pumpAndSettle();
    expect(store.settings.afterDo(AfterStep.repairPrint), AfterDo.auto);
    await tester.tap(find.byKey(const Key('after-tab-bill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('after-repairPrint')), findsNothing);
    await tester.tap(find.byKey(const Key('after-billShare-off')));
    await tester.pumpAndSettle();
    expect(store.settings.afterDo(AfterStep.billShare), AfterDo.off);
    // The first choice is still there.
    expect(store.settings.afterDo(AfterStep.repairPrint), AfterDo.auto);
  });

  testWidgets('a discount renamed to another discount\'s name is refused, '
      'and that one is kept (bug review 52)', (tester) async {
    final store = await pumpSettings(
      tester,
      seed: ShopSettings(discountTypes: const {'Family': 10, 'Friends': 5}),
      screen: const SettingsPageScreen(page: SettingsPage.discounts),
    );
    await tester.tap(find.byKey(const Key('discount-Family')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('discount-name')), 'friends');
    await tester.tap(find.byKey(const Key('discount-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('discount-save')), findsOneWidget);
    expect(store.settings.discountTypes, {'Family': 10, 'Friends': 5});
  });

  testWidgets('Wallet points opened before the settings are read waits for '
      'them, so Save cannot write empty boxes (bug review 53)', (tester) async {
    final store = _RefusingSettings(
      seed: ShopSettings(rewardEvery: 100, rewardPoints: 1, pointValue: 1),
    )..stillLoading = true;
    addTearDown(store.dispose);
    tester.view.physicalSize = const Size(560, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsRepository>.value(
        value: store,
        child: const MaterialApp(
          home: Scaffold(body: SettingsPageScreen(page: SettingsPage.rewards)),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('reward-save')), findsNothing);
    store.loaded();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('reward-every')))
          .controller!
          .text,
      '100',
    );
  });

  group('the menu', () {
    testWidgets('a search finds a setting in any group, and says when none', (
      tester,
    ) async {
      await pumpSettings(tester);
      final box = find.byKey(const Key('settings-search'));
      expect(box, findsOneWidget);

      await tester.enterText(box, 'warranty');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-warranty')), findsOneWidget);
      expect(find.byKey(const Key('settings-brands')), findsNothing);

      // A group's name finds every row in it.
      await tester.enterText(box, 'money');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-discounts')), findsOneWidget);
      expect(find.byKey(const Key('settings-rewards')), findsOneWidget);
      expect(find.byKey(const Key('settings-warranty')), findsNothing);

      // Nothing has the words: it says so, not an empty page.
      await tester.enterText(box, 'zzzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-search-none')), findsOneWidget);

      // Cleared: every tile is back.
      await tester.tap(find.byKey(const Key('search-clear')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-group-lists')), findsOneWidget);
      expect(find.byKey(const Key('settings-group-repairs')), findsOneWidget);
    });

    testWidgets('the app tour can be started again from the App tile', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        screen: const SettingsScreen(group: SettingsGroup.app),
      );
      final tour = find.byKey(const Key('settings-tour'));
      expect(tour, findsOneWidget);
      expect(find.text('App tour'), findsOneWidget);
    });

    testWidgets('a tile for every group, and every setting on one of them', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(find.byKey(const Key('settings-shop')), findsOneWidget);
      for (final g in SettingsGroup.values) {
        // Attendance shows only when the shop has it switched on (off here).
        expect(
          find.byKey(Key('settings-group-${g.name}')),
          g == SettingsGroup.attendance ? findsNothing : findsOneWidget,
          reason: g.name,
        );
      }
      final seen = <SettingsPage>{SettingsPage.shop};
      for (final g in SettingsGroup.values) {
        await pumpSettings(tester, screen: SettingsScreen(group: g));
        for (final page in SettingsPage.values.where(
          (p) => p.group == g && p != SettingsPage.attendance,
        )) {
          expect(
            find.byKey(Key('settings-${page.name}')),
            findsOneWidget,
            reason: page.name,
          );
          seen.add(page);
        }
        if (g == SettingsGroup.lists) {
          expect(find.text('Brands & models'), findsOneWidget);
          expect(find.text('RAM & storage'), findsOneWidget);
          // No form reads a list of lock types any more (2026-12-29).
          expect(find.text('Lock types'), findsNothing);
        }
      }
      expect(SettingsPage.values.toSet().difference(seen), {
        SettingsPage.attendance,
      });
    });

    testWidgets('RAM and storage are one page, a tab each', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        screen: const SettingsPageScreen(page: SettingsPage.memory),
      );
      expect(find.byKey(const Key('add-ram')), findsOneWidget);
      expect(find.byKey(const Key('add-rom')), findsNothing);
      await tester.tap(find.byKey(const Key('memory-tab-rom')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-rom')), findsOneWidget);
      expect(find.byKey(const Key('add-ram')), findsNothing);
    });
  });

  group('adding', () {
    testWidgets('a value joins the list', (tester) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      await addVia(tester, 'add-brands', 'Infinix');
      expect(
        store.settings.list(OptionKind.brands).contains('Infinix'),
        isTrue,
      );
      expect(find.text('Added "Infinix"'), findsOneWidget);
    });

    testWidgets('a value already on the list says so rather than duplicating', (
      tester,
    ) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      await addVia(tester, 'add-brands', 'samsung');
      // Case and space do not make a new value.
      expect(store.settings.list(OptionKind.brands).length, 2);
      expect(find.textContaining('already on the list'), findsOneWidget);
    });

    testWidgets('a value close to one on the list asks first, as at the '
        'counter (a typo of Samsung)', (tester) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      await addVia(tester, 'add-brands', 'Samsng');
      expect(find.byKey(const Key('similar-title')), findsOneWidget);
      await tester.tap(find.byKey(const Key('similar-use-Samsung')));
      await tester.pumpAndSettle();
      expect(store.settings.list(OptionKind.brands).length, 2);
      expect(find.textContaining('already on the list'), findsOneWidget);
    });

    testWidgets('close, but added as new on purpose', (tester) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      await addVia(tester, 'add-brands', 'Samsng');
      await tester.tap(find.byKey(const Key('similar-add-new')));
      await tester.pumpAndSettle();
      expect(store.settings.list(OptionKind.brands).contains('Samsng'), isTrue);
    });

    testWidgets('a blank value files nothing', (tester) async {
      final store = await pumpSettings(tester, screen: coloursPage);
      await addVia(tester, 'add-colours', '   ');
      expect(store.settings.list(OptionKind.colours).length, 1);
    });
  });

  group('removing', () {
    testWidgets('asks first, and says records are untouched', (tester) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      final remove = find.byKey(const Key('remove-brands-Apple'));
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();

      // The thing people actually worry about when they hesitate.
      expect(
        find.textContaining('Records that already use it are not changed'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(store.settings.list(OptionKind.brands).contains('Apple'), isFalse);
    });

    testWidgets('keeping it changes nothing', (tester) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      final remove = find.byKey(const Key('remove-brands-Apple'));
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Keep it'));
      await tester.pumpAndSettle();
      expect(store.settings.list(OptionKind.brands).contains('Apple'), isTrue);
    });

    testWidgets('an emptied list says the next typed value will refill it', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        screen: coloursPage,
        seed: ShopSettings(
          lists: {OptionKind.colours: OptionSet(const [])},
          preDeliveryChecklist: OptionSet(['Display OK']),
        ),
      );
      expect(
        find.textContaining('next value typed into a form will start it off'),
        findsWidgets,
      );
    });
  });

  group('models hang off brands', () {
    testWidgets('each brand shows how many it has', (tester) async {
      await pumpSettings(tester, screen: brandsPage);
      expect(find.byKey(const Key('option-brands-Samsung')), findsOneWidget);
      expect(find.text('1 model'), findsOneWidget);
    });

    testWidgets('a model can be added under a brand', (tester) async {
      final store = await pumpSettings(
        tester,
        screen: const BrandModelsScreen(brand: 'Samsung'),
      );
      await addVia(tester, 'add-model-Samsung', 'Galaxy S24');
      expect(store.settings.modelsFor('Samsung').values, [
        'Galaxy A54',
        'Galaxy S24',
      ]);
    });

    testWidgets('a brand with no models says the next one typed will land '
        'there', (tester) async {
      await pumpSettings(
        tester,
        screen: const BrandModelsScreen(brand: 'Apple'),
      );
      expect(find.textContaining('None yet'), findsOneWidget);
    });

    testWidgets('renaming a brand takes its models with it', (tester) async {
      final store = await pumpSettings(tester, screen: brandsPage);
      await tester.tap(find.byKey(const Key('rename-brands-Samsung')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('rename-field')), 'SAMSUNG');
      await tester.tap(find.byKey(const Key('rename-save')));
      await tester.pumpAndSettle();
      expect(
        store.settings.list(OptionKind.brands).values,
        contains('SAMSUNG'),
      );
      expect(store.settings.modelsFor('SAMSUNG').values, ['Galaxy A54']);
    });
  });

  group('the list editor', () {
    testWidgets('a colour stands beside its own colour, and Add is under the '
        'list', (tester) async {
      await pumpSettings(tester, screen: coloursPage);
      expect(find.byType(ColourBlock), findsWidgets);
      expect(colourOfName('Midnight Black'), colourOfName('black'));
      expect(colourOfName('Aurora'), isNull);
      expect(
        tester.getTopLeft(find.byKey(const Key('add-colours'))).dy,
        greaterThan(
          tester.getTopLeft(find.byKey(const Key('option-colours-Black'))).dy,
        ),
      );
    });

    testWidgets('one value per row, with rename and remove', (tester) async {
      await pumpSettings(tester, screen: coloursPage);
      expect(find.byKey(const Key('option-colours-Black')), findsOneWidget);
      expect(find.byKey(const Key('rename-colours-Black')), findsOneWidget);
      expect(find.byKey(const Key('remove-colours-Black')), findsOneWidget);
      expect(find.byType(InputChip), findsNothing);
    });

    testWidgets('a typo is fixed by renaming', (tester) async {
      final store = await pumpSettings(
        tester,
        screen: coloursPage,
        seed: ShopSettings(
          lists: {
            OptionKind.colours: OptionSet(['Blak']),
          },
        ),
      );
      await tester.tap(find.byKey(const Key('rename-colours-Blak')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('rename-field')), 'Black');
      await tester.tap(find.byKey(const Key('rename-save')));
      await tester.pumpAndSettle();
      expect(store.settings.list(OptionKind.colours).values, ['Black']);
    });

    testWidgets('a long list gets a search box that narrows it', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        screen: coloursPage,
        seed: ShopSettings(
          lists: {
            OptionKind.colours: OptionSet([
              for (final c in [
                'Black',
                'White',
                'Blue',
                'Green',
                'Red',
                'Gold',
                'Silver',
                'Grey',
                'Purple',
                'Pink',
                'Mint',
              ])
                c,
            ]),
          },
        ),
      );
      await tester.enterText(find.byKey(const Key('search-colours')), 'bl');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('option-colours-Black')), findsOneWidget);
      expect(find.byKey(const Key('option-colours-Blue')), findsOneWidget);
      expect(find.byKey(const Key('option-colours-Gold')), findsNothing);

      // Leave (a brand's models were opened) and come back: still filtered.
      await tester.pumpWidget(const SizedBox());
      await pumpSettings(
        tester,
        screen: coloursPage,
        seed: ShopSettings(
          lists: {
            OptionKind.colours: OptionSet([
              for (final c in [
                'Black', 'White', 'Blue', 'Green', 'Red', 'Gold', //
                'Silver', 'Grey', 'Purple', 'Pink', 'Mint',
              ])
                c,
            ]),
          },
        ),
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('search-colours')))
            .controller!
            .text,
        'bl',
      );
      expect(find.byKey(const Key('option-colours-Gold')), findsNothing);
    });

    testWidgets('a remembered search never hides part of a short list', (
      tester,
    ) async {
      SearchMemory.write('settings-colours', 'bl');
      await pumpSettings(
        tester,
        screen: coloursPage,
        seed: ShopSettings(
          lists: {
            OptionKind.colours: OptionSet(['Black', 'Gold']),
          },
        ),
      );
      expect(find.byKey(const Key('search-colours')), findsNothing);
      expect(find.byKey(const Key('option-colours-Gold')), findsOneWidget);
    });
  });

  group('the pre-delivery checklist', () {
    testWidgets('is numbered, because the order is how it is worked through', (
      tester,
    ) async {
      await pumpSettings(tester, screen: checklistPage);
      expect(find.text('1'), findsWidgets);
      expect(find.byKey(const Key('checklist-Display OK')), findsOneWidget);
    });

    testWidgets('an item moves down, and the rest keep their order', (
      tester,
    ) async {
      final store = await pumpSettings(tester, screen: checklistPage);
      final button = find.byKey(const Key('checklist-down-Display OK'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(store.settings.preDeliveryChecklist.values, [
        'Charging tested',
        'Display OK',
      ]);
    });

    testWidgets('the first item cannot move up and the last cannot move down', (
      tester,
    ) async {
      await pumpSettings(tester, screen: checklistPage);
      final up = find.byKey(const Key('checklist-up-Display OK'));
      await tester.ensureVisible(up);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(up).onPressed, isNull);

      final down = find.byKey(const Key('checklist-down-Charging tested'));
      await tester.ensureVisible(down);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(down).onPressed, isNull);
    });

    testWidgets('an item can be added and removed', (tester) async {
      final store = await pumpSettings(tester, screen: checklistPage);
      await addVia(tester, 'add-checklist', 'Camera tested');
      expect(store.settings.preDeliveryChecklist.values.last, 'Camera tested');

      final remove = find.byKey(const Key('checklist-remove-Camera tested'));
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(
        store.settings.preDeliveryChecklist.contains('Camera tested'),
        isFalse,
      );
    });

    testWidgets('an empty checklist says plainly that the gate is off', (
      tester,
    ) async {
      // It quietly lets any repair be handed back once it has been charged.
      await pumpSettings(
        tester,
        screen: checklistPage,
        seed: ShopSettings(preDeliveryChecklist: OptionSet(const [])),
      );
      expect(
        find.textContaining('nothing to verify and any repair can be handed'),
        findsOneWidget,
      );
    });

    testWidgets('two labels that slug to one key are called out', (
      tester,
    ) async {
      // They are kept apart by checklistEntries, but they will look like
      // duplicates to whoever is ticking them.
      await pumpSettings(
        tester,
        screen: checklistPage,
        seed: ShopSettings(
          preDeliveryChecklist: OptionSet(['Display OK', 'Display: OK!']),
        ),
      );
      expect(find.textContaining('look the same'), findsOneWidget);
      expect(find.textContaining('Display: OK!'), findsWidgets);
    });
  });

  group('the label printer', () {
    Future<LabelPrinterPrefs> pumpWithPrinter(WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final store = InMemorySettingsStore();
      final prefs = LabelPrinterPrefs();
      addTearDown(store.dispose);
      addTearDown(prefs.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsRepository>.value(value: store),
            ChangeNotifierProvider<LabelPrinterPrefs>.value(value: prefs),
            Provider<PrintServer>.value(value: RecordingPrintServer()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SettingsPageScreen(page: SettingsPage.printer),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // A long page that builds only what is on screen: scroll to the section.
      await tester.scrollUntilVisible(
        find.byKey(const Key('print-test-label')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      return prefs;
    }

    testWidgets('there is no print-server address to type any more', (
      tester,
    ) async {
      await pumpWithPrinter(tester);
      expect(find.byKey(const Key('print-server-url')), findsNothing);
      // Labels never go to the phone's print menu: no choice of it.
      expect(find.byKey(const Key('label-print-mode')), findsNothing);
      expect(find.text("Phone's print menu"), findsNothing);
    });

    testWidgets('the printer, its language and the gap are chosen here', (
      tester,
    ) async {
      final prefs = await pumpWithPrinter(tester);
      expect(find.byKey(const Key('choose-printer')), findsOneWidget);
      expect(find.text('No printer chosen'), findsOneWidget);
      expect(prefs.language, PrinterLanguage.escpos);
      // Darkness is a TSPL setting: shown once TSPL is picked.
      expect(find.textContaining('Darkness'), findsNothing);

      final tspl = find.text('TSPL label printer');
      await tester.ensureVisible(tspl);
      await tester.tap(tspl);
      await tester.pumpAndSettle();
      expect(prefs.language, PrinterLanguage.tspl);
      expect(find.textContaining('Darkness'), findsOneWidget);
      expect(find.byKey(const Key('label-gap')), findsOneWidget);
    });

    testWidgets('the test label goes to the printer and says so', (
      tester,
    ) async {
      await pumpWithPrinter(tester);
      final test = find.byKey(const Key('print-test-label'));
      await tester.ensureVisible(test);
      await tester.pumpAndSettle();
      await tester.tap(test);
      await tester.pumpAndSettle();
      expect(find.text('Test label sent to the printer'), findsOneWidget);
    });
  });

  testWidgets('ready answers: add one, no doubles, take one off, and the '
      'usual ones come back', (tester) async {
    final store = await pumpSettings(
      tester,
      screen: const SettingsPageScreen(page: SettingsPage.ratingAnswers),
    );
    tester.view.physicalSize = const Size(400, 6000);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('rating-tab-time')));
    await tester.tap(find.byKey(const Key('rating-tab-time')));
    await tester.pumpAndSettle();
    Future<void> add(String words) async {
      await tester.enterText(
        find.byKey(const Key('add-rating-time-low')),
        words,
      );
      await tester.tap(find.byKey(const Key('add-rating-time-low-go')));
      await tester.pumpAndSettle();
    }

    await add('Parking is hard');
    expect(store.settings.ratingChoices.last, 'time/low/Parking is hard');
    final many = store.settings.ratingChoices.length;
    await add('took too long');
    expect(store.settings.ratingChoices.length, many);
    await tester.tap(
      find.byKey(const Key('rating-answer-remove-time/low/@slow')),
    );
    await tester.pumpAndSettle();
    expect(store.settings.ratingChoices, isNot(contains('time/low/@slow')));
    await tester.tap(find.byKey(const Key('rating-answers-usual')));
    await tester.pumpAndSettle();
    expect(store.settings.ratingChoices, kUsualRatingChoices);
  });

  group('every Settings page says what it is for', () {
    // Shop details needs the shop's record, which these tests do not have.
    for (final page in [
      SettingsPage.brands,
      SettingsPage.memory,
      SettingsPage.colours,
      SettingsPage.suppliers,
      SettingsPage.checklist,
      SettingsPage.warranty,
      SettingsPage.discounts,
      SettingsPage.rewards,
      SettingsPage.usualPay,
      SettingsPage.afterSaving,
      SettingsPage.web,
      SettingsPage.callNumbers,
      SettingsPage.ratingAnswers,
    ]) {
      testWidgets('${page.name}: a short line and longer words behind the '
          'question mark, no big box, and it fits a small phone', (
        tester,
      ) async {
        await pumpSettings(tester, screen: SettingsPageScreen(page: page));
        final intro = pageIntroFor(
          AppLocalizationsEn(),
          '/admin/settings/${page.name}',
        );
        expect(intro, isNotNull);
        expect(intro!.line.length, lessThan(90));
        expect(intro.more, isNotEmpty);
        expect(find.text('What is this for?'), findsNothing);
        tester.view.physicalSize = const Size(320, 6000);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    test('the examples are kept, behind the question mark', () {
      final more = pageIntroFor(
        AppLocalizationsEn(),
        '/admin/settings/warranty',
      )!.more;
      expect(more, contains('in warranty until 31 March'));
    });
  });

  testWidgets('a checklist line: which checkup test ticks it', (tester) async {
    final store = await pumpSettings(tester, screen: checklistPage);
    expect(find.text('Checkup: Charging'), findsOne);
    expect(find.text('Check by hand'), findsOne);
    await tester.tap(find.byKey(const Key('checklist-test-Charging tested')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-test-byHand')));
    await tester.pumpAndSettle();
    expect(store.settings.checklistTests, {'charging tested': 'byHand'});
    expect(find.text('Check by hand'), findsNWidgets(2));
  });
}
