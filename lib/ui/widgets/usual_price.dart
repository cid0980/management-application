import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../domain/common/money.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../domain/settings/usual_prices.dart';
import '../../l10n/l10n.dart';
import 'page_buttons.dart';

// THE USUAL PRICE, WHERE OUTSIDE WORK IS COSTED ON A REPAIR
//
// Under the outside labour box and the person picked: "Usual price ₹1,500"
// when the shop keeps one for this person and this job's problems, with
// "Use ₹1,500" when the box says something else; and, when the box holds a
// price the shop does not keep yet, a tick to keep it as their usual price
// for next time. The price on the job is always the one typed: the usual
// price only fills an empty box and can be changed for the job.

/// The prices kept for [person], or none when settings are not here (a
/// test without them).
Map<String, UsualPrice> usualPricesIn(BuildContext context, String person) {
  if (person.trim().isEmpty) return const {};
  try {
    return context.read<SettingsRepository>().settings.usualPricesOf(person);
  } on ProviderNotFoundException {
    return const {};
  }
}

/// When [person] is picked for a job with [problems] and the outside labour
/// box [cost] is still empty, fills in their usual price. Returns whether it
/// did.
bool fillUsualPrice(
  BuildContext context, {
  required String person,
  required List<String> problems,
  required TextEditingController cost,
}) {
  if (asAmount(cost.text) > 0) return false;
  final usual = usualPriceFor(usualPricesIn(context, person), problems);
  if (usual == null) return false;
  cost.text = formatMoneyInput(usual);
  return true;
}

/// The money as the price boxes take it: no paise when there are none.
String formatMoneyInput(num v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2);

/// The shop's settings, or null when they are not here (a test).
SettingsRepository? settingsOrNull(BuildContext context) {
  try {
    return context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Keeps the typed price as [person]'s usual price for [problems] when the
/// tick says so ([keep] null: the tick as it started, see
/// [keepUsualPriceByDefault]). Nothing when there is no person, no problem,
/// no price, or the same price is already kept. Never stops the save it
/// follows: a price not kept is only a price to type again next time.
Future<void> keepUsualPriceIfTicked(
  SettingsRepository? settings, {
  required String person,
  required List<String> problems,
  required num price,
  required bool? keep,
}) async {
  if (settings == null) return;
  if (person.trim().isEmpty) return;
  final prices = settings.settings.usualPricesOf(person);
  if (!offerToKeepUsualPrice(prices, problems, price)) return;
  if (!(keep ?? keepUsualPriceByDefault(prices, problems))) return;
  try {
    await settings.setLabourPrice(
      person.trim(),
      problemLabelOf(problems),
      price,
    );
  } catch (_) {
    // The job is saved; the usual price is typed again next time.
  }
}

/// The line and the tick, under the outside person row.
class UsualPriceBox extends StatelessWidget {
  const UsualPriceBox({
    super.key,
    required this.person,
    required this.problems,
    required this.cost,
    required this.keep,
    required this.onKeepChanged,
    required this.onUse,
  });

  /// Who the outside work is sent to ('' when nobody is picked).
  final String person;

  /// The job's problems (its complaints).
  final List<String> problems;

  /// The outside labour box's text.
  final String cost;

  /// The tick as the counter left it; null when it was not touched.
  final bool? keep;
  final ValueChanged<bool> onKeepChanged;

  /// "Use ₹1,500": puts the usual price in the box.
  final ValueChanged<num> onUse;

  @override
  Widget build(BuildContext context) {
    if (person.trim().isEmpty || problemKeyOf(problems).isEmpty) {
      return const SizedBox.shrink();
    }
    Map<String, UsualPrice> prices;
    try {
      prices = context.watch<SettingsRepository>().settings.usualPricesOf(
        person,
      );
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final usual = usualPriceFor(prices, problems);
    final typed = asAmount(cost);
    final offer = offerToKeepUsualPrice(prices, problems, typed);
    if (usual == null && !offer) return const SizedBox.shrink();
    return Column(
      key: const Key('usual-price-box'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (usual != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.usualPriceFor(
                    person.trim(),
                    rupees(usual),
                    problemLabelOf(problems),
                  ),
                  key: const Key('usual-price-line'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (roundMoney(typed) != usual)
                BoxAction(
                  key: const Key('usual-price-use'),
                  onPressed: () => onUse(usual),
                  label: l10n.usualPriceUse(rupees(usual)),
                ),
            ],
          ),
        if (offer)
          // Its own Material: the forms draw this on a white box, which
          // would hide the tick's ripple.
          Material(
            type: MaterialType.transparency,
            child: CheckboxListTile(
              key: const Key('usual-price-keep'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: keep ?? keepUsualPriceByDefault(prices, problems),
              onChanged: (v) => onKeepChanged(v ?? false),
              title: Text(
                l10n.usualPriceKeep(
                  rupees(typed),
                  person.trim(),
                  problemLabelOf(problems),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
