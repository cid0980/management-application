/// TAKING IN A REPAIR BY TALKING (owner, 31 December 2026)
///
/// "Redmi Note 12 display broken, estimate 1500": the phone, what is wrong
/// with it, the price and whose it is. What is said about a phone is read by
/// the same reader as Buy phone. When nothing is left to ask, the draft opens
/// in the repair form, which checks everything again before it saves.
library;

import '../../common/dates.dart';
import '../../common/phone.dart';
import '../../customers/customer.dart';
import '../../inventory/second_hand_device.dart';
import '../../inventory/purchase_costing.dart' show asAmount;
import '../../service/intake_condition.dart';
import '../../sales/card_charge.dart';
import '../../service/service_order.dart';
import '../../settings/option_set.dart';
import '../../settings/shop_settings.dart';
import '../../inventory/imei.dart';
import 'buy_phone_talk.dart'
    show kBadImei, kNeedPhoto, kNoPrice, kPaidOver, kPhonePhotos;
import 'form_talk.dart';
import 'heard.dart';
import 'phone_reader.dart';
import 'said.dart';
import 'shop_memory.dart';

/// The IMEI cannot be read off the phone.
const String kUnread = 'unread';

/// The complaints said, joined as photos are.
const String kIssues = 'complaints';

/// When it is promised, a day (yyyy-mm-dd).
const String kReadyBy = 'expectedAt';

class RepairTalk extends TalkForm {
  RepairTalk({
    required ShopSettings settings,
    Iterable<SecondHandDevice> stock = const [],
    Iterable<ServiceOrder> repairs = const [],
    this.customers = const [],
    DateTime Function()? now,
  }) : memory = ShopMemory(settings: settings, stock: stock, repairs: repairs),
       _now = now ?? DateTime.now;

  final ShopMemory memory;
  final Iterable<Customer> customers;
  final DateTime Function() _now;
  late final PhoneReader _reader = PhoneReader(memory.lists);

  List<String> get _listed =>
      memory.settings.list(OptionKind.complaintTypes).values;

  /// The reader's names for the boxes, and the repair form's.
  static const _names = {
    'purchasePrice': 'estimatedPrice',
    'askingPrice': 'estimatedPrice',
    'paidNow': 'advancePaid',
    'payMethod': 'advanceMethod',
    'sellerName': 'customerName',
    'sellerPhone': 'customerPhone',
    'sellerAddress': 'customerAddress',
    'cameIn': 'condition',
  };
  static const _boxes = {
    'brand', 'model', 'imei', 'condition', kIssues, 'estimatedPrice', //
    'advancePaid', 'advanceMethod', 'customerName', 'customerPhone',
    'customerAddress', kReadyBy, 'lockValue',
  };

  @override
  List<TalkField> fields(Map<String, String> have) {
    final dead = isUntestable(have['condition'] ?? '');
    return [
      const TalkField('brand', words: ['brand', 'company', 'make']),
      TalkField(
        'model',
        words: const ['model', 'phone name', 'phone'],
        // "Not sure" stands in its place.
        canSkip: dead,
      ),
      const TalkField(
        'condition',
        words: ['condition', 'working'],
        choices: kIntakeConditions,
      ),
      TalkField(
        kIssues,
        words: const ['complaint', 'problem', 'issue', 'fault', 'complaints'],
        choices: _listed,
      ),
      const TalkField(
        'imei',
        words: ['imei', 'imei number'],
        // Typed, or said that it cannot be read, as on the form.
        choices: [kUnread],
      ),
      const TalkField(
        'lockValue',
        words: ['pin', 'lock', 'password', 'lock code'],
        canSkip: true,
      ),
      const TalkField(
        kPhonePhotos,
        words: ['photo', 'photos', 'picture', 'pictures', 'pic', 'pics'],
        photo: true,
      ),
      const TalkField(
        'estimatedPrice',
        words: ['price', 'estimate', 'cost', 'amount', 'charge'],
      ),
      const TalkField('advancePaid', words: ['advance', 'paid'], canSkip: true),
      TalkField(
        'advanceMethod',
        words: const ['method', 'paid by', 'payment method'],
        ask: (num.tryParse(have['advancePaid'] ?? '') ?? 0) > 0,
        choices: const ['Cash', 'UPI', 'Card'],
      ),
      TalkField(
        'cardKind',
        words: const ['card kind', 'card type'],
        ask: have['advanceMethod'] == 'Card' && memory.settings.chargesForCards,
        choices: kCardKinds,
      ),
      const TalkField(
        kReadyBy,
        words: ['date', 'ready date', 'delivery date', 'day'],
        canSkip: true,
      ),
      const TalkField(
        'customerPhone',
        words: ['customer number', 'phone number', 'mobile number', 'number'],
      ),
      const TalkField(
        'customerName',
        words: ['name', 'customer name', 'customer'],
        canSkip: true,
      ),
      const TalkField('customerAddress', words: ['address'], ask: false),
    ];
  }

