/// A PHONE, READ OUT OF A PLAIN SENTENCE
///
/// "samsung galaxy a12 is coming in 8gb 12rom and warranty": brand, model,
/// RAM, storage, colour, IMEI, faults, money and who is selling, in any order.
/// Only rules, and the shop's own lists; nothing leaves the phone.
library;

import '../../inventory/phone_sizes.dart';
import '../../common/phone.dart';
import '../../inventory/imei.dart';
import '../../service/intake_condition.dart';
import '../../settings/option_set.dart';
import '../../settings/shop_settings.dart';
import 'heard.dart';
import 'said.dart';

/// Ordinary words, never taken for a misspelt brand or colour ("back" is not
/// Black, "good" is not Gold).
const Set<String> _plain = {
  'back', 'good', 'sold', 'hold', 'told', 'cold', 'read', 'rear', 'have', //
  'late', 'leave', 'very', 'only', 'real', 'really', 'apply', 'reply', 'note',
  'phone', 'mobile', 'with', 'without', 'coming', 'come', 'came', 'comes',
  'selling', 'seller', 'sell', 'sale', 'price', 'paid', 'full', 'half',
  'working', 'works', 'work', 'camera', 'screen', 'display', 'battery',
  'warranty', 'months', 'number', 'name', 'cash', 'card', 'bill', 'box',
  'charger', 'cable', 'cover', 'condition', 'change', 'changed', 'colour',
  'color', 'model', 'brand', 'want', 'need', 'please', 'customer', 'other',
  'storage', 'speaker', 'front', 'broken', 'dead', 'from', 'this', 'that',
  'bought', 'buying', 'today', 'tomorrow', 'year', 'years', 'been',
  'what', 'when', 'will', 'love', 'live', 'five', 'nine', 'give', 'gives',
  'like', 'light', 'right', 'white', 'while', 'write', 'great', 'green',
  'there', 'their', 'they', 'them', 'then', 'than', 'also', 'little',
  'same', 'some', 'more', 'most', 'make', 'made', 'take', 'taken', 'local',
};

/// Words that start or carry a model's name. "Moto" is the brand's own word.
const Map<String, String> _family = {
  'galaxy': 'Galaxy', 'iphone': 'iPhone', 'note': 'Note', 'narzo': 'Narzo', //
  'reno': 'Reno', 'nord': 'Nord', 'edge': 'Edge', 'razr': 'Razr',
  'spark': 'Spark', 'camon': 'Camon', 'hot': 'Hot', 'smart': 'Smart',
  'find': 'Find', 'fold': 'Fold', 'flip': 'Flip', 'blaze': 'Blaze',
  'pova': 'Pova', 'agni': 'Agni', 'neo': 'Neo',
};

const Map<String, String> _ending = {
  'pro': 'Pro', 'max': 'Max', 'plus': 'Plus', 'ultra': 'Ultra', //
  'lite': 'Lite', 'mini': 'Mini', 'fe': 'FE', 'prime': 'Prime',
  'power': 'Power', 'turbo': 'Turbo', 'fusion': 'Fusion', '5g': '5G',
  '4g': '4G',
  'gt': 'GT',
  'se': 'SE',
  'xs': 'XS',
  'xr': 'XR',
  'ce': 'CE',
  'air': 'Air',
  'speed': 'Speed', 'power+': 'Power+', 'play': 'Play', 'edge': 'Edge',
};

const Set<String> _notWorking = {
  'broken', 'broke', 'problem', 'issue', 'fault', 'faulty', 'gone', //
  'complaint', 'damaged', 'damage', 'fail', 'failed', 'bad', 'dead', 'no',
  'not', 'cracked', 'crack', 'odanju', 'வேலை', 'खराब', 'உடைஞ்ச', 'टूटा',
};

/// A part's name, and its line in the condition checklist (Android, iPhone).
const Map<String, (String, String)> _parts = {
  'camera': ('rear_camera', 'rear_camera'), //
  'selfie': ('front_camera', 'front_camera'),
  'speaker': ('loudspeaker', 'loudspeaker'),
  'loudspeaker': ('loudspeaker', 'loudspeaker'),
  'earpiece': ('earpiece', 'earpiece'),
  'mic': ('microphone', 'microphone'),
  'mike': ('microphone', 'microphone'),
  'microphone': ('microphone', 'microphone'),
  'fingerprint': ('fingerprint', 'face_touch_id'),
  'faceid': ('face_unlock', 'face_touch_id'),
  'wifi': ('wifi', 'wifi'),
  'bluetooth': ('bluetooth', 'bluetooth'),
  'volume': ('volume_buttons', 'volume_buttons'),
  'power': ('power_button', 'power_button'),
  'charging': ('charging_port', 'lightning_port'),
  'sim': ('sim_slot_1', 'sim_slot'),
  'torch': ('flashlight', 'flashlight'),
  'flashlight': ('flashlight', 'flashlight'),
  'network': ('mobile_data', 'mobile_data'),
};

/// Where a condition answer goes: `check.<line>` = `false` or `true`.
const String kCheckField = 'check.';

/// Money spent on the phone: `cost.<what for>` = the amount.
const String kCostField = 'cost.';

/// `yes` or `no`: the phone goes to Repairs once it is bought.
const String kSendToRepair = 'sendToBench';

/// The seller paid in full: worked out against the price, not a number.
const String kFull = 'full';

class PhoneReader {
  PhoneReader(this.lists);

  final ShopSettings lists;

  /// Everything [text] says. [have] is what the form holds already, so "128"
  /// after the RAM is the storage and a fault goes on the right checklist.
  List<Heard> read(String text, {Map<String, String> have = const {}}) =>
      _Reading(lists, plainWords(text), text, have).all();

