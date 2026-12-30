import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/shop_ui.dart';
import '../../widgets/field_help.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/settings/shop_settings.dart' show OptionKind;
import '../../../domain/settings/usual_prices.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/usual_price.dart' show formatMoneyInput;

/// Opens [person]'s usual prices as their own small sheet.
Future<void> showUsualPrices(BuildContext context, String person) {
  final SettingsRepository settings;
  try {
    settings = context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    return Future.value();
  }
  return showInputSheet<void>(
    context: context,
    builder: (sheet) => ListenableProvider<SettingsRepository>.value(
      value: settings,
      child: InputSheet(
        title: Text(sheet.l10n.usualPricesTitle),
        subtitle: person,
        help: sheet.l10n.usualPriceHelp,
        content: UsualPricesSection(person: person),
        actions: [
          FilledButton(
            key: const Key('usual-prices-done'),
            onPressed: () => Navigator.of(sheet).pop(),
            child: Text(sheet.l10n.done),
          ),
        ],
      ),
    ),
  );
}

/// ONE OUTSIDE PERSON'S USUAL PRICES
///
/// "Display change ₹1,500", one line each. A tap on a line changes the
/// price or takes it off; "Add usual price" adds one. A repair sent to this
/// person for the same problem shows the price and fills it in, and a new
/// price typed on a repair can be kept here with its tick (usual_price.dart).
class UsualPricesSection extends StatelessWidget {
  const UsualPricesSection({super.key, required this.person});

  final String person;

  @override
  Widget build(BuildContext context) {
    SettingsRepository settings;
    try {
      settings = context.watch<SettingsRepository>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final prices = sortedUsualPrices(settings.settings.usualPricesOf(person));
    return Column(
      key: Key('usual-prices-$person'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (prices.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(l10n.usualPricesNone, style: theme.textTheme.bodySmall),
          )
        else ...[
          for (final e in prices)
            ListTile(
              key: Key('usual-price-${e.key}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(e.value.problem),
              trailing: Text(
                rupees(e.value.price),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => editUsualPrice(
                context,
                person: person,
                problem: e.value.problem,
                price: e.value.price,
              ),
            ),
        ],
        const SizedBox(height: ButtonGap.underBox),
        BoxAction(
          wide: true,
          key: Key('usual-price-add-$person'),
          onPressed: () => editUsualPrice(context, person: person),
          icon: SolarIconsOutline.tagPrice,
          label: l10n.usualPriceAdd,
        ),
      ],
    );
  }
}

/// What the price sheet gives back: the problem, and the price (null to
/// take it off).
typedef _PriceChoice = ({String problem, num? price});

/// Adds a usual price for [person] ([problem] null) or changes / takes off
/// the one kept for [problem].
Future<void> editUsualPrice(
  BuildContext context, {
  required String person,
  String? problem,
  num? price,
}) async {
  final SettingsRepository settings;
  try {
    settings = context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    return;
  }
  final picked = await showInputSheet<_PriceChoice>(
    context: context,
    builder: (_) => _PriceSheet(
      person: person,
      problem: problem,
      price: price,
      suggestions: settings.settings.list(OptionKind.complaintTypes).sorted,
    ),
  );
  if (picked == null || !context.mounted) return;
  await guardRun(context, () async {
    // Changing the problem's words moves the price: the old one goes.
    if (problem != null &&
        problemKeyOf(problemsTyped(problem)) !=
            problemKeyOf(problemsTyped(picked.problem))) {
      final r = await settings.setLabourPrice(person, problem, null);
      if (!r.ok) throw r.error ?? '';
    }
    final r = await settings.setLabourPrice(
      person,
      picked.problem,
      picked.price,
    );
    if (!r.ok) throw r.error ?? '';
    // A problem typed here that the shop's list does not have joins it, so
    // the repair form offers it and the price is found from there.
    if (picked.price != null) {
      final known = settings.settings.list(OptionKind.complaintTypes).values;
      for (final p in problemsTyped(picked.problem)) {
        if (!known.any((k) => problemKeyOf([k]) == problemKeyOf([p]))) {
          await settings.addOption(OptionKind.complaintTypes, p);
        }
      }
    }
  });
}

class _PriceSheet extends StatefulWidget {
  const _PriceSheet({
    required this.person,
    required this.problem,
    required this.price,
    required this.suggestions,
  });

  final String person;
  final String? problem;
  final num? price;
  final List<String> suggestions;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  late final _problem = TextEditingController(text: widget.problem ?? '');
  late final _price = TextEditingController(
    text: widget.price == null ? '' : formatMoneyInput(widget.price!),
  );
  String? _problemError;
  String? _priceError;

  @override
  void dispose() {
    _problem.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = context.l10n;
    final problem = problemLabelOf(problemsTyped(_problem.text));
    final price = asAmount(_price.text);
    setState(() {
      _problemError = problem.isEmpty ? l10n.usualPriceNeedsProblem : null;
      _priceError = price <= 0 ? l10n.usualPriceNeedsPrice : null;
    });
    if (_problemError != null || _priceError != null) return;
    Navigator.of(context).pop((problem: problem, price: roundMoney(price)));
  }

  /// A suggested problem: into an empty box, or added with "+".
  void _addProblem(String p) {
    final now = problemsTyped(_problem.text);
    if (now.any((x) => x.toLowerCase() == p.toLowerCase())) return;
    setState(() {
      _problem.text = problemLabelOf([...now, p]);
      _problemError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(
        widget.problem == null ? l10n.usualPriceAdd : l10n.usualPriceChange,
      ),
      subtitle: widget.person,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HelpAbove(
            title: l10n.usualPriceProblem,
            body: l10n.usualPriceProblemHint,
            child: BigBox(
              controller: _problem,
              child: TextField(
                key: const Key('usual-price-problem'),
                controller: _problem,
                autofocus: widget.problem == null,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  label: FieldLabel(l10n.usualPriceProblem),
                  errorText: _problemError,
                ),
                onChanged: (_) {
                  if (_problemError != null) {
                    setState(() => _problemError = null);
                  }
                },
              ),
            ),
          ),
          if (widget.suggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            // One row that slides sideways (the owner's rule for choices).
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in widget.suggestions)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ActionChip(
                        key: Key('usual-price-suggest-$p'),
                        label: Text(p),
                        onPressed: () => _addProblem(p),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          BigBox(
            controller: _price,
            child: TextField(
              key: const Key('usual-price-amount'),
              controller: _price,
              autofocus: widget.problem != null,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              decoration: InputDecoration(
                labelText: l10n.usualPricePrice,
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                errorText: _priceError,
              ),
              onChanged: (_) {
                if (_priceError != null) setState(() => _priceError = null);
              },
              onSubmitted: (_) => _save(),
            ),
          ),
        ],
      ),
      actions: [
        if (widget.problem != null)
          TextButton(
            key: const Key('usual-price-remove'),
            onPressed: () =>
                Navigator.of(context)
                    .pop((problem: widget.problem!, price: null)),
            child: Text(l10n.remove),
          ),
        FilledButton(
          key: const Key('usual-price-save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
