import 'big_box.dart';
import 'rise_in.dart';
import 'new_option.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/value_labels.dart';

import '../../domain/settings/option_set.dart';
import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/forest.dart';
import '../theme/green_white.dart';
import 'fact_icons.dart';
import '../theme/form_look.dart';
import '../theme/label_above_border.dart' show boxIcon;
import 'field_help.dart' show HelpAbove;

/// THE SHOP'S BUILDING BLOCKS
///
/// The few shapes every page is made of, so a list, a record and a form look
/// like one app: the navy search block under the top bar, a status pill, the
/// row of counted tabs, and the labelled card that reads like a paper job
/// card. Colours come from the theme; meaning colours from `ShopColors`.

/// The navy block under a page's top bar, holding its search box — the same
/// shape as Home's. [onScan] puts a scan button at the end of the box.
/// WHAT WAS TYPED IN EACH LIST'S SEARCH BOX, KEPT FOR THE SESSION
///
/// Open a result from a search and come back: the list is rebuilt, and an
/// empty box meant typing the same words again every time. A list that gives
/// its search box a memory key finds its words here when it comes back. Kept
/// in memory until the app is closed, never on disk.
class SearchMemory {
  SearchMemory._();

  static final Map<String, String> _words = {};

  static String read(String? key) => key == null ? '' : _words[key] ?? '';

  static void write(String? key, String text) {
    if (key == null) return;
    if (text.isEmpty) {
      _words.remove(key);
    } else {
      _words[key] = text;
    }
  }

  /// The filter picked on a list, kept the same way: come back and it is
  /// still picked. Only what a person tapped is kept, not what a Home tile
  /// opened the list on.
  static T filter<T extends Enum>(String key, List<T> all, T first) =>
      all.where((t) => t.name == _words['$key:filter']).firstOrNull ?? first;

  static String? filterName(String key) => _words['$key:filter'];

  static void keepFilter(String key, String name) =>
      _words['$key:filter'] = name;

  static final Map<String, double> _places = {};

  /// How far down the page at an address was left (keep_place.dart).
  static double placeOf(String page) => _places[page] ?? 0;

  static void keepPlace(String page, double pixels) =>
      _places[page] = pixels < 0 ? 0 : pixels;

  /// Forget everything (a different person signed in).
  static void clear() {
    _words.clear();
    _places.clear();
  }
}

class NavySearchBlock extends StatefulWidget {
  const NavySearchBlock({
    super.key,
    required this.hint,
    required this.onChanged,
    this.onScan,
    this.trailing,
    this.fieldKey,
    this.memoryKey,
    this.clearable = false,
    this.inside,
  });

  /// A small button at the end of the box itself: whose tasks to show.
  final Widget? inside;

  /// The X that wipes the box, for one whose words are not remembered.
  final bool clearable;

  /// Names this list's words in [SearchMemory]: they are put back in the box
  /// when the list is opened again, and the list reads them with
  /// [SearchMemory.read] for its own first build.
  final String? memoryKey;

  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onScan;

  /// Something after the box, on the navy: a help button, a filter.
  final Widget? trailing;
  final Key? fieldKey;

  @override
  State<NavySearchBlock> createState() => _NavySearchBlockState();
}

class _NavySearchBlockState extends State<NavySearchBlock> {
  late final TextEditingController _text = TextEditingController(
    text: SearchMemory.read(widget.memoryKey),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed(String v) {
    SearchMemory.write(widget.memoryKey, v);
    widget.onChanged(v);
  }

  /// The X that wipes the words (only when there are some), then [inside].
  Widget? _atTheEnd() {
    final wipe =
        (widget.memoryKey == null && !widget.clearable) || _text.text.isEmpty
        ? null
        : IconButton(
            key: const Key('search-clear'),
            icon: const Icon(SolarIconsOutline.closeCircle),
            onPressed: () {
              _text.clear();
              _changed('');
              setState(() {});
            },
          );
    final inside = widget.inside;
    if (inside == null) return wipe;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?wipe,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: inside,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onScan = widget.onScan;
    final trailing = widget.trailing;
    // The search row of Mobiles, Repairs and Sales on every list: a round
    // white box with a thin line, the scan button a green circle beside it
    // (owner, 2026-12-19).
    return ColoredBox(
      color: GreenWhite.page,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: widget.fieldKey,
                controller: _text,
                onChanged: (v) {
                  _changed(v);
                  setState(() {});
                },
                textInputAction: TextInputAction.search,
                style: theme.textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintMaxLines: 1,
                  prefixIcon: const Icon(
                    SolarIconsOutline.magnifier,
                    color: GreenWhite.inkMuted,
                  ),
                  filled: true,
                  fillColor: GreenWhite.surface,
                  // A remembered search needs an easy way to wipe it.
                  suffixIcon: _atTheEnd(),
                  border: _line,
                  enabledBorder: _line,
                  focusedBorder: _focused,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (onScan != null) ...[
              const SizedBox(width: 8),
              Tooltip(
                message: context.l10n.tabScan,
                child: Material(
                  color: GreenWhite.green,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onScan,
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        SolarIconsOutline.scanner,
                        color: GreenWhite.onGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: 4),
              IconTheme(
                data: const IconThemeData(color: GreenWhite.ink),
                child: trailing,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static final _line = OutlineInputBorder(
    borderRadius: BorderRadius.circular(24),
    borderSide: const BorderSide(color: GreenWhite.line),
  );

  static final _focused = OutlineInputBorder(
    borderRadius: BorderRadius.circular(24),
    borderSide: const BorderSide(color: GreenWhite.green, width: 2),
  );
}

/// A small rounded label: a status, a grade, "2 days late". Strong words on a
/// soft background of the same colour, with an optional icon.
class StatusPill extends StatelessWidget {
  const StatusPill(
    this.text, {
    super.key,
    required this.color,
    required this.soft,
    this.icon,
  });

  final String text;
  final Color color;
  final Color soft;
  final IconData? icon;

  @override
  // The boards' pill: 11/600, a little air either side.
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: soft,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One counted tab in a row of them: a dot, the name, how many. The picked
/// one is filled with its colour.
class CountChip extends StatelessWidget {
  const CountChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.color,
    this.greenWhite = false,
  });

  /// The green and white look (Mobiles, Repairs, Sales); forest otherwise.
  final bool greenWhite;

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  /// The meaning colour; navy when the tab has none (Open, All).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.look.brand;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        // The picked tab is dark forest whatever it means (the design,
        // 2026-12-08); its dot keeps the meaning colour.
        // Inside the white bar (as Mobiles): a pale fill, no outline.
        color: greenWhite
            ? (selected ? GreenWhite.green : GreenWhite.surfaceMuted)
            : (selected ? context.look.brand : Forest.surfaceMuted),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          // Board Repairs-page-A / Sales-A: 34 high, the count plain and
          // lighter after the name; the meaning dot only on a tab not picked.
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (color != null && !selected) ...[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: greenWhite ? FontWeight.w700 : FontWeight.w600,
                    color: greenWhite
                        ? (selected ? GreenWhite.onGreen : GreenWhite.ink)
                        : (selected ? const Color(0xFFF4F7F2) : AppTheme.text),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? (greenWhite
                                ? GreenWhite.onGreen.withValues(alpha: 0.85)
                                : const Color(0xFFB8C4BB))
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A sideways-scrolling row of [CountChip]s, in one rounded white bar
/// like the Mobiles page's tabs (owner, 2026-12-09: the house style for
/// filters).
class ChipRow extends StatelessWidget {
  const ChipRow({
    super.key,
    required this.children,
    this.padding,
    this.greenWhite = false,
  });

  /// A thin outline, for a page that is white too.
  final bool greenWhite;

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Forest.surface,
      border: greenWhite ? Border.all(color: GreenWhite.line) : null,
      borderRadius: BorderRadius.circular(22),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              c,
            ],
          ],
        ),
      ),
    ),
  );
}

/// A card of label / value rows with a title — a record read like a paper
/// job card. Rows whose value is empty are left out.
class FactsCard extends StatelessWidget {
  const FactsCard({
    super.key,
    required this.title,
    required this.rows,
    this.trailing,
    this.footer,
    this.icon,
  });