  /// [text] as the answer to the question for [field]. Null when it does not
  /// read as one.
  Heard? answer(
    String field,
    String text, {
    Map<String, String> have = const {},
  }) => _Reading(lists, plainWords(text), text, have).only(field);
}

class _Reading {
  _Reading(this.lists, this.w, this.raw, this.have)
    : used = List.filled(w.length, false);

  final ShopSettings lists;
  final List<String> w;
  final String raw;
  final Map<String, String> have;

  /// Words already read as something, so none is read twice.
  final List<bool> used;
  final List<Heard> out = [];

  /// Sizes no phone has, and nothing near them either: put in as said, for
  /// the form's check to refuse with the real ones.
  final List<(String, String)> wrongSize = [];

  String at(int i) => i >= 0 && i < w.length ? w[i] : '';
  void take(int from, [int count = 1]) {
    for (var i = from; i < from + count && i < w.length; i++) {
      used[i] = true;
    }
  }

  void add(String field, String value, {Doubt? doubt, String said = ''}) {
    if (value.isEmpty || out.any((h) => h.field == field)) return;
    out.add(Heard(field, value, doubt: doubt, said: said));
  }

  String? got(String field) {
    for (final h in out) {
      if (h.field == field) return h.value;
    }
    final v = have[field] ?? '';
    return v.isEmpty ? null : v;
  }

  List<Heard> all() {
    _numbersOnThePhone();
    _supplier();
    _names();
    _toRepair();
    _costs();
    _sizes();
    for (final (field, value) in wrongSize) {
      add(field, value);
    }
    _model();
    _condition();
    _warranty();
    _colour();
    _accessories();
    _payWay();
    _money();
    return out;
  }

  // IMEI, mobile number --------------------------------------------------

  void _numbersOnThePhone() {
    for (var i = 0; i < w.length; i++) {
      // 98765 43210, or 35 487910 452368 1: read as far as it goes on.
      final joined = StringBuffer();
      for (var j = i; j < w.length && RegExp(r'^\d+$').hasMatch(w[j]); j++) {
        joined.write(w[j]);
        final n = '$joined';
        if (n.length > 16) break;
        final more = RegExp(r'^\d{1,14}$').hasMatch(at(j + 1));
        if (n.length >= 14 && !(more && n.length + at(j + 1).length <= 15)) {
          // "350000000000003 98…": sixteen digits only when said as one.
          _imei(n);
          take(i, j - i + 1);
          i = j;
          break;
        }
        // Ten digits, or twelve with 91: never two amounts side by side,
        // which would be 4 or 5 digits and not start a run of ten.
        if (isDiallablePhone(n) && (w[i].length >= 5 || n.length > 10)) {
          if (more && n.length + at(j + 1).length <= 15 && _imeiSaid(i)) {
            continue;
          }
          final field = got('sellerPhone') != null && have.isEmpty
              ? 'sellerAltPhone'
              : 'sellerPhone';
          add(field, normalizePhone(n));
          take(i, j - i + 1);
          i = j;
          break;
        }
      }
    }
  }

  bool _imeiSaid(int i) => at(i - 1) == 'imei' || at(i - 2) == 'imei';

  void _imei(String n) {
    final field = out.any((h) => h.field == 'imei') ? 'imei2' : 'imei';
    add(field, n);
  }

  // Who ------------------------------------------------------------------

  static const _nameStops = {
    'phone', 'number', 'mobile', 'is', 'and', 'with', 'selling', 'from', //
    'has', 'his', 'her', 'the', 'price', 'paid', 'for', 'he', 'she', 'coming',
    'cash', 'upi', 'card', 'will', 'wants', 'gives', ',', 'to', 'at', 'came',
    'no', 'imei', 'colour', 'model', 'a', 'an', 'in', 'my', 'me',
  };

  void _names() {
    for (var i = 0; i < w.length; i++) {
      final starts = switch (w[i]) {
        'name' => true,
        'seller' ||
        'customer' => !{'number', 'phone', 'mobile'}.contains(at(i + 1)),
        'from' || 'mr' || 'mrs' => true,
        _ => false,
      };
      if (!starts) continue;
      var j = i + 1;
      while ({
        'is',
        'name',
        'to',
        ':',
        'mr',
        'mrs',
        'customer',
        'seller',
      }.contains(at(j))) {
        j++;
      }
      final words = <String>[];
      final from = j;
      while (j < w.length &&
          words.length < 4 &&
          !_nameStops.contains(w[j]) &&
          !RegExp(r'\d').hasMatch(w[j]) &&
          _brandCalled(w[j]) == null) {
        words.add(w[j++]);
      }
      if (words.isEmpty) continue;
      add('sellerName', _asName(words.join(' ')));
      take(from, words.length);
      return;
    }
  }

  /// "supplier Kumar Mobiles", or "from" one of the shop's suppliers.
  void _supplier() {
    final known = lists.list(OptionKind.suppliers).values;
    for (var i = 0; i < w.length; i++) {
      final named = w[i] == 'supplier';
      if (!named && w[i] != 'from') continue;
      var j = i + 1;
      while ({'is', 'name', 'to'}.contains(at(j))) {
        j++;
      }
      for (final s in known) {
        final parts = s.toLowerCase().split(RegExp(r'\s+'));
        final said = [for (var k = 0; k < parts.length; k++) at(j + k)];
        if (said.join(' ') == s.toLowerCase()) {
          take(i, j - i + parts.length);
          return add('supplier', s);
        }
        final near = [
          for (final (k, p) in parts.indexed)
            said[k].length >= 3 && lettersApart(said[k], p) <= 1 ||
                said[k] == p,
        ].every((x) => x);
        if (named && near) {
          take(i, j - i + parts.length);
          return add(
            'supplier',
            s,
            doubt: Doubt.spelling,
            said: said.join(' '),
          );
        }
      }
      if (!named) continue;
      final words = <String>[];
      while (j < w.length &&
          words.length < 4 &&
          !_nameStops.contains(w[j]) &&
          !RegExp(r'\d').hasMatch(w[j])) {
        words.add(w[j++]);
      }
      if (words.isEmpty) continue;
      take(i, j - i);
      return add('supplier', _asName(words.join(' ')));
    }
  }

