import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'form_look.dart' show BigTyping;
import 'button_icons.dart';
import 'one_line.dart';
import 'green_wave.dart';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'label_above_border.dart';
import 'page_slide.dart';

/// THE SHOP'S COLOURS — Design System v5, "Forest & Lime"
///
/// Chosen by the owner on 2026-11-25 from their own design file
/// (test_shop_forest_lime.html), first on Home and then for every page,
/// replacing v4's navy (2026-11-22). Forest green is the brand and the
/// action; lime is only ever a background behind dark ink (as text on
/// white it cannot be read). Top bars are light, like Home's. The aim is the feel
/// of an ordinary Android app: Material's own parts, the phone's own font
/// (Roboto, and the phone's Noto for Tamil and Hindi), big text, one column.
/// Every colour has one job, and keeps it on every screen, because many of
/// the people at the counter read the screen by colour before the words:
///
/// - **Navy is the brand and the action** — the top bar, the main button,
///   what is selected. White on it is about 16:1.
/// - **White cards on a grey page**, with a thin border instead of shadows.
/// - **Meaning colours never change meaning**: green is success / paid /
///   ready, amber is wait / due, red is stop / late / error, blue is
///   information, grey is finished. Each always comes with a word and, where
///   it helps, an icon.
abstract final class AppTheme {
  /// The app's one font. A button's own `textStyle` replaces the theme's, so
  /// it has to name this, or the words come out in the phone's font.
  static const font = 'Inter';

