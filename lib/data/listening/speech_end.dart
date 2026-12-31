/// WHEN SOMEBODY HAS FINISHED SPEAKING
///
/// The loudness of what the microphone brings, a piece of 30 ms at a time,
/// against the shop's own noise: it is over after a good second of quiet once
/// something was said.
library;

import 'dart:math' as math;
import 'dart:typed_data';

enum Speech { waiting, speaking, finished, nothing }

class SpeechEnd {
  SpeechEnd({
    this.rate = 16000,
    this.quiet = const Duration(milliseconds: 1200),
    this.longest = const Duration(seconds: 15),
    this.patience = const Duration(seconds: 6),
  });

  final int rate;

  /// The silence that ends it.
  final Duration quiet;

  /// However long somebody talks, this is where it stops.
  final Duration longest;

  /// Nobody spoke for this long: nothing to understand.
  final Duration patience;

  int get _piece => rate * 30 ~/ 1000;

  final _kept = <double>[];

  /// The room's own noise, following it down at once and up slowly.
  double _floor = 0;
  int _pieces = 0;
  int _loud = 0;
  int _silent = 0;
  bool _spoke = false;

  /// 0 to 1, for the moving line on the page.
  double level = 0;

  Duration get heard => Duration(milliseconds: _pieces * 30);

  /// Takes the next [samples] (-1 to 1) and says where it stands.
  Speech add(Float32List samples) {
    _kept.addAll(samples);
    var at = 0;
    while (_kept.length - at >= _piece) {
      var sum = 0.0;
      for (var i = at; i < at + _piece; i++) {
        sum += _kept[i] * _kept[i];
      }
      at += _piece;
      final said = _next(math.sqrt(sum / _piece));
      if (said == Speech.finished || said == Speech.nothing) {
        _kept.clear();
        return said;
      }
    }
    _kept.removeRange(0, at);
    return _spoke ? Speech.speaking : Speech.waiting;
  }

  Speech _next(double loudness) {
    _pieces++;
    if (_pieces == 1 || loudness < _floor) {
      _floor = loudness;
    } else if (!_spoke) {
      _floor += (loudness - _floor) * .01;
    }
    level = (loudness * 8).clamp(0, 1).toDouble();
    final loud = loudness > math.max(_floor * 2.5, .008);
    if (loud) {
      _loud++;
      _silent = 0;
      // A knock on the counter is not a word: a fifth of a second is.
      if (_loud >= 6) _spoke = true;
    } else {
      _silent++;
      if (_silent > 8 && !_spoke) _loud = 0;
    }
    final now = heard;
    if (_spoke && _silent * 30 >= quiet.inMilliseconds) return Speech.finished;
    if (now >= longest) return _spoke ? Speech.finished : Speech.nothing;
    if (!_spoke && now >= patience) return Speech.nothing;
    return _spoke ? Speech.speaking : Speech.waiting;
  }
}

/// The microphone's 16-bit pieces as numbers from -1 to 1. [odd] carries a
/// byte left over from the piece before.
Float32List samplesOf(Uint8List bytes, List<int> odd) {
  final all = odd.isEmpty ? bytes : Uint8List.fromList([...odd, ...bytes]);
  odd.clear();
  final n = all.length ~/ 2;
  if (all.length.isOdd) odd.add(all.last);
  final data = ByteData.sublistView(all);
  final out = Float32List(n);
  for (var i = 0; i < n; i++) {
    out[i] = data.getInt16(i * 2, Endian.little) / 32768;
  }
  return out;
}
