import '../../../domain/shops/permissions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/attendance/attendance_repository.dart';
import '../../../data/attendance/salary_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/expense_repository.dart';
import '../../../data/product_repository.dart';
import '../../../data/rating_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/supplier_repository.dart';
import '../../../domain/assistant/shop_messages.dart';
import '../../../domain/inventory/seller_dues.dart';
import '../../../domain/ratings/rating_rewards.dart';
import '../../screens/attendance/attendance_screens.dart' show payslipsFor;
import '../../screens/ratings/reward_wallets.dart';
import '../../../domain/sales/sale_item.dart';
import '../../../domain/service/outside_labour.dart';
import '../../../domain/shops/membership.dart';
import '../../../domain/suppliers/supplier_purchase.dart';
import '../../../l10n/l10n.dart';
import '../card_charge_picker.dart' show shopSettingsOf;
import '../margins.dart';
import 'assistant_hidden.dart';

/// Everything the assistant shows, read from the shop's own stores: the
/// messages, and who owes what both ways, for a person's small sheet.
class AssistantData {
  const AssistantData({
    required this.messages,
    this.owing = const [],
    this.sellers = const [],
    this.labour = const [],
    this.suppliers = const [],
  });

  static const empty = AssistantData(messages: []);

  final List<ShopMessage> messages;

  /// Customers who owe the shop ([peopleOwing]), owner only.
  final List<OwedBy> owing;

  /// What the shop owes the sellers of bought phones, owner only.
  final List<SellerDue> sellers;

  /// What the shop owes outside labour, owner only.
  final List<OutsideLabourBalance> labour;

  /// What the shop owes its suppliers, owner only.
  final List<SupplierBalance> suppliers;

  /// The number on the button.
  int get badge => needsYouCount(messages);

  /// What [m]'s person owes the shop.
  OwedBy? owedBy(Mention m) {
    if (m.kind != MentionKind.customer || m.key.isEmpty) return null;
    for (final p in owing) {
      if (p.key == m.key) return p;
    }
    return null;
  }

  /// What the shop owes [m]'s person, 0 when nothing.
  num owedTo(Mention m) => switch (m.kind) {
    MentionKind.seller => sellers
        .where(
          (s) =>
              (m.phone.isNotEmpty && s.phone.trim() == m.phone.trim()) ||
              (m.phone.isEmpty && s.name.trim() == m.label),
        )
        .fold<num>(0, (t, s) => t + s.owed),
    MentionKind.labour => labour
        .where((b) => b.name == m.label)
        .fold<num>(0, (t, b) => t + b.owed),
    MentionKind.supplier => suppliers
        .where((b) => b.name == m.label)
        .fold<num>(0, (t, b) => t + b.due),
    _ => 0,
  };
}

