import 'big_box.dart';
import 'easy_numbers.dart';

import 'package:flutter/material.dart';

import '../../domain/common/money.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../domain/sales/usual_pay.dart';
import '../../domain/settings/shop_settings.dart';
import '../../l10n/l10n.dart';
import '../../l10n/value_labels.dart';
import 'card_charge_picker.dart';
import 'input_rules.dart';
import 'pay_fields.dart';
import 'pay_note.dart';
import 'pay_tiles.dart';
import 'shop_ui.dart';

/// The ways money is taken or paid on a small sheet.
const List<String> kPayWays = ['Cash', 'UPI', 'Card'];

/// Part cash, part UPI: two boxes, each part its own payment.
const String kSplitWay = 'Split';

/// HOW IT WAS PAID, AS TAPPED ON A MONEY SHEET (flow review 40, change A)
///
/// What [PayRow] keeps between taps: the way picked, the card kind, and the
/// cash and UPI parts of a split. The sheet reads it when its button is
/// pressed.
///
/// Nothing is picked for them (owner, 2026-12-24), unless the owner set
/// the shop's "usual way to pay" in Settings (owner, 2026-12-29): then it
/// starts on that ([PayChoice.usual]). [initial] is a way already saved on
/// the record, which always wins.
class PayChoice {
  PayChoice({String? initial, this.commas = false})
    : method = initial,
      start = initial;

  /// Starting on the shop's usual way to pay, when it is one of [ways] (the
  /// ways this place offers, before Split). By card, the kind of card
  /// starts picked too where this place asks it ([askKind]: money coming in)
  /// and the shop has a card charge set; elsewhere Card alone. Nothing set:
  /// nothing picked, as before.
  factory PayChoice.usual(
    ShopSettings? settings, {
    List<String> ways = kPayWays,
    bool askKind = false,
  }) {
    final usual = usualPayAt(settings, ways: ways);
    return PayChoice(initial: usual?.method)
      ..cardKind = askKind && (settings?.chargesForCards ?? false)
          ? usual?.cardKind
          : null;
  }

  /// [PayChoice.usual] with the shop's settings on this page.
  factory PayChoice.usualHere(
    BuildContext context, {
    List<String> ways = kPayWays,
    bool askKind = false,
  }) => PayChoice.usual(shopSettingsOf(context), ways: ways, askKind: askKind);

  /// 'Cash', 'UPI', 'Card', [kSplitWay] or one of a sheet's own choices;
  /// null until tapped.
  String? method;

  /// The way it opened on (the usual way, or the record's own): a sheet
  /// asks before closing only when something was changed.
  final String? start;

  /// Another way was tapped since it opened.
  bool get changed => method != start;

  /// The kind of card by card, for the card charge; null until tapped.
  String? cardKind;

  /// The two parts of a split.
  late final cash = _part();
  late final upi = _part();

  /// The two parts with commas while typing (easy_numbers.dart).
  final bool commas;

  TextEditingController _part() =>
      commas ? MoneyBoxController() : TextEditingController();

  /// The payment note under the ways (owner, 2026-12-29).
  final note = TextEditingController();

  String get noteText => note.text.trim();

  bool get isSplit => method == kSplitWay;

  /// The cash and UPI parts added up.
  num get splitTotal => roundMoney(asAmount(cash.text) + asAmount(upi.text));

  /// What is paid: the sheet's one amount box, or the two parts of a split.
  num amountFrom(TextEditingController one) =>
      isSplit ? splitTotal : asAmount(one.text);

  /// Each part as its own payment: the one way, or the cash part and the UPI
  /// part of a split (a part left at 0 is no payment). Card charge only on a
  /// payment by card, as [moneyTaken] works it out.
  List<MoneyTaken> taken(num amount, ShopSettings? settings) => isSplit
      ? [
          for (final (way, box) in [('Cash', cash), ('UPI', upi)])
            if (asAmount(box.text) > 0)
              moneyTaken(asAmount(box.text), way, null, settings, noteText),
        ]
      : [moneyTaken(amount, method!, cardKind, settings, noteText)];

