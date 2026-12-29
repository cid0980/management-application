import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import 'big_box.dart';
import 'easy_numbers.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../l10n/l10n.dart';
import '../../l10n/rule_messages.dart';
import '../../l10n/value_labels.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';
import 'address_fields.dart';
import 'field_help.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'pay_row.dart' show kSplitWay;
import 'shop_ui.dart' show FieldLabel, ToggleRow;

/// SMALL FORMS OVER A FORM (owner, 2026-12-29)
///
/// Anything in a form that needs more boxes opens as a small form on top of
/// it, never as boxes growing down the page. Shared by Buy phone, Repair and
/// the customer box. Open one with `showInputSheet(askBeforeClose: true)`.
/// Each has boxes of its own and hands back what was typed on Done; Cancel
/// hands back nothing, so nothing changes. A sheet is over the page and
/// cannot see its providers: give it what it needs.

/// A LINE THAT OPENS A SMALL FORM OVER THIS ONE (owner, 2026-12-29: "every
/// subform"). It says what is in it; the word at its end is Add or Edit.
class SmallFormLine extends StatelessWidget {
  const SmallFormLine({
    super.key,
    required this.title,
    required this.value,
    required this.action,
    required this.onTap,
    this.error,
    this.lines = 2,
    this.leading,
  });

  final String title;
  final String value;

  /// A small picture before the words (the pattern).
  final Widget? leading;

  /// The most lines [value] takes; null: all of it, however long.
  final int? lines;
  final String action;
  final VoidCallback onTap;

  /// Something typed in the small form is wrong: said here, where it shows.
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        container: true,
        button: true,
        child: Material(
          color: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: error == null
                  ? context.look.line
                  : Theme.of(context).colorScheme.error,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
              child: Row(
                children: [
                  if (leading case final picture?) ...[
                    picture,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.look.ink,
                          ),
                        ),
                        if (value.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            value,
                            maxLines: lines,
                            overflow: lines == null
                                ? null
                                : TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.look.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // On a soft pill, so the word reads as the button it is
                  // (owner, 2026-12-30). The whole line still takes the tap.
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: context.look.soft,
                      shape: const StadiumBorder(),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        action,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: context.look.accentInk,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (error case final e?) _Wrong(e),
    ],
  );
}

/// The shape of every small form: the word that was tapped, a line under it,
/// the boxes, Cancel and Done. ×, Back and a tap outside ask first when
/// something was typed; Cancel changes nothing.
class SmallForm extends StatelessWidget {
  const SmallForm({
    super.key,
    required this.title,
    required this.typed,
    required this.doneKey,
    required this.onDone,
    required this.children,
    this.subtitle,
    this.help,
  });

  final String title;
  final String? subtitle;

  /// What it is for, behind the (i) beside the title.
  final String? help;
  final bool Function() typed;
  final Key doneKey;
  final VoidCallback onDone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AskBeforeClose(
    typed: typed,
    child: InputSheet(
      title: Text(title),
      subtitle: subtitle,
      help: help,
      closable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
      actions: [
        TextButton(
          key: const Key('small-form-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: doneKey,
          onPressed: onDone,
          child: Text(context.l10n.done),
        ),
      ],
    ),
  );
}

/// What was typed in a [SplitForm]; [card] is empty where it has no card box.
typedef SplitTyped = ({String cash, String upi, String card});

/// SPLIT: how much in cash, how much by UPI, and on a bill how much by card.
class SplitForm extends StatefulWidget {
  const SplitForm({
    super.key,
    required this.keyPrefix,
    required this.cash,
    required this.upi,
    this.card,
    this.price = 0,
    this.subtitle,
    this.summary,
  });

  /// `purchase` gives the boxes the keys `purchase-splitCash` and
  /// `purchase-splitUpi`.
  final String keyPrefix;

  /// The two together may not be more than this. 0: no limit.
  final num price;
  final String? subtitle;

