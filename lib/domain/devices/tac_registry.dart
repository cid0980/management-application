/// THE READ-ONLY DEVICE DATABASE
///
/// An IMEI's first eight digits are its **TAC** — the Type Allocation Code,
/// which identifies the model. Scanning the back of a phone therefore tells
/// you what the phone is, and an intake can prefill brand and model instead of
/// asking someone to find "Redmi Note 13 Pro+ 5G" in a dropdown of four
/// hundred.
///
/// Read-only, and treated as a hint rather than an answer. Two things make it
/// wrong sometimes: the table is never complete, and a refurbished or
/// grey-market handset can carry a TAC that does not match what is in the
/// hand. So a lookup **prefills, and the form stays editable** — it never
/// replaces what somebody typed, and never blocks a save.
library;

class TacEntry {
  const TacEntry({
    required this.tac,
    required this.brand,
    required this.model,
    this.variant = '',
  });

  final String tac;
  final String brand;
  final String model;
  final String variant;

  String get device =>
      [brand, model, variant].where((p) => p.isNotEmpty).join(' ');
}

/// What asking the table came back with.
///
/// [checked] is false when the table could not be asked at all (no signal, no
/// permission): "not in the table" and "could not look" are different things to
/// say to a person, so they are different answers.
class TacAnswer {
  const TacAnswer(this.entry, {this.checked = true});

  final TacEntry? entry;
  final bool checked;
}

/// What a TAC lookup can tell an intake form.
abstract class TacRegistry {
  /// The device for this TAC, or null when the table does not have it.
  ///
  /// Null is the ordinary case, not an error: the table is a convenience and
  /// most of the shop's stock is not in it.
  TacEntry? lookup(String? tacOrImei);

  /// The same question, allowed to go to the server. A scan form awaits this;
  /// [lookup] stays instant for code that cannot wait.
  Future<TacAnswer> find(String? tacOrImei) async =>
      TacAnswer(lookup(tacOrImei));
}

