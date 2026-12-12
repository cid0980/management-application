/// THE PHONE MODELS A PRODUCT FITS ("T12, T67")
///
/// A case, a screen guard or a battery fits certain phones. The shop types
/// their model names once on the product, and the product then turns up
/// when anyone searches for that model — at the counter, with the
/// customer's phone in hand.
///
/// **Typed as a list, one space apart.** Owner: "auto comma after entering
/// like t12, t67, when click space". A space (or a comma) after a model
/// becomes ", ", so the next one starts at once; a second space, or a space
/// with nothing before it, adds nothing. Deleting back over ", " takes the
/// comma with it, so the box never fights the person. A model name that has
/// a space inside it ("Note 12") is therefore typed without it ("Note12");
/// search still finds it with "note 12", since each word is looked for.
library;

/// The models in [text]: split at commas and spaces, trimmed, no empty
/// ones, no repeats (case ignored), in the order typed.
List<String> parseModelList(String text) {
  final seen = <String>{};
  return [
    for (final part in text.split(RegExp(r'[,\s]+')))
      if (part.trim().isNotEmpty && seen.add(part.trim().toLowerCase()))
        part.trim(),
  ];
}

/// The models as the box shows them: "T12, T67".
String modelListText(Iterable<String> models) => models.join(', ');

/// What the box holds after an edit: [before] was its text, [after] what the
/// keyboard made of it, [cursor] where the cursor is in [after]. Returns the
/// text to show and where the cursor goes.
///
/// - A space or comma typed after a model: ", " in its place.
/// - A space or comma typed at the start, or right after ", ": dropped.
/// - Deleting the space of a ", " at the end: the comma goes too.
/// - Anything pasted (or a keyboard suggestion of several letters at once):
///   the whole box tidied to "A, B, C", a separator kept at the end if the
///   paste ended with one.
({String text, int cursor}) typeModelList(
  String before,
  String after,
  int cursor,
) {
  if (after.length < before.length) {
    // Back over the space of a trailing ", ": the comma goes with it.
    if (before.endsWith(', ') &&
        after == before.substring(0, before.length - 1)) {
      final text = after.substring(0, after.length - 1);
      return (text: text, cursor: text.length);
    }
    return (text: after, cursor: cursor);
  }
  final added = after.length - before.length;
  final start = cursor - added;
  final typedOne =
      added == 1 &&
      start >= 0 &&
      after.substring(0, start) == before.substring(0, start) &&
      after.substring(cursor) == before.substring(start);
  if (typedOne) {
    final ch = after[start];
    if (ch != ' ' && ch != ',') return (text: after, cursor: cursor);
    final head = before.substring(0, start).trimRight();
    final tail = before.substring(start).trimLeft();
    if (head.isEmpty || head.endsWith(',')) {
      // Nothing to separate yet: the keypress adds nothing.
      final text = before.substring(0, start) + before.substring(start);
      return (text: text, cursor: start);
    }
    final tailStart = tail.startsWith(',')
        ? tail.substring(1).trimLeft()
        : tail;
    final text = '$head, $tailStart';
    return (text: text, cursor: head.length + 2);
  }
  if (added > 1) {
    final endsOpen = RegExp(r'[,\s]$').hasMatch(after);
    final models = parseModelList(after);
    var text = modelListText(models);
    if (endsOpen && text.isNotEmpty) text = '$text, ';
    return (text: text, cursor: text.length);
  }
  return (text: after, cursor: cursor);
}
