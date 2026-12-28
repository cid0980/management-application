/// IN-APP UPDATE (owner, 28 Dec 2026)
///
/// "It should be reliable. Not like it have a download button." The app looks
/// for a newer build by itself, downloads it inside the app and opens the
/// phone's own install screen. Android always shows that screen for an app
/// that is not from the Play Store: the Install tap there stays.
///
/// Where the new build is told: every build from main puts `version.json`
/// beside the APK on the GitHub release "latest" (build-apk.yml), with the
/// build number, the APK's size and its SHA-256. The APK is uploaded first,
/// so version.json never names a build whose file is not there yet.
///
/// Reliable:
/// - looked for when the app starts, when it comes back to the front (at most
///   every 30 minutes) and when the phone is back online;
/// - the download carries on where it stopped (an HTTP Range request), with
///   four tries spaced out, and every wait has a cap (no hangs);
/// - the file is checked (size and SHA-256) before the install screen opens;
///   a broken file is deleted and fetched again once;
/// - a problem is said in plain words and stays on screen until closed.
///
/// No files left behind (owner, 28 Dec 2026: "it should not leave ... the
/// downloaded files"): the download is kept in the app's cache folder
/// (`<cache>/app_update/`), one file at most. On every start and before each
/// download, every file there that is not the build being fetched is
/// deleted; once the new build is installed, its file is older than the app
/// and is deleted on the next start. A file nobody installed goes after
/// three days.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the newest build is told. The repository is public, so no sign-in.
const kUpdateInfoUrl =
    'https://github.com/cid0980/management-application/releases/download/latest/version.json';

/// The build this phone has: the GitHub run number (build-apk.yml), 0 when
/// the app was built anywhere else.
int installedBuildNumber() =>
    int.tryParse(const String.fromEnvironment('BUILD_NUMBER')) ?? 0;

/// What version.json says.
@immutable
class UpdateInfo {
  const UpdateInfo({
    required this.build,
    required this.apk,
    required this.size,
    required this.sha256,
    this.version = '',
  });

  final int build;
  final String version;
  final Uri apk;
  final int size;

  /// Lower-case hex.
  final String sha256;

  /// Null when anything needed is missing or wrong: a half-written or
  /// strange file is no update.
  static UpdateInfo? fromJson(Object? json, {required Uri from}) {
    if (json is! Map) return null;
    final build = json['build'];
    final size = json['size'];
    final sha = json['sha256'];
    final apk = json['apk'];
    if (build is! int || build <= 0) return null;
    if (size is! int || size <= 0) return null;
    if (sha is! String || !RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(sha)) {
      return null;
    }
    if (apk is! String || apk.isEmpty) return null;
    final url = from.resolve(apk);
    if (url.scheme != 'https') return null;
    final version = json['version'];
    return UpdateInfo(
      build: build,
      version: version is String ? version : '',
      apk: url,
      size: size,
      sha256: sha.toLowerCase(),
    );
  }
}

/// The download's file names: `build-366.apk` once whole and checked,
/// `build-366.apk.part` while it comes.
final _fileName = RegExp(r'^build-(\d+)\.apk(\.part)?$');

String updateFileName(int build, {bool part = false}) =>
    'build-$build.apk${part ? '.part' : ''}';

/// Which files in the update folder go. Kept: at most one, the file of
/// [keep] (the build being fetched), or with no [keep] the newest build
/// newer than [installed]. Everything else goes: other names, builds the
/// phone already has, files older than [maxAge], a part file beside a whole
/// one.
List<String> updateFilesToDelete(
  Map<String, DateTime> files, {
  required int installed,
  int? keep,
  required DateTime now,
  Duration maxAge = const Duration(days: 3),
}) {
  final out = <String>[];
  final candidates = <String, int>{};
  for (final MapEntry(key: name, value: changed) in files.entries) {
    final m = _fileName.firstMatch(name);
    final build = m == null ? null : int.tryParse(m.group(1)!);
    if (build == null ||
        build <= installed ||
        now.difference(changed) > maxAge ||
        (keep != null && build != keep)) {
      out.add(name);
    } else {
      candidates[name] = build;
    }
  }
  if (candidates.isEmpty) return out;
  final best = candidates.values.reduce((a, b) => a > b ? a : b);
  final whole = candidates.containsKey(updateFileName(best));
  for (final MapEntry(key: name, value: build) in candidates.entries) {
    if (build != best) {
      out.add(name);
    } else if (whole && name.endsWith('.part')) {
      out.add(name);
    }
  }
  return out;
}

