import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'forest.dart';
import 'green_wave.dart';
import 'green_white.dart';

/// THE COLOURS A FORM AND ITS PARTS ARE DRAWN IN
///
/// The shared parts (the step bar, the "?", the scan card...) are used on
/// pages that are still forest and lime and on the three forms that are green
/// and white (Buy phone, Repair and Sale: boards approved by the owner,
/// 2026-12-15). A part asks `context.look` and gets the right set; with no
/// [GreenWhiteForm] above it that is the forest one, as before.
@immutable
class FormLook extends ThemeExtension<FormLook> {
  const FormLook({
    required this.greenWhite,
    required this.brand,
    required this.onBrand,
    required this.onBrandMuted,
    required this.brandMark,
    required this.brandPill,
    required this.onBrandPill,
    required this.ink,
    required this.inkMuted,
    required this.picked,
    required this.accentInk,
    required this.line,
    required this.stepOff,
    required this.track,
    required this.dash,
    required this.soft,
    required this.canvas,
    this.calm = false,
  });

  final bool greenWhite;

  /// Green and white with less green (owner, 2026-12-29: "everywhere is
  /// green, green, green"): what is picked is black, a card is white or grey,
  /// and green is left for the main button, the profit and small ticks.
  /// Buy phone, Repair and Sales wear it.
  final bool calm;

  /// The scan card, the profit card and what is chosen; words on it.
  final Color brand, onBrand, onBrandMuted;

  /// The mark on a [brand] card, and the button on it.
  final Color brandMark, brandPill, onBrandPill;

  final Color ink, inkMuted;

  /// A chosen answer in a grey [track].
  final Color picked;

  /// Coloured words and marks on white.
  final Color accentInk;

  final Color line, stepOff, track, dash;

  /// A pale tint of [brand] behind a pill or an icon.
  final Color soft;

  /// A quiet grey-green ground under a card's rows.
  final Color canvas;

  static const forest = FormLook(
    greenWhite: false,
    brand: AppTheme.primary,
    onBrand: Forest.onForest,
    onBrandMuted: Forest.onForestMuted,
    brandMark: AppTheme.lime,
    brandPill: AppTheme.lime,
    onBrandPill: AppTheme.primary,
    ink: AppTheme.text,
    inkMuted: AppTheme.textSecondary,
    picked: AppTheme.text,
    accentInk: AppTheme.primary,
    line: AppTheme.fieldBorder,
    stepOff: AppTheme.borderSubtle,
    track: AppTheme.page,
    dash: Color(0xFF6FA862),
    soft: AppTheme.surfaceSubtle,
    canvas: Forest.canvas,
  );

  static const green = FormLook(
    greenWhite: true,
    brand: GreenWhite.green,
    onBrand: GreenWhite.onGreen,
    onBrandMuted: GreenWhite.onGreen,
    brandMark: GreenWhite.onGreen,
    brandPill: GreenWhite.surface,
    onBrandPill: GreenWhite.greenInk,
    ink: GreenWhite.ink,
    inkMuted: GreenWhite.inkMuted,
    picked: GreenWhite.green,
    accentInk: GreenWhite.greenInk,
    line: GreenWhite.line,
    stepOff: GreenWhite.line,
    track: GreenWhite.surfaceMuted,
    dash: Color(0xFF6FA862),
    soft: GreenWhite.soft,
    canvas: GreenWhite.surfaceMuted,
  );

  /// [green] with black for what is picked (see [calm]).
  static const quiet = FormLook(
    greenWhite: true,
    calm: true,
    brand: GreenWhite.ink,
    onBrand: Colors.white,
    onBrandMuted: GreenWhite.onNightMuted,
    brandMark: Colors.white,
    brandPill: GreenWhite.surface,
    onBrandPill: GreenWhite.ink,
    ink: GreenWhite.ink,
    inkMuted: GreenWhite.inkMuted,
    picked: GreenWhite.ink,
    accentInk: GreenWhite.ink,
    line: GreenWhite.line,
    stepOff: GreenWhite.line,
    track: GreenWhite.surfaceMuted,
    dash: Color(0xFF6FA862),
    soft: GreenWhite.surfaceMuted,
    canvas: GreenWhite.surfaceMuted,
  );

