/// THE ASSISTANT'S MESSAGES: WHAT NEEDS THE SHOP TODAY
///
/// The round assistant button floats over every page (owner, 2026-12-22:
/// "this app is talking to us like it's a ai assistant but it's just should
/// be pure calculations"). Tapping it shows today's messages, one friendly
/// sentence each, with its own button.
///
/// **No AI, no network model.** Every message here is picked by a fixed rule
/// from the shop's own records, and every number comes from the function the
/// rest of the app already uses for it: [benchQueues] and [serviceAlerts]
/// for repairs, [dueAccounts] and [repairDueAccounts] for what customers
/// owe, [sellerDues] for sellers, [outsideLabourBalances] for outside
/// work, [supplierBalances] for suppliers, [buildProfit] for today's profit,
/// [minuteCuts] for a late cut, [rewardWallets] for rating rewards,
/// [lowStockAlerts] for stock. So the
/// assistant and the page it opens can never disagree.
///
/// This file only decides WHICH messages there are and what is in them.
/// The words are in the shop's language and belong to the screen
/// (`lib/ui/widgets/assistant/`); a message carries the names, records and
/// amounts the sentence is built around.
///
/// **Money is the owner's.** Staff see the work (repairs, call-backs, stock)
/// and never what anyone owes or what the shop made, as on Home
/// ([kAdminTiles]).
library;

import 'dart:math' as math;

import '../attendance/attendance_rules.dart';
import '../attendance/day_sheet.dart';
import '../attendance/punch.dart';
import '../attendance/salary.dart';
import '../common/dates.dart';
import '../common/money.dart';
import '../dashboard/board.dart';
import '../enquiries/enquiry.dart';
import '../enquiries/stock_match.dart';
import '../expenses/expense.dart';
import '../inventory/second_hand_device.dart';
import '../inventory/seller_dues.dart';
import '../products/product.dart';
import '../products/product_list.dart';
import '../ratings/rating_rewards.dart';
import '../reports/profit.dart';
import '../sales/due_payments.dart';
import '../sales/sale.dart';
import '../sales/sale_item.dart';
import '../service/order_state.dart';
import '../service/outside_labour.dart';
import '../service/repair_dues.dart';
import '../service/service_order.dart';
import '../suppliers/supplier_purchase.dart';

/// What a message is about. Each has its own sentence on the screen.
enum Need {
  /// An area could not be read: said, never counted as nothing.
  couldNotRead,
  lateRepair,
  lateRepairs,
  readyRepair,
  readyRepairs,
  awaitingApproval,
  awaitingApprovals,
  partsAwaiting,
  withOutside,
  callBack,
  callBacks,

  /// A phone came in that fits what a customer asked for ([stockMatches]):
  /// the same model, or the same series inside their price.
  stockMatch,

  /// A phone of the same series came in, but its price is outside what they
  /// said, not set, or there was nothing to check it against.
  stockMaybe,

  /// More than [kOneByOne] of those at once.
  stockMatches,
  dueToday,
  customerOwes,
  moreCustomersOwe,
  sellerOwed,
  moreSellersOwed,
  labourOwed,
  supplierOwed,
  payDue,
  rewardDue,
  staffLate,
  needsPrice,
  needsPrices,
  lowStock,
  pendingBills,
  profitToday,
  lossToday,
}

/// The button on a message.
enum NextAct { handOver, collect, pay, call, open, setPrice }

/// What a name or a record in a sentence is, so a tap knows what to open.
enum MentionKind {
  customer,
  repair,
  phone,
  seller,
  supplier,
  labour,
  staff,
  enquiry,
}

/// A name or a record inside a sentence. A person opens a small sheet with
/// Call and WhatsApp; a record opens its page.
class Mention {
  const Mention({
    required this.kind,
    required this.label,
    this.id = '',
    this.phone = '',
    this.key = '',
  });

  final MentionKind kind;

  /// The words shown: a name, a phone model, a repair's device.
  final String label;

  /// The record's id (a repair, a phone, an enquiry), the customer's id, a
  /// staff member's uid. Empty when there is none.
  final String id;

  /// Their number, for Call and WhatsApp. Empty when none was written.
  final String phone;

  /// A customer's key in what they owe ([dueKeyOf]), so their sheet can
  /// say how much.
  final String key;

  bool get isPerson => switch (kind) {
    MentionKind.customer ||
    MentionKind.seller ||
    MentionKind.supplier ||
    MentionKind.labour ||
    MentionKind.staff => true,
    _ => false,
  };