  /// Shown before the title: what the card is about at a glance.
  final IconData? icon;
  final String title;
  final List<FactRow> rows;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = rows.where((r) => !r.isEmpty).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 4),
            ..._rows(context, shown),
            if (footer != null) ...[const SizedBox(height: 6), footer!],
          ],
        ),
      ),
    );
  }
}

/// HOW A CARD OF FACTS IS LAID OUT — ONE RULE, SO NO TWO ROWS EVER DISAGREE
///
/// A card that holds **facts about a thing** (a name, a brand, an IMEI, a
/// colour) shows every row the same way: the icon in its soft square, the
/// label small and grey above, the value under it at full width. A value can
/// never collide with its label, a long IMEI has the whole line, and the
/// icon never has to carry the meaning alone (a "person" icon on a product's
/// name, a "chip" on its variant, were misread before). Short values go two
/// to a line.
///
/// A card with **amounts** (paid, cost, total) keeps the ledger look: the
/// words on the left, the figure on the right ([_row]).
List<Widget> _rows(BuildContext context, List<FactRow> rows) {
  final l = context.l10n;
  final facts = rows.any(
    (r) => r.child == null && factIcon(l, r.label) != null,
  );
  if (!facts) return [for (final r in rows) _row(context, r)];
  // Half a line would break a long value in two: those have the line to
  // themselves.
  bool short(FactRow r) =>
      r.child == null &&
      r.label.trim().isNotEmpty &&
      // Two to a line only when both fit on one line each (a model like
      // "Redmi Note 13" broke in two at 14).
      r.value!.trim().length <= 10 &&
      !r.value!.contains(RegExp(r'\d{9,}'));
  final out = <Widget>[];
  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    if (short(r) && i + 1 < rows.length && short(rows[i + 1])) {
      out.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _stackedRow(context, r)),
            const SizedBox(width: 10),
            Expanded(child: _stackedRow(context, rows[i + 1])),
          ],
        ),
      );
      i++;
    } else {
      out.add(_stackedRow(context, r));
    }
  }
  return out;
}

/// One fact in a card of facts: icon square, small label, value beneath.
Widget _stackedRow(BuildContext context, FactRow r) {
  final theme = Theme.of(context);
  final l = context.l10n;
  final icon =
      r.icon ??
      factIcon(l, r.label) ??
      factLabelIcon(l, r.label) ??
      SolarIconsOutline.document;
  final isCode = r.label == 'IMEI' || r.label == l.imei2 || r.label == 'SKU';
  final text = r.value == null
      ? null
      : Text(
          r.value!,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: r.color,
            fontWeight: r.bold ? FontWeight.w700 : FontWeight.w600,
            // Digits of equal width, so two IMEIs line up and read evenly.
            fontFeatures: isCode ? const [FontFeature.tabularFigures()] : null,
            letterSpacing: isCode ? 0.4 : null,
          ),
        );
  // A code is never broken across two lines (a number split in the middle
  // reads as two numbers): on a narrow phone or with big text it shrinks to
  // fit its line instead.
  final value =
      r.child ??
      (isCode
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: text,
            )
          : text!);
  return Semantics(
    label: r.label,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FactIcon(icon, meaning: r.label),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r.child == null && r.label.trim().isNotEmpty)
                  Text(
                    r.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                      height: 1.2,
                    ),
                  ),
                if (r.child == null && r.label.trim().isNotEmpty)
                  const SizedBox(height: 2),
                value,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// One fact: its icon and the value when the icon says what it is
