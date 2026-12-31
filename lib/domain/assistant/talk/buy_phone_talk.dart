/// BUYING A PHONE BY TALKING
///
/// What the Buy phone form needs, in the order a person at the counter would
/// ask it: the phone, its state and photos, the money, then who is selling,
/// their photo and ID card. The signature and Save stay on the form, which
/// opens filled in (its own draft), so every check it makes is still made.
library;

import '../../common/money.dart';
import '../../common/phone.dart';
import '../../customers/customer.dart';
import '../../customers/id_proof.dart';
import '../../inventory/condition_grade.dart';
import '../../inventory/imei.dart';
import '../../inventory/phone_sizes.dart';
import '../../inventory/purchase_costing.dart';
import '../../inventory/second_hand_device.dart';
import '../../service/intake_condition.dart';
import '../../service/service_order.dart';
import '../../settings/shop_settings.dart';
import 'form_talk.dart';
import 'heard.dart';
import 'phone_reader.dart';
import 'said.dart';
import 'shop_memory.dart';

class BuyPhoneTalk extends TalkForm {
  BuyPhoneTalk({
    required ShopSettings settings,
    Iterable<SecondHandDevice> stock = const [],
    Iterable<ServiceOrder> repairs = const [],
    this.customers = const [],
    this.editing,
    DateTime Function()? now,
  }) : memory = ShopMemory(settings: settings, stock: stock, repairs: repairs),
       _now = now ?? DateTime.now;

  final ShopMemory memory;
  final Iterable<Customer> customers;

  /// The saved phone being changed, or null for a new purchase. Nothing is
  /// asked for then: only what is said is changed.
  final SecondHandDevice? editing;
  final DateTime Function() _now;
  late final PhoneReader _reader = PhoneReader(memory.lists);

  /// A checklist answer that says something is wrong: "not working", or yes
  /// to a question where yes is the fault.
  static bool _fault(MapEntry<String, String> e) {
    final key = e.key.substring(kCheckField.length);
    final asked = [
      ...kCommonChecks,
      ...kIphoneChecks,
      ...kAndroidChecks,
    ].where((c) => c.key == key).firstOrNull;
    return e.value == (asked?.kind == CheckKind.yesNo ? 'true' : 'false');
  }

  /// What a saved phone holds, for [FormTalk] to start from.
  static Map<String, String> saved(SecondHandDevice d) => {
    for (final e in {
      'brand': d.brand,
      'model': d.model,
      'ram': d.ram,
      'rom': d.rom,
      'colour': d.colour,
      'imei': d.imei,
      'imei2': d.imei2,
      'serial': d.serial,
      'cameIn': d.cameIn,
      'batteryHealth': '${d.batteryHealth ?? ''}',
      'purchasePrice': _amount(d.purchasePrice),
      'askingPrice': _amount(d.askingPrice),
      'supplier': d.supplier,
      'sellerName': d.sellerName,
      'sellerPhone': d.sellerPhone,
      'sellerAltPhone': d.sellerAltPhone,
      'sellerAddress': d.sellerAddress,
      'sellerIdProof': d.sellerIdProof,
      'notes': d.notes,
      for (final c in d.otherCosts)
        '$kCostField${c.description}': _amount(c.amount),
    }.entries)
      if (e.value.isNotEmpty) e.key: e.value,
  };

  static String _amount(num n) => n <= 0 ? '' : '${roundMoney(n)}';

  /// The sizes as buttons: what this model came in before, then the list.
  List<String> _sizes(String field, Map<String, String> have) => {
    ...memory.sizesOf(
      have['brand'] ?? '',
      have['model'] ?? '',
      field,
      ram: have['ram'] ?? '',
      rom: have['rom'] ?? '',
    ),
    ...memory.settings
        .list(field == 'ram' ? OptionKind.ram : OptionKind.rom)
        .values,
  }.toList();

  @override
  bool get changesOnly => editing != null;

