/// PHOTOS
///
/// Every photo goes to the shop's own private Firebase Storage
/// (shop_photos.dart). There is no other photo host: a seller's ID card must
/// never be a public link.
///
/// Without a shop or a working Firebase (a tour, a build that could not
/// start Firebase), photo slots work as they always have: tapping one
/// records that the photo was taken, so a purchase can still be saved.
library;

import 'package:image_picker/image_picker.dart' show XFile;

import 'shop_photos.dart';

class PhotoUploadError implements Exception {
  const PhotoUploadError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Where an upload has got to, for the tile to say while it waits.
enum PhotoStage { shrinking, uploading, saving }

/// Told each stage as it starts; [fraction] is how much of an upload has
/// gone (0–1), null while that is not known yet.
typedef PhotoProgress = void Function(PhotoStage stage, double? fraction);

/// Told as each photo of a batch starts: photo [number] (from 1) of [count].
typedef PhotoCount = void Function(int number, int count);

/// The most photos chosen from the gallery in one go. Each is still shrunk
/// and sent one after another, so a slow connection is not swamped.
const kMaxPhotosAtOnce = 10;

abstract class PhotoUploader {
  /// Whether photos can actually be uploaded from this build.
  bool get isConfigured;

  /// Take or choose a photo and return its address, or null when the
  /// person backed out.
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  });

  /// Choose up to [limit] photos from the gallery at once and send them one
  /// after another. Each address goes to [onEach] as soon as that photo is
  /// up, so the photos already sent are kept on the record even when a
  /// later one fails (that error is then thrown). Returns how many were
  /// chosen; 0 when the person backed out.
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  });

  /// Whether several photos can be taken in a row with the app's own camera
  /// (it stays open between shots). False keeps one photo at a time.
  bool get shootsInARow;

  /// Sends one photo already taken with the app's own camera and returns its
  /// address, or null when there is nowhere to send it.
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress});
}

/// No photo store to upload to: slots only record that a photo was taken.
class NoPhotoUploader implements PhotoUploader {
  const NoPhotoUploader();

  @override
  bool get isConfigured => false;

  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) async => null;

  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async => 0;

  @override
  bool get shootsInARow => false;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async =>
      null;
}

/// The uploader for a shop: its private Firebase Storage, or none when there
/// is no shop or Firebase did not start.
PhotoUploader photoUploaderFor({String? shopId, required bool firebaseUp}) =>
    firebaseUp && shopId != null && shopId.isNotEmpty
    ? FirebasePhotoUploader(shopId: shopId)
    : const NoPhotoUploader();