/// ("📞 98765 43210"); its words and the value otherwise ("Paid to seller
/// ₹14,500").
Widget _row(BuildContext context, FactRow r) {
  final theme = Theme.of(context);
  final icon = r.icon ?? factIcon(context.l10n, r.label);
  final value =
      r.child ??
      Text(
        r.value!,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: r.color,
          fontWeight: r.bold ? FontWeight.w700 : FontWeight.w600,
        ),
      );
  if (icon != null) {
    return Semantics(
      label: r.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            FactIcon(icon, meaning: r.label),
            const SizedBox(width: 12),
            Expanded(child: value),
          ],
        ),
      ),
    );
  }
  // No label (a note, a free text): the text takes the whole width, from
  // the left, instead of the right half of the card (report 3 #7).
  if (r.label.trim().isEmpty) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(width: double.infinity, child: value),
    );
  }
  final labelIcon = factLabelIcon(context.l10n, r.label);
  final labelStyle = theme.textTheme.bodyMedium?.copyWith(
    color: AppTheme.textSecondary,
    fontSize: 15,
  );
  // A value too long to sit beside its label goes under it, at full width,
  // instead of breaking into a narrow column ("30/11/2026, 9:17" / "PM",
  // report 2 #17).
  final text = r.value;
  if (text != null) {
    return LayoutBuilder(
      builder: (context, box) {
        final direction = Directionality.of(context);
        final scaler = MediaQuery.textScalerOf(context);
        double widthOf(String t, TextStyle? st) {
          final p = TextPainter(
            text: TextSpan(
              text: t,
              style: DefaultTextStyle.of(context).style.merge(st),
            ),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final w = p.width;
          p.dispose();
          return w;
        }

        final need =
            (labelIcon == null ? 0 : 30) +
            widthOf(r.label, labelStyle) +
            12 +
            widthOf(
              text,
              theme.textTheme.bodyLarge?.copyWith(
                fontWeight: r.bold ? FontWeight.w700 : FontWeight.w600,
              ),
            );
        if (!box.maxWidth.isFinite || need <= box.maxWidth) {
          return _besideRow(r, labelIcon, labelStyle, value);
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (labelIcon != null) ...[
                    Icon(labelIcon, size: 20, color: AppTheme.textSecondary),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: Text(r.label, style: labelStyle)),
                ],
              ),
              const SizedBox(height: 2),
              value,
            ],
          ),
        );
      },
    );
  }
  return _besideRow(r, labelIcon, labelStyle, value);
}

Widget _besideRow(
  FactRow r,
  IconData? labelIcon,
  TextStyle? labelStyle,
  Widget value,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: labelIcon == null
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        // Icon and words: the icon finds the row, the words name it.
        if (labelIcon != null) ...[
          Icon(labelIcon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
        ],
        Expanded(child: Text(r.label, style: labelStyle)),
        const SizedBox(width: 12),
        Flexible(
          child: Align(alignment: Alignment.centerRight, child: value),
        ),
      ],
    ),
  );
}

class FactRow {
  const FactRow(
    this.label,
    this.value, {
    this.color,
    this.bold = false,
    this.icon,
  }) : child = null;
  const FactRow.widget(this.label, Widget this.child, {this.icon})
    : value = null,
      color = null,
      bold = false;

  /// Overrides the icon from the table (fact_icons.dart).
  final IconData? icon;
  final String label;
  final String? value;
  final Widget? child;
  final Color? color;
  final bool bold;

  bool get isEmpty => child == null && (value == null || value!.trim().isEmpty);
}

/// A titled card of facts from a map of label → value, the one way every
/// details page lists what a record is.
///
/// - An empty value is **left out** (a brand nobody typed is not a fact).
/// - A value of exactly one space marks a row that **is its own label** (a
///   complaint, a repair line): the words alone, with [ownLabelIcon].
class FactBlock extends StatelessWidget {
  const FactBlock(
    this.title,
    this.rows, {
    super.key,
    this.icon,
    this.ownLabelIcon = SolarIconsOutline.dangerCircle,
  });

  final String title;
  final Map<String, String> rows;
  final IconData? icon;
  final IconData ownLabelIcon;

  @override
  Widget build(BuildContext context) => FactsCard(
    icon: icon,
    title: title,
    rows: [
      for (final e in rows.entries)
        if (e.value.isNotEmpty)
          e.value.trim().isEmpty
              ? FactRow.widget(
                  e.key,
                  Text(
                    e.key,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: ownLabelIcon,
                )
              : FactRow(e.key, e.value),
    ],
  );
}

/// THE LIST OF CARDS ON EVERY DETAILS PAGE: ONE GAP BETWEEN ALL OF THEM
///
/// Each card used to pad itself (12 above, 8 below, none at all), so some
/// touched and some floated. Here the page lists its cards and this puts the
/// same [gap] between each pair; a card never pads itself. Hand-made spacers
/// (`SizedBox(height: …)` with nothing in it) are ignored, except a last one,
/// which stays as the room left for the bottom bar.
class DetailList extends StatelessWidget {
  const DetailList({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(16),
    this.gap = 12,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final double gap;

  static bool _spacer(Widget w) => w is SizedBox && w.child == null;

  @override
  Widget build(BuildContext context) {
    var bottom = padding.bottom;
    final kept = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      final w = children[i];
      if (_spacer(w)) {
        if (i == children.length - 1) {
          bottom += (w as SizedBox).height ?? 0;
        }
        continue;
      }
      kept.add(w);
    }
    return ListView(
      padding: padding.copyWith(bottom: bottom),
      children: [
        for (var i = 0; i < kept.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          // Each card rises in as the page opens (rise_in.dart).
          rise(kept[i]),
        ],
      ],
    );
  }
}

/// "Add another …" under a list, or alone: one full-width outlined button
/// with a plus. Before, it was a small text link floating inside an otherwise
/// empty card. Used for another phone on the same visit, another phone from
/// the same seller.
class AddAnotherButton extends StatelessWidget {
  const AddAnotherButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.quiet = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Something few need ("Add another ID proof"): green words with no
  /// border around them (owner, 2026-12-21).
  final bool quiet;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(SolarIconsOutline.addCircle, size: 20),
      label: Text(label, textAlign: TextAlign.center),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: quiet ? BorderSide.none : null,
        foregroundColor: quiet ? context.look.accentInk : null,
        backgroundColor: quiet ? Colors.transparent : null,
        textStyle: quiet ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
    ),
  );
}

/// A group's name inside a form: small and bold like a field's name, with
/// no line after it (the boards, 2026-12-08).
class FormSection extends StatelessWidget {
  const FormSection(this.title, {super.key, this.required = false});

  final String title;

  /// Something in this section must be filled to save: a red * after it.
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 6),
    // The * is part of the title, so when a long title wraps (Tamil,
    // Hindi) it stays after the last word (FM #58).
    child: Text.rich(
      TextSpan(
        text: title,
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.text,
      ),
    ),
  );
}

/// A titled card holding a short list of linked rows — a customer's repairs,
/// bills, enquiries. Says [empty] instead of showing nothing.
class ListSection extends StatelessWidget {
  const ListSection({
    super.key,
    required this.title,
    required this.children,
    required this.empty,
    this.countText,
  });

  final String title;
  final List<Widget> children;
  final String empty;