  Map<String, String> _asReader(Map<String, String> have) => {
    for (final k in const ['brand', 'model', 'imei']) k: ?have[k],
    'purchasePrice': ?have['estimatedPrice'],
    'cameIn': ?have['condition'],
  };

  @override
  List<Heard> read(String text, Map<String, String> have) {
    final words = plainWords(text);
    final issues = issuesIn(words);
    final day = readyDay(words, _now());
    final facts = <Heard>[];
    // The reader takes "display broken" for a phone with no display: in a
    // repair it is what is wrong, and the phone may well turn on.
    final cut = day == null ? text : _withoutDay(text);
    for (final h in _reader.read(cut, have: _asReader(have))) {
      final field = _names[h.field] ?? h.field;
      if (field == 'condition' &&
          h.value == kIntakeNoDisplay &&
          !_blank.hasMatch(words.join(' '))) {
        continue;
      }
      if (!_boxes.contains(field)) continue;
      // Paid in full is no advance.
      if (h.value == kFull) continue;
      if (facts.any((f) => f.field == field)) continue;
      // "Estimate 1500" says itself what the number is.
      final told = field == 'estimatedPrice' && _priceSaid.hasMatch(text);
      facts.add(
        told
            ? Heard(field, h.value)
            : Heard(field, h.value, doubt: h.doubt, said: h.said),
      );
    }
    if (issues.isNotEmpty) {
      final old = splitPhotos(have[kIssues]);
      final all = {...old, ...issues};
      if (all.length > old.length) facts.add(Heard(kIssues, joinPhotos(all)));
    }
    if (day != null) facts.add(Heard(kReadyBy, _iso(day)));
    return facts;
  }

  @override
  Heard? answer(String field, String text, Map<String, String> have) {
    final words = plainWords(text);
    switch (field) {
      case 'imei':
        if (text == kUnread ||
            RegExp(r'\b(cant|cannot|not|no|dont|unable)\b')
                .hasMatch(words.join(' '))) {
          return const Heard('imei', kUnread);
        }
      case 'cardKind':
        for (final k in kCardKinds) {
          if (words.contains(k.toLowerCase())) return Heard(field, k);
        }
        return null;
      case kIssues:
        final found = issuesIn(words);
        if (found.isNotEmpty) return Heard(field, joinPhotos(found));
        // One the shop has not listed: the form adds it to the list.
        final own = text.trim();
        return own.length < 3 || own.split(' ').length > 8
            ? null
            : Heard(field, '${own[0].toUpperCase()}${own.substring(1)}');
      case 'lockValue':
        final code = text
            .trim()
            .replaceFirst(
              RegExp(
                r'^(?:the\s+)?(?:pin|lock|password|code)(?:\s+is)?\s+',
                caseSensitive: false,
              ),
              '',
            )
            .trim();
        return code.isEmpty || code.contains(' ') ? null : Heard(field, code);
      case kReadyBy:
        final day = readyDay(words, _now());
        return day == null ? null : Heard(field, _iso(day));
      case 'advancePaid':
        final n = num.tryParse(words.firstOrNull ?? '');
        if (words.firstOrNull == 'no' || n == 0) return Heard(field, '0');
      case 'condition' when issuesIn(words).isNotEmpty:
        // "Camera not working": it turns on, and that is what is wrong.
        final said = _reader.answer('cameIn', text, have: _asReader(have));
        return Heard(field, said?.value ?? kIntakeWorks);
    }
    final reader =
        _names.entries.where((e) => e.value == field).firstOrNull?.key ?? field;
    final h = _reader.answer(reader, text, have: _asReader(have));
    return h == null || h.value == kFull
        ? null
        : Heard(field, h.value, doubt: h.doubt, said: h.said);
  }