  void _toRepair() {
    final line = w.join(' ');
    if (RegExp(
      r"(?:no|not|dont|do not) (?:need |send )?(?:to |for )?(?:repair|service)",
    ).hasMatch(line)) {
      return add(kSendToRepair, 'no');
    }
    if (RegExp(
      r'send (?:it |this )?(?:to |for )?(?:the )?(?:repair|service|bench)|'
      r'(?:repair|service) send|needs? (?:a )?(?:repair|service)',
    ).hasMatch(line)) {
      add(kSendToRepair, 'yes');
    }
  }

  /// "display cost 800", "raw material cost 450", "spent 300 on battery".
  void _costs() {
    void cost(String name, int number, int from, int count) {
      add('$kCostField${_asName(name)}', w[number]);
      take(from, count);
    }

    const spent = {'spent', 'spend', 'expense'};
    const price = {'phone', 'mobile', 'the', 'it', 'its', 'total', 'buying'};
    for (var i = 0; i < w.length; i++) {
      if (used[i]) continue;
      if (spent.contains(w[i]) && _amount(i + 1) != null) {
        final on = {'on', 'for'}.contains(at(i + 2));
        final what = on ? at(i + 3) : '';
        final more = {'work', 'material', 'cost'}.contains(at(i + 4));
        if (what.isEmpty || what == ',') {
          cost('other', i + 1, i, 2);
        } else {
          cost(more ? '$what ${at(i + 4)}' : what, i + 1, i, more ? 5 : 4);
        }
        continue;
      }
      if (!{'cost', 'charge', 'charges'}.contains(w[i])) continue;
      final n = [i + 1, i + 2].where((k) => _amount(k) != null).firstOrNull;
      if (n == null || n == i + 2 && !{'is', 'of'}.contains(at(i + 1))) {
        continue;
      }
      // The words before it say what for. None, or the phone itself: its
      // price.
      final raw = at(i - 1) == 'material' && at(i - 2) == 'raw';
      final what = raw ? 'raw material' : at(i - 1);
      if (what.isEmpty ||
          price.contains(what) ||
          what == ',' ||
          what == 'and' ||
          RegExp(r'\d').hasMatch(what)) {
        continue;
      }
      cost(what, n, raw ? i - 2 : i - 1, n - (raw ? i - 2 : i - 1) + 1);
    }
  }

  // RAM and storage --------------------------------------------------------

  static final _size = RegExp(r'^(\d{1,4})(gb|tb|mb|g)?$');

  void _sizes() {
    final found = <({int n, String unit, String kind, int at, int len})>[];
    void see(int i, int len, int n, String unit, String kind) =>
        found.add((n: n, unit: unit, kind: kind, at: i, len: len));
    String kindAt(int before, int after) {
      String of(String word) => switch (word) {
        'ram' => 'ram',
        'rom' || 'storage' => 'rom',
        _ => '',
      };
      final b = of(at(after));
      return b.isNotEmpty ? b : (of(at(before)));
    }

    for (var i = 0; i < w.length; i++) {
      if (used[i]) continue;
      final word = w[i];
      // 4/64, 8+128, 8-128, with or without GB.
      final pair = RegExp(r'^(\d{1,2})(?:gb)?[/\-x](\d{2,4})(?:gb)?$')
          .firstMatch(word);
      if (pair != null) {
        see(i, 0, int.parse(pair[1]!), 'gb', 'ram');
        see(i, 1, int.parse(pair[2]!), 'gb', 'rom');
        continue;
      }
      // 12rom, 8ram, 128gbrom: no space before the word.
      final stuck = RegExp(r'^(\d{1,4})(gb|tb)?(ram|rom)$').firstMatch(word);
      if (stuck != null) {
        see(i, 1, int.parse(stuck[1]!), stuck[2] ?? 'gb', stuck[3]!);
        continue;
      }
      final m = _size.firstMatch(word);
      if (m == null) continue;
      final n = int.parse(m[1]!);
      var len = 1;
      var unit = m[2] ?? '';
      if (unit.isEmpty && {'gb', 'tb', 'mb'}.contains(at(i + 1))) {
        unit = at(i + 1);
        len = 2;
      }
      final kind = kindAt(i - 1, i + len);
      if (unit.isEmpty && kind.isEmpty) {
        // "8 + 128" and "8 128": a RAM and a storage side by side.
        final gap = at(i + 1) == '+' ? 2 : 1;
        final other = _size.firstMatch(at(i + gap));
        final next = other == null ? 0 : int.parse(other[1]!);
        if (_known(OptionKind.ram, n) &&
            next >= 32 &&
            _known(OptionKind.rom, next)) {
          see(i, gap, n, 'gb', 'ram');
          see(i + gap, 1, next, 'gb', 'rom');
          i += gap;
        }
        continue;
      }
      if (kind.isNotEmpty && at(i + len) == kind) len++;
      see(i, len, n, unit.isEmpty ? 'gb' : unit, kind);
      i += len - 1;
    }
    for (final f in found) {
      take(f.at, f.len);
    }
    for (var i = 0; i < w.length; i++) {
      if ({'ram', 'rom', 'storage', '+'}.contains(w[i]) && found.isNotEmpty) {
        take(i);
      }
    }

    // Two with no word: the small one is the RAM.
    final bare =
        [
          for (final f in found)
            if (f.kind.isEmpty) f,
        ]..sort(
          (a, b) => (a.unit == 'tb' ? a.n * 1024 : a.n).compareTo(
            b.unit == 'tb' ? b.n * 1024 : b.n,
          ),
        );
    final named = {
      for (final f in found)
        if (f.kind.isNotEmpty) f.kind,
    };
    for (final f in found) {
      if (f.kind.isNotEmpty) _setSize(f.kind, f.n, f.unit);
    }
    for (final (i, f) in bare.indexed) {
      final big = f.unit == 'tb' || f.n >= 32;
      final kind = named.contains('ram')
          ? 'rom'
          : named.contains('rom')
          ? 'ram'
          : bare.length > 1
          ? (i == 0 ? 'ram' : 'rom')
          : big
          ? 'rom'
          : 'ram';
      _setSize(kind, f.n, f.unit);
    }
  }

