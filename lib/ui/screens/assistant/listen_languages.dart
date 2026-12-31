import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/listening/ear.dart';
import '../../../data/listening/listen_models.dart';
import '../../../data/listening/listen_store.dart';
import '../../../l10n/l10n.dart';
import '../../theme/green_white.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_top.dart';

/// The languages the assistant listens in: download one, listen in it, take
/// it off. The same list in Settings and over the chat (owner, 30 Dec 2026).
class ListenLanguages extends StatelessWidget {
  const ListenLanguages({super.key});

  static String _mb(ListenLanguage l) => '${(l.bytes / 1000000).round()}';

  Future<void> _download(
    BuildContext context,
    ListenStore store,
    ListenLanguage l,
  ) async {
    final words = context.l10n;
    // The size first, and never by itself.
    final yes = await confirmSheet(
      context,
      title: words.earAsk(l.name),
      body: words.earAskBody(_mb(l)),
      yes: words.earDownload,
      no: words.cancel,
      yesKey: const Key('ear-download-yes'),
      destructive: false,
    );
    if (yes) unawaited(store.download(l.code));
  }

  Future<void> _remove(
    BuildContext context,
    ListenStore store,
    ListenLanguage l,
  ) async {
    final words = context.l10n;
    final yes = await confirmSheet(
      context,
      title: words.earRemove(l.name),
      body: words.earRemoveBody(_mb(l)),
      yes: words.remove,
      no: words.cancel,
      yesKey: const Key('ear-remove-yes'),
    );
    if (yes) await store.remove(l.code);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final store = context.watch<ListenStore>();
    final used = store.languageFor(
      Localizations.localeOf(context).languageCode,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in store.languages)
          _LanguageRow(
            language: l,
            words: store.busy == l.code
                ? words.earGoing('${(store.progress * 100).floor()}', _mb(l))
                : used == l.code
                ? words.earUsed(_mb(l))
                : store.have.contains(l.code)
                ? words.earHave(_mb(l))
                : words.earSize(_mb(l)),
            progress: store.busy == l.code ? store.progress : null,
            trouble: store.trouble?.$1 != l.code
                ? null
                : switch (store.trouble!.$2) {
                    ListenTrouble.internet => words.earNoNet,
                    ListenTrouble.space => words.earNoSpace,
                    ListenTrouble.broken => words.earBroken,
                  },
            used: used == l.code,
            onTap: store.have.contains(l.code)
                ? () => store.choose(l.code)
                : null,
            action: store.busy == l.code
                ? OutlinedButton.icon(
                    key: Key('ear-stop-${l.code}'),
                    onPressed: store.stop,
                    icon: const Icon(SolarIconsOutline.closeCircle, size: 18),
                    label: Text(words.cancel, maxLines: 1),
                  )
                : store.have.contains(l.code)
                ? IconButton(
                    key: Key('ear-remove-${l.code}'),
                    tooltip: words.remove,
                    onPressed: () => _remove(context, store, l),
                    icon: const Icon(
                      SolarIconsOutline.trashBinTrash,
                      size: 22,
                      color: GreenWhite.greenInk,
                    ),
                  )
                : OutlinedButton.icon(
                    key: Key('ear-download-${l.code}'),
                    // One at a time.
                    onPressed: store.busy.isNotEmpty
                        ? null
                        : () => _download(context, store, l),
                    icon: const Icon(SolarIconsOutline.download, size: 18),
                    label: Text(words.earDownload, maxLines: 1),
                  ),
          ),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.words,
    required this.action,
    required this.used,
    this.progress,
    this.trouble,
    this.onTap,
  });

  final ListenLanguage language;
  final String words;
  final Widget action;
  final bool used;
  final double? progress;
  final String? trouble;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    key: Key('ear-${language.code}'),
    onTap: onTap,
    child: DecoratedBox(
      decoration: kRowLine,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  used
                      ? SolarIconsBold.microphone
                      : SolarIconsOutline.microphone,
                  size: 24,
                  color: GreenWhite.greenInk,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(language.name, style: kRowName),
                      Text(words, style: kRowSmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                action,
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: GreenWhite.green,
                backgroundColor: GreenWhite.edge,
              ),
            ],
            if (trouble != null) ...[
              const SizedBox(height: 6),
              Text(
                trouble!,
                style: kRowSmall.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The list, over the chat: no language is on this phone yet.
Future<void> showListenLanguages(BuildContext context) => showInputSheet<void>(
  context: context,
  builder: (sheet) => InputSheet(
    title: Text(sheet.l10n.earLanguages),
    closable: true,
    content: const ListenLanguages(),
    actions: const [],
  ),
);

/// The typing row while the assistant listens: how loud it hears, and a tap
/// to say it is all.
class ListeningRow extends StatelessWidget {
  const ListeningRow(this.ear, {super.key});

  final Ear ear;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final listening = ear.state == EarState.listening;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
            decoration: BoxDecoration(
              border: Border.all(color: GreenWhite.green, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 90),
                    width: 4,
                    height:
                        6 +
                        24 *
                            (listening ? ear.level : 0.0) *
                            const [.5, .8, 1, .8, .5][i],
                    margin: const EdgeInsetsDirectional.only(end: 3),
                    decoration: BoxDecoration(
                      color: GreenWhite.green,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    listening ? l.earListening : l.earThinking,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: GreenWhite.ink),
                  ),
                ),
                if (listening)
                  IconButton(
                    key: const Key('ear-cancel'),
                    tooltip: l.cancel,
                    onPressed: ear.cancel,
                    icon: const Icon(SolarIconsOutline.closeCircle, size: 22),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox.square(
          dimension: 50,
          child: IconButton.filled(
            key: const Key('ear-finish'),
            tooltip: l.earFinish,
            style: IconButton.styleFrom(
              backgroundColor: GreenWhite.green,
              foregroundColor: GreenWhite.onGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: listening ? ear.finish : () {},
            icon: listening
                ? const Icon(SolarIconsOutline.checkCircle, size: 22)
                : const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: GreenWhite.onGreen,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
