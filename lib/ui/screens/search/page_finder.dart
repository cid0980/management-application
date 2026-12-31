import '../../../domain/shops/permissions.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../ratings/reward_wallets.dart';
import '../../../app/auth_state.dart';
import '../../../app/nav.dart';
import '../../../l10n/l10n.dart';
import '../settings/settings_screen.dart' show SettingsPage, settingsTitleFor;

/// Pages whose name (in the phone's language or English) or usual words
/// match: "exp" finds Expenses, "gst" the shop details, "print" the label
/// printer. Only pages this person can open. Used by Search and by the box
/// on More, so both find the same pages.
List<(String, IconData, String)> pagesFor(BuildContext context, String query) {
  final q = query.trim().toLowerCase();
  if (q.length < 2) return const [];
  final l10n = context.l10n;
  final isAdmin = _can(context, Perm.settings);
  bool hit(String title, [String english = '', String words = '']) =>
      title.toLowerCase().contains(q) ||
      english.toLowerCase().contains(q) ||
      words.split(' ').any((w) => w.isNotEmpty && w.startsWith(q));
  final out = <(String, IconData, String)>[
    for (final item in kNavItems)
      if (item.visibleWith((p) => _can(context, p)) &&
          (item.path != '/my-wallet' || rewardsEverSet(context)) &&
          hit(item.labelIn(l10n), item.label, _navWords[item.path] ?? ''))
        (item.labelIn(l10n), item.icon, item.path),
    if (isAdmin)
      for (final page in SettingsPage.values)
        if (hit(
          settingsTitleFor(context, '/admin/settings/${page.name}') ?? '',
          page.name,
          _settingsWords[page] ?? '',
        ))
          (
            settingsTitleFor(context, '/admin/settings/${page.name}') ??
                page.name,
            SolarIconsOutline.settings,
            '/admin/settings/${page.name}',
          ),
  ];
  return out;
}

/// The words people use for a page that are not in its name.
const _navWords = {
  '/expenses': 'spent spending money out rent tea salary bills paid',
  '/suppliers':
      'supplier suppliers purchase owed due pay udhaar vendor wholesale',
  '/outside-labour': 'outside labour worker technician mechanic owed pay',
  '/reports': 'profit takings sales today month export csv excel',
  '/due-payments': 'owed owes pending credit balance udhaar',
  '/owed-to-sellers': 'owed seller balance pay advance purchase udhaar',
  '/admin/labels': 'sticker barcode qr print',
  '/scanner': 'barcode qr imei camera',
  '/admin/staff': 'team employee worker invite',
  '/products': 'stock items accessories spares',
  '/admin/tasks': 'todo jobs chores',
  '/my-wallet': 'reward money earned paid stars rating bonus',
  '/inventory/second-hand': 'phones mobiles stock used',
  '/service': 'repairs jobs fix',
};

const _settingsWords = {
  SettingsPage.shop: 'gst gstin address phone invoice logo name',
  SettingsPage.language: 'tamil hindi english',
  SettingsPage.printer: 'label print bluetooth sticker',
  SettingsPage.reminders: 'notification alarm morning alert',
  SettingsPage.voice: 'speak say aloud sound tamil hindi announcement',
  SettingsPage.afterSaving:
      'print whatsapp automatic auto job sheet bill label',
  SettingsPage.web: 'rating review link website',
  SettingsPage.chat: 'assistant chat ai words buttons speak voice',
  SettingsPage.callNumbers: 'phone technician owner status link customer',
  SettingsPage.ratingAnswers: 'rating review stars feedback customer',
  SettingsPage.warranty: 'guarantee days',
  SettingsPage.checklist: 'delivery test check',
  SettingsPage.brands: 'models phone make',
  SettingsPage.cardCharge: 'card debit credit swipe surcharge percent',
  SettingsPage.usualPay: 'cash upi debit credit card default payment method',
  SettingsPage.ratingRewards: 'staff reward star rating bonus incentive',
};

bool _can(BuildContext context, Perm p) {
  try {
    return Provider.of<AuthState>(context, listen: false).can(p);
  } on ProviderNotFoundException {
    return false;
  }
}