/// What only Android can do (AppUpdateLink.kt). A fake in tests.
abstract class UpdateNative {
  Future<String?> sha256(String path);

  /// -1 when not known.
  Future<int> freeBytes(String path);
  Future<bool> canInstall();
  Future<bool> openInstallSettings();

  /// "ok", "permission", "missing" or "failed".
  Future<String> install(String path);
}

class ChannelUpdateNative implements UpdateNative {
  const ChannelUpdateNative();
  static const _channel = MethodChannel('fm_shop/app_update');

  @override
  Future<String?> sha256(String path) =>
      _channel.invokeMethod<String>('sha256', {'path': path});

  @override
  Future<int> freeBytes(String path) async =>
      await _channel.invokeMethod<int>('freeBytes', {'path': path}) ?? -1;

  @override
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  @override
  Future<bool> openInstallSettings() async =>
      await _channel.invokeMethod<bool>('openInstallSettings') ?? false;

  @override
  Future<String> install(String path) async =>
      await _channel.invokeMethod<String>('install', {'path': path}) ??
      'failed';
}

enum UpdateStage {
  /// Not looked yet, or nothing to say.
  idle,
  checking,
  upToDate,
  downloading,

  /// Downloaded and checked: Install opens the phone's install screen.
  ready,

  /// The phone's "Install unknown apps" switch is off for this app.
  needsPermission,
  failed,
}

enum UpdateProblem {
  offline,
  checkFailed,
  downloadFailed,
  badFile,
  noSpace,
  installFailed,
}

/// A step that may be tried again (a dropped connection, a server error).
class _TryAgain implements Exception {
  const _TryAgain(this.why);
  final String why;
  @override
  String toString() => why;
}

class AppUpdater extends ChangeNotifier {
  AppUpdater({
    required this.installed,
    required this.enabled,
    UpdateNative? native,
    Future<Directory> Function()? folder,
    Uri? infoUrl,
    DateTime Function()? now,
    this.retryWaits = const [
      Duration(seconds: 3),
      Duration(seconds: 10),
      Duration(seconds: 30),
    ],
    this.waitCap = const Duration(seconds: 30),
  }) : native = native ?? const ChannelUpdateNative(),
       _folder = folder ?? _cacheFolder,
       infoUrl = infoUrl ?? Uri.parse(kUpdateInfoUrl),
       now = now ?? DateTime.now;

  /// The app's own: on for an Android build from GitHub, off for a build
  /// made anywhere else, in tests and for the Play Store bundle
  /// (SELF_UPDATE=off): Play apps update through Play.
  static final AppUpdater instance = AppUpdater(
    installed: installedBuildNumber(),
    enabled:
        !kIsWeb &&
        Platform.isAndroid &&
        installedBuildNumber() > 0 &&
        const String.fromEnvironment('SELF_UPDATE') != 'off',
  );

  final int installed;
  final bool enabled;
  final UpdateNative native;
  final Future<Directory> Function() _folder;
  final Uri infoUrl;
  final DateTime Function() now;

  /// Between tries of a dropped download: four tries in all.
  final List<Duration> retryWaits;

  /// The longest any one wait may take: to connect, for an answer, between
  /// two pieces of the download.
  final Duration waitCap;

  static Future<Directory> _cacheFolder() async =>
      Directory('${(await getTemporaryDirectory()).path}/app_update');

  UpdateStage _stage = UpdateStage.idle;
  UpdateStage get stage => _stage;
  UpdateProblem? _problem;
  UpdateProblem? get problem => _problem;

  /// The newest build GitHub has, once looked.
  UpdateInfo? _latest;
  UpdateInfo? get latest => _latest;