  /// Each part as an amount and a way, for the places with no card charge.
  List<(num, String)> parts(num amount) => [
    for (final t in taken(amount, null)) (t.amount, t.method),
  ];

  /// What stops the save: nothing picked, or by card no card picked where
  /// the shop charges for cards ([howPaidError], the same words as before).
  /// A split needs nothing more: its amount is checked as the sheet's
  /// amount.
  String? problem(
    BuildContext context, {
    ShopSettings? settings,
    bool cardCharge = true,
  }) => isSplit
      ? null
      : howPaidError(
          context,
          method: method,
          cardKind: cardKind,
          settings: cardCharge ? settings : null,
        );

  void dispose() {
    cash.dispose();
    upi.dispose();
    note.dispose();
  }
}

/// WHERE A PAY BOX STARTS: THE SHOP'S USUAL WAY TO PAY (owner, 2026-12-29)
///
/// The one rule every place that asks how it was paid reads: the way the
/// owner set in Settings, when it is one of the [ways] this place offers
/// (change given back takes only Cash or UPI). Null: nothing set, or not one
/// of these ways, and nothing is picked. Never Split or Finance. A way saved
/// on a record being edited is that record's own, and is used instead.
UsualPay? usualPayAt(ShopSettings? settings, {List<String> ways = kPayWays}) =>
    settings == null ? null : usualPayFor(settings.usualPay, ways: ways);

/// [usualPayAt] with the shop's settings on this page (none in some tests).
UsualPay? usualPayHere(BuildContext context, {List<String> ways = kPayWays}) =>
    usualPayAt(shopSettingsOf(context), ways: ways);

/// THE ONE "HOW WAS IT PAID" ROW (flow review 40, change A)
///
/// Cash, UPI and Card in one row, with Split after Card (change A): Split
/// opens a Cash box and a UPI box, the same two boxes the repair advance and
/// Buy phone have. Whatever is not typed stays due (or still to pay, on
/// money going out), as bills already do: [leftOf] says it under the boxes.
///
/// By card, "Which card?" follows ([CardChargePicker]) where the shop
/// charges for cards and [cardCharge] is on (money coming in).
///
/// [amountBox] is the sheet's one amount box. It is hidden while Split is
/// picked (the two parts say it instead). What was typed in it becomes the
/// cash part when Split is tapped, and the two parts become the one amount
/// again when another way is tapped. [amountError] is said under the two
/// parts, as it would be under the hidden box.
///
/// Keys start with [name]: `'<name>-method-Cash'` unless [keyOf] says
/// otherwise, `'<name>-split-Cash'` and `'<name>-split-UPI'` for the two parts,
/// and the card kinds as [CardChargePicker] names them.
class PayRow extends StatefulWidget {
  const PayRow({
    super.key,
    required this.name,
    required this.choice,
    this.amount,
    this.amountBox,
    this.values = kPayWays,
    this.split = true,
    this.labelOf,
    this.keyOf,
    this.rowKey,
    this.heading,
    this.settings,
    this.cardCharge = true,
    this.cardAmount,
    this.chargeOf,
    this.error,
    this.amountError,
    this.leftOf,
    this.onChanged,
    this.note = true,
  });

  final String name;
  final PayChoice choice;

  /// The sheet's one amount box, carried into and out of a split.
  final TextEditingController? amount;
  final Widget? amountBox;

  /// The ways, before Split.
  final List<String> values;

  /// Offer Split after the ways.
  final bool split;

  /// A way's words; the shop's word for it ([shopValue]) when not given.
  final String Function(String way)? labelOf;
  final Key Function(String way)? keyOf;
  final Key? rowKey;

  /// A line over the row ("How it was paid").
  final String? heading;

  final ShopSettings? settings;

  /// Ask which card by card (money coming in).
  final bool cardCharge;

  /// What is paid by card, without the charge: the one amount box when not
  /// given.
  final num Function()? cardAmount;

  /// The charge at a rate, where one payment is charged over several bills.
  final num Function(num pct)? chargeOf;

  /// Nothing picked, or no card picked.
  final String? error;

  /// The amount's problem, said under the two parts while split.
  final String? amountError;

  /// The line under the two parts for what they add up to: "₹500 stays due."
  /// Null: no line.
  final String? Function(num paid)? leftOf;

