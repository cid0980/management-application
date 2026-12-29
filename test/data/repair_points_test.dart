// Flow review 39 (owner, 29 Dec 2026: "Yes, earn points"): a repair's own
// money earns wallet points by the bill's rule, and money given back takes
// its points back, as a cancelled bill does.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/bill_points.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/offline_write.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/customers/wallet.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

/// ₹100 paid earns 1 point worth ₹1, as in the bill points tests.
ShopSettings _rules() =>
    ShopSettings(rewardEvery: 100, rewardPoints: 1, pointValue: 1);

ServiceOrder _job(
  String id, {
  num advance = 0,
  num? finalPrice,
  String? customerId = 'c-1',
  String phone = '9876543210',
  String stockDeviceId = '',
  DateTime? paidAt,
}) => ServiceOrder(
  id: id,
  orderNumber: 'SO-$id',
  customerId: customerId,
  customerName: 'Anand',
  customerPhone: phone,
  brand: 'Samsung',
  model: 'Galaxy M14',
  complaints: const ['Not charging'],
  status: 'In Progress',
  stockDeviceId: stockDeviceId,
  finalPrice: finalPrice,
  advancePaid: advance,
  advanceMethod: 'Cash',
  payments: advance > 0
      ? [
          Collection(
            amount: advance,
            method: 'Cash',
            at: paidAt ?? DateTime.now(),
          ),
        ]
      : const [],
  receivedAt: DateTime.now(),
  expectedCompletionAt: DateTime.now().add(const Duration(days: 2)),
);

