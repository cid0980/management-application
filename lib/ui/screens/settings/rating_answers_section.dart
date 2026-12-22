import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/settings_repository.dart';
import '../../../domain/ratings/rating_parts.dart';
import '../../../domain/settings/option_set.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/busy.dart';
import '../../widgets/info_box.dart';
import '../../widgets/total_box.dart';
import '../ratings/rating_words.dart';
import 'settings_screen.dart' show SettingAddField;

/// READY ANSWERS: what a customer can tap when rating, one list for high
/// stars and one for low stars in each part (owner, 2026-12-22). The usual
/// ones show in the reader's language; the shop's own show as typed.
class RatingAnswersSection extends StatelessWidget {
  const RatingAnswersSection({super.key, required this.choices});

  final List<String> choices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        InfoBox(title: l10n.setWhatIsThis, body: l10n.setRatingAnswersHelp),
        for (final part in RatingPart.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text(
              ratingPartName(l10n, part),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final level in const ['high', 'low']) ...[
            _list(context, part, level),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 10),
        OutlinedButton(
          key: const Key('rating-answers-usual'),
          onPressed: () => _save(context, kUsualRatingChoices),
          child: Text(l10n.setRatingReset),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, RatingPart part, String level) {
    final l10n = context.l10n;
    final mine = ratingChoicesFor(choices, part, level);
    return LinedCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Text(
            level == 'high' ? l10n.setRatingHigh : l10n.setRatingLow,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        if (mine.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Text(l10n.setRatingNone),
          ),
        for (final c in mine) ...[
          LinedCard.line,
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.fromLTRB(14, 0, 4, 0),
            title: Text(ratingChoiceText(l10n, c)),
            trailing: IconButton(
              key: Key('rating-answer-remove-$c'),
              icon: const Icon(SolarIconsOutline.closeCircle),
              tooltip: l10n.remove,
              onPressed: () => _save(context, [
                for (final x in choices)
                  if (x != c) x,
              ], said: l10n.removedValue(ratingChoiceText(l10n, c))),
            ),
          ),
        ],
        LinedCard.line,
        Padding(
          padding: const EdgeInsets.all(12),
          child: SettingAddField(
            hint: l10n.setRatingAdd,
            fieldKey: 'add-rating-${part.name}-$level',
            onSubmit: (value) => _add(context, part, level, mine, value),
          ),
        ),
      ],
    );
  }

  Future<void> _add(
    BuildContext context,
    RatingPart part,
    String level,
    List<String> mine,
    String typed,
  ) async {
    final l10n = context.l10n;
    // A leading "@" is how a usual answer is marked, so it is not kept.
    final word = typed.replaceFirst(RegExp(r'^@+'), '').trim();
    if (word.isEmpty) return;
    final same = mine.any(
      (c) =>
          normalizeOption(ratingChoiceText(l10n, c)) == normalizeOption(word),
    );
    final problem = word.length > kRatingChoiceMax
        ? l10n.setRatingLong
        : same
        ? l10n.setRatingHave
        : mine.length >= kRatingChoicesPerList
        ? l10n.setRatingFull
        : null;
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    await _save(context, [
      ...choices,
      ratingChoice(part, level, word),
    ], said: l10n.addedValue(word));
  }

  Future<void> _save(
    BuildContext context,
    List<String> next, {
    String? said,
  }) async {
    final repo = context.read<SettingsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final result = await whileBusy(context, repo.setRatingChoices(next));
    if (result.ok && said == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.ok ? said! : ruleTextIn(lang, result.error!)),
      ),
    );
  }
}