  /// The page this mention opens. A person with no page of their own
  /// (a customer with no record, a seller, an outside person) opens the
  /// page that lists what is owed with them.
  String get route => switch (kind) {
    MentionKind.repair => '/service/$id',
    MentionKind.phone => '/inventory/second-hand/$id',
    MentionKind.enquiry => '/enquiries/$id',
    MentionKind.customer => id.isEmpty ? '/due-payments' : '/customers/$id',
    MentionKind.seller => '/owed-to-sellers',
    MentionKind.supplier => '/suppliers/${Uri.encodeComponent(label)}',
    MentionKind.labour => '/outside-labour',
    MentionKind.staff => '/attendance/$id?name=${Uri.encodeComponent(label)}',
  };
}

/// One customer with money owed: their bills and repairs together, keyed
/// the way the Due payments page keys them ([dueKeyOf]), so Collect takes
/// the same records the page's Collect does.
class OwedBy {
  OwedBy(this.key);

  final String key;
  String? customerId;
  String name = '';
  String phone = '';
  final List<Sale> sales = [];
  final List<ServiceOrder> orders = [];

  /// The bills' [Sale.balanceDue] and the repairs' [repairBalanceDue].
  num get outstanding => roundMoney(
    sales.fold<num>(0, (t, s) => t + s.balanceDue) +
        orders.fold<num>(0, (t, o) => t + repairBalanceDue(o)),
  );

  /// The oldest bill or repair still owing.
  DateTime? get since {
    DateTime? oldest;
    for (final at in [
      for (final s in sales) s.completedAt ?? s.createdAt,
      for (final o in orders) o.completedAt ?? o.createdAt,
    ]) {
      if (at == null) continue;
      if (oldest == null || at.isBefore(oldest)) oldest = at;
    }
    return oldest;
  }

  void _take(String? id, String n, String ph) {
    if ((customerId ?? '').isEmpty && (id ?? '').isNotEmpty) customerId = id;
    if (name.trim().isEmpty) name = n.trim();
    if (phone.trim().isEmpty) phone = ph.trim();
  }
}

/// Everyone who owes the shop, bills and repairs together, the most owed
/// first: the same people and amounts as the Due payments page.
List<OwedBy> peopleOwing(Iterable<Sale> sales, Iterable<ServiceOrder> orders) {
  final people = <String, OwedBy>{};
  for (final a in dueAccounts(sales)) {
    final key = dueKeyOf(customerId: a.customerId, phone: a.customerPhone);
    final p = people[key] ??= OwedBy(key);
    p._take(a.customerId, a.customerName, a.customerPhone);
    p.sales.addAll(a.sales);
  }
  for (final a in repairDueAccounts(orders)) {
    final p = people[a.key] ??= OwedBy(a.key);
    p._take(a.customerId, a.customerName, a.customerPhone);
    p.orders.addAll(a.orders);
  }
  return [
    for (final p in people.values)
      if (p.outstanding > 0) p,
  ]..sort((a, b) => b.outstanding.compareTo(a.outstanding));
}

/// A staff member came in late today: by how much, and what it costs them
/// under the shop's late rule (0 when the rule takes nothing for a day).
class StaffLate {
  const StaffLate({
    required this.uid,
    required this.name,
    required this.minutes,
    required this.cut,
  });

  final String uid;
  final String name;
  final int minutes;
  final num cut;
}

/// Who among [staff] came in late today, the latest first.
///
/// "Late" is the attendance page's own reading of the day ([workDays] with
/// the person's own hours, [rulesForPerson]). What it costs is the payslip's
/// rule for one day: under "Cut by the minute", [minuteCuts] for today with a
/// day's pay as [calculateSalary] works it out (nothing for hourly pay,
/// which already stops for those minutes); under "A fixed amount", that
/// amount; otherwise nothing is cut for a single day.
List<StaffLate> staffLateToday({
  required Iterable<({String uid, String name})> staff,
  required Iterable<Punch> punches,
  required AttendanceRules rules,
  Map<String, PayRate> rates = const {},
  required DateTime now,
}) {
  final out = <StaffLate>[];
  for (final s in staff) {
    final today = [
      for (final p in punches)
        if (p.uid == s.uid && !p.voided && isSameDay(p.at.toLocal(), now)) p,
    ];
    if (today.isEmpty) continue;
    final rate = rates[s.uid];
    final mine = rulesForPerson(rules, rate);
    final day = workDays(today, mine, now: now).where((w) => w.late);
    if (day.isEmpty) continue;
    final w = day.first;
    num cut = 0;
    switch (rules.lateRule) {
      case LateRule.perMinute:
        if (rate != null && rate.basis != PayBasis.hourly && !w.halfDay) {
          final dayPay = rate.basis == PayBasis.monthly
              ? rate.rate / dayDivisor(mine.payDays, now.year, now.month)
              : rate.rate;
          final summary = MonthSummary(
            days: [w],
            present: 1,
            halfDays: 0,
            minutes: w.minutes,
            lateMarks: 1,
            overtimeMin: 0,
            openDays: 0,
            absent: 0,
            weeklyOffs: 0,
          );
          // The payslip's own cut for this day: the late minutes (and the
          // early ones, once they have left early), never more than the
          // day's pay.
          final cuts = minuteCuts(summary, mine, dayPay);
          cut = cuts.isEmpty ? 0 : cuts.first.amount;
        }
      case LateRule.amount:
        cut = rules.lateAmount;
      case LateRule.none:
      case LateRule.halfDayAfter:
        cut = 0;
    }
    out.add(
      StaffLate(uid: s.uid, name: s.name, minutes: w.lateByMin, cut: cut),
    );
  }
  out.sort((a, b) => b.minutes.compareTo(a.minutes));
  return out;
}

