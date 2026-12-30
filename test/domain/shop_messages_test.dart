// THE ASSISTANT'S MESSAGES
//
// Every message is a fixed rule over the shop's records, and every number in
// it must be the number the page it opens shows: these tests put the same
// records through the assistant and through the function that page uses,
// and check they agree.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/assistant/shop_messages.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/seller_dues.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/ratings/rating_rewards.dart';
import 'package:fm_shop/domain/reports/profit.dart';
import 'package:fm_shop/domain/sales/due_payments.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/repair_dues.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

final _now = DateTime(2026, 12, 22, 18);

ServiceOrder _job(
  String id, {
  String status = 'In Progress',
  String name = 'Ravi',
  String phone = '9876543210',
  String? customerId = 'c-ravi',
  DateTime? due,
  num creditLeft = 0,
  DateTime? completedAt,
  String outsideBy = '',
  num outsideCost = 0,
}) => ServiceOrder(
  id: id,
  orderNumber: 'RO-$id',
  customerId: customerId,
  customerName: name,
  customerPhone: phone,
  brand: 'Redmi',
  model: 'Note 12',
  status: status,
  expectedCompletionAt: due,
  creditLeft: creditLeft,
  completedAt: completedAt,
  outsideLabourBy: outsideBy,
  outsideLabourCost: outsideCost,
  receivedAt: DateTime(2026, 12, 20),
);

Sale _bill(String id, {num owed = 0, num total = 1000, String name = 'Ravi'}) =>
    Sale(
      id: id,
      invoiceNumber: 'INV-$id',
      customerId: 'c-ravi',
      customerName: name,
      customerPhone: '9876543210',
      items: [SaleItem(description: 'Cover', unitPrice: total)],
      paymentMethod: 'Cash',
      amountPaid: total - owed,
      status: SaleStatus.completed,
      completedAt: DateTime(2026, 12, 10),
    );

List<Need> _needs(List<ShopMessage> m) => [for (final x in m) x.need];