  int _got = 0;

  /// Bytes downloaded so far.
  int get got => _got;

  File? _ready;

  /// Bytes the phone is short of, when [problem] is noSpace.
  int need = 0;

  DateTime? _lastLook;
  bool _busy = false;
  bool get busy => _busy;

  /// Set once a download is whole and checked; the watch opens the
  /// question then (not while the person is downloading by hand on
  /// Settings, where the sheet is already open).
  final ValueNotifier<int?> readyToAsk = ValueNotifier(null);

  void _set(UpdateStage stage, {UpdateProblem? problem}) {
    _stage = stage;
    _problem = problem;
    notifyListeners();
  }

  /// Deletes every file in the update folder except, at most, the one being
  /// fetched. Run on every start and before each download.
  Future<void> clean({int? keep}) async {
    if (!enabled) return;
    try {
      final dir = await _folder();
      if (!await dir.exists()) return;
      final files = <String, DateTime>{};
      final entries = await dir.list().toList();
      for (final e in entries) {
        final name = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
        if (e is File) {
          files[name] = await e.lastModified();
        } else {
          await e.delete(recursive: true);
        }
      }
      final drop = updateFilesToDelete(
        files,
        installed: installed,
        keep: keep,
        now: now(),
      );
      for (final name in drop) {
        try {
          await File('${dir.path}/$name').delete();
        } on FileSystemException {
          // Gone already.
        }
      }
      if (drop.length == files.length) {
        try {
          await dir.delete();
        } on FileSystemException {
          // Not empty after all.
        }
      }
    } on Object catch (e) {
      debugPrint('app update clean: $e');
    }
  }

  /// Looks by itself: at most every 30 minutes.
  Future<void> autoCheck() async {
    if (!enabled || _busy) return;
    final last = _lastLook;
    if (last != null && now().difference(last) < const Duration(minutes: 30)) {
      // Downloaded earlier and put off: ask again once its wait is over.
      if (_stage == UpdateStage.ready) await _maybeAsk();
      return;
    }
    await run(byHand: false);
  }

