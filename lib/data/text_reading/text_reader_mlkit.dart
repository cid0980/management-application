import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Android and iPhone read text; anything else does not.
bool get canReadText => Platform.isAndroid || Platform.isIOS;

/// Opens the camera for one photo and returns every word read in it, line by
/// line. Null when the photo was cancelled.
Future<String?> readTextWithCamera() =>
    _readTextFrom(ImageSource.camera, deleteAfter: true);

/// The same reading, from a photo already in the phone's gallery (a card
/// photographed earlier, or sent on WhatsApp). Null when nothing was picked.
/// The gallery photo itself is left where it is.
Future<String?> readTextFromGallery() =>
    _readTextFrom(ImageSource.gallery, deleteAfter: false);

Future<String?> _readTextFrom(
  ImageSource source, {
  required bool deleteAfter,
}) async {
  final photo = await ImagePicker().pickImage(
    source: source,
    // Big enough for small print on a sticker, small enough to read fast.
    maxWidth: 2400,
    imageQuality: 92,
  );
  if (photo == null) return null;
  final reader = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final read = await reader.processImage(InputImage.fromFilePath(photo.path));
    return read.text;
  } finally {
    await reader.close();
    // A camera photo was only for reading; it is not kept.
    if (deleteAfter) {
      try {
        await File(photo.path).delete();
      } on FileSystemException {
        // Already gone, or not ours to delete: nothing to do.
      }
    }
  }
}
