// B-5, B-9, B-12: a bill that stops half way and is pressed again takes the
// stock, the wallet money and the points once.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/bill_points.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/customers/wallet.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/sales/due_payments.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

/// The invoice number, the last step but one, fails while [down].
class _Counter extends InMemoryCounter {
  bool down = false;

  @override
  Future<int> next(String key, {int start = 1}) {
    if (down) throw StateError('connection lost');
    return super.next(key, start: start);
  }
}

/// Points taken back is the last wallet step of a cancel; fails while [down].
class _Book extends InMemoryCustomerStore {
  _Book()
    : super(
        seed: const [
          Customer(
            id: 'c-1',
            name: 'Anand',
            phone: '9876543210',
            walletBalance: 500,
          ),
          Customer(
            id: 'c-2',
            name: 'Meena',
            phone: '9876543211',
            walletBalance: 500,
          ),
        ],
      );

  bool down = false;

  /// Only this line's answer is lost, when set.
  String? losing;

  @override
  Future<WalletMoveResult> moveWallet(String id, WalletMove move) async {
    final result = await super.moveWallet(id, move);
    // Written, but the answer never came back.
    if (down || (losing != null && move.onceKey == losing)) {
      throw StateError('connection lost');
    }
    return result;
  }
}

/// The stock as one of two tills sees it.
class _Stock extends InMemorySecondHandStore {
  _Stock({super.seed});

  /// Runs once, between this till's check and its sale.
  Future<void> Function()? otherTill;

  /// A phone sold too long ago to be loaded, until it is asked for.
  String? old;

  @override
  SecondHandDevice? byId(String id) => id == old ? null : super.byId(id);

  @override
  Future<SecondHandDevice?> fetchById(String id) {
    if (id == old) old = null;
    return super.fetchById(id);
  }

  @override
  Future<SecondHandDevice> markSold(
    String id, {
    required num soldPrice,
    String method = '',
    String note = '',
    String saleId = '',
    String buyerName = '',
    String buyerPhone = '',
    String buyerCustomerId = '',
    DateTime? soldAt,
  }) async {
    final first = otherTill;
    otherTill = null;
    await first?.call();
    return super.markSold(
      id,
      soldPrice: soldPrice,
      method: method,
      note: note,
      saleId: saleId,
      buyerName: buyerName,
      buyerPhone: buyerPhone,
      buyerCustomerId: buyerCustomerId,
      soldAt: soldAt,
    );
  }
}

