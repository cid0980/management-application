import 'package:solar_icons/solar_icons.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import 'big_box.dart';
import '../../domain/common/search.dart';
import 'typing_to_top.dart' show TypingToTop, kRoomAboveBox;
import '../theme/app_theme.dart';
import '../theme/green_white.dart';
import '../theme/label_above_border.dart';

/// SEARCH FIRST, SELECT IF IT IS THERE, CREATE IF IT IS NOT
///
/// One search box used for every "pick from the shop's records" field —
/// customers, brands, models, RAM, storage, colours, suppliers — so they all
/// behave the same way and staff learn it once:
///
/// - Nothing is listed until something is typed.
/// - While typing, the matching records appear right under the box, best
///   first, in tall rows a thumb can hit.
/// - Tapping one selects it and closes the list.
/// - When nothing is an exact match, the FIRST row offers to add what was
///   typed — `+ Add "Asen" as a new customer` — so there is never a separate
///   "Add new" button to hunt for, and it is never pushed down under the
///   keyboard by people with the same name (owner, 2026-12-21).
///
/// The list is drawn in the page, under the box, rather than floating over
/// it: on a phone with the keyboard up a floating list is half hidden, and
/// this one scrolls with the form. While the box is being typed in, the form
/// scrolls the box up near the top of what can be seen (when it gets the
/// cursor, at every letter and when the keyboard opens), so the box and its
/// list sit above the keyboard, not under it.
///
/// **This widget decides nothing about duplicates.** "Is this already there"
/// is [isExisting]'s answer, so each caller applies its own rule — a phone
/// number matched exactly, a brand matched case-insensitively — and the rule
/// lives next to the data it is about.
class SmartAutocomplete<T> extends StatefulWidget {
  const SmartAutocomplete({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.search,
    required this.titleOf,
    required this.optionKey,
    required this.onSelected,
    this.subtitleOf,
    this.leadingOf,
    this.isExisting,
    this.createLabel,
    this.onCreate,
    this.createKey,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.textCapitalization = TextCapitalization.words,
    this.loading = false,
    this.enabled = true,
    this.emptyText,
    this.helperWhenClosed,
    this.maxResults = 5,
    this.typeAtOnce = false,
  });

  /// Opens with the cursor in the box and the keyboard up.
  final bool typeAtOnce;

  /// The key on the text box, so a test or a draft can find it by name.
  final Key fieldKey;

  final TextEditingController controller;

  /// What matches [query], best first. Called on every keystroke; it should
  /// be cheap (the lists are small and already in memory).
  final List<T> Function(String query) search;

  final String Function(T item) titleOf;
  final String? Function(T item)? subtitleOf;
  final Widget? Function(T item)? leadingOf;

  /// The key on a result row.
  final Key Function(T item) optionKey;

  final ValueChanged<T> onSelected;

  /// Whether [query] already names a record exactly. When it does, no
  /// "Add" row is offered — that is what stops a second "Samsung" being
  /// made. Defaults to a case-insensitive match on a result's title.
  final bool Function(String query)? isExisting;

  /// The words on the "Add" row, given what was typed.
  final String Function(String query)? createLabel;

  /// Adds what was typed. Without it there is no "Add" row.
  final FutureOr<void> Function(String query)? onCreate;

  /// The key on the "Add" row. Defaults to `create-<fieldKey>`.
  final Key? createKey;

  final InputDecoration decoration;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  /// The records are still arriving: a spinner row instead of an empty list
  /// that would read as "there are none".
  final bool loading;

  /// Off when the field depends on an earlier one (a model before a brand).
  final bool enabled;

  /// Shown when nothing matches and nothing can be added.
  final String? emptyText;

  /// A note under the box once the list has closed — "New — it will be
  /// added when you save" — hidden while the list is open, where the "Add"
  /// row already says it.
  final String? helperWhenClosed;

  final int maxResults;

  @override
  State<SmartAutocomplete<T>> createState() => _SmartAutocompleteState<T>();
}

