import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../theme/green_white.dart';
import '../../widgets/press_dip.dart';
import '../../widgets/total_box.dart' show SoftIcon;

/// One row of the Settings menu: an icon on pale green, the name, and what
/// is set now. A short value ("30 days") sits at the right; a longer one
/// goes under the name. What is typed in the search box is marked yellow.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.value,
    this.off = false,
    this.end = SolarIconsOutline.altArrowRight,
    this.mark = '',
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  /// A longer value or a few words, under the name.
  final String? subtitle;

  /// A short value at the right.
  final String? value;

  /// The value says the setting is off: in a small box with a green line.
  final bool off;
  final IconData end;

  /// The letters typed in the search box.
  final String mark;

  /// What the search box looks through.
  String get words => '$title ${subtitle ?? ''} ${value ?? ''}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: GreenWhite.inkMuted,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              SoftIcon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    markedText(title, mark, theme.textTheme.bodyLarge),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      markedText(subtitle!, mark, quiet),
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: off
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: GreenWhite.surface,
                            border: Border.all(color: GreenWhite.edge),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(value!, style: quiet),
                        )
                      : Text(value!, textAlign: TextAlign.end, style: quiet),
                ),
              ],
              const SizedBox(width: 6),
              Icon(end, size: 20, color: GreenWhite.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// [text] with every place that has [mark] on yellow.
Widget markedText(String text, String mark, TextStyle? style) {
  final q = mark.trim().toLowerCase();
  final low = text.toLowerCase();
  // Some letters change length in lower case; then the places do not match.
  if (q.isEmpty || low.length != text.length || !low.contains(q)) {
    return Text(text, style: style);
  }
  final spans = <TextSpan>[];
  var from = 0;
  for (var at = low.indexOf(q); at >= 0; at = low.indexOf(q, from)) {
    if (at > from) spans.add(TextSpan(text: text.substring(from, at)));
    from = at + q.length;
    spans.add(
      TextSpan(
        text: text.substring(at, from),
        style: const TextStyle(backgroundColor: GreenWhite.mark),
      ),
    );
  }
  spans.add(TextSpan(text: text.substring(from)));
  return Text.rich(TextSpan(children: spans), style: style);
}

/// The shop itself, in black at the top of its group: its name, and the way
/// to its details.
class ShopNameBox extends StatelessWidget {
  const ShopNameBox({
    super.key,
    required this.title,
    required this.name,
    required this.onTap,
  });

  final String title;

  /// Empty until the shop's record is read.
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: GreenWhite.night,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: GreenWhite.nightRaised,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                SolarIconsOutline.shop_2,
                color: GreenWhite.onNight,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (name.isNotEmpty)
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.onNight,
                      ),
                    ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: name.isEmpty ? 18 : 14,
                      color: name.isEmpty
                          ? GreenWhite.onNight
                          : GreenWhite.onNightMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 20,
              color: GreenWhite.onNightMuted,
            ),
          ],
        ),
      ),
    ),
  );
}

/// The top of a bill as it will print, from what is typed in the boxes.
class BillTop extends StatelessWidget {
  const BillTop({
    super.key,
    required this.name,
    required this.address,
    required this.phone,
    required this.gstin,
  });

  final TextEditingController name;
  final TextEditingController address;
  final TextEditingController phone;
  final TextEditingController gstin;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([name, address, phone, gstin]),
    builder: (context, _) {
      final small = Theme.of(context).textTheme.bodySmall;
      Widget line(double width) => Container(
        width: width,
        height: 6,
        decoration: BoxDecoration(
          color: GreenWhite.line,
          borderRadius: BorderRadius.circular(3),
        ),
      );
      // A picture of the boxes below: said once, by the boxes.
      return ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: GreenWhite.line),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                name.text.trim(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final t in [
                address.text.trim(),
                phone.text.trim(),
                if (gstin.text.trim().isNotEmpty)
                  'GSTIN ${gstin.text.trim().toUpperCase()}',
              ])
                if (t.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(t, textAlign: TextAlign.center, style: small),
                  ),
              const Divider(height: 22, color: GreenWhite.line),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [line(120), line(44)],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [line(84), line(44)],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// The colours of a tile: the app's green, its soft green, or black.
enum TileTone { green, soft, black }

/// Settings' tiles, two in a row, each pair as tall as its taller one.
class SettingsTiles extends StatelessWidget {
  const SettingsTiles({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < tiles.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// One group of settings: its name, what is set now, and a large icon
/// running off the corner.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.tone,
    required this.onTap,
    this.now,
  });

  final IconData icon;
  final String title;
  final String? now;
  final TileTone tone;
  final VoidCallback onTap;

  /// Dark on the full green: white is too faint there for small words.
  static const _onGreen = Color(0xFF0B2404);
  static const _greenDeep = Color(0xFF2A9A0E);

  @override
  Widget build(BuildContext context) {
    final (back, words, quiet, mark) = switch (tone) {
      TileTone.green => (GreenWhite.green, _onGreen, _onGreen, _greenDeep),
      TileTone.soft => (
        GreenWhite.soft,
        GreenWhite.ink,
        GreenWhite.greenInk,
        GreenWhite.green,
      ),
      TileTone.black => (
        GreenWhite.night,
        GreenWhite.onNight,
        GreenWhite.onNightMuted,
        GreenWhite.green,
      ),
    };
    return PressDip(
      scale: 0.96,
      child: Semantics(
        container: true,
        button: true,
        child: Material(
          color: back,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: tone == TileTone.soft
                ? const BorderSide(color: GreenWhite.edge, width: 1.5)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                PositionedDirectional(
                  end: -10,
                  bottom: -12,
                  child: ExcludeSemantics(
                    child: Icon(icon, size: 74, color: mark),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 112,
                    minWidth: double.infinity,
                  ),
                  child: Padding(
                    // Room under the words, so they stay off the icon.
                    padding: const EdgeInsets.fromLTRB(15, 14, 12, 50),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: words,
                          ),
                        ),
                        if (now case final now?)
                          Text(
                            now,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: quiet,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
