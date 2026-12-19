import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/nav.dart';
import '../../../data/customer_repository.dart';
import '../../../data/product_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/dashboard/setup_steps.dart';
import '../../../domain/settings/shop_settings.dart' show kDefaultDiscountTypes;
import '../../../l10n/l10n.dart';
import '../../theme/forest.dart';
import '../../theme/green_white.dart';
import '../../widgets/chase_border.dart';

/// Whether the owner hid the checklist, and the steps already seen done
/// (so a shop's phone, logo and staff are not read again on every start).
/// Kept on the phone, per shop.
class SetupPrefs {
  const SetupPrefs();

  /// Bumped when the card is brought back from Settings, so a Home that is
  /// still open shows it again.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  static String _hiddenKey(String shop) => 'setup.hidden.$shop';
  static String _doneKey(String shop) => 'setup.done.$shop';

  Future<bool> hidden(String shop) async {
    try {
      return await SharedPreferencesAsync().getBool(_hiddenKey(shop)) ?? false;
    } catch (_) {
      // No storage to ask: show it (it can still be hidden for this run).
      return false;
    }
  }

  Future<void> setHidden(String shop, bool hidden) async {
    try {
      await SharedPreferencesAsync().setBool(_hiddenKey(shop), hidden);
    } catch (_) {
      // Not stored: it may show once more after a restart. Harmless.
    }
    if (!hidden) changes.value++;
  }

