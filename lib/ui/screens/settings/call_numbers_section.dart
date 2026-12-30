import 'package:flutter/material.dart';

import '../../../domain/shops/membership.dart';
import '../../theme/green_white.dart';
import 'settings_look.dart';
import '../../widgets/person_photo.dart';
import '../../widgets/page_top.dart';

import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/phone.dart' show formatPhone;
import '../../../domain/service/status_link.dart' show kOwnerCallKey;
import '../../../l10n/l10n.dart';
import '../../widgets/supplier_message.dart' show askSupplierNumber;
import '../attendance/attendance_screens.dart' show ShopMembers;

/// WHO THE CUSTOMER CALLS ABOUT THEIR REPAIR (owner, 2026-12-29)
///
/// The Call button on the repair status page rings the technician on the
/// job. Their numbers are here, and the owner's, who is called for outside
/// labour, when nobody is on the job, and for a technician with no number.
class CallNumbersSection extends StatelessWidget {
  const CallNumbersSection({super.key, required this.phones});

  final Map<String, String> phones;

  Future<void> _edit(BuildContext context, String key, String name) async {
    final settings = context.read<SettingsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final now = phones[key] ?? '';
    final typed = await askSupplierNumber(
      context,
      supplier: name,
      initial: now,
      title: l10n.callNumberOf(name),
      canClear: true,
      label: l10n.phoneNumber,
      help: l10n.callNumbersHelp,
    );
    if (typed == null || typed == now) return;
    final result = await settings.setCallPhone(key, typed);
    messenger.showSnackBar(
      SnackBar(content: Text(result.ok ? l10n.callNumberSaved : result.error!)),
    );
  }

  /// Nobody is signed in where the page is shown on its own (a test).
  static bool _signedIn(BuildContext context) {
    try {
      context.read<AuthState>();
      return true;
    } on ProviderNotFoundException {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget row(
      String key,
      String name,
      String none, {
      String photo = '',
      bool green = false,
    }) {
      final phone = phones[key] ?? '';
      return InkWell(
        key: Key('call-number-$key'),
        onTap: () => _edit(context, key, name),
        child: Container(
          decoration: kRowLine,
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              PersonPhoto(
                photo: photo,
                size: 42,
                child: LetterDot(name, green: green),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: kRowName),
                    Text(
                      phone.isEmpty ? none : formatPhone(phone),
                      style: kRowSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                phone.isEmpty
                    ? SolarIconsOutline.addCircle
                    : SolarIconsOutline.pen,
                size: 22,
                color: GreenWhite.greenInk,
              ),
            ],
          ),
        ),
      );
    }

    Widget page(List<ShopMember> members) {
      // The owner has a row of their own.
      final staff = [
        for (final m in members)
          if (!m.isOwner) m,
      ];
      final keys = [kOwnerCallKey, for (final m in staff) m.uid];
      final have = keys.where((k) => (phones[k] ?? '').isNotEmpty).length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageTop(line: l10n.setCallHave('$have', '${keys.length}')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row(
                  kOwnerCallKey,
                  l10n.callOwner,
                  l10n.callOwnerNone,
                  photo:
                      members.where((m) => m.isOwner).firstOrNull?.photo ?? '',
                  green: true,
                ),
                if (staff.isNotEmpty) ...[
                  PartName(l10n.callStaffTitle),
                  for (final (i, m) in staff.indexed)
                    row(
                      m.uid,
                      m.label,
                      l10n.callStaffNone,
                      photo: m.photo,
                      green: i.isOdd,
                    ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return _signedIn(context) ? ShopMembers(builder: page) : page(const []);
  }
}
