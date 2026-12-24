/// RATINGS — "HOW DID WE DO?" ON A FINISHED JOB
///
/// FLOW §10: a public token link per finished job, and the admin reads the
/// results. The customer who rates has no account and never will, so
/// everything here is shaped by one fact: **the link is the only key**.
///
/// The rules, each held down by a test in `test/domain/rating_test.dart`:
///
/// - **Only a finished job is asked.** Completed or Returned. Asking about a
///   phone still on the bench invites a one-star "it's not ready" that is a
///   complaint about the date, not the work.
/// - **One link per job.** Asking twice gives the same link back, so a
///   customer messaged twice cannot leave two ratings and the average cannot
///   be padded by asking the happy ones again.
/// - **The token is unguessable.** 128 random bits. The token is the
///   document id and the rules only allow `get` by id — never `list` — so a
///   stranger cannot walk the collection or guess their way to someone
///   else's job.
/// - **A rating is answered once.** The first answer stands. A link forwarded
///   to a friend, or opened again a week later, shows the answer that was
///   given rather than letting it be rewritten.
/// - **Stars are 1–5 and a comment is short.** Checked here and in
///   `firestore.rules`, because the page that writes it is public.
/// - **The public copy carries no private data.** Shop name, device, the
///   customer's first name and the job number — what is printed on the job
///   card in their hand already. No phone number, no price, no IMEI, no
///   technician.
/// - **The average counts answers only.** A link that was sent and never
///   opened is not a zero-star rating.
library;

import 'dart:math';

import '../common/dates.dart';
import '../sales/sale.dart';
import '../sales/sale_item.dart';
import '../service/order_state.dart';
import '../service/service_order.dart';
import 'rating_parts.dart';

/// Longest comment accepted. Matched by `firestore.rules`.
const int kRatingCommentMax = 500;

/// A rating request, and — once the customer has answered — the rating.
class Rating {
  const Rating({
    required this.token,
    required this.shopId,
    required this.orderId,
    this.orderNumber = '',
    this.shopName = '',
    this.device = '',
    this.customerFirstName = '',
    this.createdAt,
    this.stars,
    this.comment = '',
    this.ratedAt,
    this.saleId = '',
    this.offered,
    this.partStars = const {},
    this.picked = const [],
    this.atCounter = false,
  });

  /// Answered on the shop's own phone, handed over at the counter: shown,
  /// but it earns nobody a reward (flow review #8). Not stored on the
  /// rating; the shop keeps its own list (`counterRatings`).
  final bool atCounter;

  /// The same rating, marked as answered at the counter.
  Rating markedAtCounter() => Rating(
    token: token,
    shopId: shopId,
    orderId: orderId,
    orderNumber: orderNumber,
    shopName: shopName,
    device: device,
    customerFirstName: customerFirstName,
    createdAt: createdAt,
    stars: stars,
    comment: comment,
    ratedAt: ratedAt,
    saleId: saleId,
    offered: offered,
    partStars: partStars,
    picked: picked,
    atCounter: true,
  );

  /// The unguessable id in the link, and the document id.
  final String token;
  final String shopId;
  final String orderId;
  final String orderNumber;
  final String shopName;
  final String device;

  /// First name only: the page is public.
  final String customerFirstName;
  final DateTime? createdAt;

  /// Null until answered.
  final int? stars;
  final String comment;
  final DateTime? ratedAt;

  /// The bill, when a sale is rated; then [orderId] is empty and
  /// [orderNumber] is the bill's number.
  final String saleId;
  bool get isSale => saleId.isNotEmpty;

  /// The shop's own ready answers, copied here when it asked: the customer
  /// cannot read the shop's settings. Null means the usual ones.
  final List<String>? offered;
  List<String> get choices => offered ?? kUsualRatingChoices;

  /// Stars for each part the customer rated, and the ready answers tapped.
  /// Empty on a rating from before this, or when every part was skipped.
  final Map<RatingPart, int> partStars;
  final List<String> picked;

  bool get answered => stars != null;

  /// What this says about the person named on the job: the technician's own
  /// part is the repair, the salesperson's is the help they gave. Without
  /// that part, the rating for everything stands in, as it always did.
  int? get personStars =>
      partStars[isSale ? RatingPart.who : RatingPart.repair] ?? stars;

