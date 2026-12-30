import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/reminders/voice.dart';
import '../../../domain/settings/languages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../shell/voice_announcer.dart';
import '../../theme/green_white.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/segment_bar.dart';
import '../../widgets/total_box.dart';
import '../reports/report_parts.dart' show ReportNight;

/// Settings › Reminders › Voice announcements, for this phone only (look B,
/// owner, 30 Dec 2026).
class VoiceSection extends StatefulWidget {
  const VoiceSection({super.key});

  @override
  State<VoiceSection> createState() => _VoiceSectionState();
}

class _VoiceSectionState extends State<VoiceSection> {
  /// Tapped, and no sound yet.
  bool _busy = false;

  /// The sound is coming out.
  bool _playing = false;

  /// Which tap this is: a later one takes over.
  int _turn = 0;

  /// The language the voice was last started for.
  String? _warmed;
  VoiceResult? _last;

  Future<void> _play(VoicePrefs p, String text, String lang) async {
    final voice = context.read<PhoneVoice>();
    final turn = ++_turn;
    setState(() {
      _busy = true;
      _playing = false;
      _last = null;
    });
    final r = await voice.say(
      text,
      language: lang,
      rate: p.rate,
      now: true,
      heard: true,
    );
    if (!mounted || turn != _turn) return;
    setState(() {
      _busy = false;
      _playing = r == VoiceResult.ok;
      _last = r;
    });
    if (r != VoiceResult.ok) return;
    await voice.finished();
    if (mounted && turn == _turn) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final VoicePrefs p;
    try {
      p = context.watch<VoicePrefs>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    final lang = p.language.isEmpty
        ? Localizations.localeOf(context).languageCode
        : p.language;
    if (_warmed != lang) {
      _warmed = lang;
      final voice = context.read<PhoneVoice>();
      WidgetsBinding.instance.addPostFrameCallback((_) => voice.warm(lang));
    }
    final sample = voiceSentence(
      lookupAppLocalizations(Locale(lang)),
      number: '1234',
      device: 'Samsung A50',
      minutes: p.before,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: GreenWhite.ink,
        ),
      ),
    );
    Widget bar<T>(
      String key,
      String title,
      List<T> values,
      T selected,
      String Function(T) label,
      ValueChanged<T> onPicked,
    ) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentBar<T>(
            key: Key(key),
            values: values,
            selected: selected,
            labelOf: label,
            keyOf: (v) => Key('$key-$v'),
            onPicked: (v) {
              setState(() => _last = null);
              onPicked(v);
            },
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        ReportNight(
          title: l10n.voiceHear,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sample,
                key: const Key('voice-sample'),
                style: const TextStyle(
                  color: GreenWhite.onNight,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              BusyButton(
                key: const Key('voice-play'),
                icon: SolarIconsBold.volumeLoud,
                label: _playing ? l10n.voicePlaying : l10n.voicePlay,
                busy: _busy,
                busyLabel: l10n.voiceGettingReady,
                style: FilledButton.styleFrom(
                  backgroundColor: GreenWhite.green,
                  foregroundColor: GreenWhite.onGreen,
                ),
                onPressed: () => _play(p, sample, lang),
              ),
            ],
          ),
        ),
        if (_last == VoiceResult.noVoice || _last == VoiceResult.failed) ...[
          const SizedBox(height: 12),
          Text(
            _last == VoiceResult.noVoice
                ? l10n.voiceMissing(_name(lang))
                : l10n.voiceFailed,
            key: const Key('voice-problem'),
            style: const TextStyle(
              color: GreenWhite.lossInk,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('voice-get'),
            onPressed: () => context.read<PhoneVoice>().getVoice(),
            icon: const Icon(SolarIconsOutline.download),
            label: Text(l10n.voiceGet),
          ),
        ],
        heading(l10n.voiceWhat),
        LinedCard(
          children: [
            SwitchListTile(
              key: const Key('voice-new-jobs'),
              contentPadding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
              title: Text(l10n.voiceNewJobs),
              value: p.newJobs,
              onChanged: p.setNewJobs,
            ),
            LinedCard.line,
            SwitchListTile(
              key: const Key('voice-due'),
              contentPadding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
              title: Text(l10n.voiceDueReminders),
              value: p.dueSoon,
              onChanged: p.setDueSoon,
            ),
            if (p.dueSoon) ...[
              LinedCard.line,
              bar<int>(
                'voice-before',
                l10n.voiceBefore,
                VoicePrefs.beforeChoices,
                p.before,
                (v) => l10n.voiceMinutes('$v'),
                p.setBefore,
              ),
            ],
          ],
        ),
        heading(l10n.voiceLangSpeed),
        LinedCard(
          children: [
            bar<String>(
              'voice-language',
              l10n.language,
              VoicePrefs.languages,
              lang,
              (v) => _name(v),
              p.setLanguage,
            ),
            LinedCard.line,
            bar<String>(
              'voice-speed',
              l10n.voiceSpeed,
              VoicePrefs.speeds,
              p.speed,
              (v) => switch (v) {
                'slow' => l10n.voiceSlow,
                'fast' => l10n.voiceFast,
                _ => l10n.voiceNormal,
              },
              p.setSpeed,
            ),
          ],
        ),
      ],
    );
  }
}

/// The language's own name, as in Settings › Language.
String _name(String code) => switch (code) {
  'ta' => kLanguageNames[ShopLanguage.tamil]!,
  'hi' => kLanguageNames[ShopLanguage.hindi]!,
  _ => kLanguageNames[ShopLanguage.english]!,
};
