/// THE LANGUAGE THIS PHONE LAST SHOWED, KEPT ON THE PHONE
///
/// The shop's language lives in its settings on the server, and they take a
/// moment to arrive after the app opens — longer with a slow connection.
/// Until then the app had nothing to go on but the phone's own language,
/// so a Tamil shop opened in English every time (owner: "when open app it
/// still works in English"). The last language the shop used is kept here
/// and used until the shop's own settings say otherwise; the sign-in page
/// uses it too.
library;

import 'package:shared_preferences/shared_preferences.dart';

class LanguageMemory {
  LanguageMemory._();

  static const _key = 'app.language';
  static String _code = '';

  /// The code kept (`ta`), or empty when nothing has been kept.
  static String get code => _code;

  /// Read once, before the first frame.
  static Future<void> load() async {
    try {
      _code = (await SharedPreferencesAsync().getString(_key)) ?? '';
    } catch (_) {
      _code = '';
    }
  }

  /// Keeps [code] for the next start. Nothing is written when it is
  /// already the one kept.
  static void remember(String code) {
    final c = code.trim();
    if (c.isEmpty || c == _code) return;
    _code = c;
    try {
      SharedPreferencesAsync().setString(_key, c).ignore();
    } catch (_) {
      // No storage (a test): kept for this run only.
    }
  }

  /// For tests.
  static void forget() => _code = '';
}
