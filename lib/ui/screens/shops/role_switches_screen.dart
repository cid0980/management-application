import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/shops/membership.dart';
import '../../../domain/shops/permissions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../shell/plus_room.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import '../../widgets/field_help.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/total_box.dart';
import 'staff_screen.dart' show roleLabel;

/// Where one role's switches are opened: `/admin/staff/roles/<role>`.
String rolePagePath(ShopRole role) => '/admin/staff/roles/${role.name}';

/// The page title for [location] when it is a role's switches ("Staff can"),
/// or null for any other page.
String? rolePageTitle(BuildContext context, String location) {
  const prefix = '/admin/staff/roles/';
  if (!location.startsWith(prefix)) return null;
  final role = roleFrom(location.substring(prefix.length));
  return context.l10n.rolesPageTitle(roleLabel(context, role));
}

/// What a group of switches is called.
String permGroupTitle(AppLocalizations l10n, PermGroup g) => switch (g) {
  PermGroup.sales => l10n.permGroupSales,
  PermGroup.repairs => l10n.permGroupRepairs,
  PermGroup.mobiles => l10n.permGroupMobiles,
  PermGroup.stock => l10n.permGroupStock,
  PermGroup.money => l10n.permGroupMoney,
  PermGroup.staff => l10n.permGroupStaff,
  PermGroup.settings => l10n.permGroupSettings,
};

/// A switch's name and its one line of help.
(String, String) permWords(AppLocalizations l10n, Perm p) => switch (p) {
  Perm.billMake => (l10n.permBillMake, l10n.permBillMakeHelp),
  Perm.billDiscount => (l10n.permBillDiscount, l10n.permBillDiscountHelp),
  Perm.billCancel => (l10n.permBillCancel, l10n.permBillCancelHelp),
  Perm.collectDue => (l10n.permCollectDue, l10n.permCollectDueHelp),
  Perm.financeReceived => (
    l10n.permFinanceReceived,
    l10n.permFinanceReceivedHelp,
  ),
  Perm.wallet => (l10n.permWallet, l10n.permWalletHelp),
  Perm.repairTake => (l10n.permRepairTake, l10n.permRepairTakeHelp),
  Perm.repairTechnician => (
    l10n.permRepairTechnician,
    l10n.permRepairTechnicianHelp,
  ),
  Perm.repairBack => (l10n.permRepairBack, l10n.permRepairBackHelp),
  Perm.repairCosts => (l10n.permRepairCosts, l10n.permRepairCostsHelp),
  Perm.phoneBuy => (l10n.permPhoneBuy, l10n.permPhoneBuyHelp),
  Perm.phonePrice => (l10n.permPhonePrice, l10n.permPhonePriceHelp),
  Perm.sellersPay => (l10n.permSellersPay, l10n.permSellersPayHelp),
  Perm.productEdit => (l10n.permProductEdit, l10n.permProductEditHelp),
  Perm.stockInCost => (l10n.permStockInCost, l10n.permStockInCostHelp),
  Perm.suppliers => (l10n.navSuppliers, l10n.permSuppliersHelp),
  Perm.deleteRecords => (l10n.permDeleteRecords, l10n.permDeleteRecordsHelp),
  Perm.importContacts => (l10n.navImportContacts, l10n.permImportContactsHelp),
  Perm.seeCosts => (l10n.permSeeCosts, l10n.permSeeCostsHelp),
  Perm.expenseAdd => (l10n.permExpenseAdd, l10n.permExpenseAddHelp),
  Perm.expenseEdit => (l10n.permExpenseEdit, l10n.permExpenseEditHelp),
  Perm.outsideLabour => (l10n.outsideLabour, l10n.permOutsideLabourHelp),
  Perm.reports => (l10n.navReports, l10n.permReportsHelp),
  Perm.homeMoney => (l10n.permHomeMoney, l10n.permHomeMoneyHelp),
  Perm.attendanceAll => (l10n.permAttendanceAll, l10n.permAttendanceAllHelp),
  Perm.salary => (l10n.permSalary, l10n.permSalaryHelp),
  Perm.ratings => (l10n.permRatings, l10n.permRatingsHelp),
  Perm.tasksGive => (l10n.permTasksGive, l10n.permTasksGiveHelp),
  Perm.staffManage => (l10n.permStaffManage, l10n.permStaffManageHelp),
  Perm.settings => (l10n.navSettings, l10n.permSettingsHelp),
  Perm.labels => (l10n.navLabels, l10n.permLabelsHelp),
};

/// The shop's old "Staff can see cost and profit" switch: Staff's start
/// value for "See cost and profit" until the owner sets it here.
bool oldStaffSeeCosts(BuildContext context) {
  try {
    return context.watch<SettingsRepository>().settings.staffSeeCosts;
  } on ProviderNotFoundException {
    return false;
  }
}

/// ONE ROLE'S SWITCHES (owner, 2026-12-28)
///
/// Opened from "Who can do what" on the Staff page. The same switch rows and
/// grouped cards as Settings. Only the owner changes them; anybody else who
/// gets here sees them greyed, with one line saying so. A change shows at
/// once and is sent when the phone is online (AuthState.setRolePermission).
class RoleSwitchesScreen extends StatelessWidget {
  const RoleSwitchesScreen({super.key, required this.role});

  final ShopRole role;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final l10n = context.l10n;
    final old = oldStaffSeeCosts(context);
    final owner = auth.isOwner;
    final heading = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(color: AppTheme.textSecondary);

    Widget group(PermGroup g) {
      final perms = Perm.values.where((p) => groupOf(p) == g).toList();
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Text(permGroupTitle(l10n, g), style: heading),
            ),
            LinedCard(
              children: [
                for (final (i, p) in perms.indexed) ...[
                  if (i > 0) LinedCard.line,
                  Builder(
                    builder: (context) {
                      final (title, help) = permWords(l10n, p);
                      final value = auth.roles.allows(
                        role,
                        p,
                        staffSeeCosts: old,
                      );
                      return IgnorePointer(
                        ignoring: !owner,
                        child: Opacity(
                          opacity: owner ? 1 : 0.6,
                          child: HelpSwitchRow(
                            switchKey: Key('perm-${role.name}-${p.name}'),
                            title: title,
                            help: help,
                            value: value,
                            onChanged: (v) =>
                                auth.setRolePermission(role, p, v),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    return ListView(
      key: Key('role-switches-${role.name}'),
      padding: PlusRoom.under(context, const EdgeInsets.all(16)),
      children: [
        if (!owner)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              l10n.rolesOnlyOwner,
              key: const Key('roles-only-owner'),
              style: const TextStyle(color: GreenWhite.inkMuted),
            ),
          ),
        for (final g in PermGroup.values) group(g),
        if (owner)
          Center(
            child: TextButton(
              key: Key('roles-reset-${role.name}'),
              onPressed: () async {
                final sure = await confirmSheet(
                  context,
                  title: l10n.rolesResetAsk(roleLabel(context, role)),
                  yes: l10n.rolesReset,
                  no: l10n.keep,
                );
                if (sure) await auth.resetRole(role, staffSeeCosts: old);
              },
              child: Text(l10n.rolesReset),
            ),
          ),
      ],
    );
  }
}
