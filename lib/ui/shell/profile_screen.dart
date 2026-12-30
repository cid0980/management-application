import '../widgets/page_top.dart';
import '../widgets/page_buttons.dart';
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
    // The language the app is showing: the shop's.
    final language =
        languageFrom(Localizations.localeOf(context).languageCode) ??
        kDefaultLanguage;
    final attendance = attendanceOf(context);
    // Shop details and language are Settings; the team's payslips go with
    // seeing everyone's attendance (the role switches, permissions.dart).
    final isAdmin = auth.can(Perm.settings);
    final seesTeam = auth.can(Perm.attendanceAll);

    // The name of the thing small, the shop's own word for it under it.
    Widget fact(
      Key key,
      IconData icon,
      String title,
      String value, {
      String under = '',
      VoidCallback? onTap,
    }) => InkWell(
      key: key,
      onTap: onTap,
      child: DecoratedBox(
        decoration: kRowLine,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              Icon(icon, color: GreenWhite.greenInk),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: kRowSmall),
                    Text(value, style: kRowName),
                    if (under.isNotEmpty) Text(under, style: kRowSmall),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  SolarIconsOutline.altArrowRight,
                  color: GreenWhite.ink,
                ),
            ],
          ),
        ),
      ),
    );

    return ListView(
      padding: PlusRoom.under(context, const EdgeInsets.only(bottom: 24)),
      children: [
        const PageTop(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: riseEach([
              // The picture large, the name and the email beside it.
              DecoratedBox(
                decoration: kRowLine,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    children: [
                      PersonPhoto(
                        photo: user?.photo ?? '',
                        size: 84,
                        child: LetterDot(
                          user?.label ?? '',
                          letters: user?.initials ?? '?',
                          size: 84,
                          green: true,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.label ?? l10n.signedOut,
                              key: const Key('profile-name'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: GreenWhite.ink,
                              ),
                            ),
                            if ((user?.email ?? '').isNotEmpty)
                              Text(
                                user!.email,
                                key: const Key('profile-email'),
                                style: kRowSmall,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (auth.shopName != null && auth.shopName!.isNotEmpty)
                fact(
                  const Key('profile-shop'),
                  SolarIconsOutline.shop,
                  l10n.profileShop,
                  auth.shopName!,
                  // The shop's own details, for the owner (asked for 22 Dec
                  // 2026).
                  onTap: isAdmin
                      ? () => openPage(context, '/admin/settings/shop')
                      : null,
                ),
              fact(
                const Key('profile-role'),
                SolarIconsOutline.userId,
                l10n.profileRole,
                user == null
                    ? l10n.roleStaff
                    : roleLabel(context, user.shopRole),
              ),
              // The language is the shop's: the owner changes it in Settings,
              // staff are told who sets it.
              fact(
                const Key('profile-language'),
                SolarIconsOutline.globus,
                l10n.language,
                kLanguageNames[language] ?? '',
                under: isAdmin ? '' : l10n.profileLanguageShop,
                onTap: isAdmin
                    ? () => openPage(context, '/admin/settings/language')
                    : null,
              ),
              if (attendance != null && user != null)
                fact(
                  const Key('profile-payslips'),
                  SolarIconsOutline.wallet,
                  l10n.profilePayslips,
                  seesTeam
                      ? l10n.profilePayslipsOwner
                      : l10n.profilePayslipsStaff,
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
              ListPartHead(l10n.profileAccount),
              const SizedBox(height: 6),
              WideButton(
                key: const Key('profile-logout'),
                icon: SolarIconsOutline.logout,
                label: l10n.navLogout,
                onPressed: () => confirmSignOut(context),
              ),
              const SizedBox(height: 12),
              WideButton(
                key: const Key('profile-delete-account'),
                icon: SolarIconsOutline.userMinus,
                label: l10n.deleteMyAccount,
                danger: true,
                onPressed: () => openDeleteAccountSheet(context),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
