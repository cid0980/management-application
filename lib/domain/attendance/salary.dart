/// SALARY FROM ATTENDANCE (phase 2, docs/ATTENDANCE_DESIGN.md)
///
/// The month's pay = the days or hours worked at the person's rate, less a
/// late deduction, plus overtime, less advances in the month, plus or minus
/// the owner's own lines. Saved with the rate and rules it used, so a rate
/// changed later never changes a month already worked out.
library;

import '../common/dates.dart';
import '../common/money.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import 'attendance_rules.dart';
import 'day_sheet.dart';

enum PayBasis { monthly, daily, hourly }

class PayRate {
  const PayRate({
    required this.uid,
    required this.basis,
    required this.rate,
    this.from,
    this.overtimePerHour,
  });

  final String uid;
  final PayBasis basis;
  final num rate;
  final DateTime? from;

  /// ₹ an hour for work after closing time, for THIS person. Null: the
  /// shop's overtime rate (Settings > Attendance) applies to them.
  final num? overtimePerHour;

  /// What an overtime hour pays this person.
  num overtimeRate(AttendanceRules shop) =>
      overtimePerHour ?? shop.overtimePerHour;

  static PayRate fromMap(String uid, Map<String, Object?> m) => PayRate(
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
  );

  Map<String, Object?> toMap() => {
    'basis': basis.name,
    'rate': rate,
    'from': from?.toIso8601String(),
    // Written always so a save can go back to the shop's rate (null).
    'overtimePerHour': overtimePerHour,
  };
}

/// The method of an advance that is a month's debt carried forward.
const String kCarried = 'Carried';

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
        method: (m['method'] ?? 'Cash').toString(),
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
  final num lateDeduction;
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
      lines: m['lines'] is Iterable
          ? [
              for (final l in m['lines'] as Iterable)
                if (l is Map) SalaryLine.fromMap(Map<String, Object?>.from(l)),
            ]
          : const [],
      net: asAmount(m['net']),
      status: m['status'] == 'paid' ? SalaryStatus.paid : SalaryStatus.draft,
      paidAt: normalizeDate(m['paidAt']),
      method: (m['method'] ?? '').toString(),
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
  final offsWorked = summary.days.where((w) => w.weeklyOff && w.present).length;
  final num dayRate = switch (rate.basis) {
    PayBasis.monthly => rate.rate / divisor,
    PayBasis.daily => rate.rate,
    PayBasis.hourly => 0,
  };
  final double missed = summary.absent + summary.halfDays / 2;
  final num gross = summary.noPay
      ? 0
      : switch (rate.basis) {
          PayBasis.monthly =>
            (rate.rate -
                    (missed + unpaidOutside) * dayRate +
                    offsWorked * dayRate)
                .clamp(0, double.infinity),
          PayBasis.daily => dayRate * worked,
          PayBasis.hourly => rate.rate * hours,
        };
  final double paidDays = switch (rate.basis) {
    PayBasis.monthly => dayRate == 0 ? 0 : gross / dayRate,
    PayBasis.daily => worked,
    PayBasis.hourly => 0,
  };

  // Late marks cost what the shop says. Hourly pay already loses the minutes.
  final num late = switch (rules.lateRule) {
    LateRule.none => 0,
    LateRule.amount => summary.lateMarks * rules.lateAmount,
    LateRule.halfDayAfter =>
      rate.basis == PayBasis.hourly
          ? 0
          : (summary.lateMarks ~/ rules.lateCount) * dayRate / 2,
  };
  final overtimeHours = summary.overtimeMin / 60;
  final num overtime = overtimeHours * rate.overtimeRate(rules);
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
    lateMarks: summary.lateMarks,
    overtimeHours: double.parse(overtimeHours.toStringAsFixed(2)),
    openDays: summary.openDays,
    gross: roundMoney(gross),
    lateDeduction: roundMoney(late),
    overtimePay: roundMoney(overtime),
    advances: roundMoney(advanced),
    carriedIn: roundMoney(carriedIn),
    lines: lines,
    net: roundMoney(net),
  );
}