  /// The complaints in [words], by the shop's own names for them.
  List<String> issuesIn(List<String> words) {
    final said = ' ${words.join(' ')} ';
    final listed = _listed;
    final out = <String>{};
    // The shop's own name, said whole.
    for (final c in listed) {
      if (said.contains(' ${plainWords(c.replaceAll('/', ' ')).join(' ')} ')) {
        out.add(c);
      }
    }
    for (final (pattern, name) in _ways) {
      if (!pattern.hasMatch(said)) continue;
      // Only a complaint this shop still lists.
      final own = listed
          .where((c) => normalizeOption(c) == normalizeOption(name))
          .firstOrNull;
      if (own != null) out.add(own);
    }
    return out.toList();
  }

  @override
  String problem(String field, String value, Map<String, String> have) {
    final n = num.tryParse(value) ?? 0;
    final price = num.tryParse(have['estimatedPrice'] ?? '');
    return switch (field) {
      'estimatedPrice' when n <= 0 => kNoPrice,
      'advancePaid' when price != null && n > price => kPaidOver,
      'estimatedPrice'
          when (num.tryParse(have['advancePaid'] ?? '') ?? 0) > n =>
        kPaidOver,
      'imei' when value.length == 15 && !passesLuhn(value) => kBadImei,
      kPhonePhotos when splitPhotos(value).every((p) => p.isEmpty) =>
        kNeedPhoto,
      _ => '',
    };
  }

  /// The shop's usual price for what is wrong with it.
  @override
  num? suggestion(String field, Map<String, String> have) =>
      field != 'estimatedPrice'
      ? null
      : memory.usualRepair(
          have['brand'] ?? '',
          have['model'] ?? '',
          splitPhotos(have[kIssues]),
        );

  @override
  KnownPerson? person(String field, String value) {
    if (field != 'customerPhone') return null;
    for (final c in customers) {
      if (c.deleted || c.hidden || c.name.trim().isEmpty) continue;
      if (!samePhone(c.phone, value) && !samePhone(c.altPhone, value)) continue;
      return KnownPerson(
        id: c.id,
        name: c.name,
        phone: value,
        address: c.address,
      );
    }
    return null;
  }

  @override
  Map<String, String> fromPerson(KnownPerson person) => {
    'customerPhone': person.phone,
    'customerName': person.name,
    if (person.address.isNotEmpty) 'customerAddress': person.address,
  };

  @override
  Set<String> goesWith(String field) => switch (field) {
    'brand' => const {'model'},
    'customerPhone' => const {'customerName', 'customerAddress'},
    _ => const {},
  };

