/// THE LABEL REGISTRY, OUT OF FIRESTORE
///
/// The same `LabelRepository` the screens already talk to, backed by
/// `shops/{shopId}/label_registry`, **keyed by the label number itself**. The
/// document id is the number, so a duplicate is not a race this code has to
/// win — Firestore cannot hold two documents at one id.
///
/// **One registry mints every label.** Second-hand stock, service orders,
/// sales and products all come here. Each area used to keep a counter of its
/// own: four counters over one number space, and label 26042 ended up on two
/// different phones.
///
/// **Minting and attaching are one step.** [assign] takes the number off the
/// counter, writes it onto the record, and files the registry entry. A number
/// handed out and not attached is a sticker nobody can trace; a record
/// carrying a number with no entry is a scan that resolves to nothing.
///
/// **Numbers start at 26001, and never go backwards.** Below that are labels
/// the shop printed by hand years ago, and a scan of one of those must not
/// open a new record. The counter's floor is also lifted past anything already
/// in the registry, so a shop whose registry was imported does not reissue a
/// number that is already stuck to a phone.
///
/// **A reprint keeps its number and its copy.** The snapshot is a record of
/// what was printed; the live record is laid over it on a scan, which is where
/// today's price comes from. Refreshing the copy on a reprint would quietly
/// rewrite history on every sticker.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/common/counters.dart';
import '../domain/labels/label_entry.dart';
import '../domain/labels/label_target.dart';
import 'firestore_counter.dart';
import 'firestore_errors.dart';
import 'offline_write.dart';
import 'firestore_paths.dart';
import 'label_repository.dart';

/// How many of the latest labels are kept live on the phone.
const int kLiveLabels = 300;

/// How many label numbers each phone keeps for printing without internet.
const int kLabelReserve = 20;

/// Kinds of record that keep their own label number on the record.
const Set<LabelTargetKind> kRecordKeepsItsNumber = {
  LabelTargetKind.secondHand,
  LabelTargetKind.product,
};

/// A new label number: one this phone keeps ([kept]), or else the shop's
/// [counter], waited for [wait] at most; past that, [NeedsInternet].
/// A counter number that comes later is never printed: a gap, never a
/// duplicate.
Future<int> mintLabelNumber({
  required Future<int?> Function() kept,
  required Future<int> Function() counter,
  Duration wait = kLabelCounterMaxWait,
}) async {
  final mine = await kept();
  if (mine != null) return mine;
  return counter().timeout(
    wait,
    onTimeout: () => throw const NeedsInternet(kNeedsInternetLabel),
  );
}

/// How long a label waits for the shop's counter before it takes a number
/// kept on this phone (see `_mint` below).
const Duration kLabelServerWait = Duration(seconds: 6);

/// The longest a label waits for the shop's counter when the phone keeps no
/// number of its own.
const Duration kLabelCounterMaxWait = Duration(seconds: 15);

class FirestoreLabelStore extends ChangeNotifier implements LabelRepository {
  FirestoreLabelStore({
    required this.scope,
    required this.targets,
    NumberCounter? counter,
  }) : _counter = counter ?? FirestoreCounter(scope: scope);

  /// This shop, and only this shop. A label number is unique within a shop
  /// and nowhere else: two shops both starting at 26001 is correct.
  final ShopScope scope;

  final Map<LabelTargetKind, LabelTargetBinding> targets;
  final NumberCounter _counter;

  List<LabelEntry> _entries = const [];
  bool _loading = true;
  String? _error;
  bool _listening = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  @override
  List<LabelEntry> get entries => List.unmodifiable([
    ..._entries,
    for (final e in _fetched.values)
      if (!_entries.any((x) => x.number == e.number)) e,
  ]);

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  /// A hint for the labels page, not a promise: by the time a sticker is
  /// printed somebody else may have taken that number. Only [assign] decides.
  @override
  int get nextNumber => _floor();

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    _loading = true;
    _error = null;
    notifyListeners();

