/// CHECKING A PHONE WITH THE LAPTOP (fmcheck)
///
/// fmcheck reads a phone over USB: its locks, IMEI, model, storage, RAM and
/// battery. A checkup starts in this app, which gets a six-digit code; staff
/// type it on the laptop, and the result comes back here. The result lives in
/// its own project (`fm-device-checkup`) and is never copied into the shop's
/// records: a form keeps the checkup's id and the values it used.
///
/// Two rules run through this file:
///
/// - **"The phone would not say" is never a pass.** An unread check is left
///   for a person, and named, because the condition checklist starts every
///   line as passed and would otherwise read as "no lock".
/// - **A measured value never replaces a typed one.** It fills an empty box;
///   when it disagrees, the form says so and the person chooses.
///
/// The other side's contract is `docs/MANAGEMENT_APP_INTEGRATION.md` in the
/// device-checkup repository.
library;

import '../devices/tac_registry.dart';
import '../inventory/imei.dart';
import '../inventory/second_hand_device.dart' show batteryPercent;
import '../settings/option_set.dart';

/// Which screen started the checkup. [name] is what the server is sent.
enum CheckupPurpose { buy, predelivery, repair }

/// How far a checkup has got.
enum CheckupStage { open, claimed, submitted }

/// The code to type on the laptop.
class CheckupTicket {
  const CheckupTicket({
    required this.sessionId,
    required this.code,
    required this.expiresAt,
  });

  final String sessionId;
  final String code;
  final DateTime expiresAt;

  /// "482913" as "482 913", to read across a counter.
  String get spacedCode =>
      code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;

  static CheckupTicket? tryParse(Object? raw) {
    final map = _map(raw);
    final id = _text(map['sessionId']);
    final code = _text(map['code']);
    final expires = _time(map['expiresAt']);
    if (id == null || code == null || expires == null) return null;
    return CheckupTicket(sessionId: id, code: code, expiresAt: expires);
  }
}

/// A checkup as the server has it now.
class CheckupSession {
  const CheckupSession({
    required this.sessionId,
    required this.stage,
    this.codeExpiresAt,
    this.laptop = '',
    this.result,
  });

  final String sessionId;
  final CheckupStage stage;
  final DateTime? codeExpiresAt;

  /// The laptop that took the code; empty until one has.
  final String laptop;
  final CheckupResult? result;

  /// The code ran out with nobody having typed it. Once a laptop has it, the
  /// code's own time no longer matters.
  bool codeExpired(DateTime now) =>
      stage == CheckupStage.open &&
      codeExpiresAt != null &&
      !now.isBefore(codeExpiresAt!);

  static CheckupSession? tryParse(Object? raw) {
    final map = _map(raw);
    final id = _text(map['sessionId']);
    final stage = _named(CheckupStage.values, map['status']);
    if (id == null || stage == null) return null;
    return CheckupSession(
      sessionId: id,
      stage: stage,
      codeExpiresAt: _time(map['codeExpiresAt']),
      laptop: _text(_map(map['client'])['hostname']) ?? '',
      result: map['result'] is Map
          ? CheckupResult.fromMap(_map(map['result']))
          : null,
    );
  }
}

enum FindingStatus { pass, fail, warn, info, unknown }

/// One thing fmcheck read, or tried to.
class CheckupFinding {
  const CheckupFinding({
    required this.key,
    required this.label,
    required this.status,
    this.value,
    this.detail = '',
    this.group = '',
    this.blocking = false,
  });

  final String key;
  final String label;
  final FindingStatus status;
  final String? value;

  /// Written for staff by fmcheck.
  final String detail;
  final String group;

  /// One of the lock checks.
  final bool blocking;

  bool get isLock => blocking && status == FindingStatus.fail;

  static CheckupFinding? tryParse(Object? raw) {
    final map = _map(raw);
    final key = _text(map['key']);
    if (key == null) return null;
    return CheckupFinding(
      key: key,
      label: _text(map['label']) ?? key,
      // A status this app does not know was not understood: not a pass.
      status:
          _named(FindingStatus.values, map['status']) ?? FindingStatus.unknown,
      value: _text(map['value']),
      detail: _text(map['detail']) ?? '',
      group: _text(map['group']) ?? '',
      blocking: map['blocking'] == true,
    );
  }
}