  @override
  FormLook copyWith() => this;

  @override
  FormLook lerp(FormLook? other, double t) => other ?? this;
}

/// The box being typed in is bigger than the others (`BigBox`; owner,
/// 2026-12-30). In the theme, so the small forms a form opens have it too.
class BigTyping extends ThemeExtension<BigTyping> {
  const BigTyping();

  @override
  BigTyping copyWith() => this;

  @override
  BigTyping lerp(BigTyping? other, double t) => this;
}

extension FormLookX on BuildContext {
  bool get bigTyping => Theme.of(this).extension<BigTyping>() != null;

  FormLook get look => Theme.of(this).extension<FormLook>() ?? FormLook.forest;
}

/// Draws a whole page in green and white: the form colours, and a white top
/// bar with black words, as on Mobiles, Repairs and Sales. Every page the
/// shell shows wears it.
/// (Owner, 2026-12-19: "do the work for all screens at once".) Colours only.
class GreenWhitePage extends StatelessWidget {
  const GreenWhitePage({super.key, required this.child});

  final Widget child;

  static final ThemeData theme = GreenWhiteForm.theme.copyWith(
    appBarTheme: GreenWhiteForm.theme.appBarTheme.copyWith(
      backgroundColor: GreenWhite.page,
      foregroundColor: GreenWhite.ink,
      iconTheme: const IconThemeData(color: GreenWhite.ink),
      actionsIconTheme: const IconThemeData(color: GreenWhite.ink),
      titleTextStyle: GreenWhiteForm.theme.appBarTheme.titleTextStyle?.copyWith(
        color: GreenWhite.ink,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: GreenWhite.green,
      foregroundColor: GreenWhite.onGreen,
      extendedTextStyle: TextStyle(fontWeight: FontWeight.w600),
    ),
  );

  @override
  Widget build(BuildContext context) => Theme(data: theme, child: child);
}

/// Draws the form under it in green and white. Sheets the form opens (the
/// stock list, a price, "Are you sure?") take the same colours, because
/// Flutter carries the theme into them. Colours only: nothing the form does
/// is in here.
class GreenWhiteForm extends StatelessWidget {
  const GreenWhiteForm({
    super.key,
    this.calm = false,
    this.bigTyping = false,
    required this.child,
  });

  /// The box being typed in is drawn bigger ([BigTyping]). Buy phone,
  /// Repair and Sales (owner, 2026-12-30). Goes with [calm].
  final bool bigTyping;

  /// Black for what is picked ([FormLook.quiet]).
  final bool calm;
  final Widget child;

  static final ThemeData theme = _build();
  static final ThemeData calmTheme = _build(quiet: true);
  static final ThemeData bigTypingTheme = calmTheme.copyWith(
    extensions: [...calmTheme.extensions.values, const BigTyping()],
  );

  @override
  Widget build(BuildContext context) => Theme(
    data: bigTyping
        ? bigTypingTheme
        : calm
        ? calmTheme
        : theme,
    child: child,
  );

  static const _edge = Color(0xFFA6DB98);