    // Only the latest labels are kept live on the phone. The registry grows
    // with every sticker ever printed — it was a quarter of the shop's reads
    // — and a scan needs one number, which [fetch] gets by itself.
    // Numbers for printing offline, taken while the phone is online.
    unawaited(_topUpReserve());
    // And again each time the phone is back online, so a phone that started
    // without internet still gets numbers for printing offline.
    ShopOnline.offline.addListener(_onlineAgain);
    _subscription = scope.labelRegistry
        .orderBy('number', descending: true)
        .limit(kLiveLabels)
        .snapshots()
        .listen(
          (snapshot) {
            _entries = [
              for (final doc in snapshot.docs)
                // The number comes off the document itself. The id is the same
                // number, which is what makes a duplicate impossible, and a
                // document whose field somehow disagrees is read by its field so
                // the entry still says what was printed.
                LabelEntry.fromMap(doc.data()),
            ]..sort((a, b) => a.number.compareTo(b.number));
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            _loading = false;
            _error = describeFirestoreError(e, 'label registry');
            notifyListeners();
          },
        );
  }

  @override
  LabelEntry? byNumber(int number) {
    for (final entry in _entries) {
      if (entry.number == number) return entry;
    }
    return _fetched[number];
  }

  /// Older labels read one at a time, kept for the rest of the session.
  final Map<int, LabelEntry> _fetched = {};

  @override
  Future<LabelEntry?> fetch(int number) async {
    final known = byNumber(number);
    if (known != null) return known;
    final doc = await scope.labelRegistry.doc('$number').get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    final entry = LabelEntry.fromMap(data);
    _fetched[number] = entry;
    notifyListeners();
    return entry;
  }

  @override
  LabelEntry? forRecord(LabelTargetKind kind, String recordId) {
    for (final entry in [..._entries, ..._fetched.values]) {
      if (entry.kind == kind && entry.recordId == recordId) return entry;
    }
    return null;
  }

  /// [forRecord], asking the server when the record's label is older than
  /// the ones kept on the phone — so an old record is never given a second
  /// sticker.
  Future<LabelEntry?> _forRecordOnServer(
    LabelTargetKind kind,
    String recordId,
  ) async {
    final local = forRecord(kind, recordId);
    if (local != null) return local;
    final asked = scope.labelRegistry
        .where('recordId', isEqualTo: recordId)
        .limit(5);
    Future<QuerySnapshot<Map<String, dynamic>>> kept() =>
        asked.get(const GetOptions(source: Source.cache));
    // A phone or product carries its own number, and putting a number on it
    // gives back the one it has (attach), so the phone's own copy is enough
    // here: the first print of one with no number waits on nothing (owner,
    // 28 Dec 2026: it spun, a reprint did not).
    final found = kRecordKeepsItsNumber.contains(kind)
        ? await kept()
        : await onlineOrOffline(
      // A slow line does not hold the sticker up: after a few seconds this
      // phone's own copy is asked instead.
      online: () => serverWithin(
        asked.get(),
        wait: kLabelServerWait,
        instead: kept,
      ),
      offline: kept,
    );
    for (final doc in found.docs) {
      final entry = LabelEntry.fromMap(doc.data());
      if (entry.kind == kind) {
        _fetched[entry.number] = entry;
        return entry;
      }
    }
    return null;
  }

  /// Labels being given right now, by record: Print pressed twice is one
  /// label (B-23).
  final Map<String, Future<LabelAssignment>> _assigning = {};

  @override
  Future<LabelAssignment> assign(LabelTargetKind kind, String recordId) {
    final key = '${kind.name}/$recordId';
    return _assigning[key] ??= _assign(
      kind,
      recordId,
    ).whenComplete(() => _assigning.remove(key));
  }

  Future<LabelAssignment> _assign(LabelTargetKind kind, String recordId) async {
    final existing = await _forRecordOnServer(kind, recordId);
    // Two stickers for one record resolve to the same place today and to
    // different places the moment one of them is reprinted.
    if (existing != null) return LabelAssignment.alreadyLabelled(existing);

    final binding = targets[kind];
    if (binding == null) {
      return LabelAssignment.failed(
        '${kLabelTargetLabels[kind]} records cannot carry a label yet',
      );
    }

    final snapshot = binding.snapshot(recordId);
    if (snapshot == null) {
      return const LabelAssignment.failed(
        'That record is gone — nothing to print a label for',
      );
    }

    // Off the counter, never from counting documents. The floor is lifted
    // past anything already in the registry — see the class note.
    final number = await _mint();

    final entry = LabelEntry(
      number: number,
      kind: kind,
      recordId: recordId,
      // The copy. See label_entry.dart for why it is here at all.
      snapshot: Map<String, Object?>.unmodifiable(snapshot),
      printedAt: DateTime.now(),
    );

    // Onto the record first, then into the registry — the same order as the
    // in-memory store. Either failing throws rather than reporting a label
    // that was not filed, because a sticker about to come out of a printer
    // with a number nothing knows about is the one outcome worth stopping
    // for.
    final carries = await binding.attach(recordId, number);
    if (carries is int && carries != number) {
      // Labelled before, with a label this phone had not found. That one
      // stands, and nothing is filed under the new number.
      LabelEntry? old;
      try {
        old = await fetch(carries).timeout(kLabelServerWait);
      } catch (e) {
        if (!isOfflineError(e) && e is! TimeoutException) rethrow;
      }
      return LabelAssignment.alreadyLabelled(
        old ??
            LabelEntry(
              number: carries,
              kind: kind,
              recordId: recordId,
              snapshot: entry.snapshot,
              printedAt: entry.printedAt,
            ),
      );
    }
    // Kept on the phone at once and sent when the server can be reached;
    // the sticker does not wait for it.
    unawaited(
      localWrite(scope.labelRegistry.doc('$number').set(entry.toMap())).then(
        (_) {},
        onError: (Object e) => debugPrint('label $number not filed: $e'),
      ),
    );
    return LabelAssignment.assigned(entry);
  }

  /// A new label number: off the shop's counter when online, or from the
  /// numbers this phone keeps for printing without internet.
  ///
  /// On a slow line the counter's step can take a long time, while a test
  /// print (no number) comes out at once: after [kLabelServerWait] a number
  /// this phone keeps is used instead, so the sticker is not held up. If the
  /// counter's step lands later its number is simply never printed (a gap,
  /// never a duplicate). With no number kept it keeps waiting, as before.
  ///
  /// A number this phone keeps comes first, online too, so the first print
  /// of a record waits on no server (owner, 28 Dec 2026). The counter is
  /// asked only when none is kept ([mintLabelNumber]).
  Future<int> _mint() async {
    final number = await mintLabelNumber(
      kept: _takeReserved,
      counter: () => onlineOrOffline(
        online: () => _counter.next('labels', start: _floor()),
        offline: () async => throw const NeedsInternet(kNeedsInternetLabel),
      ),
    );
    unawaited(_topUpReserve());
    return number;
  }

  String get _reserveKey => 'labelReserve.${scope.shopId}';

  /// Label numbers this phone took from the counter while online and has not
  /// used yet. Nobody else is ever given them.
  Future<List<int>> _reserved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_reserveKey) ?? const <String>[])
          .map(int.tryParse)
          .whereType<int>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _keepReserved(List<int> numbers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_reserveKey, [for (final n in numbers) '$n']);
  }

  /// Takes the lowest kept number, written off the list before it is used so
  /// it can never be given twice. Null when none is kept.
  Future<int?> _takeReserved() => _oneAtATime(() async {
    final kept = [...await _reserved()]..sort();
    if (kept.isEmpty) return null;
    final number = kept.removeAt(0);
    await _keepReserved(kept);
    return number;
  });

  /// The kept numbers are read and written back by one step at a time, or
  /// two labels could be given the same number (B-23).
  Future<void> _reserveTurn = Future.value();

  Future<T> _oneAtATime<T>(Future<T> Function() step) {
    final mine = _reserveTurn.then((_) => step());
    _reserveTurn = mine.then<void>((_) {}, onError: (_) {});
    return mine;
  }

  bool _toppingUp = false;

  /// Keeps [kLabelReserve] numbers on the phone, taken from the counter in
  /// one step while online, for printing labels without internet.
  Future<void> _topUpReserve() async {
    final counter = _counter;
    if (_toppingUp || counter is! FirestoreCounter) return;
    _toppingUp = true;
    try {
      final kept = await _reserved();
      if (kept.length >= kLabelReserve ~/ 2) return;
      final want = kLabelReserve - kept.length;
      final first = await counter.nextBlock('labels', want, start: _floor());
      // Read again: some may have been used while the server answered.
      await _oneAtATime(
        () async => _keepReserved([
          ...await _reserved(),
          for (var i = 0; i < want; i++) first + i,
        ]),
      );
    } catch (_) {
      // Offline or refused: tried again after the next label.
    } finally {
      _toppingUp = false;
    }
  }

  @override
  Future<LabelEntry> markReprinted(int number) async {
    final ref = scope.labelRegistry.doc('$number');
    if (ShopOnline.isOffline) return _markReprintedOffline(ref, number);
    try {
      return await _markReprintedOnline(ref, number);
    } catch (e) {
      // NoSuchLabel online: a label given a moment ago (or without internet)
      // that the server has not got yet. This phone's copy has it.
      if (!isOfflineError(e) && e is! NoSuchLabel) rethrow;
      return _markReprintedOffline(ref, number);
    }
  }

  /// A reprint counted without internet: one added, sent later, so two
  /// phones' reprints both count.
  Future<LabelEntry> _markReprintedOffline(
    DocumentReference<Map<String, dynamic>> ref,
    int number,
  ) async {
    final data = await cachedData(ref);
    if (data == null) throw NoSuchLabel(number);
    final entry = LabelEntry.fromMap(data);
    await localWrite(ref.update({'reprints': FieldValue.increment(1)}));
    return LabelEntry(
      number: entry.number,
      kind: entry.kind,
      recordId: entry.recordId,
      snapshot: entry.snapshot,
      printedAt: entry.printedAt,
      printedBy: entry.printedBy,
      reprints: entry.reprints + 1,
    );
  }

  Future<LabelEntry> _markReprintedOnline(
    DocumentReference<Map<String, dynamic>> ref,
    int number,
  ) {
    return scope.firestore.runTransaction<LabelEntry>((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) throw NoSuchLabel(number);

      final entry = LabelEntry.fromMap(snapshot.data()!);
      // Incremented in the document rather than written from what this device
      // read, so two reprints from two tills both count. The number and the
      // copy are not touched at all: that is the whole rule.
      transaction.update(ref, {'reprints': FieldValue.increment(1)});

      return LabelEntry(
        number: entry.number,
        kind: entry.kind,
        recordId: entry.recordId,
        snapshot: entry.snapshot,
        printedAt: entry.printedAt,
        printedBy: entry.printedBy,
        reprints: entry.reprints + 1,
      );
    });
  }

  @override
  Map<String, Object?>? liveRecordFor(LabelEntry entry) {
    final kind = entry.kind;
    if (kind == null) return null;
    return targets[kind]?.snapshot(entry.recordId);
  }

  @override
  LabelView? resolve(int number) {
    final entry = byNumber(number);
    if (entry == null) return null;
    return resolveLabel(entry, liveRecordFor(entry));
  }

  /// The lowest number [assign] may hand out next.
  ///
  /// Above every number already in the registry, and never below
  /// [kFirstLabelNumber]. A registry imported from the shop's old book has a
  /// floor well above 26001, and a counter that did not know about it would
  /// hand out a number already stuck to a phone.
  int _floor() {
    var highest = kFirstLabelNumber - 1;
    for (final entry in _entries) {
      if (entry.number > highest) highest = entry.number;
    }
    final next = highest + 1;
    return next < kFirstLabelNumber ? kFirstLabelNumber : next;
  }

  void _onlineAgain() {
    if (!ShopOnline.isOffline) unawaited(_topUpReserve());
  }

  @override
  void dispose() {
    ShopOnline.offline.removeListener(_onlineAgain);
    _subscription?.cancel();
    super.dispose();
  }
}
