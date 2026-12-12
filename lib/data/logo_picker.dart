/// CHOOSING THE SHOP'S LOGO
///
/// A logo goes on every bill and job sheet, so it is shrunk before it is
/// kept: at most [kLogoPixels] on a side and at most [kMaxLogoBytes] (the
/// settings document that holds it is capped to match, in firestore.rules).
/// A PNG is kept as a PNG so a logo with a clear background does not print
/// with a black box; one too heavy for that becomes a JPEG.
library;

import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

const kLogoPixels = 256;
const kMaxLogoBytes = 90 * 1024;

class LogoTooBig implements Exception {
  const LogoTooBig();
  @override
  String toString() =>
      'That picture is too detailed to keep as a logo. '
      'Try a simpler one.';
}

abstract class LogoPicker {
  /// A picture from the gallery or the camera, shrunk to fit; null when the
  /// person backed out. Throws [LogoTooBig] when it cannot be made small.
  Future<Uint8List?> pick({required bool camera});
}

class DeviceLogoPicker implements LogoPicker {
  const DeviceLogoPicker();

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (file == null) return null;
    final picked = await file.readAsBytes();
    for (final format in [CompressFormat.png, CompressFormat.jpeg]) {
      for (final quality in const [90, 75, 60]) {
        final out = await FlutterImageCompress.compressWithList(
          picked,
          minWidth: kLogoPixels,
          minHeight: kLogoPixels,
          quality: quality,
          format: format,
        );
        if (out.length <= kMaxLogoBytes) return out;
        if (format == CompressFormat.png) break; // quality does not shrink PNG
      }
    }
    throw const LogoTooBig();
  }
}