  @override
  List<TalkField> fields(Map<String, String> have) {
    final dead = isUntestable(have['cameIn'] ?? '');
    final apple = isApple(have['brand']);
    return [
      const TalkField('brand', words: ['brand', 'company', 'make']),
      TalkField(
        'model',
        words: const ['model', 'phone name', 'phone'],
        canSkip: dead,
      ),
      TalkField(
        'ram',
        words: const ['ram'],
        canSkip: dead,
        choices: _sizes('ram', have),
      ),
      TalkField(
        'rom',
        words: const ['storage', 'rom', 'memory'],
        canSkip: dead,
        choices: _sizes('rom', have),
      ),
      const TalkField(
        'cameIn',
        words: ['condition', 'working'],
        choices: kIntakeConditions,
      ),
      const TalkField('colour', words: ['colour', 'color'], canSkip: true),
      TalkField(
        'imei',
        words: const ['imei', 'imei number', 'first imei'],
        canSkip: dead,
      ),
      TalkField(
        'serial',
        words: const ['serial', 'serial number'],
        ask: apple,
        canSkip: dead,
      ),
      TalkField(
        'batteryHealth',
        words: const ['battery', 'battery health'],
        ask: apple && !dead,
        canSkip: true,
      ),
      TalkField(
        kWarranty,
        words: const ['warranty'],
        // Only when it was said there is one and not how long.
        ask: have.containsKey(kWarrantySaid),
        canSkip: true,
      ),
      // The front is a must, as on the form (owner, 31 Dec 2026).
      TalkField(
        kPhonePhotos,
        words: const ['photo', 'photos', 'picture', 'pictures', 'pic', 'pics'],
        photo: true,
        ask: editing == null,
      ),
      const TalkField(
        'purchasePrice',
        words: ['price', 'buying price', 'purchase price', 'amount', 'cost'],
      ),
      const TalkField(
        'paidNow',
        words: ['paid', 'paid amount', 'paid now', 'payment', 'advance'],
        choices: [kFull],
      ),
      TalkField(
        'payMethod',
        words: const ['method', 'paid by', 'payment method'],
        ask: have['paidNow'] != '0',
        choices: const ['Cash', 'UPI', 'Card'],
      ),
      const TalkField(
        'askingPrice',
        words: ['selling price', 'sale price', 'asking price'],
        canSkip: true,
      ),
      const TalkField(
        'sellerPhone',
        words: [
          'seller number',
          'customer number',
          'phone number',
          'mobile number', //
          'number', 'contact',
        ],
      ),
      const TalkField(
        'sellerName',
        words: ['name', 'customer name', 'seller name', 'customer', 'seller'],
      ),
      // Its number, its two sides, or said that there is none: as the form.
      const TalkField(
        'sellerIdProof',
        words: ['id', 'id proof', 'id number', 'aadhaar'],
        choices: [kIdByPhoto, kNoId],
      ),
      TalkField(
        kIdPhotos,
        words: const ['id photo', 'id photos', 'id card', 'id picture'],
        photo: true,
        ask: editing == null && have['sellerIdProof'] != kNoId,
        canSkip: have['sellerIdProof'] != kIdByPhoto,
      ),
      TalkField(
        kSellerPhoto,
        words: const ['seller photo', 'seller picture', 'seller pic'],
        photo: true,
        ask: editing == null,
        canSkip: true,
      ),
      const TalkField('imei2', words: ['second imei', 'imei 2'], ask: false),
      const TalkField('sellerAltPhone', words: ['other number'], ask: false),
      const TalkField('sellerAddress', words: ['address'], ask: false),
      const TalkField('supplier', words: ['supplier'], ask: false),
      TalkField(
        kSendToRepair,
        words: const ['repair', 'send to repair', 'service'],
        // A phone with a fault: asked whether it goes to Repairs.
        ask:
            editing == null &&
            (dead ||
                have.entries.any(
                  (e) => e.key.startsWith(kCheckField) && _fault(e),
                )),
        canSkip: true,
      ),
      const TalkField('accessories', words: ['accessories'], ask: false),
      const TalkField('notes', words: ['note', 'notes'], ask: false),
      // Last, as on the form: the seller's word for all of it.
      TalkField(
        kSignature,
        words: const ['signature', 'sign'],
        sign: true,
        ask: editing == null,
      ),
    ];
  }

  @override
  List<Heard> read(String text, Map<String, String> have) =>
      _reader.read(text, have: have);

  @override
  Heard? answer(String field, String text, Map<String, String> have) {
    if (field == 'sellerIdProof') {
      if (text == kIdByPhoto || text == kNoId) return Heard(field, text);
      final said = plainWords(text).join(' ');
      if (_noIdSaid.hasMatch(said)) return Heard(field, kNoId);
      if (_byPhotoSaid.hasMatch(said)) return Heard(field, kIdByPhoto);
      final id = readIdProof(text);
      if (splitIdProof(id, kIdTypes).number.isEmpty) return null;
      return Heard(field, id);
    }
    return _reader.answer(field, text, have: have);
  }

  static final _noIdSaid = RegExp(
    r'^no$|\b(no id|dont have|not have|no card|without|no proof|nothing)\b',
  );
  static final _byPhotoSaid = RegExp(r'\b(photos?|pic|pics|picture|camera)\b');

