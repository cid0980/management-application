/// THE WORDS ON AN AADHAAR CARD, FROM THE TEXT A CAMERA READ
///
/// The phone reads the English lines of the card's front and back; this picks
/// the name, date of birth, gender, number, "son of / daughter of / wife of"
/// line and address out of that text. A camera does not read perfectly (a
/// glare, a fold, a curved card), so every part may come back empty and the
/// person always sees and corrects what was found before it is kept. It is
/// plain text work on purpose: no phone is needed to test it.
library;

class AadhaarDetails {
  const AadhaarDetails({
    this.type = 'Aadhaar',
    this.name = '',
    this.dob = '',
    this.gender = '',
    this.number = '',
    this.relation = '',
    this.relative = '',
    this.address = '',
    this.pincode = '',
  });

  /// Which card this was read from: Aadhaar, PAN, Voter ID or Driving
  /// License. The class began as the Aadhaar reader and now holds the details
  /// of any of them (see id_card_text.dart); the unused parts stay empty.
  final String type;

  final String name;

  /// "12/05/1990", or just the year when that is all the card says.
  final String dob;
  final String gender;

  /// Twelve digits, no spaces; empty when none was read.
  final String number;

  /// "S/O", "D/O", "W/O", "C/O" or "H/O", and the name after it.
  final String relation;
  final String relative;
  final String address;
  final String pincode;

  bool get isEmpty =>
      name.isEmpty &&
      dob.isEmpty &&
      gender.isEmpty &&
      number.isEmpty &&
      relative.isEmpty &&
      address.isEmpty;

  AadhaarDetails copyWith({
    String? type,
    String? name,
    String? dob,
    String? gender,
    String? number,
    String? relation,
    String? relative,
    String? address,
    String? pincode,
  }) => AadhaarDetails(
    type: type ?? this.type,
    name: name ?? this.name,
    dob: dob ?? this.dob,
    gender: gender ?? this.gender,
    number: number ?? this.number,
    relation: relation ?? this.relation,
    relative: relative ?? this.relative,
    address: address ?? this.address,
    pincode: pincode ?? this.pincode,
  );

  /// The proof as lines of text, kept on the customer's record.
  /// Empty parts are left out.
  String toText() {
    final spaced = number.length == 12
        ? '${number.substring(0, 4)} ${number.substring(4, 8)} '
              '${number.substring(8)}'
        : number;
    final relationLabel = switch (relation) {
      'S/O' => 'Son of',
      'D/O' => 'Daughter of',
      'W/O' => 'Wife of',
      'H/O' => 'Husband of',
      'C/O' => 'Care of',
      _ => 'Parent / guardian',
    };
    final numberLabel = switch (type) {
      'PAN' => 'PAN number',
      'Voter ID' => 'Voter ID number',
      'Driving License' => 'Driving licence number',
      _ => 'Aadhaar number',
    };
    final lines = <(String, String)>[
      ('Name', name),
      ('Date of birth', dob),
      ('Gender', gender),
      (relationLabel, relative),
      ('Address', address),
      // The pincode on its own line only when the address does not hold it.
      ('Pincode', address.contains(pincode) ? '' : pincode),
      (numberLabel, spaced),
    ];
    return [
      for (final l in lines)
        if (l.$2.trim().isNotEmpty) '${l.$1}: ${l.$2.trim()}',
    ].join('\n');
  }
}

const _notAName = [
  'government',
  'india',
  'authority',
  'aadhaar',
  'aadhar',
  'uidai',
  'unique',
  'identification',
  'address',
  'male',
  'female',
  'transgender',
  'dob',
  'birth',
  'year',
  'vid',
  'help',
  'www',
  'enrolment',
  'enrollment',
  'download',
  'issue',
  'mera',
  'proof',
  'identity',
  'citizenship',
  'verification',
];

bool _looksLikeName(String line) {
  final t = line.trim();
  if (t.length < 3 || t.length > 40) return false;
  if (!RegExp(r"^[A-Za-z][A-Za-z .'\-]+$").hasMatch(t)) return false;
  final low = t.toLowerCase();
  for (final w in _notAName) {
    if (low.contains(w)) return false;
  }
  return true;
}

final RegExp _number = RegExp(r'(?<![\d])(\d{4})\s*(\d{4})\s*(\d{4})(?![\d])');
final RegExp _dateOfBirth = RegExp(
  r'(?:DOB|D\.O\.B|Date\s+of\s+Birth|Birth)\s*[:\-.]?\s*(\d{1,2}\s*[/\-.]\s*\d{1,2}\s*[/\-.]\s*\d{4}|\d{4})',
  caseSensitive: false,
);
final RegExp _anyDate = RegExp(r'\b(\d{2}[/\-.]\d{2}[/\-.]\d{4})\b');
final RegExp _relation = RegExp(
  r'\b([SDWCH])\s*/\s*O\b\s*[:.\-]?\s*([A-Za-z][A-Za-z .]*?)\s*(?:,|\n|$)',
  caseSensitive: false,
);
final RegExp _pin = RegExp(r'(?<![\d])([1-9][0-9]{5})(?![\d])');

