import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/chat_prefs.dart';
import '../../../data/listening/listen_store.dart';
import '../../../data/settings_repository.dart';
import '../../../l10n/l10n.dart';
import '../../theme/green_white.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/page_top.dart';
import '../assistant/chat_words.dart' show chatButtonFor;
import '../assistant/listen_languages.dart';
import 'settings_look.dart';

/// Settings › Assistant: its voice and quick buttons on this phone, and the
/// shop's own short words (owner, 31 Dec 2026: "the chat needs lot of
/// customisation").
class ChatSection extends StatelessWidget {
  const ChatSection({super.key});

  Future<void> _edit(BuildContext context, [String short = '']) async {
    final settings = context.read<SettingsRepository>();
    final word = await showInputSheet<(String, String)>(
      context: context,
      builder: (_) =>
          _WordForm(short: short, full: settings.settings.chatWords[short]),
    );
    if (word == null) return;
    final (now, full) = word;
    if (short.isNotEmpty && now != short) await settings.setChatWord(short, '');
    await settings.setChatWord(now, full);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ChatPrefs prefs;
    try {
      prefs = context.watch<ChatPrefs>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    var listens = true;
    try {
      context.read<ListenStore>();
    } on ProviderNotFoundException {
      listens = false;
    }
    final words = context.watch<SettingsRepository>().settings.chatWords;
    final shorts = words.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchLine(
          icon: SolarIconsOutline.volumeLoud,
          switchKey: const Key('chat-speak'),
          title: l.chatSetSpeak,
          value: prefs.speak,
          onChanged: prefs.setSpeak,
        ),
        if (listens) ...[
          PartName(l.earLanguages, help: l.earHelp),
          const ListenLanguages(),
        ],
        PartName(l.chatSetButtons),
        for (final b in kChatButtons)
          if (chatButtonFor(context, b) case final look?)
            SwitchLine(
              icon: look.icon,
              switchKey: Key('chat-button-$b'),
              title: look.label,
              value: prefs.buttons.contains(b),
              onChanged: (on) => prefs.setButton(b, on),
            ),
        PartName(l.chatSetWords),
        for (final s in shorts)
          InkWell(
            key: Key('chat-word-$s'),
            onTap: () => _edit(context, s),
            child: Container(
              decoration: kRowLine,
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  Expanded(child: Text(s, style: kRowName)),
                  Expanded(child: Text(words[s]!, style: kRowName)),
                  IconButton(
                    key: Key('chat-word-remove-$s'),
                    tooltip: l.remove,
                    icon: const Icon(
                      SolarIconsOutline.trashBinTrash,
                      size: 22,
                      color: GreenWhite.greenInk,
                    ),
                    onPressed: () =>
                        context.read<SettingsRepository>().setChatWord(s, ''),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        WideButton(
          key: const Key('chat-word-add'),
          icon: SolarIconsOutline.addCircle,
          label: l.chatSetAddWord,
          onPressed: () => _edit(context),
        ),
      ],
    );
  }
}

class _WordForm extends StatefulWidget {
  const _WordForm({required this.short, this.full});

  final String short;
  final String? full;

  @override
  State<_WordForm> createState() => _WordFormState();
}

class _WordFormState extends State<_WordForm> {
  late final _short = TextEditingController(text: widget.short);
  late final _full = TextEditingController(text: widget.full ?? '');

  @override
  void dispose() {
    _short.dispose();
    _full.dispose();
    super.dispose();
  }

  void _done() {
    // One word: that is what is looked for in a sentence.
    final short = _short.text.trim().toLowerCase().replaceAll(' ', '');
    final full = _full.text.trim();
    if (short.isEmpty || full.isEmpty) return;
    Navigator.of(context).pop((short, full));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InputSheet(
      title: Text(l.chatSetAddWord),
      closable: true,
      content: Column(
        children: [
          TextField(
            key: const Key('chat-word-short'),
            controller: _short,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l.chatSetShort),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('chat-word-full'),
            controller: _full,
            onSubmitted: (_) => _done(),
            decoration: InputDecoration(labelText: l.chatSetFull),
          ),
        ],
      ),
      actions: [
        FilledButton.icon(
          key: const Key('chat-word-done'),
          onPressed: _done,
          icon: const Icon(SolarIconsOutline.checkCircle),
          label: Text(l.done),
        ),
      ],
    );
  }
}
