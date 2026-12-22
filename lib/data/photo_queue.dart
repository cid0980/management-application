/// PHOTOS TAKEN WITHOUT INTERNET
///
/// A photo needs the server three times before it is in the shop's storage:
/// its number from the month's counter (a transaction), the shop's monthly
/// limit, and the upload itself. With the shop's connection down none of
/// them can happen, and a form that waits for its photos could not be saved.
///
/// So a photo that cannot go up straight away is kept on this phone and the
/// form carries on:
///
/// - The shrunk JPEG and a note about it go in the app's own folder
///   (`photo_queue/<id>.jpg` and `<id>.json`), which the phone does not clear
///   the way it clears a cache. They outlast the app being closed.
/// - The record gets a waiting address, `fs://shops/<shop>/pending/<id>.jpg`.
///   It looks like any other shop photo to the pages, and this phone shows
///   it from the kept file (see [PhotoBytes]).
/// - [PhotoQueue] sends the kept photos one after another once the phone is
///   back online, then files where each one went in
///   `shops/<shop>/photoMoves/<id>`. Any phone that meets the waiting address
///   looks there and shows the uploaded photo. The record itself is not
///   rewritten: nothing that was saved is changed behind anybody's back.
///
/// Until it is sent, another phone cannot show the photo (it is only on the
/// phone that took it); its tile says so.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The folder in a waiting address.
const kPendingFolder = 'pending';

/// A waiting address for photo [id] of [shopId].
String pendingPhotoRef(String shopId, String id) =>
    'fs://shops/$shopId/$kPendingFolder/$id.jpg';

/// Whether [ref] is a photo still waiting on the phone that took it.
bool isPendingPhoto(String ref) => pendingPhotoId(ref) != null;

final _pendingRef = RegExp(
  r'^fs://shops/([^/]+)/' + kPendingFolder + r'/([A-Za-z0-9_-]+)\.jpg$',
);

/// The photo's id in a waiting address; null for any other address.
String? pendingPhotoId(String ref) => _pendingRef.firstMatch(ref)?.group(2);

/// The shop in a waiting address; null for any other address.
String? pendingPhotoShop(String ref) => _pendingRef.firstMatch(ref)?.group(1);

/// A new photo id: the time, then random letters, so two phones never make
/// the same one and the queue sends the oldest first.
String newPendingPhotoId({DateTime? now, Random? random}) {
  final r = random ?? Random.secure();
  final at = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
  const letters = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final tail = List.generate(10, (_) => letters[r.nextInt(letters.length)]);
  return '${at}_${tail.join()}';
}

/// What is kept about a waiting photo besides the picture: what the upload
/// will carry as its details.
@immutable
class PendingPhoto {
  const PendingPhoto({
    required this.id,
    required this.shopId,
    required this.takenAt,
    this.takenBy = '',
    this.camera = true,
    this.originalBytes = 0,
    this.tries = 0,
    this.lastError = '',
    this.uploadedTo = '',
  });

  final String id;
  final String shopId;
  final DateTime takenAt;
  final String takenBy;
  final bool camera;
  final int originalBytes;

  /// How many times sending it has failed.
  final int tries;

  /// Why the last try failed, in plain words, for the sync line.
  final String lastError;

  /// Where it went, once it is uploaded but before that is filed. Empty
  /// until then. Kept so a second try files it and does not upload again.
  final String uploadedTo;

  String get ref => pendingPhotoRef(shopId, id);

  PendingPhoto failed(String why, {String? uploadedTo}) => PendingPhoto(
    id: id,
    shopId: shopId,
    takenAt: takenAt,
    takenBy: takenBy,
    camera: camera,
    originalBytes: originalBytes,
    tries: tries + 1,
    lastError: why,
    uploadedTo: uploadedTo ?? this.uploadedTo,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'shopId': shopId,
    'takenAt': takenAt.toUtc().toIso8601String(),
    'takenBy': takenBy,
    'camera': camera,
    'originalBytes': originalBytes,
    'tries': tries,
    'lastError': lastError,
    'uploadedTo': uploadedTo,
  };

  /// Null when the note is not one this app wrote.
  static PendingPhoto? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final shop = raw['shopId'];
    if (id is! String || id.isEmpty || shop is! String || shop.isEmpty) {
      return null;
    }
    return PendingPhoto(
      id: id,
      shopId: shop,
      takenAt:
          DateTime.tryParse('${raw['takenAt']}')?.toLocal() ?? DateTime.now(),
      takenBy: raw['takenBy'] is String ? raw['takenBy'] as String : '',
      camera: raw['camera'] != false,
      originalBytes: raw['originalBytes'] is num
          ? (raw['originalBytes'] as num).toInt()
          : 0,
      tries: raw['tries'] is num ? (raw['tries'] as num).toInt() : 0,
      lastError: raw['lastError'] is String ? raw['lastError'] as String : '',
      uploadedTo: raw['uploadedTo'] is String
          ? raw['uploadedTo'] as String
          : '',
    );
  }
}

/// Sends one waiting photo and returns its uploaded `fs://` address. Throws
/// when it could not go (still offline, limit reached, …).
typedef PendingPhotoSender =
    Future<String> Function(PendingPhoto photo, Uint8List bytes);

/// Files where a waiting photo went, for every phone to find.
typedef PhotoMoveFiler = Future<void> Function(PendingPhoto photo, String to);

/// The phone's kept photos, and the sending of them.
///
/// One for the app. [attach] gives it the shop's sender once the shop is
/// known; [nudge] asks it to try now (the connection came back, a photo was
/// just added). It sends one photo at a time, oldest first.
class PhotoQueue extends ChangeNotifier {
  PhotoQueue._();
  static final instance = PhotoQueue._();

