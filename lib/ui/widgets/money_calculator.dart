import 'package:flutter/material.dart';

import '../../domain/common/calculator.dart';
import '../../domain/common/money.dart';
import '../../l10n/l10n.dart';
import 'input_sheet.dart';
import 'page_buttons.dart';
import '../theme/green_white.dart';

/// A calculator over a money box: the items are added up and "Use ₹195"
/// puts the total in the box. Null when closed without using it.
Future<num?> showMoneyCalculator(BuildContext context, {num start = 0}) =>
    showInputSheet<num>(
      context: context,
      builder: (_) => MoneyCalculator(start: start),
    );

class MoneyCalculator extends StatefulWidget {
  const MoneyCalculator({super.key, this.start = 0});

  /// What the box held: the sum starts from it.
  final num start;

  @override
  State<MoneyCalculator> createState() => _MoneyCalculatorState();
}

class _MoneyCalculatorState extends State<MoneyCalculator> {
  late String _sum = calcStart(widget.start);

  static String _keyName(String k) => switch (k) {
    kCalcPlus => 'plus',
    kCalcMinus => 'minus',
    kCalcTimes => 'times',
    kCalcDivide => 'divide',
    '.' => 'point',
    _ => k,
  };

  void _press(String k) => setState(() => _sum = calcPress(_sum, k));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final total = calcTotal(_sum);
    final shown = _sum.isEmpty
        ? '0'
        : _sum.replaceAllMapped(
            RegExp('[${kCalcOperators.join()}]'),
            (m) => ' ${m[0]} ',
          );

    Widget key(String k) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox(
          height: 56,
          child: kCalcOperators.contains(k)
              ? FilledButton.tonal(
                  key: Key('calc-key-${_keyName(k)}'),
                  onPressed: () => _press(k),
                  child: Text(k, style: const TextStyle(fontSize: 19)),
                )
              : OutlinedButton(
                  key: Key('calc-key-${_keyName(k)}'),
                  onPressed: () => _press(k),
                  child: Text(k, style: const TextStyle(fontSize: 19)),
                ),
        ),
      ),
    );

    Widget back() => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox(
          height: 56,
          child: OutlinedButton(
            key: const Key('calc-back'),
            onPressed: () => setState(() => _sum = calcBack(_sum)),
            child: Icon(Icons.backspace_outlined, semanticLabel: l10n.calcBack),
          ),
        ),
      ),
    );

    return InputSheet(
      title: Text(l10n.calcTitle),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  shown,
                  key: const Key('calc-sum'),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.calcTotal(formatIndianNumber(total ?? 0)),
                  key: const Key('calc-total'),
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ButtonGap.underBox),
              child: BoxAction(
                key: const Key('calc-clear'),
                onPressed: () => setState(() => _sum = ''),
                label: l10n.calcClear,
              ),
            ),
          ),
          Row(children: [key('7'), key('8'), key('9'), key(kCalcDivide)]),
          Row(children: [key('4'), key('5'), key('6'), key(kCalcTimes)]),
          Row(children: [key('1'), key('2'), key('3'), key(kCalcMinus)]),
          Row(children: [key('.'), key('0'), back(), key(kCalcPlus)]),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('calc-use'),
          onPressed: total != null && total > 0
              ? () => Navigator.of(context).pop(total)
              : null,
          child: Text(l10n.calcUse(formatIndianNumber(total ?? 0))),
        ),
      ],
    );
  }
}
