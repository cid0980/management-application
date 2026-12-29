import 'package:flutter/widgets.dart';

import '../domain/common/form_draft.dart';
import '../domain/inventory/second_hand_device.dart';
import '../domain/inventory/stock_state.dart';
import '../domain/labels/label_target.dart';
import '../domain/ratings/rating.dart';
import '../domain/ratings/rating_parts.dart';
import '../domain/ratings/rating_rewards.dart';
import '../domain/settings/rating_reward_rates.dart';
import '../domain/settings/shop_settings.dart';
import '../domain/sales/sale.dart';
import '../domain/service/service_order.dart';
import '../domain/sales/sale_item.dart';
import 'customer_repository.dart';
import 'enquiry_repository.dart';
import 'expense_repository.dart';
import 'supplier_repository.dart';
import '../domain/suppliers/supplier_purchase.dart';
import 'label_repository.dart';
import 'photo_uploader.dart';
import 'print_server.dart';
import 'product_repository.dart';
import 'rating_repository.dart';
import 'sales_repository.dart';
import 'second_hand_repository.dart';
import 'service_repository.dart';
import 'settings_repository.dart';
import 'task_repository.dart';

/// PRACTICE DATA FOR THE TOUR
///
/// While the app tour runs, every screen reads and writes these instead of
/// the shop's own records: a few made-up customers, repairs, phones, bills
/// and products, all held in the phone's memory. The tour types into the
/// forms and may press their buttons; whatever it does lands here and is
/// thrown away when the tour ends. Nothing reaches the shop's database, the
/// printer, the photo store or the saved drafts.
class DemoStores {
  DemoStores._({
    required this.settings,
    required this.secondHand,
    required this.customers,
    required this.service,
    required this.products,
    required this.enquiries,
    required this.tasks,
    required this.expenses,
    required this.suppliers,
    required this.sales,
    required this.labels,
    required this.ratings,
  });

