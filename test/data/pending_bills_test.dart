import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/pending_bills.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

/// Settings whose "can reach the server" can be switched, as the real
/// store's does when the shop's wifi comes and goes.
class _Settings extends InMemorySettingsStore {
  bool _offline = true;

  @override
  bool get offline => _offline;

  set online(bool value) {
    _offline = !value;
    notifyListeners();
  }
}

/// Stock that has not finished loading until [loaded] is called, as the
/// real store is in the first moments after the app opens.
class _SlowStock extends InMemorySecondHandStore {
  bool _slow = true;

  @override
  bool get loading => _slow;

  void loaded() {
    _slow = false;
    notifyListeners();
  }
}

class _SlowProducts extends InMemoryProductStore {
  _SlowProducts() : super(seed: const []);

  bool _slow = true;

  @override
  bool get loading => _slow;

  void loaded() {
    _slow = false;
    notifyListeners();
  }
}

({InMemorySalesStore sales, _Settings settings}) _stores(Sale pending) {
  final stock = InMemorySecondHandStore();
  final products = InMemoryProductStore(seed: const []);
  final customers = InMemoryCustomerStore(seed: const []);
  final sales = InMemorySalesStore(
    seed: [pending],
    stock: stock,
    products: products,
    customers: customers,
  );
  final settings = _Settings();
  addTearDown(() {
    sales.dispose();
    stock.dispose();
    products.dispose();
    customers.dispose();
    settings.dispose();
  });
  return (sales: sales, settings: settings);
}