/// Last month's pay for one person, not marked paid yet.
class PayDue {
  const PayDue({
    required this.uid,
    required this.name,
    required this.year,
    required this.month,
    this.amount,
  });

  final String uid;
  final String name;
  final int year;
  final int month;

  /// What the worked-out payslip says, when there is one.
  final num? amount;
}

/// Everyone with pay set ([rates]) whose last month is over and not marked
/// paid. Somebody who joined this month has no last month to pay.
///
/// [workedOut] is the month's pay worked out now, the same sum as the
/// Salary card and the payslip (flow review 33); without it, or when it has
/// none, the month's last saved figure is used.
List<PayDue> payDueNow({
  required Iterable<({String uid, String name, DateTime? joined})> staff,
  required Map<String, PayRate> rates,
  required Iterable<SalaryMonth> months,
  required DateTime now,
  num? Function(String uid, int year, int month)? workedOut,
}) {
  final last = DateTime(now.year, now.month - 1);
  if (!monthIsOver(last.year, last.month, now)) return const [];
  final thisMonth = DateTime(now.year, now.month);
  final out = <PayDue>[];
  for (final s in staff) {
    if (rates[s.uid] == null) continue;
    if (s.joined != null && !s.joined!.isBefore(thisMonth)) continue;
    final theirs = [
      for (final m in months)
        if (m.uid == s.uid && m.year == last.year && m.month == last.month) m,
    ];
    if (theirs.any((m) => m.status == SalaryStatus.paid)) continue;
    out.add(
      PayDue(
        uid: s.uid,
        name: s.name,
        year: last.year,
        month: last.month,
        amount:
            workedOut?.call(s.uid, last.year, last.month) ??
            (theirs.isEmpty ? null : theirs.first.net),
      ),
    );
  }
  return out;
}

/// One message.
class ShopMessage {
  const ShopMessage({
    required this.key,
    required this.need,
    required this.rank,
    required this.act,
    this.needsYou = true,
    this.amount = 0,
    this.count = 0,
    this.days = 0,
    this.minutes = 0,
    this.who,
    this.what,
    this.route = '',
    this.owed,
    this.area = '',
    this.month,
    this.mostly,
    this.ref = '',
    this.at,
    this.match,
  });

  /// Stable while the thing it is about stays the same (`ready-<id>`).
  final String key;
  final Need need;

  /// Lower comes first: late work, then what is ready, then money, then
  /// the day's summary.
  final int rank;
  final NextAct act;

  /// Counted on the badge. Today's profit is news, not a job.
  final bool needsYou;
  final num amount;
  final int count;

  /// Days late, or days a debt has waited.
  final int days;

  /// Minutes late.
  final int minutes;

  /// The person in the sentence.
  final Mention? who;

  /// The record in the sentence (a repair, a phone, an enquiry).
  final Mention? what;

  /// Where the button (or Open) goes, when it opens a page.
  final String route;

  /// For Collect: whose bills and repairs.
  final OwedBy? owed;

  /// For [Need.couldNotRead]: the area's name, already in the shop's words.
  final String area;

  /// For [Need.payDue]: the month the pay is for.
  final DateTime? month;

  /// For today's profit: where most of it came from.
  final ProfitSource? mostly;

  /// The record's own number, for the small line under the sentence
  /// ("RO-101"). Empty when there is none.
  final String ref;

  /// The date the small line is about: when a repair was promised or got
  /// ready, when a call-back is due, since when money is owed.
  final DateTime? at;

  /// For a phone that came in for an enquiry: the enquiry, the phone and
  /// what its price was checked against.
  final StockMatch? match;

  /// Which part of the sheet it sits in.
  MessageGroup get group => groupOf(need);
}

