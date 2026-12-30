import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import 'big_box.dart';
import '../../l10n/l10n.dart';
import 'field_help.dart';
import 'page_buttons.dart';

/// THE DETAILS FROM AN ID CARD, AS BOXES TO CORRECT
///
/// A record keeps a scanned card as lines of text ("Name: Ravi Kumar",
/// "Aadhaar number: 1234 5678 9012"). This shows each line as its own box,
/// named by the part before the colon, so a wrong letter is fixed in place
/// and not by retyping the whole card (owner, 2026-12-17: "fields to edit").
///
/// [savedTo] says, behind the (i), where the details go when the form is saved.
/// [onRemove], when given, puts a button on the card that drops them.
///
/// [canAdd] puts one more box after the lines, to type a detail the scan
/// missed, or every detail when no card was scanned (several lines at once).
///
/// Keys: `<keyPrefix>-id-details` for the card, `<keyPrefix>-id-detail-<n>`
/// for the boxes in order, `<keyPrefix>-id-detail-new` for the extra box,
/// `<keyPrefix>-id-details-remove` for the button.
class IdDetailsEditor extends StatefulWidget {
  const IdDetailsEditor({
    super.key,
    required this.text,
    required this.onChanged,
    required this.keyPrefix,
    this.savedTo,
    this.onRemove,
    this.canAdd = false,
  });

  final String text;
  final ValueChanged<String> onChanged;
  final String keyPrefix;
  final String? savedTo;
  final VoidCallback? onRemove;
  final bool canAdd;

  @override
  State<IdDetailsEditor> createState() => _IdDetailsEditorState();
}

class _IdDetailsEditorState extends State<IdDetailsEditor> {
  final List<(String, TextEditingController)> _lines = [];

  /// The extra box ([IdDetailsEditor.canAdd]).
  final _extra = TextEditingController();
  String _written = '';

  /// Folded away by a tap on the title, and opened again the same way
  /// (owner, 2026-12-21: closed, there was no way back to it).
  bool _open = true;

  @override
  void initState() {
    super.initState();
    _read(widget.text);
  }

  @override
  void didUpdateWidget(IdDetailsEditor old) {
    super.didUpdateWidget(old);
    if (widget.text != _written) _read(widget.text);
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.$2.dispose();
    }
    _extra.dispose();
    super.dispose();
  }

  void _read(String text) {
    for (final l in _lines) {
      l.$2.dispose();
    }
    _lines
      ..clear()
      ..addAll(splitIdDetails(text));
    if (_extra.text.isNotEmpty) _extra.clear();
    _written = text;
  }

  void _changed() {
    final text = joinIdDetails([
      for (final l in _lines) (l.$1, l.$2.text),
      if (widget.canAdd) ('', _extra.text),
    ]);
    _written = text;
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final k = widget.keyPrefix;
    return Card(
      key: Key('$k-id-details'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: Key('$k-id-details-toggle'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _open = !_open),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.idDetailsTitle,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Icon(
                            _open
                                ? SolarIconsOutline.altArrowUp
                                : SolarIconsOutline.altArrowDown,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_open && widget.savedTo != null)
                  HelpButton(
                    key: Key('$k-id-details-help'),
                    title: l10n.idDetailsTitle,
                    body: widget.savedTo!,
                  ),
                if (widget.onRemove != null)
                  IconButton(
                    key: Key('$k-id-details-remove'),
                    style: softIconLook(context, danger: true),
                    tooltip: l10n.idDetailsRemove,
                    icon: const Icon(SolarIconsOutline.closeCircle),
                    onPressed: widget.onRemove,
                  ),
                // No remove: the X folds the card away, and the title opens
                // it again (owner, 2026-12-21, Buy phone step 1).
                if (widget.onRemove == null && _open)
                  IconButton(
                    key: Key('$k-id-details-close'),
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    icon: const Icon(SolarIconsOutline.closeCircle),
                    onPressed: () => setState(() => _open = false),
                  ),
              ],
            ),
            if (_open)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _lines.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BigBox(
                          controller: _lines[i].$2,
                          lines: 4,
                          child: TextField(
                            key: Key('$k-id-detail-$i'),
                            controller: _lines[i].$2,
                            minLines: 1,
                            maxLines: 4,
                            onChanged: (_) => _changed(),
                            decoration: InputDecoration(
                              labelText: _lines[i].$1.isEmpty
                                  ? null
                                  : _lines[i].$1,
                            ),
                          ),
                        ),
                      ),
                    if (widget.canAdd)
                      BigBox(
                        controller: _extra,
                        lines: 4,
                        child: TextField(
                          key: Key('$k-id-detail-new'),
                          controller: _extra,
                          minLines: 1,
                          maxLines: 4,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => _changed(),
                          decoration: InputDecoration(
                            labelText: l10n.idDetailsAddLine,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Name: Ravi\nGender: Male" as (name, box) pairs; a line with no colon is
/// a box with no name.
List<(String, TextEditingController)> splitIdDetails(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().isNotEmpty) _splitLine(line),
];

(String, TextEditingController) _splitLine(String line) {
  final at = line.indexOf(': ');
  if (at <= 0) return ('', TextEditingController(text: line.trim()));
  return (
    line.substring(0, at).trim(),
    TextEditingController(text: line.substring(at + 2).trim()),
  );
}

/// The boxes back as the lines a record keeps. An emptied box drops its line.
String joinIdDetails(List<(String, String)> lines) => [
  for (final l in lines)
    if (l.$2.trim().isNotEmpty)
      l.$1.isEmpty ? l.$2.trim() : '${l.$1}: ${l.$2.trim()}',
].join('\n');
