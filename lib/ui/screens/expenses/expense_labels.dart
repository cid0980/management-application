import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// An expense kind (stored in English) in the phone's language.
String expenseKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'Parts' => l10n.expenseKindParts,
  'Tea & food' => l10n.expenseKindTea,
  'Rent' => l10n.expenseKindRent,
  'Electricity' => l10n.expenseKindPower,
  'Salary' => l10n.expenseKindSalary,
  'Staff reward' => l10n.expenseKindStaffReward,
  'Transport' => l10n.expenseKindTransport,
  'Shop supplies' => l10n.expenseKindSupplies,
  'Other' => l10n.expenseKindOther,
  _ => kind,
};

IconData expenseKindIcon(String kind) => switch (kind) {
  'Parts' => SolarIconsOutline.cpu,
  'Tea & food' => SolarIconsOutline.cupHot,
  'Rent' => SolarIconsOutline.shop_2,
  'Electricity' => SolarIconsOutline.bolt,
  'Salary' => SolarIconsOutline.userId,
  'Staff reward' => SolarIconsOutline.star,
  'Transport' => SolarIconsOutline.scooter,
  'Shop supplies' => SolarIconsOutline.bag,
  _ => SolarIconsOutline.banknote,
};

/// Cash, UPI and Card read the same in every language the app speaks.
String expenseMethodLabel(AppLocalizations l10n, String method) =>
    method == 'Cash' ? l10n.expenseCash : method;
