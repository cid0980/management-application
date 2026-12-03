/// WHEN A NEW OPTION LOOKS LIKE ONE THE SHOP ALREADY HAS
///
/// A list that grows by itself fills up with the same thing said twice:
/// "Battery drain" and "Battery dropping", "Samsung" and "Samsng". Exactly the
/// same value (ignoring case and spaces) is already dealt with by
/// [normalizeOption]; this is for the ones that are only CLOSE. The form asks
/// "use the one you have, or add yours as new?" before anything is added.
///
/// One rule for every list: complaints, accessories, expense types, brands,
/// colours, suppliers, categories.
library;

import 'option_set.dart';
import 'shop_settings.dart' show OptionKind;

/// Words that say nothing about WHICH thing it is, so sharing them is not
/// "similar".
const Set<String> _filler = {
  'the',
  'and',
  'not',
  'with',
  'for',
  'issue',
  'issues',
  'problem',
  'problems',
  'fault',
  'error',
  'wrong',
  'bad',
  'phone',
  'mobile',
  'other',
  // How a part is, not which part: "Speaker not working" and "Earpiece not
  // working" are different things.
  'working',
  'broken',
  'damaged',
  'faulty',
  'detected',
  'failed',
  'loose',
  'dead',
};

/// A word cut down to its stem, so "charging", "charge" and "charged" meet.
String _stem(String w) {
  var s = w;
  for (final suffix in const ['ing', 'ed', 'es', 's', 'e']) {
    if (s.length - suffix.length >= 3 && s.endsWith(suffix)) {
      s = s.substring(0, s.length - suffix.length);
      break;
    }
  }
  // "dropping" > "dropp" > "drop"
  if (s.length >= 4 && s[s.length - 1] == s[s.length - 2]) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}

Set<String> _stems(String normalized) => {
  for (final w in normalized.split(RegExp(r'[^a-z0-9]+')))
    if (w.length >= 3 && !_filler.contains(w)) _stem(w),
};

String _digits(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

int _distance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        cur[j - 1] + 1,
        prev[j] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Whether sharing a word makes two values of this list "close": the lists of
/// the shop's own words (complaints, accessories, expense types, categories),
/// not brands, colours, sizes or suppliers, where it would flag every iPhone.
bool optionKindSharesWords(OptionKind kind) => switch (kind) {
  OptionKind.complaintTypes ||
  OptionKind.accessories ||
  OptionKind.expenseKinds ||
  OptionKind.categories => true,
  _ => false,
};

/// The values of [existing] that [typed] is close to, closest first (at most
/// three). Never the very same value: that is not new at all.
///
/// Close means: one contains the other ("Screen" in "Screen crack"), or they
/// are a typo apart ("Samsng"). With [sharedWords] (complaints, accessories,
/// expense types) sharing a word also counts ("Battery dropping" and "Battery
/// drain"); for brands, colours and models it does not, or "iPhone 11" would
/// be "similar" to every other iPhone.
List<String> similarOptions(
  String typed,
  Iterable<String> existing, {
  bool sharedWords = false,
}) {
  final key = normalizeOption(typed);
  if (key.isEmpty) return const [];
  final mine = _stems(key);
  final scored = <(double, String)>[];
  for (final value in existing) {
    final other = normalizeOption(value);
    if (other.isEmpty || other == key) continue;
    var score = 0.0;
    // "iPhone 12" and "iPhone 11", "Galaxy A5" and "Galaxy A54": numbers that
    // differ make two different models, never one spelled twice.
    final sameNumbers = _digits(key) == _digits(other);
    final longest = key.length > other.length ? key.length : other.length;
    final shortest = key.length < other.length ? key.length : other.length;
    if (sameNumbers &&
        shortest >= 4 &&
        (key.contains(other) || other.contains(key))) {
      score = 0.9;
    }
    if (sameNumbers && longest >= 5) {
      final sim = 1 - _distance(key, other) / longest;
      if (sim >= 0.8 && sim > score) score = sim;
    }
    if (sharedWords) {
      final shared = mine.intersection(_stems(other)).length;
      if (shared > 0) {
        final s = 0.5 + 0.1 * shared;
        if (s > score) score = s;
      }
    }
    if (score > 0) scored.add((score, value));
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final s in scored.take(3)) s.$2];
}
