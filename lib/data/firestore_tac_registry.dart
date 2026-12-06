import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/devices/tac_registry.dart';

/// THE DEVICE TABLE, READ FROM FIRESTORE
///
/// `tacs/{8-digit TAC}` holds one document per model (loaded once by the app's
/// owner, see docs/TAC_IMPORT_PROMPT.md). A scan asks for that one document by
/// its ID: one read the first time, none after that on this phone — an answer
/// is kept for the session, and Firestore's own cache keeps a document it has
/// seen.
///
/// Anything that goes wrong (no signal, no permission, a document in a shape
/// we do not know) is "could not check", not an error shown to a person: the
/// form is filled in by hand either way. [lookup] answers at once from what is
/// already known (the ten built-in models and anything asked this session);
/// [find] is the one that may go to Firestore.
class FirestoreTacRegistry implements TacRegistry {
  FirestoreTacRegistry({
    FirebaseFirestore? firestore,
    Future<Map<String, Object?>?> Function(String tac)? fetch,
    TacRegistry? fallback,
  }) : _fetch =
           fetch ?? _firestoreFetch(firestore ?? FirebaseFirestore.instance),
       _fallback = fallback ?? SeedTacRegistry();

  final Future<Map<String, Object?>?> Function(String tac) _fetch;
  final TacRegistry _fallback;

  /// Answers this session. A null value is a TAC the table does not have,
  /// remembered so a second scan of the same model costs nothing.
  final Map<String, TacEntry?> _seen = {};

  /// How many times the table was asked (the phone's saved copy first, then
  /// the server). For tests.
  int reads = 0;

  /// The phone's saved copy first, the server only when the phone has none.
  /// The table hardly ever changes, so a model read once is free from then on,
  /// even after the app is closed and opened again.
  static Future<Map<String, Object?>?> Function(String) _firestoreFetch(
    FirebaseFirestore db,
  ) => (tac) {
    final doc = db.collection('tacs').doc(tac);
    return savedCopyThenServer(
      fromPhone: () async {
        final snap = await doc.get(const GetOptions(source: Source.cache));
        return snap.exists ? snap.data() : null;
      },
      fromServer: () async => (await doc.get()).data(),
    );
  };

  @override
  TacEntry? lookup(String? tacOrImei) {
    final key = tacKey(tacOrImei);
    if (key == null) return null;
    return _seen[key] ?? _fallback.lookup(key);
  }

  @override
  Future<TacAnswer> find(String? tacOrImei) async {
    final key = tacKey(tacOrImei);
    if (key == null) return const TacAnswer(null);
    if (_seen.containsKey(key)) {
      final hit = _seen[key];
      return TacAnswer(hit ?? _fallback.lookup(key));
    }
    try {
      reads++;
      final entry = tacEntryFromMap(key, await _fetch(key));
      _seen[key] = entry;
      return TacAnswer(entry ?? _fallback.lookup(key));
    } catch (_) {
      // Not remembered: the next scan tries again.
      final local = _fallback.lookup(key);
      return TacAnswer(local, checked: local != null);
    }
  }
}

/// Answer from [fromPhone] when it has the model; otherwise (nothing saved, or
/// the phone cannot say) ask [fromServer]. A model the server says is missing
/// is returned as null like any other.
Future<Map<String, Object?>?> savedCopyThenServer({
  required Future<Map<String, Object?>?> Function() fromPhone,
  required Future<Map<String, Object?>?> Function() fromServer,
}) async {
  try {
    final saved = await fromPhone();
    if (saved != null) return saved;
  } catch (_) {
    // Not saved on this phone yet: the server is asked below.
  }
  return fromServer();
}
