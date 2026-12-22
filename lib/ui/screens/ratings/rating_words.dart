import '../../../domain/ratings/rating_parts.dart';
import '../../../l10n/app_localizations.dart';

/// A ready answer in the reader's language: one of the usual ones
/// translated, or the shop's own words as they were typed.
String ratingChoiceText(AppLocalizations l10n, String choice) {
  final word = ratingWord(choice);
  return switch (word) {
    '@friendly' => l10n.rateSayFriendly,
    '@explained' => l10n.rateSayExplained,
    '@quick' => l10n.rateSayQuick,
    '@rude' => l10n.rateSayRude,
    '@unexplained' => l10n.rateSayUnexplained,
    '@waited' => l10n.rateSayWaited,
    '@works' => l10n.rateSayWorks,
    '@neat' => l10n.rateSayNeat,
    '@safe' => l10n.rateSaySafe,
    '@notfixed' => l10n.rateSayNotfixed,
    '@newproblem' => l10n.rateSayNewproblem,
    '@untidy' => l10n.rateSayUntidy,
    '@quality' => l10n.rateSayQuality,
    '@wanted' => l10n.rateSayWanted,
    '@choice' => l10n.rateSayChoice,
    '@notastold' => l10n.rateSayNotastold,
    '@fault' => l10n.rateSayFault,
    '@fewchoices' => l10n.rateSayFewchoices,
    '@ontime' => l10n.rateSayOntime,
    '@goodprice' => l10n.rateSayGoodprice,
    '@slow' => l10n.rateSaySlow,
    '@costly' => l10n.rateSayCostly,
    '@surprise' => l10n.rateSaySurprise,
    _ => word,
  };
}

/// A part as the customer is asked about it.
String ratingPartQuestion(AppLocalizations l10n, RatingPart part) =>
    switch (part) {
      RatingPart.who => l10n.ratePartWho,
      RatingPart.repair => l10n.ratePartRepair,
      RatingPart.sale => l10n.ratePartSale,
      RatingPart.time => l10n.ratePartTime,
    };

/// The same part as the shop reads about it.
String ratingPartName(AppLocalizations l10n, RatingPart part) => switch (part) {
  RatingPart.who => l10n.ratingsPartWho,
  RatingPart.repair => l10n.ratePartRepair,
  RatingPart.sale => l10n.ratingsPartSale,
  RatingPart.time => l10n.ratePartTime,
};

/// What is asked after the stars: what was liked, or what went wrong.
String ratingAsk(AppLocalizations l10n, int stars) => stars >= 4
    ? l10n.rateLike
    : stars == 3
    ? l10n.rateBetter
    : l10n.rateWrong;