T? _watch<T>(BuildContext context) {
  try {
    return Provider.of<T>(context);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Reads the assistant's messages for whoever is signed in, from the same
/// stores Home and the lists read, and listens to them, so the button's
/// number changes as soon as a record does. [members] are the shop's
/// people (for late arrivals and pay); none, and those two rules are left
/// out.
AssistantData readAssistant(
  BuildContext context, {
  List<ShopMember> members = const [],
}) {
  final auth = _watch<AuthState>(context);
  if (auth == null) return AssistantData.empty;
  // Money messages (dues, what the shop owes, prices to set) follow the
  // "Money on Home" switch; pay and rewards their own switches.
  final isAdmin = auth.can(Perm.homeMoney);
  final l10n = context.l10n;
  final now = DateTime.now();

  final orders = _watch<ServiceRepository>(context);
  final sales = _watch<SalesRepository>(context);
  final enquiries = _watch<EnquiryRepository>(context);
  final stock = _watch<SecondHandRepository>(context);
  final suppliers = _watch<SupplierRepository>(context);
  final products = _watch<ProductRepository>(context);
  final expenses = _watch<ExpenseRepository>(context);
  final attendance = _watch<AttendanceRepository>(context);
  final salary = auth.can(Perm.salary)
      ? _watch<SalaryRepository>(context)
      : null;
  final settings = shopSettingsOf(context);

  // Today's profit only for those who may open Reports, where its Open
  // goes, and see cost and profit there (R-126): the message and the page
  // always agree.
  final canSeeProfit = auth.can(Perm.reports) && canSeeMargins(context);

  // A list that could not be read is said, never counted as nothing.
  final unreadable = <String>[
    if (orders?.error != null) l10n.areaServiceOrders,
    if (sales?.error != null) l10n.areaSales,
    if (isAdmin && stock?.error != null) l10n.areaSecondHandStock,
    if ((isAdmin || canSeeProfit) && expenses?.error != null)
      l10n.areaExpenses,
    if (isAdmin && suppliers?.error != null) l10n.areaSupplierPurchases,
  ];

  final orderList = orders?.error == null
      ? orders?.orders ?? const []
      : const <Never>[];
  final saleList = sales?.error == null ? sales?.sales ?? const [] : const <Never>[];
  final stockList = stock?.error == null
      ? stock?.devices ?? const []
      : const <Never>[];
  final purchaseList = suppliers?.error == null
      ? suppliers?.purchases ?? const []
      : const <Never>[];
  final productList = products?.error == null
      ? products?.products ?? const []
      : const <Never>[];
  final expenseList = expenses?.error == null
      ? expenses?.expenses ?? const []
      : const <Never>[];
  final enquiryList = enquiries?.error == null
      ? enquiries?.enquiries ?? const []
      : const <Never>[];

  // Staff: late today and last month's pay, for the owner, when the shop
  // keeps attendance.
  var lateStaff = const <StaffLate>[];
  var pay = const <PayDue>[];
  if (isAdmin &&
      attendance != null &&
      attendance.enabled &&
      attendance.error == null &&
      members.isNotEmpty) {
    salary?.load();
    final rates = salary != null && salary.error == null
        ? salary.rates
        : const <String, Never>{};
    lateStaff = staffLateToday(
      staff: [for (final m in members) (uid: m.uid, name: m.label)],
      punches: attendance.punches,
      rules: attendance.rules,
      rates: rates,
      now: now,
    );
    if (salary != null && salary.error == null && salary.ratesLoaded) {
      pay = payDueNow(
        staff: [
          for (final m in members)
            (uid: m.uid, name: m.label, joined: m.addedAt),
        ],
        rates: rates,
        months: salary.months,
        now: now,
        // Worked out now, as the Salary card and the payslip do, not the
        // month's last saved figure (flow review 33).
        workedOut: (uid, year, month) {
          final theirs = members.where((x) => x.uid == uid).toList();
          return payslipsFor(
            members: theirs,
            salary: salary,
            punches: attendance.punches,
            rules: attendance.rules,
            year: year,
            month: month,
            now: now,
          ).firstOrNull?.month.net;
        },
      );
    }
  }

  // Rating rewards still to give, once the owner has set any (the Ratings
  // page's own wallets).
  var rewards = const <RewardWallet>[];
  final rates = settings?.ratingRewards ?? const [];
  final ratings = auth.can(Perm.ratings) && rates.any((r) => r.anything)
      ? _watch<RatingRepository>(context)
      : null;
  if (ratings != null && ratings.error == null) {
    ratings.load();
    ratings.loadPayouts();
    // Until the payments made are read every reward looks unpaid: no
    // reward message until then (flow review 34).
    final data = RewardData.of(context);
    rewards = data != null && data.payoutsKnown
        ? data.wallets
        : const <RewardWallet>[];
  }

  // A bill line from before cost prices were saved uses the product's cost
  // today, as Reports does.
  final costById = {for (final p in productList) p.id: p.costPrice};
  final messages = shopMessages(
    now: now,
    isAdmin: isAdmin,
    canSeeProfit: canSeeProfit,
    orders: orderList,
    sales: saleList,
    enquiries: enquiryList,
    stock: stockList,
    purchases: purchaseList,
    products: productList,
    expenses: expenseList,
    lateStaff: lateStaff,
    pay: pay,
    rewards: rewards,
    labourPhone: settings?.labourPhone,
    fallbackCost: (SaleItem line) => costById[line.recordId] ?? 0,
    unreadable: unreadable,
  );
  // Swiped away today on this phone: hidden until tomorrow.
  final hidden = AssistantHidden.instance;
  return AssistantData(
    messages: [
      for (final m in messages)
        if (!hidden.hides(m.key, now: now)) m,
    ],
    owing: isAdmin ? peopleOwing(saleList, orderList) : const [],
    sellers: isAdmin ? sellerDues(stockList) : const [],
    labour: isAdmin ? outsideLabourBalances(orderList) : const [],
    suppliers: isAdmin ? supplierBalances(purchaseList) : const [],
  );
}
