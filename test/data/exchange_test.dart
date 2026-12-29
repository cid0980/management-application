import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/bill_exchange.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/pending_bills.dart';
import 'package:fm_shop/data/printing/documents.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/reports/sales_breakdown.dart';
import 'package:fm_shop/domain/reports/seller_payments.dart';
import 'package:fm_shop/domain/sales/exchange.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

/// A PHONE GIVEN IN EXCHANGE (owner, 2026-12-29): its price comes off what
/// the customer pays, as a payment, and the two records agree.
void main() {
  final today = DateTime.now();

  SecondHandDevice phone(
    String id, {
    num price = 8000,
    List<SellerPayment>? paid = const [],
    String status = kAvailable,
  }) => SecondHandDevice(
    id: id,
    brand: 'Redmi',
    model: 'Note 12',
    imei: '354879104523681',
    status: status,
    purchasePrice: price,
    askingPrice: price + 2000,
    sellerName: 'Ramesh K',
    sellerPhone: '9876543210',
    sellerCustomerId: 'c-1',
    sellerPayments: paid,
    purchasedAt: today,
  );

  ({
    InMemorySecondHandStore stock,
    InMemoryCustomerStore customers,
    InMemoryProductStore products,
    InMemorySalesStore sales,
  })
  stores({
    num oldPrice = 8000,
    List<SellerPayment>? paid = const [],
    Sale? seed,
  }) {
    final stock = InMemorySecondHandStore(
      seed: [
        phone('old', price: oldPrice, paid: paid),
        phone('new', price: 15000, paid: null).copyWith(
          askingPrice: 20000,
          // Bought and paid for long before.
          purchasedAt: DateTime(2026, 1, 5),
        ),
      ],
    );
    final customers = InMemoryCustomerStore(
      seed: [const Customer(id: 'c-1', name: 'Ramesh K', phone: '9876543210')],
    );
    final products = InMemoryProductStore(seed: const []);
    final sales = InMemorySalesStore(
      stock: stock,
      products: products,
      customers: customers,
      seed: [?seed],
    );
    addTearDown(() {
      sales.dispose();
      stock.dispose();
      products.dispose();
      customers.dispose();
    });
    return (
      stock: stock,
      customers: customers,
      products: products,
      sales: sales,
    );
  }

  Sale bill({num value = 8000, num paid = 20000, String extraWay = ''}) => Sale(
    id: 's-1',
    customerId: 'c-1',
    customerName: 'Ramesh K',
    customerPhone: '9876543210',
    items: const [
      SaleItem(
        description: 'Galaxy A54',
        unitPrice: 20000,
        source: LineSource.secondHand,
        recordId: 'new',
      ),
    ],
    amountPaid: paid,
    // As the form saves it: only what was taken at the counter.
    paidBy: {if (paid > value) 'Cash': paid - value},
    exchange: ExchangePhone(
      phoneId: 'old',
      title: 'Redmi Note 12',
      value: value,
      extraWay: extraWay,
    ),
  );

  test('the total stays, the customer pays the rest, and only that is '
      'counter money', () {
    final s = bill();
    expect(s.total, 20000);
    expect(s.exchangePays, 8000);
    expect(s.exchangeExtra, 0);
    expect(s.counterPaid, 12000);
    expect(s.balanceDue, 0);
    expect(validateSale(s).errors, isEmpty);
    // Part paid: the rest is owed, less the old phone.
    expect(bill(paid: 13000).balanceDue, 7000);
    expect(bill(paid: 13000).counterPaid, 5000);
    // Worth more than the bill: the rest goes to them.
    final more = bill(value: 25000, extraWay: 'Cash');
    expect(more.exchangePays, 20000);
    expect(more.exchangeExtra, 5000);
    expect(more.counterPaid, 0);
    expect(more.paymentLabel, kExchangeWay);
  });

  test('it is saved, loads back, clears, and an old bill still opens', () {
    final s = Sale.fromMap('s-1', bill(extraWay: 'UPI').toMap());
    expect(s.exchange!.phoneId, 'old');
    expect(s.exchange!.title, 'Redmi Note 12');
    expect(s.exchange!.value, 8000);
    expect(s.exchange!.extraWay, 'UPI');
    // Written as null, so taking it off a draft clears it.
    const none = Sale(id: 'x', items: []);
    expect(none.toMap().containsKey('exchange'), isTrue);
    expect(Sale.fromMap('x', none.toMap()).exchange, isNull);
    expect(
      Sale.fromMap('x', none.toMap()..remove('exchange')).exchange,
      isNull,
    );
  });

  test('wallet and old phone together cannot be more than the bill', () {
    final errors = validateSale(bill().copyWith(walletUsed: 13000));
    expect(
      errors.errors['walletUsed'],
      'The wallet and the old phone come to more than the bill',
    );
  });

  test(
    'completing pays for the old phone; asked twice, nothing moves twice',
    () async {
      final s = stores();
      expect(s.stock.byId('old')!.owedToSeller, 8000);
      final done = (await s.sales.completeSale(bill())).sale!;
      await settleExchange(s.stock, s.customers, done);
      await settleExchange(s.stock, s.customers, done);
      final old = s.stock.byId('old')!;
      expect(old.owedToSeller, 0);
      expect(old.paymentsToSeller, hasLength(1));
      expect(old.paymentsToSeller.single.method, kExchangeWay);
      expect(old.exchangeSaleId, 's-1');
      expect(old.isSellable, isTrue);
      // It stays so through a save and a load.
      final again = SecondHandDevice.fromMap('old', old.toMap());
      expect(again.exchangeSaleId, 's-1');
      // No money went out for it, and the report says what it paid.
      final range = DateRange(today, today);
      expect(sellerPaymentsIn(s.stock.devices, range).total, 0);
      final split = paymentSplit([done], range);
      expect(split.exchange, 8000);
      expect(split.methods.fold<num>(0, (t, m) => t + m.collected), 12000);
      expect(
        billPaymentLines(done),
        contains(('Exchange: Redmi Note 12', '₹8,000')),
      );
    },
  );

  test('worth more than the bill: the extra is money out by its way', () async {
    final s = stores(oldPrice: 25000);
    final done = (await s.sales.completeSale(
      bill(value: 25000, extraWay: 'UPI'),
    )).sale!;
    await settleExchange(s.stock, s.customers, done);
    expect(s.stock.byId('old')!.owedToSeller, 0);
    expect(
      sellerPaymentsIn(s.stock.devices, DateRange(today, today)).total,
      5000,
    );
  });

  test(
    'the extra on the wallet: once, and back when it is cancelled',
    () async {
      final s = stores(oldPrice: 25000);
      final done = (await s.sales.completeSale(
        bill(value: 25000, extraWay: kWalletWay),
      )).sale!;
      await settleExchange(s.stock, s.customers, done);
      await settleExchange(s.stock, s.customers, done);
      expect(s.customers.byId('c-1')!.walletBalance, 5000);
      // Credit, not cash.
      expect(
        sellerPaymentsIn(s.stock.devices, DateRange(today, today)).total,
        0,
      );
      final gone = await s.sales.cancelSale(
        's-1',
        reason: 'returned',
        isAdmin: true,
        oldPhone: kExchangeReturned,
      );
      await settleExchange(s.stock, s.customers, gone);
      expect(s.customers.byId('c-1')!.walletBalance, 0);
    },
  );

  test(
    'an old phone paid for some other way, or gone, stops the bill',
    () async {
      final paid = stores(
        paid: [SellerPayment(amount: 3000, method: 'Cash', at: today)],
      );
      final no = await paid.sales.completeSale(bill());
      expect(no.sale, isNull);
      expect(no.unavailable.single.item.description, 'Redmi Note 12');
      expect(paid.stock.byId('new')!.isSold, isFalse);

      final gone = stores();
      final s = bill().copyWith(
        exchange: const ExchangePhone(phoneId: 'nope', title: 'X', value: 1),
      );
      expect((await gone.sales.completeSale(s)).sale, isNull);
    },
  );

  test('cancelled, shop keeps it: its price is owed again', () async {
    final s = stores();
    final done = (await s.sales.completeSale(bill())).sale!;
    await settleExchange(s.stock, s.customers, done);
    final gone = await s.sales.cancelSale(
      's-1',
      reason: 'returned',
      isAdmin: true,
      oldPhone: kExchangeKept,
    );
    await settleExchange(s.stock, s.customers, gone);
    final old = s.stock.byId('old')!;
    expect(gone.exchange!.onCancel, kExchangeKept);
    expect(gone.refund!.amount, 12000);
    expect(old.owedToSeller, 8000);
    expect(old.isSold, isFalse);
    expect(exchangeUnsettled(gone, old), isFalse);
  });

  test(
    'cancelled, given back: out of the shop, never counted as sold',
    () async {
      final s = stores();
      final done = (await s.sales.completeSale(bill())).sale!;
      await settleExchange(s.stock, s.customers, done);
      final gone = await s.sales.cancelSale(
        's-1',
        reason: 'returned',
        isAdmin: true,
        oldPhone: kExchangeReturned,
      );
      await settleExchange(s.stock, s.customers, gone);
      final old = SecondHandDevice.fromMap('old', s.stock.byId('old')!.toMap());
      expect(old.givenBack, isTrue);
      expect(old.isSellable, isFalse);
      expect(old.owedToSeller, 0);
      expect(old.soldAt, isNull);
      expect(exchangeUnsettled(gone, old), isFalse);
    },
  );

  test('sold on already, it cannot go back', () async {
    final s = stores();
    final done = (await s.sales.completeSale(bill())).sale!;
    await settleExchange(s.stock, s.customers, done);
    await s.stock.markSold('old', soldPrice: 10000, method: 'Cash');
    await expectLater(
      s.sales.cancelSale(
        's-1',
        reason: 'returned',
        isAdmin: true,
        oldPhone: kExchangeReturned,
      ),
      throwsA(contains('not in the shop any more')),
    );
    expect(s.sales.byId('s-1')!.completed, isTrue);
  });

  test('left half done by a lost connection, it is settled later', () async {
    final s = stores();
    await s.sales.completeSale(bill());
    expect(s.stock.byId('old')!.owedToSeller, 8000);
    final settings = InMemorySettingsStore();
    addTearDown(settings.dispose);
    final completer = PendingBillCompleter(
      sales: s.sales,
      settings: settings,
      stock: s.stock,
      products: s.products,
      customers: s.customers,
    );
    addTearDown(completer.dispose);
    await pumpEventQueue();
    expect(s.stock.byId('old')!.owedToSeller, 0);
  });
}
