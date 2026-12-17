import 'form_draft.dart';

/// A kept form that may have a laptop check under way: a repair being taken
/// in, or a phone being bought. What the Drafts pages and the "phone is read"
/// message need of either.
abstract class LaptopDraft {
  const LaptopDraft(this.draft);

  final FormDraft draft;

  String get key => draft.key;

  /// One of the form's own values, as text.
  String text(String field) => (draft.values[field] ?? '').toString().trim();

  /// Whose phone it is.
  String get name;
  String get phone;

  String get device =>
      [text('brand'), text('model')].where((p) => p.isNotEmpty).join(' ');

  /// Where the laptop check stands (LaptopStand by name), and which it is.
  String get laptop => text('laptop');
  String get checkupId => text('checkupId');
  String get shopId => text('shopId');

  /// [draft] with what the laptop [read] in its empty boxes, as the form will
  /// fill them when it opens.
  FormDraft filledWith(Map<String, String> read) => FormDraft(
    key: key,
    savedAt: draft.savedAt,
    values: {
      ...draft.values,
      for (final e in read.entries)
        if (text(e.key).isEmpty) e.key: e.value,
    },
  );
}
