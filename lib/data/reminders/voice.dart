import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What this phone says aloud, in which language and how fast. Kept on the
/// phone: each person decides for their own. Off until turned on.
class VoicePrefs extends ChangeNotifier {
  static const _newKey = 'voice.newJobs';
  static const _dueKey = 'voice.dueSoon';
  static const _beforeKey = 'voice.before';
  static const _langKey = 'voice.language';
  static const _speedKey = 'voice.speed';
  static const _saidKey = 'voice.said';

  static const beforeChoices = [10, 15, 30, 60];
  static const languages = ['ta', 'en', 'hi'];
  static const speeds = ['slow', 'normal', 'fast'];

  bool newJobs = false;
  bool dueSoon = false;

  /// Minutes before a job is promised.
  int before = 15;

  /// 'ta', 'en' or 'hi'; empty: the app's own language.
  String language = '';
  String speed = 'normal';

  bool get on => newJobs || dueSoon;
  double get rate => switch (speed) {
    'slow' => 0.75,
    'fast' => 1.3,
    _ => 1.0,
  };

  Set<String> _said = {};

  /// What was said already, so opening the app again does not repeat it.
  Set<String> get said => _said;

  Future<void> load() async {
    try {
      final p = SharedPreferencesAsync();
      newJobs = await p.getBool(_newKey) ?? newJobs;
      dueSoon = await p.getBool(_dueKey) ?? dueSoon;
      before = await p.getInt(_beforeKey) ?? before;
      language = await p.getString(_langKey) ?? language;
      speed = await p.getString(_speedKey) ?? speed;
      _said = {..._said, ...?await p.getStringList(_saidKey)};
      notifyListeners();
    } catch (_) {
      // No storage (a test): the defaults stand.
    }
  }

  Future<void> _keep(Future<void> Function(SharedPreferencesAsync p) write) {
    notifyListeners();
    return _write(write);
  }

  Future<void> _write(
    Future<void> Function(SharedPreferencesAsync p) write,
  ) async {
    try {
      await write(SharedPreferencesAsync());
    } catch (_) {}
  }

  Future<void> setNewJobs(bool v) {
    newJobs = v;
    return _keep((p) => p.setBool(_newKey, v));
  }

  Future<void> setDueSoon(bool v) {
    dueSoon = v;
    return _keep((p) => p.setBool(_dueKey, v));
  }

  Future<void> setBefore(int v) {
    before = v;
    return _keep((p) => p.setInt(_beforeKey, v));
  }

  Future<void> setLanguage(String v) {
    language = v;
    return _keep((p) => p.setString(_langKey, v));
  }

  Future<void> setSpeed(String v) {
    speed = v;
    return _keep((p) => p.setString(_speedKey, v));
  }

  /// Remembers [keys]; the newest 200 are kept. Nobody is told: it changes
  /// nothing on a page.
  Future<void> markSaid(Iterable<String> keys) {
    final all = [..._said, ...keys];
    _said = all.sublist(all.length > 200 ? all.length - 200 : 0).toSet();
    return _write((p) => p.setStringList(_saidKey, _said.toList()));
  }
}

/// What came of saying something.
enum VoiceResult {
  ok,

  /// The phone has no voice for that language yet.
  noVoice,
  failed,
}

/// The phone's own voice (android: VoiceLink.kt).
class PhoneVoice {
  const PhoneVoice();

  static const _channel = MethodChannel('fm_shop/voice');

  /// [now] cuts off what is being said; else it waits its turn. With
  /// [heard] it answers once the sound comes out, not when the phone has
  /// only taken the words: that can be seconds apart.
  Future<VoiceResult> say(
    String text, {
    required String language,
    double rate = 1,
    bool now = false,
    bool heard = false,
  }) async {
    try {
      final r = await _channel.invokeMethod<String>('say', {
        'text': text,
        'lang': language,
        'rate': rate,
        'now': now,
        'heard': heard,
      });
      return switch (r) {
        'ok' => VoiceResult.ok,
        'noVoice' => VoiceResult.noVoice,
        _ => VoiceResult.failed,
      };
    } catch (_) {
      return VoiceResult.failed;
    }
  }

  /// Answers when what was last said with `heard` has ended.
  Future<void> finished() async {
    try {
      await _channel.invokeMethod<void>('finished');
    } catch (_) {}
  }

  /// Quiet at once: somebody else is speaking.
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }

  /// Starts the voice before it is needed, so the first Play is quicker.
  Future<void> warm(String language) async {
    try {
      await _channel.invokeMethod<void>('warm', {'lang': language});
    } catch (_) {}
  }

  /// The phone's page for getting a voice.
  Future<bool> getVoice() async {
    try {
      return await _channel.invokeMethod<bool>('getVoice') ?? false;
    } catch (_) {
      return false;
    }
  }
}