  /// [sampleHome] adds what Home's design needs to be seen full: phones ready
  /// for pickup (swipe them to call), a repair already paid up, and a late
  /// one with a technician. Only the `SAMPLE_HOME` build uses it.
  factory DemoStores.create({bool sampleHome = false}) {
    final settings = InMemorySettingsStore(
      // Reward amounts, so the wallets have something in them.
      seed: sampleHome
          ? ShopSettings.initial().copyWith(
              ratingRewards: [
                RatingRewardRates(
                  from: DateTime.now().subtract(const Duration(days: 30)),
                  amounts: const [0, 0, 0, 20, 50],
                ),
              ],
            )
          : null,
    );
    final secondHand = InMemorySecondHandStore(
      seed: sampleHome
          ? [
              ...InMemorySecondHandStore().devices,
              ..._samplePhones(DateTime.now()),
            ]
          : null,
    );
    final customers = InMemoryCustomerStore();
    final service = InMemoryServiceStore(
      settings: settings,
      customers: customers,
    );
    final products = InMemoryProductStore();
    final now = DateTime.now();
    if (sampleHome) _sampleHomeRepairs(service, now);
    DateTime at(int h) => DateTime(now.year, now.month, now.day, h);
    Sale bill(
      String id,
      String no,
      String what,
      num price,
      String method, {
      num? paid,
      String name = '',
      String phone = '',
      int h = 11,
      String soldBy = '',
    }) => Sale(
      soldBy: soldBy,
      id: id,
      invoiceNumber: no,
      customerName: name,
      customerPhone: phone,
      items: [SaleItem(description: what, unitPrice: price)],
      paymentMethod: method,
      amountPaid: paid ?? price,
      status: SaleStatus.completed,
      completedAt: at(h),
    );
    final sales = InMemorySalesStore(
      stock: secondHand,
      products: products,
      customers: customers,
      seed: [
        bill(
          'demo-s1',
          'INV-001',
          'Samsung Galaxy A54 8/128',
          18500,
          'UPI',
          name: 'Ramesh K',
          phone: '9876543210',
          h: 11,
          soldBy: sampleHome ? 'Selvi' : '',
        ),
        bill('demo-s2', 'INV-002', 'Tempered glass', 250, 'Cash', h: 13),
        bill(
          'demo-s3',
          'INV-003',
          'Vivo Y21 4/64',
          9500,
          'Cash',
          paid: 6000,
          name: 'Anand M',
          phone: '9988776655',
          h: 15,
        ),
        Sale(
          id: 'demo-s4',
          customerName: 'Priya S',
          customerPhone: '9123456780',
          items: const [SaleItem(description: 'Back cover', unitPrice: 300)],
        ),
      ],
    );
    final labels = InMemoryLabelStore(
      targets: {
        LabelTargetKind.secondHand: LabelTargetBinding(
          snapshot: secondHand.labelSnapshot,
          attach: (id, number) => secondHand.attachLabel(id, number),
        ),
        LabelTargetKind.service: LabelTargetBinding(
          snapshot: service.labelSnapshot,
          attach: (_, _) async => null,
        ),
        LabelTargetKind.sale: LabelTargetBinding(
          snapshot: sales.labelSnapshot,
          attach: (_, _) async => null,
        ),
        LabelTargetKind.product: LabelTargetBinding(
          snapshot: products.labelSnapshot,
          attach: (id, number) => products.attachLabel(id, number),
        ),
      },
    );
    return DemoStores._(
      settings: settings,
      secondHand: secondHand,
      customers: customers,
      service: service,
      products: products,
      enquiries: InMemoryEnquiryStore(),
      tasks: InMemoryTaskStore(),
      expenses: InMemoryExpenseStore(),
      // One supplier part-paid, so the Suppliers tour has a balance to show.
      suppliers: InMemorySupplierStore(
        seed: [
          SupplierPurchase(
            id: 'sup-demo-1',
            supplier: 'Ritchie Mobiles',
            amount: 12000,
            boughtAt: DateTime.now().subtract(const Duration(days: 4)),
            invoiceNo: 'RM-2041',
            productName: 'Tempered glass × 100',
            payments: [
              SupplierPayment(
                amount: 5000,
                method: 'UPI',
                at: DateTime.now().subtract(const Duration(days: 4)),
              ),
            ],
          ),
        ],
      ),
      sales: sales,
      labels: labels,
      // A few answered ratings, so the Ratings tour has a score to show.
      ratings: InMemoryRatingStore(
        seed: [
          Rating(
            token: 'demo-r1',
            shopId: 'local',
            orderId: 'so-3',
            orderNumber: 'SO-DEMO-003',
            device: 'Redmi Note 12',
            customerFirstName: 'Priya',
            createdAt: now.subtract(const Duration(days: 3)),
            stars: 5,
            comment: 'Quick and honest',
            ratedAt: now.subtract(const Duration(days: 2)),
            partStars: const {
              RatingPart.who: 5,
              RatingPart.repair: 5,
              RatingPart.time: 4,
            },
            picked: const ['who/high/@friendly', 'repair/high/@works'],
          ),
          Rating(
            token: 'demo-r2',
            shopId: 'local',
            orderId: 'so-4',
            orderNumber: 'SO-DEMO-004',
            device: 'Vivo Y21',
            customerFirstName: 'Karthik',
            createdAt: now.subtract(const Duration(days: 6)),
            stars: 4,
            ratedAt: now.subtract(const Duration(days: 5)),
            partStars: const {RatingPart.repair: 4, RatingPart.time: 2},
            picked: const ['time/low/@slow'],
          ),
          if (sampleHome)
            Rating(
              token: 'demo-r3',
              shopId: 'local',
              orderId: '',
              saleId: 'demo-s1',
              orderNumber: 'INV-001',
              device: 'Samsung Galaxy A54 8/128',
              customerFirstName: 'Ramesh',
              createdAt: now.subtract(const Duration(hours: 5)),
              stars: 5,
              ratedAt: now.subtract(const Duration(hours: 4)),
              partStars: const {RatingPart.who: 5},
              picked: const ['who/high/@friendly'],
            ),
        ],
        payouts: [
          if (sampleHome)
            RewardPayout(
              id: 'demo-pay1',
              staffKey: 'name:mani',
              staffName: 'Mani',
              amount: 20,
              at: now.subtract(const Duration(days: 1)),
              method: 'Cash',
            ),
        ],
      ),
    );
  }

  final InMemorySettingsStore settings;
  final InMemorySecondHandStore secondHand;
  final InMemoryCustomerStore customers;
  final InMemoryServiceStore service;
  final InMemoryProductStore products;
  final InMemoryEnquiryStore enquiries;
  final InMemoryTaskStore tasks;
  final InMemoryExpenseStore expenses;
  final InMemorySupplierStore suppliers;
  final InMemorySalesStore sales;
  final InMemoryLabelStore labels;
  final InMemoryRatingStore ratings;

  /// Drafts stay in memory: a half-typed tour form must not come back in
  /// the real form tomorrow.
  final DraftStore drafts = InMemoryDraftStore();

