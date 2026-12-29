import 'package:flutter/services.dart';

import 'root_messenger.dart';
import '../../domain/products/compatible_models.dart' show typeModelList;

/// WHAT A NUMBER BOX ACCEPTS — ONE RULE FOR THE WHOLE APP
///
/// Every money box, quantity box and code box takes its typing rules from
/// here, so a price on the repair form and a price on the expense form
/// cannot disagree about what a price is:
///
/// - **Money:** digits and one point, at most two decimals (paise), at most
///   [kMaxMoneyDigits] digits before the point (₹9,99,99,999). No minus sign,
///   no letters, nothing that could have come from a stray barcode scan.
/// - **Whole numbers** (quantities, counts, days): digits only.
/// - **Codes** (IMEI, battery %): digits only, with a length cap.
/// - **Phone numbers:** the 10-digit mobile number only. A pasted
///   `+91 98765 43210` or `098765-43210` is cut down to its ten digits; an
///   eleventh digit cannot be typed; letters are refused. The box shows a
///   `7/10` counter so a missing digit is seen before Save.
///
/// Rules that need context (a price is required here, a quantity must not
/// pass the shelf there) stay with each form; these only stop what can
/// never be right.
const int kMaxMoneyDigits = 8;

/// An Indian mobile number: what every phone box in the app takes.
const int kPhoneDigits = 10;

/// An IMEI as printed on the box and shown by *#06#.
const int kImeiDigits = 15;

const Set<String> _phoneFields = {
  'phone',
  'altPhone',
  'customerPhone',
  'sellerPhone',
  'sellerAltPhone',
  'supplierPhone',
};

List<TextInputFormatter> phoneInput() => [_PhoneFormatter()];

/// How many digits a box holds, for its `n/10` counter (TextField.maxLength).
/// Null for boxes with no fixed length.
int? maxDigitsFor(String field) => _phoneFields.contains(field)
    ? kPhoneDigits
    : (field == 'imei' || field == 'imei2')
    ? kImeiDigits
    : null;

List<TextInputFormatter> moneyInput() => [_MoneyFormatter()];

/// The number pad with a decimal point — what a money box opens. Plain
/// [TextInputType.number] has no point key on many Android keyboards, so
/// ₹499.50 could not be typed.
const TextInputType moneyKeyboard = TextInputType.numberWithOptions(
  decimal: true,
);

const Set<String> _moneyFields = {
  'estimatedPrice',
  'advancePaid',
  'rawMaterialCost',
  'outsideLabourCost',
  'purchasePrice',
  'askingPrice',
  'otherCost',
  'costPrice',
  'sellingPrice',
  'mrp',
  'budget',
  'maxBudget',
  'quotedPrice',
  // The two parts of an advance or a payment paid in cash and UPI at once:
  // money boxes like the one they stand in for.
  'splitCash',
  'splitUpi',
  'splitCard',
};

const Set<String> _wholeFields = {
  'reorderLevel',
  'reorderQuantity',
  'stock',
  'openingStock',
};

/// The keyboard a form field opens, by its key: the number pad for anything
/// that only takes numbers, the dial pad for phone numbers. Null for text.
TextInputType? keyboardFor(String field) {
  if (_moneyFields.contains(field)) return moneyKeyboard;
  if (_phoneFields.contains(field)) return TextInputType.phone;
  if (_wholeFields.contains(field) ||
      field == 'imei' ||
      field == 'imei2' ||
      field == 'batteryHealth') {
    return TextInputType.number;
  }
  return null;
}

const Set<String> _wordFields = {
  'name',
  'brand',
  'model',
  'colour',
  'variant',
  'supplier',
  'sellerName',
  'customerName',
  'address',
  'customerAddress',
  'sellerAddress',
};
const Set<String> _sentenceFields = {
  'notes',
  'note',
  'complaint',
  'remarks',
  'description',
  'conditionDescription',
  'accessories',
};

/// How a box capitalises, by its key: a capital at the start of each word
/// for the name of a person or a thing, at the start of a sentence for
/// notes, nothing for the rest (numbers, codes). One rule for every form: a
/// product was saved as "probe case" while the same box on another form gave
/// capitals (fix prompt 113, A6).
TextCapitalization capitalizationFor(String field) {
  if (_wordFields.contains(field)) return TextCapitalization.words;
  if (_sentenceFields.contains(field)) return TextCapitalization.sentences;
  return TextCapitalization.none;
}

