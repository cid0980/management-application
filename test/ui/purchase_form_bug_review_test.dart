import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fm_shop/app/auth_state.dart' show Role;
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_form_sheet.dart';
import 'package:fm_shop/ui/widgets/signature_pad.dart';

import 'purchase_form_test.dart'
    show
        pumpForm,
        fill,
        fillValid,
        payInFull,
        pickSeller,
        sign,
        step,
        tapKey,
        tapText;

/// The Buy phone form's fixes from the bug review of 2026-12-23 (#25 to #37),
/// driven as staff drive it. What the form did is read from the draft it
/// keeps as it goes.

/// A 1x1 PNG, as the signing page would hand back.
const _signedPng =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

const _note = 'Bought from repair job SO-20261210-009';

ServiceOrder _job({String? customerId, String phone = '9012345678'}) =>
    ServiceOrder(
      id: 'so-9',
      orderNumber: 'SO-20261210-009',
      customerId: customerId,
      customerName: 'Selvi P',
      customerPhone: phone,
      customerAddress: '12 Gandhi Road, Madurai',
      brand: 'Honor',
      model: 'Hot 30',
      imei: '490154203237518',
      complaints: const ['Display broken'],
      estimatedPrice: 2000,
      status: 'Completed',
    );

final _repairDraft = draftKey('second_hand', id: 'repair-so-9');

Future<FormDraft> _onlyPurchaseDraft(InMemoryDraftStore drafts) async =>
    (await drafts.list(kPurchaseDraftPrefix)).single;

/// Stores the phone, but the first save is never confirmed, as on a slow
/// line: the form stays open with everything in it.
class _FirstSaveNotConfirmed extends InMemorySecondHandStore {
  _FirstSaveNotConfirmed() : super(seed: const []);

  int saves = 0;

  @override
  Future<SecondHandDevice> save(
    SecondHandDevice device, {
    SecondHandDevice? opened,
  }) async {
    saves++;
    final stored = await super.save(device, opened: opened);
    if (saves == 1) throw TimeoutException('not confirmed');
    return stored;
  }
}