void main() {
  test('a ready repair is told by name, with Hand over, and up to three '
      'one by one', () {
    final orders = [
      _job('r1', status: 'Ready', completedAt: DateTime(2026, 12, 21)),
    ];
    final m = shopMessages(now: _now, isAdmin: false, orders: orders);
    final ready = m.singleWhere((x) => x.need == Need.readyRepair);
    expect(ready.who!.label, 'Ravi');
    expect(ready.what!.label, 'Redmi Note 12');
    expect(ready.what!.route, '/service/r1');
    expect(ready.act, NextAct.handOver);

    final many = [
      for (var i = 0; i < 5; i++)
        _job('r$i', status: 'Ready', completedAt: DateTime(2026, 12, 21)),
    ];
    final m2 = shopMessages(now: _now, isAdmin: false, orders: many);
    final all = m2.singleWhere((x) => x.need == Need.readyRepairs);
    expect(all.count, 5);
    expect(all.route, '/service?tab=Ready');
  });

  test('a late repair says how many days late, and comes first', () {
    final orders = [
      _job('late', due: DateTime(2026, 12, 20, 12)),
      _job('ready', status: 'Ready', completedAt: DateTime(2026, 12, 21)),
    ];
    final m = shopMessages(now: _now, isAdmin: false, orders: orders);
    expect(m.first.need, Need.lateRepair);
    expect(m.first.days, 2);
  });

  test('repairs waiting on the customer, on parts and with an outside '
      'person each have a message', () {
    final orders = [
      _job('a', status: 'Awaiting Customer Approval'),
      _job('p', status: 'Parts Awaiting'),
      _job('o', outsideBy: 'Selvam'),
    ];
    final m = shopMessages(
      now: _now,
      isAdmin: false,
      orders: orders,
      labourPhone: (n) => n == 'Selvam' ? '9000000001' : '',
    );
    expect(
      _needs(m),
      containsAll([
        Need.awaitingApproval,
        Need.partsAwaiting,
        Need.withOutside,
      ]),
    );
    final outside = m.singleWhere((x) => x.need == Need.withOutside);
    expect(outside.who!.label, 'Selvam');
    expect(outside.who!.phone, '9000000001');
    expect(
      m.singleWhere((x) => x.need == Need.awaitingApproval).act,
      NextAct.call,
    );
  });

  test('what customers owe matches the Due payments total, bills and '
      'repairs together under one person', () {
    final sales = [_bill('b1', owed: 700)];
    final orders = [
      _job(
        'd1',
        status: 'Completed',
        creditLeft: 500,
        completedAt: DateTime(2026, 12, 15),
      ),
      _job(
        'd2',
        status: 'Completed',
        name: 'Sita',
        phone: '9876500000',
        customerId: 'c-sita',
        creditLeft: 300,
        completedAt: DateTime(2026, 12, 15),
      ),
    ];
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      sales: sales,
      orders: orders,
    );
    final owes = [
      for (final x in m)
        if (x.need == Need.customerOwes) x,
    ];
    expect(owes.map((x) => x.who!.label), ['Ravi', 'Sita']);
    expect(owes.first.amount, 1200);
    expect(owes.first.act, NextAct.collect);
    // Collect takes the same bills and repairs the Due payments page does.
    expect(owes.first.owed!.sales.single.id, 'b1');
    expect(owes.first.owed!.orders.single.id, 'd1');
    final total = combinedDues(dueAccounts(sales), repairDueAccounts(orders));
    expect(owes.fold<num>(0, (t, x) => t + x.amount), total.total);
  });

  test('staff never see money: no dues, no sellers, no profit', () {
    final sales = [_bill('b1', owed: 700)];
    final m = shopMessages(now: _now, isAdmin: false, sales: sales);
    expect(_needs(m), isNot(contains(Need.customerOwes)));
    expect(_needs(m), isNot(contains(Need.profitToday)));
  });

  test('more than three people owing: the rest are added up in one line', () {
    final orders = [
      for (var i = 0; i < 5; i++)
        _job(
          'd$i',
          status: 'Completed',
          name: 'P$i',
          phone: '98765000$i$i',
          customerId: 'c$i',
          creditLeft: 100 * (i + 1),
          completedAt: DateTime(2026, 12, 15),
        ),
    ];
    final m = shopMessages(now: _now, isAdmin: true, orders: orders);
    expect(m.where((x) => x.need == Need.customerOwes), hasLength(3));
    final more = m.singleWhere((x) => x.need == Need.moreCustomersOwe);
    expect(more.count, 2);
    expect(more.amount, 100 + 200);
  });

  test('what the shop owes a seller is the Owed to sellers figure', () {
    final phone = SecondHandDevice(
      id: 'a14',
      brand: 'Samsung',
      model: 'Galaxy A14',
      status: kAvailable,
      purchasePrice: 25000,
      askingPrice: 30000,
      sellerName: 'Kumar',
      sellerPhone: '9876511111',
      purchasedAt: DateTime(2026, 12, 20),
      sellerPayments: [
        SellerPayment(
          amount: 15000,
          method: 'Cash',
          at: DateTime(2026, 12, 20),
        ),
      ],
    );
    final m = shopMessages(now: _now, isAdmin: true, stock: [phone]);
    final s = m.singleWhere((x) => x.need == Need.sellerOwed);
    expect(s.amount, sellerDues([phone]).single.owed);
    expect(s.amount, 10000);
    expect(s.who!.label, 'Kumar');
    expect(s.what!.route, '/inventory/second-hand/a14');
  });

  test('outside labour and suppliers owed are told with Pay', () {
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      orders: [
        _job(
          'x',
          status: 'Completed',
          outsideBy: 'Selvam',
          outsideCost: 800,
          completedAt: DateTime(2026, 12, 21),
        ),
      ],
      purchases: [
        SupplierPurchase(
          id: 'sp1',
          supplier: 'Sri Mobiles',
          amount: 8000,
          boughtAt: DateTime(2026, 12, 18),
        ),
      ],
    );
    final labour = m.singleWhere((x) => x.need == Need.labourOwed);
    expect(labour.amount, 800);
    expect(labour.act, NextAct.pay);
    final supplier = m.singleWhere((x) => x.need == Need.supplierOwed);
    expect(supplier.amount, 8000);
    expect(supplier.route, '/suppliers/Sri%20Mobiles');
  });

  test('a phone with no selling price waits for the owner only', () {
    final phone = SecondHandDevice(
      id: 'p1',
      brand: 'Vivo',
      model: 'Y20',
      status: kAvailable,
      purchasePrice: 4000,
      purchasedAt: DateTime(2026, 12, 21),
    );
    expect(
      _needs(shopMessages(now: _now, isAdmin: true, stock: [phone])),
      contains(Need.needsPrice),
    );
    expect(
      _needs(shopMessages(now: _now, isAdmin: false, stock: [phone])),
      isNot(contains(Need.needsPrice)),
    );
  });

  test('a call-back due today names the person and the model', () {
    final m = shopMessages(
      now: _now,
      isAdmin: false,
      enquiries: [
        Enquiry(
          id: 'e1',
          customerName: 'Suresh',
          customerPhone: '9876522222',
          brand: 'Samsung',
          model: 'Galaxy A54',
          followUpAt: DateTime(2026, 12, 22, 10),
        ),
      ],
    );
    final c = m.singleWhere((x) => x.need == Need.callBack);
    expect(c.who!.label, 'Suresh');
    expect(c.what!.label, 'Samsung Galaxy A54');
    expect(c.act, NextAct.call);
  });

  // Owner, 2026-12-30: the same customer was told of twice.
  test(
    'an enquiry whose phone came in is told once, not as a call-back too',
    () {
      Enquiry asked(String id, String model) => Enquiry(
        id: id,
        customerName: 'Suresh',
        customerPhone: '9876522222',
        about: 'Second-hand handset',
        brand: 'Samsung',
        model: model,
        budget: 17000,
        askedAt: DateTime(2026, 12, 18),
        followUpAt: DateTime(2026, 12, 22, 10),
      );
      List<ShopMessage> told(num price) => shopMessages(
        now: _now,
        isAdmin: false,
        enquiries: [asked('e1', 'M30'), asked('e2', 'S24')],
        stock: [
          SecondHandDevice(
            id: 'p1',
            brand: 'Samsung',
            model: 'M31',
            status: kAvailable,
            askingPrice: price,
            createdAt: DateTime(2026, 12, 21),
          ),
        ],
      );
      List<String> keys(List<ShopMessage> m, Need n) => [
        for (final x in m)
          if (x.need == n) x.key,
      ];
      final good = told(17500);
      expect(keys(good, Need.stockMatch), ['match:e1:p1']);
      expect(keys(good, Need.callBack), ['call-e2']);
      // Only a "maybe": the promised call-back is still said.
      final maybe = told(40000);
      expect(keys(maybe, Need.stockMaybe), ['match:e1:p1']);
      expect(
        keys(maybe, Need.callBack),
        unorderedEquals(['call-e1', 'call-e2']),
      );
    },
  );

  test("today's profit is the Reports figure and names the phone that "
      'made most of it', () {
    final sold = SecondHandDevice(
      id: 'a14',
      brand: 'Samsung',
      model: 'Galaxy A14',
      status: kSold,
      purchasePrice: 25000,
      askingPrice: 30000,
      soldPrice: 30000,
      purchasedAt: DateTime(2026, 12, 22, 10),
      soldAt: DateTime(2026, 12, 22, 12),
      sellerPayments: [
        SellerPayment(
          amount: 25000,
          method: 'Cash',
          at: DateTime(2026, 12, 22),
        ),
      ],
    );
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      canSeeProfit: true,
      stock: [sold],
    );
    final p = m.singleWhere((x) => x.need == Need.profitToday);
    final reports = buildProfit(
      range: DateRange.day(_now),
      sales: const [],
      orders: const [],
      stock: [sold],
      expenses: const [],
    );
    expect(p.amount, reports.total);
    expect(p.amount, 5000);
    expect(p.mostly!.kind, ProfitSourceKind.phone);
    expect(p.mostly!.phone!.label, 'Samsung Galaxy A14');
    // News, not a job: not on the badge.
    expect(needsYouCount(m), 0);
  });

  test('a day with nothing sold or spent has no profit line', () {
    final m = shopMessages(now: _now, isAdmin: true, canSeeProfit: true);
    expect(m, isEmpty);
  });

  test('an area that could not be read is said, not counted as nothing', () {
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      unreadable: const ['sales'],
    );
    expect(m.single.need, Need.couldNotRead);
    expect(m.single.area, 'sales');
  });

  group('staff late today', () {
    final rules = const AttendanceRules(
      opensAt: '10:00',
      closesAt: '18:00',
      lateRule: LateRule.perMinute,
    );
    final punches = [
      Punch(
        id: 'p1',
        uid: 'u1',
        kind: PunchKind.pin,
        at: DateTime(2026, 12, 22, 10, 12),
      ),
    ];

    test('the cut is the payslip cut for that day', () {
      const rate = PayRate(uid: 'u1', basis: PayBasis.daily, rate: 480);
      final late = staffLateToday(
        staff: const [(uid: 'u1', name: 'Puagl')],
        punches: punches,
        rules: rules,
        rates: const {'u1': rate},
        now: _now,
      );
      expect(late.single.name, 'Puagl');
      expect(late.single.minutes, 12);
      final day = workDays(punches, rulesForPerson(rules, rate), now: _now);
      final payslip = minuteCuts(
        MonthSummary(
          days: day,
          present: 1,
          halfDays: 0,
          minutes: 0,
          lateMarks: 1,
          overtimeMin: 0,
          openDays: 0,
          absent: 0,
          weeklyOffs: 0,
        ),
        rulesForPerson(rules, rate),
        480,
      );
      expect(late.single.cut, payslip.single.amount);
      // 480 a day over 480 minutes: ₹1 a minute.
      expect(late.single.cut, 12);
    });

    test('hourly pay is not cut, and no pay set means no cut', () {
      const hourly = PayRate(uid: 'u1', basis: PayBasis.hourly, rate: 60);
      expect(
        staffLateToday(
          staff: const [(uid: 'u1', name: 'Puagl')],
          punches: punches,
          rules: rules,
          rates: const {'u1': hourly},
          now: _now,
        ).single.cut,
        0,
      );
      expect(
        staffLateToday(
          staff: const [(uid: 'u1', name: 'Puagl')],
          punches: punches,
          rules: rules,
          now: _now,
        ).single.cut,
        0,
      );
    });

    test('on time is not late', () {
      expect(
        staffLateToday(
          staff: const [(uid: 'u1', name: 'Puagl')],
          punches: [
            Punch(
              id: 'p2',
              uid: 'u1',
              kind: PunchKind.pin,
              at: DateTime(2026, 12, 22, 9, 55),
            ),
          ],
          rules: rules,
          now: _now,
        ),
        isEmpty,
      );
    });
  });

  group('pay not marked paid', () {
    const rate = PayRate(uid: 'u1', basis: PayBasis.monthly, rate: 12000);
    final staff = [(uid: 'u1', name: 'Puagl', joined: DateTime(2026, 6, 1))];

    test('last month with no paid payslip is due', () {
      final due = payDueNow(
        staff: staff,
        rates: const {'u1': rate},
        months: const [],
        now: _now,
      );
      expect(due.single.month, 11);
      expect(due.single.year, 2026);
    });

    test('the amount is the month worked out now, and Pay opens that month '
        '(flow review 33)', () {
      final due = payDueNow(
        staff: staff,
        rates: const {'u1': rate},
        months: const [],
        now: _now,
        workedOut: (uid, year, month) =>
            uid == 'u1' && month == 11 ? 9500 : null,
      );
      expect(due.single.amount, 9500);
      final m = shopMessages(now: _now, isAdmin: true, pay: due);
      final p = m.singleWhere((x) => x.need == Need.payDue);
      expect(p.amount, 9500);
      expect(p.route, '/attendance/u1?name=Puagl&month=2026-11');
      expect(monthFromParam('2026-11'), DateTime(2026, 11));
      expect(monthParam(2026, 1), '2026-01');
      expect(monthFromParam('2026-13'), isNull);
      expect(monthFromParam(null), isNull);
    });

    test('nobody with no pay set, nobody who joined this month', () {
      expect(
        payDueNow(staff: staff, rates: const {}, months: const [], now: _now),
        isEmpty,
      );
      expect(
        payDueNow(
          staff: [(uid: 'u1', name: 'Puagl', joined: DateTime(2026, 12, 3))],
          rates: const {'u1': rate},
          months: const [],
          now: _now,
        ),
        isEmpty,
      );
    });
  });

  test("a reward's name carries the person's uid (flow review 33)", () {
    const wallet = RewardWallet(
      key: 'uid:u1',
      name: 'Puagl',
      earned: 120,
      paid: 50,
      rewarded: 3,
    );
    final r = shopMessages(
      now: _now,
      isAdmin: true,
      rewards: [wallet],
    ).singleWhere((x) => x.need == Need.rewardDue);
    expect(r.who!.id, 'u1');
    expect(r.route, '/admin/ratings/uid%3Au1');
  });

  test('rating rewards still to give are told, for the owner, with Pay', () {
    const wallet = RewardWallet(
      key: 'u1',
      name: 'Puagl',
      earned: 120,
      paid: 50,
      rewarded: 3,
    );
    final m = shopMessages(now: _now, isAdmin: true, rewards: [wallet]);
    final r = m.singleWhere((x) => x.need == Need.rewardDue);
    expect(r.amount, wallet.due);
    expect(r.amount, 70);
    expect(r.act, NextAct.pay);
    // Their wallet, with its Pay (flow review 33).
    expect(r.route, '/admin/ratings/u1');
    expect(shopMessages(now: _now, isAdmin: false, rewards: [wallet]), isEmpty);
  });

  test('the badge counts what needs you, not the news', () {
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      orders: [
        _job('r1', status: 'Ready', completedAt: DateTime(2026, 12, 21)),
      ],
      unreadable: const ['sales'],
    );
    expect(m, hasLength(2));
    expect(needsYouCount(m), 1);
  });

  test("every message has its group, in the sheet's order", () {
    for (final n in Need.values) {
      expect(groupOf(n), isA<MessageGroup>());
    }
    expect(groupOf(Need.couldNotRead), MessageGroup.notice);
    expect(groupOf(Need.lateRepair), MessageGroup.now);
    expect(groupOf(Need.readyRepairs), MessageGroup.now);
    expect(groupOf(Need.customerOwes), MessageGroup.money);
    expect(groupOf(Need.supplierOwed), MessageGroup.money);
    expect(groupOf(Need.payDue), MessageGroup.staff);
    expect(groupOf(Need.staffLate), MessageGroup.staff);
    expect(groupOf(Need.lowStock), MessageGroup.shop);
    expect(groupOf(Need.profitToday), MessageGroup.today);
  });

  test("the chips' sums are the messages' own numbers, added", () {
    const msgs = [
      ShopMessage(key: 'a', need: Need.lateRepair, rank: 0, act: NextAct.open),
      ShopMessage(
        key: 'b',
        need: Need.lateRepairs,
        rank: 0,
        act: NextAct.open,
        count: 3,
      ),
      ShopMessage(key: 'c', need: Need.readyRepair, rank: 0, act: NextAct.open),
      ShopMessage(
        key: 'd',
        need: Need.customerOwes,
        rank: 0,
        act: NextAct.collect,
        amount: 1200,
      ),
      ShopMessage(
        key: 'e',
        need: Need.moreCustomersOwe,
        rank: 0,
        act: NextAct.open,
        amount: 800,
      ),
      ShopMessage(
        key: 'f',
        need: Need.sellerOwed,
        rank: 0,
        act: NextAct.pay,
        amount: 5000,
      ),
      ShopMessage(
        key: 'g',
        need: Need.payDue,
        rank: 0,
        act: NextAct.pay,
        amount: 12000,
      ),
      // News, not a sum to collect or pay.
      ShopMessage(
        key: 'h',
        need: Need.profitToday,
        rank: 0,
        act: NextAct.open,
        amount: 900,
        needsYou: false,
      ),
    ];
    final s = summaryOf(msgs);
    expect(s.late, 4);
    expect(s.ready, 1);
    expect(s.collect, 2000);
    expect(s.pay, 17000);
  });

  test("today's profit counts what was kept on a returned bill, and a day "
      'with only that is not "nothing" (R-120)', () {
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      canSeeProfit: true,
      sales: [
        Sale(
          id: 'r1',
          status: SaleStatus.cancelled,
          amountPaid: 10000,
          refund: Collection(
            amount: 9500,
            method: 'Cash',
            at: DateTime(2026, 12, 22, 15),
          ),
          updatedAt: DateTime(2026, 12, 22, 15),
        ),
      ],
    );
    final p = m.singleWhere((x) => x.need == Need.profitToday);
    expect(p.amount, 500);
    // Kept on returns is never named as "mostly from".
    expect(p.mostly, isNull);
  });

  test('"mostly from" is the Reports rule: the biggest part, not a phone '
      'that beat half of what is left after expenses (R-122)', () {
    final phone = SecondHandDevice(
      id: 'm31',
      brand: 'Samsung',
      model: 'Galaxy M31',
      status: kSold,
      purchasePrice: 15000,
      askingPrice: 18000,
      soldPrice: 18000,
      purchasedAt: DateTime(2026, 12, 22, 10),
      soldAt: DateTime(2026, 12, 22, 12),
      sellerPayments: [
        SellerPayment(
          amount: 15000,
          method: 'Cash',
          at: DateTime(2026, 12, 22),
        ),
      ],
    );
    final job = ServiceOrder(
      id: 'j1',
      status: 'Completed',
      finalPrice: 4000,
      completedAt: DateTime(2026, 12, 22, 11),
    );
    final spent = [
      Expense(
        id: 'e1',
        amount: 2000,
        kind: 'Rent',
        spentAt: DateTime(2026, 12, 22, 9),
      ),
    ];
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      canSeeProfit: true,
      orders: [job],
      stock: [phone],
      expenses: spent,
    );
    final p = m.singleWhere((x) => x.need == Need.profitToday);
    expect(p.amount, 5000);
    expect(p.mostly!.kind, ProfitSourceKind.repairs);
    // The page's own rule says the same.
    final range = DateRange.day(_now);
    final page = profitMostly(
      buildProfit(
        range: range,
        sales: const [],
        orders: [job],
        stock: [phone],
        expenses: spent,
      ),
      phoneProfitLines(range: range, stock: [phone]),
    );
    expect(page!.part, ProfitPart.repairs);
  });

  test('advances above the pay: no "Pay", no amount, and the to-pay chip '
      'is not lowered (R-124)', () {
    final m = shopMessages(
      now: _now,
      isAdmin: true,
      pay: const [
        PayDue(uid: 'u1', name: 'Puagl', year: 2026, month: 11, amount: -500),
        PayDue(uid: 'u2', name: 'Mani', year: 2026, month: 11, amount: 8000),
      ],
    );
    final owes = m.singleWhere((x) => x.key == 'pay-u1-2026-11');
    expect(owes.act, NextAct.open);
    expect(owes.amount, 0);
    final due = m.singleWhere((x) => x.key == 'pay-u2-2026-11');
    expect(due.act, NextAct.pay);
    expect(due.amount, 8000);
    expect(summaryOf(m).pay, 8000);
    // A figure below zero never lowers a chip, whoever made it.
    expect(
      summaryOf(const [
        ShopMessage(
          key: 'a',
          need: Need.payDue,
          rank: 0,
          act: NextAct.pay,
          amount: -500,
        ),
        ShopMessage(
          key: 'b',
          need: Need.sellerOwed,
          rank: 0,
          act: NextAct.pay,
          amount: 1000,
        ),
        ShopMessage(
          key: 'c',
          need: Need.customerOwes,
          rank: 0,
          act: NextAct.collect,
          amount: -200,
        ),
      ]),
      (late: 0, ready: 0, collect: 0, pay: 1000),
    );
  });
}
