import 'package:flutter/material.dart';

import '../../domain/common/search.dart';
import '../../domain/products/compatible_models.dart';
import '../../domain/products/product.dart';
import '../../l10n/l10n.dart';
import '../theme/green_white.dart';

/// [text] with the letters that match [query] marked, as every search shows
/// what it found.
class MarkedText extends StatelessWidget {
  const MarkedText(
    this.text, {
    super.key,
    required this.query,
    this.style,
    this.maxLines,
  });

  final String text;
  final String query;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    var at = 0;
    final spans = <TextSpan>[];
    for (final r in matchRanges(text, query)) {
      spans
        ..add(TextSpan(text: text.substring(at, r.start)))
        ..add(
          TextSpan(
            text: text.substring(r.start, r.end),
            style: const TextStyle(
              backgroundColor: GreenWhite.mark,
              color: GreenWhite.ink,
            ),
          ),
        );
      at = r.end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// WHICH PHONES A PRODUCT FITS, ON ITS CARD (owner, 30 December 2026)
///
/// "Fits iPhone 13 · 13 pro +3". In a search, only the phones the
/// words found. The same line on the Products page, the main search, the
/// bill's picker and the parts of a repair.
class FitsLine extends StatelessWidget {
  const FitsLine({super.key, required this.models, required this.query});

  /// Null when [p] has no phones written on it.
  static FitsLine? of(Product p, [String query = '']) {
    final models = p.phonesFor(query);
    return models.isEmpty ? null : FitsLine(models: models, query: query);
  }

  final List<String> models;
  final String query;

  /// More than this and the row is a list of its own.
  static const int most = 5;

  @override
  Widget build(BuildContext context) => MarkedText(
    context.l10n.fitsModels(
      [
        ...makesOnce(models.take(most)),
        if (models.length > most) '+${models.length - most}',
      ].join(' · '),
    ),
    // "rlm" was typed, "Realme" is said.
    query: fullMakeNames(query),
    maxLines: 2,
    style: const TextStyle(
      fontSize: 12,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: GreenWhite.greenInk,
    ),
  );
}
