/// THE PHONE MODELS A PRODUCT FITS ("T12, T67")
///
/// A case, a screen guard or a battery fits certain phones. The shop types
/// their model names once on the product, and the product then turns up
/// when anyone searches for that model — at the counter, with the
/// customer's phone in hand.
///
/// **Typed as a list, one space apart.** Owner: "auto comma after entering
/// like t12, t67, when click space". A space (or a comma) after a model
/// becomes ", ", so the next one starts at once; a second space, or a space
/// with nothing before it, adds nothing. Deleting back over ", " takes the
/// comma with it, so the box never fights the person. A model name that has
/// a space inside it ("Note 12") is therefore typed without it ("Note12");
/// search still finds it with "note 12", since each word is looked for.
///
/// **Only a comma separates what is stored.** The glass brought in from the
/// old app has its models as one text ("SAM A20/A30/A40S A31/A32 4G"), and
/// the owner wants it kept as one model (30 December 2026). So the space
/// makes its comma while typing, and nothing is cut at a space afterwards:
/// not on opening a record, and not on saving an edit.
library;

import '../assistant/talk/said.dart' show lettersApart;

/// The models in [text]: split at commas only, trimmed, a line break or
/// several spaces inside one made a single space, no empty ones, no repeats
/// (case ignored), in the order typed.
List<String> parseModelList(String text) {
  final seen = <String>{};
  return [
    for (final part
        in text.split(',').map((p) => p.trim().replaceAll(RegExp(r'\s+'), ' ')))
      if (part.isNotEmpty && seen.add(part.toLowerCase())) part,
  ];
}

/// The models as the box shows them: "T12, T67".
String modelListText(Iterable<String> models) => models.join(', ');

/// What the box holds after an edit: [before] was its text, [after] what the
/// keyboard made of it, [cursor] where the cursor is in [after]. Returns the
/// text to show and where the cursor goes.
///
/// - A space or comma typed after a model: ", " in its place.
/// - A space or comma typed at the start, or right after ", ": dropped.
/// - Deleting the space of a ", " at the end: the comma goes too.
/// - Anything pasted (or a keyboard suggestion of several letters at once):
///   what was put in is tidied to "A, B, C", a separator kept at its end if
///   it ended with one. The rest of the box stays as it was.
({String text, int cursor}) typeModelList(
  String before,
  String after,
  int cursor,
) {
  if (after.length < before.length) {
    // Back over the space of a trailing ", ": the comma goes with it.
    if (before.endsWith(', ') &&
        after == before.substring(0, before.length - 1)) {
      final text = after.substring(0, after.length - 1);
      return (text: text, cursor: text.length);
    }
    return (text: after, cursor: cursor);
  }
  final added = after.length - before.length;
  final start = cursor - added;
  final typedOne =
      added == 1 &&
      start >= 0 &&
      after.substring(0, start) == before.substring(0, start) &&
      after.substring(cursor) == before.substring(start);
  if (typedOne) {
    final ch = after[start];
    if (ch != ' ' && ch != ',') return (text: after, cursor: cursor);
    final head = before.substring(0, start).trimRight();
    final tail = before.substring(start).trimLeft();
    if (head.isEmpty || head.endsWith(',')) {
      // Nothing to separate yet: the keypress adds nothing.
      final text = before.substring(0, start) + before.substring(start);
      return (text: text, cursor: start);
    }
    final tailStart = tail.startsWith(',')
        ? tail.substring(1).trimLeft()
        : tail;
    final text = '$head, $tailStart';
    return (text: text, cursor: head.length + 2);
  }
  if (added > 1) {
    // What was put in is between the parts both texts share.
    var from = 0;
    while (from < before.length && before[from] == after[from]) {
      from++;
    }
    var same = 0;
    while (same < before.length - from &&
        before[before.length - 1 - same] == after[after.length - 1 - same]) {
      same++;
    }
    final put = after.substring(from, after.length - same);
    final models = [
      for (final m in put.split(RegExp(r'[,\s]+')))
        if (m.isNotEmpty) m,
    ];
    var head = after.substring(0, from);
    var tail = after.substring(after.length - same);
    if (models.isEmpty) return (text: before, cursor: from);
    if (RegExp(r'^[,\s]').hasMatch(put)) {
      head = head.trimRight();
      if (head.isNotEmpty) head = head.endsWith(',') ? '$head ' : '$head, ';
    }
    var middle = modelListText(models);
    if (RegExp(r'[,\s]$').hasMatch(put)) {
      middle = '$middle, ';
      tail = tail.replaceFirst(RegExp(r'^[,\s]+'), '');
    }
    return (text: '$head$middle$tail', cursor: head.length + middle.length);
  }
  return (text: after, cursor: cursor);
}

