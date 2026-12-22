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
/// - **Stars first, the rest is optional** (owner, 2026-12-22). After the
///   stars the customer may answer four yes/no questions and tap reasons:
///   "what went wrong" for 1 to 3 stars, "what you liked" for 4 or 5. Only
///   ids from the lists below are kept, so the public page cannot be used to
///   store anything else, and `firestore.rules` checks the same lists.
library;

import 'dart:math';

import '../common/dates.dart';
import '../service/order_state.dart';
import '../service/service_order.dart';

/// Longest comment accepted. Matched by `firestore.rules`.
const int kRatingCommentMax = 500;

/// The yes/no questions after the stars, by id (stored), in the order asked.
/// Matched by `firestore.rules` and `hosting/rate-core.js`.
const List<String> kRatingQuestions = ['service', 'staff', 'onTime', 'price'];

/// "What went wrong", offered for 1 to 3 stars.
const List<String> kRatingBadReasons = [
  'late',
  'notFixed',
  'rude',
  'tooCostly',
];

/// "What you liked", offered for 4 or 5 stars.
const List<String> kRatingGoodReasons = [
  'fast',
  'friendly',
  'goodWork',
  'fairPrice',
];

/// 4 and 5 stars ask what was liked; 1 to 3 ask what went wrong.
bool isGoodRating(int stars) => stars >= 4;

/// The reasons offered for [stars].
List<String> reasonsFor(int stars) =>
    isGoodRating(stars) ? kRatingGoodReasons : kRatingBadReasons;

/// Only known questions with a yes or a no.
Map<String, bool> cleanAnswers(Map<Object?, Object?>? raw) => {
  for (final q in kRatingQuestions)
    if (raw != null && raw[q] is bool) q: raw[q] as bool,
};

/// Only known reasons, each once, in list order. With [stars], only the
/// reasons offered for that many stars (a reason picked before the stars
/// were changed is dropped).
List<String> cleanReasons(Iterable<Object?>? raw, {int? stars}) {
  final picked = {...?raw?.map((e) => '$e')};
  final allowed = stars == null
      ? [...kRatingBadReasons, ...kRatingGoodReasons]
      : reasonsFor(stars);
  return [
    for (final r in allowed)
      if (picked.contains(r)) r,
  ];
}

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
    this.answers = const {},
    this.reasons = const [],
  });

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

  /// The yes/no answers the customer gave, by question id
  /// ([kRatingQuestions]); a question skipped is not in it.
  final Map<String, bool> answers;

  /// The reasons tapped ([kRatingBadReasons] or [kRatingGoodReasons]).
  final List<String> reasons;

  bool get answered => stars != null;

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
      // Old ratings have neither: nothing answered, nothing tapped.
      answers: m['answers'] is Map
          ? cleanAnswers(m['answers'] as Map)
          : const {},
      reasons: m['reasons'] is Iterable
          ? cleanReasons(m['reasons'] as Iterable)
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
  };

  Rating answeredWith(
    int stars,
    String comment,
    DateTime at, {
    Map<String, bool> answers = const {},
    List<String> reasons = const [],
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
    answers: cleanAnswers(answers),
    reasons: cleanReasons(reasons, stars: stars),
  );
}

/// Whether this job may be asked for a rating.
bool canRequestRating(ServiceOrder order) => isClosed(order.status);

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
);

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
}) {
  final hello = firstName.isEmpty ? 'Hello' : 'Hello $firstName';
  final shop = shopName.isEmpty ? 'us' : shopName;
  final what = device.isEmpty ? 'your phone' : 'your $device';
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

RatingSummary summarize(Iterable<Rating> ratings) {
  var sent = 0;
  var total = 0;
  final byStars = List.filled(5, 0);
  for (final r in ratings) {
    sent++;
    final s = r.stars;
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

/// WHAT THE ANSWERS SAY, BEYOND THE STARS
///
/// For each yes/no question: how many said yes out of how many answered it
/// (a question skipped counts for neither). For each reason: how many
/// tapped it. Old ratings, with no answers, add nothing here.
class RatingDetails {
  const RatingDetails({
    required this.yes,
    required this.asked,
    required this.reasons,
  });

  /// Per question id: yes count.
  final Map<String, int> yes;

  /// Per question id: how many answered it at all.
  final Map<String, int> asked;

  /// Per reason id: how many tapped it.
  final Map<String, int> reasons;

  /// Share who said yes, 0–1; null when nobody answered [question].
  double? yesShare(String question) {
    final n = asked[question] ?? 0;
    return n == 0 ? null : (yes[question] ?? 0) / n;
  }

  /// The reasons from [ids] that were tapped, most tapped first.
  List<MapEntry<String, int>> top(List<String> ids) {
    final out = [
      for (final id in ids)
        if ((reasons[id] ?? 0) > 0) MapEntry(id, reasons[id]!),
    ];
    out.sort((a, b) => b.value.compareTo(a.value));
    return out;
  }

  /// Anything at all beyond the stars.
  bool get isEmpty =>
      asked.values.every((n) => n == 0) && reasons.values.every((n) => n == 0);
}

RatingDetails detailsOf(Iterable<Rating> ratings) {
  final yes = {for (final q in kRatingQuestions) q: 0};
  final asked = {for (final q in kRatingQuestions) q: 0};
  final reasons = <String, int>{};
  for (final r in ratings) {
    if (!r.answered) continue;
    for (final e in r.answers.entries) {
      if (!asked.containsKey(e.key)) continue;
      asked[e.key] = asked[e.key]! + 1;
      if (e.value) yes[e.key] = yes[e.key]! + 1;
    }
    for (final id in r.reasons) {
      reasons[id] = (reasons[id] ?? 0) + 1;
    }
  }
  return RatingDetails(yes: yes, asked: asked, reasons: reasons);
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
  });

  /// Who, as one key: the account when the job has one, else the name as
  /// typed (case and spaces ignored); empty for "no technician".
  final String key;

  /// The name to show; empty for "no technician".
  final String name;
  final List<Rating> ratings;

  RatingSummary get summary => summarize(ratings);
}

/// The key a job's technician is counted under.
String technicianKey(ServiceOrder? order) {
  if (order == null) return '';
  if (order.technicianUid.trim().isNotEmpty) {
    return 'uid:${order.technicianUid.trim()}';
  }
  final name = order.technician.trim().toLowerCase().replaceAll(
    RegExp(r'\s+'),
    ' ',
  );
  return name.isEmpty ? '' : 'name:$name';
}

/// [ratings] grouped by the technician of each job ([orderOf] finds the
/// job; null when it is not known). Best average first among those with
/// answers, then by how many answered; "no technician" last.
List<TechnicianRatings> ratingsByTechnician(
  Iterable<Rating> ratings,
  ServiceOrder? Function(String orderId) orderOf,
) {
  final groups = <String, List<Rating>>{};
  final names = <String, String>{};
  for (final r in ratings) {
    final order = orderOf(r.orderId);
    final key = technicianKey(order);
    groups.putIfAbsent(key, () => []).add(r);
    final name = order?.technician.trim() ?? '';
    if (key.isNotEmpty && name.isNotEmpty) names.putIfAbsent(key, () => name);
  }
  final out = [
    for (final e in groups.entries)
      TechnicianRatings(key: e.key, name: names[e.key] ?? '', ratings: e.value),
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