  @override
  String problem(String field, String value, Map<String, String> have) {
    final n = num.tryParse(value);
    final price = num.tryParse(have['purchasePrice'] ?? '');
    return switch (field) {
      'ram' when !isRealSize(value, kRealRam) => kNoSuchSize,
      'rom' when !isRealSize(value, kRealStorage) => kNoSuchSize,
      'purchasePrice' when (n ?? 0) <= 0 => kNoPrice,
      'paidNow' when n != null && price != null && n > price => kPaidOver,
      // The price going under what is paid is the same mistake.
      'purchasePrice'
          when (num.tryParse(have['paidNow'] ?? '') ?? 0) > (n ?? 0) =>
        kPaidOver,
      'imei' ||
      'imei2' when value.length == 15 && !passesLuhn(value) => kBadImei,
      'imei' || 'imei2' when _stillHere(value) => kStillInShop,
      kPhonePhotos when splitPhotos(value).firstOrNull?.isEmpty ?? true =>
        kNeedFront,
      kIdPhotos
          when have['sellerIdProof'] == kIdByPhoto &&
              splitPhotos(value).where((p) => p.isNotEmpty).length < 2 =>
        kNeedBoth,
      'sellerIdProof' when value != kIdByPhoto && value != kNoId =>
        switch (splitIdProof(value, kIdTypes)) {
          (:final type, :final number) => idNumberProblem(type, number) ?? '',
        },
      'imei2' when value == have['imei'] => kSameNumber,
      'sellerAltPhone' when value == have['sellerPhone'] => kSameNumber,
      _ => '',
    };
  }

  bool _stillHere(String imei) {
    final before = memory.before(imei);
    return before != null && before.stillHere && before.id != editing?.id;
  }

  /// Allowed, but worth a second look before it goes in.
  @override
  Doubt? unsure(String field, String value, Map<String, String> have) {
    if (field == 'ram' || field == 'rom') {
      return memory.oddSize(
            have['brand'] ?? '',
            have['model'] ?? '',
            field,
            value,
          )
          ? Doubt.unusual
          : null;
    }
    final n = num.tryParse(value);
    if (n == null) return null;
    final price = num.tryParse(have['purchasePrice'] ?? '');
    if (field == 'askingPrice' && price != null && n <= price) {
      return Doubt.loss;
    }
    if (field == 'purchasePrice') {
      final before = memory.paidFor(
        have['brand'] ?? '',
        have['model'] ?? '',
        ram: have['ram'] ?? '',
        rom: have['rom'] ?? '',
      );
      if (before != null && (n > before.high * 2 || n < before.low / 2)) {
        return Doubt.unusual;
      }
    }
    return null;
  }

  @override
  num? suggestion(String field, Map<String, String> have) =>
      field != 'askingPrice'
      ? null
      : memory.soldFor(
          have['brand'] ?? '',
          have['model'] ?? '',
          ram: have['ram'] ?? '',
          rom: have['rom'] ?? '',
        );

  /// This very phone was here before: what is known of it fills the rest,
  /// once that is confirmed.
  @override
  KnownPhone? phone(String field, String value, Map<String, String> have) {
    if (field != 'imei') return null;
    final before = memory.before(value);
    if (before == null || before.stillHere) return null;
    final news = {
      for (final e in before.facts.entries)
        if ((have[e.key] ?? '') != e.value) e.key: e.value,
    };
    return news.isEmpty
        ? null
        : KnownPhone(facts: news, repaired: before.repaired);
  }

  @override
  KnownPerson? person(String field, String value) {
    if (field != 'sellerPhone') return null;
    for (final c in customers) {
      if (c.deleted || c.hidden || c.name.trim().isEmpty) continue;
      if (!samePhone(c.phone, value) && !samePhone(c.altPhone, value)) continue;
      return KnownPerson(
        id: c.id,
        name: c.name,
        phone: value,
        address: c.address,
        idNumber: c.idNumber,
        idPhotos: [
          for (final p in c.idPhotos)
            if (p.trim().isNotEmpty) p,
        ],
      );
    }
    return null;
  }

  @override
  Map<String, String> fromPerson(KnownPerson person) => {
    'sellerPhone': person.phone,
    kCustomerId: person.id,
    'sellerName': person.name,
    if (person.address.isNotEmpty) 'sellerAddress': person.address,
    if (person.idNumber.isNotEmpty) 'sellerIdProof': person.idNumber,
    // Both sides are on their record: the card is not photographed again.
    if (person.idPhotos.length > 1) kIdPhotos: joinPhotos(person.idPhotos),
  };

  @override
  Set<String> goesWith(String field) => switch (field) {
    // Another make is another phone; another number, another person.
    'brand' => const {'model'},
    'sellerPhone' || 'sellerName' => const {
      kCustomerId,
      'sellerAddress',
      'sellerIdProof',
      kIdText,
      kIdPhotos,
      kSellerPhoto,
      // Another person signs for themselves.
      kSignature,
      kAgreed,
      kIdSeen,
    },
    _ => const {},
  };