/// THE SHORT NAMES A GLASS LIST IS WRITTEN IN (owner, 30 December 2026)
///
/// "RLME 5/RM NOTE 8/SAM A12/1+7T": the makers' own short names. Read as the
/// full name in a search and on a row; the stored list stays as written.
const Map<String, String> kMakeNames = {
  'iphone': 'iPhone', 'ipad': 'iPad', //
  'sam': 'Samsung', 'samsung': 'Samsung',
  'rm': 'Redmi', 'rmi': 'Redmi', 'redmi': 'Redmi',
  'mi': 'Mi', 'xmi': 'Xiaomi', 'xm': 'Xiaomi', 'xiaomi': 'Xiaomi',
  'poco': 'Poco', 'black': 'Black',
  'rlm': 'Realme', 'rlme': 'Realme', 'realme': 'Realme',
  'vo': 'Vivo', 'vi': 'Vivo', 'vivo': 'Vivo', 'iqoo': 'iQOO',
  'op': 'Oppo', 'oppo': 'Oppo', 'oneplus': 'OnePlus',
  'inf': 'Infinix', 'infi': 'Infinix', 'infinix': 'Infinix',
  'tec': 'Tecno', 'tecno': 'Tecno', 'itel': 'Itel', 'lg': 'LG',
  'hw': 'Huawei', 'huawei': 'Huawei', 'hon': 'Honor', 'honor': 'Honor',
  'mt': 'Moto', 'mo': 'Moto', 'moto': 'Moto',
};

/// The families a list goes on in: "NOTE 9 PRO/10/10T" are all Notes. With
/// the make where only one maker has it; else the one named before it.
const Map<String, String> _families = {
  'note': '', 'neo': '', 'gt': '', //
  'reno': 'Oppo', 'narzo': 'Realme', 'nord': 'OnePlus', 'ace': 'OnePlus',
  'spark': 'Tecno', 'camon': 'Tecno', 'pop': 'Tecno', 'hot': 'Infinix',
  'nova': 'Huawei',
};

final _onePlus = RegExp(r'(?<![A-Za-z0-9])1\s?\+\s*');

/// What was typed, with short and split names said in full: "rlm 5" is
/// "realme 5", "1+ 7t" is "oneplus 7t".
///
/// Easier to search (owner, 30 December 2026): "samsug" and "node 5" are read
/// as Samsung and Note 5, and "13pro", "13 pro", "a 12" and "a12" are the
/// same.
String fullMakeNames(String? query) => _spaced(query ?? '')
    .replaceAllMapped(
      RegExp(r'(?<![a-z0-9])([a-z]) (\d{1,3}[a-z]?)(?![a-z0-9])'),
      (m) => '${m[1]}${m[2]}',
    )
    .replaceAll(_onePlus, 'oneplus ')
    .replaceAll(RegExp(r'\bone plus\b'), 'oneplus')
    .replaceAll(RegExp(r'\bred mi\b'), 'redmi')
    .replaceAll(RegExp(r'\bi phone\b'), 'iphone')
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .map((w) => kMakeNames[w]?.toLowerCase() ?? _spelt(w))
    .join(' ');

/// Small letters, with a family and its number, and a number and its "pro",
/// as two words however they were written.
String _spaced(String text) => text
    .toLowerCase()
    .replaceAllMapped(
      RegExp(r'\b(note|neo|reno|narzo|nord|spark|camon|hot)(\d)'),
      (m) => '${m[1]} ${m[2]}',
    )
    .replaceAllMapped(
      RegExp(r'(\d[a-z]?)(promax|pro|plus|mini)\b'),
      (m) => '${m[1]} ${m[2]}',
    )
    .replaceAll(RegExp(r'\bpromax\b'), 'pro max');

final List<String> _names = {
  for (final name in kMakeNames.values) name.toLowerCase(),
  ..._families.keys,
}.where((n) => n.length > 3 && n != 'black').toList();

/// A maker or family a letter or two out ("samsug", "relme", "node"), put
/// right. The start of one ("sams") is only not finished yet.
String _spelt(String word) {
  if (word.length < 4 || !RegExp(r'^[a-z]+$').hasMatch(word)) return word;
  if (_names.any((n) => n.startsWith(word))) return word;
  final most = word.length > 5 ? 2 : 1;
  for (var apart = 1; apart <= most; apart++) {
    for (final n in _names) {
      if (n[0] == word[0] && lettersApart(word, n) == apart) return n;
    }
  }
  return word;
}

/// [models] one phone at a time, each with its full make: "RLME 5/5i" is
/// "Realme 5" and "Realme 5i". Only a reading of the shop's words, for
/// searching and showing.
List<String> phonesIn(List<String> models) =>
    _read[models] ??= _phonesIn(models);

/// Read once for each product, not again at every letter typed.
final _read = Expando<List<String>>();

