import 'package:flutter/material.dart';

import '../theme/green_white.dart';

/// A few choices side by side in one bar, all in sight, none cut off: the
/// chosen one is a white key on the grey bar. For four or five short words;
/// a longer or growing list is a `ChoiceRow`.
class SegmentBar<T> extends StatelessWidget {
  const SegmentBar({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onPicked,
    this.meaningOf,
    this.keyOf,
  });

  final List<T> values;
  final T selected;

  /// The word on the key: short, so every one fits.
  final String Function(T value) labelOf;

  /// The full words, for a screen reader.
  final String Function(T value)? meaningOf;

  /// Also called for the one already chosen (other dates are picked again).
  final ValueChanged<T> onPicked;
  final Key Function(T value)? keyOf;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: GreenWhite.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        for (final v in values)
          Expanded(
            child: Semantics(
              button: true,
              selected: v == selected,
              label: meaningOf?.call(v),
              excludeSemantics: meaningOf != null,
              onTap: () => onPicked(v),
              child: Material(
                color: v == selected ? GreenWhite.surface : Colors.transparent,
                elevation: v == selected ? 1 : 0,
                shadowColor: Colors.black38,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: keyOf?.call(v),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onPicked(v),
                  child: SizedBox(
                    height: 42,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            labelOf(v),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: v == selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: v == selected
                                  ? GreenWhite.ink
                                  : GreenWhite.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
