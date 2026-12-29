import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'offline_write.dart';
import 'photo_slots.dart';
import 'photo_queue.dart';
import 'photo_uploader.dart';

/// PHOTOS IN THE SHOP'S OWN PRIVATE STORAGE (Firebase Storage)
///
/// Why not public links: a bought phone carries photos of the seller's ID
/// card. In Firebase Storage a photo is under its shop
/// (`shops/<shop>/photos/<month>/<n>.jpg`) and storage.rules lets only that
/// shop's signed-in people put or read one — no link opens it for anybody
/// else.
///
/// **What it may cost is capped by the rules, not by this app** (a changed
/// copy of the app could skip any check made here):
/// - one photo is at most [kMaxPhotoBytes] and must be a JPEG (the app aims
///   for [kTargetPhotoBytes]);
/// - each shop has a counter per month (`shops/<shop>/usage/<yyyymm>`) that
///   only ever goes up by one, to at most the shop's limit
///   (`limits/<shop>.photosPerMonth`, set by the app's owner in the console;
///   [kDefaultPhotosPerMonth] when not set);
/// - a photo's number must be one the counter has reached, in the current
///   month, and a photo can never be replaced. So a shop can never store
///   more than limit × [kMaxPhotoBytes] in a month.
///
/// A record keeps `fs://<path>`; [PhotoBytes] loads it with the person's
/// sign-in and keeps a copy on the phone, so a photo is downloaded once.

/// The most one photo may weigh — what storage.rules allows.
const kMaxPhotoBytes = 300 * 1024;

/// What the app shrinks a photo towards, so a shop's storage grows by a
/// predictable amount per photo. [kMaxPhotoBytes] is only the hard stop.
const kTargetPhotoBytes = 120 * 1024;

/// Photos a shop may add in a month unless the app's owner sets more.
const kDefaultPhotosPerMonth = 500;

/// Said when a shop has used its month's photos.
const kErrPhotoLimit =
    "This shop has used this month's photos. Ask the app's owner to raise the limit.";

/// How long a photo taken at the counter may take to go up before it is
/// kept on the phone and sent later instead.
const kDirectUploadWait = Duration(seconds: 30);

/// How long a kept photo may take to go up before the queue tries later.
const kKeptUploadWait = Duration(seconds: 90);

/// Where a kept photo's uploaded address is filed (photo_queue.dart).
String photoMovePath(String shopId, String id) =>
    'shops/$shopId/photoMoves/$id';

/// Said in a photo's place on a phone that cannot show it yet.
const kPhotoStillOnOtherPhone =
    'This photo is still on the phone that took it. '
    'It shows here once that phone is online.';

/// The month a photo is counted in, as storage.rules works it out: UTC,
/// `yyyymm`.
String photoMonthKey(DateTime now) {
  final u = now.toUtc();
  return '${u.year}${u.month.toString().padLeft(2, '0')}';
}

/// The number the next photo takes, or null when [current] has reached
/// [limit].
int? nextPhotoSlot(int current, int limit) =>
    current < 0 ? 1 : (current >= limit ? null : current + 1);

/// A photo address a record can show: one in the shop's storage.
bool isShopPhoto(String value) => value.startsWith('fs://');

/// Whether [bytes] start the way every JPEG does (FF D8 FF).
bool looksLikeJpeg(Uint8List bytes) =>
    bytes.length >= 3 &&
    bytes[0] == 0xFF &&
    bytes[1] == 0xD8 &&
    bytes[2] == 0xFF;

