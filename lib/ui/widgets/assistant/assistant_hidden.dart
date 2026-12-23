import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// MESSAGES HIDDEN UNTIL TOMORROW
///
/// A message swiped left in the assistant's sheet is hidden for the rest of
/// the day on this phone, and comes back tomorrow if it still holds. Kept
/// by the message's key, so a new thing about the same record (a second
/// repair, a new customer owing) is never hidden with it. Nothing is saved
/// in the shop's records.
class AssistantHidden extends ChangeNotifier {
  AssistantHidden._();

  static final AssistantHidden instance = AssistantHidden._();

  static const String prefsKey = 'assistant_hidden_today';

  /// "2026-12-23" for [d].
  static String dayOf(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String _day = '';
  final Set<String> _keys = {};
  bool _loaded = false;

  /// Reads what was hidden today on this phone, once.
  Future<void> load({DateTime? now}) async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = dayOf(now ?? DateTime.now());
      final kept = prefs.getStringList(prefsKey) ?? const [];
      _day = today;
      _keys
        ..clear()
        ..addAll([
          for (final k in kept)
            if (k.startsWith('$today|')) k.substring(today.length + 1),
        ]);
      notifyListeners();
    } catch (_) {
      // Nowhere to keep it (a test): hidden for this session only.
    }
  }

  /// Whether [key] is hidden at [now].
  bool hides(String key, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    if (_day != today) return false;
    return _keys.contains(key);
  }

  void hide(String key, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    if (_day != today) {
      _day = today;
      _keys.clear();
    }
    _keys.add(key);
    notifyListeners();
    unawaited(_save());
  }

  void show(String key) {
    if (_keys.remove(key)) {
      notifyListeners();
      unawaited(_save());
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(prefsKey, [
        for (final k in _keys) '$_day|$k',
      ]);
    } catch (_) {
      // Kept for this session only.
    }
  }

  /// Forgets everything (tests).
  @visibleForTesting
  void reset() {
    _day = '';
    _keys.clear();
    _loaded = false;
  }
}
