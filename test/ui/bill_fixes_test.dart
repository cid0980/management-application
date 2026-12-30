import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/ui/screens/sales/sale_form_sheet.dart';
import 'package:fm_shop/ui/widgets/search_dropdown.dart';

import '../form_steps.dart';
import 'sales_test.dart' show Harness, pumpSales;

/// The bill form's fixes of 23 December (bug review): the discount kept on
/// a draft, a whole-bill discount that follows the lines, a ₹0 bill asked
/// about, a typed item that needs a name and a price, a waiting bill kept
/// waiting, the phone's IMEI as it is now, the quantity changed on a line,
/// and Finance starting at the company used last.
void main() {
  Future<void> press(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await reveal(tester, f);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String key, String v) async {
    await tester.enterText(find.byKey(Key(key)), v);
    await tester.pumpAndSettle();
  }

  String barTotal(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('sale-bar-total')).first).data!;

  Future<Harness> form(
    WidgetTester tester, {
    Sale? existing,
    List<Sale>? seed,
    List<SecondHandDevice>? devices,
    List<Product>? products,
  }) async {
    final settings = InMemorySettingsStore();
    addTearDown(settings.dispose);
    return pumpSales(
      tester,
      SaleForm(existing: existing),
      settings: settings,
      seed: seed,
      devices: devices,
      productSeed: products,
    );
  }

  Future<void> addLine(
    WidgetTester tester,
    String name,
    String price, {
    String discount = '',
  }) async {
    await press(tester, 'sale-add-line');
    await write(tester, 'line-description', name);
    await write(tester, 'line-price', price);
    if (discount.isNotEmpty) await write(tester, 'line-discount', discount);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
  }

  /// "Your own amount" in the discount box, typed [kind]-wise.
  Future<void> ownDiscount(
    WidgetTester tester,
    String kind,
    String amount,
  ) async {
    await press(tester, 'sale-bill-discount');
    await press(tester, 'bill-discount-own');
    await press(tester, 'bill-discount-$kind');
    await write(tester, 'bill-discount-amount', amount);
    await write(tester, 'bill-discount-why', 'Bargained');
    await press(tester, 'bill-discount-save');
  }

  group('a line discount with a group on (R-41)', () {
    testWidgets('one typed by hand, smaller than the group\'s, comes back '
        'when the kept draft\'s group is taken off', (tester) async {
      final h = await form(tester);
      await addLine(tester, 'Case', '5000', discount: '200');
      await press(tester, 'sale-bill-discount');
      await press(tester, 'discount-type-Family');
      expect(barTotal(tester), '₹4,500');
      // The group's own part only: 500 off, 200 of it typed by hand.
      expect(
        find.descendant(
          of: find.byKey(const Key('sale-group-discount-line')),
          matching: find.text('− ₹300'),
        ),
        findsOneWidget,
      );
      await press(tester, 'form-more');
      await press(tester, 'sale-keep-draft');
      final kept = h.sales.sales.single;
      expect(kept.items.single.discount, 500);
      expect(kept.items.single.ownDiscount, 200);

      // A fresh app for the reopened draft: the first one's form closed
      // with Keep as draft, and its navigator has nothing left on it.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await form(tester, existing: kept, seed: [kept]);
      expect(barTotal(tester), '₹4,500');
      await press(tester, 'sale-group-discount-remove');
      expect(barTotal(tester), '₹4,800');
    });

    testWidgets('a group taken out of Settings since comes off cleanly, '
        'and the counter is told', (tester) async {
      await form(
        tester,
        existing: const Sale(
          id: 's-old',
          items: [
            SaleItem(
              description: 'Case',
              unitPrice: 5000,
              discount: 500,
              ownDiscount: 200,
            ),
          ],
          discountGroup: 'Gone',
        ),
      );
      expect(find.byKey(const Key('sale-group-discount-line')), findsNothing);
      expect(barTotal(tester), '₹4,800');
      expect(
        find.text(
          'The discount group Gone is no longer in Settings, so it was '
          'taken off this bill.',
        ),
        findsOneWidget,
      );
    });
  });

  group('a whole-bill discount follows the lines (B-6)', () {
    testWidgets('a percent stays that percent when a line comes off', (
      tester,
    ) async {
      await form(tester);
      await addLine(tester, 'Case', '1000');
      await addLine(tester, 'Cable', '1000');
      await ownDiscount(tester, 'percent', '10');
      expect(barTotal(tester), '₹1,800');
      await tester.tap(find.byTooltip('Remove from the bill').first);
      await tester.pumpAndSettle();
      expect(barTotal(tester), '₹900');
    });

    testWidgets('Undo puts a line back in its place, with the discount as it '
        'was', (tester) async {
      await form(tester);
      await addLine(tester, 'Case', '125000');
      await addLine(tester, 'Cable', '1000');
      await ownDiscount(tester, 'finalPrice', '120000');
      expect(barTotal(tester), '₹1,20,000');
      await tester.tap(find.byTooltip('Remove from the bill').first);
      await tester.pumpAndSettle();
      expect(barTotal(tester), '₹1,000');
      expect(find.text('Case removed'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(barTotal(tester), '₹1,20,000');
      expect(find.byKey(const Key('sale-bill-discount-line')), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Case')).dy,
        lessThan(tester.getTopLeft(find.text('Cable')).dy),
      );
    });

    testWidgets('a price agreed comes off, said, when the lines fall under '
        'it', (tester) async {
      await form(tester);
      await addLine(tester, 'Case', '1000');
      await addLine(tester, 'Cable', '1000');
      await ownDiscount(tester, 'finalPrice', '1500');
      expect(barTotal(tester), '₹1,500');
      await tester.tap(find.byTooltip('Remove from the bill').first);
      await tester.pumpAndSettle();
      expect(barTotal(tester), '₹1,000');
      expect(find.byKey(const Key('sale-bill-discount-line')), findsNothing);
      expect(
        find.textContaining('below the price agreed (₹1,500)'),
        findsOneWidget,
      );
    });

    testWidgets('rupees more than the lines are cut and said; the ₹0 bill '
        'is asked about before it completes', (tester) async {
      final h = await form(tester);
      await addLine(tester, 'Case', '1000');
      await addLine(tester, 'Cable', '500');
      await ownDiscount(tester, 'rupees', '1200');
      expect(barTotal(tester), '₹300');
      await tester.tap(find.byTooltip('Remove from the bill').first);
      await tester.pumpAndSettle();
      expect(barTotal(tester), '₹0');
      expect(
        find.text(
          'The discount was more than the bill now comes to, so it is ₹500 '
          'now.',
        ),
        findsOneWidget,
      );
      // How it is paid is tapped first (owner, 2026-12-24).
      await press(tester, 'sale-method-Cash');
      await press(tester, 'sale-complete');
      expect(find.text('This bill comes to ₹0'), findsOneWidget);
      await tester.tap(find.text('Go back').last);
      await tester.pumpAndSettle();
      expect(h.sales.sales, isEmpty);
    });

    testWidgets('a percent kept on a draft opens as a percent', (tester) async {
      final h = await form(tester);
      await addLine(tester, 'Case', '2000');
      await ownDiscount(tester, 'percent', '10');
      await press(tester, 'form-more');
      await press(tester, 'sale-keep-draft');
      final kept = h.sales.sales.single;
      expect(kept.billDiscount, 200);
      expect(kept.billDiscountMode, 'percent');
      expect(kept.billDiscountValue, 10);
    });
  });

  group('the discount box', () {
    testWidgets('switching rupees to percent does not carry the number', (
      tester,
    ) async {
      await form(tester);
      await addLine(tester, 'Case', '1000');
      await press(tester, 'sale-bill-discount');
      await press(tester, 'bill-discount-own');
      await write(tester, 'bill-discount-amount', '500');
      await press(tester, 'bill-discount-percent');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('bill-discount-amount')))
            .controller!
            .text,
        '',
      );
    });
  });

  group('an "Other item" line (B-8)', () {
    testWidgets('needs what it is and a price above 0', (tester) async {
      await form(tester);
      await press(tester, 'sale-add-line');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.text('A line needs saying what it is'), findsOneWidget);
      expect(find.text('A price is needed'), findsOneWidget);
      await write(tester, 'line-description', 'Fitting');
      await write(tester, 'line-price', '0');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.text('A price is needed'), findsOneWidget);
      await write(tester, 'line-price', '50');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(barTotal(tester), '₹50');
    });
  });

  testWidgets('Keep as draft on a bill waiting for the internet keeps it '
      'waiting (B-3)', (tester) async {
    const waiting = Sale(
      id: 's-wait',
      items: [SaleItem(description: 'Back cover', unitPrice: 300)],
      amountPaid: 300,
      pendingCompletion: true,
    );
    final h = await form(tester, existing: waiting, seed: [waiting]);
    await press(tester, 'form-more');
    await press(tester, 'sale-keep-draft');
    final kept = h.sales.byId('s-wait')!;
    expect(kept.status, SaleStatus.draft);
    expect(kept.pendingCompletion, isTrue);
  });

  testWidgets('a kept draft shows the phone\'s IMEI as its record has it '
      'now, at the price agreed (B-11)', (tester) async {
    const phone = SecondHandDevice(
      id: 'sh-1',
      brand: 'Samsung',
      model: 'Galaxy A54',
      imei: '354879104523681',
      purchasePrice: 14500,
      askingPrice: 18500,
    );
    await form(
      tester,
      devices: const [phone],
      existing: const Sale(
        id: 's-imei',
        customerPhone: '9876543210',
        customerName: 'Ramesh K',
        items: [
          SaleItem(
            description: 'Galaxy A54',
            unitPrice: 18000,
            source: LineSource.secondHand,
            recordId: 'sh-1',
            imei: '111111111111111',
          ),
        ],
      ),
    );
    expect(find.text('IMEI 354879104523681'), findsOneWidget);
    expect(find.text('IMEI 111111111111111'), findsNothing);
    expect(barTotal(tester), '₹18,000');
  });

  testWidgets('a product line\'s quantity is changed in its editor, never '
      'past what is on the shelf (B-14)', (tester) async {
    await form(
      tester,
      products: const [
        Product(id: 'p-1', name: 'Cable', sellingPrice: 200, stockCount: 3),
      ],
      existing: const Sale(
        id: 's-qty',
        items: [
          SaleItem(
            description: 'Cable',
            unitPrice: 200,
            source: LineSource.product,
            recordId: 'p-1',
          ),
        ],
      ),
    );
    await tester.tap(find.byTooltip('Change price or discount'));
    await tester.pumpAndSettle();
    await write(tester, 'line-edit-quantity', '5');
    await tester.tap(find.byKey(const Key('line-edit-save')));
    await tester.pumpAndSettle();
    expect(find.text('Only 3 left — that is all there is'), findsOneWidget);
    await write(tester, 'line-edit-quantity', '3');
    await tester.tap(find.byKey(const Key('line-edit-save')));
    await tester.pumpAndSettle();
    expect(barTotal(tester), '₹600');
  });

  // Flow review 24: the company is tapped, never picked for them (this
  // replaces B-13); the phone no longer keeps the one it used last (flow
  // review 41).
  testWidgets('Finance starts with no company picked', (tester) async {
    await form(tester);
    await press(tester, 'sale-method-Finance');
    expect(
      tester
          .widget<SearchDropdown>(find.byKey(const Key('sale-finance-company')))
          .value,
      '',
    );
    await press(tester, 'sale-finance-arrow');
    await press(tester, 'sale-finance-IDFC Finance');
    expect(
      tester
          .widget<SearchDropdown>(find.byKey(const Key('sale-finance-company')))
          .value,
      'IDFC Finance',
    );
  });
}
