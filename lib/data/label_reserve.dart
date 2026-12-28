/// LABEL NUMBERS KEPT ON THE PHONE
///
/// A sticker for a record with no number needs a new number, and the only
/// place a new number comes from is the shop's counter (a server step). So
/// each phone keeps a few numbers of its own, taken from the counter in one
/// step while it is online, and a first print takes one of those: it waits on
/// no server (`mintLabelNumber`, firestore_label_repository.dart).
///
/// **Why the first print still spun after build 374** (owner, 28 Dec 2026:
/// "sometimes print and sometimes don't, and it prints okay when the label
/// has a number"): the phone's numbers were taken once when the app opened,
/// and the step that takes them had no time limit. On the shop's slow line
/// that step could hang, and while it hung no other top-up was ever tried
/// again (a "busy" flag stayed on until the app was closed). With nothing
/// kept, every first print asked the counter itself and waited for it, up to
/// 15 seconds, then printed or did not depending on the line. A reprint
/// needs no new number, so it always printed.
///
/// Now a top-up is given [blockWait] at most; one that did not land is tried
/// again every [retryEvery] until the phone holds [size] numbers, and one
/// that hung never stops the next one. A late answer from a step that was
/// given up on is simply not kept: those numbers are never printed (a gap in
/// the numbers, never the same number twice).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

/// How long one top-up waits for the shop's counter.
const Duration kLabelBlockWait = Duration(seconds: 20);

/// How often a top-up that did not land is tried again.
const Duration kLabelReserveRetry = Duration(seconds: 30);

class LabelReserve {
  LabelReserve({
    required this.block,
    required this.read,
    required this.write,
    this.size = 20,
    this.blockWait = kLabelBlockWait,
    this.retryEvery = kLabelReserveRetry,
    bool Function()? offline,
    DateTime Function()? now,
  }) : _offline = offline ?? (() => false),
       _now = now ?? DateTime.now;

  /// [count] numbers off the shop's counter in one step: the first of them.
  final Future<int> Function(int count) block;

  /// The numbers kept on this phone, and keeping them.
  final Future<List<int>> Function() read;
  final Future<void> Function(List<int> numbers) write;

  /// How many numbers the phone tries to keep.
  final int size;
  final Duration blockWait;
  final Duration retryEvery;
  final bool Function() _offline;
  final DateTime Function() _now;

  /// The top-up running now, and when it started.
  Future<void>? _running;
  DateTime? _startedAt;
  Timer? _retry;
  bool _closed = false;

  /// Takes the lowest kept number, written off the list before it is used so
  /// it can never be given twice. Null when none is kept.
  Future<int?> take() => _oneAtATime(() async {
    final kept = [...await read()]..sort();
    if (kept.isEmpty) return null;
    final number = kept.removeAt(0);
    await write(kept);
    return number;
  });

  /// Fills the phone's numbers back up when fewer than half are left.
  /// Never throws; never waits longer than [blockWait].
  Future<void> topUp() {
    if (_closed) return Future.value();
    final started = _startedAt;
    final running = _running;
    // One at a time, but a step that hung is not waited for forever.
    if (running != null &&
        started != null &&
        _now().difference(started) < blockWait) {
      return running;
    }
    _startedAt = _now();
    final mine = _topUp();
    _running = mine;
    return mine.whenComplete(() {
      if (identical(_running, mine)) {
        _running = null;
        _startedAt = null;
      }
    });
  }

  Future<void> _topUp() async {
    try {
      final kept = await read();
      if (kept.length >= size ~/ 2) return;
      if (_offline()) {
        _again();
        return;
      }
      final want = size - kept.length;
      final first = await block(want).timeout(blockWait);
      // Read again: some may have been used while the server answered.
      await _oneAtATime(
        () async => write([
          ...await read(),
          for (var i = 0; i < want; i++) first + i,
        ]),
      );
      _retry?.cancel();
      _retry = null;
    } catch (e) {
      debugPrint('label numbers for this phone not taken: $e');
      _again();
    }
  }

  void _again() {
    if (_closed || _retry != null) return;
    _retry = Timer(retryEvery, () {
      _retry = null;
      unawaited(topUp());
    });
  }

  /// Stops trying (the shop was left).
  void close() {
    _closed = true;
    _retry?.cancel();
    _retry = null;
  }

  /// The kept numbers are read and written back by one step at a time, or
  /// two labels could be given the same number (B-23).
  Future<void> _turn = Future.value();

  Future<T> _oneAtATime<T>(Future<T> Function() step) {
    final mine = _turn.then((_) => step());
    _turn = mine.then<void>((_) {}, onError: (_) {});
    return mine;
  }
}
