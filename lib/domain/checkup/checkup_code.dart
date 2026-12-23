/// THE CHECKUP SCANNED OFF THE PHONE
///
/// Checking a used phone by hand takes too long (owner, 2026-12-23), so the
/// French Mobiles app tests the phone by itself and shows a code; this app
/// scans it. The code carries the answers themselves: no internet, no server
/// between the two apps, and no IMEI or person in it.
///
/// `FMC1|a|Redmi|22101316UG|29704890|camF:p,camB:f,sim1:p,sim2:n`
///
/// Written by `lib/models/checkup_code.dart` in the French Mobiles app; both
/// have a test on the same sample.
///
/// The rules here:
/// - **Not checked is never a pass.** It stays for a person to look at.
/// - What a person tapped is never written over.
/// - A line about two parts passes only when both did.
library;

import '../inventory/condition_grade.dart';
import '../service/order_validation.dart' show kDefaultPreDeliveryChecklist;
import '../settings/option_set.dart';

enum PartAnswer { works, broken, notChecked }

/// Each part of a phone the checkup answers for. [code] is its name in the
/// code; never change one.
enum PhonePart {
  touch('touch'),
  frontCamera('camF'),
  backCamera('camB'),
  flashlight('torch'),
  loudspeaker('spk'),
  earpiece('ear'),
  microphone('mic'),
  wifi('wifi'),
  bluetooth('bt'),
  mobileData('data'),
  sim1('sim1'),
  sim2('sim2'),
  chargingPort('port'),
  unlock('bio'),
  volumeButtons('vol'),
  powerButton('pow'),
  muteSwitch('mute'),
  proximity('prox');

  const PhonePart(this.code);

  final String code;
}

/// What a scanned code turned out to be.
enum CodeKind { checkup, newer, other }

class PhoneCheckup {
  const PhoneCheckup({
    required this.code,
    required this.apple,
    required this.brand,
    required this.model,
    required this.checkedAt,
    required this.parts,
  });

  /// As it was scanned: what a draft keeps.
  final String code;

  /// An iPhone, or not; null when the phone did not say.
  final bool? apple;
  final String brand;
  final String model;
  final DateTime checkedAt;
  final Map<PhonePart, PartAnswer> parts;

  /// "Redmi 22101316UG", "iPhone 13".
  String get name =>
      apple == true || model.toLowerCase().startsWith(brand.toLowerCase())
      ? (model.isEmpty ? brand : model)
      : [brand, model].where((s) => s.isNotEmpty).join(' ');

  PartAnswer of(PhonePart part) => parts[part] ?? PartAnswer.notChecked;

  static CodeKind kindOf(String raw) {
    final code = raw.trim();
    if (parse(code) != null) return CodeKind.checkup;
    return RegExp(r'^FMC([2-9]|\d{2,})\|').hasMatch(code)
        ? CodeKind.newer
        : CodeKind.other;
  }

  /// Null for anything that is not a whole checkup code. A part or an answer
  /// this app does not know is left out, which reads as not checked.
  static PhoneCheckup? parse(String raw) {
    final code = raw.trim();
    final bits = code.split('|');
    if (bits.length != 6 || bits.first != 'FMC1') return null;
    final minutes = int.tryParse(bits[4]);
    // The last minute a DateTime can hold is far past this.
    if (minutes == null || minutes <= 0 || minutes > 100000000) return null;
    final byCode = {for (final p in PhonePart.values) p.code: p};
    final parts = <PhonePart, PartAnswer>{};
    for (final pair in bits[5].split(',')) {
      final at = pair.indexOf(':');
      if (at < 0) continue;
      final part = byCode[pair.substring(0, at)];
      final answer = switch (pair.substring(at + 1)) {
        'p' => PartAnswer.works,
        'f' => PartAnswer.broken,
        'n' => PartAnswer.notChecked,
        _ => null,
      };
      if (part != null && answer != null) parts[part] = answer;
    }
    if (parts.isEmpty) return null;
    return PhoneCheckup(
      code: code,
      apple: switch (bits[1]) {
        'i' => true,
        'a' => false,
        _ => null,
      },
      brand: bits[2].trim(),
      model: bits[3].trim(),
      checkedAt: DateTime.fromMillisecondsSinceEpoch(
        minutes * 60000,
        isUtc: true,
      ).toLocal(),
      parts: parts,
    );
  }
}

/// Why the shop is asked whether it scanned the right phone.
enum CheckupDoubt {
  /// An iPhone's checkup on another make's form, or the other way round.
  otherKind,

  /// The names differ. Often only a sales code ("SM-A546E" for a Galaxy
  /// A54), so it is a question, not a refusal.
  otherName,

  /// Checked more than a day ago.
  old,
}