  /// What the badge beside the title says; the number of rows when null.
  /// "1 · 11 cancelled" when some rows do not count (report 3 #7).
  final String? countText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (children.isNotEmpty)
                    Text(
                      countText ?? '${children.length}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (children.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Text(
                  empty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              )
            else
              for (final (i, c) in children.indexed) ...[
                if (i > 0) const Divider(height: 1, indent: 16),
                c,
              ],
          ],
        ),
      ),
    );
  }
}

/// The top of a record page: its state as pills, then what it is in big
/// words, and an optional line under it.
class RecordTitleCard extends StatelessWidget {
  const RecordTitleCard({
    super.key,
    required this.title,
    this.pills = const [],
    this.subtitle,
  });

  final String title;
  final List<Widget> pills;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (pills.isNotEmpty) ...[
              Wrap(spacing: 6, runSpacing: 6, children: pills),
              const SizedBox(height: 10),
            ],
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A sideways row of more choices than this gets a find box over it, so a
/// long list (brands, suppliers, the shop's issues) is typed into, not
/// scrolled through (owner, 2026-12-21). Short fixed rows (Cash / UPI /
/// Card, Yes / No) never have one.
const int kFindOver = 8;

/// [values] that hold [key] (already [normalizeOption]ed): those that start
/// with it first, then those that have it anywhere. [labelOf] is the words
/// shown for a value, when they are not the value itself (a built-in value
/// in the phone's language): either one matching is enough.
List<String> narrowChoices(
  Iterable<String> values,
  String key, {
  String Function(String value)? labelOf,
}) {
  final starts = <String>[];
  final inside = <String>[];
  for (final v in values) {
    final words = [
      normalizeOption(v),
      if (labelOf != null) normalizeOption(labelOf(v)),
    ];
    if (words.any((w) => w.startsWith(key))) {
      starts.add(v);
    } else if (words.any((w) => w.contains(key))) {
      inside.add(v);
    }
  }
  return [...starts, ...inside];
}

/// THE FIND BOX OVER A LONG ROW
///
/// A small box over a row of choices; what is typed in it narrows the row
/// (any case, anywhere in the words). The row is built by [builder] with
/// what is in the box and a way to empty it (after a pick, as the issues'
/// find box does). Used by [PickRow], [ToggleRow] and [ChoiceRow] when the
/// row is long, so every screen has it.
class FindAbove extends StatefulWidget {
  const FindAbove({super.key, required this.builder, this.boxKey});

  final Widget Function(BuildContext context, String find, VoidCallback clear)
  builder;

  /// The box's key, for tests: `<prefix>-find`, like the issues' box.
  final Key? boxKey;

  @override
  State<FindAbove> createState() => _FindAboveState();
}

class _FindAboveState extends State<FindAbove> {
  final _find = TextEditingController();

  @override
  void initState() {
    super.initState();
    _find.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _find.removeListener(_changed);
    _find.dispose();
    super.dispose();
  }

  void _clear() {
    if (mounted && _find.text.isNotEmpty) _find.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BigBox(
        controller: _find,
        child: TextField(
          key: widget.boxKey,
          controller: _find,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: context.l10n.faultsFindInList,
            prefixIcon: boxIcon(
              const Icon(SolarIconsOutline.magnifier, size: 20),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      widget.builder(context, _find.text, _clear),
    ],
  );
}

/// THE PICK ROW
///
/// The shop's own choices in one line under a text box, scrolled sideways —
/// brand, model, RAM, storage, colour, supplier. Every form picks this way, so
/// a choice never spreads into a block of bubbles and the box stays typeable:
/// something the shop has never had is typed and joins the list.
///
/// Typing narrows the row, what starts with the typing first. When the box
/// holds one of the choices, the whole row is back with that one marked, so a
/// wrong tap is put right with one more tap. A tap on the marked one gives
/// [onPicked] an empty value: nothing picked. A pick made while typing in the
/// box above moves on to the next box. [onAdd] puts "+ Add …" at the end
/// for something typed that is not on the list.
///
/// Keys, for tests: `option-<keyPrefix>-<value>` and `create-<keyPrefix>`.
class PickRow extends StatelessWidget {
  const PickRow({
    super.key,
    required this.values,
    required this.onPicked,
    this.typed,
    this.keyPrefix,
    this.leadingOf,
    this.addLabel,
    this.onAdd,
    this.onNew,
    this.similarWords = false,
    this.wrap = false,
    this.first,
    this.findBox,
  });

  /// A find box of the row's own over it, for a long list (more than
  /// [kFindOver] choices). Left null, it is there when the caller has no box
  /// of its own ([typed] not given). True: there too when [typed] is only
  /// the picked value, not a box (a supplier, a lock). False: never.
  final bool? findBox;

  /// An answer that is not on the list, before the choices ("Not sure").
  final Widget? first;

  /// Every choice in sight, on as many lines as it takes, "New" last (the
  /// boards' short lists: lock, accessories). Long lists scroll sideways.
  final bool wrap;

  /// In the order they are offered: most used, or by name/size.
  final List<String> values;
  final ValueChanged<String> onPicked;

  /// Whether sharing a word makes a new value "close to" an old one (true for
  /// complaints and the like; false for brands, colours and sizes).
  final bool similarWords;

  /// "+ Add …" and "+ New" both go through the one check: a value that is
  /// close to one on the list asks first (fix prompt, after build 119).
  Future<void> _add(
    BuildContext context,
    String? typedValue, {
    VoidCallback? clear,
  }) async {
    final r = await askNewOption(
      context,
      existing: values,
      sharedWords: similarWords,
      typed: typedValue,
    );
    if (r == null) return;
    clear?.call();
    if (r.isNew) {
      onAdd!(r.value);
    } else {
      onPicked(r.value);
    }
  }

  /// From the box being typed in to the next box below it on the same page,
  /// as the keyboard's Next would (past the chips and buttons in between).
  /// Not typing: nothing moves.
  static void _toNextBox(String picked) {
    // A text box's own node is the one its EditableText holds.
    bool isBox(FocusNode n) =>
        n.context?.findAncestorWidgetOfExactType<EditableText>()?.focusNode ==
        n;

    final start = FocusManager.instance.primaryFocus;
    if (start == null || !isBox(start)) return;
    // After the pick has been drawn: the next box may only open once this
    // one is filled (a model waits for its brand).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FocusManager.instance.primaryFocus != start) return;
      // Only from the box that now holds the pick: typing in another box
      // and tapping a chip further up leaves the cursor where it is.
      final holds = start.context
          ?.findAncestorWidgetOfExactType<EditableText>()
          ?.controller
          .text;
      if (normalizeOption(holds ?? '') != normalizeOption(picked)) return;
      final page = Scrollable.maybeOf(start.context!);
      final from = start.rect;
      final below =
          [
            for (final n
                in start.nearestScope?.traversalDescendants ?? <FocusNode>[])
              if (n != start &&
                  isBox(n) &&
                  Scrollable.maybeOf(n.context!) == page &&
                  n.rect.top > from.top + 1)
                n,
          ]..sort((a, b) {
            final byTop = a.rect.top.compareTo(b.rect.top);
            return byTop != 0 ? byTop : a.rect.left.compareTo(b.rect.left);
          });
      if (below.isEmpty) return;
      // Focused, the box brings itself into sight (and Buy phone moves the
      // box being typed in to the top).
      below.first.requestFocus();
    });
  }

