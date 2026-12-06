/// THE WORDS ON A PAN, VOTER ID OR DRIVING LICENCE, FROM THE TEXT A CAMERA READ
///
/// The same idea as the Aadhaar reader (aadhaar_text.dart): the phone reads the
/// English lines of the card, and this picks the number, name, father's name,
/// date of birth and address out of them. The number is the dependable part
/// (each card writes it in a fixed pattern). Names and addresses depend on the
/// layout, which differs between card versions and states, so they may come
/// back empty or wrong — the person always checks and corrects what was found
/// before it is kept. Plain text work on purpose, so no phone is needed to
/// test it.
library;

import 'aadhaar_text.dart';
import 'id_proof.dart';

/// What can be told from [front] and [back] of a [type] card. [type] is one of
/// Aadhaar, PAN, Voter ID, Driving License; any other kind reads nothing.
AadhaarDetails parseIdCard(String type, {String front = '', String back = ''}) {
  switch (type) {
    case kAadhaar:
      return parseAadhaar(front: front, back: back);
    case kPan:
      return _parsePan('$front\n$back');
    case 'Voter ID':
      return _parseVoter(front, back);
    case 'Driving License':
      return _parseLicence(front, back);
  }
  return const AadhaarDetails(type: '');
}

/// Whether the camera can read this kind of card.
bool idCanBeRead(String type) =>
    type == kAadhaar ||
    type == kPan ||
    type == 'Voter ID' ||
    type == 'Driving License';

/// A PAN card has everything on its front.
bool idHasBackToRead(String type) => type != kPan;

// ---------------------------------------------------------------------------
// shared pieces

List<String> _lines(String text) => text
    .split(RegExp(r'[\r\n]+'))
    .map((l) => l.trim())
    .where((l) => l.isNotEmpty)
    .toList();

final RegExp _date = RegExp(
  r'(?<!\d)(\d{1,2})\s*[/\-.]\s*(\d{1,2})\s*[/\-.]\s*(\d{4})(?!\d)',
);

String _dobFrom(String text) {
  // A date near "DOB / Date of Birth" first; else the first date at all.
  final labelled = RegExp(
    r'(?:DOB|D\.O\.B|Date\s+of\s+Birth|Birth)[^\d\n]{0,25}' + _date.pattern,
    caseSensitive: false,
  ).firstMatch(text);
  final m = labelled == null
      ? _date.firstMatch(text)
      : RegExp(_date.pattern).firstMatch(labelled[0]!);
  if (m == null) return '';
  String two(String s) => s.padLeft(2, '0');
  return '${two(m[1]!)}/${two(m[2]!)}/${m[3]}';
}

const _notAName = [
  'income',
  'tax',
  'department',
  'govt',
  'government',
  'india',
  'indian',
  'permanent',
  'account',
  'number',
  'card',
  'signature',
  'name',
  'father',
  'mother',
  'husband',
  'date',
  'birth',
  'election',
  'commission',
  'elector',
  'identity',
  'photo',
  'sex',
  'gender',
  'male',
  'female',
  'address',
  'licence',
  'license',
  'driving',
  'union',
  'valid',
  'issue',
  'authority',
  'class',
  'blood',
  'transport',
  'signature',
  'holder',
  'state',
  'resident',
  'epic',
  'age',
];

bool _plainName(String line) {
  final t = line.trim();
  if (t.length < 3 || t.length > 40) return false;
  if (!RegExp(r"^[A-Za-z][A-Za-z .'\-]+$").hasMatch(t)) return false;
  final low = t.toLowerCase();
  for (final w in _notAName) {
    if (RegExp('\\b$w\\b').hasMatch(low)) return false;
  }
  return true;
}

/// The value written after a label: on the label's own line after ":" or "-",
/// else the next line. Null when neither looks right ([accept] decides).
String? _after(
  List<String> lines,
  RegExp label, {
  bool Function(String)? accept,
}) {
  final ok = accept ?? _plainName;
  for (var i = 0; i < lines.length; i++) {
    final m = label.firstMatch(lines[i]);
    if (m == null) continue;
    final rest = lines[i]
        .substring(m.end)
        .replaceFirst(RegExp(r'^[\s:\-./]+'), '');
    if (ok(rest)) return rest.trim();
    // Skip a following bare label such as "/ नाम" and take the next good line.
    for (var j = i + 1; j < lines.length && j <= i + 2; j++) {
      if (ok(lines[j])) return lines[j].trim();
    }
  }
  return null;
}

final RegExp _pin = RegExp(r'(?<![\d])([1-9][0-9]{5})(?![\d])');

