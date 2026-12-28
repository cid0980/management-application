import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../data/settings_repository.dart';
import '../../domain/shops/permissions.dart';
import '../../l10n/l10n.dart';

/// Whether the person holding this phone may do [p]: the owner always,
/// everyone else by their role's switch on the Staff page (permissions.dart).
/// A screen pumped with no sign-in above it — a test — may do everything,
/// as before the switches. [listen] false for use in a tap or a save.
bool canDo(BuildContext context, Perm p, {bool listen = true}) {
  if (p == Perm.seeCosts) return canSeeMargins(context, listen: listen);
  try {
    final auth = listen
        ? context.watch<AuthState>()
        : context.read<AuthState>();
    return auth.can(p);
  } on ProviderNotFoundException {
    return true;
  }
}

/// Whether the person holding this phone may see cost prices and profit:
/// the "See cost and profit" switch of their role. For Staff it starts as
/// the shop's old Settings switch (`ShopSettings.staffSeeCosts`) until the
/// owner sets it on the roles page. A screen pumped without either store
/// above it — a test — shows everything, as before.
///
/// This hides the figures on the screen; it is not a security boundary. The
/// records themselves are still the shop's, readable by its members.
/// [listen] false for use in a tap or a save.
bool canSeeMargins(BuildContext context, {bool listen = true}) {
  AuthState auth;
  try {
    auth = listen ? context.watch<AuthState>() : context.read<AuthState>();
  } on ProviderNotFoundException {
    return true;
  }
  var old = false;
  try {
    final settings = listen
        ? context.watch<SettingsRepository>()
        : context.read<SettingsRepository>();
    old = settings.settings.staffSeeCosts;
  } on ProviderNotFoundException {
    // No settings above (a test): the old switch reads as on, as before.
    old = true;
  }
  return auth.can(Perm.seeCosts, staffSeeCosts: old);
}

/// Whether the person holding this phone may set a phone's selling price
/// (owner, 2026-12-21): the "Set a phone's selling price" switch. Staff who
/// may see costs still need this switch. A screen pumped with no sign-in
/// above it — a test — may, as [canSeeMargins] does. [listen] false for use
/// in a tap.
bool isShopAdmin(BuildContext context, {bool listen = true}) =>
    canDo(context, Perm.phonePrice, listen: listen);

/// For the start of a form or a step that needs [p]: true when the person
/// may, otherwise says so in one line at the bottom of the screen and is
/// false. A screen with no sign-in above it (a test) may.
bool mayOrSay(BuildContext context, Perm p) {
  if (canDo(context, p, listen: false)) return true;
  ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(context.l10n.permNotForYou)));
  return false;
}
