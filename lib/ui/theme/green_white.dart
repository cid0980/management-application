import 'package:flutter/material.dart';

/// GREEN AND WHITE — the owner's pick D on the Colour options canvas
/// (2026-12-15): a white page, one bright green with white words on it,
/// black words everywhere else. Mobiles, Repairs and Sales wear it; the
/// other pages keep [Forest] until the owner says otherwise.
///
/// No grey anywhere in the app (owner, 30 Dec 2026): what used to be grey
/// is black, or a green from here.
abstract final class GreenWhite {
  /// The green from the picture the owner shared.
  static const Color green = Color(0xFF3CC418);
  static const Color onGreen = Color(0xFFFFFFFF);

  /// A deeper green for green words on white (the bright one is too light
  /// to read as text).
  static const Color greenInk = Color(0xFF1F7A12);

  static const Color page = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = surface;
  static const Color line = Color(0xFFD3EBCB);

  /// Was a pale green behind boxes, pills and icons. White now, with an
  /// [edge] around it: the pale green did not look good on a white page
  /// (owner, 30 Dec 2026).
  static const Color soft = surface;

  /// The green line around a white box, pill or round button.
  static const Color edge = Color(0xFFA6DB98);

  /// The lower edge of a raised [soft] key.
  static const Color softEdge = Color(0xFFCFE9C8);

  static const Color ink = Color(0xFF111111);
  static const Color inkMuted = Color(0xFF2F5A28);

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
  static const Color onNightMuted = Color(0xFFC5F0B8);
  static const Color nightRaised = Color(0xFF1E3D18);
  static const Color nightLine = Color(0xFF2B5522);
  static const Color nightGreen = Color(0xFF6FE34F);
}

/// The green line a white box needs on a white page. Nothing for a box that
/// has a colour of its own (red, amber, the full green, black).
Border? edgeOn(Color fill, {Color edge = GreenWhite.edge}) =>
    fill == GreenWhite.surface ? Border.all(color: edge) : null;

/// A person's letters in a circle: white with a green line, or full of
/// [fill] when that says something (in the shop now).
class EdgeAvatar extends StatelessWidget {
  const EdgeAvatar({
    super.key,
    this.radius = 20,
    this.fill = GreenWhite.surface,
    this.ink = GreenWhite.greenInk,
    required this.child,
  });

  final double radius;
  final Color fill;
  final Color ink;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(shape: BoxShape.circle, border: edgeOn(fill)),
    child: CircleAvatar(
      radius: radius,
      backgroundColor: fill,
      foregroundColor: ink,
      child: child,
    ),
  );
}