/// A photo shrunk towards [targetBytes]: lower quality, then smaller, a few
/// times, keeping the first that reaches the target. When none does, the
/// smallest try is used if it is within [maxBytes]; null if not even that.
///
/// [jpegOnly]: a photo that is not a JPEG (a PNG screenshot or a HEIC
/// picked from the gallery) is always made again through [compress], which
/// writes a JPEG, even when it is already small, because the shop's storage
/// takes JPEGs only.
Future<Uint8List?> shrinkToFit(
  Uint8List bytes, {
  int targetBytes = kTargetPhotoBytes,
  int maxBytes = kMaxPhotoBytes,
  bool jpegOnly = false,
  required Future<Uint8List> Function(Uint8List, int quality, int width)
  compress,
}) async {
  final keepAsIs = !jpegOnly || looksLikeJpeg(bytes);
  if (keepAsIs && bytes.length <= targetBytes) return bytes;
  Uint8List? smallest = keepAsIs ? bytes : null;
  for (final (quality, width) in const [
    (70, 1024),
    (60, 1024),
    (55, 900),
    (50, 800),
    (45, 720),
  ]) {
    final out = await compress(bytes, quality, width);
    if (out.length <= targetBytes) return out;
    if (smallest == null || out.length < smallest.length) smallest = out;
  }
  return smallest != null && smallest.length <= maxBytes ? smallest : null;
}

/// What a photo carries besides the picture (Storage custom metadata), for
/// the details on the full-screen view.
const kPhotoTakenAt = 'takenAt';
const kPhotoTakenBy = 'takenBy';
const kPhotoSource = 'source';
const kPhotoOriginalBytes = 'originalBytes';

/// Waits for a photo's number ([slot]), then [send]s it under that number,
/// giving up after [wait] in all. On giving up, [stop] stops an upload that
/// has started.
///
/// - A send that fails gives its number back ([giveBack]): nothing was
///   stored under it, so the next photo may use it. Not after a time-out:
///   that upload may still finish.
/// - A number that arrives after the time-out is given back and nothing is
///   sent: the photo is kept on the phone to send later by then, and
///   sending it now as well put it up twice (R-130).
@visibleForTesting
Future<String> sendUnderSlot({
  required Future<int> slot,
  required Duration wait,
  required Future<String> Function(int number) send,
  required void Function(int number) giveBack,
  required Future<void> Function() stop,
}) async {
  var timedOut = false;
  Future<String> go() async {
    final number = await slot;
    if (timedOut) {
      giveBack(number);
      throw TimeoutException('The photo had its number too late', wait);
    }
    try {
      return await send(number);
    } catch (_) {
      if (!timedOut) giveBack(number);
      rethrow;
    }
  }

  try {
    return await go().timeout(
      wait,
      onTimeout: () {
        // Set here, at the moment of giving up, so a number that arrives
        // just after it already sees it.
        timedOut = true;
        throw TimeoutException('The photo took too long to send', wait);
      },
    );
  } on TimeoutException {
    timedOut = true;
    // Stopped, so it cannot finish later as well as being kept.
    try {
      await stop();
    } catch (_) {
      // Already finished or failed: nothing to stop.
    }
    rethrow;
  }
}

class FirebasePhotoUploader implements PhotoUploader {
  FirebasePhotoUploader({
    required this.shopId,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final String shopId;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  /// A number taken from the counter whose upload then failed. The counter
  /// never goes down, so the next photo this month uses it rather than
  /// spending another, one photo at a time (photo_slots.dart).
  final _slots = PhotoSlotKeeper();

  /// The shop's monthly photo limit, read once a session rather than before
  /// every photo (one read and one wait less each time). Read again before
  /// saying "limit reached", in case it has been raised since.
  int? _limit;

  @override
  bool get isConfigured => shopId.isNotEmpty;

  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 75,
    );
    if (file == null) return null;
    return _send(file, camera: camera, onProgress: onProgress);
  }

  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async {
    if (limit < 1) return 0;
    final picked = await ImagePicker().pickMultiImage(
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 75,
      limit: limit,
    );
    // Some older phones' galleries ignore the limit: the first ones count.
    final files = picked.take(limit).toList();
    for (final (i, file) in files.indexed) {
      onCount?.call(i + 1, files.length);
      final url = await _send(file, camera: false, onProgress: onProgress);
      await onEach(url);
    }
    return files.length;
  }

