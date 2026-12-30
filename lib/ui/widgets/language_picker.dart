import 'package:flutter/material.dart';

import '../theme/green_white.dart';
import '../../domain/settings/languages.dart';

/// THE LANGUAGE PICKER
///
/// One widget, used when a shop is created and again on the settings page, so
/// the two cannot drift into offering different languages or describing the
/// choice differently.
///
/// **Each language names itself in its own script**, with the English name
/// underneath. Somebody changing the language is usually somebody who cannot
/// read the language the app is in at that moment — a list of English names
/// would be no help, and a list of only native scripts would strand an owner
/// setting the app up for staff.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final ShopLanguage selected;
  final ValueChanged<ShopLanguage> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RadioGroup<ShopLanguage>(
      groupValue: selected,
      // Gated here rather than by passing null: RadioGroup takes a
      // non-nullable callback, and a picker that is busy saving should ignore
      // taps rather than disappear.
      onChanged: (ShopLanguage? v) {
        if (!enabled || v == null) return;
        onChanged(v);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, language) in ShopLanguage.values.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            Material(
              color: GreenWhite.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: language == selected
                      ? GreenWhite.green
                      : GreenWhite.edge,
                  width: language == selected ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: RadioListTile<ShopLanguage>(
                key: Key('language-${codeOf(language)}'),
                value: language,
                controlAffinity: ListTileControlAffinity.trailing,
                contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                // Its own first letter, to find it by.
                secondary: ExcludeSemantics(
                  child: Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: language == selected
                          ? GreenWhite.green
                          : GreenWhite.night,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      switch (language) {
                        ShopLanguage.english => 'A',
                        ShopLanguage.tamil => 'அ',
                        ShopLanguage.hindi => 'अ',
                      },
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.onNight,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  kLanguageNames[language]!,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle:
                    kLanguageNames[language] == kLanguageEnglishNames[language]
                    ? null
                    : Text(kLanguageEnglishNames[language]!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
