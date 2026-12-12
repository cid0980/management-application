/// THE SHOP'S ATTENDANCE RULES
///
/// Every one is the owner's choice, and every one is off until they set it:
/// a shop that only wants "who came in, when" sets nothing. Stored at
/// `shops/{shop}/attendanceRules/current`. See docs/ATTENDANCE_DESIGN.md.
library;

import '../inventory/purchase_costing.dart' show asAmount;

/// What a late mark costs.
enum LateRule {
  /// Marked, nothing taken.
  none,

  /// A fixed amount off the month's pay for each late mark.
  amount,

  /// Every [AttendanceRules.lateCount] late marks count as half a day off.
  halfDayAfter,
}

/// What the owner has not set yet that a punch needs.
enum PunchSetup {
  /// The shop's spot, with the location check on: a punch is only real if it
  /// is made at the shop.
  location,

  /// Opening and closing time: without them nobody can be late or work
  /// overtime, so a punch means nothing.
  hours,

  /// The person's pay (monthly, daily or hourly): a punch with no pay behind
  /// it cannot become a salary.
  pay,
}

/// What must still be set before [PunchSetup]-gated punching works. Empty:
/// ready. [needsPay] is true for staff (the owner is not paid a salary),
/// [payRate] is the staff member's rate (0 or less = not set).
List<PunchSetup> punchSetupGaps(
  AttendanceRules rules, {
  bool needsPay = false,
  num payRate = 0,
}) => [
  if (!rules.checksLocation) PunchSetup.location,
  if (rules.opensMinute == null || rules.closesMinute == null) PunchSetup.hours,
  if (needsPay && payRate <= 0) PunchSetup.pay,
];

/// Whether a day from [opensAt] to [closesAt] ("HH:mm") can be counted:
/// either is not set yet, or the closing is after the opening. Closing at or
/// before opening would start overtime at the punch-in, so every hour of
/// every day would be paid as overtime.
bool hoursInOrder(String opensAt, String closesAt) {
  final o = AttendanceRules.minutesOf(opensAt);
  final c = AttendanceRules.minutesOf(closesAt);
  return o == null || c == null || c > o;
}

/// How a monthly salary is split into a day's pay (Phase 2).
enum PayDays { d26, d30, month }

class AttendanceRules {
  const AttendanceRules({
    this.off = false,
    this.locationCheck = false,
    this.shopLat,
    this.shopLng,
    this.radiusM = 100,
    this.opensAt = '',
    this.closesAt = '',
    this.graceMin = 0,
    this.lateRule = LateRule.none,
    this.lateAmount = 0,
    this.lateCount = 3,
    this.halfDayHours = 0,
    this.weeklyOff = const [],
    this.overtimePerHour = 0,
    this.payDays = PayDays.d30,
  });

  /// The shop owner switched attendance off (Settings > Attendance). On by
  /// default for every shop: no switch to flip in the console (owner's
  /// choice, 1 Dec 2026).
  final bool off;

  /// Refuse a punch outside the shop (needs [shopLat]/[shopLng]).
  final bool locationCheck;
  final double? shopLat;
  final double? shopLng;

  /// How far from the shop a punch may be, in metres.
  final int radiusM;

  /// "HH:mm", or empty for "not set" (then nobody is ever late).
  final String opensAt;

  /// "HH:mm", or empty (then no overtime is counted).
  final String closesAt;

  /// Minutes after opening that are not late.
  final int graceMin;

  final LateRule lateRule;
  final num lateAmount;
  final int lateCount;

  /// A worked day shorter than this is half a day; 0 = off.
  final num halfDayHours;

  /// Days off, 1 = Monday … 7 = Sunday (DateTime.weekday).
  final List<int> weeklyOff;

  /// ₹ an hour worked after [closesAt]; 0 = no overtime.
  final num overtimePerHour;

  final PayDays payDays;

  bool get hasShopSpot => shopLat != null && shopLng != null;

