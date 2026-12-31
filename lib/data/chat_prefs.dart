/// The assistant's chat as this phone has it: which quick buttons, and
/// whether it says its answers aloud (owner, 31 December 2026).
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The quick buttons there are, in the order they stand.
const kChatButtons = [
  'buy', 'repair', 'expense', 'find', 'money', 'owes', 'phones', //
  'repairs', 'ready', 'left', 'stock',
];

/// The ones a phone starts with.
const kChatButtonsFirst = [
  'buy', 'repair', 'find', 'money', 'owes', 'phones', 'repairs', //
];

class ChatPrefs extends ChangeNotifier {
  static const _buttonsKey = 'chat.buttons';
  static const _speakKey = 'chat.speak';

  List<String> _buttons = kChatButtonsFirst;

  /// Answers said aloud, to whoever spoke: a typed question is answered in
  /// writing only.
  bool speak = true;

  List<String> get buttons => [
    for (final b in kChatButtons)
      if (_buttons.contains(b)) b,
  ];

  Future<void> load() async {
    try {
      final p = SharedPreferencesAsync();
      _buttons = await p.getStringList(_buttonsKey) ?? _buttons;
      speak = await p.getBool(_speakKey) ?? speak;
      notifyListeners();
    } catch (_) {
      // No storage (a test): the defaults stand.
    }
  }

  Future<void> _keep(Future<void> Function(SharedPreferencesAsync p) w) async {
    notifyListeners();
    try {
      await w(SharedPreferencesAsync());
    } catch (_) {}
  }

  Future<void> setButton(String button, bool on) {
    _buttons = [
      for (final b in kChatButtons)
        if (b == button ? on : _buttons.contains(b)) b,
    ];
    return _keep((p) => p.setStringList(_buttonsKey, _buttons));
  }

  Future<void> setSpeak(bool on) {
    speak = on;
    return _keep((p) => p.setBool(_speakKey, on));
  }
}
