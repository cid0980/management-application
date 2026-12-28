import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/app_update.dart';

/// The in-app update (owner, 28 Dec 2026): reliable, and no files left
/// behind.
void main() {
  // 300 000 bytes, the same every time, and their SHA-256.
  final apk = List<int>.generate(300000, (i) => i % 251);
  const apkSha =
      '3c65ea93424a9c362fec0e3a69ea36031e8a358441479dd665cc6110eabe7b08';
  final at = DateTime(2026, 12, 28, 12);

  group('what version.json says', () {
    final from = Uri.parse(kUpdateInfoUrl);

    test('a whole one is read', () {
      final info = UpdateInfo.fromJson({
        'build': 366,
        'version': '1.0.0',
        'apk':
            'https://github.com/cid0980/management-application/releases/download/latest/shop-manager.apk',
        'size': 1000,
        'sha256': apkSha.toUpperCase(),
      }, from: from);
      expect(info, isNotNull);
      expect(info!.build, 366);
      expect(info.size, 1000);
      expect(info.sha256, apkSha);
    });

    test('a half or strange one is no update', () {
      final whole = {
        'build': 366,
        'apk': 'https://example.com/a.apk',
        'size': 1000,
        'sha256': apkSha,
      };
      expect(UpdateInfo.fromJson(whole, from: from), isNotNull);
      for (final key in whole.keys) {
        expect(
          UpdateInfo.fromJson({...whole}..remove(key), from: from),
          isNull,
          reason: key,
        );
      }
      expect(UpdateInfo.fromJson({...whole, 'size': 0}, from: from), isNull);
      expect(
        UpdateInfo.fromJson({...whole, 'sha256': 'abc'}, from: from),
        isNull,
      );
      expect(
        UpdateInfo.fromJson({
          ...whole,
          'apk': 'http://example.com/a.apk',
        }, from: from),
        isNull,
        reason: 'not https',
      );
      expect(UpdateInfo.fromJson('nothing', from: from), isNull);
    });
  });

  group('no files left behind', () {
    test('only the build being fetched stays', () {
      final drop = updateFilesToDelete(
        {
          'build-360.apk': at,
          'build-365.apk.part': at,
          'build-366.apk.part': at,
          'build-367.apk': at,
          'other.bin': at,
        },
        installed: 365,
        keep: 366,
        now: at,
      );
      expect(drop.toSet(), {
        'build-360.apk',
        'build-365.apk.part',
        'build-367.apk',
        'other.bin',
      });
    });

    test('installed: its own file goes on the next start', () {
      expect(
        updateFilesToDelete({'build-366.apk': at}, installed: 366, now: at),
        ['build-366.apk'],
      );
    });

    test('with nothing being fetched, only the newest newer one stays', () {
      final drop = updateFilesToDelete(
        {
          'build-366.apk': at,
          'build-367.apk': at,
          'build-367.apk.part': at,
        },
        installed: 365,
        now: at,
      );
      expect(drop.toSet(), {'build-366.apk', 'build-367.apk.part'});
    });

    test('a file nobody installed goes after three days', () {
      expect(
        updateFilesToDelete(
          {'build-366.apk': at.subtract(const Duration(days: 4))},
          installed: 365,
          now: at,
        ),
        ['build-366.apk'],
      );
    });
  });

  group('download', () {
    late HttpServer server;
    late Directory folder;
    late List<String?> ranges;
    var cutFirst = true;

    setUp(() async {
      HttpOverrides.global = null;
      ranges = [];
      cutFirst = true;
      folder = await Directory.systemTemp.createTemp('app_update_test');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        final res = req.response;
        switch (req.uri.path) {
          case '/version.json':
            res.write(
              jsonEncode({
                'build': 366,
                'version': '1.0.0',
                'apk': 'https://github.example/apk',
                'size': apk.length,
                'sha256': apkSha,
              }),
            );
          case '/apk':
            // GitHub sends the file from another server.
            res.statusCode = HttpStatus.found;
            res.headers.set(HttpHeaders.locationHeader, '/file');
          case '/file':
            final range = req.headers.value(HttpHeaders.rangeHeader);
            ranges.add(range);
            if (range == null) {
              if (cutFirst) {
                // The line drops a third of the way in.
                cutFirst = false;
                res.add(apk.sublist(0, 100000));
              } else {
                res.add(apk);
              }
            } else {
              final from = int.parse(
                RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!,
              );
              res.statusCode = HttpStatus.partialContent;
              res.headers.set(
                HttpHeaders.contentRangeHeader,
                'bytes $from-${apk.length - 1}/${apk.length}',
              );
              res.add(apk.sublist(from));
            }
          default:
            res.statusCode = HttpStatus.notFound;
        }
        await res.close();
      });
    });

    tearDown(() async {
      await server.close(force: true);
      if (await folder.exists()) await folder.delete(recursive: true);
    });

    AppUpdater updater(_FakeNative native) {
      final base = 'http://${server.address.host}:${server.port}';
      return AppUpdater(
        installed: 365,
        enabled: true,
        native: native,
        folder: () async => folder,
        infoUrl: Uri.parse('$base/version.json'),
        now: () => at,
        retryWaits: const [Duration.zero, Duration.zero, Duration.zero],
        waitCap: const Duration(seconds: 5),
      );
    }

    test('a dropped line goes on from where it stopped', () async {
      final native = _FakeNative(apk, apkSha);
      final u = updater(native);
      await u.runWith(
        UpdateInfo(
          build: 366,
          apk: Uri.parse(
            'http://${server.address.host}:${server.port}/apk',
          ),
          size: apk.length,
          sha256: apkSha,
        ),
      );
      expect(u.stage, UpdateStage.ready);
      expect(ranges, [null, 'bytes=100000-']);
      final files = folder
          .listSync()
          .map((e) => e.uri.pathSegments.last)
          .toList();
      expect(files, ['build-366.apk']);
      expect(File('${folder.path}/build-366.apk').readAsBytesSync(), apk);
    });

    test('a broken file is deleted, not offered', () async {
      cutFirst = false;
      // The file comes whole, but its fingerprint is not the one told.
      final u = updater(_FakeNative(apk, apkSha));
      await u.runWith(
        UpdateInfo(
          build: 366,
          apk: Uri.parse(
            'http://${server.address.host}:${server.port}/apk',
          ),
          size: apk.length,
          sha256: 'f' * 64,
        ),
      );
      expect(u.stage, UpdateStage.failed);
      expect(u.problem, UpdateProblem.badFile);
      expect(folder.existsSync() ? folder.listSync() : const [], isEmpty);
    });

    test('nothing newer: nothing downloaded, old files cleaned', () async {
      File('${folder.path}/build-300.apk').writeAsBytesSync([1, 2, 3]);
      final u = AppUpdater(
        installed: 400,
        enabled: true,
        native: _FakeNative(apk, apkSha),
        folder: () async => folder,
        infoUrl: Uri.parse(
          'http://${server.address.host}:${server.port}/version.json',
        ),
        now: () => at,
      );
      await u.run(byHand: true);
      expect(u.stage, UpdateStage.upToDate);
      expect(ranges, isEmpty);
      expect(File('${folder.path}/build-300.apk').existsSync(), isFalse);
    });

    test('install opens the phone screen; a switch that is off is said', () async {
      final native = _FakeNative(apk, apkSha)..allowed = false;
      final u = updater(native);
      await u.runWith(
        UpdateInfo(
          build: 366,
          apk: Uri.parse(
            'http://${server.address.host}:${server.port}/apk',
          ),
          size: apk.length,
          sha256: apkSha,
        ),
      );
      await u.install();
      expect(u.stage, UpdateStage.needsPermission);
      native.allowed = true;
      await u.backInFront();
      expect(native.installed, ['${folder.path}/build-366.apk']);
    });

    test('a build that cannot update does nothing', () async {
      final u = AppUpdater(
        installed: 0,
        enabled: false,
        native: _FakeNative(apk, apkSha),
        folder: () async => folder,
      );
      await u.run(byHand: true);
      await u.clean();
      expect(u.stage, UpdateStage.idle);
      expect(ranges, isEmpty);
    });
  });
}

class _FakeNative implements UpdateNative {
  _FakeNative(this.bytes, this.sha);

  final List<int> bytes;
  final String sha;
  bool allowed = true;
  final installed = <String>[];

  @override
  Future<String?> sha256(String path) async {
    final got = await File(path).readAsBytes();
    if (got.length != bytes.length) return 'short';
    for (var i = 0; i < got.length; i++) {
      if (got[i] != bytes[i]) return 'different';
    }
    return sha;
  }

  @override
  Future<int> freeBytes(String path) async => -1;

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<bool> openInstallSettings() async => true;

  @override
  Future<String> install(String path) async {
    if (!allowed) return 'permission';
    installed.add(path);
    return 'ok';
  }
}
