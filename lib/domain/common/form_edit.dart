/// AN EDIT CHANGES ONLY WHAT WAS CHANGED IN IT
///
/// A form is filled from the record as it was when the form opened. By the
/// time Save is pressed, another phone may have sold the phone, taken a
/// payment or closed the job. Writing the whole form back put all of that
/// back to how it was (agy report B-6, B-7).
///
/// So a save compares three copies: the record as the form [opened] it, the
/// record as the form left it ([edited]), and the record as it is now
/// ([current]). Only what differs between the first two is written.
library;

import 'package:collection/collection.dart';

const _deep = DeepCollectionEquality();

class FormEdit {
  const FormEdit(this.set, this.cleared);

  /// The fields to write, with their new values.
  final Map<String, Object?> set;

  /// The fields emptied in the form that are not stored when empty: to be
  /// taken off the record, or a merged save would keep the old value.
  final Set<String> cleared;

  /// [current] with this edit made on it.
  Map<String, Object?> on(Map<String, Object?> current) =>
      {...current, ...set}..removeWhere((key, _) => cleared.contains(key));
}

/// What the form changed. [skip] names the fields it never writes (worked
/// out from others, or kept by the store).
///
/// A list that only had items added in the form gets those items added to
/// the list as it is now, so a photo or a payment added on another phone
/// meanwhile stays.
FormEdit formEdit({
  required Map<String, Object?> opened,
  required Map<String, Object?> edited,
  required Map<String, Object?> current,
  Set<String> skip = const {},
}) {
  final set = <String, Object?>{};
  final cleared = <String>{};
  for (final key in {...opened.keys, ...edited.keys}) {
    if (skip.contains(key)) continue;
    final was = opened[key];
    if (!edited.containsKey(key)) {
      if (current.containsKey(key)) cleared.add(key);
      continue;
    }
    final now = edited[key];
    if (_deep.equals(was, now)) continue;
    set[key] = _grown(was, now, current[key]) ?? now;
  }
  return FormEdit(set, cleared);
}

List<Object?>? _grown(Object? was, Object? now, Object? current) {
  if (now is! List || current is! List) return null;
  final before = was is List ? was : const [];
  if (now.length <= before.length) return null;
  if (!_deep.equals(before, now.sublist(0, before.length))) return null;
  return [...current, ...now.sublist(before.length)];
}