void main() {
  late InMemoryCustomerStore book;
  late InMemorySettingsStore settings;
  late InMemoryServiceStore jobs;

  num wallet() => book.byId('c-1')!.walletBalance;

  setUp(() {
    book = InMemoryCustomerStore(
      seed: const [Customer(id: 'c-1', name: 'Anand', phone: '9876543210')],
    );
    settings = InMemorySettingsStore(seed: _rules());
    jobs = InMemoryServiceStore(
      seed: const [],
      checklist: const [],
      counter: InMemoryCounter(),
      settings: settings,
      customers: book,
    );
  });

  tearDown(() => ShopOnline.offline.value = false);

  test('the advance on a new repair earns points, once', () async {
    await jobs.save(_job('a', advance: 500));
    expect(wallet(), 5);
    // Saved again with nothing changed: nothing more.
    await jobs.save(jobs.byId('a')!);
    expect(wallet(), 5);
    final line = book.walletHistory('c-1').single;
    expect(line.reason, '$kRepairPointsReason SO-a');
    expect(line.reference, 'a');
  });

  test('Take advance earns on all the advance, by the bill rule', () async {
    await jobs.save(_job('a', advance: 150));
    expect(wallet(), 1);
    await jobs.addAdvance('a', amount: 150);
    // ₹300 on the job: 3 points, not 1 + 1.
    expect(wallet(), 3);
    // Still one line for the job's points.
    expect(book.walletHistory('c-1'), hasLength(1));
  });

  test('paid at hand-over and a balance paid later earn too', () async {
    await jobs.save(_job('a', finalPrice: 1000));
    final check = await jobs.complete('a', paidNow: 400);
    expect(check.allowed, isTrue);
    expect(wallet(), 4);
    await jobs.collectDue('a', amount: 600);
    expect(wallet(), 10);
  });

  test('an advance brought down takes its points back on a line of its own',
      () async {
    final first = await jobs.save(_job('a', advance: 500));
    expect(wallet(), 5);
    final edited = first.copyWith(
      advancePaid: 200,
      payments: advanceAfterEdit(first, 200, 'Cash', DateTime.now()),
    );
    await jobs.save(edited, opened: first);
    expect(wallet(), 2);
    final back = book
        .walletHistory('c-1')
        .where((m) => m.kind == WalletMoveKind.debit)
        .single;
    expect(back.amount, 3);
    expect(back.reason, 'Points taken back: repair SO-a');
  });

  test('only moved from cash to UPI: no more points, none taken', () async {
    final first = await jobs.save(_job('a', advance: 500));
    final edited = first.copyWith(
      advanceMethod: 'UPI',
      payments: advanceAfterEdit(first, 500, 'UPI', DateTime.now()),
    );
    await jobs.save(edited, opened: first);
    expect(wallet(), 5);
    expect(
      book.walletHistory('c-1').where((m) => m.kind == WalletMoveKind.debit),
      isEmpty,
    );
  });

  test('returned unrepaired: a refund takes the points back, an advance '
      'kept as the fee keeps them', () async {
    await jobs.save(_job('a', advance: 500));
    await jobs.markReturned('a', reason: 'No parts');
    expect(wallet(), 0);

    book = InMemoryCustomerStore(
      seed: const [Customer(id: 'c-1', name: 'Anand', phone: '9876543210')],
    );
    jobs = InMemoryServiceStore(
      seed: const [],
      checklist: const [],
      counter: InMemoryCounter(),
      settings: settings,
      customers: book,
    );
    await jobs.save(_job('b', advance: 500));
    await jobs.markReturned('b', reason: 'Too costly', refundAdvance: false);
    expect(wallet(), 5);
  });

  test('points already spent stay, as on a cancelled bill', () async {
    await jobs.save(_job('a', advance: 500));
    await book.moveWallet(
      'c-1',
      const WalletMove(
        kind: WalletMoveKind.debit,
        amount: 5,
        reason: 'Spent on a bill',
      ),
    );
    expect(wallet(), 0);
    await jobs.markReturned('a', reason: 'No parts');
    // Refused, not taken below zero; the refund itself still went through.
    expect(wallet(), 0);
    expect(jobs.byId('a')!.status, 'Returned');
  });

  test('handed back on a bill: the advance counts once', () async {
    await jobs.save(_job('a', advance: 500, finalPrice: 1000));
    expect(wallet(), 5);
    // The bill leaves the advance out of its own points.
    const bill = Sale(
      id: 's-1',
      invoiceNumber: 'INV-1',
      customerId: 'c-1',
      items: [
        SaleItem(
          description: 'Repair',
          unitPrice: 1000,
          source: LineSource.repair,
          recordId: 'a',
          paidBefore: 500,
        ),
      ],
      amountPaid: 1000,
      advancePaysBill: true,
      status: SaleStatus.completed,
    );
    expect(bill.counterPaid, 500);
    await givePoints(customers: book, settings: _rules(), done: bill);
    await jobs.complete(
      'a',
      finalPrice: 1000,
      saleId: 's-1',
      saleNumber: 'INV-1',
      changeBack: 0,
    );
    // ₹1,000 paid in all: 10 points, the advance's 5 once.
    expect(wallet(), 10);
  });

  test('change from the advance given back on a bill takes its points',
      () async {
    await jobs.save(_job('a', advance: 500, finalPrice: 300));
    await jobs.complete(
      'a',
      finalPrice: 300,
      saleId: 's-1',
      saleNumber: 'INV-1',
      changeBack: 200,
    );
    // ₹300 kept: 3 points.
    expect(wallet(), 3);
  });

  test('the shop\'s own phone, no customer, money from before, or points '
      'off: nothing moves', () async {
    await jobs.save(_job('own', advance: 500, stockDeviceId: 'sh-1'));
    await jobs.save(
      _job('walk', advance: 500, customerId: null, phone: '9000099999'),
    );
    await jobs.save(
      _job('old', advance: 500, paidAt: DateTime(2026, 12, 20)),
    );
    expect(wallet(), 0);
    expect(book.walletHistory('c-1'), isEmpty);

    await settings.setRewards(every: 0, points: 1, value: 1);
    await jobs.save(_job('off', advance: 500));
    expect(wallet(), 0);
  });

  test('a job with the number of a customer in the book earns, as the form '
      'files a new customer just after its save', () async {
    final job = await jobs.save(_job('a', advance: 500, customerId: null));
    // Found by its number. Asked again, as the form does once it has filed
    // a new customer: nothing more.
    await giveRepairPoints(
      customers: book,
      settings: settings.settings,
      order: job,
    );
    await giveRepairPoints(
      customers: book,
      settings: settings.settings,
      order: job,
    );
    expect(wallet(), 5);
  });

  test('without internet, money given back that takes points waits; money '
      'taken does not', () async {
    await jobs.save(_job('a', advance: 500));
    ShopOnline.offline.value = true;
    await expectLater(
      jobs.markReturned('a', reason: 'No parts'),
      throwsA(isA<NeedsInternet>()),
    );
    // Nothing moved.
    expect(jobs.byId('a')!.status, 'In Progress');
    expect(wallet(), 5);
    await jobs.addAdvance('a', amount: 100);
    expect(wallet(), 6);
  });

  test('the sums: the most paid earns, what went back is taken back', () {
    final job = _job('a', advance: 500).copyWith(
      payments: [
        Collection(amount: 500, method: 'Cash', at: DateTime.now()),
        Collection(amount: -300, method: 'Cash', at: DateTime.now()),
      ],
    );
    final money = repairPointsMoney(job);
    expect(money.highest, 500);
    expect(money.kept, 200);
    final points = repairPoints(_rules(), job);
    expect(points.earned, 5);
    expect(points.back, 3);
    expect(
      repairPointsNeedInternet(_rules(), _job('a', advance: 500), job),
      isNotNull,
    );
    expect(
      repairPointsNeedInternet(_rules(), job, _job('a', advance: 500)),
      isNull,
    );
  });
}