  /// After a tap or a part typed, so the sheet can clear its errors.
  final VoidCallback? onChanged;

  /// The payment note under the ways. Off where the page has its own note
  /// for this payment.
  final bool note;

  @override
  State<PayRow> createState() => _PayRowState();
}

class _PayRowState extends State<PayRow> {
  PayChoice get _c => widget.choice;

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }

  void _pick(String way) {
    final one = widget.amount;
    if (one != null) {
      // What was typed as the amount starts as the cash part.
      if (way == kSplitWay &&
          !_c.isSplit &&
          _c.cash.text.trim().isEmpty &&
          _c.upi.text.trim().isEmpty) {
        _c.cash.text = one.text;
      }
      // Back from a split: the parts become the one amount.
      if (way != kSplitWay && _c.isSplit) {
        final sum = _c.splitTotal;
        one.text = sum > 0 ? formatIndianNumber(sum) : '';
      }
    }
    _c.method = way;
    _changed();
  }

  Widget _part(String way, TextEditingController box) => BigBox(
    controller: box,
    child: TextField(
      key: Key('${widget.name}-split-$way'),
      controller: box,
      keyboardType: moneyKeyboard,
      inputFormatters: moneyInputFor(box),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        label: FieldLabel(shopValue(context, way)),
        prefixIcon: const Icon(Icons.currency_rupee, size: 20),
      ),
      onChanged: (_) => _changed(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final split = _c.isSplit;
    final left = split ? widget.leftOf?.call(_c.splitTotal) : null;
    final heading = widget.heading;
    final ways = [...widget.values, if (widget.split) kSplitWay];
    final keyOf = widget.keyOf ?? (String m) => Key('${widget.name}-method-$m');
    final cardAmount =
        widget.cardAmount?.call() ?? asAmount(widget.amount?.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!split && widget.amountBox != null) widget.amountBox!,
        if (heading != null) ...[
          Text(heading, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
        ],
        // Square tiles where every way has a picture (owner, 2026-12-29);
        // a sheet with a choice of its own ("free" on a wallet) keeps the
        // row that slides.
        if (ways.every(kPayIcons.containsKey))
          PayTiles(
            key: widget.rowKey,
            ways: ways,
            picked: _c.method,
            labelOf: widget.labelOf,
            keyOf: keyOf,
            onPicked: _pick,
          )
        else
          ChoiceRow<String>(
            key: widget.rowKey,
            values: ways,
            selected: _c.method,
            labelOf: (m) => widget.labelOf?.call(m) ?? shopValue(context, m),
            keyOf: keyOf,
            onPicked: _pick,
          ),
        PickError(widget.error),
        if (_c.method == 'Card' && widget.cardCharge)
          CardChargePicker(
            name: widget.name,
            settings: widget.settings,
            kind: _c.cardKind,
            amount: cardAmount,
            chargeOf: widget.chargeOf,
            onKind: (k) {
              _c.cardKind = k;
              _changed();
            },
          ),
        if (split) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _part('Cash', _c.cash)),
              const SizedBox(width: 12),
              Expanded(child: _part('UPI', _c.upi)),
            ],
          ),
          PickError(widget.amountError),
          if (left != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 2),
              child: Text(
                left,
                key: Key('${widget.name}-split-left'),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontSize: 12),
              ),
            ),
        ],
        // Free wallet credit is no payment, so it has no payment note.
        if (widget.note && _c.method != null && _c.method != 'free')
          PayNoteBox(name: widget.name, controller: _c.note),
      ],
    );
  }
}

/// "₹500 stays due." under the two parts, while something is left of
/// [owed]; for money coming in.
String? Function(num paid) staysDue(BuildContext context, num owed) =>
    (paid) => paid > 0 && paid < owed
    ? context.l10n.splitStaysDue(rupees(roundMoney(owed - paid)))
    : null;

/// "₹500 is still to pay." under the two parts, for money going out.
String? Function(num paid) stillToPay(BuildContext context, num owed) =>
    (paid) => paid > 0 && paid < owed
    ? context.l10n.splitStillToPay(rupees(roundMoney(owed - paid)))
    : null;
