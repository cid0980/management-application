import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../data/settings_repository.dart';

/// Whether the person holding this phone may see cost prices and profit.
///
/// Admins always; staff only when the owner has turned on "Staff can see cost
/// and profit" in Settings (see `ShopSettings.staffSeeCosts`). A screen pumped
/// without either store above it — a test — shows everything, as before.
///
/// This hides the figures on the screen; it is not a security boundary. The
/// records themselves are still the shop's, readable by its members.
/// [listen] false for use in a tap or a save.
bool canSeeMargins(BuildContext context, {bool listen = true}) {
  try {
    final auth = listen
        ? context.watch<AuthState>()
        : context.read<AuthState>();
    if (auth.isAdmin) return true;
  } on ProviderNotFoundException {
    return true;
  }
  try {
    final settings = listen
        ? context.watch<SettingsRepository>()
        : context.read<SettingsRepository>();
    return settings.settings.staffSeeCosts;
  } on ProviderNotFoundException {
    return true;
  }
}

/// Whether the person holding this phone is an admin: only an admin sets a
/// phone's selling price (owner, 2026-12-21). Staff who may see costs are
/// still staff. A screen pumped with no sign-in above it — a test — is an
/// admin, as [canSeeMargins] does. [listen] false for use in a tap.
bool isShopAdmin(BuildContext context, {bool listen = true}) {
  try {
    final auth = listen
        ? context.watch<AuthState>()
        : context.read<AuthState>();
    return auth.isAdmin;
  } on ProviderNotFoundException {
    return true;
  }
}