  /// What is in the box now (null: the row has no box over it).
  final String? typed;
  final String? keyPrefix;

  /// A small mark before a choice — a colour's dot.
  final Widget Function(String value)? leadingOf;
  final String Function(String typed)? addLabel;
  final ValueChanged<String>? onAdd;

  /// "+ New" with nothing typed: opens a form of the caller's own (a
  /// supplier, an outside person) in place of the one box for a name.
  final VoidCallback? onNew;

  @override
  Widget build(BuildContext context) {
    if ((findBox ?? typed == null) && values.length > kFindOver) {
      return FindAbove(
        boxKey: keyPrefix == null ? null : Key('$keyPrefix-find'),
        builder: (context, find, clear) =>
            _row(context, find: find, clear: clear),
      );
    }
    // Under a box: a tap on the row counts as inside the box, so the
    // keyboard stays and a pick can move on to the next box (R-10).
    if (typed != null && findBox != true) {
      return TextFieldTapRegion(child: _row(context));
    }
    return _row(context);
  }

  /// The row, narrowed by [find] (its own find box) when that holds words.
  Widget _row(BuildContext context, {String find = '', VoidCallback? clear}) {
    final box = typed ?? '';
    final key = normalizeOption(box);
    String? picked;
    for (final v in values) {
      if (normalizeOption(v) == key) picked = v;
    }
    final found = normalizeOption(find);
    final List<String> shown;
    if (found.isNotEmpty) {
      // The picked one stays in sight, whatever is being looked for.
      shown = [
        ?picked,
        ...narrowChoices(
          [
            for (final v in values)
              if (v != picked) v,
          ],
          found,
          labelOf: (v) => shopValue(context, v),
        ),
      ];
    } else if (key.isEmpty || picked != null) {
      shown = values;
    } else {
      shown = narrowChoices(values, key);
    }
    // What "+ Add …" would add: the find box's words, else the caller's box.
    final adding = found.isNotEmpty ? find.trim() : box.trim();
    final addKey = found.isNotEmpty ? found : key;
    final canAdd =
        onAdd != null &&
        addLabel != null &&
        addKey.isNotEmpty &&
        !values.any((v) => normalizeOption(v) == addKey);
    // A "+ New" chip at the end whenever "+ Add …" is not shown, so a new
    // model or colour can always be added from the form, with the box empty
    // or filled (fix prompt 108, B9; 113, A6).
    final canNew = onAdd != null && !canAdd;
    if (shown.isEmpty && !canAdd && !canNew && first == null) {
      return const SizedBox(height: 4);
    }
    final prefix = keyPrefix;
    final scheme = Theme.of(context).colorScheme;
    final newChip = canNew
        ? NewChip(
            key: prefix == null ? null : Key('new-$prefix'),
            label: context.l10n.pickNew,
            onPressed: onNew ?? () => _add(context, null, clear: clear),
          )
        : null;
    final addChip = canAdd
        ? NewChip(
            key: prefix == null ? null : Key('create-$prefix'),
            label: addLabel!(adding),
            onPressed: () => _add(context, adding, clear: clear),
          )
        : null;
    final chips = [
      for (final v in shown)
        ChoiceChip(
          key: prefix == null ? null : Key('option-$prefix-$v'),
          // Built-in values in the phone's language (FM #24).
          label: Text(shopValue(context, v)),
          avatar: leadingOf?.call(v),
          showCheckmark: false,
          selected: v == picked,
          // The picked one in forest, as a filled button reads.
          selectedColor: scheme.primary,
          side: v == picked ? BorderSide(color: scheme.primary) : null,
          labelStyle: v == picked
              ? TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w600)
              : null,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onSelected: (_) {
            clear?.call();
            // R-10 (owner, 2026-12-21), every form: a tap on the one already
            // picked takes it off again.
            if (v == picked) {
              onPicked('');
              return;
            }
            onPicked(v);
            // Picked while typing in the box above: on to the next box, as
            // the keyboard's Next would.
            if (typed != null && findBox != true && clear == null) {
              _toNextBox(v);
            }
          },
        ),
    ];
    if (wrap) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [?first, ...chips, ?addChip, ?newChip],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 36,
        // A faded right edge while more is hidden (#23).
        child: EdgeFade(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // Every chip is built (not only those on screen): each must be
            // findable and tappable, and a row is dozens of chips.
            child: Row(
              children: [
                if (first case final first?) ...[
                  first,
                  const SizedBox(width: 6),
                ],
                // At the front, where it is seen: at the end of a long row it
                // was off the screen.
                if (newChip != null) ...[newChip, const SizedBox(width: 6)],
                for (final c in chips)
                  Padding(padding: const EdgeInsets.only(right: 6), child: c),
                if (addChip != null) ...[addChip, const SizedBox(width: 6)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Several picks in one sideways row — a repair's complaints, what was left
/// with the phone. Picked ones turn navy and come first, so what is picked is
/// always in sight; [typed] narrows the rest. The [PickRow] for lists where
/// more than one can be true.
///
/// Keys, for tests: `option-<keyPrefix>-<value>`.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.values,
    required this.picked,
    required this.onToggle,
    this.typed,
    this.keyPrefix,
    this.onAdd,
    this.similarWords = true,
    this.wrap = false,
    this.findBox,
  });

  /// A find box of the row's own over it, for a long list (more than
  /// [kFindOver] choices). Left null, it is there when the caller has no box
  /// of its own ([typed] not given); false: never.
  final bool? findBox;

  /// Every choice in sight on as many lines as it takes, "New" last (the
  /// boards: what was left with the phone, the issues).
  final bool wrap;

  final List<String> values;
  final Set<String> picked;
  final void Function(String value, bool on) onToggle;

  /// What is in the caller's box now (null: the row has no box over it).
  final String? typed;
  final String? keyPrefix;

  /// A new value for the list (filed by the caller, and picked). "+ New" at
  /// the end of the row, and "+ Add …" for what is typed and not on the list.
  final ValueChanged<String>? onAdd;

  /// Close means sharing a word too ("Battery dropping" ~ "Battery drain").
  final bool similarWords;

  Future<void> _add(
    BuildContext context,
    String? typedValue, {
    VoidCallback? clear,
  }) async {
    final r = await askNewOption(
      context,
      existing: values,
      sharedWords: similarWords,
      typed: typedValue,
    );
    if (r == null) return;
    clear?.call();
    if (r.isNew) {
      onAdd!(r.value);
    } else {
      onToggle(r.value, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if ((findBox ?? typed == null) && values.length > kFindOver) {
      return FindAbove(
        boxKey: keyPrefix == null ? null : Key('$keyPrefix-find'),
        builder: (context, find, clear) =>
            _row(context, find: find, clear: clear),
      );
    }
    return _row(context);
  }

  /// The row, narrowed by [find] (its own find box) when that holds words.
  Widget _row(BuildContext context, {String find = '', VoidCallback? clear}) {
    final own = find.trim().isNotEmpty;
    final typed = own ? find : this.typed ?? '';
    final key = normalizeOption(typed);
    final rest = [
      for (final v in values)
        if (!picked.contains(v)) v,
    ];
    // What is picked is always in sight; the rest narrows to what is typed.
    final shown = [
      ...values.where(picked.contains),
      ...(key.isEmpty
          ? rest
          : narrowChoices(
              rest,
              key,
              labelOf: own ? (v) => shopValue(context, v) : null,
            )),
    ];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Typed, and not on the list: "+ Add …" for it; otherwise "+ New".
    final typedNew =
        onAdd != null &&
        key.isNotEmpty &&
        !values.any((v) => normalizeOption(v) == key);
    final canNew = onAdd != null && !typedNew;
    if (shown.isEmpty && !typedNew && !canNew) {
      return const SizedBox(height: 4);
    }
    final prefix = keyPrefix;
    final newChip = canNew
        ? NewChip(
            key: prefix == null ? null : Key('new-$prefix'),
            label: context.l10n.pickNew,
            onPressed: () => _add(context, null, clear: clear),
          )
        : null;
    // What is typed and not on the list: after the matches, so finding an
    // issue is not pushed aside by "+ Add …".
    final addChip = typedNew
        ? NewChip(
            key: prefix == null ? null : Key('create-$prefix'),
            label: context.l10n.addOptionNamed(typed.trim()),
            onPressed: () => _add(context, typed.trim(), clear: clear),
          )
        : null;
    final chips = [
      for (final v in shown)
        FilterChip(
          key: prefix == null ? null : Key('option-$prefix-$v'),
          // Built-in values in the phone's language (FM #24).
          label: Text(shopValue(context, v)),
          selected: picked.contains(v),
          selectedColor: scheme.primary,
          checkmarkColor: scheme.onPrimary,
          side: picked.contains(v) ? BorderSide(color: scheme.primary) : null,
          labelStyle: picked.contains(v)
              ? TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w600)
              : null,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onSelected: (on) {
            if (on) clear?.call();
            onToggle(v, on);
          },
        ),
    ];
    if (wrap) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [...chips, ?addChip, ?newChip],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 36,
        // A faded right edge while more is hidden (#23).
        child: EdgeFade(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // Every chip is built (not only those on screen): each must be
            // findable and tappable, and a row is dozens of chips.
            child: Row(
              children: [
                // "New" right after what is picked, before the rest: at the
                // end of a long row it was off the screen.
                if (newChip != null) ...[newChip, const SizedBox(width: 6)],
                for (final c in chips)
                  Padding(padding: const EdgeInsets.only(right: 6), child: c),
                if (addChip != null) ...[addChip, const SizedBox(width: 6)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The red * after something that must be filled before saving.
class RequiredMark extends StatelessWidget {
  const RequiredMark({super.key});

  @override
  Widget build(BuildContext context) => Text(
    ' *',
    style: TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// A field's label, with the red * when it must be filled to save. Use as
/// `InputDecoration(label: FieldLabel('Brand', required: true))`.
///
/// The words stay a Text of their own, so a field is still found by them.
class FieldLabel extends StatelessWidget {
  const FieldLabel(
    this.text, {
    super.key,
    this.required = false,
    this.mark,
    this.lift = false,
  });

  final String text;
  final bool required;

  /// Stands clear of the box under it (Buy phone; owner, 2026-12-19). Always
  /// so inside a [HelpAbove].
  final bool lift;

  /// Something small after the name ("Measured").
  final Widget? mark;

  @override
  Widget build(BuildContext context) {
    final label = !required && mark == null
        ? Text(text)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
              if (required) const RequiredMark(),
              if (mark case final m?) Flexible(child: m),
            ],
          );
    // In a field the theme sizes it; on its own, above a picker, it is the
    // boards' small bold name.
    if (context.findAncestorWidgetOfExactType<InputDecorator>() != null) {
      // The boards start the name at the box's left edge, not at the typed
      // words' (owner, 2026-12-14). Drawn at 3/4 size, so 15 on screen is
      // 20 here.
      final over = context.findAncestorWidgetOfExactType<HelpAbove>();
      final marked = over != null;
      final named = !marked
          ? label
          // Its (i) sits at the end of this line: a long name is drawn a
          // little smaller, never cut ("Estimate quot...").
          : Padding(
              padding: EdgeInsetsDirectional.only(
                // And the count before the (i), where there is one.
                end: over.count == null ? 36 : 92,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: DefaultTextStyle.merge(maxLines: 1, child: label),
              ),
            );
      // 8 here is 6 on screen.
      return Transform.translate(
        offset: Offset(-20, lift || marked ? -8 : 0),
        child: named,
      );
    }
    return DefaultTextStyle.merge(
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.text,
      ),
      child: label,
    );
  }
}

/// A ROW IN A PICKER THAT LOOKS LIKE SOMETHING TO TAP
///
/// A bordered card with an icon, the name, the price in bold and an "Add"
/// button — not a line of text that reads like a list of rules. A row that
/// cannot be picked has no button, is greyed, and [subtitle] says why.
class PickTile extends StatelessWidget {
  const PickTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.price,
    this.onTap,
    this.actionLabel,
    this.actionIcon,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? price;

  /// The button's words and icon: "Add" with a plus unless given (a repair
  /// says "Hand over" or "Make ready").
  final String? actionLabel;
  final IconData? actionIcon;

  /// Null: shown, but not pickable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = onTap != null;
    final faded = scheme.onSurface.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: enabled ? scheme.surface : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: enabled ? scheme.outline : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: enabled
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: enabled ? scheme.onPrimaryContainer : faded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: enabled ? null : faded,
                        ),
                      ),
                      if (price != null)
                        Text(
                          price!,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: enabled ? context.look.accentInk : faded,
                          ),
                        ),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: enabled ? scheme.onSurfaceVariant : faded,
                        ),
                      ),
                    ],
                  ),
                ),
                if (enabled) ...[
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: Icon(
                      actionIcon ?? SolarIconsOutline.addCircle,
                      size: 18,
                    ),
                    label: Text(actionLabel ?? context.l10n.add),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The brands or categories in a list, most common first — for the sideways
/// filter row of a picker. Blank values are left out.
List<String> groupsByCount(Iterable<String> values) {
  final counts = <String, int>{};
  for (final v in values) {
    final t = v.trim();
    if (t.isEmpty) continue;
    counts[t] = (counts[t] ?? 0) + 1;
  }
  final out = counts.keys.toList()
    ..sort((a, b) {
      final c = counts[b]!.compareTo(counts[a]!);
      return c != 0 ? c : a.toLowerCase().compareTo(b.toLowerCase());
    });
  return out;
}

/// One of a few fixed choices in one sideways row — a repair's status, what
/// came of an enquiry. Like [PickRow], but for choices that are not typed and
/// whose words are not their values. The chosen one is navy and is scrolled
/// into sight when the page opens, even if it is at the far end.
class ChoiceRow<T> extends StatefulWidget {
  const ChoiceRow({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onPicked,
    this.keyOf,
    this.onAdd,
    this.onNew,
    this.addKey,
    this.similarWords = true,
    this.findBox,
    this.findKey,
  });

  /// A find box over the row when it is long (more than [kFindOver]
  /// choices). Left null, only a row of the shop's own words has one (one
  /// with [onAdd]: it grows with the shop); true for another list that
  /// grows (the staff); false: never.
  final bool? findBox;

  /// The find box's key, for tests (`<prefix>-find`).
  final Key? findKey;

  final List<T> values;
  final T? selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onPicked;
  final Key Function(T value)? keyOf;

  /// A new value for the list (filed by the caller): "+ New" at the end of
  /// the row. For rows of the shop's own words (a type, a category).
  final ValueChanged<String>? onAdd;

  /// "+ New" opens a form of the caller's own instead ([PickRow.onNew]).
  final Future<void> Function()? onNew;
  final Key? addKey;
  final bool similarWords;

  Future<void> _add(BuildContext context) async {
    final r = await askNewOption(
      context,
      existing: [for (final v in values) '$v'],
      sharedWords: similarWords,
    );
    if (r == null) return;
    if (r.isNew) {
      onAdd!(r.value);
    } else {
      for (final v in values) {
        if ('$v' == r.value) onPicked(v);
      }
    }
  }

  @override
  State<ChoiceRow<T>> createState() => _ChoiceRowState<T>();
}

class _ChoiceRowState<T> extends State<ChoiceRow<T>> {
  final _chosen = GlobalKey();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showChosen());
  }