  bool _known(OptionKind kind, int n, [String unit = 'gb']) =>
      lists.list(kind).canonical('$n${unit.toUpperCase()}') != null;

  void _setSize(String field, int n, String unit) {
    final kind = field == 'ram' ? OptionKind.ram : OptionKind.rom;
    final list = lists.list(kind);
    final gb = unit == 'tb' ? n * 1024 : n;
    final real = field == 'ram' ? kRealRam : kRealStorage;
    if (unit == 'mb' || real.contains(gb)) {
      return add(field, _sizeIn(list, n, unit));
    }
    // "64GB ram" is the storage; "6GB rom" the RAM.
    final other = field == 'ram' ? 'rom' : 'ram';
    final otherReal = field == 'ram' ? kRealStorage : kRealRam;
    if (otherReal.contains(gb) && got(other) == null) {
      final otherList = lists.list(
        field == 'ram' ? OptionKind.rom : OptionKind.ram,
      );
      // "12rom" is 128GB cut short, not twelve.
      if (field == 'ram' || !real.any((r) => '$r'.startsWith('$n'))) {
        return add(
          other,
          _sizeIn(otherList, n, unit),
          doubt: Doubt.otherBox,
          said: '$n',
        );
      }
    }
    // A digit left out or put in: "12" and "28" for 128, "80" for 8.
    final near = [
      for (final r in real)
        if ('$r'.startsWith('$n') || '$r'.endsWith('$n') && n > 9) r,
      for (final r in real.reversed)
        if ('$n' == '${r}0') r,
    ];
    if (near.isEmpty) {
      wrongSize.add((field, '$n${unit.toUpperCase()}'));
      return;
    }
    add(field, _sizeIn(list, near.first, 'gb'), doubt: Doubt.size, said: '$n');
  }

  /// As the shop's list writes it, or as the box does.
  String _sizeIn(OptionSet list, int n, String unit) {
    final u = unit == 'g' ? 'GB' : unit.toUpperCase();
    final plain = u == 'GB' && n >= 1024 ? '${n ~/ 1024}TB' : '$n$u';
    return list.canonical(plain) ?? plain;
  }

  // Brand and model ----------------------------------------------------------

  Iterable<String> get _brands =>
      lists.brands.where((b) => normalizeOption(b) != 'other');

  String? _brandCalled(String word) {
    if (word == 'iphone') return _brandOr('Apple');
    if (word == 'galaxy') return _brandOr('Samsung');
    for (final b in _brands) {
      if (normalizeOption(b) == word) return b;
    }
    return null;
  }

  String _brandOr(String b) => lists.list(OptionKind.brands).canonical(b) ?? b;

  /// The word [said] is most likely meant to be, or null.
  static String? _near(String said, Iterable<String> words) {
    if (said.length < 3 ||
        _plain.contains(said) ||
        !RegExp(r'^[a-z]+$').hasMatch(said)) {
      return null;
    }
    String? best;
    var least = 9;
    for (final word in words) {
      final k = word.toLowerCase();
      final longer = k.length > said.length ? k.length : said.length;
      if (longer < 4) continue;
      final most = longer >= 7 && k[0] == said[0] ? 2 : 1;
      final d = lettersApart(said, k);
      if (d <= most && d < least) {
        best = word;
        least = d;
      }
    }
    return best;
  }

