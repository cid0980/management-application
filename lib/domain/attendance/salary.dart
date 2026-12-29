/// SALARY FROM ATTENDANCE (phase 2, docs/ATTENDANCE_DESIGN.md)
///
/// The month's pay = the days or hours worked at the person's rate, less a
/// late deduction, plus overtime, less advances in the month, plus or minus
/// the owner's own lines. Saved with the rate and rules it used, so a rate
/// changed later never changes a month already worked out.
///
/// **A person's pay carries their own hours.** Not everybody in a shop keeps
/// the shop's hours: one comes at 9 and leaves at 6, another 11 to 9. So
/// next to the pay the owner may set when THIS person punches in, when their
/// day ends, and how short a day is a half day. Each one left empty is the
/// shop's (Settings > Attendance). [PayRate.rulesFor] puts them in place, and
/// every sum that reads a person's punches (the month sheet, the salary, the
/// payslip, "late by" on the team list, the punch button's set-up check) asks
/// it, so the same day is never late on one screen and on time on another.
library;

import 'dart:math' as math;

import '../common/dates.dart';
import '../common/money.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import '../shops/membership.dart';
import 'attendance_rules.dart';
import 'day_sheet.dart';
import '../sales/payment_methods.dart';

enum PayBasis { monthly, daily, hourly }

class PayRate {
  const PayRate({
    required this.uid,
    required this.basis,
    required this.rate,
    this.from,
    this.overtimePerHour,
    this.startsAt = '',
    this.endsAt = '',
    this.halfDayHours,
    this.leaveDays,
  });

  final String uid;
  final PayBasis basis;

  /// The days the owner marked as leave, as "2026-12-03". A leave day is not
  /// counted as absent, so it is not taken off a monthly salary; a daily or
  /// hourly pay still pays only the days worked. Null means "not given":
  /// saving the pay keeps the leave already marked (the pay sheet never
  /// carries it). An empty list clears it.
  final List<String>? leaveDays;

  /// [leaveDays], never null.
  List<String> get leave => leaveDays ?? const [];

  /// The leave days as dates, for [monthSummary].
  Set<DateTime> get leaveDates => {
    for (final d in leave)
      if (DateTime.tryParse(d) case final t?) DateTime(t.year, t.month, t.day),
  };

  /// This pay with [days] as its leave (null: keep whatever is saved).
  PayRate withLeave(List<String>? days) => PayRate(
    uid: uid,
    basis: basis,
    rate: rate,
    from: from,
    overtimePerHour: overtimePerHour,
    startsAt: startsAt,
    endsAt: endsAt,
    halfDayHours: halfDayHours,
    leaveDays: days,
  );

  /// How a day is written in [leaveDays].
  static String leaveKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final num rate;
  final DateTime? from;

  /// ₹ an hour for work after closing time, for THIS person. Null: the
  /// shop's overtime rate (Settings > Attendance) applies to them.
  final num? overtimePerHour;

  /// "HH:mm" this person is due in (late after it, with the shop's grace
  /// minutes). Empty: the shop's opening time.
  final String startsAt;

  /// "HH:mm" this person's day ends (overtime counts after it). Empty: the
  /// shop's closing time.
  final String endsAt;

  /// A worked day shorter than this many hours is half a day for this
  /// person; 0 = never a half day. Null: the shop's rule.
  final num? halfDayHours;

  /// What an overtime hour pays this person.
  num overtimeRate(AttendanceRules shop) =>
      overtimePerHour ?? shop.overtimePerHour;

  /// Whether any of the person's own hours is set (else the shop's apply).
  bool get hasOwnHours =>
      startsAt.isNotEmpty || endsAt.isNotEmpty || halfDayHours != null;

