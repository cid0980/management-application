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
/// form is filled in by hand either way. The ten built-in models still answer
/// instantly, before any read.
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

  /// How many reads went to the server. For tests and the diagnostic card.
  int reads = 0;

  static Future<Map<String, Object?>?> Function(String) _firestoreFetch(
    FirebaseFirestore db,
  ) => (tac) async {
    final snap = await db.collection('tacs').doc(tac).get();
    return snap.data();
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