  void _model() {
    // The brand, spelt right or not.
    String? brand;
    var from = -1;
    Doubt? doubt;
    var said = '';
    for (var i = 0; i < w.length && brand == null; i++) {
      if (used[i]) continue;
      brand = _brandCalled(w[i]);
      if (brand == null) continue;
      from = i;
      // "samsug galaxy": Galaxy says which, and the misspelt word before it
      // is asked about all the same (owner, 30 Dec 2026).
      if (i > 0 && !used[i - 1] && _near(at(i - 1), [brand]) != null) {
        doubt = Doubt.spelling;
        said = at(i - 1);
        take(i - 1);
      }
    }
    if (brand == null) {
      for (var i = 0; i < w.length && brand == null; i++) {
        if (used[i]) continue;
        final near = _near(w[i], [..._brands, 'iPhone', 'Galaxy']);
        if (near == null) continue;
        brand = _brandCalled(near.toLowerCase());
        from = i;
        doubt = Doubt.spelling;
        said = w[i];
        // The rest of the model reads as if it had been spelt right.
        w[i] = near.toLowerCase();
      }
    }
    final known = brand ?? got('brand');

    // The model starts after the brand, or at a family word, or at a code.
    var i = from;
    if (from >= 0) {
      if (!{'iphone', 'galaxy'}.contains(w[from])) {
        take(from);
        i = from + 1;
      }
    } else {
      i = -1;
      for (var k = 0; k < w.length && i < 0; k++) {
        if (used[k]) continue;
        if (_family.containsKey(w[k]) && w[k] != 'note' ||
            w[k] == 'note' && RegExp(r'^\d').hasMatch(at(k + 1)) ||
            known != null && _code(w[k]) ||
            _code(w[k]) && _listed(null, [w[k]]) != null) {
          i = k;
        }
      }
      if (i < 0) return;
    }
    while (at(i) == 'model' || at(i) == 'phone' || at(i) == 'mobile') {
      i++;
    }
    final start = i;
    final parts = <String>[];
    String? familyDoubt;
    while (i < w.length && !used[i] && parts.length < 5) {
      final word = w[i];
      final near = parts.isEmpty && from >= 0 && !_family.containsKey(word)
          ? _near(word, _family.keys.where((f) => f.length > 4))
          : null;
      if (near != null && !_code(word) && _brandCalled(word) == null) {
        familyDoubt = word;
        parts.add(near);
      } else if (_family.containsKey(word) ||
          _ending.containsKey(word) && parts.isNotEmpty ||
          _code(word) ||
          _listedWord(known, word) ||
          // "note 12", "iphone 11", "reno 10", "realme 11 pro".
          RegExp(r'^\d{1,3}$').hasMatch(word) && !_isMoneyAt(i)) {
        parts.add(word);
      } else {
        break;
      }
      i++;
    }
    if (parts.isNotEmpty) take(start, parts.length);

    // The shop's own spelling: "a54" under Samsung is its "Galaxy A54".
    final listed = parts.isEmpty ? null : _listed(known, parts);
    if (brand != null || (known == null && listed != null)) {
      // A Redmi the shop keeps under Xiaomi goes there.
      add('brand', listed?.$1 ?? brand!, doubt: doubt, said: said);
    }
    if (parts.isEmpty) return;
    add(
      'model',
      listed?.$2 ?? _spelt(listed?.$1 ?? known, parts),
      doubt: familyDoubt == null ? null : Doubt.spelling,
      said: familyDoubt ?? '',
    );
  }

  bool _isMoneyAt(int i) =>
      {'paid', 'price', 'bought', 'selling', 'for'}.contains(at(i - 1));

  /// a12, m14, 13c, t2x, y21: letters and digits together.
  static bool _code(String word) =>
      RegExp(r'^(?=.*\d)(?=.*[a-z])[a-z0-9]{2,7}$').hasMatch(word) &&
      !RegExp(r'^\d+(gb|tb|mb|g|k|th|st|nd|rd|mah|w|mp|hz|yr|m)$')
          .hasMatch(word);

  bool _listedWord(String? brand, String word) =>
      brand != null &&
      word.length > 2 &&
      !_plain.contains(word) &&
      lists
          .modelsFor(brand)
          .values
          .any((m) => m.toLowerCase().split(' ').contains(word));

  /// The brand and model in the shop's lists that [parts] name: the same
  /// words, the family word ("Galaxy") left out or not. Digits must be the
  /// same: an A12 is never "nearly" an A14.
  (String, String)? _listed(String? brand, List<String> parts) {
    (String, String)? hit;
    final wanted = parts.toSet();
    bool matches(String model, String under) {
      final its = model.toLowerCase().split(' ').toSet();
      final missing = its.difference({...wanted, normalizeOption(under)});
      final extra = wanted.difference(its);
      return extra.isEmpty &&
              missing.every(
                _family.keys.toSet().difference({'note'}).contains,
              ) ||
          // "redmi note 12" kept whole under Xiaomi.
          false;
    }

    final own = normalizeOption(brand);
    for (final b in [
      ?brand,
      if (own == 'redmi' || own == 'poco') 'Xiaomi',
      if (brand == null) ...lists.brandsWithModels,
    ]) {
      for (final m in lists.modelsFor(b).values) {
        final under = b == 'Xiaomi' && own != 'xiaomi' ? own : '';
        if (under.isNotEmpty && !m.toLowerCase().startsWith(under)) continue;
        if (!matches(m, under)) continue;
        if (hit != null && hit.$2 != m) return null; // Two could be meant.
        hit = (_brandOr(b), m);
      }
      if (hit != null && brand != null) return hit;
    }
    return hit;
  }

  /// A model the shop has not listed, written as the box writes it.
  String _spelt(String? brand, List<String> parts) {
    final words = [
      for (final p in parts)
        _family[p] ??
            _ending[p] ??
            (RegExp(r'^\d+[a-z]$').hasMatch(p) &&
                    normalizeOption(brand) == 'apple'
                ? p
                : p.length < 5 || RegExp(r'\d').hasMatch(p)
                ? p.toUpperCase()
                : '${p[0].toUpperCase()}${p.substring(1)}'),
    ];
    final own = normalizeOption(brand);
    if (own == 'apple' && !parts.contains('iphone')) words.insert(0, 'iPhone');
    if (own == 'samsung' && RegExp(r'^[amsfz]\d').hasMatch(parts.first)) {
      words.insert(0, 'Galaxy');
    }
    return words.join(' ');
  }

  // Colour, warranty, condition, box ------------------------------------------