/// The parts of the assistant's sheet, in order.
enum MessageGroup { notice, now, money, staff, shop, today }

MessageGroup groupOf(Need need) => switch (need) {
  Need.couldNotRead => MessageGroup.notice,
  Need.lateRepair ||
  Need.lateRepairs ||
  Need.readyRepair ||
  Need.readyRepairs ||
  Need.awaitingApproval ||
  Need.awaitingApprovals ||
  Need.partsAwaiting ||
  Need.withOutside ||
  Need.callBack ||
  Need.callBacks ||
  Need.stockMatch ||
  Need.stockMaybe ||
  Need.stockMatches ||
  Need.dueToday => MessageGroup.now,
  Need.customerOwes ||
  Need.moreCustomersOwe ||
  Need.sellerOwed ||
  Need.moreSellersOwed ||
  Need.labourOwed ||
  Need.supplierOwed => MessageGroup.money,
  Need.payDue || Need.rewardDue || Need.staffLate => MessageGroup.staff,
  Need.needsPrice ||
  Need.needsPrices ||
  Need.lowStock ||
  Need.pendingBills => MessageGroup.shop,
  Need.profitToday || Need.lossToday => MessageGroup.today,
};

/// The chips at the top of the sheet: late and ready repairs, what
/// customers owe and what the shop owes, added up from the messages
/// themselves, so a chip never disagrees with the cards under it.
({int late, int ready, num collect, num pay}) summaryOf(
  Iterable<ShopMessage> messages,
) {
  var late = 0, ready = 0;
  num collect = 0, pay = 0;
  for (final m in messages) {
    switch (m.need) {
      case Need.lateRepair:
        late += 1;
      case Need.lateRepairs:
        late += m.count;
      case Need.readyRepair:
        ready += 1;
      case Need.readyRepairs:
        ready += m.count;
      // Only what is owed: a figure below zero never lowers a chip (R-124).
      case Need.customerOwes || Need.moreCustomersOwe:
        if (m.amount > 0) collect += m.amount;
      case Need.sellerOwed ||
          Need.moreSellersOwed ||
          Need.labourOwed ||
          Need.supplierOwed ||
          Need.payDue ||
          Need.rewardDue:
        if (m.amount > 0) pay += m.amount;
      default:
        break;
    }
  }
  return (
    late: late,
    ready: ready,
    collect: roundMoney(collect),
    pay: roundMoney(pay),
  );
}

/// Where most of today's profit came from.
enum ProfitSourceKind { phone, phones, repairs, products }

class ProfitSource {
  const ProfitSource(this.kind, {this.phone});
  final ProfitSourceKind kind;

  /// The one phone that made most of it, when one did.
  final Mention? phone;
}

/// How many of one kind are told one by one before they are said together
/// ("3 repairs are ready to hand over").
const int kOneByOne = 3;

String _nameOr(String name, String phone) =>
    name.trim().isNotEmpty ? name.trim() : phone.trim();

Mention _customerOf(ServiceOrder o) => Mention(
  kind: MentionKind.customer,
  label: _nameOr(o.customerName, o.customerPhone),
  id: o.customerId ?? '',
  phone: o.customerPhone,
  key: dueKeyOf(customerId: o.customerId, phone: o.customerPhone),
);

Mention _repairOf(ServiceOrder o) => Mention(
  kind: MentionKind.repair,
  label: o.device.isNotEmpty ? o.device : o.orderNumber,
  id: o.id,
);