  /// THE PRESS (owner, 2026-12-14: "add animations to buttons"). Pressed, a
  /// button's words and icon dip in a little; let go, they spring back with
  /// a small bounce. The theme gives it to every kind of button (filled,
  /// outlined, text and icon), so a button that sets its own colours has it
  /// too and none is missed. Only how it looks: the button does what it did,
  /// and the place to tap stays the same size. Off when the phone asks for
  /// less motion.
  /// A main button that cannot be pressed yet: white with a thin line, never
  /// pale green (owner, 2026-12-30).
  static final WidgetStateProperty<BorderSide?> waitingLine =
      WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? const BorderSide(color: Color(0xFFA6DB98))
            : null,
      );

  static Widget pressDip(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    // An icon and one line of words, on every button (owner, 30 Dec 2026).
    final inside = OneLine(child: withButtonIcon(context, child));
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return inside;
    return dipped(states.contains(WidgetState.pressed), inside);
  }

  /// The dip itself, for [pressDip] and for what is tapped but is not a
  /// Material button (PressDip in widgets/press_dip.dart): one look.
  static Widget dipped(
    bool pressed,
    Widget? child, {
    double scale = 0.92,
  }) => AnimatedScale(
    scale: pressed ? scale : 1,
    // In quickly, so even a short tap is seen; back slower, past 1 and home,
    // so it feels like a spring.
    duration: Duration(milliseconds: pressed ? 90 : 300),
    curve: pressed ? Curves.easeOut : Curves.easeOutBack,
    child: child,
  );

  // Brand
  /// Forest: the main button, selection, the search block's scan tile.
  static const Color primary = Color(0xFF102418);

  /// A lighter forest, for the avatar and pressed states.
  static const Color primaryPressed = Color(0xFF1F3A2A);

  /// Lime: the open tab, a selected filter — behind dark ink only.
  static const Color lime = Color(0xFF9FE870);

  /// Kept as forest too: there is one brand colour.
  static const Color secondary = primary;

  /// Every filled control.
  static const Color action = primary;

  /// Google's own logo colours, for the "G" on Continue with Google only:
  /// Google asks sign-in buttons to show its logo unchanged, and a one-colour
  /// "G" made the button look like a copy.
  static const List<Color> googleMark = [
    Color(0xFFEA4335), // red
    Color(0xFF4285F4), // blue
    Color(0xFFFBBC05), // yellow
    Color(0xFF34A853), // green
  ];

  // Surfaces
  static const Color page = surface;
  static const Color surface = Color(0xFFFFFFFF);

  /// White since 30 Dec 2026 (no pale green); a green line goes round it.
  static const Color surfaceSubtle = surface;

  /// Small boxes inside a card (Cash / UPI / Card): white, with a line.
  static const Color surfaceCalm = surface;

  // Text
  static const Color text = Color(0xFF111713);
  static const Color textSecondary = Color(0xFF2F5A28);

  // Borders
  /// Field and outlined-button borders: visible on white (3:1).
  static const Color border = Color(0xFF5C9150);

  /// Card borders and dividers.
  static const Color borderSubtle = Color(0xFFD3EBCB);

  /// Words and icons on something that cannot be tapped now.
  static const Color disabled = Color(0xFF5C9150);

  static const Color danger = Color(0xFFC62828);

  /// A field's box and a chip's edge on the boards.
  static const Color fieldBorder = Color(0xFFCDE6C4);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: surfaceSubtle,
      onPrimaryContainer: primaryPressed,
      secondary: secondary,
      onSecondary: Colors.white,
      secondaryContainer: surfaceCalm,
      onSecondaryContainer: secondary,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: textSecondary,
      // Every shade Material would tint grey is said here.
      surfaceDim: surfaceCalm,
      surfaceBright: surface,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: page,
      surfaceContainerHigh: page,
      surfaceContainerHighest: surfaceCalm,
      surfaceTint: Colors.transparent,
      inverseSurface: text,
      onInverseSurface: Colors.white,
      outline: border,
      outlineVariant: borderSubtle,
      error: danger,
      onError: Colors.white,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: danger,
    );

    // One font for every word and number (Inter, owner's pick 2026-12-07).
    // Pages must not set another fontFamily of their own.
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: font,
      // Tapped: a green wave in round corners, no grey square (owner,
      // 2026-12-22).
      disabledColor: disabled,
      hintColor: textSecondary,
      unselectedWidgetColor: textSecondary,
      splashFactory: const GreenWave(),
      splashColor: GreenWave.color,
      highlightColor: Colors.transparent,
    );
    // The type scale: body 15–16, helper 13, headings 17–21. Compact enough
    // that a list shows several records at once (the owner asked for it on
    // 2026-11-22), still a size above Material's defaults for arm's length.
    // No extra letter spacing: Material 3 spreads body text by 0.25–0.5,
    // which made Inter read wide and big next to the design (owner,
    // 2026-12-07). The design sets none.
    final t = _noTracking(
      base.textTheme.apply(bodyColor: text, displayColor: text),
    );
    // The boards' sizes (owner, 2026-12-08: "make it exactly like we
    // created"): body 14, help lines 12, card titles 15, page titles 20.
    final textTheme = t.copyWith(
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 14),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 13),
      bodySmall: t.bodySmall?.copyWith(fontSize: 11, color: textSecondary),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: t.titleSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: t.labelMedium?.copyWith(fontSize: 11),
      labelSmall: t.labelSmall?.copyWith(fontSize: 10.5),
      headlineMedium: t.headlineMedium?.copyWith(fontSize: 25),
      headlineSmall: t.headlineSmall?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
      ),
    );

    const controlRadius = 14.0;
    const cardRadius = 16.0;
    final control = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    // Thumb-sized, not mouse-sized — 48 is Android's own touch target —
    // without making every screen a wall of buttons.
    const tall = Size(64, 46);

    // The name above a plain white box, as on the boards.
    LabelAboveBorder field(Color c, [double w = 1]) => LabelAboveBorder(
      borderSide: BorderSide(color: c, width: w),
    );

    return base.copyWith(
      // Pages slide: in from the right over the page below, out the same way
      // on Back (page_slide.dart). iPhones keep their own sideways slide.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: const SlidePageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: const SlidePageTransitionsBuilder(),
          TargetPlatform.windows: const SlidePageTransitionsBuilder(),
          TargetPlatform.fuchsia: const SlidePageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: page,
      // The part of a bar not reached yet: seen on a white page.
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        linearTrackColor: borderSubtle,
      ),
      textTheme: textTheme,
      extensions: const [ShopColors.light, BigTyping()],
      // The top bar is light, like Home's: the page's own colour, a heavy
      // dark title, dark clock and battery.
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        // Stays flat when a list scrolls under it, so the bar and the search
        // block below it read as one piece.
        scrolledUnderElevation: 0,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        iconTheme: const IconThemeData(color: text),
        actionsIconTheme: const IconThemeData(color: text),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 19,
          color: text,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        // A thin border separates sections; shadows everywhere would not.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
      dividerTheme: const DividerThemeData(color: borderSubtle),
      inputDecorationTheme: InputDecorationTheme(
        // Help and error lines wrap instead of being cut off mid-word — they
        // are longer in Tamil and Hindi than in English.
        helperMaxLines: 3,
        errorMaxLines: 3,
        // The box paints its own white (LabelAboveBorder).
        filled: false,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        // The box is 46 high; the strips above and under it are the
        // border's (LabelAboveBorder).
        contentPadding: const EdgeInsets.fromLTRB(
          14,
          11.5 + LabelAboveBorder.labelSpace,
          14,
          11.5 + LabelAboveBorder.belowSpace,
        ),
        border: field(fieldBorder),
        enabledBorder: field(fieldBorder),
        disabledBorder: field(borderSubtle),
        focusedBorder: field(action, 2),
        errorBorder: field(danger),
        focusedErrorBorder: field(danger, 2),
        labelStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
        // Drawn at 3/4 size when floating: 13 on screen, bold, dark.
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => TextStyle(
            fontSize: 13 / 0.75,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.error) ? danger : text,
          ),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
        helperStyle: textTheme.bodySmall?.copyWith(color: action),
        errorStyle: textTheme.bodySmall?.copyWith(color: danger),
      ),
      // Primary: navy, white label. One per screen or section.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: action,
          foregroundColor: Colors.white,
          disabledBackgroundColor: surface,
          disabledForegroundColor: disabled,
          minimumSize: tall,
          shape: control,
          textStyle: textTheme.labelLarge,
          foregroundBuilder: pressDip,
        ).copyWith(side: waitingLine),
      ),
      // Outlined: white, navy text, grey border — secondary and cancel.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: action,
          disabledForegroundColor: disabled,
          side: const BorderSide(color: border),
          minimumSize: tall,
          shape: control,
          textStyle: textTheme.labelLarge,
          foregroundBuilder: pressDip,
        ).copyWith(overlayColor: GreenWave.overlay),
      ),
      // Text buttons are buttons too: a soft tinted box and bold words, so
      // "Change", "Add another phone" and the like never read as plain text.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: action,
          disabledForegroundColor: disabled,
          backgroundColor: surfaceCalm,
          disabledBackgroundColor: page,
          side: const BorderSide(color: Color(0xFFA6DB98)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: control,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          foregroundBuilder: pressDip,
        ).copyWith(overlayColor: GreenWave.overlay),
      ),
      // Icon buttons (the back arrow, ?, ⓘ, the scan tile): the same press.
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          foregroundBuilder: pressDip,
          overlayColor: GreenWave.overlay,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: action,
        foregroundColor: Colors.white,
        extendedTextStyle: textTheme.labelLarge,
      ),
      // A picked chip is forest with light words, as on the boards.
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primary,
        checkmarkColor: surface,
        side: const BorderSide(color: fieldBorder),
        labelStyle: textTheme.bodyMedium?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: textTheme.bodyMedium?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: surface,
        ),
        // 34 high, as on the boards.
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : text,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? action : surface,
        ),
        // Off is white with a black edge: pale green would look on.
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.transparent : text,
        ),
      ),
      bottomAppBarTheme: const BottomAppBarThemeData(color: surface),
      // Material's own bottom bar: the selected tab sits on a pale-navy pill.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: surfaceSubtle,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? primary : textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? primary : textSecondary,
          ),
        ),
      ),
      // Every sheet's top two corners curve, as on the boards; the clip keeps a
      // form's own background from squaring them off (owner, 2026-12-13).
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: page,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      // The message that slides up after a save or a refusal: look A
      // (owner, 2026-12-22). A dark bar right across the bottom, sitting on
      // the tab bar, with white words: plainly a message, never another
      // white card stacked on the white list (it read as one more layer).
      // Fixed, so the + button moves up out of its way. Look only: every
      // message, its timing and its button stay as each page sets them.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.fixed,
        backgroundColor: text,
        elevation: 0,
        shape: const RoundedRectangleBorder(),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
        actionTextColor: const Color(0xFF7BE05A),
        closeIconColor: const Color(0xFFC5F0B8),
        // A message's button stays on the line of its words, so the bar is
        // not a tall black block; only a very long one drops below.
        actionOverflowThreshold: 0.5,
      ),
    );
  }
}

