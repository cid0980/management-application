// A repair handed back on a bill (owner, 2026-12-24): the job is a line on
// the bill, the bill takes the money, and nothing is counted twice.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/bill_repairs.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/reports/profit.dart';
import 'package:fm_shop/domain/sales/repair_line.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/order_validation.dart';
import 'package:fm_shop/domain/service/service_order.dart';

const _checks = ['Display OK'];

ServiceOrder _job({
  num price = 2500,
  num advance = 500,
  num raw = 300,
  num outside = 200,
}) => ServiceOrder(
  id: 'job-1',
  orderNumber: 'JOB-1043',
  customerName: 'Ravi',
  customerPhone: '9444400001',
  customerId: 'c-1',
  brand: 'Samsung',
  model: 'A14',
  complaints: const ['Screen change'],
  estimatedPrice: price,
  finalPrice: price,
  advancePaid: advance,
  rawMaterialCost: raw,
  outsideLabourCost: outside,
  status: 'Ready',
  receivedAt: DateTime.now(),
  checklist: const {'display_ok': true},
);

const _glass = SaleItem(description: 'Tempered glass', unitPrice: 150);

Sale _bill(List<SaleItem> items, {num paid = 0, num billDiscount = 0}) =>
    Sale(
      id: 'bill-1',
      customerId: 'c-1',
      customerName: 'Ravi',
      customerPhone: '9444400001',
      items: items,
      paymentMethod: 'Cash',
      amountPaid: paid,
      paidBy: {if (paid > 0) 'Cash': paid},
      billDiscount: billDiscount,
    );

/// A job store whose hand-back always fails, as one that lost its
/// connection between the bill and the job would.
class _RefusingRepairs extends InMemoryServiceStore {
  _RefusingRepairs({super.seed, super.checklist});

  @override
  Future<CompletionCheck> complete(
    String id, {
    num? finalPrice,
    String method = 'Cash',
    String? changeMethod,
    num? paidNow,
    num walletUsed = 0,
    num discount = 0,
    String discountReason = '',
    String discountBy = '',
    String cardKind = '',
    num cardChargePct = 0,
    num splitCash = 0,
    String saleId = '',
    String saleNumber = '',
    num? changeBack,
  }) async => throw 'Could not save.';
}