  @override
  bool get shootsInARow => true;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) =>
      _send(file, camera: true, onProgress: onProgress);

  /// Shrinks one chosen photo and puts it in the shop's storage, or, when
  /// that cannot happen now (no internet, a connection too slow to finish),
  /// keeps it on the phone to send later and returns its waiting address
  /// (photo_queue.dart). Either way the form can be saved straight away.
  Future<String> _send(
    XFile file, {
    required bool camera,
    PhotoProgress? onProgress,
  }) async {
    onProgress?.call(PhotoStage.shrinking, null);
    final now = DateTime.now();
    final month = photoMonthKey(now);
    // Known to be offline: no number is asked for, the photo is kept.
    // Otherwise the photo's number is asked of the server while the photo
    // is made smaller: two waits at the same time, not one after the other.
    final slotFuture = ShopOnline.isOffline ? null : _slotFor(month);
    // Its error is read below; not "unhandled" if the photo fails first.
    slotFuture?.ignore();
    final picked = await file.readAsBytes();
    // Camera and gallery photos alike: shrunk, and always a JPEG.
    final bytes = await shrinkToFit(
      picked,
      jpegOnly: true,
      compress: (b, q, w) => FlutterImageCompress.compressWithList(
        b,
        quality: q,
        minWidth: w,
        minHeight: w,
      ),
    );
    if (bytes == null) {
      throw const PhotoUploadError('The photo is too big. Try again.');
    }
    final photo = PendingPhoto(
      id: newPendingPhotoId(now: now),
      shopId: shopId,
      takenAt: now,
      takenBy: _takenBy(),
      camera: camera,
      originalBytes: picked.length,
    );
    if (slotFuture != null) {
      try {
        return await _put(
          bytes,
          photo,
          month: month,
          slot: slotFuture,
          wait: kDirectUploadWait,
          onProgress: onProgress,
        );
      } catch (e) {
        if (!_keepForLater(e)) rethrow;
        debugPrint('Photo kept to send later: $e');
      }
    }
    onProgress?.call(PhotoStage.saving, null);
    final ref = await PhotoQueue.instance.keep(bytes, photo);
    PhotoBytes.instance.remember(ref, bytes);
    return ref;
  }

  /// Who took a photo, for its details.
  String _takenBy() {
    final user = _auth.currentUser;
    return (user?.displayName ?? '').isNotEmpty
        ? user!.displayName!
        : user?.email ?? '';
  }

  /// Whether a failed upload is one to keep and send later. A photo over
  /// the month's limit, or one the shop may not add, is said now instead.
  static bool _keepForLater(Object e) {
    if (e is PhotoUploadError) return false;
    if (e is FirebaseException) {
      return !const {'permission-denied', 'unauthenticated', 'unauthorized'}
          .contains(e.code);
    }
    return true;
  }

  /// This month's next number, or the one a failed photo left unused.
  Future<int> _slotFor(String month) {
    final kept = _slots.take(month);
    return kept != null ? Future.value(kept) : _reserveSlot(month);
  }

  /// Puts [bytes] in the shop's storage under [slot] of [month] and returns
  /// its address. Given up, and the upload stopped, after [wait].
  Future<String> _put(
    Uint8List bytes,
    PendingPhoto photo, {
    required String month,
    required Future<int> slot,
    required Duration wait,
    PhotoProgress? onProgress,
  }) async {
    UploadTask? task;
    StreamSubscription<TaskSnapshot>? progress;
    Future<String> send(int number) async {
      onProgress?.call(PhotoStage.uploading, null);
      final path = 'shops/$shopId/photos/$month/$number.jpg';
      final upload = task = _storage
          .ref(path)
          .putData(
            bytes,
            SettableMetadata(
              contentType: 'image/jpeg',
              customMetadata: {
                kPhotoTakenAt: photo.takenAt.toUtc().toIso8601String(),
                kPhotoTakenBy: photo.takenBy,
                kPhotoSource: photo.camera ? 'camera' : 'gallery',
                kPhotoOriginalBytes: '${photo.originalBytes}',
              },
            ),
          );
      progress = upload.snapshotEvents.listen((s) {
        if (s.totalBytes > 0) {
          onProgress?.call(
            PhotoStage.uploading,
            s.bytesTransferred / s.totalBytes,
          );
        }
      }, onError: (Object _) {});
      await upload;
      PhotoBytes.instance.remember('fs://$path', bytes);
      return 'fs://$path';
    }

    try {
      return await sendUnderSlot(
        slot: slot,
        wait: wait,
        send: send,
        giveBack: (number) => _slots.giveBack(month, number),
        stop: () async {
          await task?.cancel();
        },
      );
    } finally {
      await progress?.cancel();
    }
  }

  /// Sends a photo kept while offline (photo_queue.dart) and returns where
  /// it went. Counted in the month it is sent, as storage.rules wants; it
  /// keeps the time it was taken.
  Future<String> sendKept(PendingPhoto photo, Uint8List bytes) async {
    final month = photoMonthKey(DateTime.now());
    final to = await _put(
      bytes,
      photo,
      month: month,
      slot: _slotFor(month),
      wait: kKeptUploadWait,
    );
    // Shown at once from both addresses, on this phone.
    PhotoBytes.instance.remember(photo.ref, bytes);
    return to;
  }

  /// Files where a kept photo went, so every phone that meets its waiting
  /// address shows the uploaded one.
  ///
  /// Waits for the server to have it: the queue then lets go of the kept
  /// picture, and with it the only way to find the photo (B-22). Too slow is
  /// a failure; the next try writes the same note again.
  Future<void> fileMove(PendingPhoto photo, String to) => _db
      .doc(photoMovePath(shopId, photo.id))
      .set({'to': to, 'at': DateTime.now().toUtc().toIso8601String()})
      .timeout(const Duration(seconds: 20));

  /// Starts sending this shop's kept photos, now and whenever the phone is
  /// back online.
  void startQueue() {
    PhotoQueue.instance.attach(
      shopId: shopId,
      send: sendKept,
      file: fileMove,
      offline: () => ShopOnline.isOffline,
    );
  }

  /// The next number in this month's counter, taken in one step so two
  /// phones never get the same one. Refused (by the rules too) past the
  /// shop's limit.
  Future<int> _reserveSlot(String month, {bool fresh = false}) async {
    if (fresh || _limit == null) {
      final limitDoc = await _db.doc('limits/$shopId').get();
      _limit =
          (limitDoc.data()?['photosPerMonth'] as num?)?.toInt() ??
          kDefaultPhotosPerMonth;
    }
    final limit = _limit!;
    final counter = _db.doc('shops/$shopId/usage/$month');
    try {
      return await _db.runTransaction((tx) async {
        final snap = await tx.get(counter);
        final current = (snap.data()?['photos'] as num?)?.toInt() ?? 0;
        final next = nextPhotoSlot(current, limit);
        if (next == null) throw const PhotoUploadError(kErrPhotoLimit);
        tx.set(counter, {'photos': next});
        return next;
      });
    } on PhotoUploadError {
      // The limit kept from earlier may be out of date: asked once more.
      if (!fresh) return _reserveSlot(month, fresh: true);
      rethrow;
    }
  }
}