/// A count: digits only. A dot or a minus is not let in (it used to be
/// dropped, so 1.5 became 15); [onRefused] lets the box say so (#39).
List<TextInputFormatter> wholeNumberInput({
  int maxDigits = 6,
  VoidCallback? onRefused,
}) => [
  TextInputFormatter.withFunction((old, next) {
    if (RegExp(r'\D').hasMatch(next.text)) {
      // Said under the box when the form handles it, as a short notice
      // otherwise: never refused in silence.
      (onRefused ?? sayWholeNumbersOnly)();
      return old;
    }
    return next;
  }),
  LengthLimitingTextInputFormatter(maxDigits),
];

List<TextInputFormatter> digitsInput(int maxLength) => [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(maxLength),
];

/// An IMEI box. Text with letters in it (pasted, autofill, voice) is not
/// let in at all: taking the letters out would leave a number nobody typed.
/// Spaces and dashes inside the digits are taken out.
List<TextInputFormatter> imeiInput() => [
  TextInputFormatter.withFunction((old, next) {
    if (RegExp(r'[^0-9\s\-/]').hasMatch(next.text)) return old;
    final digits = next.text.replaceAll(RegExp(r'\D'), '');
    if (digits == next.text) return next;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }),
  LengthLimitingTextInputFormatter(kImeiDigits),
];

/// The typing rule for a form field, by its key — what the shared `_field`
/// helpers of the forms use. Null for a field with no rule (names, notes).
List<TextInputFormatter>? inputRuleFor(String field) => switch (field) {
  _ when _moneyFields.contains(field) => moneyInput(),
  'imei' || 'imei2' => imeiInput(),
  'phone' ||
  'altPhone' ||
  'customerPhone' ||
  'sellerPhone' ||
  'sellerAltPhone' ||
  'supplierPhone' => phoneInput(),
  'batteryHealth' => digitsInput(3),
  _ when _wholeFields.contains(field) => wholeNumberInput(maxDigits: 5),
  _ => null,
};

class _MoneyFormatter extends TextInputFormatter {
  static final _shape = RegExp(r'^\d*\.?\d{0,2}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // A pasted "₹1,500" keeps its digits and point; anything else goes.
    final text = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final whole = text.split('.').first;
    if (!_shape.hasMatch(text) || whole.length > kMaxMoneyDigits) {
      return oldValue;
    }
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Keeps a phone box to the ten digits of the number.
///
/// Typing `+91` first is allowed and dropped once the next digit comes, so
/// the box never holds a country code the counter would count. Another
/// country code, letters, or more than ten digits: the edit is refused and
/// the box stays as it was.
class _PhoneFormatter extends TextInputFormatter {
  static final _letters = RegExp(r'[^0-9+\-\s().]');
  static final _spacing = RegExp(r'[\s\-().]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_letters.hasMatch(newValue.text)) return oldValue;
    var t = newValue.text.replaceAll(_spacing, '');
    // "+" and "+9" on the way to "+91".
    if (t == '+' || t == '+9') return newValue.copyWith(text: t);
    if (t.startsWith('+91')) {
      t = t.substring(3);
    } else if (t.contains('+')) {
      return oldValue;
    }
    if (t.length == 12 && t.startsWith('91')) t = t.substring(2);
    t = t.replaceFirst(RegExp(r'^0+'), '');
    if (t.length > kPhoneDigits) return oldValue;
    if (t == newValue.text) return newValue;
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}

/// The phone models a product fits: a space or comma after a model becomes
/// ", " (owner: "auto comma after entering like t12, t67"). The rules are in
/// compatible_models.dart.
TextInputFormatter modelListInput() =>
    TextInputFormatter.withFunction((old, next) {
      final cursor = next.selection.isValid
          ? next.selection.extentOffset
          : next.text.length;
      final typed = typeModelList(old.text, next.text, cursor);
      if (typed.text == next.text && typed.cursor == cursor) return next;
      return TextEditingValue(
        text: typed.text,
        selection: TextSelection.collapsed(offset: typed.cursor),
      );
    });