String _tidyAddress(String text) => text
    .replaceAll(RegExp(r'\s*,\s*,+'), ',')
    .replaceAll(RegExp(r'\s{2,}'), ' ')
    .replaceAll(RegExp(r'^[\s,:\-]+|[\s,]+$'), '');

/// The lines after an "Address" label, up to [stop], joined into one line.
String _addressAfter(List<String> lines, RegExp stop, {int most = 6}) {
  final at = lines.indexWhere(
    (l) => RegExp(r'^\W*address\b', caseSensitive: false).hasMatch(l),
  );
  if (at < 0) return '';
  final parts = <String>[];
  for (var i = at; i < lines.length && parts.length < most; i++) {
    var l = lines[i];
    if (i == at) {
      l = l.replaceFirst(
        RegExp(r'^\W*address\s*[:\-]?\s*', caseSensitive: false),
        '',
      );
    } else if (stop.hasMatch(l)) {
      break;
    }
    if (l.isNotEmpty) parts.add(l);
  }
  return _tidyAddress(parts.join(', '));
}

// ---------------------------------------------------------------------------
// PAN

/// Letters a camera mistakes for digits and the reverse, in a PAN's fixed
/// pattern (AAAAA9999A): fixing them by position rescues a number read as
/// "ABCDE1234F" but mis-seen as "A8CDE l234F".
const _toLetter = {'0': 'O', '1': 'I', '5': 'S', '8': 'B', '2': 'Z', '6': 'G'};
const _toDigit = {
  'O': '0',
  'I': '1',
  'L': '1',
  'S': '5',
  'B': '8',
  'Z': '2',
  'G': '6',
};

String _panFrom(String text) {
  for (final m in RegExp(
    r'(?<![A-Za-z0-9])([A-Za-z0-9]{10})(?![A-Za-z0-9])',
  ).allMatches(text)) {
    final t = m[1]!.toUpperCase();
    final b = StringBuffer();
    for (var i = 0; i < 10; i++) {
      final c = t[i];
      if (i < 5 || i == 9) {
        b.write(_toLetter[c] ?? c);
      } else {
        b.write(_toDigit[c] ?? c);
      }
    }
    final fixed = b.toString();
    if (RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(fixed)) return fixed;
  }
  return '';
}

AadhaarDetails _parsePan(String text) {
  final lines = _lines(text);
  final number = _panFrom(text);

  var name =
      _after(lines, RegExp(r"^\W*name\b(?!\s*of)", caseSensitive: false)) ?? '';
  var father =
      _after(lines, RegExp(r"father'?s?\s*name", caseSensitive: false)) ?? '';

  // No labels read: the two plain lines after the number are the holder's name
  // and then the father's, in that order on every PAN card.
  if (number.isNotEmpty && (name.isEmpty || father.isEmpty)) {
    final at = number.isEmpty
        ? -1
        : lines.indexWhere((l) => l.toUpperCase().contains(number));
    final plain = <String>[
      for (var i = at + 1; i < lines.length; i++)
        if (_plainName(lines[i])) lines[i],
    ];
    if (name.isEmpty && plain.isNotEmpty) name = plain.first;
    if (father.isEmpty && plain.length > 1) father = plain[1];
  }

  return AadhaarDetails(
    type: kPan,
    name: _caps(name),
    dob: _dobFrom(text),
    number: number,
    relative: _caps(father),
  );
}

// ---------------------------------------------------------------------------
// Voter ID

AadhaarDetails _parseVoter(String front, String back) {
  final both = '$front\n$back';
  final lines = _lines(both);

  // Three letters then seven digits (ABC1234567).
  var number = '';
  for (final m in RegExp(
    r'(?<![A-Za-z0-9])([A-Za-z0-9]{10})(?![A-Za-z0-9])',
  ).allMatches(both)) {
    final t = m[1]!.toUpperCase();
    final b = StringBuffer();
    for (var i = 0; i < 10; i++) {
      final c = t[i];
      b.write(i < 3 ? (_toLetter[c] ?? c) : (_toDigit[c] ?? c));
    }
    final fixed = b.toString();
    if (RegExp(r'^[A-Z]{3}[0-9]{7}$').hasMatch(fixed)) {
      number = fixed;
      break;
    }
  }

  final name =
      _after(lines, RegExp(r"elector'?s?\s*name", caseSensitive: false)) ?? '';

  var relation = '';
  var relative = '';
  final rel = RegExp(
    r"(father|husband|mother)'?s?\s*name",
    caseSensitive: false,
  );
  final relLine = lines.indexWhere(rel.hasMatch);
  if (relLine >= 0) {
    relative = _after(lines, rel) ?? '';
    if (rel.firstMatch(lines[relLine])![1]!.toLowerCase() == 'husband') {
      relation = 'H/O';
    }
  }

  final gender = RegExp(
    r'\b(Female|Male|Third\s+Gender|Transgender)\b',
    caseSensitive: false,
  ).firstMatch(both);
  final g = gender == null
      ? RegExp(
          r'\b(?:Sex|Gender)\s*[:/\-]?\s*([MF])\b',
          caseSensitive: false,
        ).firstMatch(both)
      : null;
  var gen = '';
  if (gender != null) {
    final w = gender[1]!.toLowerCase();
    gen = w[0].toUpperCase() + w.substring(1);
  } else if (g != null) {
    gen = g[1]!.toUpperCase() == 'M' ? 'Male' : 'Female';
  }

  final address = _addressAfter(
    _lines(back.isNotEmpty ? back : front),
    RegExp(
      r'constituency|part\s*no|serial|date|electoral|registration|www\.|help|1950|signature|facsimile',
      caseSensitive: false,
    ),
  );
  final pin = _pin.allMatches(address).map((m) => m[1]!).lastOrNull ?? '';

  return AadhaarDetails(
    type: 'Voter ID',
    name: _caps(name),
    dob: _dobFrom(both),
    gender: gen,
    number: number,
    relation: relation,
    relative: _caps(relative),
    address: address,
    pincode: pin,
  );
}

