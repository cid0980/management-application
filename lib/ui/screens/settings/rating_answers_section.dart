import 'package:flutter/material.dart';

import '../../widgets/page_buttons.dart';
import '../../widgets/page_top.dart';

import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/settings_repository.dart';
import '../../../domain/ratings/rating_parts.dart';
import '../../../domain/settings/option_set.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/busy.dart';
import '../../theme/green_white.dart';
import '../ratings/rating_words.dart';
import 'settings_screen.dart' show SettingAddField;

/// READY ANSWERS: what a customer can tap when rating, one list for high
/// stars and one for low stars in each part (owner, 2026-12-22). The usual
/// ones show in the reader's language; the shop's own show as typed.
class RatingAnswersSection extends StatefulWidget {
  const RatingAnswersSection({super.key, required this.choices});

  final List<String> choices;

  @override
  State<RatingAnswersSection> createState() => _RatingAnswersSectionState();
}

class _RatingAnswersSectionState extends State<RatingAnswersSection> {
  RatingPart _part = RatingPart.values.first;

  List<String> get choices => widget.choices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageTop(line: l10n.setItemsCount(choices.length)),
        LineTabs(
          tabs: [
            for (final part in RatingPart.values)
              (
                key: Key('rating-tab-${part.name}'),
                label: ratingPartName(l10n, part),
                count: null,
                on: part == _part,
                tap: () => setState(() => _part = part),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final level in const ['high', 'low'])
                _list(context, _part, level),
              const SizedBox(height: 28),
              WideButton(
                key: const Key('rating-answers-usual'),
                icon: SolarIconsOutline.restart,
                onPressed: () => _save(context, kUsualRatingChoices),
                label: l10n.setRatingReset,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, RatingPart part, String level) {
    final l10n = context.l10n;
    final mine = ratingChoicesFor(choices, part, level);
    return Padding(
      // Its own box for each part, so typed words stay with their list.
      key: ValueKey('${part.name}-$level'),
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: FiveStars(
                  level == 'high' ? 5 : 2,
                  size: 19,
                  color: GreenWhite.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  level == 'high' ? l10n.setRatingHigh : l10n.setRatingLow,
                  style: kRowName,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (mine.isEmpty) Text(l10n.setRatingNone, style: kRowSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in mine)
                // One area per answer for a screen reader.
                Semantics(
                  container: true,
                  child: Container(
                    padding: const EdgeInsets.only(left: 14),
                    decoration: BoxDecoration(
                      color: GreenWhite.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GreenWhite.edge),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(ratingChoiceText(l10n, c))),
                        IconButton(
                          key: Key('rating-answer-remove-$c'),
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                          color: GreenWhite.lossInk,
                          icon: const Icon(
                            SolarIconsOutline.closeCircle,
                            size: 18,
                          ),
                          tooltip: l10n.remove,
                          onPressed: () => _save(
                            context,
                            [
                              for (final x in choices)
                                if (x != c) x,
                            ],
                            said: l10n.removedValue(ratingChoiceText(l10n, c)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SettingAddField(
            hint: l10n.setRatingAdd,
            fieldKey: 'add-rating-${part.name}-$level',
            onSubmit: (value) => _add(context, part, level, mine, value),
          ),
        ],
      ),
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
