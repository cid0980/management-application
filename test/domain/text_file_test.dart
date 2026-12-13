import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/text_file.dart';
import 'package:fm_shop/domain/customers/contact_import.dart';

const _csv = 'Name,Phone\nBhavani S,90031 45567\n';

List<int> _utf16(String s, {required bool little, bool bom = true}) {
  final out = <int>[
    if (bom) ...(little ? [0xFF, 0xFE] : [0xFE, 0xFF]),
  ];
  for (final u in s.codeUnits) {
    final lo = u & 0xFF, hi = u >> 8;
    out.addAll(little ? [lo, hi] : [hi, lo]);
  }
  return out;
}

void main() {
  group('a picked file is read whatever saved it', () {
    test('UTF-8, with or without the mark Excel puts first', () {
      expect(readTextFile(utf8.encode(_csv)).text, _csv);
      expect(readTextFile([0xEF, 0xBB, 0xBF, ...utf8.encode(_csv)]).text, _csv);
      final tamil = 'Name,Phone\nபவானி,90031 45567\n';
      expect(readTextFile(utf8.encode(tamil)).text, tamil);
    });

    test("Excel's Unicode text (UTF-16), with and without its mark", () {
      for (final little in [true, false]) {
        for (final bom in [true, false]) {
          final read = readTextFile(_utf16(_csv, little: little, bom: bom));
          expect(read.text, _csv, reason: 'little $little, bom $bom');
          final found = parseContactFile(read.text!);
          expect(found.single.phone, '9003145567');
          expect(found.single.name, 'Bhavani S');
        }
      }
    });

    test("an older Excel's own code page still gives the numbers", () {
      // "José" in Windows-1252: é is one byte, not valid UTF-8.
      final bytes = [
        ...latin1.encode('Name,Phone\nJos'),
        0xE9,
        ...latin1.encode(',90031 45567\n'),
      ];
      final read = readTextFile(bytes);
      expect(read.text, contains('90031 45567'));
      expect(parseContactFile(read.text!).single.name, 'José');
    });

    test('an Excel workbook is named as one, not "unreadable"', () {
      expect(
        readTextFile([0x50, 0x4B, 0x03, 0x04, 0, 0, 0, 0]).problem,
        TextFileProblem.spreadsheet,
      );
      expect(
        readTextFile([0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1]).problem,
        TextFileProblem.spreadsheet,
      );
    });

    test('an empty file, a photo, a PDF: unreadable', () {
      expect(readTextFile(const []).problem, TextFileProblem.unreadable);
      expect(
        readTextFile([0xFF, 0xD8, 0xFF, 0xE0, 1, 2]).problem,
        TextFileProblem.unreadable,
      );
      expect(
        readTextFile(latin1.encode('%PDF-1.7 ...')).problem,
        TextFileProblem.unreadable,
      );
      expect(readTextFile(Uint8List(64)).problem, TextFileProblem.unreadable);
    });

    test('too big to be a contact list', () {
      expect(
        readTextFile(Uint8List(kMaxTextFileBytes + 1)).problem,
        TextFileProblem.tooBig,
      );
    });
  });
}
