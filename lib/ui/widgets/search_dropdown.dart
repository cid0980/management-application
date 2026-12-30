import 'big_box.dart';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/form_look.dart';

/// ONE BOX THAT HOLDS A CHOICE FROM A LIST
///
/// Shows what is picked. Two ways to change it (owner, 2026-12-23): type in
/// the box and the list narrows, or tap the arrow on the right for the whole
/// list, with no keyboard. Only what is on the list can be picked; leaving
/// the box without a pick keeps the choice it had.
class SearchDropdown extends StatefulWidget {
  const SearchDropdown({
    super.key,
    required this.fieldKey,
    required this.arrowKey,
    required this.value,
    required this.values,
    required this.onPicked,
    required this.optionKey,
    required this.hint,
    required this.emptyText,
  });

  final Key fieldKey;
  final Key arrowKey;
  final String value;
  final List<String> values;
  final ValueChanged<String> onPicked;
  final Key Function(String value) optionKey;

  /// In the empty box while searching.
  final String hint;

  /// When nothing on the list matches.
  final String emptyText;

  @override
  State<SearchDropdown> createState() => _SearchDropdownState();
}

class _SearchDropdownState extends State<SearchDropdown> {
  late final _text = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(SearchDropdown old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !_focus.hasFocus) {
      _text.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  /// The cursor in: an empty box to search in and the list under it. Out:
  /// the choice again.
  void _focusChanged() {
    if (!mounted) return;
    setState(() {
      _open = _focus.hasFocus;
      _text.text = _focus.hasFocus ? '' : widget.value;
    });
  }

  void _arrow() {
    if (_focus.hasFocus) {
      _focus.unfocus();
    } else {
      setState(() => _open = !_open);
    }
  }

  void _pick(String v) {
    widget.onPicked(v);
    setState(() => _open = false);
    _text.text = v;
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final typed = _focus.hasFocus ? _text.text.trim().toLowerCase() : '';
    final found = [
      for (final v in widget.values)
        if (v.toLowerCase().contains(typed)) v,
    ];
    return TextFieldTapRegion(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigBox(
            controller: _text,
            child: TextField(
              key: widget.fieldKey,
              controller: _text,
              focusNode: _focus,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              // Room for the list between the box and the keyboard.
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 260),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: widget.hint,
                suffixIcon: IconButton(
                  key: widget.arrowKey,
                  tooltip: widget.hint,
                  icon: Icon(
                    _open
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                  ),
                  onPressed: _arrow,
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Material(
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: context.look.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, v) in found.indexed) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 14, endIndent: 14),
                      InkWell(
                        key: widget.optionKey(v),
                        onTap: () => _pick(v),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Expanded(child: Text(v)),
                              if (v == widget.value)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: context.look.accentInk,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (found.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        child: Text(
                          widget.emptyText,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