  @override
  void didUpdateWidget(ChoiceRow<T> old) {
    super.didUpdateWidget(old);
    // A choice made later (a "+ New category" picked for you) is brought
    // into view too, not only the one the row opened with (fix prompt 113,
    // A6).
    if (old.selected != widget.selected ||
        old.values.length != widget.values.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showChosen());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The picked one scrolled into sight — this row only, never the page it
  /// sits on, and only as far as needed: a row whose pick already shows
  /// stays where it starts, so its first options are not pushed off.
  void _showChosen() {
    if (!mounted || !_scroll.hasClients) return;
    final chip = _chosen.currentContext?.findRenderObject();
    final row = context.findRenderObject();
    if (chip is! RenderBox || row is! RenderBox) return;
    if (!chip.hasSize || !row.hasSize) return;
    final left =
        chip.localToGlobal(Offset.zero, ancestor: row).dx + _scroll.offset;
    final right = left + chip.size.width;
    final view = row.size.width;
    final pos = _scroll.position;
    double? to;
    if (right > _scroll.offset + view) to = right - view + 16;
    if (left < _scroll.offset) to = left - 16;
    if (to != null) {
      _scroll.jumpTo(to.clamp(pos.minScrollExtent, pos.maxScrollExtent));
    }
  }

  @override
  Widget build(BuildContext context) {
    if ((widget.findBox ?? widget.onAdd != null) &&
        widget.values.length > kFindOver) {
      final own = widget.key;
      return FindAbove(
        boxKey:
            widget.findKey ??
            (own is ValueKey<String> ? Key('${own.value}-find') : null),
        builder: (context, find, clear) =>
            _row(context, find: find, clear: clear),
      );
    }
    return _row(context);
  }

  /// The row, narrowed by [find] (its own find box) when that holds words;
  /// the chosen one always shows.
  Widget _row(BuildContext context, {String find = '', VoidCallback? clear}) {
    final scheme = Theme.of(context).colorScheme;
    final found = normalizeOption(find);
    final values = found.isEmpty
        ? widget.values
        : [
            for (final v in widget.values)
              if (v == widget.selected ||
                  normalizeOption(widget.labelOf(v)).contains(found))
                v,
          ];
    return EdgeFade(
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // At the front, where it is seen.
            if (widget.onAdd != null || widget.onNew != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ActionChip(
                  key: widget.addKey,
                  avatar: const Icon(SolarIconsOutline.addCircle, size: 18),
                  label: Text(context.l10n.pickNew),
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    await (widget.onNew ?? () => widget._add(context))();
                    clear?.call();
                  },
                ),
              ),
            for (final v in values)
              Padding(
                key: v == widget.selected ? _chosen : null,
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  key: widget.keyOf?.call(v),
                  label: Text(widget.labelOf(v)),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  selected: v == widget.selected,
                  selectedColor: scheme.primary,
                  side: v == widget.selected
                      ? BorderSide(color: scheme.primary)
                      : null,
                  labelStyle: v == widget.selected
                      ? TextStyle(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        )
                      : null,
                  // The chosen one stays drawn as chosen; tapping it again
                  // does nothing.
                  onSelected: (_) {
                    if (v == widget.selected) return;
                    clear?.call();
                    widget.onPicked(v);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A BUTTON THAT LOOKS LIKE ONE: an icon on top, a short name under it, in
/// an outlined box. For a row of equal actions (add a phone, a product, an
/// item; repair, label, edit, declaration) — never a line of text that
/// happens to be tappable.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.emphasis = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Filled lightly: the one to reach for first.
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // White, no edge, the mark over a short name (the boards, 2026-12-08).
    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: emphasis
            ? BorderSide(color: scheme.primary.withValues(alpha: 0.35))
            : context.look.greenWhite
            ? BorderSide(color: context.look.line)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: context.look.accentInk),
                const SizedBox(height: 6),
                // Whole words only: "Declaration" was broken mid-word (#14).
                FitWordsText(
                  label,
                  // The tile's width less its padding, when in a row.
                  width: switch (_TileWidth.of(context)) {
                    final w? => w - 14,
                    null => null,
                  },
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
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

/// Equal [ActionTile]s side by side.
class ActionTileRow extends StatelessWidget {
  const ActionTileRow({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Each tile's width, worked out here once: a tile's words are fitted to
    // it without measuring inside IntrinsicHeight (which cannot).
    builder: (context, box) => _TileWidth(
      width: box.maxWidth.isFinite && tiles.isNotEmpty
          ? (box.maxWidth - 8 * (tiles.length - 1)) / tiles.length
          : null,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, t) in tiles.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: t),
            ],
          ],
        ),
      ),
    ),
  );
}

class _TileWidth extends InheritedWidget {
  const _TileWidth({required this.width, required super.child});

