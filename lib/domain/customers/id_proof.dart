/// WHAT A SELLER'S OR CUSTOMER'S ID NUMBER LOOKS LIKE
///
/// One rule per kind of ID, used by every box that takes one:
///
/// - **Aadhaar:** twelve digits and nothing else, so the box opens the number
///   pad and refuses letters and a thirteenth digit.
/// - **PAN:** five letters, four digits, one letter (ABCDE1234F).
/// - **Driving licence, voter ID:** letters and digits only, 6 to 20 of them
///   (the states and the years all write them differently).
/// - **Other:** anything.
///
/// A number that is already saved is never rejected here: old records keep
/// whatever was typed (some only have the last four digits). The rules judge
/// what a person is typing now.
library;

const int kAadhaarDigits = 12;

/// The ID kinds, as the counter offers them.
const String kAadhaar = 'Aadhaar';
const String kPan = 'PAN';

/// Whether a box for this ID kind takes digits only (and so opens the number
/// pad).
bool idIsNumeric(String type) => type == kAadhaar;

/// How many characters the box holds; null for no fixed cap.
int? idMaxLength(String type) => switch (type) {
  kAadhaar => kAadhaarDigits,
  kPan => 10,
  'Driving License' || 'Voter ID' => 20,
  _ => null,
};

/// What a person typed or pasted for [type], cut down to what that kind of
/// number can contain: digits for Aadhaar (so `1234 5678 9012` pastes fine),
/// capital letters and digits for the lettered kinds.
String cleanIdNumber(String type, String typed) {
  if (type == kAadhaar) {
    final d = typed.replaceAll(RegExp(r'[^0-9]'), '');
    return d.length > kAadhaarDigits ? d.substring(0, kAadhaarDigits) : d;
  }
  if (type == kPan || type == 'Driving License' || type == 'Voter ID') {
    final s = typed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final cap = idMaxLength(type)!;
    return s.length > cap ? s.substring(0, cap) : s;
  }
  return typed;
}

final RegExp _pan = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
final RegExp _lettersDigits = RegExp(r'^[A-Z0-9]{6,20}$');

/// Why [number] cannot be a [type] number, or null when it can (or is empty:
/// whether an ID is needed at all is the form's question, not this one's).
String? idNumberProblem(String type, String number) {
  final n = number.trim();
  if (n.isEmpty) return null;
  switch (type) {
    case kAadhaar:
      return RegExp(r'^[0-9]{12}$').hasMatch(n)
          ? null
          : 'An Aadhaar number is exactly 12 digits';
    case kPan:
      return _pan.hasMatch(n.toUpperCase())
          ? null
          : 'A PAN is 5 letters, 4 digits, 1 letter (like ABCDE1234F)';
    case 'Driving License':
    case 'Voter ID':
      return _lettersDigits.hasMatch(n.toUpperCase())
          ? null
          : 'This ID number is 6 to 20 letters and digits';
  }
  return null;
}

/// The one-line proof kept on a record: "Aadhaar 123456789012".
String joinIdProof(String type, String number) =>
    [type.trim(), number.trim()].where((p) => p.isNotEmpty).join(' ');

/// The kind and the number from a one-line proof. The kind is whichever of
/// [kinds] the text starts with; the rest is the number. Text that starts
/// with none of them is all number, with no kind.
({String type, String number}) splitIdProof(
  String text,
  Iterable<String> kinds,
) {
  final t = text.trim();
  for (final k in kinds) {
    if (t == k) return (type: k, number: '');
    if (t.startsWith('$k ')) {
      return (type: k, number: t.substring(k.length).trim());
    }
  }
  return (type: '', number: t);
}

/// The kind and number in words typed freely: "aadhaar 1234 5678 9012",
/// "licence TN01 2020", or a number alone whose shape says which card it is.
/// The kind alone comes back with no number; '' when nothing is told.
String readIdProof(String text) {
  final t = text.trim();
  final word = _kindWord.firstMatch(t);
  final number = t
      .substring(word?.end ?? 0)
      .replaceAll(RegExp(r'[\s:\-]'), '')
      .toUpperCase();
  final kind = switch (word?.group(1)?.toLowerCase()) {
    null =>
      idNumberProblem(kAadhaar, number) == null
          ? kAadhaar
          : _pan.hasMatch(number)
          ? kPan
          : '',
    final w when w.startsWith('pan') => kPan,
    final w when w.startsWith('vot') || w.startsWith('elec') => 'Voter ID',
    final w when w.startsWith('a') => kAadhaar,
    _ => 'Driving License',
  };
  if (number.isEmpty) return word == null ? '' : kind;
  // A number, not a sentence.
  if (!RegExp(r'^[0-9A-Z/]*[0-9][0-9A-Z/]*$').hasMatch(number)) return '';
  return joinIdProof(kind, number);
}

final _kindWord = RegExp(
  r'^(?:my |the |his |her |their )?'
  r'(a+dh?aa?r|adhar|aadjer|pan|vot(?:er|ing)|election|driving|dl|'
  r'li[cs]en[cs]e|lincence|lisense)\b'
  r'(?:\s*(?:card|id|li[cs]en[cs]e|number|no|is)\b)*',
  caseSensitive: false,
);

/// The card's words kept on a customer ("Name: Ravi", one per line) as
/// facts to show: each "Name: value" line under its name, and lines typed
/// with no name together under [otherLabel], so nothing typed is hidden.
Map<String, String> idDetailFacts(String idDetails, String otherLabel) {
  final facts = <String, String>{};
  final other = <String>[];
  for (final raw in idDetails.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final at = line.indexOf(': ');
    if (at <= 0) {
      other.add(line);
      continue;
    }
    final name = line.substring(0, at).trim();
    final value = line.substring(at + 2).trim();
    if (value.isEmpty) continue;
    facts[name] = facts.containsKey(name) ? '${facts[name]}, $value' : value;
  }
  if (other.isNotEmpty) {
    final label = facts.containsKey(otherLabel) ? '$otherLabel ·' : otherLabel;
    facts[label] = other.join('\n');
  }
  return facts;
}
