/// SEARCHING A LIST THAT IS ALREADY IN MEMORY
///
/// Every list in the app is loaded and then filtered in the hand, not
/// re-queried: Firestore cannot do a substring match, and the lists are small
/// enough that the shop would rather have an instant answer than a correct
/// index. One matcher, so searching stock behaves the way searching customers
/// does.
///
/// A query is split on whitespace and EVERY word has to land somewhere in the
/// row. Typing `samsung 128` should find the 128 GB Samsung, not every Samsung
/// and everything with a 128 in it.
library;

import 'phone.dart';

String _fold(String s) => s.toLowerCase().trim();

/// Whether [fields] — any of the row's searchable text — matches [query].
///
/// An empty query matches everything: a list with nothing typed into the box
/// is the whole list, not an empty one.
bool matchesQuery(String? query, Iterable<String?> fields) {
  final raw = query ?? '';
  final words = _fold(raw).split(RegExp(r'\s+'))..removeWhere((w) => w.isEmpty);
  if (words.isEmpty) return true;

  final haystack = fields
      .whereType<String>()
      .map(_fold)
      .where((f) => f.isNotEmpty)
      .join(' ');
  if (haystack.isEmpty) return false;

  // A number typed into the box is matched against the digits of the row too,
  // so `9876543210` finds a seller stored as `+91 98765 43210`.
  final digitsOnly = raw.replaceAll(RegExp(r'\D'), '');
  if (digitsOnly.length >= 4) {
    final rowDigits = fields
        .whereType<String>()
        .map((f) => f.replaceAll(RegExp(r'\D'), ''))
        .where((f) => f.isNotEmpty)
        .join(' ');
    if (rowDigits.contains(digitsOnly)) return true;
    if (fields.any((f) => samePhone(f, digitsOnly))) return true;
  }

  return words.every(haystack.contains);
}

/// Where in [text] the words of [query] are, for colouring them in a list:
/// the same rule as [matchesQuery], so what is coloured is why the row is
/// there. In order, never overlapping.
List<({int start, int end})> matchRanges(String text, String? query) {
  final raw = query ?? '';
  final words = _fold(raw).split(RegExp(r'\s+'))..removeWhere((w) => w.isEmpty);
  final low = text.toLowerCase();
  // A letter or two grow when made small, and the places would be wrong.
  if (words.isEmpty || low.length != text.length) return const [];

  final found = <({int start, int end})>[];
  for (final w in words.toSet()) {
    for (var at = low.indexOf(w); at >= 0; at = low.indexOf(w, at + w.length)) {
      found.add((start: at, end: at + w.length));
    }
  }
  // A number is found whatever spaces it is typed or kept with.
  final digits = normalizePhone(raw);
  if (digits.length >= 4) {
    final places = [
      for (var i = 0; i < text.length; i++)
        if (RegExp(r'\d').hasMatch(text[i])) i,
    ];
    final at = places.map((i) => text[i]).join().indexOf(digits);
    if (at >= 0) {
      found.add((start: places[at], end: places[at + digits.length - 1] + 1));
    }
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  final joined = <({int start, int end})>[];
  for (final r in found) {
    if (joined.isNotEmpty && r.start <= joined.last.end) {
      final last = joined.removeLast();
      joined.add((start: last.start, end: r.end > last.end ? r.end : last.end));
    } else {
      joined.add(r);
    }
  }
  return joined;
}
