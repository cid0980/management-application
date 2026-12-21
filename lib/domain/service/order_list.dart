/// THE SERVICE LIST'S OWN RULES
///
/// Which tab an order belongs in comes from `order_state.dart`, which already
/// knows that closed beats overdue. This adds the ordering and the counts.
///
/// `now` is passed in, never read here, so "overdue" means the same thing in a
/// test as it does at the counter.
library;

import 'order_state.dart';
import 'service_order.dart';

/// The rows for a tab and a search box.
///
/// Promised soonest first, because that is the order the work has to be done
/// in. An order with no promised date sorts last: it is incomplete, not
/// urgent — and `validateOrder` will not let a new one be saved without one.
///
/// Closed tabs are the exception: those are history, and history reads newest
/// first.
/// The Repairs tab of jobs given to the person signed in: the ones still
/// open, soonest promised first. Not in [kTabs]: it depends on who is
/// looking.
const kMineTab = 'Mine';

bool _isMine(ServiceOrder o, String? myUid) =>
    myUid != null &&
    myUid.isNotEmpty &&
    o.technicianUid == myUid &&
    !isClosed(o.status);

List<ServiceOrder> orderRows(
  Iterable<ServiceOrder> all, {
  String tab = 'Open',
  String? query,
  required DateTime now,
  String? myUid,
}) {
  final rows = all
      .where(
        (o) =>
            (tab == kMineTab
                ? _isMine(o, myUid)
                : matchesTab(o.asState, tab, now: now)) &&
            o.matches(query),
      )
      .toList();

  final history = tab == 'Completed' || tab == 'Returned';
  rows.sort((a, b) {
    if (history) {
      final x = a.completedAt ?? a.updatedAt ?? a.receivedAt;
      final y = b.completedAt ?? b.updatedAt ?? b.receivedAt;
      return _compareDates(y, x, a.title, b.title);
    }
    // Newest job first, so one just taken in is on top (owner,
    // 2026-12-12). Late jobs still carry their red tag.
    final x = a.createdAt ?? a.receivedAt;
    final y = b.createdAt ?? b.receivedAt;
    if (x == null && y == null) return a.title.compareTo(b.title);
    if (x == null) return 1;
    if (y == null) return -1;
    return y.compareTo(x);
  });
  return rows;
}

/// Nulls last whichever way round the comparison is, so an undated row never
/// jumps to the top of a list people work down.
int _compareDates(DateTime? x, DateTime? y, String xTitle, String yTitle) {
  if (x == null && y == null) return xTitle.compareTo(yTitle);
  if (x == null) return 1;
  if (y == null) return -1;
  return x.compareTo(y);
}

/// How many orders each tab holds for the current search.
///
/// Against the same query the list is showing. A badge of 40 over an empty tab
/// is how staff conclude the app is broken.
Map<String, int> orderTabCounts(
  Iterable<ServiceOrder> all, {
  String? query,
  required DateTime now,
  String? myUid,
}) {
  final counts = {for (final t in kTabs) t: 0, kMineTab: 0};
  for (final o in all) {
    if (!o.matches(query)) continue;
    if (_isMine(o, myUid)) counts[kMineTab] = counts[kMineTab]! + 1;
    for (final t in kTabs) {
      if (matchesTab(o.asState, t, now: now)) counts[t] = counts[t]! + 1;
    }
  }
  return counts;
}

/// The alert rows the dashboard opens with: what is already late, and what is
/// promised today. Overdue first — a customer is already waiting.
class ServiceAlerts {
  const ServiceAlerts({required this.overdue, required this.dueToday});

  final List<ServiceOrder> overdue;
  final List<ServiceOrder> dueToday;

  bool get any => overdue.isNotEmpty || dueToday.isNotEmpty;
}

ServiceAlerts serviceAlerts(
  Iterable<ServiceOrder> all, {
  required DateTime now,
}) => ServiceAlerts(
  overdue: orderRows(all, tab: 'Overdue', now: now),
  // A job already late is in [overdue] only: listing it again under "due
  // today" showed the same repair twice on Home.
  dueToday: orderRows(
    all,
    tab: 'Due Today',
    now: now,
  ).where((o) => !isOverdue(o.asState, now: now)).toList(),
);

/// What finished service work has brought in.
///
/// Only closed orders that were actually charged. An open order contributes
/// nothing: its estimate is a quote, and counting quotes as revenue is how a
/// month looked profitable before any of the work was done.
///
/// This is revenue, NOT what is outstanding. Service orders carry no payment
/// record in this build, so nothing here can say what has been collected —
/// Due Payments reads sales, where the payment is.
num serviceRevenue(Iterable<ServiceOrder> all) => all
    .where((o) => o.closed && o.finalPrice != null)
    .fold<num>(0, (sum, o) => sum + o.finalPrice!);

/// Whether a search for [query] is worth asking the server's older jobs (the
/// ones outside the loaded list) for: a phone number (spaces and + allowed)
/// or a job number. Older jobs are found by those only, not by a name.
bool worthSearchingOlder(String query) {
  final t = olderSearchTerm(query);
  return t.length >= 5 &&
      RegExp(r'^[A-Za-z0-9-]+$').hasMatch(t) &&
      RegExp(r'\d{3}').hasMatch(t);
}

/// [query] as the server is asked it: no spaces or +, and a job number's
/// letters in capitals, as job numbers are stored (`SO-20261018-001`).
String olderSearchTerm(String query) =>
    query.trim().replaceAll(RegExp(r'[\s+]'), '').toUpperCase();