/// Every message for one person at one moment, most urgent first.
///
/// An area whose list could not be read is named in [unreadable] (already
/// in the shop's words) and given as an empty list: it gets one "could not
/// read" message rather than a quiet nothing, as on Home.
///
/// [isAdmin] shows money (dues, what the shop owes, pay, prices to set);
/// [canSeeProfit] shows today's profit: on the screen, only for those who
/// may open Reports (`Perm.reports`, where its Open goes) and see cost and
/// profit there ([canSeeMargins]), R-126.
/// [fallbackCost] is the Reports page's cost for a bill line with no saved
/// cost, so today's profit is the Reports figure.
List<ShopMessage> shopMessages({
  required DateTime now,
  required bool isAdmin,
  bool canSeeProfit = false,
  Iterable<ServiceOrder> orders = const [],
  Iterable<Sale> sales = const [],
  Iterable<Enquiry> enquiries = const [],
  Iterable<SecondHandDevice> stock = const [],
  Iterable<SupplierPurchase> purchases = const [],
  Iterable<Product> products = const [],
  Iterable<Expense> expenses = const [],
  Iterable<StaffLate> lateStaff = const [],
  Iterable<PayDue> pay = const [],
  Iterable<RewardWallet> rewards = const [],
  String Function(String name)? labourPhone,
  num Function(SaleItem line)? fallbackCost,
  List<String> unreadable = const [],
}) {
  final out = <ShopMessage>[];
  for (final (i, area) in unreadable.indexed) {
    out.add(
      ShopMessage(
        key: 'unread-$i',
        need: Need.couldNotRead,
        rank: 0,
        act: NextAct.open,
        needsYou: false,
        area: area,
      ),
    );
  }

  // REPAIRS: late, ready, waiting on the customer, on parts, outside.
  final queues = benchQueues(orders, now: now);
  final lateJobs = queues[BenchKind.late]!;
  if (lateJobs.length <= kOneByOne) {
    for (final o in lateJobs) {
      out.add(
        ShopMessage(
          key: 'late-${o.id}',
          ref: o.orderNumber,
          at: o.expectedCompletionAt,
          need: Need.lateRepair,
          rank: 10,
          act: NextAct.open,
          days: daysLate(o, now),
          who: _customerOf(o),
          what: _repairOf(o),
          route: '/service/${o.id}',
        ),
      );
    }
  } else {
    out.add(
      ShopMessage(
        key: 'late-all',
        need: Need.lateRepairs,
        rank: 10,
        act: NextAct.open,
        count: lateJobs.length,
        route: kBoardTileRoutes[BoardTile.overdue]!,
      ),
    );
  }

  final ready = queues[BenchKind.ready]!;
  if (ready.length <= kOneByOne) {
    for (final o in ready) {
      out.add(
        ShopMessage(
          key: 'ready-${o.id}',
          ref: o.orderNumber,
          at: o.completedAt ?? o.updatedAt,
          need: Need.readyRepair,
          rank: 20,
          act: NextAct.handOver,
          who: _customerOf(o),
          what: _repairOf(o),
          route: '/service/${o.id}',
        ),
      );
    }
  } else {
    out.add(
      ShopMessage(
        key: 'ready-all',
        need: Need.readyRepairs,
        rank: 20,
        act: NextAct.open,
        count: ready.length,
        route: kBoardTileRoutes[BoardTile.readyForPickup]!,
      ),
    );
  }

  final open = [
    for (final o in orders)
      if (!o.closed) o,
  ];
  final asking = [
    for (final o in open)
      if (o.status == 'Awaiting Customer Approval') o,
  ];
  if (asking.length <= kOneByOne) {
    for (final o in asking) {
      out.add(
        ShopMessage(
          key: 'approve-${o.id}',
          ref: o.orderNumber,
          at: o.receivedAt,
          need: Need.awaitingApproval,
          rank: 25,
          act: NextAct.call,
          amount: o.estimatedPrice,
          who: _customerOf(o),
          what: _repairOf(o),
          route: '/service/${o.id}',
        ),
      );
    }
  } else {
    out.add(
      ShopMessage(
        key: 'approve-all',
        need: Need.awaitingApprovals,
        rank: 25,
        act: NextAct.open,
        count: asking.length,
        route: '/service?tab=Awaiting%20Customer%20Approval',
      ),
    );
  }

  final parts = [
    for (final o in open)
      if (o.status == 'Parts Awaiting') o,
  ];
  if (parts.isNotEmpty) {
    out.add(
      ShopMessage(
        key: 'parts',
        ref: parts.length == 1 ? parts.first.orderNumber : '',
        at: parts.length == 1 ? parts.first.receivedAt : null,
        need: Need.partsAwaiting,
        rank: 45,
        act: NextAct.open,
        count: parts.length,
        who: parts.length == 1 ? _customerOf(parts.first) : null,
        what: parts.length == 1 ? _repairOf(parts.first) : null,
        route: parts.length == 1
            ? '/service/${parts.first.id}'
            : '/service?tab=Parts%20Awaiting',
      ),
    );
  }

  // Jobs an outside person has now: open, not finished, someone picked.
  final outside = <String, List<ServiceOrder>>{};
  for (final o in open) {
    if (isReady(o.status) || o.outsideLabourBy.trim().isEmpty) continue;
    outside.putIfAbsent(o.outsideLabourBy.trim(), () => []).add(o);
  }
  for (final e in outside.entries) {
    out.add(
      ShopMessage(
        key: 'outside-${e.key}',
        ref: e.value.length == 1 ? e.value.first.orderNumber : '',
        need: Need.withOutside,
        rank: 47,
        act: NextAct.open,
        count: e.value.length,
        who: Mention(
          kind: MentionKind.labour,
          label: e.key,
          phone: labourPhone?.call(e.key) ?? '',
        ),
        what: e.value.length == 1 ? _repairOf(e.value.first) : null,
        route: e.value.length == 1
            ? '/service/${e.value.first.id}'
            : '/outside-labour',
      ),
    );
  }

  // Promised for today and not late yet.
  final dueToday = queues[BenchKind.dueToday]!;
  if (dueToday.isNotEmpty) {
    out.add(
      ShopMessage(
        key: 'due-today',
        need: Need.dueToday,
        rank: 40,
        act: NextAct.open,
        count: dueToday.length,
        route: kBoardTileRoutes[BoardTile.dueToday]!,
      ),
    );
  }

  // The phones that came in for somebody who asked (told further down).
  final matches = stockMatches(enquiries: enquiries, stock: stock, now: now);
  // One enquiry, one message (owner, 2026-12-30): "their phone came in, call
  // them" is said in place of "ring them back".
  final toldByMatch = {
    if (matches.length <= kOneByOne)
      for (final x in matches)
        if (x.callNow) x.enquiry.id,
  };

  // CALL-BACKS: enquiries to ring back today or already past their day.
  final endOfDay = DateTime(now.year, now.month, now.day + 1);
  final calls = [
    for (final e in enquiries)
      if (!e.closed &&
          !toldByMatch.contains(e.id) &&
          e.followUpAt != null &&
          e.followUpAt!.isBefore(endOfDay))
        e,
  ]..sort((a, b) => a.followUpAt!.compareTo(b.followUpAt!));
  if (calls.length <= kOneByOne) {
    for (final e in calls) {
      final model = [e.brand, e.model].where((p) => p.isNotEmpty).join(' ');
      out.add(
        ShopMessage(
          key: 'call-${e.id}',
          at: e.followUpAt,
          need: Need.callBack,
          rank: 30,
          act: NextAct.call,
          who: Mention(
            kind: MentionKind.customer,
            label: _nameOr(e.customerName, e.customerPhone),
            id: e.customerId ?? '',
            phone: e.customerPhone,
            key: dueKeyOf(customerId: e.customerId, phone: e.customerPhone),
          ),
          what: Mention(
            kind: MentionKind.enquiry,
            label: model.isNotEmpty ? model : e.about,
            id: e.id,
          ),
          route: '/enquiries/${e.id}',
        ),
      );
    }
  } else {
    out.add(
      ShopMessage(
        key: 'call-all',
        need: Need.callBacks,
        rank: 30,
        act: NextAct.open,
        count: calls.length,
        route: kBoardTileRoutes[BoardTile.openEnquiries]!,
      ),
    );
  }

  // A PHONE CAME IN THAT SOMEBODY ASKED FOR (stock_match.dart): ring
  // them. Staff see these too: they are the work, not the money.
  if (matches.length <= kOneByOne) {
    for (final x in matches) {
      final e = x.enquiry;
      out.add(
        ShopMessage(
          key: x.key,
          at: cameInAt(x.device),
          need: x.callNow ? Need.stockMatch : Need.stockMaybe,
          rank: x.callNow ? 28 : 33,
          act: NextAct.call,
          amount: x.device.askingPrice,
          who: Mention(
            kind: MentionKind.customer,
            label: _nameOr(e.customerName, e.customerPhone),
            id: e.customerId ?? '',
            phone: e.customerPhone,
            key: dueKeyOf(customerId: e.customerId, phone: e.customerPhone),
          ),
          what: Mention(kind: MentionKind.enquiry, label: x.asked, id: e.id),
          route: x.route,
          match: x,
        ),
      );
    }
  } else {
    out.add(
      ShopMessage(
        key: 'match-all',
        need: Need.stockMatches,
        rank: 28,
        act: NextAct.open,
        count: matches.length,
        route: kBoardTileRoutes[BoardTile.openEnquiries]!,
      ),
    );
  }

  // STOCK: products running low (the products page's own rule).
  final low = lowStockAlerts(products);
  if (low.isNotEmpty) {
    out.add(
      ShopMessage(
        key: 'low-stock',
        need: Need.lowStock,
        rank: 80,
        act: NextAct.open,
        count: low.length,
        route: kBoardTileRoutes[BoardTile.lowStock]!,
      ),
    );
  }

  if (isAdmin) {
    // WHAT CUSTOMERS OWE: the most owed first, as on Due payments.
    final owing = peopleOwing(sales, orders);
    for (final p in owing.take(kOneByOne)) {
      final since = p.since;
      out.add(
        ShopMessage(
          key: 'owes-${p.key}',
          count: p.sales.length + p.orders.length,
          at: since,
          need: Need.customerOwes,
          rank: 50,
          act: NextAct.collect,
          amount: p.outstanding,
          days: since == null ? 0 : math.max(0, now.difference(since).inDays),
          who: Mention(
            kind: MentionKind.customer,
            label: _nameOr(p.name, p.phone),
            id: p.customerId ?? '',
            phone: p.phone,
            key: p.key,
          ),
          owed: p,
          route: kBoardTileRoutes[BoardTile.duePayments]!,
        ),
      );
    }
    if (owing.length > kOneByOne) {
      final rest = owing.skip(kOneByOne);
      out.add(
        ShopMessage(
          key: 'owes-more',
          need: Need.moreCustomersOwe,
          rank: 51,
          act: NextAct.open,
          count: rest.length,
          amount: roundMoney(rest.fold<num>(0, (t, p) => t + p.outstanding)),
          route: kBoardTileRoutes[BoardTile.duePayments]!,
        ),
      );
    }

    // WHAT THE SHOP OWES: sellers of bought phones, outside work,
    // suppliers.
    final sellers = sellerDues(stock);
    for (final s in sellers.take(kOneByOne)) {
      out.add(
        ShopMessage(
          key: 'seller-${s.key}',
          at: s.since,
          need: Need.sellerOwed,
          rank: 60,
          act: NextAct.pay,
          amount: s.owed,
          count: s.phones.length,
          who: Mention(
            kind: MentionKind.seller,
            label: _nameOr(s.name, s.phone),
            phone: s.phone,
          ),
          what: s.phones.length == 1
              ? Mention(
                  kind: MentionKind.phone,
                  label: s.phones.first.title,
                  id: s.phones.first.id,
                )
              : null,
          route: s.phones.length == 1
              ? '/inventory/second-hand/${s.phones.first.id}'
              : '/owed-to-sellers',
        ),
      );
    }
    if (sellers.length > kOneByOne) {
      final rest = sellers.skip(kOneByOne);
      out.add(
        ShopMessage(
          key: 'seller-more',
          need: Need.moreSellersOwed,
          rank: 61,
          act: NextAct.open,
          count: rest.length,
          amount: roundMoney(totalOwedToSellers(rest)),
          route: '/owed-to-sellers',
        ),
      );
    }

    for (final b in outsideLabourBalances(orders)) {
      if (b.owed <= 0 || b.name.isEmpty) continue;
      out.add(
        ShopMessage(
          key: 'labour-${b.name}',
          need: Need.labourOwed,
          rank: 62,
          act: NextAct.pay,
          amount: b.owed,
          count: b.owedJobs.length,
          who: Mention(
            kind: MentionKind.labour,
            label: b.name,
            phone: labourPhone?.call(b.name) ?? '',
          ),
          route: '/outside-labour',
        ),
      );
    }

    for (final b in supplierBalances(purchases)) {
      if (b.due <= 0) continue;
      out.add(
        ShopMessage(
          key: 'supplier-${b.name}',
          at: b.owedSince,
          need: Need.supplierOwed,
          rank: 65,
          act: NextAct.pay,
          amount: b.due,
          who: Mention(kind: MentionKind.supplier, label: b.name),
          route: '/suppliers/${Uri.encodeComponent(b.name)}',
        ),
      );
    }

    // STAFF: last month's pay not marked paid, and who was late today.
    for (final p in pay) {
      // Advances above the month's pay: they owe the shop, there is nothing
      // to pay. No amount and Open, not "Pay" (R-124).
      final owesShop = (p.amount ?? 0) < 0;
      out.add(
        ShopMessage(
          key: 'pay-${p.uid}-${p.year}-${p.month}',
          need: Need.payDue,
          rank: 55,
          act: owesShop ? NextAct.open : NextAct.pay,
          amount: owesShop ? 0 : p.amount ?? 0,
          month: DateTime(p.year, p.month),
          who: Mention(kind: MentionKind.staff, label: p.name, id: p.uid),
          // The month the pay is for, where Mark paid is (flow review 33).
          route:
              '/attendance/${p.uid}?name=${Uri.encodeComponent(p.name)}'
              '&month=${monthParam(p.year, p.month)}',
        ),
      );
    }
    // Rating rewards still to give (the Ratings page's own wallets).
    for (final r in rewards) {
      if (r.due <= 0 || r.name.trim().isEmpty) continue;
      out.add(
        ShopMessage(
          key: 'reward-${r.key}',
          need: Need.rewardDue,
          rank: 56,
          act: NextAct.pay,
          amount: r.due,
          // Their uid, so their name opens their own page, and Pay opens
          // their wallet with its Pay (flow review 33).
          who: Mention(
            kind: MentionKind.staff,
            label: r.name.trim(),
            id: r.key.startsWith('uid:') ? r.key.substring(4) : '',
          ),
          route: '/admin/ratings/${Uri.encodeComponent(r.key)}',
        ),
      );
    }
    for (final l in lateStaff) {
      out.add(
        ShopMessage(
          key: 'staff-late-${l.uid}',
          need: Need.staffLate,
          rank: 75,
          act: NextAct.open,
          minutes: l.minutes,
          amount: l.cut,
          who: Mention(kind: MentionKind.staff, label: l.name, id: l.uid),
          route: '/attendance/${l.uid}?name=${Uri.encodeComponent(l.name)}',
        ),
      );
    }

    // PHONES WAITING FOR A SELLING PRICE: only an admin sets one.
    final waiting = [
      for (final d in stock)
        if (d.needsPrice) d,
    ];
    if (waiting.length == 1) {
      final d = waiting.first;
      out.add(
        ShopMessage(
          key: 'price-${d.id}',
          at: d.purchasedAt,
          need: Need.needsPrice,
          rank: 70,
          act: NextAct.setPrice,
          what: Mention(kind: MentionKind.phone, label: d.title, id: d.id),
          route: '/inventory/second-hand/${d.id}',
        ),
      );
    } else if (waiting.length > 1) {
      out.add(
        ShopMessage(
          key: 'price-all',
          need: Need.needsPrices,
          rank: 70,
          act: NextAct.open,
          count: waiting.length,
          route: '/inventory/second-hand',
        ),
      );
    }

    // Bills started and never finished (Home's Pending bills).
    final drafts = [
      for (final s in sales)
        if (s.status == SaleStatus.draft) s,
    ];
    if (drafts.isNotEmpty) {
      out.add(
        ShopMessage(
          key: 'drafts',
          need: Need.pendingBills,
          rank: 85,
          act: NextAct.open,
          count: drafts.length,
          route: kBoardTileRoutes[BoardTile.pendingBills]!,
        ),
      );
    }
  }

  // TODAY'S PROFIT, as Reports works it out for today.
  if (canSeeProfit) {
    final profit = todayProfit(
      now: now,
      sales: sales,
      orders: orders,
      stock: stock,
      expenses: expenses,
      fallbackCost: fallbackCost,
    );
    if (profit != null) out.add(profit);
  }

  out.sort((a, b) => a.rank.compareTo(b.rank));
  return out;
}

