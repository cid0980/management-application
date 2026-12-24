/// WHAT THE OTHER PEOPLE AT THE SHOP DID, FOR THE PHONE TO SAY
///
/// An owner's phone tells them when somebody else takes in a repair, buys a
/// phone, makes a bill, or sends a punch request; a staff member's phone
/// tells them when their punch request was answered. Worked out on each phone
/// from the records it has synced (no server — see phone_reminders.dart), so
/// it arrives while the app is running or kept alive in the background, and
/// is shown when the phone next syncs if the app was closed.
///
/// Each item is told once ([TeamNews.key] is remembered), and only if it
/// happened after [since]: the first time a phone starts doing this, the
/// shop's whole history is not news.
library;

import '../attendance/punch.dart';
import '../enquiries/enquiry.dart';
import '../enquiries/stock_match.dart';
import '../inventory/second_hand_device.dart';
import '../sales/sale.dart';
import '../service/service_order.dart';

enum TeamNewsKind {
  repair,
  handset,
  bill,
  punchRequest,
  requestApproved,
  requestRefused,

  /// A phone came in that fits a customer's enquiry: ring them.
  enquiryMatch,

  /// A phone of the series they asked about came in; its price is outside
  /// what they said, or could not be checked.
  enquiryMaybe,
}

class TeamNews {
  const TeamNews({
    required this.key,
    required this.kind,
    required this.at,
    required this.subject,
    required this.detail,
    required this.by,
    required this.route,
    this.asked = '',
  });

  /// Stable per event: told once.
  final String key;
  final TeamNewsKind kind;
  final DateTime at;

  /// The phone, the invoice or the person it is about.
  final String subject;

  /// Who it was for / what it was.
  final String detail;

  /// Who did it.
  final String by;
  final String route;

  /// For a phone that came in for an enquiry: what the customer asked for.
  final String asked;
}

String _device(ServiceOrder o) => o.device.isEmpty ? o.orderNumber : o.device;

String _who(String name, String customerPhone) =>
    name.trim().isNotEmpty ? name.trim() : customerPhone;

/// What an owner hears: other people's new repairs, phones, bills and punch
/// requests.
List<TeamNews> newsForOwner({
  required Iterable<ServiceOrder> orders,
  required Iterable<SecondHandDevice> devices,
  required Iterable<Sale> sales,
  required Iterable<PunchRequest> requests,
  required String myUid,
  required Set<String> seen,
  required DateTime since,
}) {
  final out = <TeamNews>[];
  void add(TeamNews n) {
    if (n.at.isAfter(since) && !seen.contains(n.key)) out.add(n);
  }

  for (final o in orders) {
    for (final e in o.history) {
      if (e.kind != 'received') continue;
      if (e.byUid.isEmpty || e.byUid == myUid) continue;
      add(
        TeamNews(
          key: 'rep:${o.id}',
          kind: TeamNewsKind.repair,
          at: e.at,
          subject: _device(o),
          detail: _who(o.customerName, o.customerPhone),
          by: e.byName,
          route: '/service/${o.id}',
        ),
      );
      break;
    }
  }
  for (final d in devices) {
    if (d.addedByUid.isEmpty || d.addedByUid == myUid) continue;
    final at = d.createdAt ?? d.updatedAt;
    if (at == null) continue;
    add(
      TeamNews(
        key: 'hs:${d.id}',
        kind: TeamNewsKind.handset,
        at: at,
        subject: d.title,
        detail: d.sellerName.trim(),
        by: d.addedByName,
        route: '/inventory/second-hand/${d.id}',
      ),
    );
  }
  for (final s in sales) {
    if (s.status != SaleStatus.completed) continue;
    if (s.soldByUid.isEmpty || s.soldByUid == myUid) continue;
    final at = s.completedAt;
    if (at == null) continue;
    add(
      TeamNews(
        key: 'bill:${s.id}',
        kind: TeamNewsKind.bill,
        at: at,
        subject: s.invoiceNumber,
        detail: _who(s.customerName, s.customerPhone),
        by: s.soldBy,
        route: '/sales/${s.id}',
      ),
    );
  }
  for (final r in requests) {
    if (r.status != RequestStatus.pending || r.uid == myUid) continue;
    add(
      TeamNews(
        key: 'req:${r.id}',
        kind: TeamNewsKind.punchRequest,
        at: r.createdAt ?? r.claimedAt,
        subject: r.name,
        detail: '',
        by: r.name,
        route: '/attendance',
      ),
    );
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// What anybody hears: their own punch request answered.
List<TeamNews> newsForRequester({
  required Iterable<PunchRequest> requests,
  required String myUid,
  required Set<String> seen,
  required DateTime since,
}) {
  final out = <TeamNews>[];
  for (final r in requests) {
    if (r.uid != myUid || r.status == RequestStatus.pending) continue;
    final at = r.decidedAt;
    if (at == null || !at.isAfter(since)) continue;
    final key = 'ans:${r.id}:${r.status.name}';
    if (seen.contains(key)) continue;
    out.add(
      TeamNews(
        key: key,
        kind: r.status == RequestStatus.approved
            ? TeamNewsKind.requestApproved
            : TeamNewsKind.requestRefused,
        at: at,
        subject: '',
        detail: '',
        by: r.decidedBy,
        route: '/attendance',
      ),
    );
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// What everybody hears, owner and staff: a phone came in that a customer
/// asked for (stock_match.dart). The key is the server's push key, so a
/// phone that heard the push does not say it again.
List<TeamNews> newsForMatches({
  required Iterable<Enquiry> enquiries,
  required Iterable<SecondHandDevice> devices,
  required Set<String> seen,
  required DateTime since,
  required DateTime now,
}) {
  final out = <TeamNews>[];
  for (final m in stockMatches(
    enquiries: enquiries,
    stock: devices,
    now: now,
  )) {
    final at = cameInAt(m.device)!;
    if (!at.isAfter(since) || seen.contains(m.key)) continue;
    out.add(
      TeamNews(
        key: m.key,
        kind: m.callNow ? TeamNewsKind.enquiryMatch : TeamNewsKind.enquiryMaybe,
        at: at,
        subject: _who(m.enquiry.customerName, m.enquiry.customerPhone),
        detail: m.device.title,
        by: '',
        route: '/enquiries/${m.enquiry.id}',
        asked: m.asked,
      ),
    );
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}