// ---------------------------------------------------------------------------
// Driving licence

AadhaarDetails _parseLicence(String front, String back) {
  final both = '$front\n$back';
  final lines = _lines(both);

  // TN01 20110012345, TN-0120110012345, TN0120110012345 ...: state, RTO,
  // year, serial. Joined with no spaces so it fits the ID box.
  var number = '';
  final strict = RegExp(
    r'(?<![A-Za-z0-9])([A-Z]{2})[-\s]?(\d{2})[-\s]?((?:19|20)\d{2})[-\s]?(\d{7})(?!\d)',
  ).firstMatch(both.toUpperCase());
  if (strict != null) {
    number = '${strict[1]}${strict[2]}${strict[3]}${strict[4]}';
  } else {
    // Older or odd forms: whatever follows "DL No".
    final loose = RegExp(
      r'(?:DL|D\.L\.?|Licen[cs]e)\s*(?:No|Number)\.?\s*[:\-]?\s*([A-Z0-9][A-Z0-9\-\s/]{8,20})',
      caseSensitive: false,
    ).firstMatch(both);
    if (loose != null) {
      final c = loose[1]!.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
      if (c.length >= 8) number = c.length > 20 ? c.substring(0, 20) : c;
    }
  }

  final name =
      _after(lines, RegExp(r"^\W*name\b(?!\s*of)", caseSensitive: false)) ?? '';

  // "S/D/W of: SURESH KUMAR", "Son/Daughter/Wife of ...", "S/o ...".
  var relation = '';
  var relative = '';
  final rel = RegExp(
    r'(?:S\s*/\s*D\s*/\s*W|Son\s*/\s*Daughter\s*/\s*Wife|Son|Daughter|Wife|Husband|S\s*/\s*O|D\s*/\s*O|W\s*/\s*O|H\s*/\s*O)\s*(?:of|o)?\b\s*[:\-.]?',
    caseSensitive: false,
  );
  final r = _after(lines, rel);
  if (r != null) {
    relative = r;
    final labelLine = lines
        .firstWhere(rel.hasMatch, orElse: () => '')
        .toLowerCase();
    if (labelLine.contains('husband') || labelLine.contains('h/o')) {
      relation = 'H/O';
    } else if (labelLine.contains('wife') && !labelLine.contains('/')) {
      relation = 'W/O';
    }
  }

  final address = _addressAfter(
    lines,
    RegExp(
      r'issue|valid|validity|date|blood|organ|signature|authori|class|cov|doi|holder|donor|transport|emergency',
      caseSensitive: false,
    ),
  );
  final pin = _pin.allMatches(address).map((m) => m[1]!).lastOrNull ?? '';

  return AadhaarDetails(
    type: 'Driving License',
    name: _caps(name),
    dob: _dobFrom(both),
    number: number,
    relation: relation,
    relative: _caps(relative),
    address: address,
    pincode: pin,
  );
}

/// "RAMESH KUMAR" read in capitals becomes "Ramesh Kumar"; a name already in
/// mixed case is left alone.
String _caps(String name) {
  final t = name.trim();
  if (t.isEmpty || t.contains(RegExp(r'[a-z]'))) return t;
  return t
      .split(RegExp(r'\s+'))
      .map(
        (w) => w.isEmpty
            ? w
            : w.length <= 2 && w.contains('.')
            ? w
            : w[0] + w.substring(1).toLowerCase(),
      )
      .join(' ');
}