class _SmartAutocompleteState<T> extends State<SmartAutocomplete<T>>
    with WidgetsBindingObserver {
  final _focus = FocusNode();
  bool _creating = false;

  /// How tall the keyboard was at the last look, to see it opening.
  double _keyboard = 0;

  /// The form and where it stood before the box moved up (see [_takeBack]).
  ScrollPosition? _movedIn;
  double? _before;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The list belongs to the box being typed in, so it comes and goes with
    // the focus and follows every keystroke.
    _focus.addListener(_changed);
    widget.controller.addListener(_changed);
    _keyboard = _keyboardHeight();
    if (widget.typeAtOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  static double _keyboardHeight() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    return views.isEmpty ? 0.0 : views.first.viewInsets.bottom;
  }

  /// The keyboard opening (or growing, letters after numbers) takes room
  /// from the form: the box goes back up, where the list fits above it.
  @override
  void didChangeMetrics() {
    final keyboard = _keyboardHeight();
    final grew = keyboard > _keyboard;
    _keyboard = keyboard;
    if (grew && _focus.hasFocus) _reveal(animate: false);
  }

  /// Scrolls the box near the top of what can be seen, after this frame
  /// (when the list under it is drawn). Every scrolling area around it moves
  /// as far as it can; at the end of a short form that is as far as there
  /// is, and the list, being part of the form, is then above the keyboard
  /// all the same.
  void _reveal({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_focus.hasFocus) return;
      // Where the form was before the box first moved up, to go back to
      // once a name is picked.
      if (_before == null) {
        final at = Scrollable.maybeOf(context)?.position;
        if (at != null && at.hasPixels) {
          _movedIn = at;
          _before = at.pixels;
        }
      }
      // A form that moves its boxes up itself does it alone: both moving
      // it made the box jump twice on a tap (owner, 2026-12-22).
      if (TypingToTop.isAround(context)) return;
      // Room above the box for the name over it (owner, 2026-12-21).
      final seen = Scrollable.maybeOf(context)?.position.viewportDimension;
      final alignment = seen == null || seen <= 0
          ? 0.02
          : (kRoomAboveBox / seen).clamp(0.02, 0.3);
      Scrollable.ensureVisible(
        context,
        alignment: alignment,
        duration: animate ? const Duration(milliseconds: 200) : Duration.zero,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void didUpdateWidget(SmartAutocomplete<T> old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    // The cursor came in, or a letter was typed: the box and its list go up
    // above the keyboard.
    if (_focus.hasFocus && widget.enabled) _reveal();
    // Left without a pick: the form stays where the person has it now.
    if (!_focus.hasFocus) {
      _movedIn = null;
      _before = null;
    }
  }

  void _select(T item) {
    final back = _takeBack();
    widget.onSelected(item);
    _focus.unfocus();
    back();
  }

  /// The form scrolled up for typing; after a pick it goes back to where it
  /// was, so the picked card and what is over it show again, not cut off at
  /// the top (owner, 2026-12-21). Taken before the pick: the box is gone
  /// from the form once a card takes its place.
  VoidCallback _takeBack() {
    final at = _movedIn;
    final to = _before;
    _movedIn = null;
    _before = null;
    return () {
      if (at == null || to == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!(at.context.notificationContext?.mounted ?? false) ||
            !at.hasContentDimensions) {
          return;
        }
        at.animateTo(
          to.clamp(at.minScrollExtent, at.maxScrollExtent),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });
    };
  }

  Future<void> _create(String query) async {
    final create = widget.onCreate;
    if (create == null || _creating) return;
    final back = _takeBack();
    setState(() => _creating = true);
    try {
      await create(query);
    } finally {
      if (mounted) {
        setState(() => _creating = false);
        // Let go of the cursor only once what Add opened has had its turn
        // to take it: let go first, the keyboard closed and opened again
        // for the next box, and on a phone it sometimes stayed shut with
        // the cursor nowhere (owner, 2026-12-22).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _focus.hasFocus) _focus.unfocus();
          });
        });
      }
      back();
    }
  }

  bool _exists(String query, List<T> results) {
    final check = widget.isExisting;
    if (check != null) return check(query);
    final wanted = query.trim().toLowerCase();
    return results.any((r) => widget.titleOf(r).trim().toLowerCase() == wanted);
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.controller.text.trim();
    final open = widget.enabled && _focus.hasFocus && query.isNotEmpty;
    final results = open
        ? widget.search(query).take(widget.maxResults).toList()
        : <T>[];
    final canCreate =
        open &&
        widget.onCreate != null &&
        widget.createLabel != null &&
        !_exists(query, results);

    final listed =
        open &&
        (widget.loading ||
            results.isNotEmpty ||
            canCreate ||
            widget.emptyText != null);
    // The line goes round the search box only; the rows sit close under it
    // with no line of their own (owner, 2026-12-19).
    final theme = Theme.of(context);
    final given = widget.decoration;
    final wrong = given.errorText != null;
    final edge =
        (wrong
            ? theme.inputDecorationTheme.focusedErrorBorder
            : theme.inputDecorationTheme.focusedBorder) ??
        const OutlineInputBorder();
    // What the box says under itself goes under the list while it is open.
    final note = given.errorText ?? given.helperText;

    return TextFieldTapRegion(
      // One tap region for the box and its list, so tapping a result does
      // not count as tapping away from the box.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigBox(
            controller: widget.controller,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: widget.fieldKey,
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              keyboardType: widget.keyboardType,
              textCapitalization: widget.textCapitalization,
              decoration: listed
                  ? InputDecoration(
                      label: given.label,
                      labelText: given.labelText,
                      hintText: given.hintText,
                      prefixIcon: given.prefixIcon,
                      suffixIcon: given.suffixIcon,
                      focusedBorder: edge,
                    )
                  : widget.helperWhenClosed == null
                  ? given
                  : given.copyWith(
                      helperText: open ? null : widget.helperWhenClosed,
                    ),
            ),
          ),
          if (listed)
            _Dropdown(
              // Into the strip the border leaves under the box, all but a
              // little; as much is then left under the list.
              lift: edge is LabelAboveBorder
                  ? LabelAboveBorder.belowSpace - 3
                  : 0,
              children: [
                // "Add" first: never below the keyboard, and never pushed
                // down by people with the same name.
                if (canCreate)
                  _CreateRow(
                    key: widget.createKey ?? Key('create-${widget.fieldKey}'),
                    label: widget.createLabel!(query),
                    busy: _creating,
                    onTap: () => _create(query),
                  ),
                if (widget.loading) const _SpinnerRow(),
                for (final item in results)
                  _ResultRow(
                    key: widget.optionKey(item),
                    query: query,
                    title: widget.titleOf(item),
                    subtitle: widget.subtitleOf?.call(item),
                    leading: widget.leadingOf?.call(item),
                    onTap: () => _select(item),
                  ),
                if (!widget.loading &&
                    results.isEmpty &&
                    !canCreate &&
                    widget.emptyText != null)
                  _EmptyRow(text: widget.emptyText!),
              ],
            ),
          if (listed && note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Text(
                note,
                style: wrong
                    ? theme.inputDecorationTheme.errorStyle
                    : theme.inputDecorationTheme.helperStyle,
              ),
            ),
        ],
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.children, required this.lift});

  final List<Widget> children;
  final double lift;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, -lift),
    // A Material of its own, so a row's tap ripple shows.
    child: Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 14, endIndent: 14),
            children[i],
          ],
        ],
      ),
    ),
  );
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    super.key,
    required this.query,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
  });

  /// What was typed: the letters that match it are coloured.
  final String query;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback onTap;

  Widget _marked(String text, TextStyle? style) {
    final ranges = matchRanges(text, query);
    if (ranges.isEmpty) return Text(text, style: style);
    var at = 0;
    final spans = <TextSpan>[];
    for (final r in ranges) {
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
    return Text.rich(TextSpan(children: spans), style: style);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Read out as a button, so a screen reader says it can be tapped.
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          // Tall rows: a thumb, not a mouse pointer.
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 14)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _marked(title, theme.textTheme.bodyLarge),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        _marked(subtitle!, theme.textTheme.bodySmall),
                    ],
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

class _CreateRow extends StatelessWidget {
  const _CreateRow({
    super.key,
    required this.label,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = theme.colorScheme.onSurface;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            children: [
              busy
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colour,
                      ),
                    )
                  : Icon(SolarIconsOutline.addCircle, size: 20, color: colour),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colour,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpinnerRow extends StatelessWidget {
  const _SpinnerRow();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 56,
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
