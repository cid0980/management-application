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

/// What is KEPT of an ID number once a record is saved.
///
/// An Aadhaar number is never stored whole: only its last four digits, the
/// way UIDAI's own masked Aadhaar shows it ("XXXX XXXX 9012"). That is
/// enough to match a seller to their card at the counter, and a leaked
/// record does not hand anyone a full Aadhaar number. The full number is
/// only ever in the box while it is being typed or scanned. Other kinds of
/// ID, and a number that is not a full Aadhaar (already masked, or the last
/// four that some old records hold), are kept as they are.
String keptIdNumber(String type, String number) {
  if (type != kAadhaar && type.trim().isNotEmpty) return number;
  final digits = number.replaceAll(RegExp(r'[^0-9]'), '');
  final looksWhole =
      digits.length == kAadhaarDigits &&
      RegExp(r'^[0-9\s-]+$').hasMatch(number.trim());
  if (!looksWhole) return number;
  return 'XXXX XXXX ${digits.substring(8)}';
}

/// [keptIdNumber] for the one-line proof a record keeps ("Aadhaar 1234…").
String keptIdProof(String text) {
  final s = splitIdProof(text, const [kAadhaar]);
  if (s.type.isEmpty && s.number.isEmpty) return text;
  return joinIdProof(s.type, keptIdNumber(s.type, s.number));
}

final RegExp _wholeAadhaarInText = RegExp(
  r'(?<![0-9])([0-9]{4})[ -]?([0-9]{4})[ -]?([0-9]{4})(?![0-9])',
);

/// Any full Aadhaar number written inside free text (a scanned card's
/// details), cut down to its last four digits, as [keptIdNumber] does.
String keptIdText(String text) => text.replaceAllMapped(
  _wholeAadhaarInText,
  (m) => 'XXXX XXXX ${m[3]}',
);
