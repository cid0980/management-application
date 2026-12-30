import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'input_rules.dart';

/// NUMBERS THAT ARE EASY TO READ WHILE THEY ARE TYPED (owner, 2026-12-30)
///
/// Money with its commas (1,25,000), an IMEI as 2-6-6-1 and a phone number
/// as 5-5. Buy phone, Repair and Sales have them.

/// "125000.5" as "1,25,000.5": the Indian way, on what is typed so far. Text
/// that is not a plain amount is left alone.
String withCommas(String text) {
  final plain = text.replaceAll(',', '');
  final m = RegExp(r'^(\d*)(\.\d*)?$').firstMatch(plain);
  if (m == null) return text;
  final whole = m[1]!;
  if (whole.length <= 3) return plain;
  final out = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final left = whole.length - i;
    if (i > 0 && (left == 3 || (left > 3 && left.isOdd))) out.write(',');
    out.write(whole[i]);
  }
  return '$out${m[2] ?? ''}';
}

/// A money box's words. An amount put in by the app (an edit, a draft, "All
/// ₹X") gets its commas as a typed one does. `asAmount` reads it.
class MoneyBoxController extends TextEditingController {
  MoneyBoxController({String text = ''}) : super(text: withCommas(text));

  @override
  set text(String newText) => super.text = withCommas(newText);

  /// Without the commas: for a draft, or to compare.
  String get plain => text.replaceAll(',', '');
}

/// [moneyInput], with the commas put in while typing. The cursor stays after
/// the digit it was after, and deleting a comma deletes the digit before it.
List<TextInputFormatter> commaMoneyInput() => [_CommaMoney()];

class _CommaMoney extends TextInputFormatter {
  static final _rule = moneyInput();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    var at = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : text.length;
    final was = oldValue.selection;
    if (was.isValid &&
        was.isCollapsed &&
        was.extentOffset == at + 1 &&
        at > 0 &&
        oldValue.text.length == text.length + 1 &&
        oldValue.text[at] == ',') {
      text = text.replaceRange(at - 1, at, '');
      at--;
    }
    final before = oldValue.text.replaceAll(',', '');
    var next = TextEditingValue(
      text: text.replaceAll(',', ''),
      selection: TextSelection.collapsed(
        offset: text.substring(0, at).replaceAll(',', '').length,
      ),
    );
    final typed = next.text;
    for (final rule in _rule) {
      next = rule.formatEditUpdate(TextEditingValue(text: before), next);
    }
    // Refused by the rule: the box stays as it was, cursor too.
    if (next.text == before && typed != before) return oldValue;
    final shown = withCommas(next.text);
    var digits = next.selection.extentOffset;
    var cursor = 0;
    while (cursor < shown.length && digits > 0) {
      if (shown[cursor] != ',') digits--;
      cursor++;
    }
    return TextEditingValue(
      text: shown,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// What a draft keeps: money without its commas, anything else as it is.
String plainWords(TextEditingController box) =>
    box is MoneyBoxController ? box.plain : box.text;

/// The typing rule for a money box: with commas when the box draws them.
List<TextInputFormatter> moneyInputFor(TextEditingController box) =>
    box is MoneyBoxController ? commaMoneyInput() : moneyInput();

/// A number drawn in groups. The gaps are only drawn: the text is the bare
/// digits, so the count, the checks, a scan, a draft and the save all have
/// what they had before.
class GroupedDigitsController extends TextEditingController {
  GroupedDigitsController(this.groups, {super.text});

  /// 35 487910 452368 1.
  GroupedDigitsController.imei() : this(const [2, 6, 6, 1]);

  /// 98765 43210.
  GroupedDigitsController.phone({String text = ''})
    : this(const [5, 5], text: text);

  final List<int> groups;

  static final _digits = RegExp(r'^\d+$');

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (!_digits.hasMatch(text)) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final gap = TextStyle(letterSpacing: (style?.fontSize ?? 15) * 0.4);
    final parts = <TextSpan>[];
    var from = 0;
    for (final size in groups) {
      final end = from + size;
      // A gap only once a digit follows it.
      if (end >= text.length) break;
      parts
        ..add(TextSpan(text: text.substring(from, end - 1)))
        ..add(TextSpan(text: text[end - 1], style: gap));
      from = end;
    }
    parts.add(TextSpan(text: text.substring(from)));
    return TextSpan(style: style, children: parts);
  }
}