/// What can be told from [front] and [back], the text read from each side
/// (either may be empty when only one side was photographed).
AadhaarDetails parseAadhaar({String front = '', String back = ''}) {
  final both = '$front\n$back';

  // The number: the first twelve digits that are not the "VID" (a longer,
  // sixteen-digit number printed under the card's number).
  var number = '';
  for (final m in _number.allMatches(both)) {
    final before = both.substring(0, m.start).trimRight().toUpperCase();
    final after = both.length > m.end ? both.substring(m.end) : '';
    final viD = before.endsWith('VID') || before.endsWith('VID:');
    final partOfSixteen = RegExp(r'^\s*\d{4}').hasMatch(after);
    if (viD || partOfSixteen) continue;
    number = '${m[1]}${m[2]}${m[3]}';
    break;
  }

  // Date of birth, else a bare date, else nothing.
  var dob = '';
  final d = _dateOfBirth.firstMatch(both);
  if (d != null) {
    dob = d[1]!.replaceAll(RegExp(r'\s'), '').replaceAll(RegExp(r'[\-.]'), '/');
  } else {
    final any = _anyDate.firstMatch(front);
    if (any != null) dob = any[1]!.replaceAll(RegExp(r'[\-.]'), '/');
  }

  var gender = '';
  final g = RegExp(
    r'\b(Female|Male|Transgender)\b',
    caseSensitive: false,
  ).firstMatch(both);
  if (g != null) {
    final w = g[1]!.toLowerCase();
    gender = w[0].toUpperCase() + w.substring(1);
  }

  // The name: the nearest plain-words line above the date of birth on the
  // front. Without a date line, the first plain line after "Government".
  final frontLines = front
      .split(RegExp(r'[\r\n]+'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  var name = '';
  final dobAt = frontLines.indexWhere(
    (l) =>
        RegExp(r'DOB|D\.O\.B|Birth', caseSensitive: false).hasMatch(l) ||
        RegExp(r'\d{2}[/\-.]\d{2}[/\-.]\d{4}').hasMatch(l),
  );
  if (dobAt > 0) {
    for (var i = dobAt - 1; i >= 0; i--) {
      if (_looksLikeName(frontLines[i])) {
        name = frontLines[i];
        break;
      }
    }
  }
  if (name.isEmpty) {
    for (final l in frontLines) {
      if (_looksLikeName(l)) {
        name = l;
        break;
      }
    }
  }

  // "S/O Murugan", on the back (or the front of older cards).
  var relation = '';
  var relative = '';
  final r = _relation.firstMatch('$back\n$front');
  if (r != null) {
    relation = '${r[1]!.toUpperCase()}/O';
    relative = r[2]!.trim();
  }

  // The address: the lines after "Address" on the back, up to the number, the
  // VID or the help lines, joined into one line; the "S/O …," part is the
  // relative, already taken.
  var address = '';
  final source = back.isNotEmpty ? back : front;
  final lines = source
      .split(RegExp(r'[\r\n]+'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  final at = lines.indexWhere(
    (l) => RegExp(r'^address\b', caseSensitive: false).hasMatch(l),
  );
  if (at >= 0) {
    final parts = <String>[];
    for (var i = at; i < lines.length; i++) {
      var l = lines[i];
      if (i == at) {
        l = l.replaceFirst(
          RegExp(r'^address\s*[:\-]?\s*', caseSensitive: false),
          '',
        );
      }
      if (_number.hasMatch(l) && !_pin.hasMatch(l.replaceAll(_number, ''))) {
        break;
      }
      if (RegExp(
        r'VID|help@|www\.|1947|uidai',
        caseSensitive: false,
      ).hasMatch(l)) {
        break;
      }
      if (l.isNotEmpty) parts.add(l);
    }
    address = parts.join(', ');
    if (r != null) {
      address = address.replaceFirst(
        RegExp(
          r'^\s*[SDWCH]\s*/\s*O\s*[:.\-]?\s*' +
              RegExp.escape(relative) +
              r'\s*,?\s*',
          caseSensitive: false,
        ),
        '',
      );
    }
    address = address
        .replaceAll(RegExp(r'\s*,\s*,+'), ',')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '');
  }
  final pin = _pin.allMatches(address).map((m) => m[1]!).lastOrNull ?? '';

  return AadhaarDetails(
    name: name,
    dob: dob,
    gender: gender,
    number: number,
    relation: relation,
    relative: relative,
    address: address,
    pincode: pin,
  );
}
