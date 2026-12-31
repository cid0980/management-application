/// THE LANGUAGES ON THIS PHONE: downloaded, checked, and taken off again
/// (owner, 30 December 2026: warn, say the size, never by itself).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'listen_models.dart';

/// Why a download did not finish.
enum ListenTrouble { internet, space, broken }

class ListenStore extends ChangeNotifier {
  ListenStore({
    Future<Directory> Function()? folder,
    http.Client Function()? client,
    this.languages = kListenLanguages,
  }) : _folder = folder ?? _ownFolder,
       _client = client ?? http.Client.new;

  final Future<Directory> Function() _folder;
  final http.Client Function() _client;
  final List<ListenLanguage> languages;

  static const _choiceKey = 'listen.language';

  final _have = <String>{};

  /// The languages ready to use.
  Set<String> get have => {..._have};

  /// The one being downloaded, or ''.
  String busy = '';
  int _got = 0;

  /// 0 to 1 of [busy].
  double get progress {
    final all = languages.where((l) => l.code == busy).firstOrNull?.bytes ?? 0;
    return all == 0 ? 0 : (_got / all).clamp(0, 1);
  }

  /// What went wrong last, and with which language.
  (String, ListenTrouble)? trouble;

  String _choice = '';
  http.Client? _going;
  bool _stop = false;

  /// Outside what Android copies to the owner's Google account: a file this
  /// big would stop that copy altogether.
  static Future<Directory> _ownFolder() async {
    final base = await getApplicationSupportDirectory();
    return Directory(
      Platform.isAndroid
          ? '${base.parent.path}/no_backup/listen'
          : '${base.path}/listen',
    );
  }

  Future<File> _file(ListenLanguage l, String name) async =>
      File('${(await _folder()).path}/${l.code}/$name');

  Future<void> load() async {
    if (kIsWeb) return;
    try {
      for (final l in languages) {
        // Every file stands under its own name only once it was checked.
        var all = true;
        for (final f in l.files) {
          final file = await _file(l, f.name);
          all = all && await file.exists() && await file.length() == f.bytes;
        }
        if (all) _have.add(l.code);
      }
      _choice = await SharedPreferencesAsync().getString(_choiceKey) ?? _choice;
    } catch (_) {
      // No storage (a test): nothing is downloaded.
    }
    notifyListeners();
  }

  /// The language to listen in: the one chosen, else the app's own, else
  /// whichever is there. '' when none is.
  String languageFor(String app) => _have.contains(_choice)
      ? _choice
      : _have.contains(app)
      ? app
      : _have.firstOrNull ?? '';

  Future<void> choose(String code) async {
    _choice = code;
    notifyListeners();
    try {
      await SharedPreferencesAsync().setString(_choiceKey, code);
    } catch (_) {}
  }

  Future<String> path(String code, String name) async {
    final l = languages.firstWhere((l) => l.code == code);
    return (await _file(l, name)).path;
  }

  /// Downloads [code]; a download cut off goes on from where it stopped.
  Future<bool> download(String code) async {
    final l = languages.where((l) => l.code == code).firstOrNull;
    if (l == null || busy.isNotEmpty) return false;
    busy = code;
    trouble = null;
    _got = 0;
    _stop = false;
    notifyListeners();
    final client = _going = _client();
    try {
      for (final f in l.files) {
        await _fetch(client, l, f);
      }
      _have.add(code);
      if (!_have.contains(_choice)) await choose(code);
      return true;
    } on ListenTrouble catch (t) {
      if (!_stop) trouble = (code, t);
    } on FileSystemException {
      if (!_stop) trouble = (code, ListenTrouble.space);
    } catch (_) {
      if (!_stop) trouble = (code, ListenTrouble.internet);
    } finally {
      client.close();
      _going = null;
      busy = '';
      notifyListeners();
    }
    return false;
  }

  /// Stops the download; what came stays for the next time.
  void stop() {
    _stop = true;
    _going?.close();
  }

  Future<void> _fetch(
    http.Client client,
    ListenLanguage l,
    ListenFile f,
  ) async {
    final done = await _file(l, f.name);
    final before = _got;
    if (await done.exists() && await done.length() == f.bytes) {
      _got = before + f.bytes;
      return;
    }
    final part = File('${done.path}.part');
    await part.parent.create(recursive: true);
    var have = await part.exists() ? await part.length() : 0;
    if (have > f.bytes) {
      await part.delete();
      have = 0;
    }
    if (have < f.bytes) {
      final ask = http.Request('GET', l.address(f));
      if (have > 0) ask.headers['range'] = 'bytes=$have-';
      final reply = await client.send(ask).timeout(const Duration(seconds: 30));
      if (reply.statusCode != 200 && reply.statusCode != 206) {
        throw ListenTrouble.internet;
      }
      // The whole file again: the beginning kept here is not wanted.
      if (reply.statusCode == 200) have = 0;
      _got = before + have;
      final out = part.openWrite(
        mode: have > 0 ? FileMode.append : FileMode.write,
      );
      var told = DateTime.now();
      try {
        await for (final piece in reply.stream.timeout(
          const Duration(seconds: 40),
        )) {
          if (_stop) throw ListenTrouble.internet;
          out.add(piece);
          // The phone writes at its own pace.
          if (_got ~/ 4194304 != (_got + piece.length) ~/ 4194304) {
            await out.flush();
          }
          _got += piece.length;
          final now = DateTime.now();
          if (now.difference(told).inMilliseconds > 200) {
            told = now;
            notifyListeners();
          }
        }
      } finally {
        await out.close();
      }
    }
    if (await part.length() < f.bytes) throw ListenTrouble.internet;
    if (await _sha(part.path) != f.sha256) {
      await part.delete();
      throw ListenTrouble.broken;
    }
    await part.rename(done.path);
    _got = before + f.bytes;
  }

  static Future<String> _sha(String path) => Isolate.run(
    () async => '${await sha256.bind(File(path).openRead()).first}',
  );

  /// Takes [code] off this phone.
  Future<void> remove(String code) async {
    final l = languages.where((l) => l.code == code).firstOrNull;
    if (l == null || busy == code) return;
    _have.remove(code);
    notifyListeners();
    for (final f in l.files) {
      for (final end in const ['', '.part']) {
        final file = File('${(await _file(l, f.name)).path}$end');
        if (await file.exists()) await file.delete();
      }
    }
  }
}