  /// Labels "print" nowhere.
  final PrintServer printer = RecordingPrintServer();

  /// No photos are taken or uploaded in a tour.
  final PhotoUploader photos = const NoPhotoUploader();

  void dispose() {
    for (final store in <ChangeNotifier>[
      settings,
      secondHand,
      customers,
      service,
      products,
      enquiries,
      tasks,
      expenses,
      suppliers,
      sales,
      labels,
      ratings,
    ]) {
      store.dispose();
    }
  }
}

/// Whether the app is showing practice data for a tour. main.dart gives the
/// screens [demo]'s stores while it is on, the shop's own when it is off.
class TourSandbox extends ChangeNotifier {
  DemoStores? _demo;

  DemoStores? get demo => _demo;
  bool get active => _demo != null;

  /// Fresh practice data, so every tour starts from the same records.
  void enter({bool sampleHome = false}) {
    if (_demo != null) return;
    _demo = DemoStores.create(sampleHome: sampleHome);
    notifyListeners();
  }

  /// Back to the shop's own records. The practice data is thrown away once
  /// no screen is using it any more.
  void exit() {
    final old = _demo;
    if (old == null) return;
    // The SAMPLE_HOME preview has no shop to go back to: it gets its sample
    // records again, fresh. Every other build goes back to the shop's own.
    _demo = const bool.fromEnvironment('SAMPLE_HOME')
        ? DemoStores.create(sampleHome: true)
        : null;
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }
}

/// Enough phones for Mobiles to scroll, one of every grade.
List<SecondHandDevice> _samplePhones(DateTime now) => [
  for (final (i, (brand, model, variant, colour, grade, paid, asking))
      in const [
        ('Apple', 'iPhone 12', '128GB', 'Blue', 'A', 24000, 29500),
        ('OnePlus', 'Nord CE 3', '8/128', 'Grey', 'B', 12500, 15500),
        ('Realme', 'C55', '6/128', 'Sunshower', 'B', 6000, 8200),
        ('Samsung', 'Galaxy M14', '4/128', 'Silver', 'C', 5200, 7500),
        ('Oppo', 'A17', '4/64', 'Lake Blue', 'D', 2800, 4500),
        ('Vivo', 'T2x', '6/128', 'Black', 'A', 8000, 10800),
      ].indexed)
    SecondHandDevice(
      id: 'sample-phone-$i',
      brand: brand,
      model: model,
      variant: variant,
      colour: colour,
      status: kAvailable,
      grade: grade,
      purchasePrice: paid,
      askingPrice: asking,
      sellerName: 'Ramesh K',
      sellerPhone: '9876543210',
      purchasedAt: now.subtract(Duration(days: 2 + i * 3)),
      createdAt: now.subtract(Duration(days: 2 + i * 3)),
    ),
];

/// Extra practice repairs for a look at the whole Home page.
void _sampleHomeRepairs(InMemoryServiceStore service, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  ServiceOrder job(
    String id,
    String brand,
    String model,
    String who,
    String phone,
    String status, {
    String complaint = 'Display broken',
    num price = 1800,
    num advance = 0,
    String tech = 'Mani',
    DateTime? due,
    DateTime? done,
  }) => ServiceOrder(
    id: id,
    customerName: who,
    customerPhone: phone,
    brand: brand,
    model: model,
    complaints: [complaint],
    estimatedPrice: price,
    advancePaid: advance,
    status: status,
    technician: tech,
    receivedAt: today.subtract(const Duration(days: 3)),
    expectedCompletionAt: due,
    completedAt: done,
    createdAt: today.subtract(const Duration(days: 3)),
  );
  for (final o in [
    job(
      'demo-r1',
      'Vivo',
      'Y20',
      'Karthik',
      '9876501234',
      'Ready',
      price: 1200,
      advance: 1200,
      done: now.subtract(const Duration(hours: 2)),
    ),
    job(
      'demo-r2',
      'Apple',
      'iPhone 11',
      'Meena',
      '9876505678',
      'Ready',
      complaint: 'Battery draining',
      price: 3200,
      advance: 1000,
      done: today.subtract(const Duration(days: 1)),
    ),
    job(
      'demo-r3',
      'Realme',
      'C55',
      'Suresh P',
      '9876509999',
      'In Progress',
      price: 900,
      advance: 900,
      due: today.add(const Duration(hours: 19)),
    ),
  ]) {
    service.save(o);
  }
}