  final double? width;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TileWidth>()?.width;

  @override
  bool updateShouldNotify(_TileWidth old) => old.width != width;
}

/// TEXT WHOSE WORDS ARE NEVER BROKEN
///
/// A tile's name in Tamil can have one word wider than the tile, which
/// Flutter then breaks in the middle ("விசா-ரணை"). This lowers the size
/// until the widest word fits (to at most [minScale] of it), then wraps
/// between words as usual.
class FitWordsText extends StatelessWidget {
  const FitWordsText(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
    this.minScale = 0.6,
    this.textAlign,
    this.width,
  });

  final TextAlign? textAlign;

  /// The width to fit, when the caller knows it (no LayoutBuilder then, so
  /// it works inside IntrinsicHeight).
  final double? width;

  final String text;
  final TextStyle style;
  final int maxLines;
  final double minScale;

  Text _fitted(BuildContext context, double maxWidth) {
    // Measured in the font the text is really drawn in: the theme's family
    // and spacing, not the bare style. Measuring without them is why
    // "Declaration" still broke as "Declaratio / n" (report 2 #16).
    final drawn = DefaultTextStyle.of(context).style.merge(style);
    final size = drawn.fontSize ?? 14;
    var scale = 1.0;
    // A pixel or two of room: text laid out at exactly its own width can
    // still wrap the last letter.
    final room = maxWidth - 2;
    if (room.isFinite && room > 0) {
      final direction = Directionality.of(context);
      final textScaler = MediaQuery.textScalerOf(context);
      for (final word in text.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        final painter = TextPainter(
          text: TextSpan(text: word, style: drawn),
          textDirection: direction,
          textScaler: textScaler,
          maxLines: 1,
        )..layout();
        final need = painter.width;
        painter.dispose();
        if (need > room) {
          scale = (room / need).clamp(minScale, scale);
        }
      }
    }
    return Text(
      text,
      maxLines: maxLines,
      textAlign: textAlign,
      overflow: TextOverflow.ellipsis,
      style: drawn.copyWith(fontSize: size * scale),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = width;
    if (w != null) return _fitted(context, w);
    return LayoutBuilder(
      builder: (context, box) => _fitted(context, box.maxWidth),
    );
  }
}

/// A SIDEWAYS ROW THAT SAYS IT SCROLLS
///
/// While more of the row is hidden off the right edge, that edge fades out,
/// so the cut chip reads as "more this way" rather than as a broken label
/// (report #23). At the end of the row the fade is gone.
class EdgeFade extends StatefulWidget {
  const EdgeFade({super.key, required this.child});

