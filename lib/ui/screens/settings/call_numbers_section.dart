import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/phone.dart' show formatPhone;
import '../../../domain/service/status_link.dart' show kOwnerCallKey;
import '../../../l10n/l10n.dart';
import '../../widgets/supplier_message.dart' show askSupplierNumber;
import '../../widgets/total_box.dart';
import '../attendance/attendance_screens.dart' show ShopMembers;
import 'settings_rows.dart';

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
    Widget row(String key, String name, String none) {
      final phone = phones[key] ?? '';
      return SettingsRow(
        key: Key('call-number-$key'),
        icon: SolarIconsOutline.user,
        title: name,
        subtitle: phone.isEmpty ? none : formatPhone(phone),
        end: phone.isEmpty
            ? SolarIconsOutline.addCircle
            : SolarIconsOutline.pen,
        onTap: () => _edit(context, key, name),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinedCard(
            children: [row(kOwnerCallKey, l10n.callOwner, l10n.callOwnerNone)],
          ),
          if (_signedIn(context))
            ShopMembers(
              builder: (members) {
                // The owner has the row above.
                final staff = [
                  for (final m in members)
                    if (!m.isOwner) m,
                ];
                if (staff.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.callStaffTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      LinedCard(
                        children: [
                          for (final (i, m) in staff.indexed) ...[
                            if (i > 0) LinedCard.line,
                            row(m.uid, m.label, l10n.callStaffNone),
                          ],
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
