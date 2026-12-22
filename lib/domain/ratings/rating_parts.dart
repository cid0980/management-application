/// RATED PART BY PART (owner, 2026-12-22)
///
/// Besides the one rating for everything, the customer may rate the person
/// who helped, the work (a repair, or what was bought) and the time and
/// price, each with stars and ready answers to tap. Every part can be
/// skipped, so the shop sees which part is weak without asking too much.
///
/// A ready answer is one string: `part/level/word`. The level is `high` (4 or
/// 5 stars) or `low` (1 to 3). A word starting with `@` is one of the usual
/// ones, shown in the reader's language; anything else is the shop's own
/// words, shown as typed. The usual list is written three times, because the
/// customer's page and the rules cannot read this file: here, `CHOICES` in
/// hosting/rate-core.js and `usualChoices()` in firestore.rules.
library;

enum RatingPart {
  who,
  repair,
  sale,
  time;

  static RatingPart? fromName(String name) =>
      values.where((p) => p.name == name).firstOrNull;
}

/// What is rated one by one, in order, for a bill or a repair.
List<RatingPart> ratingPartsFor({required bool sale}) => [
  RatingPart.who,
  sale ? RatingPart.sale : RatingPart.repair,
  RatingPart.time,
];

const List<String> kUsualRatingChoices = [
  'who/high/@friendly',
  'who/high/@explained',
  'who/high/@quick',
  'who/low/@rude',
  'who/low/@unexplained',
  'who/low/@waited',
  'repair/high/@works',
  'repair/high/@neat',
  'repair/high/@safe',
  'repair/low/@notfixed',
  'repair/low/@newproblem',
  'repair/low/@untidy',
  'sale/high/@quality',
  'sale/high/@wanted',
  'sale/high/@choice',
  'sale/low/@notastold',
  'sale/low/@fault',
  'sale/low/@fewchoices',
  'time/high/@ontime',
  'time/high/@goodprice',
  'time/low/@slow',
  'time/low/@costly',
  'time/low/@surprise',
];

/// Longest ready answer the shop may type, and how many in one list: the
/// customer's page has to stay one screen.
const int kRatingChoiceMax = 40;
const int kRatingChoicesPerList = 8;

String ratingLevel(int stars) => stars >= 4 ? 'high' : 'low';

String ratingChoice(RatingPart part, String level, String word) =>
    '${part.name}/$level/$word';

/// The answer without its part and level: `@slow`, or the shop's own words.
String ratingWord(String choice) => choice.split('/').skip(2).join('/');

/// The ready answers in [choices] for one part and level, in order.
List<String> ratingChoicesFor(
  Iterable<String> choices,
  RatingPart part,
  String level,
) => [
  for (final c in choices)
    if (c.startsWith('${part.name}/$level/')) c,
];

/// What the customer has given so far. Changing a part's stars from good to
/// poor (or back) drops what was tapped for the other kind, and skipping a
/// part drops its stars and answers: "Friendly" never goes with one star.
class RatingDraft {
  final Map<RatingPart, int> stars = {};
  final Set<String> picked = {};

  void setStars(RatingPart part, int value) {
    stars[part] = value;
    final keep = '${part.name}/${ratingLevel(value)}/';
    picked.removeWhere(
      (c) => c.startsWith('${part.name}/') && !c.startsWith(keep),
    );
  }

  void skip(RatingPart part) {
    stars.remove(part);
    picked.removeWhere((c) => c.startsWith('${part.name}/'));
  }

  void toggle(String choice) {
    if (!picked.remove(choice)) picked.add(choice);
  }
}
