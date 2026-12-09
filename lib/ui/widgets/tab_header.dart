import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/nav.dart';
import '../../l10n/l10n.dart';
import '../theme/forest.dart';
import '../tour/app_tour.dart';
import 'shop_ui.dart' show SearchMemory;

/// THE FOREST TOP OF A TAB (Mobiles, Repairs, Sales)
///
/// Home's dark block, carried to the other tabs (owner's picks, 2026-12-08):
/// the page's name with the tour (?) and the menu beside it, the search box
/// with the scanner inside it, then one line of the figures that matter on
/// this page and the page's main action as a lime pill. The pill replaces
/// the floating button the page used to have; the dock's + is still there.
class TabHeader extends StatefulWidget {
  const TabHeader({
    super.key,
    required this.title,
    required this.location,
    required this.hint,
    required this.onChanged,
    required this.summary,
    required this.actionLabel,
    required this.onAction,
    this.actionKey,
    this.summaryKey,
    this.fieldKey,
    this.memoryKey,
    this.onScan,
  });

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

  final String actionLabel;
  final VoidCallback onAction;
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Forest.forest900,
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
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Forest.onForest,
                    ),
                  ),
                ),
                _Round(
                  key: const Key('page-tour'),
                  tooltip: l10n.tourThisPage,
                  icon: SolarIconsOutline.questionCircle,
                  onTap: () => runTourHere(context, widget.location),
                ),
                const SizedBox(width: 10),
                // More left the dock for the +: each tab keeps a way in.
                _Round(
                  key: const Key('nav-more'),
                  tooltip: l10n.tabMore,
                  icon: SolarIconsOutline.hamburgerMenu,
                  onTap: () => context.go(kMorePath),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Material(
              color: Forest.surface,
              shape: const StadiumBorder(),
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
                          color: Forest.forest900,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const Key('tab-scan'),
                            customBorder: const CircleBorder(),
                            onTap:
                                widget.onScan ?? () => context.go('/scanner'),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                SolarIconsOutline.qrCode,
                                size: 20,
                                color: Forest.lime,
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
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: Forest.onForestMuted,
                      ),
                      child: widget.summary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: Forest.lime,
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
                          const Icon(
                            SolarIconsOutline.addCircle,
                            size: 20,
                            color: Forest.forest900,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.actionLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Forest.forest900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 22, color: Forest.onForest),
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
