/// READING A TEXT FILE SOMEONE PICKED
///
/// A contact list comes from many places, and each saves text its own way:
/// Google Contacts and phones write UTF-8, Excel's "Unicode Text" writes
/// UTF-16, older Excel writes the computer's own code page. Reading every file
/// as UTF-8 turned the UTF-16 ones into rubbish with nothing found, so the
/// import looked broken. An Excel workbook (.xlsx, .xls) is not text at all:
/// it is named as such, so the person knows to save it as CSV first.
library;

import 'dart:convert';
import 'dart:typed_data';

enum TextFileProblem {
  /// Larger than any contact list: not what was meant.
  tooBig,

  /// An Excel workbook (.xlsx or .xls), not CSV.
  spreadsheet,

  /// Not text: a photo, a PDF, an empty file.
  unreadable,
}

/// The text of a file, or why there is none.
class TextFileRead {
  const TextFileRead.text(String this.text) : problem = null;
  const TextFileRead.problem(TextFileProblem this.problem) : text = null;

  final String? text;
  final TextFileProblem? problem;
}

/// Ten MB: a phone book of thousands of people is well under this.
const kMaxTextFileBytes = 10 * 1024 * 1024;

TextFileRead readTextFile(List<int> bytes) {
  if (bytes.length > kMaxTextFileBytes) {
    return const TextFileRead.problem(TextFileProblem.tooBig);
  }
  if (bytes.isEmpty) {
    return const TextFileRead.problem(TextFileProblem.unreadable);
  }
  bool startsWith(List<int> head) =>
      bytes.length >= head.length &&
      [for (var i = 0; i < head.length; i++) bytes[i] == head[i]]
          .every((b) => b);

  // .xlsx is a zip; .xls is an old Office file.
  if (startsWith(const [0x50, 0x4B, 0x03, 0x04]) ||
      startsWith(const [0xD0, 0xCF, 0x11, 0xE0])) {
    return const TextFileRead.problem(TextFileProblem.spreadsheet);
  }
  if (startsWith(const [0x25, 0x50, 0x44, 0x46]) || // %PDF
      startsWith(const [0xFF, 0xD8, 0xFF]) || // JPEG
      startsWith(const [0x89, 0x50, 0x4E, 0x47])) {
    // PNG
    return const TextFileRead.problem(TextFileProblem.unreadable);
  }

  String text;
  if (startsWith(const [0xFF, 0xFE])) {
    text = _utf16(bytes, 2, littleEndian: true);
  } else if (startsWith(const [0xFE, 0xFF])) {
    text = _utf16(bytes, 2, littleEndian: false);
  } else if (_looksUtf16(bytes, littleEndian: true)) {
    text = _utf16(bytes, 0, littleEndian: true);
  } else if (_looksUtf16(bytes, littleEndian: false)) {
    text = _utf16(bytes, 0, littleEndian: false);
  } else {
    final start = startsWith(const [0xEF, 0xBB, 0xBF]) ? 3 : 0;
    final body = bytes.sublist(start);
    try {
      text = utf8.decode(body);
    } on FormatException {
      // Not UTF-8: an older Excel's own code page. Numbers and English
      // names come through; that is what an import needs.
      text = latin1.decode(body, allowInvalid: true);
    }
  }
  if (text.startsWith('﻿')) text = text.substring(1);
  // Text has no NUL characters; many of them means this was not text.
  final nuls = '\u0000'.allMatches(text).length;
  if (text.trim().isEmpty || nuls > text.length ~/ 10) {
    return const TextFileRead.problem(TextFileProblem.unreadable);
  }
  return TextFileRead.text(text.replaceAll('\u0000', ''));
}

/// UTF-16 without a BOM: English text has a zero in every other byte.
bool _looksUtf16(List<int> bytes, {required bool littleEndian}) {
  final n = bytes.length < 200 ? bytes.length - bytes.length % 2 : 200;
  if (n < 4) return false;
  var zeros = 0;
  for (var i = littleEndian ? 1 : 0; i < n; i += 2) {
    if (bytes[i] == 0) zeros++;
  }
  return zeros >= (n ~/ 2) * 0.6;
}

String _utf16(List<int> bytes, int start, {required bool littleEndian}) {
  final data = ByteData.sublistView(Uint8List.fromList(bytes));
  final units = <int>[];
  for (var i = start; i + 1 < bytes.length; i += 2) {
    units.add(data.getUint16(i, littleEndian ? Endian.little : Endian.big));
  }
  return String.fromCharCodes(units);
}