  void _colour() {
    final colours = lists.list(OptionKind.colours).values;
    for (var i = 0; i < w.length; i++) {
      if (used[i]) continue;
      for (final c in colours) {
        final parts = c.toLowerCase().split(' ');
        if ([for (var k = 0; k < parts.length; k++) at(i + k)].join(' ') !=
            c.toLowerCase()) {
          continue;
        }
        take(i, parts.length);
        return add('colour', c);
      }
    }
    for (var i = 0; i < w.length; i++) {
      if (used[i]) continue;
      final near = _near(w[i], colours);
      if (near == null) continue;
      take(i);
      return add('colour', near, doubt: Doubt.spelling, said: w[i]);
    }
  }

  void _warranty() {
    var i = w.indexOf('warranty');
    // "6 months", after it was said there is one.
    if (i < 0 && have.containsKey(kWarrantySaid)) {
      i = w.indexWhere({'months', 'year', 'years'}.contains);
    }
    if (i < 0) return;
    if (at(i - 1) == 'no' ||
        at(i - 1) == 'without' ||
        at(i - 1) == 'out' ||
        at(i + 1) == 'no' ||
        at(i + 1) == 'over' ||
        at(i + 1) == 'expired') {
      take(i - 1 < 0 ? 0 : i - 1, 3);
      return add(kWarranty, 'no');
    }
    for (final k in [i + 1, i + 2, i + 3, i - 1, i - 2, i - 3]) {
      final n = int.tryParse(at(k));
      if (n == null || k < 0) continue;
      final unit = at(k + 1);
      if (unit == 'months' || unit == 'year' || unit == 'years') {
        take(i);
        take(k, 2);
        return add(kWarranty, '${unit == 'months' ? n : n * 12}');
      }
    }
    take(i);
    add(kWarrantySaid, 'yes');
  }