  /// The shop's [shop] rules with this person's own hours in their place.
  /// Grace minutes, the late rule, weekly days off and how a month is split
  /// stay the shop's: they are how the shop is run, not one person's terms.
  AttendanceRules rulesFor(AttendanceRules shop) => shop.copyWith(
    opensAt: AttendanceRules.minutesOf(startsAt) == null ? null : startsAt,
    closesAt: AttendanceRules.minutesOf(endsAt) == null ? null : endsAt,
    halfDayHours: halfDayHours,
  );

  /// The same terms for somebody else: pay set on an invite becomes the
  /// joining person's own.
  PayRate copyFor(String uid) => PayRate(
    uid: uid,
    basis: basis,
    rate: rate,
    from: from,
    overtimePerHour: overtimePerHour,
    startsAt: startsAt,
    endsAt: endsAt,
    halfDayHours: halfDayHours,
    leaveDays: leaveDays,
  );

  static PayRate fromMap(String uid, Map<String, Object?> m) {
    // A time that cannot be read is "not set", never a wrong time.
    String hhmm(Object? v) {
      final t = (v ?? '').toString().trim();
      return AttendanceRules.minutesOf(t) == null ? '' : t;
    }

    return PayRate(
      uid: uid,
      basis: PayBasis.values.firstWhere(
        (b) => b.name == m['basis'],
        orElse: () => PayBasis.monthly,
      ),
      rate: asAmount(m['rate']),
      from: normalizeDate(m['from']),
      overtimePerHour: m['overtimePerHour'] == null
          ? null
          : asAmount(m['overtimePerHour']),
      startsAt: hhmm(m['startsAt']),
      endsAt: hhmm(m['endsAt']),
      halfDayHours: m['halfDayHours'] == null
          ? null
          : asAmount(m['halfDayHours']),
      leaveDays: m['leaveDays'] is Iterable
          ? [for (final d in m['leaveDays'] as Iterable) d.toString()]
          : const [],
    );
  }

  Map<String, Object?> toMap() => {
    'basis': basis.name,
    'rate': rate,
    'from': from?.toIso8601String(),
    // Written always so a save can go back to the shop's rate (null).
    'overtimePerHour': overtimePerHour,
    // The same: empty or null goes back to the shop's.
    'startsAt': startsAt,
    'endsAt': endsAt,
    'halfDayHours': halfDayHours,
    if (leave.isNotEmpty) 'leaveDays': leave,
  };
}

/// The rules one person's punches are read with: the shop's, with their own
/// hours from [rate] in place (the shop's alone when no pay is set).
AttendanceRules rulesForPerson(AttendanceRules shop, PayRate? rate) =>
    rate == null ? shop : rate.rulesFor(shop);

/// Why a person's pay and hours cannot be saved as typed.
enum PayTermsProblem {
  /// No amount, or 0.
  noAmount,

  /// The day ends at or before it starts (the shop's times filling in what
  /// the person's own leave empty). Overtime would then start at the punch
  /// in, and every hour would be overtime.
  endsBeforeStart,

  /// The half day is as long as the whole day or longer: every full day
  /// would be counted half.
  halfDayTooLong,
}

/// What is wrong with [rate] for a shop run by [shop], or null.
PayTermsProblem? payTermsProblem(PayRate rate, AttendanceRules shop) {
  if (rate.rate <= 0) return PayTermsProblem.noAmount;
  final r = rate.rulesFor(shop);
  final opens = r.opensMinute, closes = r.closesMinute;
  if (opens != null && closes != null) {
    if (closes <= opens) return PayTermsProblem.endsBeforeStart;
    if (r.halfDayHours > 0 && r.halfDayHours * 60 >= closes - opens) {
      return PayTermsProblem.halfDayTooLong;
    }
  }
  return null;
}

/// PAY SET ON AN INVITE
///
/// The owner sets a new person's pay and hours as they invite them, but the
/// person has no account yet, so there is no uid to keep it under. It waits
/// in the same collection as everybody's pay (`payRates`, which only the
/// owner can read) under `invite:<email>`, and becomes `payRates/<uid>` the
/// moment they join: copied by the joining phone itself where the rules
/// allow it, otherwise by the owner's phone the next time it sees them
/// ([invitePayToApply]). Never on the shop's copy of the invite: every
/// member of the shop can read that one.
const String kInvitePayPrefix = 'invite:';