  @override
  Map<String, Object?> draft(Map<String, String> have) {
    final now = _now();
    final lock = have['lockValue'] ?? '';
    final photos = [
      for (final p in splitPhotos(have[kPhonePhotos]))
        if (p.isNotEmpty) p,
    ];
    final whole =
        photos.isNotEmpty &&
        fields(
          have,
        ).every((f) => !f.ask || f.canSkip || (have[f.key] ?? '').isNotEmpty);
    return {
      for (final f in const [
        'brand', 'model', 'condition', 'estimatedPrice', 'cardKind', //
        'advancePaid', 'customerName', 'customerPhone', 'customerAddress',
      ])
        if ((have[f] ?? '').isNotEmpty) f: have[f],
      kIssues: splitPhotos(have[kIssues]),
      if (have['imei'] == kUnread)
        'imeiUnreadable': true
      else if ((have['imei'] ?? '').isNotEmpty)
        'imei': have['imei'],
      if (photos.isNotEmpty) kPhonePhotos: photos,
      if ((have['model'] ?? '').isEmpty &&
          isUntestable(have['condition'] ?? ''))
        'modelNotSure': true,
      if (lock.isNotEmpty) ...{
        'lockType': RegExp(r'^\d+$').hasMatch(lock) ? 'PIN' : 'Password',
        'lockValue': lock,
      },
      if (have['advanceMethod'] case final way?) ...{
        'advanceMethod': way,
        'advanceMethodPicked': true,
      },
      if (asAmount(have['advancePaid']) <= 0) 'advancePaid': '',
      'receivedAt': now.toIso8601String(),
      // By six in the evening, as a new form has it; late today, tonight.
      if (DateTime.tryParse(have[kReadyBy] ?? '') case final day?)
        kReadyBy:
            (now.hour >= 17 && isSameDay(day, now)
                    ? DateTime(day.year, day.month, day.day, 23, 59)
                    : DateTime(day.year, day.month, day.day, 18))
                .toIso8601String(),
      // All there: it opens on the money, one tap from Save.
      'step': whole ? 2 : 0,
    };
  }
}

/// Nothing at all to see: more than a broken glass.
final _priceSaid = RegExp(
  r'\b(estimat\w*|price|cost|charge|rate)\b',
  caseSensitive: false,
);

final _blank = RegExp(
  r'\b(no display|nothing shows|blank|black screen|display not coming|'
  r'no picture)\b',
);

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

const _weekDays = [
  'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', //
  'sunday',
];

/// "Tomorrow", "in 2 days", "Friday": the day it is promised for.
DateTime? readyDay(List<String> words, DateTime now) {
  final said = words.join(' ');
  DateTime after(int days) => DateTime(now.year, now.month, now.day + days);
  if (RegExp(r'\bday after( tomorrow)?\b').hasMatch(said)) return after(2);
  if (RegExp(r'\b(tomorrow|tmrw|tomoro|naalaiku|naalai)\b').hasMatch(said)) {
    return after(1);
  }
  final inDays = RegExp(r'\b(\d{1,2}|one|two|three) days?\b').firstMatch(said);
  if (inDays != null) {
    final n = const {'one': 1, 'two': 2, 'three': 3}[inDays[1]];
    return after(n ?? int.parse(inDays[1]!));
  }
  if (RegExp(r'\b(ready|by|give|collect) today\b|^today$').hasMatch(said)) {
    return after(0);
  }
  for (final (i, d) in _weekDays.indexed) {
    if (!RegExp('\\b$d\\b').hasMatch(said)) continue;
    final ahead = (i + 1 - now.weekday) % 7;
    return after(ahead == 0 ? 7 : ahead);
  }
  return null;
}

/// So "2 days" is never read as an amount.
String _withoutDay(String text) => text.replaceAll(
  RegExp(
    r'\b(?:in |by |on )?(?:day after tomorrow|tomorrow|(?:\d{1,2}|one|two|three) days?)\b',
    caseSensitive: false,
  ),
  ' ',
);

const _bad =
    r'(?:broken|broke|break|cracked|crack|damaged?|gone|problem|issue|fault|'
    r'faulty|dead|complaint|not working|not work|change|replace|replacement|'
    r'repair|fix|new)';