/// What the full-screen view says about a photo. Anything not known — an
/// older photo uploaded before these were kept, or no internet for the
/// stored details — is null and not shown.
class PhotoDetails {
  const PhotoDetails({
    required this.bytes,
    this.width,
    this.height,
    this.takenAt,
    this.takenBy = '',
    this.source = '',
    this.originalBytes,
  });

  final int bytes;
  final int? width;
  final int? height;
  final DateTime? takenAt;
  final String takenBy;

  /// `camera` or `gallery`.
  final String source;

  /// How big the picture was before the app shrank it.
  final int? originalBytes;

  /// Read from the picture itself and from what Storage keeps with it.
  static Future<PhotoDetails> of(String ref, Uint8List picture) async {
    int? width, height;
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(picture);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      width = descriptor.width;
      height = descriptor.height;
      descriptor.dispose();
      buffer.dispose();
    } catch (_) {
      // Not a picture the phone can read; the size is still known.
    }
    FullMetadata? meta;
    final stored = await PhotoBytes.uploadedAddressOf(ref);
    if (stored != null && stored.startsWith('fs://')) {
      try {
        meta = await FirebaseStorage.instance
            .ref(stored.substring('fs://'.length))
            .getMetadata();
      } catch (_) {
        meta = null;
      }
    }
    final custom = meta?.customMetadata ?? const <String, String>{};
    return PhotoDetails(
      bytes: picture.length,
      width: width,
      height: height,
      takenAt:
          DateTime.tryParse(custom[kPhotoTakenAt] ?? '')?.toLocal() ??
          meta?.timeCreated?.toLocal(),
      takenBy: custom[kPhotoTakenBy] ?? '',
      source: custom[kPhotoSource] ?? '',
      originalBytes: int.tryParse(custom[kPhotoOriginalBytes] ?? ''),
    );
  }
}