List<String> _phonesIn(List<String> models) {
  final phones = <String>[];
  var make = '', family = '';
  // A stroke inside brackets does not part two phones: "13C(4G/5G)" is one.
  final pieces = models
      .join('/')
      .replaceAll(_onePlus, ' OnePlus ')
      .split(RegExp(r'/(?![^()]*\))'));
  for (final piece in pieces) {
    final parts = piece
        .split(RegExp(r'[\s:]+'))
        .where((w) => w.isNotEmpty && w != '-' && w != '.')
        .toList();
    var own = <String>[];
    var named = false;
    void close({required bool last}) {
      final words = own;
      own = [];
      // "T28 FOR" before the first make is the glass's own number.
      if (words.isEmpty || (!last && make.isEmpty)) return;
      final goesOn =
          !named && family.isNotEmpty && RegExp(r'^\d').hasMatch(words.first);
      if (!goesOn && !named) family = '';
      phones.add(
        [
          if (make.isNotEmpty) make,
          if (family.isNotEmpty) family,
          ...words,
        ].join(' '),
      );
    }

    for (final word in parts) {
      final bare = word.toLowerCase();
      // "NOTE8" is the family and its number.
      final joined = RegExp(r'^(note|neo|reno|narzo|hot|spark|camon)(\d.*)$')
          .firstMatch(bare);
      final fam = joined?.group(1) ?? bare;
      if (kMakeNames[bare] case final name?) {
        close(last: false);
        make = name;
        family = '';
        named = true;
      } else if (_families[fam] case final its?) {
        // "GT NEO 2", "ACE" after "NORD": one name of two words.
        if (own.isNotEmpty) close(last: false);
        final before = named && family.isNotEmpty ? '$family ' : '';
        if (its.isNotEmpty) make = its;
        family =
            '$before${joined == null ? word : word.substring(0, fam.length)}';
        named = true;
        if (joined != null) own.add(word.substring(fam.length));
      } else {
        // "iPhone 14 13 pro Max", "A40S A31": two phones with no stroke
        // between them.
        if (own.isNotEmpty &&
            (make == 'iPhone' && RegExp(r'^\d{1,2}$').hasMatch(word) ||
                _letterModel.hasMatch(own.first) &&
                    _letterModel.hasMatch(word))) {
          close(last: false);
          named = false;
        }
        own.add(word);
      }
    }
    close(last: true);
  }
  return phones;
}

/// [phones] with a make said only where it changes, to leave room on a card:
/// "Redmi 8 · 8A · NOTE 8 · Samsung A05".
List<String> makesOnce(Iterable<String> phones) {
  final said = <String>[];
  var make = '';
  for (final phone in phones) {
    final first = phone.split(' ').first;
    final same = first == make && phone.length > first.length;
    said.add(same ? phone.substring(first.length + 1) : phone);
    make = kMakeNames.containsValue(first) ? first : '';
  }
  return said;
}

/// WHY A PRODUCT WAS FOUND (owner, 30 December 2026)
///
/// Searching "13" found eighteen glasses and said of none of them which
/// phone it fits. These are the phones in [models] that [query] found:
/// "iPhone 13", "iPhone 13 pro". A model that IS the word comes before one
/// that starts with it; one that only holds it ("A13") is said when there is
/// no better.
///
/// Words found in [shown] (the name and category already in the row) explain
/// themselves. Empty when nothing needs saying.
List<String> modelsFound(
  List<String> models,
  String? query, {
  Iterable<String> shown = const [],
}) => _found(models, query, shown).phones;

/// How well a search fits: 0 the very phone, 1 its start, 2 only somewhere in
/// it, 3 not by a phone it fits.
int modelRank(
  List<String> models,
  String? query, {
  Iterable<String> shown = const [],
}) => _found(models, query, shown).rank;

({List<String> phones, int rank}) _found(
  List<String> models,
  String? query,
  Iterable<String> shown,
) {
  const none = (phones: <String>[], rank: 3);
  if (models.isEmpty) return none;
  final row = shown.join(' ').toLowerCase();
  final whole = row.split(RegExp(r'[\s()\-/,.]+'));
  // A number has to stand by itself: the 5 of "realme 5" is not in "T5".
  bool inRow(String w) =>
      RegExp(r'\d').hasMatch(w) ? whole.contains(w) : row.contains(w);
  final words = fullMakeNames(query).split(' ')
    ..removeWhere((w) => w.isEmpty || inRow(w));
  if (words.isEmpty) return none;
  final best = <List<String>>[[], [], []];
  final said = <String>{};
  for (final phone in phonesIn(models)) {
    final text = _spaced(phone);
    // "5" is not the 5 of "5G".
    final its = text
        .split(RegExp(r'[\s()\-/,.]+'))
        .where((x) => !_network.hasMatch(x) || words.contains(x))
        .toList();
    var rank = 0;
    for (final w in words) {
      final r = its.contains(w)
          ? 0
          : its.any((x) => x.startsWith(w))
          ? 1
          : its.any((x) => x.contains(w))
          ? 2
          : 3;
      if (r > rank) rank = r;
    }
    if (rank < 3 && said.add(text)) best[rank].add(phone);
  }
  final rank = best.indexWhere((b) => b.isNotEmpty);
  if (rank < 0) return none;
  return (phones: rank == 2 ? best[2] : [...best[0], ...best[1]], rank: rank);
}

final _network = RegExp(r'^[2-5]g$');
final _letterModel = RegExp(r'^[A-Z]\d{1,3}[A-Za-z]{0,2}(\(|$)');