  void _condition() {
    final apple = normalizeOption(got('brand')) == 'apple';
    final line = w.join(' ');
    // Dead, or nothing on the display: nothing else can be tried.
    if (RegExp(
      r'\bdead\b|not (?:turning|switching|powering) on|no power|does ?nt turn on|not on\b',
    ).hasMatch(line)) {
      add('cameIn', kIntakeDead);
    } else if (RegExp(
      r'no display|display (?:is )?(?:not working|dead|gone|black)|blank (?:screen|display)',
    ).hasMatch(line)) {
      add('cameIn', kIntakeNoDisplay);
    } else if (RegExp(
      r'\b(?:all|everything|fully|phone|good) (?:is )?(?:working|works|condition|fine|ok|yes)|'
      r'(?<!not )\b(?:working|works) (?:condition|fine|good|well|ok)|no (?:problem|issue|complaint|fault)s?|'
      r'(?:good|neat|mint|super|excellent) condition',
    ).hasMatch(line)) {
      add('cameIn', kIntakeWorks);
      for (var i = 0; i < w.length; i++) {
        if (const {
          'working', 'works', 'condition', 'good', 'fine', 'problem', 'no', //
        }.contains(w[i])) {
          take(i);
        }
      }
    }
    if (RegExp(
      r'(?:display|screen|combo) (?:is |was )?(?:changed|replaced|duplicate)',
    ).hasMatch(line)) {
      add('${kCheckField}display_replaced', 'true');
    }
    if (RegExp(r'white (?:spot|dot|patch)').hasMatch(line)) {
      add('${kCheckField}white_spots', 'true');
      for (var i = 0; i < w.length; i++) {
        if (w[i] == 'white' &&
            RegExp('^(spot|dot|patch)').hasMatch(at(i + 1))) {
          take(i, 2);
        }
      }
    }
    if (RegExp(
      r'\bbent\b|physical damage|(?:body|back|frame|glass|screen|display) (?:is )?(?:broken|cracked|crack|damaged?)',
    ).hasMatch(line)) {
      add('${kCheckField}physical_damage', 'true');
    }
    if (RegExp(r'icloud (?:is )?lock').hasMatch(line)) {
      add('${kCheckField}icloud_lock', 'true');
    }
    for (var i = 0; i < w.length; i++) {
      if (used[i]) continue;
      if (w[i] == 'battery') {
        for (final k in [i + 1, i + 2, i + 3, i - 1]) {
          final n = int.tryParse(at(k).replaceAll('%', ''));
          if (n == null || n < 1 || n > 100) continue;
          add('batteryHealth', '$n');
          take(i);
          take(k);
          break;
        }
        continue;
      }
      final part = _parts[w[i]];
      if (part == null) continue;
      // "camera not working", "no wifi": the bad word near this part, before
      // the next comma.
      var bad = at(i - 1) == 'no';
      for (var k = i + 1; k <= i + 3 && k < w.length; k++) {
        if (w[k] == ',' || _parts.containsKey(w[k]) && w[k] != w[i]) {
          // "mic and speaker not working": both.
          if (w[k] == ',') break;
          continue;
        }
        if (_notWorking.contains(w[k])) bad = true;
      }
      if (!bad) continue;
      final front = w[i] == 'camera' && at(i - 1) == 'front';
      add(
        '$kCheckField${front
            ? 'front_camera'
            : apple
            ? part.$2
            : part.$1}',
        'false',
      );
      take(i);
      // Somebody tried the camera: the phone turns on.
      add('cameIn', kIntakeWorks);
    }
  }

  void _accessories() {
    final hit = <String>[];
    for (final a in lists.list(OptionKind.accessories).values) {
      final first = a.toLowerCase().split(RegExp(r'[ /]')).first;
      final i = w.indexOf(first);
      if (i < 0 ||
          used[i] ||
          first == 'sim' ||
          first == 'memory' ||
          first == 'back' ||
          first == 'screen') {
        continue;
      }
      if (at(i - 1) == 'no' || at(i - 1) == 'without') continue;
      if (first == 'bill' && RegExp(r'^\d').hasMatch(at(i + 1))) continue;
      hit.add(a);
      take(i);
    }
    if (hit.isNotEmpty) add('accessories', hit.join(', '));
  }

  // Money ------------------------------------------------------------------

  void _payWay() {
    // "2000 cash 1500 upi": both, each with its own amount.
    String? near(String way) {
      final i = w.indexOf(way);
      if (i < 0) return null;
      if (_amount(i - 1) != null) return at(i - 1);
      return _amount(i + 1) != null ? at(i + 1) : null;
    }

    final cash = w.contains('cash');
    final upi = w.contains('upi');
    final c = near('cash');
    final u = near('upi');
    if (cash && upi && c != null && u != null) {
      add('payMethod', 'Split');
      add('splitCash', c);
      add('splitUpi', u);
      take(w.indexOf(c));
      take(w.lastIndexOf(u));
      return;
    }
    if (upi) return add('payMethod', 'UPI');
    if (cash) return add('payMethod', 'Cash');
    final card = w.indexOf('card');
    if (card >= 0 &&
        !{
          'sim',
          'memory',
          'id',
          'warranty',
          'aadhaar',
        }.contains(at(card - 1))) {
      add('payMethod', 'Card');
    }
  }

  num? _amount(int i) {
    if (i < 0 || i >= w.length || used[i]) return null;
    if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(w[i])) return null;
    return num.parse(w[i]);
  }

  static String? _moneyWord(String word) => switch (word) {
    'price' ||
    'bought' ||
    'buy' ||
    'buying' ||
    'cost' ||
    'for' ||
    'at' ||
    'rate' => 'purchasePrice',
    'paid' || 'pay' => 'paidNow',
    'selling' || 'sell' || 'sale' || 'asking' || 'resale' => 'askingPrice',
    'owe' => 'owe',
    _ => null,
  };

  void _money() {
    if (RegExp(
      r'full(?:y)? (?:amount )?paid|paid (?:in )?full|full amount|full cash|paid all',
    ).hasMatch(w.join(' '))) {
      add('paidNow', kFull);
    }
    if (RegExp(
      r'not paid|paid (?:nothing|no|0)|nothing paid|pay (?:him |her |them )?later',
    ).hasMatch(w.join(' '))) {
      add('paidNow', '0');
    }
    // Clause by clause: "6500 price 4000 paid" and "price 6500 paid 4000".
    var start = 0;
    for (var i = 0; i <= w.length; i++) {
      if (i < w.length && w[i] != ',' && w[i] != 'and') continue;
      _clause(start, i);
      start = i + 1;
    }
    // Owed: what is left of the price was handed over.
    final owe = out.indexWhere((h) => h.field == 'owe');
    if (owe >= 0) {
      final left = num.parse(out.removeAt(owe).value);
      final price = num.tryParse(got('purchasePrice') ?? '');
      if (price != null && price >= left) {
        add('paidNow', _plainAmount(price - left));
      }
    }
  }

  void _clause(int from, int to) {
    final numbers = <int>[];
    final marks = <({int at, String field})>[];
    for (var i = from; i < to; i++) {
      final n = _amount(i);
      if (n != null && n > 0) {
        numbers.add(i);
        continue;
      }
      if (used[i]) continue;
      final field = _moneyWord(w[i]);
      if (field == null) continue;
      // "selling price", "paid price": the word that says more is kept.
      final last = marks.lastOrNull;
      final joined =
          last != null &&
          ![for (var k = last.at; k < i; k++) k].any(numbers.contains);
      if (joined) {
        final keep = last.field == 'purchasePrice' ? field : last.field;
        marks.last = (at: i, field: keep);
      } else {
        marks.add((at: i, field: field));
      }
    }
    if (numbers.isEmpty) return;
    // Numbers first, their words after: only when every number has one.
    final after =
        marks.isNotEmpty &&
        numbers.first < marks.first.at &&
        numbers.last < marks.last.at &&
        numbers.length == marks.length;
    final taken = <int>{};
    for (final m in marks) {
      final n = after
          ? numbers.where((n) => n < m.at && !taken.contains(n)).lastOrNull
          : numbers.where((n) => n > m.at && !taken.contains(n)).firstOrNull ??
                numbers.where((n) => n < m.at && !taken.contains(n)).lastOrNull;
      if (n == null) continue;
      taken.add(n);
      add(m.field, w[n]);
    }
    for (final n in numbers) {
      if (taken.contains(n)) continue;
      final value = num.parse(w[n]);
      if (value < 300) continue; // Not a phone's price.
      final field = got('purchasePrice') == null
          ? 'purchasePrice'
          : got('paidNow') == null
          ? 'paidNow'
          : null;
      // With another amount named beside it ("6500 paid 4000") it is plain.
      if (field != null) {
        add(
          field,
          w[n],
          doubt: taken.isEmpty ? Doubt.amount : null,
          said: w[n],
        );
      }
    }
  }

  // The answer to one question ------------------------------------------------

  static const _units = {'months', 'year', 'years', 'gb', 'tb', 'days', '%'};

  Heard? only(String field) {
    Heard? pick(List<Heard> from) =>
        from.where((h) => h.field == field).firstOrNull;
    final words = [
      for (final x in w)
        if (x != ',') x,
    ];
    if (words.isEmpty) return null;
    switch (field) {
      case 'ram' || 'rom':
        final m =
            RegExp(r'^(\d{1,4})\s*(gb|tb|mb|g)?(?: ?(?:ram|rom|storage))?$')
                .firstMatch(
                  words
                      .where((x) => x != 'its' && x != 'it' && x != 'is')
                      .join(' '),
                );
        if (m != null) {
          // "128" to "how much RAM?" is the storage.
          final n = int.parse(m[1]!);
          if (field == 'ram' && n >= 32 && _known(OptionKind.rom, n)) {
            return Heard(
              'rom',
              lists.list(OptionKind.rom).canonical('${n}GB')!,
            );
          }
          _setSize(
            field,
            int.parse(m[1]!),
            m[2] ?? (field == 'rom' && m[1] == '1' ? 'tb' : 'gb'),
          );
          for (final (field, value) in wrongSize) {
            return Heard(field, value);
          }
          return pick(out) ?? out.firstOrNull;
        }
      case 'purchasePrice' || 'paidNow' || 'askingPrice':
        final paid = field == 'paidNow';
        if (paid &&
            {
              'full',
              'all',
              'fully',
              'everything',
              'yes',
            }.contains(words.first)) {
          return Heard(field, kFull);
        }
        if (paid && {'no', 'nothing', 'none', 'later'}.contains(words.first)) {
          return Heard(field, '0');
        }
        final numbers = [
          for (var i = 0; i < w.length; i++)
            if (_amount(i) != null && !_units.contains(at(i + 1))) i,
        ];
        if (numbers.length == 1) {
          final v = w[numbers.single];
          return Heard(
            field,
            v,
            doubt: !paid && num.parse(v) < 100 ? Doubt.amount : null,
            said: v,
          );
        }
      case 'sellerPhone' || 'sellerAltPhone':
        final n = normalizePhone(words.join());
        if (isDiallablePhone(n)) return Heard(field, n);
        return null;
      case 'imei' || 'imei2':
        final n = normalizeImei(words.join());
        if (n.length < 14 || n.length > 16) return null;
        return Heard(field, n);
      case 'serial':
        final s = words
            .where((x) => x != 'serial' && x != 'is' && x != 'number')
            .join()
            .toUpperCase();
        return RegExp(r'^(?=.*\d)[A-Z0-9]{8,14}$').hasMatch(s)
            ? Heard(field, s)
            : null;
      case 'sellerName':
        // The words as typed: "Sari" is a name here, not a yes.
        final name = raw
            .replaceFirst(
              RegExp(
                r'^\s*(?:(?:his|her|their|the|seller|customer)\s+)?(?:name\s+)?(?:is\s+)?',
                caseSensitive: false,
              ),
              '',
            )
            .replaceAll(RegExp(r'[,.;!?\d]+'), ' ')
            .trim();
        return name.isEmpty || name.split(RegExp(r'\s+')).length > 5
            ? null
            : Heard(field, _asName(name));
      case 'model':
        final found = pick(all());
        if (found != null) return found;
        final brand = have['brand'];
        final rest = [
          for (final x in words)
            if (!{'model', 'is', 'it', 'its'}.contains(x)) x,
        ];
        if (rest.isEmpty || rest.length > 5) return null;
        return Heard(field, _listed(brand, rest)?.$2 ?? _spelt(brand, rest));
      case 'batteryHealth':
        final n = int.tryParse(words.first.replaceAll('%', ''));
        return n != null && n > 0 && n <= 100 ? Heard(field, '$n') : null;
      case 'brand':
        final found = pick(all());
        if (found != null) return found;
        // A make the shop has never listed is still a make.
        return words.length == 1 && RegExp(r'^\D{2,}$').hasMatch(words.single)
            ? Heard(field, _asName(words.single))
            : null;
      case 'colour':
        final found = pick(all());
        if (found != null) return found;
        // "all working" is no colour; "midnight" is one the shop lacks.
        return out.isEmpty &&
                words.length <= 3 &&
                !words.any(
                  (x) => _plain.contains(x) || RegExp(r'\d').hasMatch(x),
                )
            ? Heard(field, _asName(words.join(' ')))
            : null;
      case 'supplier':
        final found = _Reading(lists, ['supplier', ...words], raw, have).all();
        return pick(found);
      case kSendToRepair:
        return switch (words.first) {
          'yes' => const Heard(kSendToRepair, 'yes'),
          'no' => const Heard(kSendToRepair, 'no'),
          _ => pick(all()),
        };
      case 'payNote' || 'notes' || 'sellerAddress' || 'sellerIdProof':
        return Heard(field, raw.trim());
      case kWarranty:
        final n = int.tryParse(words.first);
        if (n != null) {
          return Heard(
            field,
            '${words.any((x) => x.startsWith('year')) ? n * 12 : n}',
          );
        }
        return words.first == 'no' ? Heard(field, 'no') : pick(all());
      case 'cameIn':
        final found = pick(all());
        if (found != null) return found;
        if ({'yes', 'working', 'works', 'good', 'fine'}.contains(words.first)) {
          return Heard(field, kIntakeWorks);
        }
        // "camera not working": it turns on, and that is what is wrong.
        return out.any((h) => h.field.startsWith(kCheckField))
            ? Heard(field, kIntakeWorks)
            : null;
    }
    return pick(all());
  }
}

/// Months of warranty left, or `no`. Not a box on the form: the date it ends
/// on is worked out from it.
const String kWarranty = 'warranty';

/// There is a warranty, but nobody said how long: it is asked.
const String kWarrantySaid = 'warrantySaid';

String _asName(String s) => s
    .split(RegExp(r'\s+'))
    .where((x) => x.isNotEmpty)
    .map(
      (x) => x.length == 1
          ? x.toUpperCase()
          : '${x[0].toUpperCase()}${x.substring(1)}',
    )
    .join(' ');

String _plainAmount(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';