  Future<Set<SetupStep>> remembered(String shop) async {
    try {
      final names =
          await SharedPreferencesAsync().getStringList(_doneKey(shop)) ??
          const <String>[];
      return {
        for (final s in SetupStep.values)
          if (names.contains(s.name)) s,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> remember(String shop, Set<SetupStep> done) async {
    try {
      await SharedPreferencesAsync().setStringList(_doneKey(shop), [
        for (final s in done) s.name,
      ]);
    } catch (_) {
      // Not stored: read again next time.
    }
  }
}

/// GET YOUR SHOP READY (owner only): the steps that make the app's best
/// parts work, each one tap from its page. Gone once everything is done, or
/// when the owner hides it (Settings brings it back).
class SetupCard extends StatefulWidget {
  const SetupCard({super.key, required this.shopId, this.prefs});

  final String? shopId;
  final SetupPrefs? prefs;

  @override
  State<SetupCard> createState() => _SetupCardState();
}

class _SetupCardState extends State<SetupCard> {
  /// Hidden until the phone says otherwise: nothing flashes up and away.
  bool _hidden = true;
  bool _expanded = false;
  Set<SetupStep> _remembered = {};
  bool? _phoneAndAddress;
  bool? _logo;
  bool? _staff;
  bool _finishing = false;

  /// Brought back from Settings: stays up, opened out, even when every
  /// step is done, until Home is left.
  bool _broughtBack = false;

  SetupPrefs get _prefs => widget.prefs ?? const SetupPrefs();

  @override
  void initState() {
    super.initState();
    SetupPrefs.changes.addListener(_bringBack);
    _start();
  }

  @override
  void didUpdateWidget(SetupCard old) {
    super.didUpdateWidget(old);
    if (old.shopId != widget.shopId) _start();
  }

  @override
  void dispose() {
    SetupPrefs.changes.removeListener(_bringBack);
    super.dispose();
  }

  void _bringBack() {
    _broughtBack = true;
    _expanded = true;
    _start();
  }

  Future<void> _start() async {
    final shop = widget.shopId;
    if (shop == null || shop.isEmpty) {
      if (mounted) setState(() => _hidden = true);
      return;
    }
    final hidden = await _prefs.hidden(shop);
    final remembered = await _prefs.remembered(shop);
    if (!mounted || widget.shopId != shop) return;
    setState(() {
      _hidden = hidden;
      _remembered = remembered;
      _finishing = false;
    });
    if (!hidden) await _readFacts();
  }

  /// The shop's phone and address, its logo, and whether anybody else works
  /// here: read once, and not again once seen done.
  Future<void> _readFacts() async {
    final shop = widget.shopId;
    if (shop == null || shop.isEmpty) return;
    final shops = _maybeRead<ShopRepository?>();
    final settings = _maybeRead<SettingsRepository>();
    final known = _remembered;

    Future<bool?> phoneAndAddress() async {
      if (known.contains(SetupStep.shopDetails)) return true;
      if (shops == null) return null;
      try {
        final s = await shops.load(shop);
        if (s == null) return null;
        return s.phone.trim().isNotEmpty && s.address.trim().isNotEmpty;
      } catch (_) {
        return null;
      }
    }

    Future<bool?> logo() async {
      if (known.contains(SetupStep.logo)) return true;
      try {
        return await settings?.hasLogo();
      } catch (_) {
        return null;
      }
    }

    Future<bool?> staff() async {
      if (known.contains(SetupStep.staff)) return true;
      if (shops == null) return null;
      try {
        const wait = Duration(seconds: 15);
        final members = await shops.watchMembers(shop).first.timeout(wait);
        if (members.length > 1) return true;
        final invites = await shops.watchInvites(shop).first.timeout(wait);
        return invites.isNotEmpty;
      } catch (_) {
        return null;
      }
    }

    final (a, b, c) = await (phoneAndAddress(), logo(), staff()).wait;
    if (!mounted || widget.shopId != shop) return;
    setState(() {
      _phoneAndAddress = a;
      _logo = b;
      _staff = c;
    });
    final seen = {
      ..._remembered,
      if (a == true) SetupStep.shopDetails,
      if (b == true) SetupStep.logo,
      if (c == true) SetupStep.staff,
    };
    if (seen.length != _remembered.length) {
      _remembered = seen;
      await _prefs.remember(shop, seen);
    }
  }

  T? _maybeRead<T>() {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  SetupFacts _facts(BuildContext context) {
    SettingsRepository? settings;
    CustomerRepository? customers;
    ProductRepository? products;
    try {
      settings = context.watch<SettingsRepository>();
    } on ProviderNotFoundException {
      settings = null;
    }
    try {
      customers = context.watch<CustomerRepository>();
    } on ProviderNotFoundException {
      customers = null;
    }
    try {
      products = context.watch<ProductRepository>();
    } on ProviderNotFoundException {
      products = null;
    }
    final s = settings != null && !settings.loading && settings.error == null
        ? settings.settings
        : null;
    return SetupFacts(
      hasPhoneAndAddress: _phoneAndAddress,
      hasLogo: _logo,
      rewardsOn: s == null ? null : s.rewardEvery > 0,
      // The usual three come with every shop: done once changed, or once
      // the owner has looked at them from here.
      hasDiscounts: s == null
          ? null
          : _remembered.contains(SetupStep.discounts) ||
                !mapEquals(s.discountTypes, kDefaultDiscountTypes),
      hasWarranty: s == null ? null : s.repairWarrantyDays > 0,
      hasStaff: _staff,
      hasCustomers:
          customers == null || customers.loading || customers.error != null
          ? null
          : customers.customers.isNotEmpty,
      hasProducts:
          products == null || products.loading || products.error != null
          ? null
          : products.products.isNotEmpty,
    );
  }

  Map<String, num> _discounts(BuildContext context) {
    try {
      return context.watch<SettingsRepository>().settings.discountTypes;
    } on ProviderNotFoundException {
      return const {};
    }
  }

  Future<void> _open(SetupStep step) async {
    final route = step.route;
    if (kBottomNav.any((d) => d.path == route)) {
      GoRouter.of(context).go(route);
      return;
    }
    await GoRouter.of(context).push(route);
    if (!mounted) return;
    final shop = widget.shopId;
    if (step == SetupStep.discounts && shop != null) {
      // Looked at: the usual three may be just what this shop wants.
      setState(() => _remembered = {..._remembered, SetupStep.discounts});
      await _prefs.remember(shop, _remembered);
    }
    // Back from the page: see what changed there.
    if (mounted && !_hidden) await _readFacts();
  }

  Future<void> _hide() async {
    final shop = widget.shopId;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final note = context.l10n.setupHiddenNote;
    setState(() => _hidden = true);
    if (shop != null) await _prefs.setHidden(shop, true);
    messenger?.showSnackBar(SnackBar(content: Text(note)));
  }

  /// Everything done: the card goes for good (Settings can bring it back).
  void _finish() {
    if (_finishing) return;
    _finishing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final shop = widget.shopId;
      if (!mounted || shop == null) return;
      setState(() => _hidden = true);
      await _prefs.setHidden(shop, true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hidden) return const SizedBox.shrink();
    final list = SetupChecklist(_facts(context));
    if (!_broughtBack) {
      if (list.allKnown && list.finished) {
        _finish();
        return const SizedBox.shrink();
      }
      if (!list.worthShowing) return const SizedBox.shrink();
    } else if (list.total == 0) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final shown = _expanded
        ? list.steps
        : [for (final s in list.steps.where((s) => !s.done).take(3)) s];
    final more = list.total > shown.length || _expanded;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ChaseBorder(
        child: Material(
          key: const Key('home-setup'),
          color: GreenWhite.surface,
          textStyle: DefaultTextStyle.of(context).style,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: GreenWhite.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 8, 4),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: GreenWhite.soft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        SolarIconsOutline.checklistMinimalistic,
                        size: 20,
                        color: GreenWhite.greenInk,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.setupTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: GreenWhite.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.setupProgress(list.done, list.total),
                            key: const Key('home-setup-progress'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: GreenWhite.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Plain text, as Home's "All" links: not a button shape.
                    InkWell(
                      key: const Key('home-setup-hide'),
                      onTap: _hide,
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              l10n.setupHide,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: GreenWhite.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: list.total == 0 ? 0 : list.done / list.total,
                    minHeight: 6,
                    backgroundColor: GreenWhite.surfaceMuted,
                    color: GreenWhite.green,
                  ),
                ),
              ),
              for (final s in shown)
                _StepRow(
                  key: Key('home-setup-${s.step.name}'),
                  step: s.step,
                  done: s.done,
                  discounts: _discounts(context),
                  onTap: s.done ? null : () => _open(s.step),
                ),
              if (more)
                InkWell(
                  key: const Key('home-setup-more'),
                  onTap: () => setState(() => _expanded = !_expanded),
                  // No line above it and in step with the words of the rows:
                  // the end of the list, not one more row (owner, 2026-12-19).
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.fromLTRB(45, 0, 14, 4),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            _expanded
                                ? l10n.setupShowLess
                                : l10n.setupSeeAll(list.total),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: GreenWhite.greenInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _expanded
                              ? SolarIconsOutline.altArrowUp
                              : SolarIconsOutline.altArrowDown,
                          size: 14,
                          color: GreenWhite.greenInk,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    super.key,
    required this.step,
    required this.done,
    required this.onTap,
    this.discounts = const {},
  });

  final SetupStep step;

  /// The shop's discounts, named in the discounts step.
  final Map<String, num> discounts;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (IconData icon, String title, String why) = switch (step) {
      SetupStep.shopDetails => (
        SolarIconsOutline.shop_2,
        l10n.setupShopDetails,
        l10n.setupShopDetailsWhy,
      ),
      SetupStep.logo => (
        SolarIconsOutline.galleryAdd,
        l10n.setupLogo,
        l10n.setupLogoWhy,
      ),
      SetupStep.rewards => (
        SolarIconsOutline.wallet,
        l10n.setupRewards,
        l10n.setupRewardsWhy,
      ),
      SetupStep.discounts => (
        SolarIconsOutline.sale,
        l10n.setupDiscounts,
        l10n.setupDiscountsWhy(
          discounts.entries.map((e) => '${e.key} ${e.value}%').join(', '),
        ),
      ),
      SetupStep.warranty => (
        SolarIconsOutline.verifiedCheck,
        l10n.setupWarranty,
        l10n.setupWarrantyWhy,
      ),
      SetupStep.staff => (
        SolarIconsOutline.userPlus,
        l10n.setupStaff,
        l10n.setupStaffWhy,
      ),
      SetupStep.customers => (
        SolarIconsOutline.usersGroupRounded,
        l10n.setupCustomers,
        l10n.setupCustomersWhy,
      ),
      SetupStep.products => (
        SolarIconsOutline.boxMinimalistic,
        l10n.setupProducts,
        l10n.setupProductsWhy,
      ),
    };
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: GreenWhite.line)),
        ),
        child: Row(
          children: [
            Icon(
              done ? SolarIconsBold.checkCircle : icon,
              size: 20,
              color: done ? Forest.readyInk : GreenWhite.greenInk,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: done ? GreenWhite.inkMuted : GreenWhite.ink,
                    ),
                  ),
                  if (!done) ...[
                    const SizedBox(height: 2),
                    Text(
                      why,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: GreenWhite.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!done) ...[
              const SizedBox(width: 6),
              const Icon(
                SolarIconsOutline.altArrowRight,
                size: 16,
                color: GreenWhite.inkMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