  /// What the two come to, in words, under the boxes; [waiting] when money
  /// is still to be paid.
  final ({String words, bool waiting}) Function(num total)? summary;
  final String cash;
  final String upi;

  /// Null: no card box (the seller, an advance).
  final String? card;

  @override
  State<SplitForm> createState() => _SplitFormState();
}

class _SplitFormState extends State<SplitForm> {
  late final _cash = _box(widget.cash);
  late final _upi = _box(widget.upi);
  late final _card = TextEditingController(text: widget.card ?? '');
  bool _tried = false;

  /// With commas while typing, in a form that has them (Buy phone for now).
  late final bool _commas = context.bigTyping;

  TextEditingController _box(String text) => _commas
      ? MoneyBoxController(text: text)
      : TextEditingController(text: text);

  @override
  void dispose() {
    _cash.dispose();
    _upi.dispose();
    _card.dispose();
    super.dispose();
  }

  num get _total =>
      asAmount(_cash.text) + asAmount(_upi.text) + asAmount(_card.text);

  /// The form's own two rules, said here where the boxes are.
  String? get _wrong => widget.price > 0 && _total > widget.price
      ? 'Paid now cannot be more than the price'
      : _tried && _total <= 0
      ? 'Say how much was paid each way'
      : null;

  void _done() {
    setState(() => _tried = true);
    if (_wrong != null) return;
    Navigator.of(context).pop((
      cash: _cash.text.trim(),
      upi: _upi.text.trim(),
      card: _card.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final said = _total > 0 ? widget.summary?.call(_total) : null;
    final three = widget.card != null;
    Widget box(String field, String way, TextEditingController c) => Expanded(
      child: BigBox(
        controller: c,
        money: !three,
        child: Builder(
          builder: (context) => TextField(
            key: Key('${widget.keyPrefix}-$field'),
            controller: c,
            autofocus: field == 'splitCash',
            textInputAction: field == (three ? 'splitCard' : 'splitUpi')
                ? TextInputAction.done
                : TextInputAction.next,
            // With a point: a bill can end in paise.
            keyboardType: moneyKeyboard,
            inputFormatters: _commas ? commaMoneyInput() : inputRuleFor(field),
            onChanged: (_) => setState(() {}),
            // Three boxes in one row have less room each.
            style:
                (three
                        ? Theme.of(context).textTheme.titleMedium
                        : Theme.of(context).textTheme.headlineSmall)
                    ?.copyWith(fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              label: FieldLabel(shopValue(context, way)),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixText: '₹ ',
            ),
          ),
        ),
      ),
    );
    return SmallForm(
      title: shopValue(context, kSplitWay),
      subtitle: widget.subtitle,
      typed: () =>
          _cash.text != widget.cash ||
          _upi.text != widget.upi ||
          _card.text != (widget.card ?? ''),
      doneKey: const Key('split-done'),
      onDone: _done,
      children: [
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box('splitCash', 'Cash', _cash),
            const SizedBox(width: 10),
            box('splitUpi', 'UPI', _upi),
            if (three) ...[
              const SizedBox(width: 10),
              box('splitCard', 'Card', _card),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (_wrong case final wrong?)
          _Wrong(ruleText(context, wrong))
        else if (said != null)
          Text(
            said.words,
            key: const Key('split-left'),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: said.waiting
                  ? context.shopColors.wait
                  : context.shopColors.good,
            ),
          ),
      ],
    );
  }
}

/// THE CODE OF THE PHONE'S LOCK, a PIN or a password.
class LockCodeForm extends StatefulWidget {
  const LockCodeForm({
    super.key,
    required this.keyPrefix,
    required this.type,
    required this.code,
    this.name,
    this.subtitle,
    this.help,
  });

  /// `purchase` gives the box the key `purchase-lockValue`.
  final String keyPrefix;

  /// The lock that was tapped: a PIN opens the number keyboard.
  final String type;
  final String code;

  /// The box's name; "Code" when left out.
  final String? name;
  final String? subtitle;
  final String? help;

  @override
  State<LockCodeForm> createState() => _LockCodeFormState();
}

class _LockCodeFormState extends State<LockCodeForm> {
  late final _code = TextEditingController(text: widget.code);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_code.text.trim());

  @override
  Widget build(BuildContext context) {
    final name = widget.name ?? context.l10n.code;
    final box = BigBox(
      controller: _code,
      child: TextField(
        key: Key('${widget.keyPrefix}-lockValue'),
        controller: _code,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _done(),
        keyboardType: widget.type == 'PIN'
            ? TextInputType.number
            : keyboardFor('lockValue'),
        textCapitalization: capitalizationFor('lockValue'),
        inputFormatters: inputRuleFor('lockValue'),
        decoration: InputDecoration(label: FieldLabel(name)),
      ),
    );
    return SmallForm(
      title: shopValue(context, widget.type),
      subtitle: widget.subtitle,
      typed: () => _code.text != widget.code,
      doneKey: const Key('lock-done'),
      onDone: _done,
      children: [
        const SizedBox(height: 8),
        if (widget.help case final help?)
          HelpAbove(title: name, body: help, child: box)
        else
          box,
      ],
    );
  }
}

/// SEVERAL FROM A LIST THE SHOP CAN GROW (what was left with the phone): one
/// row that slides sideways, what is picked first, with a find box once the
/// list is long, and "+ New". Not every choice at once: that looked messy
/// (owner, 2026-12-29).
class PickManyForm extends StatefulWidget {
  const PickManyForm({
    super.key,
    required this.keyPrefix,
    required this.title,
    required this.values,
    required this.picked,
  });