/// Today's profit as one message, or null on a day with nothing sold,
/// handed back or spent yet. The total is [buildProfit]'s for today (the
/// Reports figure, kept on returns included). "Mostly from" is the Reports
/// page's own rule ([profitMostly]): the biggest part when it made more
/// than half of what made money; when that is phones and one phone made
/// more than half of them, that phone.
ShopMessage? todayProfit({
  required DateTime now,
  required Iterable<Sale> sales,
  required Iterable<ServiceOrder> orders,
  required Iterable<SecondHandDevice> stock,
  required Iterable<Expense> expenses,
  num Function(SaleItem line)? fallbackCost,
}) {
  final range = DateRange.day(now);
  final p = buildProfit(
    range: range,
    sales: sales,
    orders: orders,
    stock: stock,
    expenses: expenses,
    fallbackCost: fallbackCost,
  );
  final nothing =
      p.jobs == 0 &&
      p.handsetsSold == 0 &&
      p.products.profit == 0 &&
      p.kept == 0 &&
      p.expenses == 0;
  if (nothing) return null;
  if (p.total < 0) {
    return ShopMessage(
      key: 'profit-today',
      need: Need.lossToday,
      rank: 90,
      act: NextAct.open,
      needsYou: false,
      amount: -p.total,
      route: '/reports?period=today',
    );
  }
  // The Reports page's own rule (profitMostly, R-122).
  final from = profitMostly(p, phoneProfitLines(range: range, stock: stock));
  final phone = from?.phone;
  final ProfitSource? mostly = from == null
      ? null
      : phone != null
      ? ProfitSource(
          ProfitSourceKind.phone,
          phone: Mention(
            kind: MentionKind.phone,
            label: phone.title,
            id: phone.id,
          ),
        )
      : ProfitSource(switch (from.part) {
          ProfitPart.repairs => ProfitSourceKind.repairs,
          ProfitPart.phones => ProfitSourceKind.phones,
          ProfitPart.products => ProfitSourceKind.products,
        });
  return ShopMessage(
    key: 'profit-today',
    need: Need.profitToday,
    rank: 90,
    act: NextAct.open,
    needsYou: false,
    amount: p.total,
    mostly: mostly,
    route: '/reports?period=today',
  );
}

/// How many messages ask for somebody: the number on the button.
int needsYouCount(Iterable<ShopMessage> messages) =>
    messages.where((m) => m.needsYou).length;