  factory Rating.fromMap(String token, Map<String, dynamic> m) {
    final rawStars = m['stars'];
    final stars = rawStars is num ? rawStars.toInt() : null;
    return Rating(
      token: token,
      shopId: (m['shopId'] ?? '').toString(),
      orderId: (m['orderId'] ?? '').toString(),
      orderNumber: (m['orderNumber'] ?? '').toString(),
      shopName: (m['shopName'] ?? '').toString(),
      device: (m['device'] ?? '').toString(),
      customerFirstName: (m['customerFirstName'] ?? '').toString(),
      createdAt: normalizeDate(m['createdAt']),
      // A value outside 1–5 can only come from a bad write; it is shown as
      // unanswered rather than dragging the average somewhere impossible.
      stars: stars != null && stars >= 1 && stars <= 5 ? stars : null,
      comment: (m['comment'] ?? '').toString(),
      ratedAt: normalizeDate(m['ratedAt']),
      saleId: m['kind'] == 'sale' ? (m['saleId'] ?? '').toString() : '',
      offered: m['choices'] is Iterable
          ? [for (final c in m['choices'] as Iterable) c.toString()]
          : null,
      partStars: {
        if (m['partStars'] is Map)
          for (final e in (m['partStars'] as Map).entries)
            if (RatingPart.fromName(e.key.toString()) case final part?)
              if (e.value is num && e.value >= 1 && e.value <= 5)
                part: (e.value as num).toInt(),
      },
      picked: m['picked'] is Iterable
          ? [for (final c in m['picked'] as Iterable) c.toString()]
          : const [],
    );
  }

  /// What the shop writes when it asks. The answer fields start empty.
  Map<String, dynamic> toRequestMap() => {
    'shopId': shopId,
    'orderId': orderId,
    'orderNumber': orderNumber,
    'shopName': shopName,
    'device': device,
    'customerFirstName': customerFirstName,
    'createdAt': createdAt?.toIso8601String(),
    'stars': null,
    'comment': '',
    'ratedAt': null,
    // Only when there is something to say, so a plain repair's request is
    // the same as it always was.
    if (isSale) ...{'kind': 'sale', 'saleId': saleId},
    if (offered != null) 'choices': offered,
  };

  Rating answeredWith(
    int stars,
    String comment,
    DateTime at, {
    Map<RatingPart, int> partStars = const {},
    List<String> picked = const [],
  }) => Rating(
    token: token,
    shopId: shopId,
    orderId: orderId,
    orderNumber: orderNumber,
    shopName: shopName,
    device: device,
    customerFirstName: customerFirstName,
    createdAt: createdAt,
    stars: stars,
    comment: comment,
    ratedAt: at,
    saleId: saleId,
    offered: offered,
    partStars: partStars,
    picked: picked,
    atCounter: atCounter,
  );
}

/// Whether this job may be asked for a rating.
bool canRequestRating(ServiceOrder order) => isClosed(order.status);

/// Whether this bill may be asked for a rating: a finished sale, with its
/// number given (not one still waiting on the phone for the internet).
bool canRateSale(Sale sale) => sale.completed && !sale.pendingCompletion;

/// The shop's ready answers that belong on one request, or null when they are
/// the usual ones (the customer's page has those already).
List<String>? _offeredFrom(List<String>? shop, {required bool sale}) {
  if (shop == null) return null;
  final parts = ratingPartsFor(sale: sale).map((p) => '${p.name}/');
  List<String> mine(List<String> all) => [
    for (final c in all)
      if (parts.any(c.startsWith)) c,
  ];
  final own = mine(shop), usual = mine(kUsualRatingChoices);
  final same =
      own.length == usual.length &&
      [for (var i = 0; i < own.length; i++) own[i] == usual[i]].every((x) => x);
  return same ? null : own;
}

/// 128 random bits, URL-safe, 22 characters.
String newRatingToken([Random? random]) {
  const alphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
  final r = random ?? Random.secure();
  // 22 characters of a 64-letter alphabet is 132 bits.
  return List.generate(22, (_) => alphabet[r.nextInt(64)]).join();
}

/// First word of a name, for the public page. "Ravi Kumar" -> "Ravi".
String firstNameOf(String name) {
  final t = name.trim();
  if (t.isEmpty) return '';
  return t.split(RegExp(r'\s+')).first;
}

/// The request the shop writes for [order].
Rating ratingRequestFor({
  required ServiceOrder order,
  required String shopId,
  required String shopName,
  required DateTime now,
  String? token,
  List<String>? choices,
}) => Rating(
  token: token ?? newRatingToken(),
  shopId: shopId,
  orderId: order.id,
  orderNumber: order.orderNumber,
  shopName: shopName,
  device: [
    order.brand,
    order.model,
  ].where((s) => s.trim().isNotEmpty).join(' '),
  customerFirstName: firstNameOf(order.customerName),
  createdAt: now,
  offered: _offeredFrom(choices, sale: false),
);

