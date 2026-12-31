/// FILLING A FORM BY TALKING
///
/// The engine behind it, the same for every form: it keeps what is known,
/// asks one thing at a time, asks before putting in anything it is not sure
/// of, and lets anything be changed by saying so ("change the IMEI",
/// "colour blue, not black"). It holds no wording: a turn says WHAT to say,
/// and the page says it in the shop's language, on screen and aloud.
///
/// What a form needs, and how its words are read, is a [TalkForm].
library;

import 'heard.dart';
import 'said.dart';

/// One thing a form asks for.
class TalkField {
  const TalkField(
    this.key, {
    this.words = const [],
    this.canSkip = false,
    this.ask = true,
    this.choices = const [],
    this.photo = false,
    this.sign = false,
  });

  /// The form's own field name.
  final String key;

  /// What people call it, for "change the …". Spelling mistakes in these are
  /// understood ("imie", "modal"): nothing is put in by them, only asked.
  final List<String> words;

  final bool canSkip;

  /// False: taken when said, and never asked for.
  final bool ask;

  /// Shown as buttons under the question.
  final List<String> choices;

  /// Filled with the camera, not with words: the page shows its camera
  /// button and hands the addresses to [FormTalk.photos].
  final bool photo;

  /// Filled by signing: the page shows what is signed and the box for it.
  final bool sign;
}

/// Several photos in one answer, a place each (empty where none was taken).
String joinPhotos(Iterable<String> photos) => photos.join('\n');
List<String> splitPhotos(String? value) =>
    (value ?? '').isEmpty ? const [] : value!.split('\n');

/// What the assistant does with the next sentence.
enum Say {
  /// Asks for [TalkTurn.field].
  ask,

  /// "Did you mean …?" about [TalkTurn.doubt]. Yes puts it in.
  didYouMean,

  /// "Is this Ramesh, 98765 43210?" about [TalkTurn.person].
  sameCustomer,

  /// "This phone was here before: 4GB, 64GB, black?" ([TalkTurn.phone]).
  samePhone,

  /// Not understood as an answer to [TalkTurn.field]: asked again.
  notClear,

  /// The answer cannot be right ([TalkTurn.problem]): asked again.
  problem,

  /// All there: open the form to check, photograph, sign and save.
  ready,
}