  /// The choices are `option-<keyPrefix>-<value>`, Done `<keyPrefix>-done`.
  final String keyPrefix;
  final String title;
  final List<String> values;
  final List<String> picked;

  @override
  State<PickManyForm> createState() => _PickManyFormState();
}

class _PickManyFormState extends State<PickManyForm> {
  late final List<String> _picked = [...widget.picked];

  /// New words for the shop's list, filed by the page on Done.
  final List<String> _added = [];

  @override
  Widget build(BuildContext context) => SmallForm(
    title: widget.title,
    typed: () => _added.isNotEmpty || !listEquals(_picked, widget.picked),
    doneKey: Key('${widget.keyPrefix}-done'),
    onDone: () => Navigator.of(context).pop((picked: _picked, added: _added)),
    children: [
      const SizedBox(height: 8),
      ToggleRow(
        values: [...widget.values, ..._added],
        picked: _picked.toSet(),
        keyPrefix: widget.keyPrefix,
        onToggle: (v, on) =>
            setState(() => on ? _picked.add(v) : _picked.remove(v)),
        onAdd: (v) => setState(() {
          _added.add(v);
          _picked.add(v);
        }),
      ),
    ],
  );
}

/// THE ADDRESS of the person on the form.
class AddressForm extends StatefulWidget {
  const AddressForm({
    super.key,
    required this.keyPrefix,
    required this.address,
    this.who = '',
  });

  /// The boxes are `<keyPrefix>-line`, `-city` and `-pincode`.
  final String keyPrefix;
  final String address;

  /// Whose it is, under the title.
  final String who;

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  late final _address = TextEditingController(text: widget.address);

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SmallForm(
    title: context.l10n.wizMoreDetails,
    subtitle: widget.who.isEmpty ? null : widget.who,
    typed: () => _address.text != widget.address,
    doneKey: const Key('address-done'),
    onDone: () => Navigator.of(context).pop(_address.text.trim()),
    children: [
      const SizedBox(height: 8),
      AddressFields(
        roomy: true,
        controller: _address,
        keyPrefix: widget.keyPrefix,
      ),
    ],
  );
}

/// What is wrong, in red, under the box or the line.
class _Wrong extends StatelessWidget {
  const _Wrong(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
