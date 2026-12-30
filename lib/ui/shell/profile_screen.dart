import '../widgets/person_photo.dart';
import '../../domain/shops/permissions.dart';
import '../screens/shops/staff_screen.dart' show roleLabel;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/auth_state.dart';
import '../../app/nav.dart';
import '../../domain/settings/languages.dart';
import '../../l10n/l10n.dart';
import '../screens/attendance/attendance_screens.dart';
import '../theme/app_theme.dart';
import '../theme/forest.dart';
import '../theme/green_white.dart';
import '../widgets/rise_in.dart';
import 'more_screen.dart' show confirmSignOut, openDeleteAccountSheet;
import 'plus_room.dart';

/// MY PROFILE: opened by tapping the My day card on More (owner,
/// 2026-12-22).
///
/// Who you are in this shop, your payslips, and the way out. Logout and
/// Delete my account are the same as on More (asked first, same sheets);
/// they stay on More as well.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final user = auth.user;
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    final heading = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: AppTheme.textSecondary);
    // The language the app is showing: the shop's.
    final language =
        languageFrom(Localizations.localeOf(context).languageCode) ??
        kDefaultLanguage;
    final attendance = attendanceOf(context);
    // Shop details and language are Settings; the team's payslips go with
    // seeing everyone's attendance (the role switches, permissions.dart).
    final isAdmin = auth.can(Perm.settings);
    final seesTeam = auth.can(Perm.attendanceAll);

    Widget group(List<Widget> rows) => Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            r,
          ],
        ],
      ),
    );
    Widget fact(
      Key key,
      IconData icon,
      String title,
      String value, {
      VoidCallback? onTap,
    }) => ListTile(
      key: key,
      onTap: onTap,
      leading: Icon(icon, color: GreenWhite.greenInk),
      title: Text(title),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 180),
        child: Text(
          value,
          textAlign: TextAlign.end,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, color: GreenWhite.inkMuted),
        ),
      ),
    );

    return ListView(
      padding: PlusRoom.under(
        context,
        const EdgeInsets.fromLTRB(16, 24, 16, 24),
      ),
      children: riseEach([
        // The letter large, the name, the email.
        Center(
          child: PersonPhoto(
            photo: user?.photo ?? '',
            size: 80,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: GreenWhite.green,
              foregroundColor: GreenWhite.onGreen,
              child: Text(
                user?.initials ?? '?',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user?.label ?? l10n.signedOut,
          key: const Key('profile-name'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Forest.ink900,
          ),
        ),
        if ((user?.email ?? '').isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            user!.email,
            key: const Key('profile-email'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: GreenWhite.inkMuted),
          ),
        ],
        const SizedBox(height: 20),
        group([
          if (auth.shopName != null && auth.shopName!.isNotEmpty)
            fact(
              const Key('profile-shop'),
              SolarIconsOutline.shop,
              l10n.profileShop,
              auth.shopName!,
              // The shop's own details, for the owner (asked for 22 Dec 2026).
              onTap: isAdmin
                  ? () => openPage(context, '/admin/settings/shop')
                  : null,
            ),
          fact(
            const Key('profile-role'),
            SolarIconsOutline.userId,
            l10n.profileRole,
            user == null ? l10n.roleStaff : roleLabel(context, user.shopRole),
          ),
          // The language is the shop's: the owner changes it in Settings,
          // staff are told who sets it.
          ListTile(
            key: const Key('profile-language'),
            leading: const Icon(
              SolarIconsOutline.globus,
              color: GreenWhite.greenInk,
            ),
            title: Text(l10n.language),
            subtitle: isAdmin ? null : Text(l10n.profileLanguageShop),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  kLanguageNames[language] ?? '',
                  style: const TextStyle(
                    fontSize: 15,
                    color: GreenWhite.inkMuted,
                  ),
                ),
                if (isAdmin) ...[
                  const SizedBox(width: 4),
                  const Icon(SolarIconsOutline.altArrowRight),
                ],
              ],
            ),
            onTap: isAdmin
                ? () => openPage(context, '/admin/settings/language')
                : null,
          ),
          if (attendance != null && user != null)
            ListTile(
              key: const Key('profile-payslips'),
              leading: const Icon(
                SolarIconsOutline.wallet,
                color: GreenWhite.greenInk,
              ),
              title: Text(l10n.profilePayslips),
              subtitle: Text(
                seesTeam
                    ? l10n.profilePayslipsOwner
                    : l10n.profilePayslipsStaff,
              ),
              trailing: const Icon(SolarIconsOutline.altArrowRight),
              // Staff: their own month, where the payslip is printed. The
              // owner: everybody, with "Print all payslips".
              onTap: () => openPage(
                context,
                seesTeam
                    ? '/attendance'
                    : '/attendance/${user.uid}'
                          '?name=${Uri.encodeComponent(user.label)}',
              ),
            ),
        ]),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
          child: Text(l10n.profileAccount, style: heading),
        ),
        group([
          ListTile(
            key: const Key('profile-logout'),
            leading: const Icon(
              SolarIconsOutline.logout,
              color: GreenWhite.greenInk,
            ),
            title: Text(l10n.navLogout),
            onTap: () => confirmSignOut(context),
          ),
          ListTile(
            key: const Key('profile-delete-account'),
            leading: Icon(SolarIconsOutline.userMinus, color: error),
            title: Text(l10n.deleteMyAccount, style: TextStyle(color: error)),
            onTap: () => openDeleteAccountSheet(context),
          ),
        ]),
      ]),
    );
  }
}