/// How each thing is said at the counter, and its name in the shop's list.
final List<(RegExp, String)> _ways = [
  (
    RegExp(
      '\\b(?:display|screen|combo|folder|lcd|glass)\\b(?: \\w+)?? (?:is )?$_bad|'
      '$_bad (?:the )?(?:display|screen|combo|folder|lcd|glass)\\b|no display',
    ),
    'Display broken',
  ),
  (
    RegExp(r'\b(?:flicker\w*|lines? on|line in display|blinking)\b'),
    'Display flickering',
  ),
  (RegExp('\\btouch\\b(?: \\w+)?? (?:is )?$_bad'), 'Touch not working'),
  (
    RegExp(
      r'\bbattery\b(?: \w+)? (?:drain\w*|low|fast|weak|empty|backup|bulge\w*|swell\w*)|'
      '\\bbattery (?:is )?$_bad|\\b(?:change|replace|new) (?:the )?battery',
    ),
    'Battery draining',
  ),
  (
    RegExp(r'\bnot charg\w*|\bno charg\w*|\bcharg\w* (?:not|no|problem|issue)'),
    'Not charging',
  ),
  (
    RegExp('charg\\w* (?:port|pin|jack|board)|\\bport (?:loose|$_bad)'),
    'Charging port loose',
  ),
  (
    RegExp(
      r'\b(?:dead|no power|not turning on|not switching on|wont turn on|not on)\b',
    ),
    'Dead / no power',
  ),
  (RegExp(r'\b(?:heat\w*|overheat\w*|hot)\b'), 'Overheating'),
  (
    RegExp('\\bspeaker\\b(?: \\w+)?? (?:is )?$_bad|no sound'),
    'Speaker not working',
  ),
  (RegExp('\\bear ?piece\\b (?:is )?$_bad'), 'Earpiece not working'),
  (
    RegExp('\\b(?:mic|mike|microphone)\\b (?:is )?$_bad'),
    'Microphone not working',
  ),
  (
    RegExp('\\b(?:front camera|selfie(?: camera)?)\\b (?:is )?$_bad'),
    'Front camera fault',
  ),
  (
    RegExp(
      '(?<!front |selfie )\\b(?:camera|back camera|rear camera)\\b (?:is )?$_bad',
    ),
    'Rear camera fault',
  ),
  (
    RegExp(
      '\\bno (?:network|signal|tower)|\\b(?:network|signal|tower)\\b (?:is )?$_bad',
    ),
    'Network / signal issue',
  ),
  (
    RegExp('\\bsim\\b (?:not|no|is not|$_bad)|\\bno sim\\b'),
    'SIM not detected',
  ),
  (RegExp('\\bwifi\\b (?:is )?$_bad'), 'Wi-Fi not working'),
  (RegExp('\\bbluetooth\\b (?:is )?$_bad'), 'Bluetooth not working'),
  (RegExp('\\bfingerprint\\b (?:is )?$_bad'), 'Fingerprint not working'),
  (
    RegExp('\\bface ?(?:unlock|id)\\b (?:is )?$_bad'),
    'Face unlock not working',
  ),
  (
    RegExp(r'\b(?:hang\w*|slow|software|update|stuck|restart\w*|logo)\b'),
    'Software / hanging',
  ),
  (RegExp(r'\b(?:water|wet|rain|liquid)\b'), 'Water damaged'),
  (
    RegExp('\\b(?:buttons?|volume key|power key)\\b (?:is |are )?$_bad'),
    'Buttons not working',
  ),
  (RegExp('\\bvibrat\\w* (?:is )?$_bad'), 'Vibration not working'),
  (RegExp(r'\b(?:data recovery|recover (?:data|photos))\b'), 'Data recovery'),
  (
    RegExp(
      r'\b(?:pattern|password|pin|screen) ?(?:un)?lock(?:ed)?\b|\bforgot\b|\bfrp\b',
    ),
    'Pattern / password unlock',
  ),
];