void main() {
  setUp(() => SignatureField.debugSigner = (_) async => _signedPng);
  tearDown(() => SignatureField.debugSigner = null);

  group('#25: another phone from a seller who came before', () {
    final earlier = SecondHandDevice(
      id: 'old',
      brand: 'Vivo',
      model: 'Y21',
      status: 'Sold',
      sellerCustomerId: 'c-ramesh',
      sellerName: 'Ramesh Kumar',
      sellerPhone: '9876543210',
      sellerSignature: _signedPng,
      sellerIdVerified: true,
      agreementAcceptedAt: DateTime(2026, 10, 2, 11),
      idCardPhotos: const ['photo://id-front', 'photo://id-back'],
      purchasedAt: DateTime(2026, 10, 2),
    );

    testWidgets('a later visit is bought today, and the seller signs and is '
        'checked again; the seller and their ID card come along', (
      tester,
    ) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(
        tester,
        drafts: drafts,
        seed: [earlier],
        home: PurchaseForm(sameSellerAs: earlier),
      );
      await fill(tester, 'purchasePrice', '3000');
      await tester.pumpAndSettle();
      final draft = await _onlyPurchaseDraft(drafts);
      expect(draft.values['sellerSignature'], '');
      expect(draft.values['sellerIdVerified'], isFalse);
      expect(draft.values['agreementAcceptedAt'], '');
      final day = DateTime.parse('${draft.values['purchasedAt']}');
      expect(isSameDay(day, DateTime.now()), isTrue);
      expect(draft.values['sellerName'], 'Ramesh Kumar');
      expect(draft.values['sellerCustomerId'], 'c-ramesh');
      expect(draft.values['idCardPhotos'], [
        'photo://id-front',
        'photo://id-back',
        '',
      ]);
    });

    testWidgets('"Save & buy another" (the same visit) keeps the signature, '
        'the tick and the date, as before', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(
        tester,
        drafts: drafts,
        seed: [earlier],
        home: PurchaseForm(sameSellerAs: earlier, sameVisit: true),
      );
      await fill(tester, 'purchasePrice', '3000');
      await tester.pumpAndSettle();
      final draft = await _onlyPurchaseDraft(drafts);
      expect(draft.values['sellerSignature'], _signedPng);
      expect(draft.values['sellerIdVerified'], isTrue);
      expect(draft.values['agreementAcceptedAt'], isNotEmpty);
      final day = DateTime.parse('${draft.values['purchasedAt']}');
      expect(isSameDay(day, DateTime(2026, 10, 2)), isTrue);
    });

    const oneDeclaration =
        'Seller, ID and signature carried over: one declaration for all';

    testWidgets('R-113: a later visit never says "one declaration for all", '
        'and the phone and the earlier one stay out of a batch', (
      tester,
    ) async {
      final store = await pumpForm(
        tester,
        seed: [earlier],
        home: PurchaseForm(sameSellerAs: earlier),
      );
      expect(find.byKey(const Key('purchase-batch-banner')), findsOneWidget);
      expect(find.text(oneDeclaration), findsNothing);
      await tapKey(tester, 'intake-works');
      await fill(tester, 'brand', 'Vivo');
      await fill(tester, 'model', 'Y21');
      await fill(tester, 'ram', '4GB');
      await fill(tester, 'rom', '64GB');
      await fill(tester, 'imei', '356938035643809');
      await fill(tester, 'purchasePrice', '3000');
      await fill(tester, 'askingPrice', '5000');
      await payInFull(tester);
      await tapKey(tester, 'photo-front');
      await sign(tester);
      await tapText(tester, 'Save');

      expect(store.devices, hasLength(2));
      expect(store.devices.map((d) => d.batchId).toSet(), {''});
    });

    testWidgets('R-113: the same visit still says it', (tester) async {
      await pumpForm(
        tester,
        seed: [earlier],
        home: PurchaseForm(sameSellerAs: earlier, sameVisit: true),
      );
      expect(find.text(oneDeclaration), findsOneWidget);
    });
  });

  testWidgets('#26: Change takes the first seller\'s ID photos, photo, '
      'tick and signature with them', (tester) async {
    final drafts = InMemoryDraftStore();
    await pumpForm(tester, drafts: drafts);
    await tapKey(tester, 'intake-works');
    await pickSeller(tester, 'rames', 'c-ramesh');
    await tapKey(tester, 'step1-idcard-front');
    await tapKey(tester, 'step1-idcard-back');
    await tapKey(tester, 'step1-idcard-face');
    await sign(tester);
    await tapKey(tester, 'declaration-agreed');
    await tapKey(tester, 'declaration-id-checked');
    var draft = await _onlyPurchaseDraft(drafts);
    expect(draft.values['sellerSignature'], isNotEmpty);
    expect(draft.values['sellerIdVerified'], isTrue);

    await step(tester, 0);
    await tapKey(tester, 'change-seller');
    draft = await _onlyPurchaseDraft(drafts);
    expect(draft.values['idCardPhotos'], ['', '', '']);
    expect(draft.values['sellerPhoto'], '');
    expect(draft.values['sellerIdVerified'], isFalse);
    expect(draft.values['sellerSignature'], '');
    expect(draft.values['agreementAcceptedAt'], '');
    expect(draft.values['sellerIdProof'], '');
  });

  group('#27: "Add it to the selling price"', () {
    Future<void> openCost(WidgetTester tester) async {
      await tapKey(tester, 'purchase-add-cost');
      await tester.enterText(find.byKey(const Key('cost-what')), 'Cleaning');
      await tester.enterText(find.byKey(const Key('cost-amount')), '500');
      await tester.pumpAndSettle();
    }

    testWidgets('is not offered with no selling price to add to', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValid(tester, askingPrice: '');
      await openCost(tester);
      expect(find.byKey(const Key('cost-add-to-price')), findsNothing);
    });

    testWidgets('is not offered to staff', (tester) async {
      await pumpForm(tester, role: Role.staff);
      await fillValid(tester, askingPrice: '');
      await openCost(tester);
      expect(find.byKey(const Key('cost-add-to-price')), findsNothing);
    });
  });

  testWidgets('#28: Next with a seller whose number is not a mobile opens '
      'their boxes and says so', (tester) async {
    await pumpForm(
      tester,
      home: PurchaseForm(
        fromRepair: _job(phone: '1234567890'),
        repairNote: _note,
      ),
    );
    await tapKey(tester, 'intake-works');
    expect(find.byKey(const Key('seller-card')), findsOneWidget);
    await tester.tap(find.byKey(const Key('wizard-next')));
    await tester.pumpAndSettle();
    // Still on the seller, with the boxes open to fix the number in.
    expect(find.text('Who sold it to you?'), findsOneWidget);
    expect(find.byKey(const Key('seller-card')), findsNothing);
    expect(find.byKey(const Key('purchase-sellerPhone')), findsOneWidget);
    expect(find.text('That is not a ten-digit mobile number'), findsWidgets);
  });

  testWidgets('#30: Start fresh drops the last seller\'s ID card words and '
      'pay way', (tester) async {
    final drafts = InMemoryDraftStore();
    await drafts.write(_repairDraft, {
      'sellerName': 'Old Seller',
      'sellerPhone': '9000000001',
      'scannedIdText': 'Name: Old Seller',
      'payMethod': 'UPI',
      'purchasePrice': '4000',
      'step': 0,
    });
    await pumpForm(
      tester,
      drafts: drafts,
      home: PurchaseForm(fromRepair: _job(), repairNote: _note),
    );
    expect(find.byKey(const Key('purchase-resumed')), findsOneWidget);
    expect(find.byKey(const Key('purchase-seller-id-details')), findsOneWidget);
    // The line opens the card's words, each as a box to correct.
    await tapKey(tester, 'purchase-seller-id-details');
    await tester.enterText(
      find.byKey(const Key('purchase-seller-id-detail-0')),
      'Older Seller',
    );
    await tapKey(tester, 'id-details-done');
    expect(find.text('Name: Older Seller'), findsOneWidget);
    await tapKey(tester, 'purchase-start-fresh');
    expect(find.byKey(const Key('purchase-seller-id-details')), findsNothing);
    await fill(tester, 'purchasePrice', '5000');
    await tester.pumpAndSettle();
    final draft = (await drafts.read(_repairDraft))!;
    expect(draft.values['scannedIdText'], '');
    // Nothing picked again (owner, 2026-12-24): it used to start on Cash.
    expect(draft.values['payMethod'], '');
    expect(draft.values['sellerName'], 'Selvi P');
  });

  testWidgets('#31: a selling price emptied on purpose stays empty on Back '
      'to Money', (tester) async {
    await pumpForm(
      tester,
      seed: const [
        SecondHandDevice(
          id: 's1',
          brand: 'Honor',
          model: 'Hot 30',
          status: 'Sold',
          purchasePrice: 8000,
          soldPrice: 12000,
        ),
      ],
    );
    String asking() => tester
        .widget<TextField>(find.byKey(const Key('purchase-askingPrice')))
        .controller!
        .text;
    await fill(tester, 'brand', 'Honor');
    await fill(tester, 'model', 'Hot 30');
    await step(tester, 3);
    // The price it sold for before, as a start.
    expect(asking(), '12000');
    await fill(tester, 'askingPrice', '');
    await step(tester, 1);
    await step(tester, 3);
    expect(asking(), '');
  });

  testWidgets('#33: bought from a repair, Change, kept and opened again: the '
      'repair\'s customer is not linked back', (tester) async {
    final drafts = InMemoryDraftStore();
    await pumpForm(
      tester,
      drafts: drafts,
      home: PurchaseForm(
        fromRepair: _job(customerId: 'c-ramesh'),
        repairNote: _note,
      ),
    );
    await tapKey(tester, 'change-seller');
    expect((await drafts.read(_repairDraft))!.values['sellerCustomerId'], '');

    await pumpForm(
      tester,
      drafts: drafts,
      home: PurchaseForm(
        key: const Key('again'),
        fromRepair: _job(customerId: 'c-ramesh'),
        repairNote: _note,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('seller-card')), findsNothing);
    expect((await drafts.read(_repairDraft))!.values['sellerCustomerId'], '');
  });

  testWidgets('#37: an edit writes no draft', (tester) async {
    final drafts = InMemoryDraftStore();
    final phone = SecondHandDevice(
      id: 'sh-1',
      brand: 'Vivo',
      model: 'Y21',
      ram: '4GB',
      rom: '64GB',
      imei: '490154203237518',
      purchasePrice: 4000,
      askingPrice: 6000,
      photos: const ['photo://front'],
      sellerName: 'Ramesh Kumar',
      sellerPhone: '9876543210',
      purchasedAt: DateTime(2026, 12, 1),
    );
    await pumpForm(
      tester,
      drafts: drafts,
      seed: [phone],
      home: PurchaseForm(existing: phone),
    );
    await fill(tester, 'askingPrice', '6500');
    await tester.pumpAndSettle();
    expect(await drafts.read(draftKey('second_hand', id: 'sh-1')), isNull);
  });

  testWidgets('R-118: Save again after "Not confirmed" saves the same phone, '
      'not a second one, and its IMEI is not a clash with itself', (
    tester,
  ) async {
    final store = _FirstSaveNotConfirmed();
    await pumpForm(tester, store: store);
    await fillValid(tester);
    await tapText(tester, 'Save');
    expect(find.byKey(const Key('message-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const Key('message-ok')));
    await tester.pumpAndSettle();
    expect(store.devices, hasLength(1));

    await tapText(tester, 'Save');
    expect(store.saves, 2);
    expect(store.devices, hasLength(1));
    expect(find.text('This IMEI is already on a phone in stock'), findsNothing);
  });

  group('#37: the thank-you to the seller', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    SecondHandDevice bought({required num price, required num paid}) =>
        SecondHandDevice(
          id: 'p',
          brand: 'Vivo',
          model: 'Y21',
          purchasePrice: price,
          sellerPayments: [
            if (paid > 0) SellerPayment(amount: paid, method: 'Cash'),
          ],
        );

    test('paid in full says what was paid', () {
      final text = thankYouPurchaseText(
        l10n,
        shop: 'FM',
        phones: [bought(price: 4000, paid: 4000)],
      );
      expect(text, contains('₹4,000'));
    });

    test('nothing paid yet never says "Paid to you: ₹0"; it says what is '
        'owed', () {
      final text = thankYouPurchaseText(
        l10n,
        shop: 'FM',
        phones: [bought(price: 4000, paid: 0)],
      );
      expect(text, isNot(contains('₹0')));
      expect(text, contains('₹4,000'));
    });

    test('part paid says both', () {
      final text = thankYouPurchaseText(
        l10n,
        shop: 'FM',
        phones: [bought(price: 4000, paid: 1500)],
      );
      expect(text, contains('₹1,500'));
      expect(text, contains('₹2,500'));
    });

    test('R-117: every phone of the visit is named, and the money is added '
        'up', () {
      final text = thankYouPurchaseText(
        l10n,
        shop: 'FM',
        phones: [
          bought(price: 4000, paid: 4000),
          const SecondHandDevice(
            id: 'q',
            brand: 'Redmi',
            model: 'Note 10',
            purchasePrice: 3000,
            sellerPayments: [SellerPayment(amount: 1000, method: 'Cash')],
          ),
        ],
      );
      expect(text, contains('Vivo Y21, Redmi Note 10'));
      expect(text, contains('₹5,000'));
      expect(text, contains('₹2,000'));
    });
  });
}