/// The request the shop writes for a bill: the first thing bought, never a
/// price or an IMEI.
Rating ratingRequestForSale({
  required Sale sale,
  required String shopId,
  required String shopName,
  required DateTime now,
  String? token,
  List<String>? choices,
}) => Rating(
  token: token ?? newRatingToken(),
  shopId: shopId,
  orderId: '',
  saleId: sale.id,
  orderNumber: sale.invoiceNumber,
  shopName: shopName,
  device: sale.items.isEmpty ? '' : _withoutLongNumbers(sale.items.first),
  customerFirstName: firstNameOf(sale.customerName),
  createdAt: now,
  offered: _offeredFrom(choices, sale: true),
);

/// A line's words with any IMEI typed into them taken out.
String _withoutLongNumbers(SaleItem item) => item.description
    .replaceAll(RegExp(r'\(?\b\d{14,17}\b\)?'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The site path of a rating link.
String ratingPath(String token) => '/rate/$token';

/// The full link, when the shop has said where its public pages live.
///
/// Null without a base: a link the customer cannot open is worse than none,
/// and the page that shares it says what to set instead.
/// The free web address Firebase gives this app's project. The customer's
/// rating page (hosting/rate.html) is published there with
/// `firebase deploy --only hosting`, once — nothing to type in Settings.
String defaultRatingAddress(String projectId) => 'https://$projectId.web.app/';

/// Where rating links point: the shop's own web address when one is set in
/// Settings, otherwise the project's free address. Null when neither is
/// known (Firebase did not start).
String? ratingAddress({required String shopAddress, String? projectId}) {
  final own = shopAddress.trim();
  if (own.isNotEmpty) return own;
  if (projectId == null || projectId.trim().isEmpty) return null;
  return defaultRatingAddress(projectId.trim());
}

Uri? ratingLink(String? publicBase, String token) {
  final base = (publicBase ?? '').trim();
  if (base.isEmpty) return null;
  final parsed = Uri.tryParse(base.endsWith('/') ? base : '$base/');
  if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) return null;
  return parsed.resolve('rate/$token');
}

/// The WhatsApp message that carries the link.
String ratingMessage({
  required String shopName,
  required String firstName,
  required String device,
  required Uri link,
  bool sale = false,
}) {
  final hello = firstName.isEmpty ? 'Hello' : 'Hello $firstName';
  final shop = shopName.isEmpty ? 'us' : shopName;
  final what = device.isEmpty ? 'your phone' : 'your $device';
  if (sale) {
    return '$hello, thank you for buying from $shop. '
        'How did we do? It takes ten seconds: $link';
  }
  return '$hello, thank you for trusting $shop with $what. '
      'How did we do? It takes ten seconds: $link';
}

/// Why an answer was refused.
enum RatingRefusal {
  noStars,
  badStars,
  commentTooLong,
  alreadyAnswered,

  /// No such rating (a wrong link, or a request that has not reached the
  /// server yet). Said as that, never as "already rated".
  notFound,
}

/// Checks an answer before it is written. Null means it may be saved.
RatingRefusal? validateAnswer(Rating current, int? stars, String comment) {
  if (current.answered) return RatingRefusal.alreadyAnswered;
  if (stars == null) return RatingRefusal.noStars;
  if (stars < 1 || stars > 5) return RatingRefusal.badStars;
  if (comment.trim().length > kRatingCommentMax) {
    return RatingRefusal.commentTooLong;
  }
  return null;
}

/// What the admin page shows at the top.
class RatingSummary {
  const RatingSummary({
    required this.sent,
    required this.answered,
    required this.average,
    required this.byStars,
  });

  final int sent;
  final int answered;

  /// Over answered ratings only; null when nobody has answered.
  final double? average;

  /// Count per star, index 0 = one star.
  final List<int> byStars;

  /// Share of links that got an answer, 0–1; null when none were sent.
  double? get responseRate => sent == 0 ? null : answered / sent;
}

RatingSummary summarize(
  Iterable<Rating> ratings, {
  int? Function(Rating)? starsOf,
}) {
  var sent = 0;
  var total = 0;
  final byStars = List.filled(5, 0);
  for (final r in ratings) {
    sent++;
    final s = starsOf == null ? r.stars : starsOf(r);
    if (s == null) continue;
    byStars[s - 1]++;
    total += s;
  }
  final answered = byStars.fold(0, (a, b) => a + b);
  return RatingSummary(
    sent: sent,
    answered: answered,
    average: answered == 0 ? null : total / answered,
    byStars: byStars,
  );
}

/// Newest answers first, then requests still waiting, newest first.
List<Rating> sortedForAdmin(Iterable<Rating> ratings) {
  int byTime(DateTime? a, DateTime? b) =>
      (b ?? DateTime(0)).compareTo(a ?? DateTime(0));
  final answered = ratings.where((r) => r.answered).toList()
    ..sort((a, b) => byTime(a.ratedAt, b.ratedAt));
  final waiting = ratings.where((r) => !r.answered).toList()
    ..sort((a, b) => byTime(a.createdAt, b.createdAt));
  return [...answered, ...waiting];
}

/// ONE PART, OVER MANY RATINGS: its average, and what customers tapped.
class PartSummary {
  const PartSummary({
    required this.part,
    required this.average,
    required this.count,
    required this.complaints,
  });

  final RatingPart part;
  final double average;
  final int count;

  /// The poor answers tapped for it, most often first.
  final List<(String, int)> complaints;

  /// Below 4 on average: this is the part to look at.
  bool get weak => average < 4;
}

/// Each part somebody has rated, in the order the parts are asked.
List<PartSummary> summarizeParts(Iterable<Rating> ratings) {
  final out = <PartSummary>[];
  for (final part in RatingPart.values) {
    var total = 0, count = 0;
    final told = <String, int>{};
    for (final r in ratings) {
      final s = r.partStars[part];
      if (s == null) continue;
      total += s;
      count++;
      for (final c in ratingChoicesFor(r.picked, part, 'low')) {
        told[c] = (told[c] ?? 0) + 1;
      }
    }
    if (count == 0) continue;
    final complaints = [for (final e in told.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
    out.add(
      PartSummary(
        part: part,
        average: total / count,
        count: count,
        complaints: complaints,
      ),
    );
  }
  return out;
}

/// ONE TECHNICIAN'S RATINGS (owner: "rating should be on the technician who
/// repaired it").
///
/// A rating belongs to the job, and the job names its technician: so the
/// technician is read from the repair when ratings are shown, not written
/// on the rating. The customer's page therefore never carries a staff name,
/// and ratings asked before this existed count too.
class TechnicianRatings {
  const TechnicianRatings({
    required this.key,
    required this.name,
    required this.ratings,
    this.sells = false,
  });

  /// Who, as one key: the account when the job has one, else the name as
  /// typed (case and spaces ignored); empty for "no technician".
  final String key;

  /// The name to show; empty for "no technician".
  final String name;
  final List<Rating> ratings;

  /// A salesperson here (rated on bills only), not a technician.
  final bool sells;

  RatingSummary get summary =>
      summarize(ratings, starsOf: (r) => r.personStars);
}

String _personKey(String uid, String name) {
  if (uid.trim().isNotEmpty) return 'uid:${uid.trim()}';
  final key = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  return key.isEmpty ? '' : 'name:$key';
}

/// The key a job's technician is counted under. An outside person who did
/// the job alone is counted under their own name, never as "nobody".
String technicianKey(ServiceOrder? order) {
  if (order == null) return '';
  final key = _personKey(order.technicianUid, order.technician);
  if (key.isNotEmpty || !order.outsideOnly) return key;
  return 'outside:${_personKey('', order.outsideLabourBy)}';
}

/// The key a bill's salesperson is counted under.
String salespersonKey(Sale? sale) =>
    sale == null ? '' : _personKey(sale.soldByUid, sale.soldBy);

/// [ratings] grouped by the technician of each job and the salesperson of
/// each bill ([orderOf] and [saleOf] find them; null when not known). Best
/// average first among those with answers, then by how many answered;
/// nobody named last.
List<TechnicianRatings> ratingsByTechnician(
  Iterable<Rating> ratings,
  ServiceOrder? Function(String orderId) orderOf, {
  Sale? Function(String saleId)? saleOf,
}) {
  final groups = <String, List<Rating>>{};
  final names = <String, String>{};
  for (final r in ratings) {
    final order = r.isSale ? null : orderOf(r.orderId);
    final sale = r.isSale ? saleOf?.call(r.saleId) : null;
    final key = r.isSale ? salespersonKey(sale) : technicianKey(order);
    groups.putIfAbsent(key, () => []).add(r);
    final name = (r.isSale ? sale?.soldBy : order?.workedBy)?.trim() ?? '';
    if (key.isNotEmpty && name.isNotEmpty) names.putIfAbsent(key, () => name);
  }
  final out = [
    for (final e in groups.entries)
      TechnicianRatings(
        key: e.key,
        name: names[e.key] ?? '',
        ratings: e.value,
        sells: e.value.every((r) => r.isSale),
      ),
  ];
  out.sort((a, b) {
    if (a.key.isEmpty != b.key.isEmpty) return a.key.isEmpty ? 1 : -1;
    final x = a.summary, y = b.summary;
    final byAvg = (y.average ?? -1).compareTo(x.average ?? -1);
    if (byAvg != 0) return byAvg;
    final byCount = y.answered.compareTo(x.answered);
    if (byCount != 0) return byCount;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return out;
}
