import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// A FILE LEAVING THE APP
///
/// Two ways out. "Save on this phone" opens the phone's own folder picker
/// (Downloads, Documents, an SD card) and writes the file there, so it works
/// with no other app installed. "Send" opens the share sheet. Before, Export
/// only had the share sheet: on a phone where no app took a CSV the export
/// looked like it did nothing.

/// Saves [bytes] as [name] where the person picks; true once written, false
/// when they backed out. Swapped in tests.
Future<bool> Function(String name, Uint8List bytes, String mimeType)
saveFileOnPhone = _save;

/// Hands [bytes] to another app as [name]. Swapped in tests.
Future<void> Function(String name, Uint8List bytes, String mimeType)
sendFileToApp = _send;

Future<bool> _save(String name, Uint8List bytes, String mimeType) async {
  final where = await FilePicker.saveFile(
    fileName: name,
    bytes: bytes,
    mimeType: mimeType,
  );
  return where != null;
}

Future<void> _send(String name, Uint8List bytes, String mimeType) async {
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: mimeType, name: name)],
      fileNameOverrides: [name],
      subject: name,
    ),
  );
  if (result.status == ShareResultStatus.unavailable) {
    throw StateError('No app on this phone can take this file.');
  }
}