/// The id the pay set on an invite to [email] waits under.
String invitePayId(String email) =>
    '$kInvitePayPrefix${email.trim().toLowerCase()}';

/// The email a waiting pay was set for, or null for a person's own pay.
String? invitePayEmail(String id) => id.startsWith(kInvitePayPrefix)
    ? id.substring(kInvitePayPrefix.length)
    : null;

/// One waiting pay to hand to a person who has joined.
class InvitePayMove {
  const InvitePayMove({required this.email, required this.give});

  /// Whose invite it was set on (the waiting record to clear).
  final String email;

  /// The pay to save as theirs; null when they already have their own (set
  /// by the owner since they joined): that one stands, the waiting one only
  /// goes.
  final PayRate? give;
}

/// For each member in [members] whose invite still has pay waiting in
/// [waiting] (keyed by email), what to do with it. [rates] are the pay
/// already set, by uid.
List<InvitePayMove> invitePayToApply({
  required Map<String, PayRate> rates,
  required Map<String, PayRate> waiting,
  required Iterable<ShopMember> members,
}) => [
  for (final m in members)
    if (m.email.isNotEmpty && waiting.containsKey(m.email))
      InvitePayMove(
        email: m.email,
        give: rates.containsKey(m.uid)
            ? null
            : waiting[m.email]!.copyFor(m.uid),
      ),
];

/// The method of an advance that is a month's debt carried forward.
const String kCarried = 'Carried';

/// Whether the calendar month is over at [now]: from the next month's
/// first midnight, not from 23:59 on its last day (which said "over" for the
/// month's last minute).
bool monthIsOver(int year, int month, DateTime now) =>
    !now.isBefore(DateTime(year, month + 1));

/// Money given ahead of the salary, taken off that month's pay.
class SalaryAdvance {
  const SalaryAdvance({
    required this.id,
    required this.uid,
    required this.amount,
    required this.at,
    this.method = 'Cash',
    this.note = '',
    this.by = '',
    this.expenseId = '',
  });

  /// The "Salary" expense this advance put in the drawer's money out; empty
  /// for an amount carried over from a month that ended owing.
  final String expenseId;

  /// Carried from a month whose advances were more than its pay: taken off
  /// this month, but no money moved (fix prompt 108, A4).
  bool get carried => method == kCarried;

  final String id;
  final String uid;
  final num amount;
  final DateTime at;
  final String method;
  final String note;
  final String by;

