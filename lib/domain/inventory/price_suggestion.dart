/// A SELLING PRICE TO START FROM
///
/// The Money step's selling price is required, and the shop usually knows
/// it: it has sold the same brand and model before. The price history line
/// already says "sold N before, on average ₹X"; this puts that same average
/// into the empty box as a starting point, so it only needs a look, not
/// typing. The box stays required and the person can change it.
library;

import 'second_hand_device.dart';
import 'stock_list.dart';

/// What this brand and model sold for on average before (whole rupees), the
/// same figure the price history line shows, or null when the shop has not
/// sold one. Case and spacing are ignored, as in [priceHistoryFor].
num? suggestedSellingPrice(
  Iterable<SecondHandDevice> all, {
  required String brand,
  required String model,
  String? excludeId,
}) {
  final average = priceHistoryFor(
    all,
    brand: brand,
    model: model,
    excludeId: excludeId,
  )?.soldAverage;
  return average == null || average <= 0 ? null : average;
}

/// What the selling price box should be set to for [suggestion], or null to
/// leave it as it is.
///
/// The form only ever fills a box that is empty, or one still holding its own
/// earlier suggestion ([lastSuggested]) — a price the person typed is never
/// written over. A stale suggestion of its own, for a model that has no
/// history any more (the model was changed), is cleared rather than left in.
///
/// [clearedByHand]: the person emptied a price that was in the box. The box
/// stays empty then: the price waits for an admin, as it may (bug review
/// 2026-12-23, #31; it came back on every Back to Money).
String? askingPriceToFill({
  required String current,
  required String? lastSuggested,
  required num? suggestion,
  bool clearedByHand = false,
}) {
  final text = current.trim();
  if (clearedByHand && text.isEmpty) return null;
  final untouched =
      text.isEmpty || (lastSuggested != null && text == lastSuggested);
  if (!untouched) return null;
  final next = suggestion == null || suggestion <= 0 ? '' : '$suggestion';
  return next == text ? null : next;
}
