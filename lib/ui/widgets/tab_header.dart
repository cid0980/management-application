import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/nav.dart';
import '../../l10n/l10n.dart';
import '../theme/forest.dart';
import '../theme/green_white.dart';
import '../tour/app_tour.dart';
import 'barcode_scan.dart';
import 'shop_ui.dart' show SearchMemory;

/// THE FOREST TOP OF A TAB (Mobiles, Repairs, Sales)
///
/// Home's dark block, carried to the other tabs (owner's picks, 2026-12-08):
/// the page's name with the tour (?) and the menu beside it, the search box
/// with the scanner inside it, then one line of the figures that matter on
/// this page and the page's main action as a lime pill. The pill replaces
/// the floating button the page used to have; the dock's + is still there.
/// The colours of a [TabHeader]. [forest] is every tab's look; [greenWhite]
/// is the owner's pick D, on Mobiles, Repairs and Sales (2026-12-15).
class TabHeaderLook {
  const TabHeaderLook({
    required this.background,
    required this.title,
    required this.round,
    required this.roundIcon,
    required this.searchBorder,
    required this.scan,
    required this.scanIcon,
    required this.summary,
    required this.figure,
    required this.action,
    required this.actionInk,
    required this.lightStatusBar,
  });

  final Color background;
  final Color title;
  final Color round;
  final Color roundIcon;
  final Color? searchBorder;
  final Color scan;
  final Color scanIcon;
  final Color summary;
  final Color figure;
  final Color action;
  final Color actionInk;

  /// Light status-bar icons, for a dark header.
  final bool lightStatusBar;

  static const forest = TabHeaderLook(
    background: Forest.forest900,
    title: Forest.onForest,
    round: Color(0x1AFFFFFF),
    roundIcon: Forest.onForest,
    searchBorder: null,
    scan: Forest.forest900,
    scanIcon: Forest.lime,
    summary: Forest.onForestMuted,
    figure: Forest.onForest,
    action: Forest.lime,
    actionInk: Forest.forest900,
    lightStatusBar: true,
  );

  static const greenWhite = TabHeaderLook(
    background: GreenWhite.page,
    title: GreenWhite.ink,
    round: GreenWhite.surfaceMuted,
    roundIcon: GreenWhite.ink,
    searchBorder: GreenWhite.line,
    scan: GreenWhite.green,
    scanIcon: GreenWhite.onGreen,
    summary: GreenWhite.inkMuted,
    figure: GreenWhite.ink,
    action: GreenWhite.green,
    actionInk: GreenWhite.onGreen,
    lightStatusBar: false,
  );
}

class TabHeader extends StatefulWidget {
  const TabHeader({
    super.key,
    required this.title,
    required this.location,
    required this.hint,
    required this.onChanged,
    required this.summary,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.summaryKey,
    this.fieldKey,
    this.memoryKey,
    this.onScan,
    this.look = TabHeaderLook.forest,
  });

  /// The header's colours; the forest look unless a page picks another.
  final TabHeaderLook look;

  final String title;

  /// The tab's path, for its page tour.
  final String location;
  final String hint;
  final ValueChanged<String> onChanged;

  /// Where to scan from; the scanner page when not given.
  final VoidCallback? onScan;

  /// The figures line, light on forest.
  final Widget summary;
  final Key? summaryKey;

  /// The page's main action; left out on Mobiles, Repairs and Sales, where
  /// it is the + above the bottom bar (owner, 2026-12-15).
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final Key? fieldKey;

  /// Names this list's words in [SearchMemory], as on the old search row.
  final String? memoryKey;

  @override
  State<TabHeader> createState() => _TabHeaderState();
}

class _TabHeaderState extends State<TabHeader> {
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
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = widget.look;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (look.lightStatusBar
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      child: Container(
        decoration: BoxDecoration(
          color: look.background,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: look.title,
                    ),
                  ),
                ),
                _Round(
                  key: const Key('page-tour'),
                  look: look,
                  tooltip: l10n.tourThisPage,
                  icon: SolarIconsOutline.questionCircle,
                  onTap: () => runTourHere(context, widget.location),
                ),
                const SizedBox(width: 10),
                // More left the dock for the +: each tab keeps a way in.
                _Round(
                  key: const Key('nav-more'),
                  look: look,
                  tooltip: l10n.tabMore,
                  icon: SolarIconsOutline.hamburgerMenu,
                  onTap: () => context.go(kMorePath),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Material(
              color: Forest.surface,
              shape: StadiumBorder(
                side: look.searchBorder == null
                    ? BorderSide.none
                    : BorderSide(color: look.searchBorder!),
              ),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 46,
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    const Icon(
                      SolarIconsOutline.magnifier,
                      size: 22,
                      color: Forest.ink600,
                    ),
                    Expanded(
                      child: TextField(
                        key: widget.fieldKey,
                        controller: _text,
                        onChanged: _changed,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Forest.ink900,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.hint,
                          hintMaxLines: 1,
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Forest.ink600,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),
                    // A remembered search needs an easy way to wipe it.
                    if (widget.memoryKey != null && _text.text.isNotEmpty)
                      IconButton(
                        key: const Key('search-clear'),
                        visualDensity: VisualDensity.compact,
                        tooltip: MaterialLocalizations.of(context)
                            .deleteButtonTooltip,
                        icon: const Icon(
                          SolarIconsOutline.closeCircle,
                          size: 20,
                          color: Forest.ink600,
                        ),
                        onPressed: () {
                          _text.clear();
                          _changed('');
                        },
                      ),
                    Tooltip(
                      message: l10n.tabScan,
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Material(
                          color: look.scan,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const Key('tab-scan'),
                            customBorder: const CircleBorder(),
                            onTap:
                                widget.onScan ?? () => scanAndLookUp(context),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                SolarIconsOutline.qrCode,
                                size: 20,
                                color: look.scanIcon,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: KeyedSubtree(
                    key: widget.summaryKey,
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: look.summary,
                      ),
                      child: widget.summary,
                    ),
                  ),
                ),
                if (widget.actionLabel case final label?) ...[
                  const SizedBox(width: 10),
                  Material(
                    color: look.action,
                    shape: const StadiumBorder(),
                    child: InkWell(
                      key: widget.actionKey,
                      customBorder: const StadiumBorder(),
                      onTap: widget.onAction,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              SolarIconsOutline.addCircle,
                              size: 20,
                              color: look.actionInk,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: look.actionInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    required this.look,
  });

  final TabHeaderLook look;
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: look.round,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 22, color: look.roundIcon),
        ),
      ),
    ),
  );
}

/// The (i) at the end of a tab's chips, fixed while the chips scroll under
/// it: what each tab means.
class ChipsWithHelp extends StatelessWidget {
  const ChipsWithHelp({super.key, required this.chips, required this.help});

  final Widget chips;
  final Widget help;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: chips),
      const SizedBox(width: 2),
      help,
    ],
  );
}

/// One figure in a header line, bold and light, or in its own colour.
TextSpan headerFigure(String text, {Color? color}) => TextSpan(
  text: text,
  style: TextStyle(
    fontWeight: FontWeight.w700,
    color: color ?? Forest.onForest,
  ),
);