  static SalaryAdvance fromMap(String id, Map<String, Object?> m) =>
      SalaryAdvance(
        id: id,
        uid: (m['uid'] ?? '').toString(),
        amount: asAmount(m['amount']),
        at: normalizeDate(m['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        method: canonicalMethod(m['method']),
        note: (m['note'] ?? '').toString(),
        by: (m['by'] ?? '').toString(),
        expenseId: (m['expenseId'] ?? '').toString(),
      );

  Map<String, Object?> toMap() => {
    'uid': uid,
    'amount': amount,
    'at': at.toIso8601String(),
    'method': method,
    'note': note,
    'by': by,
    'expenseId': expenseId,
  };
}

/// A bonus (+) or a deduction (−) the owner writes in.
class SalaryLine {
  const SalaryLine(this.label, this.amount);
  final String label;
  final num amount;

  static SalaryLine fromMap(Map<String, Object?> m) =>
      SalaryLine((m['label'] ?? '').toString(), asAmount(m['amount']));
  Map<String, Object?> toMap() => {'label': label, 'amount': amount};
}

/// One day's cut under "Cut by the minute" ([LateRule.perMinute]): how
/// late they came, how early they left, and what that took off the pay.
/// Kept on the month so the payslip can show each day.
class MinuteCut {
  const MinuteCut({
    required this.day,
    required this.lateMin,
    required this.earlyMin,
    required this.amount,
  });

  /// The day, as "2026-12-03".
  final String day;
  final int lateMin;
  final int earlyMin;
  final num amount;

  int get minutes => lateMin + earlyMin;

  DateTime? get date => DateTime.tryParse(day);

  static MinuteCut fromMap(Map<String, Object?> m) => MinuteCut(
    day: (m['day'] ?? '').toString(),
    lateMin: (m['lateMin'] as num?)?.toInt() ?? 0,
    earlyMin: (m['earlyMin'] as num?)?.toInt() ?? 0,
    amount: asAmount(m['amount']),
  );

  Map<String, Object?> toMap() => {
    'day': day,
    'lateMin': lateMin,
    'earlyMin': earlyMin,
    'amount': amount,
  };
}

/// What "Cut by the minute" takes for each minute: the owner's own
/// [AttendanceRules.minuteAmount], or [dayPay] split over the working
/// minutes of [rules] (the person's own hours, see [PayRate.rulesFor]).
/// 0 when the hours are not set, so nothing can be counted.
num perMinuteCut(AttendanceRules rules, num dayPay) {
  if (rules.minuteAmount > 0) return rules.minuteAmount;
  final opens = rules.opensMinute, closes = rules.closesMinute;
  if (opens == null || closes == null || closes <= opens) return 0;
  return dayPay / (closes - opens);
}

/// The days of [summary] that "Cut by the minute" takes money for, with
/// [dayPay] as one day's pay. A half day is left out (half its pay is
/// already off), and so is a day with no punch out: it is not paid until
/// the punch out is added, so nothing is cut from it either (R-133). One
/// day never loses more than its pay.
List<MinuteCut> minuteCuts(
  MonthSummary summary,
  AttendanceRules rules,
  num dayPay,
) {
  final perMinute = perMinuteCut(rules, dayPay);
  if (perMinute <= 0) return const [];
  return [
    for (final w in summary.days)
      if (!w.halfDay && !w.open && (w.late || w.early))
        MinuteCut(
          day: PayRate.leaveKey(w.date),
          lateMin: w.late ? w.lateByMin : 0,
          earlyMin: w.early ? w.earlyByMin : 0,
          amount: roundMoney(
            math.min(
              ((w.late ? w.lateByMin : 0) + (w.early ? w.earlyByMin : 0)) *
                  perMinute,
              dayPay > 0 ? dayPay : double.infinity,
            ),
          ),
        ),
  ];
}

enum SalaryStatus { draft, paid }

/// One person's month, worked out and frozen.
class SalaryMonth {
  const SalaryMonth({
    required this.uid,
    required this.year,
    required this.month,
    required this.basis,
    required this.rate,
    required this.rules,
    required this.daysWorked,
    required this.paidDays,
    required this.hours,
    required this.lateMarks,
    required this.overtimeHours,
    required this.openDays,
    required this.gross,
    required this.lateDeduction,
    required this.overtimePay,
    required this.advances,
    required this.lines,
    required this.net,
    this.carriedIn = 0,
    this.earlyMarks = 0,
    this.minuteRate = 0,
    this.minuteCuts = const [],
    this.status = SalaryStatus.draft,
    this.paidAt,
    this.method = '',
    this.expenseId = '',
  });

  final String uid;
  final int year;
  final int month;
  final PayBasis basis;
  final num rate;

  /// The rules as they were when this month was worked out.
  final Map<String, Object?> rules;
  final double daysWorked;

  /// Days paid for (a monthly salary pays weekly offs with 30 or the
  /// month's days; never more than the month's divisor).
  final double paidDays;
  final double hours;
  final int lateMarks;
  final double overtimeHours;
  final int openDays;
  final num gross;
  /// What comes off for being late (and, under "Cut by the minute",
  /// for leaving early).
  final num lateDeduction;

  /// Days they left before closing time.
  final int earlyMarks;

  /// ₹ a minute that "Cut by the minute" used; 0 under another rule.
  final num minuteRate;

  /// Each day "Cut by the minute" took money for (empty under another
  /// rule, and for months worked out before it existed).
  final List<MinuteCut> minuteCuts;

  /// Minutes late and left early that were cut, all days together.
  int get lateMinutes => minuteCuts.fold(0, (t, c) => t + c.lateMin);
  int get earlyMinutes => minuteCuts.fold(0, (t, c) => t + c.earlyMin);
  final num overtimePay;
  final num advances;

  /// Taken off this month because last month ended owing (see
  /// [SalaryAdvance.carried]). Its own line in the sum: it is not an advance
  /// given this month (fix prompt 113, A5).
  final num carriedIn;
  final List<SalaryLine> lines;

  /// What is handed over. Below zero: what comes off was more than the pay.
  final num net;
  final SalaryStatus status;
  final DateTime? paidAt;
  final String method;
  final String expenseId;

  String get id => monthId(uid, year, month);
  bool get paid => status == SalaryStatus.paid;

  static String monthId(String uid, int year, int month) =>
      '${uid}_$year${month.toString().padLeft(2, '0')}';

  SalaryMonth copyWith({
    SalaryStatus? status,
    DateTime? paidAt,
    String? method,
    String? expenseId,
  }) => SalaryMonth(
    uid: uid,
    year: year,
    month: month,
    basis: basis,
    rate: rate,
    rules: rules,
    daysWorked: daysWorked,
    paidDays: paidDays,
    hours: hours,
    lateMarks: lateMarks,
    overtimeHours: overtimeHours,
    openDays: openDays,
    gross: gross,
    lateDeduction: lateDeduction,
    overtimePay: overtimePay,
    advances: advances,
    carriedIn: carriedIn,
    earlyMarks: earlyMarks,
    minuteRate: minuteRate,
    minuteCuts: minuteCuts,
    lines: lines,
    net: net,
    status: status ?? this.status,
    paidAt: paidAt ?? this.paidAt,
    method: method ?? this.method,
    expenseId: expenseId ?? this.expenseId,
  );

  static SalaryMonth fromMap(Map<String, Object?> m) {
    double d(Object? v) => v is num ? v.toDouble() : 0;
    return SalaryMonth(
      uid: (m['uid'] ?? '').toString(),
      year: (m['year'] as num?)?.toInt() ?? 0,
      month: (m['month'] as num?)?.toInt() ?? 0,
      basis: PayBasis.values.firstWhere(
        (b) => b.name == m['basis'],
        orElse: () => PayBasis.monthly,
      ),
      rate: asAmount(m['rate']),
      rules: m['rules'] is Map
          ? Map<String, Object?>.from(m['rules'] as Map)
          : const {},
      daysWorked: d(m['daysWorked']),
      paidDays: d(m['paidDays']),
      hours: d(m['hours']),
      lateMarks: (m['lateMarks'] as num?)?.toInt() ?? 0,
      overtimeHours: d(m['overtimeHours']),
      openDays: (m['openDays'] as num?)?.toInt() ?? 0,
      gross: asAmount(m['gross']),
      lateDeduction: asAmount(m['lateDeduction']),
      overtimePay: asAmount(m['overtimePay']),
      advances: asAmount(m['advances']),
      carriedIn: asAmount(m['carriedIn']),
      earlyMarks: (m['earlyMarks'] as num?)?.toInt() ?? 0,
      minuteRate: asAmount(m['minuteRate']),
      minuteCuts: m['minuteCuts'] is Iterable
          ? [
              for (final c in m['minuteCuts'] as Iterable)
                if (c is Map) MinuteCut.fromMap(Map<String, Object?>.from(c)),
            ]
          : const [],
      lines: m['lines'] is Iterable
          ? [
              for (final l in m['lines'] as Iterable)
                if (l is Map) SalaryLine.fromMap(Map<String, Object?>.from(l)),
            ]
          : const [],
      net: asAmount(m['net']),
      // Read without case or spaces: a month stored as "Paid" read as
      // unpaid could be paid a second time.
      status: (m['status'] ?? '').toString().trim().toLowerCase() == 'paid'
          ? SalaryStatus.paid
          : SalaryStatus.draft,
      paidAt: normalizeDate(m['paidAt']),
      method: canonicalMethod(m['method'], empty: '', also: const [kCarried]),
      expenseId: (m['expenseId'] ?? '').toString(),
    );
  }

  Map<String, Object?> toMap() => {
    'uid': uid,
    'year': year,
    'month': month,
    'basis': basis.name,
    'rate': rate,
    'rules': rules,
    'daysWorked': daysWorked,
    'paidDays': paidDays,
    'hours': hours,
    'lateMarks': lateMarks,
    'overtimeHours': overtimeHours,
    'openDays': openDays,
    'gross': gross,
    'lateDeduction': lateDeduction,
    'overtimePay': overtimePay,
    'advances': advances,
    'carriedIn': carriedIn,
    'earlyMarks': earlyMarks,
    'minuteRate': minuteRate,
    'minuteCuts': [for (final c in minuteCuts) c.toMap()],
    'lines': [for (final l in lines) l.toMap()],
    'net': net,
    'status': status.name,
    'paidAt': paidAt?.toIso8601String(),
    'method': method,
    'expenseId': expenseId,
  };
}

/// What a monthly salary is divided by for one day.
int dayDivisor(PayDays p, int year, int month) => switch (p) {
  PayDays.d26 => 26,
  PayDays.d30 => 30,
  PayDays.month => DateTime(year, month + 1, 0).day,
};

/// Works out [year]/[month] for one person from their [summary].
SalaryMonth calculateSalary({
  required String uid,
  required int year,
  required int month,
  required PayRate rate,
  required AttendanceRules rules,
  required MonthSummary summary,
  Iterable<SalaryAdvance> advances = const [],
  List<SalaryLine> lines = const [],
}) {
  final divisor = dayDivisor(rules.payDays, year, month);
  final num otRate = rate.overtimeRate(rules);
  final worked = summary.daysWorked;
  final hours = summary.minutes / 60;

  // A monthly salary is the whole salary less a day's pay for each working
  // day missed (a half day: half), plus a day's pay for each weekly off
  // worked. The divisor (26, 30, the month's days) only sets what a day is
  // worth, so a full month is always the full salary, whatever the month's
  // number of Sundays. Daily pay is the days worked; hourly, the hours.
  //
  // Days before the person joined or after they left are unpaid. With a day
  // of 26 (the working days) only their working days are taken off; with 30
  // or the month's days, every calendar day is, the weekly days off too,
  // since those are inside the month's pay (fix prompt 113, A1). A month
  // wholly outside the time they were here pays nothing, whatever the basis.
  final unpaidOutside = rules.payDays == PayDays.d26
      ? summary.workingBefore + summary.workingAfter
      : summary.daysBefore + summary.daysAfter;
  // A weekly off counts as worked only once it is closed (a punch in left
  // open on a day off is not paid, owner 22 Dec 2026).
  final offsWorked = summary.days.where((w) => w.weeklyOff && w.counts).length;
  final num dayRate = switch (rate.basis) {
    PayBasis.monthly => rate.rate / divisor,
    PayBasis.daily => rate.rate,
    PayBasis.hourly => 0,
  };
  // A working day left open (no punch out) is not paid until the punch
  // out is added: missed like an absent day (owner, 22 Dec 2026).
  final double missed =
      summary.absent + summary.halfDays / 2 + summary.openWorking;
  final num gross = summary.noPay
      ? 0
      : switch (rate.basis) {
          PayBasis.monthly =>
            (rate.rate -
                    (missed + unpaidOutside) * dayRate +
                    offsWorked * dayRate)
                .clamp(0, double.infinity),
          PayBasis.daily => dayRate * worked,
          // The hours after closing are paid once: at the overtime rate when
          // there is one, else at the normal rate. They used to be paid at
          // both (rate × every hour, then overtime on top), so an hourly
          // person's evening hour cost the shop twice.
          PayBasis.hourly =>
            rate.rate * (otRate > 0 ? hours - summary.overtimeMin / 60 : hours),
        };
  final double paidDays = switch (rate.basis) {
    PayBasis.monthly => dayRate == 0 ? 0 : gross / dayRate,
    PayBasis.daily => worked,
    PayBasis.hourly => 0,
  };

  // Cut by the minute: each minute late or left early costs the day's pay
  // split over the working minutes (or the owner's own amount a minute).
  // Hourly pay already stops for those minutes, so it is not cut twice; a
  // month with no pay has nothing to cut.
  final cuts =
      rules.lateRule == LateRule.perMinute &&
          rate.basis != PayBasis.hourly &&
          !summary.noPay
      ? minuteCuts(summary, rules, dayRate)
      : const <MinuteCut>[];
  final num minuteRate = cuts.isEmpty ? 0 : perMinuteCut(rules, dayRate);

  // Late marks cost what the shop says. Hourly pay already loses the minutes,
  // and hourly staff still pay the fixed fine per mark (owner, 2026-12-14);
  // the half-day rule skips them, as they have no day rate.
  //
  // A day left open is not paid, so its late mark costs nothing until the
  // punch out is added; the calendar still shows the mark (R-133). The
  // "Late ×N" row counts the same days.
  final lateMarks = summary.days.where((w) => w.late && !w.open).length;
  final num late = switch (rules.lateRule) {
    LateRule.perMinute => cuts.fold<num>(0, (t, c) => t + c.amount),
    LateRule.none => 0,
    LateRule.amount => lateMarks * rules.lateAmount,
    LateRule.halfDayAfter =>
      rate.basis == PayBasis.hourly
          ? 0
          : (lateMarks ~/ rules.lateCount) * dayRate / 2,
  };
  final overtimeHours = summary.overtimeMin / 60;
  final num overtime = overtimeHours * otRate;
  final mine = advances.where(
    (a) => a.uid == uid && a.at.year == year && a.at.month == month,
  );
  // An advance given this month, and what was carried in from a month that
  // ended owing: two lines, not one (fix prompt 113, A5).
  final num advanced = mine
      .where((a) => !a.carried)
      .fold<num>(0, (t, a) => t + a.amount);
  final num carriedIn = mine
      .where((a) => a.carried)
      .fold<num>(0, (t, a) => t + a.amount);
  final num extra = lines.fold<num>(0, (t, l) => t + l.amount);
  final net = gross - late + overtime - advanced - carriedIn + extra;

  return SalaryMonth(
    uid: uid,
    year: year,
    month: month,
    basis: rate.basis,
    rate: rate.rate,
    rules: rules.toMap(),
    daysWorked: worked,
    paidDays: paidDays,
    hours: double.parse(hours.toStringAsFixed(2)),
    lateMarks: lateMarks,
    overtimeHours: double.parse(overtimeHours.toStringAsFixed(2)),
    openDays: summary.openDays,
    gross: roundMoney(gross),
    lateDeduction: roundMoney(late),
    overtimePay: roundMoney(overtime),
    advances: roundMoney(advanced),
    carriedIn: roundMoney(carriedIn),
    earlyMarks: summary.earlyMarks,
    minuteRate: double.parse(minuteRate.toStringAsFixed(4)),
    minuteCuts: cuts,
    lines: lines,
    net: roundMoney(net),
  );
}
