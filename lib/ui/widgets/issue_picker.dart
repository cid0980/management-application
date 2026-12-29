import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import 'big_box.dart';
import '../../data/settings_repository.dart';
import '../../domain/service/complaints.dart' show kComplaintTypes;
import '../../domain/settings/shop_settings.dart';
import '../../l10n/l10n.dart';
import 'new_option.dart';
import 'shop_ui.dart';
import '../theme/label_above_border.dart' show boxIcon;

/// THE SHOP'S ISSUES, PICKED NOT TYPED
///
/// The same list as "Issues & complaints" on Take in a repair (Settings >
/// Complaint types): a box that only narrows the row, and the sideways row
/// to tap, one or more. Used wherever a repair is described — a repair job,
/// and the repairs done to a bought phone — so there is one list, not two.
/// An issue that is not on it can be added right here ("+ New").
class IssuePicker extends StatefulWidget {
  const IssuePicker({
    super.key,
    required this.picked,
    required this.onChanged,
    this.keyPrefix = 'issue',
    this.error,
  });

  final List<String> picked;
  final ValueChanged<List<String>> onChanged;
  final String keyPrefix;
  final String? error;

  @override
  State<IssuePicker> createState() => _IssuePickerState();
}

class _IssuePickerState extends State<IssuePicker> {
  final _find = TextEditingController();

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<String> list;
    try {
      list = context
          .watch<SettingsRepository>()
          .settings
          .list(OptionKind.complaintTypes)
          .values;
    } on ProviderNotFoundException {
      list = kComplaintTypes;
    }
    // Something picked before that is no longer on the list still shows.
    final values = [
      ...list,
      for (final p in widget.picked)
        if (!list.contains(p)) p,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigBox(
          controller: _find,
          child: TextField(
            key: Key('${widget.keyPrefix}-find'),
            controller: _find,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: context.l10n.findAnIssue,
              prefixIcon: boxIcon(
                const Icon(SolarIconsOutline.magnifier, size: 20),
              ),
              errorText: widget.error,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ToggleRow(
          keyPrefix: widget.keyPrefix,
          // One sideways row, as Brand and Model have: the list grows with
          // the shop, the sheet does not (owner, 2026-12-14).
          values: values,
          picked: widget.picked.toSet(),
          typed: _find.text,
          onToggle: (v, on) {
            final next = [
              for (final p in widget.picked)
                if (p != v) p,
              if (on) v,
            ];
            if (on) _find.clear();
            widget.onChanged(next);
          },
          // An issue the list does not have: filed on it and picked, after
          // the "looks like one you have" check.
          onAdd: (v) {
            fileOption(context, OptionKind.complaintTypes, v);
            _find.clear();
            widget.onChanged([...widget.picked, v]);
          },
        ),
      ],
    );
  }
}
