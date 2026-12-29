/// MY DAY: WHAT THE CARD ON MORE COUNTS
///
/// The card at the top of More is the signed-in person's day (owner,
/// 2026-12-22). Staff see their own work today; the owner sees who is in.
/// The counting lives here, away from the card, so it is tested without a
/// screen.
///
/// - **A repair done today** is a job on which this person is the
///   technician (by account) and which was finished today: marked Ready, or
///   handed back. A job finished today and handed back today counts once.
///   Old jobs with no history count by their completed date.
/// - **A phone sold today** is a handset line (a second-hand phone, or a
///   line with an IMEI) on a bill this person made that was completed
///   today. Drafts, bills waiting to complete and cancelled bills count
///   nothing. Two phones on one bill are two.
/// - **Their rating** is the average of answered ratings on jobs where they
///   were the technician, the same grouping the Ratings page uses.
/// - **Who is in** is everybody in the shop but the person looking, in by
///   their last punch today.
library;

import '../attendance/attendance_rules.dart';
import '../attendance/day_sheet.dart';
import '../attendance/punch.dart';
import '../common/dates.dart';
import '../ratings/rating.dart';
import '../sales/sale.dart';
import '../sales/sale_item.dart';
import '../service/service_order.dart';

/// Repairs [uid] finished on [now]'s day.
int repairsDoneToday(
  Iterable<ServiceOrder> orders,
  String uid, {
  required DateTime now,
}) {
  if (uid.isEmpty) return 0;
  var n = 0;
  for (final o in orders) {
    if (o.technicianUid.trim() != uid) continue;
    final finishedToday = o.history.any(
      (e) =>
          isSameDay(e.at.toLocal(), now) &&
          (e.kind == 'handedBack' ||
              (e.kind == 'status' && e.detail == 'Ready')),
    );
    final oldDone =
        o.history.isEmpty &&
        o.status == 'Completed' &&
        isSameDay(o.completedAt?.toLocal(), now);
    if (finishedToday || oldDone) n++;
  }
  return n;
}

/// Phones [uid] sold on [now]'s day.
int phonesSoldToday(Iterable<Sale> sales, String uid, {required DateTime now}) {
  if (uid.isEmpty) return 0;
  var n = 0;
  for (final s in sales) {
    // Only a finished bill sold the phone: a draft or a bill waiting on
    // the phone sold nothing yet (R-123).
    if (!s.completed || s.soldByUid != uid) continue;
    if (!isSameDay(s.completedAt?.toLocal(), now)) continue;
    n += s.items
        .where(
          (i) =>
              i.source == LineSource.secondHand ||
              (i.imei ?? '').trim().isNotEmpty,
        )
        .length;
  }
  return n;
}

/// The ratings of jobs where [uid] was the technician and of bills they made.
RatingSummary ratingOf(
  Iterable<Rating> ratings,
  Iterable<ServiceOrder> orders,
  String uid, {
  Iterable<Sale> sales = const [],
}) {
  final byId = {for (final o in orders) o.id: o};
  final bills = {for (final s in sales) s.id: s};
  final key = 'uid:${uid.trim()}';
  return summarize(
    ratings.where(
      (r) =>
          uid.isNotEmpty &&
          (r.isSale
                  ? salespersonKey(bills[r.saleId])
                  : technicianKey(byId[r.orderId])) ==
              key,
    ),
    starsOf: (r) => r.personStars,
  );
}

/// Who is in now, of [uids] (everybody but the person looking): in first,
/// in the order given. With [rulesOf] (each person's hours), somebody the
/// app punched out at closing time is out, as on Attendance ([inNowAt]).
({List<String> inNow, List<String> out}) whoIsIn(
  Iterable<String> uids,
  Iterable<Punch> punches, {
  required DateTime now,
  AttendanceRules Function(String uid)? rulesOf,
}) {
  final inNow = <String>[];
  final out = <String>[];
  for (final uid in uids) {
    final theirs = punches.where((p) => p.uid == uid);
    final rules = rulesOf?.call(uid);
    final isIn = rules == null
        ? isInNow(theirs, now)
        : inNowAt(theirs, rules, now);
    (isIn ? inNow : out).add(uid);
  }
  return (inNow: inNow, out: out);
}