  /// The folder, set in tests.
  @visibleForTesting
  Directory? folderForTest;

  String? _shopId;
  PendingPhotoSender? _send;
  PhotoMoveFiler? _file;
  bool Function() _offline = () => false;
  Timer? _timer;
  bool _running = false;

  /// The photos still on this phone, oldest first, as last read.
  List<PendingPhoto> get waiting => List.unmodifiable(_waiting);
  List<PendingPhoto> _waiting = const [];

  /// Starts sending this shop's kept photos with [send], and filing where
  /// each went with [file]. [offline] says when not to bother trying.
  ///
  /// [sendNow] false leaves the first try to [nudge] (tests).
  void attach({
    required String shopId,
    required PendingPhotoSender send,
    required PhotoMoveFiler file,
    bool Function()? offline,
    bool sendNow = true,
  }) {
    _shopId = shopId;
    _send = send;
    _file = file;
    _offline = offline ?? () => false;
    _timer?.cancel();
    if (!sendNow) return;
    // Tried again every minute as well, in case a change of connection is
    // not noticed.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => nudge());
    unawaited(_reload().then((_) => nudge()));
  }

  /// Stops sending (the shop is closed or changed). Kept photos stay.
  void detach() {
    _timer?.cancel();
    _timer = null;
    _shopId = null;
    _send = null;
    _file = null;
  }

  Future<Directory?> _folder() async {
    final forced = folderForTest;
    if (forced != null) return forced;
    if (kIsWeb) return null;
    try {
      final base = await getApplicationSupportDirectory();
      return Directory('${base.path}/photo_queue');
    } catch (_) {
      return null;
    }
  }

  /// Keeps a shrunk photo on the phone and returns its waiting address.
  /// Throws when the phone has nowhere to keep it.
  Future<String> keep(Uint8List bytes, PendingPhoto photo) async {
    final dir = await _folder();
    if (dir == null) {
      throw StateError('This phone cannot keep the photo to send later.');
    }
    await dir.create(recursive: true);
    // The picture first, then the note: a note is only ever written for a
    // picture that is there.
    await File('${dir.path}/${photo.id}.jpg').writeAsBytes(bytes, flush: true);
    await _writeNote(dir, photo);
    await _reload();
    return photo.ref;
  }

  /// The kept picture for a waiting address on this phone, or null.
  Future<Uint8List?> keptBytes(String ref) async {
    final id = pendingPhotoId(ref);
    if (id == null) return null;
    final dir = await _folder();
    if (dir == null) return null;
    final f = File('${dir.path}/$id.jpg');
    try {
      return await f.exists() ? await f.readAsBytes() : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeNote(Directory dir, PendingPhoto photo) =>
      File('${dir.path}/${photo.id}.json')
          .writeAsString(jsonEncode(photo.toMap()), flush: true);

  Future<void> _reload() async {
    final dir = await _folder();
    final found = <PendingPhoto>[];
    if (dir != null && await dir.exists()) {
      await for (final entity in dir.list()) {
        if (entity is! File || !entity.path.endsWith('.json')) continue;
        try {
          final photo = PendingPhoto.fromMap(
            jsonDecode(await entity.readAsString()),
          );
          if (photo != null) found.add(photo);
        } catch (_) {
          // A note cut short (the phone died while writing it): left for a
          // later read rather than thrown away with its picture.
        }
      }
    }
    found.sort((a, b) => a.id.compareTo(b.id));
    _waiting = found;
    notifyListeners();
  }

  /// Tries to send this shop's kept photos now.
  Future<void> nudge() async {
    if (_running) return;
    final shop = _shopId;
    final send = _send;
    final file = _file;
    if (shop == null || send == null || file == null || _offline()) return;
    _running = true;
    try {
      final dir = await _folder();
      if (dir == null) return;
      // The ones that failed least first, then the oldest: a photo that can
      // never go does not hold up the ones behind it (B-22).
      final round = List.of(_waiting)
        ..sort(
          (a, b) => a.tries != b.tries
              ? a.tries.compareTo(b.tries)
              : a.id.compareTo(b.id),
        );
      for (final photo in round) {
        if (photo.shopId != shop || _shopId != shop) continue;
        final picture = File('${dir.path}/${photo.id}.jpg');
        if (!await picture.exists()) {
          // Nothing left to send: the note goes too.
          await _remove(dir, photo.id);
          continue;
        }
        final Uint8List bytes;
        try {
          bytes = await picture.readAsBytes();
        } catch (e) {
          // This picture only; the others can still go.
          await _writeNote(dir, photo.failed(_plain(e)));
          continue;
        }
        var to = photo.uploadedTo;
        if (to.isEmpty) {
          try {
            to = await send(photo, bytes);
          } catch (e) {
            await _writeNote(dir, photo.failed(_plain(e)));
            // Still offline, most likely: the rest would fail the same way.
            break;
          }
        }
        try {
          await file(photo, to);
        } catch (e) {
          // Uploaded, but where it went could not be filed yet. Kept, with
          // the address, so the next try only files it.
          debugPrint('Photo ${photo.id} sent to $to, move not filed: $e');
          await _writeNote(dir, photo.failed(_plain(e), uploadedTo: to));
          break;
        }
        await _remove(dir, photo.id);
      }
    } finally {
      _running = false;
      await _reload();
    }
  }

  Future<void> _remove(Directory dir, String id) async {
    for (final ext in ['json', 'jpg']) {
      final f = File('${dir.path}/$id.$ext');
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {
        // Left behind; harmless, and tried again next time.
      }
    }
  }

  static String _plain(Object e) {
    final text = '$e';
    return text.length > 200 ? text.substring(0, 200) : text;
  }
}
