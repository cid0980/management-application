import 'package:flutter/material.dart';

import '../../theme/green_white.dart';
import '../../widgets/field_help.dart';
import '../../widgets/page_top.dart';

/// THE PARTS THE SETTINGS PAGES SHARE (owner, 30 Dec 2026)
///
/// No boxes: a line under each row, the page's one figure big, and a small
/// picture of what the setting does.

/// On or off, with its icon: a line of the page, not a card.
class SwitchLine extends StatelessWidget {
  const SwitchLine({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.switchKey,
    this.help = '',
    this.sub,
  });

  final IconData? icon;
  final String title;

  /// What it is for, behind its "?".
  final String help;

  /// What it does now, in the shop's own state.
  final String? sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key? switchKey;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: kRowLine,
    child: help.isNotEmpty
        ? HelpSwitchRow(
            switchKey: switchKey,
            padding: const EdgeInsets.symmetric(vertical: 8),
            leading: icon == null ? null : LineIcon(icon!),
            title: title,
            titleStyle: kRowName,
            help: help,
            value: value,
            onChanged: onChanged,
          )
        : SwitchListTile(
            key: switchKey,
            contentPadding: EdgeInsets.zero,
            secondary: icon == null ? null : LineIcon(icon!),
            title: Text(title, style: kRowName),
            subtitle: sub == null ? null : Text(sub!, style: kRowSmall),
            value: value,
            onChanged: onChanged,
          ),
  );
}

/// The icon at the start of a row: the icon alone, no ground under it.
class LineIcon extends StatelessWidget {
  const LineIcon(this.icon, {super.key, this.color = GreenWhite.greenInk});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Icon(icon, size: 24, color: color);
}

/// The name over one part of a page, its "?" beside it.
class PartName extends StatelessWidget {
  const PartName(this.words, {super.key, this.help = ''});

  final String words;
  final String help;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 6),
    child: HelpTitle(
      text: words,
      help: help,
      size: 20,
      beside: true,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: GreenWhite.ink,
      ),
    ),
  );
}

/// A small drawn page with its paper's size in the corner.
class PaperSketch extends StatelessWidget {
  const PaperSketch(this.size, {super.key, this.width = 84});

  final String size;
  final double width;

  @override
  Widget build(BuildContext context) {
    Widget line(double part, Color color, double height) => Padding(
      padding: EdgeInsets.only(bottom: width * 0.07),
      child: FractionallySizedBox(
        widthFactor: part,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height),
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: width * 1.24,
        padding: EdgeInsets.all(width * 0.13),
        decoration: BoxDecoration(
          color: GreenWhite.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: GreenWhite.edge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(1, GreenWhite.green, 5),
            line(0.55, GreenWhite.green, 5),
            line(1, GreenWhite.night, 3),
            line(1, GreenWhite.night, 3),
            line(0.7, GreenWhite.night, 3),
            const Spacer(),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                size,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: GreenWhite.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two in a row, each pair as tall as its taller one; the last one alone
/// keeps its half.
class TwoInARow extends StatelessWidget {
  const TwoInARow({super.key, required this.children, this.gap = 12});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i += 2) ...[
        if (i > 0) SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: gap),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// A tile to pick: white with a green line, green when it is the one.
class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
    this.wide = false,
  });

  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  /// The whole width: the icon beside the words.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final words = Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: on ? GreenWhite.onGreen : GreenWhite.ink,
      ),
    );
    final mark = Icon(
      icon,
      size: 26,
      color: on ? GreenWhite.onGreen : GreenWhite.greenInk,
    );
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? GreenWhite.green : GreenWhite.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: on ? GreenWhite.green : GreenWhite.edge),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: wide
                ? Row(
                    children: [
                      mark,
                      const SizedBox(width: 14),
                      Expanded(child: words),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [mark, const SizedBox(height: 14), words],
                  ),
          ),
        ),
      ),
    );
  }
}