void main() {
  const cover = Sale(
    id: 'p-1',
    items: [SaleItem(description: 'Back cover', unitPrice: 300)],
    amountPaid: 300,
    pendingCompletion: true,
  );

  test('waits while offline, then completes the bill on its own', () async {
    final s = _stores(cover);
    final completer = PendingBillCompleter(
      sales: s.sales,
      settings: s.settings,
    );
    addTearDown(completer.dispose);
    await pumpEventQueue();
    expect(s.sales.byId('p-1')!.status, SaleStatus.draft);

    s.settings.online = true;
    await pumpEventQueue();
    final done = s.sales.byId('p-1')!;
    expect(done.status, SaleStatus.completed);
    expect(done.pendingCompletion, isFalse);
    expect(done.invoiceNumber, isNotEmpty);
  });

  test('waits while stock or products are still loading, so a bill is not '
      'marked "record is gone" (R-131)', () async {
    final stock = _SlowStock();
    final products = _SlowProducts();
    final customers = InMemoryCustomerStore(seed: const []);
    final sales = InMemorySalesStore(
      seed: [cover],
      stock: stock,
      products: products,
      customers: customers,
    );
    final settings = _Settings();
    final completer = PendingBillCompleter(
      sales: sales,
      settings: settings,
      stock: stock,
      products: products,
    );
    addTearDown(() {
      completer.dispose();
      sales.dispose();
      stock.dispose();
      products.dispose();
      customers.dispose();
      settings.dispose();
    });

    settings.online = true;
    await pumpEventQueue();
    expect(sales.byId('p-1')!.status, SaleStatus.draft);
    expect(sales.byId('p-1')!.pendingCompletion, isTrue);

    stock.loaded();
    await pumpEventQueue();
    expect(sales.byId('p-1')!.status, SaleStatus.draft);
    expect(sales.byId('p-1')!.pendingCompletion, isTrue);

    products.loaded();
    await pumpEventQueue();
    final done = sales.byId('p-1')!;
    expect(done.status, SaleStatus.completed);
    expect(done.autoCompleteProblem, isEmpty);
  });

  // Flow review 21: the money came in the day the bill was made, so that
  // is the day it is dated, numbered and counted on.
  test('a bill that waited overnight keeps the day it was made', () async {
    final made = DateTime.now().subtract(const Duration(days: 1));
    final s = _stores(cover.copyWith(pendingSince: made));
    final completer = PendingBillCompleter(
      sales: s.sales,
      settings: s.settings,
    );
    addTearDown(completer.dispose);
    s.settings.online = true;
    await pumpEventQueue();
    final done = s.sales.byId('p-1')!;
    expect(done.status, SaleStatus.completed);
    expect(done.completedAt, made);
    final ymd =
        '${made.year}${made.month.toString().padLeft(2, '0')}'
        '${made.day.toString().padLeft(2, '0')}';
    expect(done.invoiceNumber, contains(ymd));
  });

  test('pendingSince is kept on the record and can be cleared', () {
    final at = DateTime(2026, 12, 27, 19, 30);
    final kept = Sale.fromMap('p', cover.copyWith(pendingSince: at).toMap());
    expect(kept.pendingSince, at);
    expect(Sale.fromMap('p', cover.toMap()).pendingSince, isNull);
    expect(cover.toMap().containsKey('pendingSince'), isTrue);
    // A time after now (a phone's clock ahead) is not used.
    expect(
      cover
          .copyWith(pendingSince: DateTime.now().add(const Duration(hours: 1)))
          .madeOfflineAt(DateTime.now()),
      isNull,
    );
  });

  test('a phone sold elsewhere meanwhile is not sold twice', () async {
    // sh-3 in the seed stock is already sold.
    const handset = Sale(
      id: 'p-2',
      items: [
        SaleItem(
          description: 'Used handset',
          unitPrice: 9000,
          source: LineSource.secondHand,
          recordId: 'sh-3',
        ),
      ],
      amountPaid: 9000,
      pendingCompletion: true,
    );
    final s = _stores(handset);
    s.settings.online = true;
    final completer = PendingBillCompleter(
      sales: s.sales,
      settings: s.settings,
    );
    addTearDown(completer.dispose);
    await pumpEventQueue();
    final kept = s.sales.byId('p-2')!;
    expect(kept.status, SaleStatus.draft);
    expect(kept.pendingCompletion, isFalse);
    expect(kept.notes, contains('Not completed automatically'));
    // Kept on the bill too, so the list and the bill's page can say it.
    expect(kept.autoCompleteProblem, contains('already sold'));
    // Saved again from the form (Complete or Keep as draft), it is cleared.
    expect(
      Sale.fromMap('p-2', kept.copyWith(autoCompleteProblem: '').toMap())
          .autoCompleteProblem,
      '',
    );
  });

  test('a bill completed when the internet is back gets its wallet points, '
      'as the form said it would', () async {
    final stock = InMemorySecondHandStore();
    final products = InMemoryProductStore(seed: const []);
    final customers = InMemoryCustomerStore(
      seed: const [Customer(id: 'c-1', name: 'Anand', phone: '9876543210')],
    );
    final sales = InMemorySalesStore(
      seed: [
        const Sale(
          id: 'p-3',
          customerId: 'c-1',
          customerName: 'Anand',
          items: [SaleItem(description: 'Back cover', unitPrice: 300)],
          amountPaid: 300,
          paidBy: {'Cash': 300},
          pendingCompletion: true,
        ),
      ],
      stock: stock,
      products: products,
      customers: customers,
    );
    final settings = _Settings();
    // ₹1 for every ₹100 paid: ₹3 on a ₹300 bill.
    await settings.setRewards(every: 100, points: 1, value: 1);
    final completer = PendingBillCompleter(
      sales: sales,
      settings: settings,
      customers: customers,
    );
    addTearDown(() {
      completer.dispose();
      sales.dispose();
      stock.dispose();
      products.dispose();
      customers.dispose();
      settings.dispose();
    });
    await pumpEventQueue();
    expect(customers.byId('c-1')!.walletBalance, 0);

    settings.online = true;
    await pumpEventQueue();
    expect(sales.byId('p-3')!.status, SaleStatus.completed);
    expect(customers.byId('c-1')!.walletBalance, 3);
  });

  test('only drafts marked as waiting are picked up', () {
    expect(
      PendingBillCompleter.pendingIn([
        cover,
        cover.copyWith(pendingCompletion: false),
        cover.copyWith(status: SaleStatus.completed),
      ]),
      hasLength(1),
    );
  });
}