/// Somebody the shop knows.
class KnownPerson {
  const KnownPerson({
    required this.id,
    required this.name,
    required this.phone,
    this.address = '',
    this.idNumber = '',
    this.idPhotos = const [],
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String idNumber;

  /// Their ID card, front and back, from their record.
  final List<String> idPhotos;
}

/// The very phone, known from an earlier purchase or repair.
class KnownPhone {
  const KnownPhone({required this.facts, this.repaired = false});

  /// What it would fill in, by field name.
  final Map<String, String> facts;

  /// Known from a repair, not from a purchase.
  final bool repaired;
}

class TalkTurn {
  const TalkTurn(
    this.say, {
    this.field = '',
    this.took = const [],
    this.changed = const {},
    this.doubt,
    this.person,
    this.phone,
    this.problem = '',
    this.suggestion,
    this.choices = const [],
    this.canSkip = false,
  });

  final Say say;
  final String field;

  /// What was put in just now, in the order it was said: "Got it: …".
  final List<Heard> took;

  /// Of those, the ones that replaced something, with what stood there.
  final Map<String, String> changed;

  final Heard? doubt;
  final KnownPerson? person;
  final KnownPhone? phone;
  final String problem;

  /// An amount to offer ("₹9,200 is what this model sold for").
  final num? suggestion;

  final List<String> choices;
  final bool canSkip;
}

/// One form, as the engine needs it.
abstract class TalkForm {
  /// A saved record being changed: nothing is asked for by itself.
  bool get changesOnly => false;

  /// Its fields in the order they are asked, given what is known: an
  /// iPhone's serial number is asked, an Android's is not.
  List<TalkField> fields(Map<String, String> have);

  /// Everything a sentence says.
  List<Heard> read(String text, Map<String, String> have);

  /// A sentence as the answer to one question.
  Heard? answer(String field, String text, Map<String, String> have);

  /// Why [value] cannot stand in [field], or empty.
  String problem(String field, String value, Map<String, String> have) => '';

  /// Why [value] is asked about before it goes in, though it could stand.
  Doubt? unsure(String field, String value, Map<String, String> have) => null;

  num? suggestion(String field, Map<String, String> have) => null;

  /// Who has this number, when [field] is one that names a person.
  KnownPerson? person(String field, String value) => null;

  /// The phone this value names, when it was in the shop before.
  KnownPhone? phone(String field, String value, Map<String, String> have) =>
      null;

  /// What a confirmed person fills in.
  Map<String, String> fromPerson(KnownPerson person) => const {};

  /// Fields that no longer hold once [field] changes.
  Set<String> goesWith(String field) => const {};

  /// The form's draft, ready to open.
  Map<String, Object?> draft(Map<String, String> have);
}

class FormTalk {
  FormTalk(this.form, {Map<String, String> have = const {}})
    : _have = {...have};

  final TalkForm form;
  final Map<String, String> _have;
  final Set<String> _skipped = {};

  /// What was known before each answer, the newest last, for [undo].
  final List<Map<String, String>> _before = [];

  /// Heard but not sure: asked about one by one, before anything else.
  final List<Heard> _doubts = [];
  KnownPerson? _person;
  KnownPhone? _phone;
  final Set<String> _notThem = {};

  /// Asked for out of turn, by "change the …".
  String? _changing;
  TalkTurn? _last;

  Map<String, String> get have => Map.unmodifiable(_have);
  Map<String, Object?> get draft => form.draft(have);

  /// The first question.
  TalkTurn start() => _next();

  /// Takes the last answer back and asks again.
  TalkTurn undo() {
    if (_before.isNotEmpty) {
      _have
        ..clear()
        ..addAll(_before.removeLast());
    }
    _doubts.clear();
    _person = null;
    _phone = null;
    _changing = null;
    _skipped.removeWhere((f) => (_have[f] ?? '').isEmpty);
    return _next();
  }

  /// What somebody typed, said, or tapped.
  TalkTurn hear(String text) {
    final words = plainWords(text);
    if (words.isEmpty) return _last ?? _next();
    final last = _last;

    // "Did you mean Samsung?"
    if (last?.say == Say.didYouMean && last?.doubt != null) {
      final doubt = last!.doubt!;
      final yes = _isYes(words);
      if (yes) {
        _doubts.remove(doubt);
        return _put([Heard(doubt.field, doubt.value)], checked: true);
      }
      if (_isNo(words)) {
        _doubts.remove(doubt);
        // "No, Oppo": what comes after the no is the answer.
        final rest = _afterNo(text);
        if (rest.isEmpty) return _next(only: doubt.field);
        return _heard(rest, doubt.field);
      }
      if (_isSkip(words)) {
        _doubts.remove(doubt);
        return _next();
      }
      // Neither: the right word was simply said again.
      _doubts.remove(doubt);
      final now = _heard(text, doubt.field);
      if (now.say != Say.notClear) return now;
      _doubts.insert(0, doubt);
      return _keep(last);
    }

    if (last?.say == Say.sameCustomer && last?.person != null) {
      final person = last!.person!;
      _person = null;
      if (_isYes(words)) {
        return _put([
          for (final e in form.fromPerson(person).entries)
            Heard(e.key, e.value),
        ], checked: true);
      }
      _notThem.add(person.id);
      if (_isNo(words) && _afterNo(text).isEmpty) return _next();
      return _heard(_isNo(words) ? _afterNo(text) : text, last.field);
    }

    if (last?.say == Say.samePhone && last?.phone != null) {
      final phone = last!.phone!;
      _phone = null;
      if (_isYes(words)) {
        return _put([
          for (final e in phone.facts.entries) Heard(e.key, e.value),
        ], checked: true);
      }
      final rest = _isNo(words) ? _afterNo(text) : text;
      return rest.isEmpty ? _next() : _heard(rest, '');
    }

    final asked = _askedNow;
    if (asked.isNotEmpty && _isSkip(words)) {
      final f = _field(asked);
      if (f != null &&
          !f.canSkip &&
          (_changing == null || (_have[f.key] ?? '').isEmpty)) {
        return _keep(_question(f, say: Say.notClear));
      }
      _changing = null;
      _skipped.add(asked);
      return _next();
    }
    return _change(text, words) ?? _heard(text, asked);
  }

  /// Photos taken for [field]: the next question.
  TalkTurn photos(String field, List<String> taken) =>
      _put([Heard(field, joinPhotos(taken))], checked: true);

  /// [field] once more, though nobody said so: the form would not save
  /// without it.
  TalkTurn askFor(String field) {
    _skipped.remove(field);
    _changing = field;
    return _next(only: field);
  }

  /// "Is this Ramesh?", for somebody found by name.
  TalkTurn propose(KnownPerson person) {
    _person = person;
    return _next();
  }

  /// Facts put in by a tap: a signature, a tick.
  TalkTurn put(Map<String, String> facts) => _put([
    for (final e in facts.entries) Heard(e.key, e.value),
  ], checked: true);

  String get _askedNow => switch (_last?.say) {
    Say.ask || Say.notClear || Say.problem => _last!.field,
    _ => '',
  };

  // "Change the IMEI", "I want to change colour to blue" --------------------

  static const _changeWords = {
    'change', 'edit', 'correct', 'update', 'modify', 'replace', 'fix', //
    'chnage', 'chage', 'chang', 'cange', 'mathu', 'maathu', 'மாத்து', 'மாற்று',
    'बदलो', 'badlo', 'बदल',
  };

  static const _between = {
    'the', 'a', 'to', 'want', 'i', 'please', 'my', 'its', 'his', 'her', //
    'is', 'as', 'of', 'into', 'it', 'pannu', 'pannanum', 'can', 'you', 'need',
    'number', ',', 'no', 'wrong', 'yes',
  };

  TalkTurn? _change(String text, List<String> words) {
    final at = words.indexWhere(
      (w) =>
          _changeWords.contains(w) ||
          w.length > 4 && lettersApart(w, 'change') == 1,
    );
    // "display changed" is a fault, not a wish.
    if (at < 0 || words[at] == 'changed') return null;
    final rest = [
      for (final (i, w) in words.indexed)
        if (i != at) w,
    ];
    final found = _named(rest);
    if (found == null) {
      // "change it to 4gb": the value says which.
      final facts = form.read(rest.join(' '), have);
      return facts.isEmpty ? null : _put(facts);
    }
    final (field, used) = found;
    final value = [
      for (final (i, w) in rest.indexed)
        if (!used.contains(i)) w,
    ].join(' ').trim();
    final meant = value
        .split(' ')
        .where((w) => w.isNotEmpty && !_between.contains(w))
        .join(' ');
    _changing = field.key;
    _skipped.remove(field.key);
    if (meant.isEmpty) return _next(only: field.key);
    final heard = form.answer(field.key, meant, have);
    if (heard == null) return _next(only: field.key);
    // It was asked for by name: an amount is plainly for this box.
    return _put([
      heard.doubt == Doubt.amount ? Heard(heard.field, heard.value) : heard,
    ]);
  }

  /// The field [words] name, spelt right or nearly, the longest name first
  /// ("selling price" before "price").
  (TalkField, Set<int>)? _named(List<String> words) {
    (TalkField, Set<int>)? best;
    var most = 0;
    for (final near in [false, true]) {
      for (final f in form.fields(have)) {
        for (final name in f.words) {
          final parts = name.split(' ');
          if (parts.length < most || (best != null && parts.length == most)) {
            continue;
          }
          for (var i = 0; i + parts.length <= words.length; i++) {
            final same = [
              for (final (k, p) in parts.indexed)
                words[i + k] == p || near && _nearly(words[i + k], p),
            ].every((x) => x);
            if (!same) continue;
            best = (f, {for (var k = 0; k < parts.length; k++) i + k});
            most = parts.length;
            break;
          }
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  /// One letter out, or two changed places ("imie").
  static bool _nearly(String said, String word) {
    if (said.length < 3 || word.length < 4) return false;
    if (lettersApart(said, word) <= (word.length >= 7 ? 2 : 1)) return true;
    if (said.length != word.length) return false;
    final a = said.split('')..sort();
    final b = word.split('')..sort();
    return a.join() == b.join();
  }

  // What was heard ------------------------------------------------------------

  TalkTurn _heard(String text, String asked) {
    final facts = form.read(text, have);
    if (asked.isNotEmpty) {
      // Its own answer first: "8" is the RAM when the RAM was asked for.
      final own =
          facts.where((h) => h.field == asked && h.doubt == null).firstOrNull ??
          form.answer(asked, text, have);
      // A sentence that says other things and not this ("wait, colour is
      // black") is no wrong answer: those go in and it is asked again.
      if (own != null) {
        // The same number read twice: once as the answer, once as a price.
        facts.removeWhere(
          (h) =>
              h.field == own.field ||
              h.said.isNotEmpty && h.said == own.said ||
              h.value == own.value && h.doubt != null,
        );
        // A free answer (a name, a note) is not searched for other things
        // unless it is plainly a sentence.
        if (_free.contains(asked) && plainWords(text).length <= 4) {
          facts.clear();
        }
        facts.insert(0, own);
      }
    }
    if (facts.isEmpty) {
      final f = _field(asked);
      return f == null ? _next() : _keep(_question(f, say: Say.notClear));
    }
    return _put(facts);
  }

  static const _free = {
    'sellerName',
    'sellerAddress',
    'notes',
    'payNote',
    'customerName',
    'name', //
  };

  TalkTurn _put(List<Heard> facts, {bool checked = false}) {
    final took = <Heard>[];
    final changed = <String, String>{};
    final before = {..._have};
    (String, String)? wrong;
    for (final h in facts) {
      if (h.doubt != null && !checked) {
        _doubts
          ..removeWhere((d) => d.field == h.field)
          ..add(h);
        continue;
      }
      final why = form.problem(h.field, h.value, have);
      if (why.isNotEmpty) {
        // The rest of the sentence still goes in.
        wrong ??= (h.field, why);
        continue;
      }
      final was = _have[h.field] ?? '';
      if (was == h.value) {
        if (_changing == h.field) _changing = null;
        continue;
      }
      final unsure = checked ? null : form.unsure(h.field, h.value, have);
      if (unsure != null) {
        _doubts
          ..removeWhere((d) => d.field == h.field)
          ..add(Heard(h.field, h.value, doubt: unsure, said: h.value));
        continue;
      }
      if (was.isNotEmpty) {
        changed[h.field] = was;
        for (final k in form.goesWith(h.field)) {
          if (!facts.any((x) => x.field == k)) _have.remove(k);
        }
      }
      _have[h.field] = h.value;
      _skipped.remove(h.field);
      _doubts.removeWhere((d) => d.field == h.field);
      if (_changing == h.field) _changing = null;
      took.add(h);
      if (!checked) _phone = form.phone(h.field, h.value, have) ?? _phone;
      final who = form.person(h.field, h.value);
      if (who != null && !_notThem.contains(who.id) && !checked) _person = who;
    }
    if (took.isNotEmpty) _before.add(before);
    if (wrong case (final field, final why)) {
      return _keep(
        TalkTurn(
          Say.problem,
          field: field,
          problem: why,
          took: took,
          changed: changed,
          choices: _field(field)?.choices ?? const [],
          canSkip: _field(field)?.canSkip ?? false,
        ),
      );
    }
    return _next(took: took, changed: changed);
  }

  // What to say next -----------------------------------------------------------

  TalkTurn _next({
    List<Heard> took = const [],
    Map<String, String> changed = const {},
    String? only,
  }) {
    if (only == null && _doubts.isNotEmpty) {
      final d = _doubts.first;
      return _keep(
        TalkTurn(
          Say.didYouMean,
          field: d.field,
          doubt: d,
          took: took,
          changed: changed,
        ),
      );
    }
    final phone = _phone;
    if (only == null && phone != null) {
      return _keep(
        TalkTurn(
          Say.samePhone,
          field: 'imei',
          phone: phone,
          took: took,
          changed: changed,
        ),
      );
    }
    final person = _person;
    if (only == null && person != null) {
      return _keep(
        TalkTurn(
          Say.sameCustomer,
          field: took.lastOrNull?.field ?? '',
          person: person,
          took: took,
          changed: changed,
        ),
      );
    }
    final wanted = only ?? _changing;
    final fields = form.fields(have);
    final next = wanted != null
        ? fields.where((f) => f.key == wanted).firstOrNull
        : fields
              .where(
                (f) =>
                    !form.changesOnly &&
                    f.ask &&
                    !_skipped.contains(f.key) &&
                    (_have[f.key] ?? '').isEmpty,
              )
              .firstOrNull;
    if (next == null) {
      return _keep(TalkTurn(Say.ready, took: took, changed: changed));
    }
    return _keep(_question(next, took: took, changed: changed));
  }

  TalkTurn _question(
    TalkField f, {
    Say say = Say.ask,
    List<Heard> took = const [],
    Map<String, String> changed = const {},
  }) => TalkTurn(
    say,
    field: f.key,
    took: took,
    changed: changed,
    suggestion: form.suggestion(f.key, have),
    choices: f.choices,
    // A must-have not filled yet cannot be left, asked for by name or not.
    canSkip: f.canSkip || _changing == f.key && (_have[f.key] ?? '').isNotEmpty,
  );

  TalkTurn _keep(TalkTurn turn) => _last = turn;

  TalkField? _field(String key) =>
      form.fields(have).where((f) => f.key == key).firstOrNull;

  // Yes, no, skip ---------------------------------------------------------------

  static bool _isYes(List<String> w) => w.first == 'yes';
  static bool _isNo(List<String> w) => w.first == 'no' || w.first == 'not';
  static bool _isSkip(List<String> w) =>
      w.first == 'skip' ||
      w.length <= 4 && w.contains('skip') ||
      w.join(' ') == 'dont know' ||
      w.join(' ') == 'not now' ||
      w.join(' ') == 'leave it';

  static String _afterNo(String text) => text
      .trim()
      .replaceFirst(RegExp(r'^\S+[\s,.]*'), '')
      .replaceFirst(
        RegExp(
          r"^(?:it'?s|it is|its|make it|i mean|i said)\s+",
          caseSensitive: false,
        ),
        '',
      )
      .trim();
}