/// `58 KB`, `2.1 MB` — a file size as the counter would say it.
String photoSizeText(int bytes) => bytes >= 1024 * 1024
    ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
    : '${(bytes / 1024).ceil()} KB';

/// Loads `fs://` photos with the person's sign-in, and keeps them: in
/// memory for this run and in the phone's cache folder after, so a photo is
/// downloaded once, not every time a page opens.
class PhotoBytes {
  PhotoBytes._();
  static final instance = PhotoBytes._();

  final _memory = <String, Uint8List>{};
  final _loading = <String, Future<Uint8List?>>{};

  void remember(String ref, Uint8List bytes) {
    _memory[ref] = bytes;
    _writeDisk(ref, bytes);
  }

  Uint8List? cached(String ref) => _memory[ref];

  Future<Uint8List?> load(String ref) {
    final hit = _memory[ref];
    if (hit != null) return Future.value(hit);
    return _loading.putIfAbsent(ref, () async {
      try {
        final disk = await _readDisk(ref);
        if (disk != null) return _memory[ref] = disk;
        if (isPendingPhoto(ref)) return await _loadPending(ref);
        final data = await FirebaseStorage.instance
            .ref(ref.substring('fs://'.length))
            .getData(kMaxPhotoBytes + 1024);
        if (data == null) return null;
        remember(ref, data);
        return data;
      } finally {
        // A failed load can be tried again from the page.
        _loading.remove(ref);
      }
    });
  }

  /// A photo kept while offline: from this phone's own copy if it took it,
  /// else from where it was uploaded once that is filed (photo_queue.dart).
  Future<Uint8List?> _loadPending(String ref) async {
    final kept = await PhotoQueue.instance.keptBytes(ref);
    if (kept != null) {
      _memory[ref] = kept;
      return kept;
    }
    final to = await uploadedAddressOf(ref);
    if (to == null) throw const PhotoUploadError(kPhotoStillOnOtherPhone);
    final data = await load(to);
    if (data != null) remember(ref, data);
    return data;
  }

  /// Where a photo kept while offline was uploaded, or null while it is
  /// still waiting on the phone that took it. Any other address as it is.
  static Future<String?> uploadedAddressOf(String ref) async {
    final id = pendingPhotoId(ref);
    final shop = pendingPhotoShop(ref);
    if (id == null || shop == null) return ref;
    try {
      final move = await FirebaseFirestore.instance
          .doc(photoMovePath(shop, id))
          .get();
      final to = move.data()?['to'];
      return to is String && isShopPhoto(to) && !isPendingPhoto(to)
          ? to
          : null;
    } catch (_) {
      return null;
    }
  }

  static String _fileName(String ref) =>
      ref.substring('fs://'.length).replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

  Future<File?> _file(String ref) async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationCacheDirectory();
      return File('${dir.path}/shop_photos/${_fileName(ref)}');
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _readDisk(String ref) async {
    final f = await _file(ref);
    if (f == null || !await f.exists()) return null;
    return f.readAsBytes();
  }

  Future<void> _writeDisk(String ref, Uint8List bytes) async {
    try {
      final f = await _file(ref);
      if (f == null) return;
      await f.parent.create(recursive: true);
      await f.writeAsBytes(bytes, flush: true);
    } catch (_) {
      // No cache folder: the photo is just downloaded again next time.
    }
  }
}
