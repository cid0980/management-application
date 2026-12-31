/// LISTENING: the microphone, and the engine that writes down what was said
/// (`sherpa_onnx`, on the phone; owner, 30 December 2026). The sound is kept
/// only while it is being understood, and is never written to a file.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'listen_models.dart';
import 'listen_store.dart';
import 'speech_end.dart';

/// What came of listening once.
enum Hearing { said, nothing, noMicrophone, failed, stopped }

enum EarState { idle, listening, thinking }

/// The microphone: 16-bit sound, 16,000 times a second, one channel. A test
/// puts its own here.
abstract class Microphone {
  Future<bool> allowed();
  Future<Stream<Uint8List>> open(int rate);
  Future<void> close();
}

class PhoneMicrophone implements Microphone {
  AudioRecorder? _recorder;

  @override
  Future<bool> allowed() => (_recorder ??= AudioRecorder()).hasPermission();

  @override
  Future<Stream<Uint8List>> open(int rate) =>
      (_recorder ??= AudioRecorder()).startStream(
        RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: rate,
          numChannels: 1,
          noiseSuppress: true,
          androidConfig: const AndroidRecordConfig(
            audioSource: AndroidAudioSource.voiceRecognition,
          ),
        ),
      );

  @override
  Future<void> close() async {
    final r = _recorder;
    _recorder = null;
    if (r == null) return;
    try {
      await r.stop();
    } finally {
      await r.dispose();
    }
  }
}

/// Turns sound into words. A test puts its own here.
abstract class Transcriber {
  /// Gets [language] ready; called as soon as the microphone opens, so the
  /// wait after speaking is short.
  Future<void> warm(String language);
  Future<String> words(String language, Float32List samples);
  void rest();
}

class Ear extends ChangeNotifier {
  Ear(this._words, {Microphone? microphone})
    : _mic = microphone ?? PhoneMicrophone();

  static const rate = 16000;

  final Transcriber _words;
  final Microphone _mic;

  EarState state = EarState.idle;

  /// How loud it is just now, 0 to 1.
  double level = 0;

  StreamSubscription<Uint8List>? _sound;
  Completer<Hearing>? _over;
  Timer? _tired;

  /// Listens in [language] until the person stops speaking.
  Future<(Hearing, String)> listen(String language) async {
    if (state != EarState.idle) return (Hearing.stopped, '');
    _tired?.cancel();
    _set(EarState.listening);
    try {
      if (!await _mic.allowed()) return (Hearing.noMicrophone, '');
      final over = _over = Completer<Hearing>();
      final end = SpeechEnd(rate: rate);
      final odd = <int>[];
      final pieces = <Float32List>[];
      final ready = _words.warm(language);
      // Said below, where the words are asked for.
      unawaited(ready.catchError((Object _) {}));
      final sound = await _mic.open(rate);
      void finish(Hearing how) {
        if (!over.isCompleted) over.complete(how);
      }

      _sound = sound.listen(
        (bytes) {
          if (over.isCompleted) return;
          final samples = samplesOf(bytes, odd);
          pieces.add(samples);
          final now = end.add(samples);
          level = end.level;
          notifyListeners();
          if (now == Speech.finished) finish(Hearing.said);
          if (now == Speech.nothing) finish(Hearing.nothing);
        },
        onError: (Object _) => finish(Hearing.failed),
        onDone: () => finish(Hearing.said),
      );
      final how = await over.future;
      await _quiet();
      if (how != Hearing.said) return (how, '');
      _set(EarState.thinking);
      await ready;
      final all = Float32List(pieces.fold(0, (t, p) => t + p.length));
      var at = 0;
      for (final p in pieces) {
        all.setAll(at, p);
        at += p.length;
      }
      if (all.length < rate ~/ 4) return (Hearing.nothing, '');
      final text = (await _words.words(language, all)).trim();
      return (text.isEmpty ? Hearing.nothing : Hearing.said, text);
    } catch (_) {
      return (Hearing.failed, '');
    } finally {
      await _quiet();
      _over = null;
      _set(EarState.idle);
      // The engine holds a few hundred MB: let go when it is not used.
      _tired = Timer(const Duration(minutes: 2), _words.rest);
    }
  }