void main() {
  late _Stock stock;
  late InMemoryProductStore products;
  late _Book book;
  late _Counter counter;
  late InMemorySalesStore sales;

  setUp(() {
    stock = _Stock(
      seed: const [
        SecondHandDevice(
          id: 'sh-1',
          brand: 'Vivo',
          model: 'Y21',
          askingPrice: 9000,
        ),
      ],
    );
    products = InMemoryProductStore(
      seed: const [
        Product(id: 'p-1', name: 'Glass', sellingPrice: 100, stockCount: 2),
      ],
    );
    book = _Book();
    counter = _Counter();
    sales = InMemorySalesStore(
      stock: stock,
      products: products,
      customers: book,
      counter: counter,
    );
  });
  tearDown(() {
    sales.dispose();
    stock.dispose();
    products.dispose();
    book.dispose();
  });

  num wallet(String id) => book.byId(id)!.walletBalance;
  int shelf() => products.byId('p-1')!.stockCount;

  SaleItem glass() => const SaleItem(
    description: 'Glass',
    unitPrice: 100,
    source: LineSource.product,
    recordId: 'p-1',
  );
  Sale bill({
    num used = 200,
    String customer = 'c-1',
    String id = 's-1',
  }) => Sale(
    id: id,
    customerId: customer,
    items: [
      const SaleItem(
        description: 'Vivo',
        unitPrice: 9000,
        source: LineSource.secondHand,
        recordId: 'sh-1',
      ),
      // Scanned twice: two lines, and the last two on the shelf.
      glass(),
      glass(),
    ],
    amountPaid: 9200,
    walletUsed: used,
  );

  test('two tills sell the same phone: the second is told, and takes nothing '
      '(R-99)', () async {
    stock.otherTill = () =>
        stock.markSold('sh-1', soldPrice: 8800, saleId: 's-9');
    final outcome = await sales.completeSale(bill());
    expect(outcome.completed, isFalse);
    expect(outcome.message, contains('already sold'));
    expect(stock.byId('sh-1')!.saleId, 's-9');
    expect(stock.byId('sh-1')!.soldPrice, 8800);
    expect(shelf(), 2);
    expect(wallet('c-1'), 500);
    expect(sales.byId('s-1')?.completed ?? false, isFalse);
  });

  test('a draft whose Complete stopped half way gives everything back when it '
      'is cancelled, after the app was closed too (R-100)', () async {
    counter.down = true;
    await expectLater(sales.completeSale(bill()), throwsStateError);
    expect(stock.byId('sh-1')!.isSold, isTrue);
    expect(shelf(), 0);
    expect(wallet('c-1'), 300);
    final again = InMemorySalesStore(
      stock: stock,
      products: products,
      customers: book,
      counter: counter,
    );
    addTearDown(again.dispose);
    await again.saveDraft(bill());
    await again.cancelSale('s-1', reason: 'changed mind', isAdmin: false);
    expect(stock.byId('sh-1')!.isSold, isFalse);
    expect(shelf(), 2);
    expect(wallet('c-1'), 500);
    // A draft that never took anything moves nothing.
    await again.saveDraft(bill(id: 's-2'));
    await again.cancelSale('s-2', reason: 'no', isAdmin: false);
    expect(shelf(), 2);
    expect(wallet('c-1'), 500);
  });

  test('cancelling a bill whose phone is not on this phone any more puts it '
      'back in stock (R-103)', () async {
    await sales.completeSale(bill());
    stock.old = 'sh-1';
    await sales.cancelSale('s-1', reason: 'came back', isAdmin: true);
    expect(stock.byId('sh-1')!.isSold, isFalse);
  });

  test('nothing is collected on a bill cancelled a moment ago (R-102)', () {
    final owed = bill(used: 0)
        .copyWith(status: SaleStatus.completed, amountPaid: 9000);
    expect(canCollect(owed, 200, isAdmin: true).isAllowed, isTrue);
    final gone = owed.copyWith(status: SaleStatus.cancelled);
    expect(canCollect(gone, 200, isAdmin: true).isAllowed, isFalse);
  });

  Future<void> failOnce(Sale sale) async {
    counter.down = true;
    await expectLater(sales.completeSale(sale), throwsStateError);
    counter.down = false;
  }

  test('completed again after stopping half way: all of it once', () async {
    await failOnce(bill());
    final done = await sales.completeSale(bill());
    expect(done.completed, isTrue, reason: done.message);
    expect(wallet('c-1'), 300);
    expect(shelf(), 0);
    expect(book.walletHistory('c-1'), hasLength(1));
  });

  test('changed before it is pressed again: only the difference', () async {
    await failOnce(bill());
    await sales.completeSale(bill(used: 50));
    expect(wallet('c-1'), 450);
  });

  test('no wallet, or another customer, the second time', () async {
    await failOnce(bill());
    await failOnce(bill(used: 0));
    expect(wallet('c-1'), 500);
    await failOnce(bill());
    await sales.completeSale(bill(customer: 'c-2'));
    expect(wallet('c-1'), 500);
    expect(wallet('c-2'), 300);
  });

  test('its points are given once, whoever gives them', () async {
    final done = (await sales.completeSale(bill())).sale!;
    final settings = ShopSettings(
      rewardEvery: 100,
      rewardPoints: 1,
      pointValue: 1,
    );
    final before = wallet('c-1');
    await givePoints(customers: book, settings: settings, done: done);
    await givePoints(customers: book, settings: settings, done: done);
    expect(wallet('c-1'), before + 90);
  });

  test('a cancel pressed again puts each thing back once', () async {
    await sales.completeSale(bill());
    book.down = true;
    await expectLater(
      sales.cancelSale(
        isAdmin: true,
        's-1',
        reason: 'x',
        refundMethod: 'Wallet',
      ),
      throwsStateError,
    );
    book.down = false;
    // Sold to somebody else before the cancel was pressed again.
    await stock.markSold('sh-1', soldPrice: 8000, saleId: 's-9');
    final gone = await sales.cancelSale(
      isAdmin: true,
      's-1',
      reason: 'x',
      refundMethod: 'Wallet',
    );
    expect(gone.status, SaleStatus.cancelled);
    expect(shelf(), 2);
    expect(wallet('c-1'), 500 + 9000);
    expect(stock.byId('sh-1')!.isSold, isTrue);
  });

  test('a line changed or taken off before it is pressed again', () async {
    await failOnce(bill());
    expect(shelf(), 0);
    expect(stock.byId('sh-1')!.isSold, isTrue);
    // One glass, no phone.
    final less = Sale(
      id: 's-1',
      customerId: 'c-1',
      items: [glass()],
      amountPaid: 100,
    );
    final done = await sales.completeSale(less);
    expect(done.completed, isTrue, reason: done.message);
    expect(shelf(), 1);
    expect(stock.byId('sh-1')!.isSold, isFalse);
    expect(wallet('c-1'), 500);
  });

  test('more pieces than the shelf has is still refused', () async {
    await failOnce(bill());
    final more = bill().copyWith(
      items: [glass().copyWith(quantity: 50)],
      amountPaid: 5000,
    );
    final outcome = await sales.completeSale(more);
    expect(outcome.completed, isFalse);
    expect(shelf(), 0);
  });

  test('a cancel pressed again with cash takes the wallet refund back, and '
      'the points come off once', () async {
    final done = (await sales.completeSale(bill())).sale!;
    await givePoints(
      customers: book,
      settings: ShopSettings(rewardEvery: 100, rewardPoints: 1, pointValue: 1),
      done: done,
    );
    expect(wallet('c-1'), 390);
    book.losing = walletPointsBackKey('s-1');
    await expectLater(
      sales.cancelSale(
        isAdmin: true,
        's-1',
        reason: 'x',
        refundMethod: 'Wallet',
      ),
      throwsStateError,
    );
    expect(wallet('c-1'), 500 + 9000);
    book.losing = null;
    await sales.cancelSale(
      isAdmin: true,
      's-1',
      reason: 'x',
      refundMethod: 'Cash',
    );
    // Only the wallet part of the bill is back; the rest went in cash.
    expect(wallet('c-1'), 500);
  });

  test('a bill cancelled on another phone is not completed', () async {
    await sales.saveDraft(bill());
    await sales.cancelSale(isAdmin: true, 's-1', reason: 'x');
    await expectLater(sales.completeSale(bill()), throwsA(isA<String>()));
    expect(shelf(), 2);
  });
}