  /// Boxes a dead phone leaves open: said so, as the form's "Not sure".
  static const _unsure = ['model', 'ram', 'rom'];

  bool _onlySignLeft(Map<String, String> have) =>
      splitPhotos(have[kPhonePhotos]).firstOrNull?.isNotEmpty == true &&
      fields(have)
          .every((f) => !f.ask || f.canSkip || (have[f.key] ?? '').isNotEmpty);

  @override
  Map<String, Object?> draft(Map<String, String> have) {
    final price = have['purchasePrice'] ?? '';
    final months = int.tryParse(have[kWarranty] ?? '');
    final now = _now();
    return {
      for (final f in const [
        'brand', 'model', 'ram', 'rom', 'colour', 'imei', 'imei2', 'serial', //
        'batteryHealth', 'purchasePrice', 'askingPrice', 'sellerName',
        'sellerPhone', 'sellerAltPhone', 'sellerAddress',
        'splitCash', 'splitUpi', 'payNote', 'notes', 'accessories', 'cameIn',
        'payMethod', 'supplier',
      ])
        if ((have[f] ?? '').isNotEmpty) f: have[f],
      if (have['paidNow'] case final paid?)
        'paidNow': paid == kFull ? price : paid,
      if (months != null)
        kWarrantyExpiry: DateTime(
          now.year,
          now.month + months,
          now.day,
        ).toIso8601String().substring(0, 10),
      'conditionAnswers': {
        for (final e in have.entries)
          if (e.key.startsWith(kCheckField))
            e.key.substring(kCheckField.length): e.value == 'true',
      },
      if (have[kSendToRepair] == 'yes') 'sendToBench': true,
      if (isUntestable(have['cameIn'] ?? ''))
        'notSure': [
          for (final f in _unsure)
            if ((have[f] ?? '').isEmpty) f,
        ],
      ...switch (have['sellerIdProof']) {
        kNoId => const {'sellerHadNoId': true},
        kIdByPhoto || null => const <String, Object?>{},
        final number => {'sellerIdProof': number},
      },
      kIdText: ?have[kIdText],
      kSignature: ?have[kSignature],
      if (have[kAgreed] == 'yes') 'agreementAcceptedAt': now.toIso8601String(),
      if (have[kIdSeen] == 'yes') 'sellerIdVerified': true,
      'otherCosts': [
        for (final e in have.entries)
          if (e.key.startsWith(kCostField))
            RepairCost(
              description: e.key.substring(kCostField.length),
              amount: asAmount(e.value),
            ).toMap(),
      ],
      'handChecks': [
        for (final k in have.keys)
          if (k.startsWith(kCheckField)) k.substring(kCheckField.length),
      ],
      'sellerCustomerId': have[kCustomerId] ?? '',
      'purchasedAt': now.toIso8601String(),
      for (final f in const [kPhonePhotos, kIdPhotos])
        if (splitPhotos(have[f]) case final photos when photos.isNotEmpty)
          f: photos,
      if ((have[kSellerPhoto] ?? '').isNotEmpty)
        kSellerPhoto: have[kSellerPhoto],
      // Only the seller's word is left: the form opens on its Sign step (the
      // sixth), else at the start. Save checks every step either way.
      'step': _onlySignLeft(have) ? 5 : 0,
    };
  }
}

/// The photos, by the form's own names.
const String kPhonePhotos = 'photos';
const String kSellerPhoto = 'sellerPhoto';
const String kIdPhotos = 'idCardPhotos';

/// The seller's signature, a picture.
const String kSignature = 'sellerSignature';

/// The two ticks over it, `yes`.
const String kAgreed = 'agreed';
const String kIdSeen = 'idSeen';

/// Answers for the ID: photographed instead of typed, or there is none.
const String kIdByPhoto = 'idByPhoto';
const String kNoId = 'noId';

/// The words a scan read off the ID card.
const String kIdText = 'scannedIdText';

/// Photos were taken and the one that is a must was not.
const String kNeedFront = 'needFront';
const String kNeedBoth = 'needBoth';
const String kNeedPhoto = 'needPhoto';

/// The customer record that was confirmed.
const String kCustomerId = 'sellerCustomerId';

const String kNoPrice = 'noPrice';

/// "56GB ram": no phone has it; the real sizes are offered.
const String kNoSuchSize = 'noSuchSize';
const String kPaidOver = 'paidOver';
const String kBadImei = 'badImei';

/// Bought before and not sold yet.
const String kStillInShop = 'stillInShop';
const String kSameNumber = 'sameNumber';