  /// "I have finished": what was said so far is understood now.
  void finish() {
    if (_over case final o? when !o.isCompleted) o.complete(Hearing.said);
  }

  /// Never mind: nothing is understood of it.
  void cancel() {
    if (_over case final o? when !o.isCompleted) o.complete(Hearing.stopped);
  }

  Future<void> _quiet() async {
    final s = _sound;
    _sound = null;
    level = 0;
    if (s == null) return;
    await s.cancel();
    try {
      await _mic.close();
    } catch (_) {}
  }

  void _set(EarState s) {
    state = s;
    if (!_gone) notifyListeners();
  }

  bool _gone = false;

  @override
  void dispose() {
    _gone = true;
    cancel();
    _tired?.cancel();
    _words.rest();
    super.dispose();
  }
}

/// The engine, in an isolate of its own: the page never waits for it.
class PhoneTranscriber implements Transcriber {
  PhoneTranscriber(this._store);

  final ListenStore _store;
  SendPort? _to;
  Future<void>? _starting;
  final _waiting = <int, Completer<String>>{};
  var _n = 0;

  Future<void> _start() async {
    if (_to != null) return;
    final from = ReceivePort();
    final ready = Completer<SendPort>();
    from.listen((message) {
      switch (message) {
        case final SendPort p:
          ready.complete(p);
        case (final int n, final String text, final String wrong):
          final w = _waiting.remove(n);
          if (wrong.isEmpty) {
            w?.complete(text);
          } else {
            w?.completeError(StateError(wrong));
          }
        case _:
          // It died: nobody waits for ever.
          for (final w in _waiting.values) {
            w.completeError(StateError('the listening engine stopped'));
          }
          _waiting.clear();
          _to = null;
          from.close();
      }
    });
    await Isolate.spawn(_work, from.sendPort, onExit: from.sendPort);
    _to = await ready.future;
  }

  Future<String> _ask(String language, Float32List samples) async {
    await (_starting ??= _start().whenComplete(() => _starting = null));
    final model = await _store.path(language, kListenModel);
    final tokens = await _store.path(language, kListenTokens);
    final n = _n++;
    final done = _waiting[n] = Completer<String>();
    _to!.send((n, model, tokens, samples));
    return done.future;
  }

  @override
  Future<void> warm(String language) => _ask(language, Float32List(0));

  @override
  Future<String> words(String language, Float32List samples) =>
      _ask(language, samples);

  @override
  void rest() => _to?.send(null);

  static void _work(SendPort back) {
    sherpa.initBindings();
    final asks = ReceivePort();
    sherpa.OfflineRecognizer? engine;
    var loaded = '';
    back.send(asks.sendPort);
    asks.listen((message) {
      if (message == null) {
        engine?.free();
        asks.close();
        return;
      }
      final (int n, String model, String tokens, Float32List samples) =
          message as (int, String, String, Float32List);
      try {
        if (loaded != model) {
          engine?.free();
          engine = null;
          loaded = '';
          engine = sherpa.OfflineRecognizer(
            sherpa.OfflineRecognizerConfig(
              model: sherpa.OfflineModelConfig(
                nemoCtc: sherpa.OfflineNemoEncDecCtcModelConfig(model: model),
                tokens: tokens,
                numThreads: 4,
                debug: false,
              ),
            ),
          );
          loaded = model;
        }
        var text = '';
        if (samples.isNotEmpty) {
          final stream = engine!.createStream();
          stream.acceptWaveform(samples: samples, sampleRate: Ear.rate);
          engine!.decode(stream);
          text = engine!.getResult(stream).text;
          stream.free();
        }
        back.send((n, text, ''));
      } catch (e) {
        back.send((n, '', '$e'));
      }
    });
  }
}