  final Widget child;

  @override
  State<EdgeFade> createState() => _EdgeFadeState();
}

class _EdgeFadeState extends State<EdgeFade> {
  bool _more = false;

  bool _update(ScrollMetrics m) {
    if (m.axis != Axis.horizontal) return false;
    final more = m.extentAfter > 1;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _update(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _update(n.metrics),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              colors: [
                Colors.black,
                Colors.black,
                _more ? Colors.transparent : Colors.black,
              ],
              stops: const [0, 0.88, 1],
            ).createShader(rect),
            child: widget.child,
          ),
        ),
      );
}

/// "⊕ New" at the end of a row of choices: dashed, grey, as on the boards
/// (2026-12-08). A new value for the list; [label] for "+ Add …" too.
class NewChip extends StatelessWidget {
  const NewChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = SolarIconsOutline.addCircle,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onPressed,
      customBorder: const StadiumBorder(),
      child: CustomPaint(
        painter: const DashedOutline(Color(0xFF9AA79E)),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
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

/// A dashed rounded outline: the boards' mark for "nothing here yet, tap to
/// add" (the "+ New" chip, an empty photo slot). With no [radius] the ends
/// are fully round, a pill.
class DashedOutline extends CustomPainter {
  const DashedOutline(this.color, {this.radius, this.width = 1});

  final Color color;
  final double? radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(width / 2),
      Radius.circular(radius ?? size.height / 2),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final m in (Path()..addRRect(r)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedOutline old) =>
      old.color != color || old.radius != radius || old.width != width;
}