/// The meaning colours — success, warning, error, information, finished —
/// that Material's scheme has no names for. Read with `context.shopColors`.
///
/// Each strong colour is readable as text on its own soft background (6:1 or
/// better), so a badge is always the soft one with the strong one on top.
@immutable
class ShopColors extends ThemeExtension<ShopColors> {
  const ShopColors({
    required this.good,
    required this.onGood,
    required this.goodSoft,
    required this.wait,
    required this.onWait,
    required this.waitSoft,
    required this.stop,
    required this.stopSoft,
    required this.info,
    required this.infoSoft,
    required this.done,
    required this.doneSoft,
  });

  /// Success: saved, paid, ready to sell, profit.
  final Color good, onGood, goodSoft;

  /// Warning: payment due, on the repair bench, needs a look.
  final Color wait, onWait, waitSoft;

  /// Error and destructive: failed, invalid, a loss, delete.
  final Color stop, stopSoft;

  /// Information: instructions, explanations, notices.
  final Color info, infoSoft;

  /// Finished: sold, closed, nothing left to do.
  final Color done, doneSoft;

  static const light = ShopColors(
    good: Color(0xFF065F46),
    onGood: Colors.white,
    goodSoft: AppTheme.surface,
    wait: Color(0xFF92400E),
    onWait: Colors.white,
    waitSoft: Color(0xFFFEF3C7),
    stop: Color(0xFF991B1B),
    stopSoft: Color(0xFFFEE2E2),
    info: Color(0xFF1D4ED8),
    infoSoft: Color(0xFFDBEAFE),
    done: AppTheme.textSecondary,
    doneSoft: AppTheme.surface,
  );

