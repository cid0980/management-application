import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'big_box.dart';
import '../../data/settings_repository.dart';
import '../../domain/settings/option_set.dart';
import '../../domain/settings/shop_settings.dart';
import '../../domain/settings/similar_options.dart';
import '../../l10n/l10n.dart';
import 'input_sheet.dart';

/// What came of adding a new option: the value to use, and whether it is new
/// to the list (false: the one the shop already has was chosen).
class NewOption {
  const NewOption(this.value, {required this.isNew});
  final String value;
  final bool isNew;
}

/// ADDING AN OPTION, THE ONE WAY
///
/// Asks for the value (unless it was already typed), then:
/// - exactly one the list has (case and spaces aside): that one is used, nothing
///   new is made;
/// - close to one it has ("Battery dropping" ~ "Battery drain"): asks whether
///   to use that instead, or add this as a new one;
/// - otherwise: it is new.
///
/// Every "+ New" and "+ Add …" on every list goes through here, so the same
/// question is asked in the same words wherever a list grows (the rule is in
/// domain/settings/similar_options.dart). Null: the person backed out.
Future<NewOption?> askNewOption(
  BuildContext context, {
  required List<String> existing,
  bool sharedWords = false,
  String? typed,
}) async {
  var value = (typed ?? '').trim();
  if (value.isEmpty) {
    value = (await askNewValue(context) ?? '').trim();
    if (value.isEmpty || !context.mounted) return null;
  }
  final key = normalizeOption(value);
  for (final e in existing) {
    if (normalizeOption(e) == key) return NewOption(e, isNew: false);
  }
  final close = similarOptions(value, existing, sharedWords: sharedWords);
  if (close.isEmpty) return NewOption(value, isNew: true);
  final picked = await showInputSheet<NewOption>(
    context: context,
    builder: (sheet) {
      final l10n = sheet.l10n;
      return InputSheet(
        title: Text(l10n.similarTitle, key: const Key('similar-title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.similarBody(value)),
            const SizedBox(height: 12),
            for (final c in close) ...[
              FilledButton(
                key: Key('similar-use-$c'),
                onPressed: () =>
                    Navigator.of(sheet).pop(NewOption(c, isNew: false)),
                child: Text(l10n.similarUse(c)),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton(
              key: const Key('similar-add-new'),
              onPressed: () =>
                  Navigator.of(sheet).pop(NewOption(value, isNew: true)),
              child: Text(l10n.similarAddNew(value)),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('similar-cancel'),
            onPressed: () => Navigator.of(sheet).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      );
    },
  );
  return picked;
}

/// Files a new option on the shop's list (Settings), if this screen has one.
/// Every form that picks from a Settings list calls this for what is added,
/// so adding at the counter and adding in Settings are the same thing.
Future<void> fileOption(BuildContext context, OptionKind kind, String value) {
  try {
    return context.read<SettingsRepository>().addOption(kind, value);
  } on ProviderNotFoundException {
    return Future.value();
  }
}

/// Asks for one new value for a shop list (a brand, a colour, a category):
/// what is typed is added to the list in Settings and picked (B9).
Future<String?> askNewValue(BuildContext context) => showInputSheet<String>(
  context: context,
  builder: (sheet) => _NewValueSheet(),
);

class _NewValueSheet extends StatefulWidget {
  @override
  State<_NewValueSheet> createState() => _NewValueSheetState();
}

class _NewValueSheetState extends State<_NewValueSheet> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.pickNewTitle),
      help: l10n.pickNewHint,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BigBox(
            controller: _c,
            child: TextField(
              key: const Key('new-value'),
              controller: _c,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('new-value-save'),
          onPressed: () => Navigator.of(context).pop(_c.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