CheckupDoubt? doubtAbout(
  PhoneCheckup checkup, {
  required String brand,
  required String model,
  required DateTime now,
}) {
  String plain(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  String bare(String s, String brand) {
    var out = plain(s);
    for (final b in [plain(brand), 'apple', 'iphone']) {
      if (b.isNotEmpty && out.startsWith(b)) out = out.substring(b.length);
    }
    return out;
  }

  if (brand.trim().isNotEmpty || model.trim().isNotEmpty) {
    final formApple =
        isApple(brand) || plain('$brand$model').contains('iphone');
    if (brand.trim().isNotEmpty &&
        checkup.apple != null &&
        checkup.apple != formApple) {
      return CheckupDoubt.otherKind;
    }
    if (model.trim().isNotEmpty &&
        bare(model, brand) != bare(checkup.model, checkup.brand)) {
      return CheckupDoubt.otherName;
    }
  }
  return now.difference(checkup.checkedAt) > const Duration(days: 1)
      ? CheckupDoubt.old
      : null;
}

// ── Buy phone: the condition checks ──────────────────────────────────────

/// Which part answers a condition check. Those not here (the look of the
/// display, damage, iCloud, the SD slot...) are for a person's eyes. "SIM
/// Slot" of an iPhone too: it never says which SIM is the card.
const Map<String, PhonePart> kConditionParts = {
  'front_camera': PhonePart.frontCamera,
  'rear_camera': PhonePart.backCamera,
  'earpiece': PhonePart.earpiece,
  'loudspeaker': PhonePart.loudspeaker,
  'microphone': PhonePart.microphone,
  'mobile_data': PhonePart.mobileData,
  'bluetooth': PhonePart.bluetooth,
  'wifi': PhonePart.wifi,
  'power_button': PhonePart.powerButton,
  'volume_buttons': PhonePart.volumeButtons,
  'mute_switch': PhonePart.muteSwitch,
  'lightning_port': PhonePart.chargingPort,
  'charging_port': PhonePart.chargingPort,
  'sim_slot_1': PhonePart.sim1,
  'sim_slot_2': PhonePart.sim2,
  'flashlight': PhonePart.flashlight,
  'proximity_sensor': PhonePart.proximity,
  'face_touch_id': PhonePart.unlock,
  // The Android test uses the fingerprint sensor itself, never the face.
  'fingerprint': PhonePart.unlock,
};

/// What the checkup says about each check of [checklist], those it cannot
/// say left out. True is a pass.
Map<String, bool> conditionFrom(
  PhoneCheckup checkup, {
  required List<ConditionItem> checklist,
}) => {
  for (final item in checklist)
    if (kConditionParts[item.key] case final part?)
      if (checkup.of(part) != PartAnswer.notChecked)
        item.key: checkup.of(part) == PartAnswer.works,
};

// ── Hand-over: the pre-delivery checklist ────────────────────────────────

/// What may tick a line of the shop's own checklist. [name] is what is
/// saved; never rename one.
enum HandOverTest {
  byHand([]),
  touch([PhonePart.touch]),
  cameras([PhonePart.frontCamera, PhonePart.backCamera]),
  sound([PhonePart.loudspeaker, PhonePart.earpiece]),
  microphone([PhonePart.microphone]),
  wifiBluetooth([PhonePart.wifi, PhonePart.bluetooth]),
  mobileData([PhonePart.mobileData]),
  sims([PhonePart.sim1, PhonePart.sim2]),
  charging([PhonePart.chargingPort]),
  unlock([PhonePart.unlock]),
  buttons([PhonePart.volumeButtons, PhonePart.powerButton]),
  flashlight([PhonePart.flashlight]),
  proximity([PhonePart.proximity]);

  const HandOverTest(this.parts);

  final List<PhonePart> parts;
}

/// The usual list's own tests. A line the shop wrote itself is by hand until
/// a test is picked for it in Settings.
final Map<String, HandOverTest> _usualTests = () {
  const byLine = {
    'Touch working across the screen': HandOverTest.touch,
    'Charging tested': HandOverTest.charging,
    'Both SIM slots register': HandOverTest.sims,
    'Wi-Fi and Bluetooth': HandOverTest.wifiBluetooth,
    'Speaker and earpiece': HandOverTest.sound,
    'Microphone': HandOverTest.microphone,
    'Front and rear camera': HandOverTest.cameras,
    'Fingerprint / face unlock': HandOverTest.unlock,
  };
  assert(byLine.keys.every(kDefaultPreDeliveryChecklist.contains));
  return {for (final e in byLine.entries) normalizeOption(e.key): e.value};
}();

/// The test for a checklist line: the one picked in Settings ([picked], by
/// line), else the usual one.
HandOverTest handOverTestFor(String line, Map<String, String> picked) {
  final key = normalizeOption(line);
  return HandOverTest.values.asNameMap()[picked[key]] ??
      _usualTests[key] ??
      HandOverTest.byHand;
}

/// What the checkup found for one checklist line.
class HandOverFinding {
  const HandOverFinding({required this.broken, required this.notChecked});

  final List<PhonePart> broken;
  final List<PhonePart> notChecked;

  /// Every part of the line works: it may be ticked.
  bool get passed => broken.isEmpty && notChecked.isEmpty;
}

/// Null for a line checked by hand.
HandOverFinding? handOverFinding(PhoneCheckup checkup, HandOverTest test) =>
    test.parts.isEmpty
    ? null
    : HandOverFinding(
        broken: [
          for (final p in test.parts)
            if (checkup.of(p) == PartAnswer.broken) p,
        ],
        notChecked: [
          for (final p in test.parts)
            if (checkup.of(p) == PartAnswer.notChecked) p,
        ],
      );