  @override
  ShopColors copyWith() => this;

  @override
  ShopColors lerp(ShopColors? other, double t) => other ?? this;
}

extension ShopColorsX on BuildContext {
  /// Falls back to the light set, so a widget pumped alone in a test without
  /// the app's theme still has colours rather than a null.
  ShopColors get shopColors =>
      Theme.of(this).extension<ShopColors>() ?? ShopColors.light;
}

TextTheme _noTracking(TextTheme t) {
  TextStyle? z(TextStyle? s) => s?.copyWith(letterSpacing: 0);
  return t.copyWith(
    displayLarge: z(t.displayLarge),
    displayMedium: z(t.displayMedium),
    displaySmall: z(t.displaySmall),
    headlineLarge: z(t.headlineLarge),
    headlineMedium: z(t.headlineMedium),
    headlineSmall: z(t.headlineSmall),
    titleLarge: z(t.titleLarge),
    titleMedium: z(t.titleMedium),
    titleSmall: z(t.titleSmall),
    bodyLarge: z(t.bodyLarge),
    bodyMedium: z(t.bodyMedium),
    bodySmall: z(t.bodySmall),
    labelLarge: z(t.labelLarge),
    labelMedium: z(t.labelMedium),
    labelSmall: z(t.labelSmall),
  );
}