  /// The location check is only real once the shop's spot is set.
  bool get checksLocation => locationCheck && hasShopSpot;

  /// Minutes after midnight for an "HH:mm", or null when not set / unreadable.
  static int? minutesOf(String hhmm) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hhmm.trim());
    if (m == null) return null;
    final h = int.parse(m[1]!);
    final min = int.parse(m[2]!);
    if (h > 23 || min > 59) return null;
    return h * 60 + min;
  }

  int? get opensMinute => minutesOf(opensAt);
  int? get closesMinute => minutesOf(closesAt);

  AttendanceRules copyWith({
    bool? off,
    bool? locationCheck,
    double? shopLat,
    double? shopLng,
    int? radiusM,
    String? opensAt,
    String? closesAt,
    int? graceMin,
    LateRule? lateRule,
    num? lateAmount,
    int? lateCount,
    num? halfDayHours,
    List<int>? weeklyOff,
    num? overtimePerHour,
    PayDays? payDays,
  }) => AttendanceRules(
    off: off ?? this.off,
    locationCheck: locationCheck ?? this.locationCheck,
    shopLat: shopLat ?? this.shopLat,
    shopLng: shopLng ?? this.shopLng,
    radiusM: radiusM ?? this.radiusM,
    opensAt: opensAt ?? this.opensAt,
    closesAt: closesAt ?? this.closesAt,
    graceMin: graceMin ?? this.graceMin,
    lateRule: lateRule ?? this.lateRule,
    lateAmount: lateAmount ?? this.lateAmount,
    lateCount: lateCount ?? this.lateCount,
    halfDayHours: halfDayHours ?? this.halfDayHours,
    weeklyOff: weeklyOff ?? this.weeklyOff,
    overtimePerHour: overtimePerHour ?? this.overtimePerHour,
    payDays: payDays ?? this.payDays,
  );

  static AttendanceRules fromMap(Map<String, Object?> m) {
    int i(Object? v, int fallback) =>
        v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? fallback;
    double? d(Object? v) => v is num ? v.toDouble() : null;
    return AttendanceRules(
      off: m['off'] == true,
      locationCheck: m['locationCheck'] == true,
      shopLat: d(m['shopLat']),
      shopLng: d(m['shopLng']),
      radiusM: i(m['radiusM'], 100).clamp(10, 5000),
      opensAt: (m['opensAt'] ?? '').toString(),
      closesAt: (m['closesAt'] ?? '').toString(),
      graceMin: i(m['graceMin'], 0).clamp(0, 240),
      lateRule: LateRule.values.firstWhere(
        (r) => r.name == m['lateRule'],
        orElse: () => LateRule.none,
      ),
      lateAmount: asAmount(m['lateAmount']),
      lateCount: i(m['lateCount'], 3).clamp(1, 31),
      halfDayHours: asAmount(m['halfDayHours']),
      weeklyOff: m['weeklyOff'] is Iterable
          ? [
              for (final v in m['weeklyOff'] as Iterable)
                if (v is num && v >= 1 && v <= 7) v.toInt(),
            ]
          : const [],
      overtimePerHour: asAmount(m['overtimePerHour']),
      payDays: switch (m['payDays']) {
        '26' => PayDays.d26,
        'month' => PayDays.month,
        _ => PayDays.d30,
      },
    );
  }

  Map<String, Object?> toMap() => {
    'off': off,
    'locationCheck': locationCheck,
    'shopLat': shopLat,
    'shopLng': shopLng,
    'radiusM': radiusM,
    'opensAt': opensAt,
    'closesAt': closesAt,
    'graceMin': graceMin,
    'lateRule': lateRule.name,
    'lateAmount': lateAmount,
    'lateCount': lateCount,
    'halfDayHours': halfDayHours,
    'weeklyOff': weeklyOff,
    'overtimePerHour': overtimePerHour,
    'payDays': switch (payDays) {
      PayDays.d26 => '26',
      PayDays.d30 => '30',
      PayDays.month => 'month',
    },
  };
}