void main() {
  group('a job the bill could not hand back is said (R-111)', () {
    test('its number comes back, and the bill reads as leaving it open',
        () async {
      final repairs = _RefusingRepairs(seed: [_job()], checklist: _checks);
      addTearDown(repairs.dispose);
      final sales = InMemorySalesStore(
        stock: InMemorySecondHandStore(seed: const []),
        products: InMemoryProductStore(seed: const []),
        customers: InMemoryCustomerStore(),
      );
      final outcome = await sales.completeSale(
        _bill([repairSaleLine(_job()), _glass], paid: 2650),
      );
      final done = outcome.sale!;
      expect(await handBackRepairsOnBill(repairs, done), ['JOB-1043']);
      expect(billLeftRepairOpen(done, repairs.byId('job-1')), isTrue);
      // Closed, or not on the bill, or no bill: nothing to say.
      expect(
        billLeftRepairOpen(
          done,
          repairs.byId('job-1')!.copyWith(status: 'Completed'),
        ),
        isFalse,
      );
      expect(billLeftRepairOpen(null, repairs.byId('job-1')), isFalse);
      expect(
        billLeftRepairOpen(done, ServiceOrder.fromMap('job-2', _job().toMap())),
        isFalse,
      );
    });
  });

  group('the repair line', () {
    test('carries the charge, the discount and the advance of the job', () {
      final line = repairSaleLine(_job());
      expect(line.isRepair, isTrue);
      expect(line.movesStock, isFalse);
      expect(line.recordId, 'job-1');
      expect(line.unitPrice, 2500);
      expect(line.paidBefore, 500);
      expect(line.effectiveQuantity, 1);
      expect(line.description, contains('JOB-1043'));
      expect(line.description, contains('Screen change'));
      // Kept on the bill as it was.
      final back = SaleItem.fromMap(line.toMap());
      expect(back.isRepair, isTrue);
      expect(back.paidBefore, 500);
    });

    test('the advance is paid before: in what is paid, never counter money', () {
      final line = repairSaleLine(_job());
      final bill = _bill([line, _glass], paid: 2650);
      expect(bill.total, 2650);
      expect(bill.repairAdvance, 500);
      // The form passes the advance in with the wallet.
      final pay = settleBill(
        total: bill.total,
        method: 'Cash',
        typed: '',
        wallet: bill.repairAdvance,
      );
      expect(pay.paidBy, {'Cash': 2150});
      expect(pay.amountPaid, 2650);
      final done = bill.copyWith(
        amountPaid: pay.amountPaid,
        paidBy: pay.paidBy,
      );
      expect(done.counterPaid, 2150);
      expect(done.balanceDue, 0);
      // Reports' takings leave the repair out; Home's the advance.
      expect(done.goodsTotal, 150);
      expect(done.takings, 2150);
    });

    test('an advance bigger than the charge is taken off only the repair', () {
      final line = repairSaleLine(_job(price: 300, advance: 500));
      final bill = _bill([line, _glass]);
      expect(bill.repairAdvance, 300);
      expect(repairAdvanceOf([line, _glass]), 300);
      // The other 200 goes back in cash.
      expect(repairChangeOf([line, _glass]), 200);
    });

    test('on a bill made now, the advance pays the rest of the bill first; '
        'only what is left is change (flow review 38)', () {
      final line = repairSaleLine(_job(price: 300, advance: 500));
      expect(repairAdvanceOf([line, _glass], wholeBill: true), 450);
      expect(repairChangeOf([line, _glass], wholeBill: true), 50);
      final bill = _bill([line, _glass]).copyWith(advancePaysBill: true);
      expect(bill.repairAdvance, 450);
      expect(bill.repairChange, 50);
      expect(repairChangeByJob(bill), {'job-1': 50});
      // Nothing left over: no change at all.
      const cover = SaleItem(description: 'Cover', unitPrice: 800);
      final more = _bill([line, cover]).copyWith(advancePaysBill: true);
      expect(more.repairAdvance, 500);
      expect(more.repairChange, 0);
      expect(repairChangeByJob(more), {'job-1': 0});
      // Kept on the bill as it was; a bill from before reads the old way.
      final back = Sale.fromMap(
        'b',
        bill.copyWith(repairChangeMethod: 'UPI').toMap(),
      );
      expect(back.advancePaysBill, isTrue);
      expect(back.repairChangeMethod, 'UPI');
      final old = Sale.fromMap('b', _bill([line, _glass]).toMap()
        ..remove('advancePaysBill'));
      expect(old.advancePaysBill, isFalse);
      expect(old.repairAdvance, 300);
    });

    test('a repaired phone needs its customer on the bill', () {
      final bill = Sale(
        id: 'x',
        items: [repairSaleLine(_job())],
        walkIn: true,
        paymentMethod: 'Cash',
      );
      expect(walkInRefusal(bill), WalkInRefusal.handset);
    });

    test('a discount on the whole bill shares onto the repair', () {
      final line = repairSaleLine(_job(price: 1000, advance: 0));
      const other = SaleItem(description: 'Cover', unitPrice: 1000);
      final bill = _bill([line, other], billDiscount: 200);
      final charge = repairChargeOnBill(bill, line);
      expect(charge.finalPrice, 900);
      expect(charge.discount, 100);
    });
  });

  group('completing the bill hands the phone back', () {
    late InMemoryServiceStore repairs;
    late InMemorySalesStore sales;

    setUp(() {
      repairs = InMemoryServiceStore(seed: [_job()], checklist: _checks);
      final customers = InMemoryCustomerStore();
      sales = InMemorySalesStore(
        stock: InMemorySecondHandStore(seed: const []),
        products: InMemoryProductStore(seed: const []),
        customers: customers,
      );
    });

    Future<Sale> finish(Sale bill) async {
      final outcome = await sales.completeSale(bill);
      expect(outcome.completed, isTrue);
      final done = outcome.sale!;
      expect(await handBackRepairsOnBill(repairs, done), isEmpty);
      return done;
    }

    test('the job is closed on the bill, with its charge and no money of its '
        'own', () async {
      final line = repairSaleLine(_job());
      final done = await finish(_bill([line, _glass], paid: 2650));
      final job = repairs.byId('job-1')!;
      expect(job.closed, isTrue);
      expect(job.onBill, isTrue);
      expect(job.saleId, done.id);
      expect(job.saleNumber, done.invoiceNumber);
      expect(job.finalPrice, 2500);
      expect(job.pickupPayment, isNull);
      expect(job.creditLeft, 0);
      expect(repairBalanceDue(job), 0);
      // A second run does nothing more.
      expect(await handBackRepairsOnBill(repairs, done), isEmpty);
      expect(repairs.byId('job-1')!.finalPrice, 2500);
      // Saved and read back.
      final back = ServiceOrder.fromMap(job.id, job.toMap());
      expect(back.saleId, done.id);
      expect(back.onBill, isTrue);
    });

    test('profit: the repair once, under repairs; the bill adds no repair '
        'money', () async {
      final line = repairSaleLine(_job());
      final done = await finish(_bill([line, _glass], paid: 2650));
      final today = DateRange.day(DateTime.now());
      final profit = buildProfit(
        range: today,
        sales: [done],
        orders: [repairs.byId('job-1')!],
        stock: const <SecondHandDevice>[],
        expenses: const <Expense>[],
      );
      // 2500 charged less 300 + 200 of costs.
      expect(profit.repairs, 2000);
      expect(profit.products.profit, 0);
    });

    test('cash book: the advance on its day and the bill\'s counter money, '
        'each once', () async {
      final line = repairSaleLine(_job());
      final done = await finish(
        _bill([line, _glass]).copyWith(
          amountPaid: 2650,
          paidBy: {'Cash': 2150},
        ),
      );
      final book = buildCashBook(
        range: DateRange.day(DateTime.now()),
        sales: [done],
        orders: [repairs.byId('job-1')!],
        stock: const <SecondHandDevice>[],
      );
      // 500 advance + 2150 at the counter: what the customer handed over.
      expect(book.moneyIn, 2650);
    });

    test('cancelling the bill opens the repair again', () async {
      final line = repairSaleLine(_job());
      final done = await finish(_bill([line, _glass], paid: 2650));
      await reopenRepairsOnBill(repairs, done);
      final job = repairs.byId('job-1')!;
      expect(job.closed, isFalse);
      expect(job.onBill, isFalse);
      expect(job.completedAt, isNull);
      expect(job.advancePaid, 500);
    });

    test('cancelling the bill takes its discount off the repair (flow '
        'review 17)', () async {
      repairs = InMemoryServiceStore(
        seed: [_job(price: 1000, advance: 0)],
        checklist: _checks,
      );
      final line = repairSaleLine(_job(price: 1000, advance: 0));
      const cover = SaleItem(description: 'Cover', unitPrice: 1000);
      final done = await finish(
        _bill([line, cover], paid: 1800, billDiscount: 200),
      );
      expect(repairs.byId('job-1')!.finalPrice, 900);
      expect(repairs.byId('job-1')!.discount, 100);
      final cancelled = done.copyWith(status: SaleStatus.cancelled);
      expect(repairsToReopen(cancelled, repairs.byId), hasLength(1));
      // A completed bill has nothing to open again.
      expect(repairsToReopen(done, repairs.byId), isEmpty);
      expect(await reopenRepairsOnBill(repairs, cancelled), isEmpty);
      final job = repairs.byId('job-1')!;
      expect(job.finalPrice, 1000);
      expect(job.discount, 0);
      expect(job.discountReason, '');
      expect(job.discountBy, '');
      // Opened again: nothing left for the waiting-bills step.
      expect(repairsToReopen(cancelled, repairs.byId), isEmpty);
      // The next bill starts at the full price, with no discount.
      final again = repairSaleLine(job);
      expect(again.unitPrice, 1000);
      expect(again.discount, 0);
    });

    test('the job gives back only what the bill did not take, the way '
        'tapped (flow review 38)', () async {
      repairs = InMemoryServiceStore(
        seed: [_job(price: 300, advance: 500)],
        checklist: _checks,
      );
      final line = repairSaleLine(_job(price: 300, advance: 500));
      final done = await finish(
        _bill([line, _glass]).copyWith(
          amountPaid: 450,
          paidBy: const {},
          advancePaysBill: true,
          repairChangeMethod: 'UPI',
        ),
      );
      expect(done.counterPaid, 0);
      final job = repairs.byId('job-1')!;
      final back = job.payments.where((p) => p.amount < 0).toList();
      expect(back, hasLength(1));
      expect(back.single.amount, -50);
      expect(back.single.method, 'UPI');
      expect(changeGivenBackOf(job), 50);
    });

    test('a job already handed back cannot go on a bill', () async {
      final line = repairSaleLine(_job());
      await finish(_bill([line], paid: 2000));
      expect(
        repairLineProblem(repairs.byId('job-1'), 'another-bill'),
        isNotNull,
      );
      expect(repairLineProblem(null, 'x'), isNotNull);
      expect(repairLineProblem(_job(), 'x'), isNull);
    });
  });
}
