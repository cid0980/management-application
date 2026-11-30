/// Up to two initials for a badge, taken from LETTERS only, so an emoji or a
/// digit never ends up as half a broken character in the circle (report 2
/// #28). Tamil and Hindi letters keep their vowel signs ("சு", not "ச").
String initialsOf(String source, {String fallback = '?'}) {
  final letter = RegExp(r'\p{L}\p{M}*', unicode: true);
  final out = <String>[];
  for (final word in source.split(RegExp(r'[\s@._+\-]+'))) {
    final m = letter.firstMatch(word);
    if (m != null) out.add(m.group(0)!.toUpperCase());
    if (out.length == 2) break;
  }
  return out.isEmpty ? fallback : out.join();
}
