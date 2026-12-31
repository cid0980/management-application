// Listening: when somebody has finished, the download, and one turn at the
// microphone (owner, 30-31 December 2026).
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/listening/ear.dart';
import 'package:fm_shop/data/listening/listen_models.dart';
import 'package:fm_shop/data/listening/listen_store.dart';
import 'package:fm_shop/data/listening/speech_end.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// [ms] of a hum as loud as [loud].
Float32List _sound(int ms, double loud) => Float32List.fromList([
  for (var i = 0; i < 16 * ms; i++) loud * math.sin(i * .2),
]);

Uint8List _bytes(Float32List s) {
  final d = ByteData(s.length * 2);
  for (var i = 0; i < s.length; i++) {
    d.setInt16(i * 2, (s[i] * 32767).round(), Endian.little);
  }
  return d.buffer.asUint8List();
}

class _Mic implements Microphone {
  _Mic(this.sound, {this.may = true});
  final List<Uint8List> sound;
  final bool may;
  var closed = 0;

  @override
  Future<bool> allowed() async => may;
  @override
  Future<Stream<Uint8List>> open(int rate) async => Stream.fromIterable(sound);
  @override
  Future<void> close() async => closed++;
}

class _Words implements Transcriber {
  var samples = 0;
  @override
  Future<void> warm(String language) async {}
  @override
  Future<String> words(String language, Float32List s) async {
    samples = s.length;
    return ' samsung a12 ';
  }

  @override
  void rest() {}
}

void main() {
  group('the end of a sentence', () {
    test('a good second of quiet ends it, a short breath does not', () {
      final e = SpeechEnd();
      expect(e.add(_sound(600, .003)), Speech.waiting);
      expect(e.add(_sound(900, .2)), Speech.speaking);
      expect(e.add(_sound(600, .003)), Speech.speaking);
      expect(e.add(_sound(500, .2)), Speech.speaking);
      expect(e.add(_sound(1400, .003)), Speech.finished);
    });

    test('a knock is not a word, and nobody waits for ever', () {
      final e = SpeechEnd();
      expect(e.add(_sound(500, .003)), Speech.waiting);
      expect(e.add(_sound(60, .5)), Speech.waiting);
      expect(e.add(_sound(6000, .003)), Speech.nothing);
    });

    test('a noisy shop: speech stands over the noise', () {
      final e = SpeechEnd();
      expect(e.add(_sound(800, .03)), Speech.waiting);
      expect(e.add(_sound(800, .3)), Speech.speaking);
      expect(e.add(_sound(1400, .03)), Speech.finished);
    });

    test('a long talk is cut at fifteen seconds', () {
      final e = SpeechEnd()..add(_sound(300, .003));
      expect(e.add(_sound(16000, .2)), Speech.finished);
    });

    test('an odd byte is carried to the next piece', () {
      final all = _bytes(_sound(10, .5));
      final odd = <int>[];
      final a = samplesOf(Uint8List.sublistView(all, 0, 33), odd);
      final b = samplesOf(Uint8List.sublistView(all, 33), odd);
      expect([...a, ...b], samplesOf(all, []));
    });
  });

  group('one turn', () {
    final talk = [
      _bytes(_sound(300, .003)),
      _bytes(_sound(800, .2)),
      _bytes(_sound(1400, .003)),
      _bytes(_sound(5000, .2)),
    ];

    test('what was said, and the microphone is let go', () async {
      final mic = _Mic(talk);
      final words = _Words();
      final ear = Ear(words, microphone: mic);
      expect(await ear.listen('en'), (Hearing.said, 'samsung a12'));
      expect(mic.closed, 1);
      // What came after the quiet is not listened to.
      expect(words.samples, lessThan(16 * 3000));
      expect(ear.state, EarState.idle);
      ear.dispose();
    });

    test('no permission is said so', () async {
      final ear = Ear(_Words(), microphone: _Mic(talk, may: false));
      expect((await ear.listen('en')).$1, Hearing.noMicrophone);
      ear.dispose();
    });
  });

  group('the download', () {
    final body = List.generate(5000, (i) => i % 251);
    ListenLanguage lang([String? sha]) => ListenLanguage(
      code: 'ta',
      name: 'x',
      source: 'https://files.test',
      files: [
        (name: 'a', bytes: 5000, sha256: sha ?? '${sha256.convert(body)}'),
      ],
    );
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('listen'));
    tearDown(() => folder.deleteSync(recursive: true));

    ListenStore store(
      ListenLanguage l,
      Future<http.Response> Function(http.Request r) answer,
    ) => ListenStore(
      folder: () async => folder,
      client: () => MockClient(answer),
      languages: [l],
    );

    test('goes on from where it stopped, and is checked', () async {
      File('${folder.path}/ta/a.part')
        ..createSync(recursive: true)
        ..writeAsBytesSync(body.sublist(0, 2000));
      String? range;
      final s = store(lang(), (r) async {
        range = r.headers['range'];
        return http.Response.bytes(body.sublist(2000), 206);
      });
      expect(await s.download('ta'), isTrue);
      expect(range, 'bytes=2000-');
      expect(s.have, {'ta'});
      expect(s.languageFor('en'), 'ta');
      expect(File('${folder.path}/ta/a').readAsBytesSync(), body);
      await s.remove('ta');
      expect(s.have, isEmpty);
      expect(File('${folder.path}/ta/a').existsSync(), isFalse);
    });

    test('a file that is not the right one is thrown away', () async {
      final s = store(lang('00'), (_) async => http.Response.bytes(body, 200));
      expect(await s.download('ta'), isFalse);
      expect(s.trouble, ('ta', ListenTrouble.broken));
      expect(s.have, isEmpty);
    });

    test('cut off half way, it is not taken for the whole', () async {
      final s = store(
        lang(),
        (_) async => http.Response.bytes(body.sublist(0, 700), 200),
      );
      expect(await s.download('ta'), isFalse);
      expect(s.trouble, ('ta', ListenTrouble.internet));
      expect(File('${folder.path}/ta/a.part').lengthSync(), 700);
    });
  });
}