/// The eight digits that key a TAC, or null when there are not eight.
String? tacKey(String? tacOrImei) {
  final digits = (tacOrImei ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.length < 8 ? null : digits.substring(0, 8);
}

/// "SAMSUNG" and "samsung" are Samsung. The loaded table is upper-case.
String tidyBrand(String raw) {
  final words = raw.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words
      .map(
        (w) => w.length <= 3 && w == w.toUpperCase() && w.length > 1
            ? w // OPPO stays loud only when short, like LG, HTC, ZTE
            : w[0].toUpperCase() + w.substring(1).toLowerCase(),
      )
      .join(' ');
}

/// A table row (`tacs/{tac}`) as an entry, or null when it is not usable.
TacEntry? tacEntryFromMap(String tac, Map<String, Object?>? data) {
  if (data == null) return null;
  final brand = (data['brand'] as String?)?.trim() ?? '';
  final specs = ((data['specs'] ?? data['model']) as String?)?.trim() ?? '';
  if (brand.isEmpty && specs.isEmpty) return null;
  final tidy = tidyBrand(brand);
  return TacEntry(tac: tac, brand: tidy, model: modelFromSpecs(tidy, specs));
}

/// The phone's name out of the loaded table's `specs` text.
///
/// The text is the source's own, and it repeats the brand and lists several
/// names: `OPPO A74, Oppo CPH2219`, `SAMSUNG, SAMSUNG GALAXY TAB S9 5G`,
/// `SAMSUNG GALAXY A3 (2016), Samsung SM-A310M2016`. The Model box wants one
/// name without the brand in front of it, so:
///
/// - the parts between commas are looked at one by one;
/// - a part that is only the brand is dropped, and the brand is cut off the
///   front of the others;
/// - the first part that is not a bare model code (`CPH2219`) or a year wins,
///   because the marketing name comes before the code more often than not;
///   when every part is a code, the first one is used;
/// - a name the source wrote in capitals is put into ordinary letters.
///
/// A guess, like all of the table: the form stays editable.
String modelFromSpecs(String brand, String specs) {
  final b = brand.trim().toLowerCase();
  String stripBrand(String part) {
    final lower = part.toLowerCase();
    if (b.isNotEmpty && lower.startsWith('$b ')) {
      return part.substring(b.length).trim();
    }
    return part;
  }

  final parts = <String>[];
  for (final raw in specs.split(',')) {
    final part = raw.trim();
    if (part.isEmpty || part.toLowerCase() == b) continue;
    final stripped = stripBrand(part);
    if (stripped.isEmpty || stripped.toLowerCase() == b) continue;
    if (!parts.any((p) => p.toLowerCase() == stripped.toLowerCase())) {
      parts.add(stripped);
    }
  }
  if (parts.isEmpty) return specs.trim();
  final code = RegExp(r'^[A-Za-z]{0,4}[- ]?\d{2,5}[A-Za-z0-9-]*$');
  final year = RegExp(r'^(19|20)\d{2}$');
  final name = parts.firstWhere(
    (p) => !code.hasMatch(p) && !year.hasMatch(p),
    orElse: () => parts.first,
  );
  return _tidyCaps(name);
}

/// "GALAXY TAB S9 5G" becomes "Galaxy Tab S9 5G". Only text with no lower-case
/// letter is touched; a word with a digit (S9, 5G, SM-A546E) and the few that
/// are always capitals (LTE, NFC, roman numerals) stay as they are.
String _tidyCaps(String text) {
  if (text.contains(RegExp(r'[a-z]'))) return text;
  const alwaysCaps = {'LTE', 'NFC', 'FE', 'GT', 'SE', 'XL', 'HD', 'TV', 'UI'};
  String word(String w) {
    if (w.contains(RegExp(r'\d')) ||
        alwaysCaps.contains(w) ||
        RegExp(r'^[IVX]+$').hasMatch(w)) {
      return w;
    }
    return w.isEmpty ? w : w[0] + w.substring(1).toLowerCase();
  }

  return text.split(' ').map(word).join(' ');
}

/// What a scan may put into a form, and what it must leave alone.
///
/// The table is a hint (see the library note): it fills an empty brand or
/// model, and never replaces what somebody typed. When it disagrees with a
/// typed value it says so and lets the person choose.
class TacFill {
  const TacFill({this.brand, this.model, this.differs = false});

  /// Values to put in, null when the box already has something.
  final String? brand;
  final String? model;

  /// A box holds something other than what the table says.
  final bool differs;
}

TacFill planTacFill(
  TacEntry entry, {
  required String brand,
  required String model,
  Iterable<String> shopBrands = const [],
}) {
  // The shop's own spelling of the brand wins, so a scan does not make a
  // second "SAMSUNG" next to the shop's "Samsung".
  var tableBrand = entry.brand;
  for (final b in shopBrands) {
    if (b.trim().toLowerCase() == tableBrand.toLowerCase()) {
      tableBrand = b.trim();
      break;
    }
  }
  final hasBrand = brand.trim().isNotEmpty;
  final hasModel = model.trim().isNotEmpty;
  final brandDiffers =
      hasBrand &&
      tableBrand.isNotEmpty &&
      brand.trim().toLowerCase() != tableBrand.toLowerCase();
  final modelDiffers =
      hasModel &&
      entry.model.isNotEmpty &&
      model.trim().toLowerCase() != entry.model.toLowerCase();
  return TacFill(
    brand: hasBrand || tableBrand.isEmpty ? null : tableBrand,
    model: hasModel || entry.model.isEmpty ? null : entry.model,
    differs: brandDiffers || modelDiffers,
  );
}

/// The TACs the shop sees most. Stands in for the `tac_registry` collection
/// until it is loaded from Firestore; the real table is thousands of rows.
const List<TacEntry> kSeedTacTable = [
  TacEntry(tac: '35487910', brand: 'Samsung', model: 'Galaxy A54'),
  TacEntry(tac: '35291911', brand: 'Samsung', model: 'Galaxy M14'),
  TacEntry(tac: '86123450', brand: 'Xiaomi', model: 'Redmi Note 12'),
  TacEntry(tac: '86774105', brand: 'Xiaomi', model: 'Redmi 13C'),
  TacEntry(tac: '35301210', brand: 'Apple', model: 'iPhone 11'),
  TacEntry(tac: '35692711', brand: 'Apple', model: 'iPhone 12'),
  TacEntry(tac: '86891104', brand: 'Vivo', model: 'T2x'),
  TacEntry(tac: '86045604', brand: 'Oppo', model: 'A78'),
  TacEntry(tac: '35847411', brand: 'OnePlus', model: 'Nord CE 3'),
  TacEntry(tac: '86622105', brand: 'Realme', model: 'Narzo 60'),
];

class SeedTacRegistry implements TacRegistry {
  SeedTacRegistry([List<TacEntry> table = kSeedTacTable])
    : _byTac = {for (final e in table) e.tac: e};

  final Map<String, TacEntry> _byTac;

  @override
  TacEntry? lookup(String? tacOrImei) {
    // Takes a full IMEI or a bare TAC: the caller has whatever the scanner
    // gave it, and making it slice the string first is how a lookup gets done
    // against fifteen digits and silently finds nothing.
    final key = tacKey(tacOrImei);
    return key == null ? null : _byTac[key];
  }

  @override
  Future<TacAnswer> find(String? tacOrImei) async =>
      TacAnswer(lookup(tacOrImei));
}
