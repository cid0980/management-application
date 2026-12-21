import 'package:flutter/material.dart';

/// GREEN AND WHITE — the owner's pick D on the Colour options canvas
/// (2026-12-15): a white page, one bright green with white words on it,
/// black words everywhere else. Mobiles, Repairs and Sales wear it; the
/// other pages keep [Forest] until the owner says otherwise.
abstract final class GreenWhite {
  /// The green from the picture the owner shared.
  static const Color green = Color(0xFF3CC418);
  static const Color onGreen = Color(0xFFFFFFFF);

  /// A deeper green for green words on white (the bright one is too light
  /// to read as text).
  static const Color greenInk = Color(0xFF1F7A12);

  static const Color page = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF2F3F2);
  static const Color line = Color(0xFFE6E8E6);

  /// A pale green behind a pill or an icon.
  static const Color soft = Color(0xFFE9F9E4);

  static const Color ink = Color(0xFF111111);
  static const Color inkMuted = Color(0xFF5F6461);

  /// Behind the letters that match what was typed, as in Chrome (owner,
  /// 2026-12-19).
  static const Color mark = Color(0xFFFFE45C);

  /// The grade C corner, as drawn on the canvas.
  static const Color gradeC = Color(0xFFB45309);

  /// Amber that reads on white (due today in the Repairs header).
  static const Color waitInk = Color(0xFFB45309);

  /// A loss, or late jobs, in the header line: red that reads on white.
  static const Color lossInk = Color(0xFFB91C1C);

  /// Home's black box of today's sales (owner's pick C, 2026-12-19): the box,
  /// words on it, the round button, the line, and green words.
  static const Color night = Color(0xFF111111);
  static const Color onNight = Color(0xFFFFFFFF);
  static const Color onNightMuted = Color(0xFFC9CDC9);
  static const Color nightRaised = Color(0xFF2C2C2C);
  static const Color nightLine = Color(0xFF333333);
  static const Color nightGreen = Color(0xFF6FE34F);
}