  static ThemeData _build({bool quiet = false}) {
    // What is picked, and a box being typed in. The main button is green
    // either way.
    final g = quiet ? GreenWhite.ink : GreenWhite.green;
    const ink = GreenWhite.ink;
    const muted = GreenWhite.inkMuted;
    const line = GreenWhite.line;
    const calm = GreenWhite.surfaceMuted;
    final pale = quiet ? calm : const Color(0xFFE9F9E4);
    final base = AppTheme.light();
    final words = base.textTheme.apply(bodyColor: ink, displayColor: ink);
    final text = words.copyWith(
      bodySmall: words.bodySmall?.copyWith(color: muted),
    );
    final fields = base.inputDecorationTheme;
    // Same boxes, other edges.
    InputBorder? edge(InputBorder? b, Color c) =>
        b?.copyWith(borderSide: b.borderSide.copyWith(color: c));
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: g,
        onPrimary: GreenWhite.onGreen,
        primaryContainer: pale,
        onPrimaryContainer: quiet ? ink : GreenWhite.greenInk,
        secondary: ink,
        secondaryContainer: calm,
        onSecondaryContainer: ink,
        tertiaryContainer: pale,
        onTertiaryContainer: ink,
        surface: GreenWhite.surface,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerHighest: calm,
        outline: _edge,
        outlineVariant: line,
        error: GreenWhite.lossInk,
        onErrorContainer: GreenWhite.lossInk,
      ),
      scaffoldBackgroundColor: GreenWhite.page,
      textTheme: text,
      extensions: [_meanings, quiet ? FormLook.quiet : FormLook.green],
      cardTheme: base.cardTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: line),
        ),
      ),
      dividerTheme: const DividerThemeData(color: line),
      inputDecorationTheme: fields.copyWith(
        border: edge(fields.border, line),
        enabledBorder: edge(fields.enabledBorder, line),
        disabledBorder: edge(fields.disabledBorder, line),
        focusedBorder: edge(fields.focusedBorder, g),
        errorBorder: edge(fields.errorBorder, GreenWhite.lossInk),
        focusedErrorBorder: edge(fields.focusedErrorBorder, GreenWhite.lossInk),
        labelStyle: fields.labelStyle?.copyWith(color: muted),
        hintStyle: fields.hintStyle?.copyWith(color: muted),
        helperStyle: fields.helperStyle?.copyWith(color: muted),
        errorStyle: fields.errorStyle?.copyWith(color: GreenWhite.lossInk),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: GreenWhite.green,
          foregroundColor: GreenWhite.onGreen,
          disabledBackgroundColor: line,
          disabledForegroundColor: muted,
          shape: const StadiumBorder(),
        ).merge(base.filledButtonTheme.style),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
                  foregroundColor: ink,
                  side: const BorderSide(color: _edge),
                  shape: const StadiumBorder(),
                )
                .copyWith(overlayColor: GreenWave.overlay)
                .merge(base.outlinedButtonTheme.style),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
                  foregroundColor: ink,
                  backgroundColor: GreenWhite.surface,
                  disabledBackgroundColor: calm,
                  side: const BorderSide(color: _edge),
                  shape: const StadiumBorder(),
                )
                .copyWith(overlayColor: GreenWave.overlay)
                .merge(base.textButtonTheme.style),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: quiet ? ink : GreenWhite.greenInk,
        selectionColor: g.withValues(alpha: 0.25),
        selectionHandleColor: g,
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: g,
        checkmarkColor: GreenWhite.onGreen,
        side: const BorderSide(color: line),
        labelStyle: base.chipTheme.labelStyle?.copyWith(color: ink),
        secondaryLabelStyle: base.chipTheme.secondaryLabelStyle?.copyWith(
          color: GreenWhite.onGreen,
        ),
      ),
      // A little bigger and rounder, black when ticked.
      checkboxTheme: quiet
          ? base.checkboxTheme.copyWith(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              side: const BorderSide(color: Color(0xFF2F5A28), width: 1.5),
            )
          : null,
      switchTheme: SwitchThemeData(
        // Off is white with a black edge: pale green would look on.
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? Colors.white : GreenWhite.ink,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? g : GreenWhite.surface,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.transparent
              : GreenWhite.ink,
        ),
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: GreenWhite.page,
      ),
    );
  }

  static const _meanings = ShopColors(
    good: GreenWhite.greenInk,
    onGood: Colors.white,
    goodSoft: Color(0xFFE9F9E4),
    wait: GreenWhite.waitInk,
    onWait: Colors.white,
    waitSoft: Color(0xFFFEF3C7),
    stop: GreenWhite.lossInk,
    stopSoft: Color(0xFFFEE2E2),
    info: Color(0xFF1D4ED8),
    infoSoft: Color(0xFFDBEAFE),
    done: GreenWhite.inkMuted,
    doneSoft: GreenWhite.surfaceMuted,
  );
}
