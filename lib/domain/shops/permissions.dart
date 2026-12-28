/// WHAT EACH ROLE MAY DO (owner, 2026-12-28)
///
/// The owner turns each of these on or off per role, on the Staff page
/// ("Who can do what"). The owner's own access is never switched: the owner
/// can do everything, so nobody can lock the shop out of itself.
///
/// **Start values match what each role could do before roles had switches**,
/// so a shop that never opens the page works exactly as it did:
/// - Admin: everything.
/// - Staff: what staff could do before (bill, sell, take repairs, buy
///   phones, add products and expenses). "See cost and profit" starts as
///   the shop's old Settings switch (`staffSeeCosts`). Cancelling a
///   finished bill and the wallet start off (flow review fixes 1 and 2).
/// - Technician (new): repairs, adding expenses, reprinting stickers.
///
/// Stored in `shops/{shopId}/roles/current` as one map per role, keyed by
/// [Perm.name]. A key that is not there reads as the start value, so old
/// shops and new switches need no migration. firestore.rules reads the same
/// document with the same start values: keep [kStaffStart] and
/// [kTechnicianStart] in step with `staffStart` and `techStart` there.
library;

import 'membership.dart';

/// Every switch, in the order the page shows them.
enum Perm {
  // Sales & bills
  billMake,
  billDiscount,
  billCancel,
  collectDue,
  financeReceived,
  wallet,
  // Repairs
  repairTake,
  repairTechnician,
  repairBack,
  repairCosts,
  // Mobiles
  phoneBuy,
  phonePrice,
  sellersPay,
  // Stock
  productEdit,
  stockInCost,
  suppliers,
  deleteRecords,
  importContacts,
  // Money
  seeCosts,
  expenseAdd,
  expenseEdit,
  outsideLabour,
  reports,
  homeMoney,
  // Staff
  attendanceAll,
  salary,
  ratings,
  tasksGive,
  staffManage,
  // Settings
  settings,
  labels,
}

/// The groups the page shows, in the app's own order.
enum PermGroup { sales, repairs, mobiles, stock, money, staff, settings }

PermGroup groupOf(Perm p) => switch (p) {
  Perm.billMake ||
  Perm.billDiscount ||
  Perm.billCancel ||
  Perm.collectDue ||
  Perm.financeReceived ||
  Perm.wallet => PermGroup.sales,
  Perm.repairTake ||
  Perm.repairTechnician ||
  Perm.repairBack ||
  Perm.repairCosts => PermGroup.repairs,
  Perm.phoneBuy || Perm.phonePrice || Perm.sellersPay => PermGroup.mobiles,
  Perm.productEdit ||
  Perm.stockInCost ||
  Perm.suppliers ||
  Perm.deleteRecords ||
  Perm.importContacts => PermGroup.stock,
  Perm.seeCosts ||
  Perm.expenseAdd ||
  Perm.expenseEdit ||
  Perm.outsideLabour ||
  Perm.reports ||
  Perm.homeMoney => PermGroup.money,
  Perm.attendanceAll ||
  Perm.salary ||
  Perm.ratings ||
  Perm.tasksGive ||
  Perm.staffManage => PermGroup.staff,
  Perm.settings || Perm.labels => PermGroup.settings,
};

/// What staff start with: what staff could do before the switches.
const Set<Perm> kStaffStart = {
  Perm.billMake,
  Perm.billDiscount,
  Perm.repairTake,
  Perm.phoneBuy,
  Perm.productEdit,
  Perm.expenseAdd,
  Perm.labels,
};

/// What a technician starts with: repairs only.
const Set<Perm> kTechnicianStart = {
  Perm.repairTake,
  Perm.expenseAdd,
  Perm.labels,
};

/// The start value of [p] for [role] (the owner is never asked).
bool startValue(ShopRole role, Perm p) => switch (role) {
  ShopRole.admin => true,
  ShopRole.staff => kStaffStart.contains(p),
  ShopRole.technician => kTechnicianStart.contains(p),
};

/// The roles whose switches the owner sets.
const List<ShopRole> kSwitchedRoles = [
  ShopRole.admin,
  ShopRole.staff,
  ShopRole.technician,
];

/// The switches as the owner set them. Only what was changed is stored;
/// everything else is its start value.
class RolePermissions {
  const RolePermissions([this._stored = const {}]);

  final Map<ShopRole, Map<Perm, bool>> _stored;

  static const RolePermissions starting = RolePermissions();

  /// What the owner saved for [p] on [role], or null when it was never set.
  bool? stored(ShopRole role, Perm p) => _stored[role]?[p];

  /// Whether [role] may do [p]. [staffSeeCosts] is the shop's old Settings
  /// switch: it is what "See cost and profit" reads for Staff until the
  /// owner sets that switch here.
  bool allows(ShopRole role, Perm p, {bool staffSeeCosts = false}) {
    final saved = stored(role, p);
    if (saved != null) return saved;
    if (p == Perm.seeCosts && role == ShopRole.staff) return staffSeeCosts;
    return startValue(role, p);
  }

  /// How many of the switches are on for [role].
  int countOn(ShopRole role, {bool staffSeeCosts = false}) => Perm.values
      .where((p) => allows(role, p, staffSeeCosts: staffSeeCosts))
      .length;

  RolePermissions withValue(ShopRole role, Perm p, bool value) {
    final next = {
      for (final e in _stored.entries) e.key: Map<Perm, bool>.of(e.value),
    };
    (next[role] ??= {})[p] = value;
    return RolePermissions(next);
  }

  /// Reads the stored document. Unknown roles and keys are skipped, so a
  /// switch added by a newer app does nothing on an older one.
  static RolePermissions fromMap(Map<String, Object?>? map) {
    if (map == null) return starting;
    final out = <ShopRole, Map<Perm, bool>>{};
    for (final role in kSwitchedRoles) {
      final raw = map[role.name];
      if (raw is! Map) continue;
      final perms = <Perm, bool>{};
      for (final p in Perm.values) {
        final v = raw[p.name];
        if (v is bool) perms[p] = v;
      }
      if (perms.isNotEmpty) out[role] = perms;
    }
    return RolePermissions(out);
  }

  /// One role's switches as written to the document.
  static Map<String, Object?> roleMap(Map<Perm, bool> perms) => {
    for (final e in perms.entries) e.key.name: e.value,
  };
}
