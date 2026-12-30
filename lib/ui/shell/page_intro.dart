import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/nav.dart' show kChatPath;
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../screens/settings/settings_help.dart';
import '../theme/app_theme.dart';
import '../widgets/input_sheet.dart';

/// What a page under More is for: one short line, shown under the page name,
/// and the fuller words behind the question mark. Null for a page that
/// explains itself (Home, the tabs, Settings, a record).
({String line, String more})? pageIntroFor(
  AppLocalizations l10n,
  String location,
) => switch (location) {
  kChatPath => (line: '', more: l10n.chatHelp),
  '/customers' => (line: l10n.lineCustomers, more: l10n.introCustomers),
  '/due-payments' => (line: l10n.lineDuePayments, more: l10n.introDuePayments),
  '/enquiries' => (line: l10n.lineEnquiries, more: l10n.introEnquiries),
  '/scanner' => (line: l10n.lineScanner, more: l10n.introScanner),
  '/admin/labels' => (line: l10n.lineLabels, more: l10n.introLabels),
  '/expenses' => (line: l10n.lineExpenses, more: l10n.introExpenses),
  '/suppliers' => (line: l10n.lineSuppliers, more: l10n.introSuppliers),
  '/reports' => (line: l10n.lineReports, more: l10n.introReports),
  '/admin/ratings' => (line: l10n.lineRatings, more: l10n.introRatings),
  '/admin/tasks' => (line: l10n.lineTasksAdmin, more: l10n.introTasksAdmin),
  '/tasks' => (line: l10n.lineTasksStaff, more: l10n.introTasksStaff),
  '/my-wallet' => (line: l10n.lineMyWallet, more: l10n.introMyWallet),
  '/admin/import-contacts' => (
    line: l10n.lineImportContacts,
    more: l10n.introImportContacts,
  ),
  '/products' => (line: l10n.lineProducts, more: l10n.introProducts),
  '/outside-labour' => (
    line: l10n.lineOutsideLabour,
    more: l10n.introOutsideLabour,
  ),
  '/owed-to-sellers' => (
    line: l10n.lineOwedToSellers,
    more: l10n.introOwedToSellers,
  ),
  _ when location.startsWith('/admin/settings/') => settingsIntroFor(
    l10n,
    location,
  ),
  '/admin/staff' => (line: l10n.lineStaff, more: l10n.introStaff),
  '/attendance' => (line: l10n.lineAttendance, more: l10n.introAttendance),
  _ => null,
};

/// The one short line under a page's name (owner's pick B, 22 Dec 2026:
/// nothing opens by itself any more).
class PageLine extends StatelessWidget {
  const PageLine({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final intro = pageIntroFor(context.l10n, location);
    if (intro == null || intro.line.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: Key('page-line-$location'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          intro.line,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}

/// The one question mark in a page's top bar. On a page with words of its
/// own it opens a small sheet: what the page is for, and the tour. On any
/// other page it starts the tour at once, as before.
class PageHelpButton extends StatelessWidget {
  const PageHelpButton({
    super.key,
    required this.location,
    required this.onTour,
  });

  final String location;
  final VoidCallback onTour;

  @override
  Widget build(BuildContext context) {
    final intro = pageIntroFor(context.l10n, location);
    return IconButton(
      key: const Key('page-tour'),
      tooltip: intro == null
          ? context.l10n.tourThisPage
          : context.l10n.setWhatIsThis,
      icon: const Icon(SolarIconsOutline.questionCircle),
      onPressed: intro == null
          ? onTour
          : () async {
              final tour = await showInputSheet<bool>(
                context: context,
                builder: (sheet) => InputSheet(
                  title: Text(sheet.l10n.setWhatIsThis),
                  content: Text(intro.more, key: const Key('page-help-words')),
                  actions: [
                    TextButton(
                      key: const Key('page-help-close'),
                      onPressed: () => Navigator.of(sheet).pop(false),
                      child: Text(sheet.l10n.homeCloseMenu),
                    ),
                    FilledButton(
                      key: const Key('page-help-tour'),
                      onPressed: () => Navigator.of(sheet).pop(true),
                      child: Text(sheet.l10n.helpStartTour),
                    ),
                  ],
                ),
              );
              if (tour == true && context.mounted) onTour();
            },
    );
  }
}
