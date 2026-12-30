import 'big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../data/settings_repository.dart';
import '../../domain/common/money.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../domain/service/raw_buy.dart';
import '../../domain/settings/shop_settings.dart' show OptionKind;
import '../../l10n/l10n.dart';
import 'contact_person_form.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'page_buttons.dart';
import 'shop_ui.dart';
import 'total_box.dart';
import 'usual_price.dart' show formatMoneyInput;

/// WHICH SUPPLIERS THE RAW MATERIAL CAME FROM (owner, 2026-12-29)
///
/// Under every raw material box: the hand-over, the Costs sheet and the
/// repair form. A tap opens one small form (who, how much); each one picked
/// is a line here, and [cost], the box above, becomes their sum. The box is
/// typed in only while nobody is picked. A record only: nothing is added to
/// what the shop owes them.
class RawSuppliers extends StatelessWidget {
  const RawSuppliers({
    super.key,
    required this.value,
    required this.cost,
    required this.onChanged,
  });

  final List<RawBuy> value;

  /// The raw material box: kept as the sum of [value].
  final TextEditingController cost;
  final ValueChanged<List<RawBuy>> onChanged;

  void _set(List<RawBuy> next) {
    cost.text = next.isEmpty ? '' : formatMoneyInput(rawBuysTotal(next));
    onChanged(next);
  }

  /// The small form, again after each "Done, add another".
  Future<void> _ask(BuildContext context, {int? at}) async {
    SettingsRepository? settings;
    try {
      settings = context.read<SettingsRepository>();
    } on ProviderNotFoundException {
      settings = null;
    }
    var now = [...value];
    var editing = at;
    while (true) {
      final got = await showInputSheet<(RawBuy, bool)>(
        context: context,
        askBeforeClose: true,
        builder: (_) => _RawBuySheet(
          settings: settings,
          opened: editing == null ? null : now[editing],
          // A cost typed before anybody was picked is theirs.
          amount: editing == null && now.isEmpty ? asAmount(cost.text) : 0,
        ),
      );
      if (got == null || !context.mounted) return;
      now = [
        for (final (i, b) in now.indexed) i == editing ? got.$1 : b,
        if (editing == null) got.$1,
      ];
      editing = null;
      _set(now);
      if (!got.$2) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (value.isNotEmpty) ...[
          const SizedBox(height: 8),
          LinedCard(
            key: const Key('raw-suppliers'),
            children: [
              for (final (i, b) in value.indexed) ...[
                if (i > 0) LinedCard.line,
                InkWell(
                  key: Key('raw-supplier-$i'),
                  onTap: () => _ask(context, at: i),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 14),
                    child: Row(
                      children: [
                        const Icon(SolarIconsOutline.shop, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            b.supplier,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          rupees(b.amount),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          key: Key('raw-supplier-remove-$i'),
                          style: softIconLook(context, danger: true),
                          tooltip: l10n.remove,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => _set([
                            for (final (n, x) in value.indexed)
                              if (n != i) x,
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 8),
        BoxAction(
          wide: true,
          key: const Key('raw-supplier-add'),
          icon: SolarIconsOutline.shop,
          label: value.isEmpty ? l10n.rawBoughtFrom : l10n.rawAddAnother,
          onPressed: () => _ask(context),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _RawBuySheet extends StatefulWidget {
  const _RawBuySheet({
    required this.settings,
    required this.opened,
    required this.amount,
  });

  final SettingsRepository? settings;
  final RawBuy? opened;
  final num amount;

  @override
  State<_RawBuySheet> createState() => _RawBuySheetState();
}

class _RawBuySheetState extends State<_RawBuySheet> {
  late String _supplier = widget.opened?.supplier ?? '';
  late final _amount = TextEditingController(
    text: switch (widget.opened?.amount ?? widget.amount) {
      final num a when a > 0 => formatMoneyInput(a),
      _ => '',
    },
  );
  late final String _openedAmount = _amount.text;
  String? _supplierError;
  String? _amountError;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  bool get _typed =>
      _supplier != (widget.opened?.supplier ?? '') ||
      _amount.text != _openedAmount;

  Future<void> _new(String typed) async {
    final name = await addContactPerson(
      context,
      ContactKind.supplier,
      settings: widget.settings,
      typed: typed,
    );
    if (name == null || !mounted) return;
    setState(() {
      _supplier = name;
      _supplierError = null;
    });
  }

  void _done({required bool another}) {
    final l10n = context.l10n;
    final amount = asAmount(_amount.text);
    setState(() {
      _supplierError = _supplier.isEmpty ? l10n.rawPickSupplier : null;
      _amountError = amount <= 0 ? l10n.amountNeeded : null;
    });
    if (_supplierError != null || _amountError != null) return;
    Navigator.of(context)
        .pop((RawBuy(supplier: _supplier, amount: amount), another));
  }

  @override
  Widget build(BuildContext context) =>
      AskBeforeClose(typed: () => _typed, child: _sheet(context));

  Widget _sheet(BuildContext context) {
    final l10n = context.l10n;
    final names =
        widget.settings?.settings.list(OptionKind.suppliers).sorted ??
        const <String>[];
    return InputSheet(
      title: Text(l10n.rawBoughtFrom),
      help: l10n.rawFromHelp,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PickRow(
            keyPrefix: 'raw-supplier',
            findBox: true,
            values: [
              if (_supplier.isNotEmpty && !names.contains(_supplier)) _supplier,
              ...names,
            ],
            typed: _supplier,
            addLabel: (v) => l10n.addNamed('"$v"'),
            onNew: () => _new(''),
            onAdd: _new,
            onPicked: (v) => setState(() {
              _supplier = v == _supplier ? '' : v;
              _supplierError = null;
            }),
          ),
          if (_supplier.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _supplier,
                key: const Key('raw-supplier-picked'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          if (_supplierError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _supplierError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 14),
          BigBox(
            controller: _amount,
            child: TextField(
              key: const Key('raw-supplier-amount'),
              controller: _amount,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                errorText: _amountError,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (widget.opened == null)
          TextButton(
            key: const Key('raw-supplier-another'),
            onPressed: () => _done(another: true),
            child: Text(l10n.rawDoneAnother),
          ),
        FilledButton(
          key: const Key('raw-supplier-done'),
          onPressed: () => _done(another: false),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