/// The lock checks fmcheck knows: each one can take a phone away from whoever
/// bought it.
const String kGoogleLock = 'google_account';
const String kBrandLock = 'vendor_account';
const String kCompanyLock = 'device_owner';
const String kFindMyLock = 'find_my';
const String kSupervisedLock = 'supervised';
const Set<String> kLockKeys = {
  kGoogleLock,
  kBrandLock,
  kCompanyLock,
  kFindMyLock,
  kSupervisedLock,
};

enum CheckupVerdict {
  /// A lock was found.
  blocked,

  /// A lock check could not be read: a person must look.
  check,

  /// No locks, but warnings worth reading.
  attention,

  clear,
}

class CheckupResult {
  const CheckupResult({
    required this.apple,
    required this.title,
    required this.verdict,
    required this.verdictText,
    required this.findings,
  });

  final bool apple;
  final String title;
  final CheckupVerdict verdict;
  final String verdictText;
  final List<CheckupFinding> findings;

  CheckupFinding? finding(String key) {
    for (final f in findings) {
      if (f.key == key) return f;
    }
    return null;
  }

  /// What a finding read, or null when the phone would not say.
  String? measured(String key) {
    final f = finding(key);
    return f == null || f.status == FindingStatus.unknown ? null : f.value;
  }

  List<CheckupFinding> get locks => [
    for (final f in findings)
      if (f.isLock) f,
  ];

  /// Lock checks the phone would not answer.
  List<CheckupFinding> get unreadLocks => [
    for (final f in findings)
      if ((f.blocking || kLockKeys.contains(f.key)) &&
          f.status == FindingStatus.unknown)
        f,
  ];

  /// "No locks" may be said: something was asked about them, every answer
  /// was read, and none is a lock.
  bool get locksClear =>
      locks.isEmpty &&
      unreadLocks.isEmpty &&
      findings.any((f) => f.blocking && f.status == FindingStatus.pass);

  factory CheckupResult.fromMap(Map<String, Object?> map) {
    final verdict = _map(map['verdict']);
    final raw = map['findings'];
    return CheckupResult(
      apple: map['platform'] == 'ios',
      title: _text(map['title']) ?? '',
      // An unknown verdict is "a person must check", never "clear".
      verdict:
          _named(CheckupVerdict.values, verdict['code']) ??
          CheckupVerdict.check,
      verdictText: _text(verdict['text']) ?? '',
      findings: [
        if (raw is Iterable)
          for (final f in raw) ?CheckupFinding.tryParse(f),
      ],
    );
  }
}

/// What a result may put into the buy form.
class CheckupFill {
  const CheckupFill({
    required this.fields,
    required this.measured,
    required this.differs,
    required this.answers,
    required this.askStaff,
    this.read = const {},
  });

  /// Everything fmcheck read for the form's boxes, whatever is in them.
  final Map<String, String> read;

  /// Values for empty boxes, by the form's own field key.
  final Map<String, String> fields;

  /// Every box that holds (or will hold) what fmcheck read: the filled ones
  /// and those already typed the same.
  final Set<String> measured;

  /// Boxes holding something else, with what fmcheck read.
  final Map<String, String> differs;

  /// Condition answers, in the checklist's terms: true is passed.
  final Map<String, bool> answers;

  /// Checklist keys fmcheck could not read, for a person to answer.
  final Set<String> askStaff;
}

/// Plans the buy form's values. [current] is what the boxes hold now.
CheckupFill planBuyFill(
  CheckupResult result, {
  Map<String, String> current = const {},
  Iterable<String> shopBrands = const [],
}) {
  final (brand, model) = _brandAndModel(result, shopBrands);
  String? imei(String key) {
    final n = normalizeImei(result.measured(key));
    return looksLikeImei(n) ? n : null;
  }

  final read = <String, String?>{
    'brand': brand,
    'model': model,
    'ram': _size(result.measured('ram')),
    'rom': _size(result.measured('storage')),
    'imei': imei('imei_1'),
    'imei2': imei('imei_2'),
    'serial': result.measured('serial_number'),
    'batteryHealth': batteryPercent(result.measured('battery_health'))
        ?.toString(),
  };

  final fields = <String, String>{};
  final measured = <String>{};
  final differs = <String, String>{};
  for (final MapEntry(:key, :value) in read.entries) {
    if (value == null || value.isEmpty) continue;
    final typed = (current[key] ?? '').trim();
    if (typed.isEmpty) {
      fields[key] = value;
      measured.add(key);
    } else if (_same(key, typed, value)) {
      measured.add(key);
    } else {
      differs[key] = value;
    }
  }

  final answers = <String, bool>{};
  final askStaff = <String>{};
  if (result.apple) {
    switch (result.finding('find_my')?.status) {
      case FindingStatus.fail:
        answers['icloud_lock'] = false;
      case FindingStatus.pass:
        answers['icloud_lock'] = true;
      default:
        askStaff.add('icloud_lock');
    }
  }
  return CheckupFill(
    fields: fields,
    measured: measured,
    differs: differs,
    answers: answers,
    askStaff: askStaff,
    read: {
      for (final MapEntry(:key, :value) in read.entries)
        if (value != null && value.isNotEmpty) key: value,
    },
  );
}

