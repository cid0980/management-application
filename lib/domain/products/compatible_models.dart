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
///
/// **Only a comma separates what is stored.** The glass brought in from the
/// old app has its models as one text ("SAM A20/A30/A40S A31/A32 4G"), and
/// the owner wants it kept as one model (30 December 2026). So the space
/// makes its comma while typing, and nothing is cut at a space afterwards:
/// not on opening a record, and not on saving an edit.
library;

/// The models in [text]: split at commas only, trimmed, a line break or
/// several spaces inside one made a single space, no empty ones, no repeats
/// (case ignored), in the order typed.
List<String> parseModelList(String text) {
  final seen = <String>{};
  return [
    for (final part
        in text.split(',').map((p) => p.trim().replaceAll(RegExp(r'\s+'), ' ')))
      if (part.isNotEmpty && seen.add(part.toLowerCase())) part,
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
///   what was put in is tidied to "A, B, C", a separator kept at its end if
///   it ended with one. The rest of the box stays as it was.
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
    // What was put in is between the parts both texts share.
    var from = 0;
    while (from < before.length && before[from] == after[from]) {
      from++;
    }
    var same = 0;
    while (same < before.length - from &&
        before[before.length - 1 - same] == after[after.length - 1 - same]) {
      same++;
    }
    final put = after.substring(from, after.length - same);
    final models = [
      for (final m in put.split(RegExp(r'[,\s]+')))
        if (m.isNotEmpty) m,
    ];
    var head = after.substring(0, from);
    var tail = after.substring(after.length - same);
    if (models.isEmpty) return (text: before, cursor: from);
    if (RegExp(r'^[,\s]').hasMatch(put)) {
      head = head.trimRight();
      if (head.isNotEmpty) head = head.endsWith(',') ? '$head ' : '$head, ';
    }
    var middle = modelListText(models);
    if (RegExp(r'[,\s]$').hasMatch(put)) {
      middle = '$middle, ';
      tail = tail.replaceFirst(RegExp(r'^[,\s]+'), '');
    }
    return (text: '$head$middle$tail', cursor: head.length + middle.length);
  }
  return (text: after, cursor: cursor);
}