  /// Looks for a newer build and, when there is one, downloads and checks
  /// it. [byHand]: from the Settings row.
  Future<void> run({required bool byHand}) async {
    if (!enabled || _busy) return;
    _busy = true;
    _lastLook = now();
    try {
      _set(UpdateStage.checking);
      final info = await _look();
      if (info == null) return;
      await _offer(info, byHand: byHand);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// [run] from what version.json said: in tests, with a file server on
  /// this computer.
  @visibleForTesting
  Future<void> runWith(UpdateInfo info) async {
    _busy = true;
    try {
      await _offer(info, byHand: true);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _offer(UpdateInfo info, {required bool byHand}) async {
    _latest = info;
    if (info.build <= installed) {
      await clean();
      _set(UpdateStage.upToDate);
      return;
    }
    File? file;
    try {
      file = await _download(info);
    } on Object catch (e) {
      debugPrint('app update: $e');
      _set(UpdateStage.failed, problem: UpdateProblem.downloadFailed);
    }
    if (file == null) return;
    _ready = file;
    _set(UpdateStage.ready);
    if (!byHand) await _maybeAsk();
  }

  Future<UpdateInfo?> _look() async {
    try {
      final body = await _get(infoUrl);
      final info = UpdateInfo.fromJson(jsonDecode(body), from: infoUrl);
      if (info == null) {
        _set(UpdateStage.failed, problem: UpdateProblem.checkFailed);
      }
      return info;
    } on SocketException {
      _set(UpdateStage.failed, problem: UpdateProblem.offline);
    } on Object catch (e) {
      debugPrint('app update check: $e');
      _set(UpdateStage.failed, problem: UpdateProblem.checkFailed);
    }
    return null;
  }

  HttpClient _client() => HttpClient()
    ..connectionTimeout = waitCap
    ..idleTimeout = const Duration(seconds: 5)
    ..userAgent = 'ShopManager/$installed';

  /// Opens [url], following GitHub's moves to its file server by hand, so
  /// a Range asked for reaches the server that has the file.
  Future<HttpClientResponse> _open(
    HttpClient client,
    Uri url, {
    int from = 0,
  }) async {
    var at = url;
    for (var hop = 0; hop < 6; hop++) {
      final req = await client.getUrl(at).timeout(waitCap);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      if (from > 0) req.headers.set(HttpHeaders.rangeHeader, 'bytes=$from-');
      final res = await req.close().timeout(waitCap);
      if (!res.isRedirect) return res;
      final to = res.headers.value(HttpHeaders.locationHeader);
      await res.drain<void>().timeout(waitCap, onTimeout: () {});
      if (to == null || to.isEmpty) break;
      at = at.resolve(to);
    }
    throw const _TryAgain('too many moves');
  }

  Future<String> _get(Uri url) async {
    final client = _client();
    try {
      final res = await _open(client, url);
      if (res.statusCode != 200) {
        await res.drain<void>().timeout(waitCap, onTimeout: () {});
        throw HttpException('status ${res.statusCode}', uri: url);
      }
      return await res.transform(utf8.decoder).join().timeout(waitCap);
    } finally {
      client.close(force: true);
    }
  }

  /// The checked file, or null with the problem set.
  Future<File?> _download(UpdateInfo info, {bool again = false}) async {
    await clean(keep: info.build);
    final dir = await _folder();
    await dir.create(recursive: true);
    final whole = File('${dir.path}/${updateFileName(info.build)}');
    final part = File('${dir.path}/${updateFileName(info.build, part: true)}');

    // Downloaded before (and put off, or the app was closed).
    if (await whole.exists()) {
      if (await whole.length() == info.size &&
          await native.sha256(whole.path) == info.sha256) {
        _got = info.size;
        return whole;
      }
      await whole.delete();
    }

    _got = await part.exists() ? await part.length() : 0;
    if (_got > info.size) {
      await part.delete();
      _got = 0;
    }
    final free = await native.freeBytes(dir.path);
    final needed = info.size - _got + 30 * 1024 * 1024;
    if (free >= 0 && free < needed) {
      need = needed - free;
      _set(UpdateStage.failed, problem: UpdateProblem.noSpace);
      return null;
    }
    _set(UpdateStage.downloading);

    for (var attempt = 0; ; attempt++) {
      try {
        await _fetch(info, part);
        break;
      } on Object catch (e) {
        debugPrint('app update download, try ${attempt + 1}: $e');
        final offline = e is SocketException || e is HandshakeException;
        if (attempt >= retryWaits.length) {
          _set(
            UpdateStage.failed,
            problem: offline
                ? UpdateProblem.offline
                : UpdateProblem.downloadFailed,
          );
          return null;
        }
        await Future<void>.delayed(retryWaits[attempt]);
      }
    }

    final length = await part.length();
    final sha = length == info.size ? await native.sha256(part.path) : null;
    if (sha != info.sha256) {
      await part.delete();
      _got = 0;
      // The APK may have been changed for a newer one while this one came:
      // look again once and fetch the newer one. The same build again is
      // left to the next look (GitHub may be halfway through putting up
      // the new file), or to Try again.
      if (!again) {
        final fresh = await _look();
        if (fresh == null) return null;
        _latest = fresh;
        if (fresh.build <= installed) {
          _set(UpdateStage.upToDate);
          return null;
        }
        if (fresh.build != info.build) {
          return _download(fresh, again: true);
        }
      }
      _set(UpdateStage.failed, problem: UpdateProblem.badFile);
      return null;
    }
    return part.rename(whole.path);
  }

  /// One try: from where [part] ends to the end of the file.
  Future<void> _fetch(UpdateInfo info, File part) async {
    var have = await part.exists() ? await part.length() : 0;
    if (have >= info.size) return;
    final client = _client();
    IOSink? sink;
    try {
      final res = await _open(client, info.apk, from: have);
      if (res.statusCode == 416) {
        // The server has less than the phone: start again.
        await res.drain<void>().timeout(waitCap, onTimeout: () {});
        if (await part.exists()) await part.delete();
        _got = 0;
        throw const _TryAgain('416');
      }
      final range = res.headers.value(HttpHeaders.contentRangeHeader) ?? '';
      final goesOn = res.statusCode == 206 && range.startsWith('bytes $have-');
      if (res.statusCode != 200 && !goesOn) {
        await res.drain<void>().timeout(waitCap, onTimeout: () {});
        throw _TryAgain('status ${res.statusCode}');
      }
      if (!goesOn) have = 0;
      sink = part.openWrite(mode: goesOn ? FileMode.append : FileMode.write);
      _got = have;
      notifyListeners();
      var shown = DateTime.fromMillisecondsSinceEpoch(0);
      await for (final piece in res.timeout(waitCap)) {
        sink.add(piece);
        have += piece.length;
        _got = have;
        if (have > info.size) {
          throw const _TryAgain('longer than told');
        }
        final t = now();
        if (t.difference(shown) > const Duration(milliseconds: 300)) {
          shown = t;
          notifyListeners();
        }
      }
      notifyListeners();
      if (have < info.size) throw const _TryAgain('cut short');
    } finally {
      try {
        await sink?.flush();
        await sink?.close();
      } on Object catch (_) {
        // The file is checked before use.
      }
      client.close(force: true);
      if (_got > info.size && await part.exists()) {
        await part.delete();
        _got = 0;
      }
    }
  }

  // ---- asking -------------------------------------------------------

  static const _laterKey = 'app_update_later';

  /// "Later" on the question: not asked again for 3 hours (the Settings row
  /// still installs it at once).
  Future<void> putOff() async {
    final b = _latest?.build;
    if (b == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _laterKey,
        '$b ${now().add(const Duration(hours: 3)).millisecondsSinceEpoch}',
      );
    } on Object catch (_) {
      // Asked again sooner: no harm.
    }
  }

  Future<void> _maybeAsk() async {
    final b = _latest?.build;
    if (b == null || _stage != UpdateStage.ready) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final kept = (prefs.getString(_laterKey) ?? '').split(' ');
      if (kept.length == 2 && kept[0] == '$b') {
        final until = int.tryParse(kept[1]) ?? 0;
        if (now().millisecondsSinceEpoch < until) return;
      }
    } on Object catch (_) {
      // Asked now.
    }
    readyToAsk.value = null;
    readyToAsk.value = b;
  }

  /// Opens the phone's install screen. When the phone first wants the
  /// switch turned on, [stage] says so; [backInFront] goes on by itself.
  Future<void> install() async {
    final file = _ready;
    if (file == null) return;
    String answer;
    try {
      answer = await native.install(file.path);
    } on Object catch (_) {
      answer = 'failed';
    }
    switch (answer) {
      case 'ok':
        // The phone's screen is up. The file is deleted on the next start,
        // once this build is the one installed.
        return;
      case 'permission':
        _set(UpdateStage.needsPermission);
      case 'missing':
        _ready = null;
        _lastLook = null;
        _set(UpdateStage.failed, problem: UpdateProblem.badFile);
      default:
        _set(UpdateStage.failed, problem: UpdateProblem.installFailed);
    }
  }

  Future<void> openPermission() async {
    try {
      await native.openInstallSettings();
    } on Object catch (_) {
      // The sheet still says what to turn on.
    }
  }

  /// The app is back in front: after the switch was turned on, the install
  /// screen opens at once.
  Future<void> backInFront() async {
    if (_stage != UpdateStage.needsPermission) return;
    bool ok;
    try {
      ok = await native.canInstall();
    } on Object catch (_) {
      ok = false;
    }
    if (!ok) return;
    _set(UpdateStage.ready);
    await install();
  }

  /// Back online after a check or download that could not reach GitHub.
  bool get waitsForInternet =>
      _stage == UpdateStage.failed && _problem == UpdateProblem.offline;

  /// Forgets the 30-minute wait (back online after no internet).
  void lookAgainSoon() => _lastLook = null;

  @override
  void dispose() {
    readyToAsk.dispose();
    super.dispose();
  }
}