/// A lock the laptop found, as the form keeps it.
class PhoneLock {
  const PhoneLock(this.key, {this.value = ''});

  /// One of [kLockKeys], or one this app does not know yet.
  final String key;

  /// Whose it is, as fmcheck masks it ("r***@gmail.com").
  final String value;

  Map<String, Object?> toMap() => {'key': key, 'value': value};

  static PhoneLock? tryParse(Object? raw) {
    final map = _map(raw);
    final key = _text(map['key']);
    return key == null
        ? null
        : PhoneLock(key, value: _text(map['value']) ?? '');
  }
}

/// The locks on a phone after a check, when [before] were found earlier.
///
/// One goes only when the new check says it is gone: a lock the phone would
/// not answer about this time is still there as far as anybody knows.
List<PhoneLock> locksAfter(CheckupResult result, List<PhoneLock> before) => [
  for (final f in result.locks) PhoneLock(f.key, value: f.value ?? ''),
  for (final l in before)
    if (switch (result.finding(l.key)?.status) {
      null || FindingStatus.unknown => true,
      _ => false,
    })
      l,
];

/// What a result says about a phone taken in for repair, by the form's own
/// field key. Only what the phone did say.
///
/// Its locks are left out on purpose: a customer's phone is signed in to
/// their own account and goes back to them, so that is no warning here.
Map<String, String> repairReadings(
  CheckupResult result, {
  Iterable<String> shopBrands = const [],
}) {
  final (brand, model) = _brandAndModel(result, shopBrands);
  final imei = normalizeImei(result.measured('imei_1'));
  final read = <String, String?>{
    'brand': brand,
    'model': model,
    'ram': _size(result.measured('ram')),
    'storage': _size(result.measured('storage')),
    'imei': looksLikeImei(imei) ? imei : null,
    'serial': result.measured('serial_number'),
  };
  return {
    for (final MapEntry(:key, :value) in read.entries)
      if (value != null && value.isNotEmpty) key: value,
  };
}

/// Whether a box holds what was [read], however it is spelled.
bool sameReading(String key, String typed, String read) =>
    typed.trim().isNotEmpty && _same(key, typed, read);

bool _same(String key, String typed, String read) => switch (key) {
  'imei' || 'imei2' => normalizeImei(typed) == read,
  'batteryHealth' => batteryPercent(typed)?.toString() == read,
  'ram' || 'rom' || 'storage' => _size(typed) == read,
  _ => normalizeOption(typed) == normalizeOption(read),
};

/// "128 GB" as the shop's lists spell it: "128GB".
String? _size(String? raw) => raw?.replaceAll(RegExp(r'\s+'), '').toUpperCase();

(String?, String?) _brandAndModel(
  CheckupResult result,
  Iterable<String> shopBrands,
) {
  final name = result.measured('model_name');
  String shopSpelling(String brand) => shopBrands.firstWhere(
    (b) => normalizeOption(b) == normalizeOption(brand),
    orElse: () => brand,
  );
  if (result.apple) {
    // "iPhone99,1" is a part code fmcheck has no name for yet.
    final known = name != null && !name.contains(',');
    return (shopSpelling('Apple'), known ? name : null);
  }
  final words = (name ?? '').split(RegExp(r'\s+'));
  if (words.length < 2) return (null, null);
  return (shopSpelling(tidyBrand(words.first)), words.skip(1).join(' '));
}

Map<String, Object?> _map(Object? raw) =>
    raw is Map ? {for (final e in raw.entries) '${e.key}': e.value} : const {};

String? _text(Object? raw) {
  final text = raw == null ? '' : '$raw'.trim();
  return text.isEmpty ? null : text;
}

DateTime? _time(Object? raw) =>
    raw is num ? DateTime.fromMillisecondsSinceEpoch(raw.toInt()) : null;

T? _named<T extends Enum>(List<T> values, Object? raw) {
  for (final v in values) {
    if (v.name == raw) return v;
  }
  return null;
}
