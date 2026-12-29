import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../../domain/inventory/stock_state.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/l10n.dart';
import '../../../domain/common/money.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shop_ui.dart';

/// THE STOCK COLOURS, IN ONE PLACE
///
/// The list, the detail page and anything else showing a handset draw its
/// state and its profit from here, so green means the same thing everywhere.

/// Green and "+" for money made, red and "−" for money lost. The sign is
/// there for the colour-blind; the colour is there for the hurried.
class ProfitPill extends StatelessWidget {
  const ProfitPill({super.key, required this.profit});

  final num profit;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final loss = profit < 0;
    return StatusPill(
      '${loss ? '−' : '+'}${rupees(profit.abs())}',
      color: loss ? c.stop : c.good,
      soft: loss ? c.stopSoft : c.goodSoft,
      // Board Mobiles: a gain is just the green figure; a loss keeps its
      // arrow down so it is not missed.
      icon: loss ? SolarIconsOutline.graphDown : null,
    );
  }
}

/// Go, wait, gone — the same three colours as the tab dots.
(Color, Color) stateColours(BuildContext context, String status) {
  final c = context.shopColors;
  return switch (stockStateOf(status)) {
    kRepairing => (c.waitSoft, c.wait),
    kSold => (c.doneSoft, c.done),
    _ => (c.goodSoft, c.good),
  };
}

/// The label comes from `stock_state.dart` so the list and the sale picker
/// cannot describe the same device differently.
class StateChip extends StatelessWidget {
  const StateChip({super.key, required this.status, this.givenBack = false});

  /// Back with the customer who gave it in exchange: out of the shop, but
  /// never sold.
  final bool givenBack;

  final String status;

  @override
  Widget build(BuildContext context) {
    final state = stockStateOf(status);
    final (Color bg, Color fg) = stateColours(context, status);
    final icon = switch (state) {
      kRepairing => SolarIconsOutline.sledgehammer,
      kSold => SolarIconsBold.checkCircle,
      _ => SolarIconsOutline.shop_2,
    };
    return StatusPill(
      givenBack
          ? context.l10n.exchangeStateBack
          : stockStateLabel(context, state),
      color: fg,
      soft: bg,
      icon: icon,
    );
  }
}
