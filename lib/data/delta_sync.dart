/// THE PHONE'S OWN COPY, AND ONLY WHAT CHANGED
///
/// A listener that reconnects after 30 minutes is charged as a new query: a
/// collection of 2,000 records is 2,000 reads every time the app is opened,
/// on every phone. For a collection whose records are never removed (only
/// marked deleted) and whose every write stamps `updatedAt`, one full
/// download is followed by the phone's own copy (free) and a listener for
/// what changed since. Everything is downloaded again every
/// [kFullDownloadEvery], so a phone that missed something catches up.
///
/// The customers store does the same in its own code (written first).
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/common/dates.dart';

/// How long a phone's copy is trusted before a full download.
const kFullDownloadEvery = Duration(days: 7);

/// Where a phone's copy is caught up from: the newest change it holds (or
/// when it last downloaded them all), less a day, so a change written by a
/// phone whose clock is a little behind is not missed.
DateTime catchUpFrom(Iterable<DateTime?> held, DateTime downloadedAt) {
  var newest = downloadedAt;
  for (final at in held) {
    if (at != null && at.isAfter(newest)) newest = at;
  }
  return newest.subtract(const Duration(days: 1));
}

/// Whether a full download made at [downloadedAt] is still recent enough to
/// trust the phone's copy at [now].
bool copyIsFresh(DateTime? downloadedAt, DateTime now) =>
    downloadedAt != null &&
    !downloadedAt.isAfter(now) &&
    now.difference(downloadedAt) < kFullDownloadEvery;

/// Opens [col] the cheap way. [onDocs] is given every record the phone
/// holds, each time anything changes; [onError] a failure. The returned
/// subscription is the one to cancel.
Future<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
listenWithCatchUp({
  required CollectionReference<Map<String, dynamic>> col,
  required String downloadedKey,
  required void Function(Iterable<QueryDocumentSnapshot<Map<String, dynamic>>>)
  onDocs,
  required void Function(Object error) onError,
}) async {
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {
    prefs = null;
  }
  final downloaded = DateTime.tryParse(prefs?.getString(downloadedKey) ?? '');
  if (copyIsFresh(downloaded, DateTime.now())) {
    try {
      final cached = await col.get(const GetOptions(source: Source.cache));
      if (cached.docs.isNotEmpty) {
        final byId = {for (final d in cached.docs) d.id: d};
        onDocs(byId.values);
        final since = catchUpFrom(
          byId.values.map((d) => normalizeDate(d.data()['updatedAt'])),
          downloaded!,
        );
        return col
            .where('updatedAt', isGreaterThan: since.toIso8601String())
            .snapshots()
            .listen((snap) {
              for (final d in snap.docs) {
                byId[d.id] = d;
              }
              onDocs(byId.values);
            }, onError: onError);
      }
    } catch (_) {
      // No copy on the phone: the full download below.
    }
  }
  return col.snapshots().listen((snap) {
    onDocs(snap.docs);
    // Only a copy from the server counts as a full download.
    if (!snap.metadata.isFromCache) {
      prefs?.setString(downloadedKey, DateTime.now().toIso8601String());
    }
  }, onError: onError);
}
