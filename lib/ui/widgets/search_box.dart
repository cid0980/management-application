import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import '../theme/green_white.dart';
import '../theme/shop_icons.dart';

/// THE SEARCH BOX, ONE FOR THE WHOLE APP (look K1, owner, 30 Dec 2026)
///
/// White with a green line, a green magnifier, black words, and the green
/// scan button at its end where the page can scan. It was black (S3); black
/// over a black card looked heavy. Every page's search is this box: a
/// change here is a change everywhere. It only draws; each page keeps its
/// own words, clearing and scanning.
class SearchBox extends StatefulWidget {
  const SearchBox({
    super.key,
    required this.controller,
    required this.hint,
    this.fieldKey,
    this.focusNode,
    this.onChanged,
    this.autofocus = false,
    this.onClear,
    this.clearKey,
    this.clearTooltip,
    this.inside,
    this.onScan,
    this.scanKey,
  });

  final TextEditingController controller;
  final String hint;
  final Key? fieldKey;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  /// The X that wipes the box; null: not shown.
  final VoidCallback? onClear;
  final Key? clearKey;
  final String? clearTooltip;

  /// A small button of the page's own, before the scanner.
  final Widget? inside;
  final VoidCallback? onScan;
  final Key? scanKey;

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const words = TextStyle(
      fontSize: 15,
      color: GreenWhite.ink,
      fontWeight: FontWeight.w600,
    );
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => Material(
        color: GreenWhite.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          // A thicker line while typing.
          side: BorderSide(
            color: GreenWhite.green,
            width: _focus.hasFocus ? 2.5 : 1.5,
          ),
        ),
        child: child,
      ),
      child: InkWell(
        onTap: _focus.requestFocus,
        // The theme's tint is grey, and showed while typing.
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Row(
            children: [
              const SizedBox(width: 15),
              const Icon(
                SolarIconsOutline.magnifier,
                size: 21,
                color: GreenWhite.green,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: widget.fieldKey,
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  onChanged: widget.onChanged,
                  textInputAction: TextInputAction.search,
                  cursorColor: GreenWhite.green,
                  style: words,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintMaxLines: 1,
                    hintStyle: words.copyWith(
                      color: GreenWhite.inkMuted,
                      fontWeight: FontWeight.w400,
                    ),
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              if (widget.onClear case final wipe?)
                IconButton(
                  key: widget.clearKey,
                  tooltip: widget.clearTooltip ?? context.l10n.clear,
                  onPressed: wipe,
                  icon: const Icon(
                    SolarIconsOutline.closeCircle,
                    size: 21,
                    color: GreenWhite.ink,
                  ),
                ),
              ?widget.inside,
              if (widget.onScan case final scan?)
                Tooltip(
                  message: context.l10n.tabScan,
                  child: InkWell(
                    key: widget.scanKey,
                    onTap: scan,
                    // The place to tap is the full height of the box.
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(5, 6, 6, 6),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: GreenWhite.green,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          ShopIcons.scan,
                          size: 21,
                          color: GreenWhite.onGreen,
                        ),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
