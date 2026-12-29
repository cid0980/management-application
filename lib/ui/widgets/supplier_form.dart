import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import 'big_box.dart';
import '../../domain/settings/option_set.dart' show normalizeOption;
import '../../l10n/l10n.dart';
import '../theme/form_look.dart';
import 'shop_ui.dart' show narrowChoices;
import 'small_form.dart';

/// WHICH SUPPLIER, in a small form over the form (owner, 2026-12-29): find
/// one in the shop's list, or type a new name and add it there. Hands back
/// the name, empty for a walk-in seller.
class SupplierForm extends StatefulWidget {
  const SupplierForm({
    super.key,
    required this.supplier,
    required this.suppliers,
    required this.onAdd,
  });

  /// The one on the form now; empty: a walk-in seller.
  final String supplier;

  /// The shop's own list, A to Z.
  final List<String> suppliers;

  /// Adds the name typed to the shop's list (the one form for that). Null:
  /// cancelled.
  final Future<String?> Function(String typed) onAdd;

  @override
  State<SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends State<SupplierForm> {
  final _find = TextEditingController();
  late String _picked = widget.supplier.trim();

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  bool _same(String a, String b) => normalizeOption(a) == normalizeOption(b);

  void _pick(String name) {
    _find.clear();
    setState(() => _picked = name);
  }

  /// A name typed and not tapped is the supplier too, as the box always
  /// took it.
  void _done() {
    final typed = _find.text.trim();
    var name = typed.isEmpty ? _picked : typed;
    for (final s in widget.suppliers) {
      if (_same(s, name)) name = s;
    }
    Navigator.of(context).pop(name);
  }

  Future<void> _add() async {
    final name = await widget.onAdd(_find.text.trim());
    if (name == null || !mounted) return;
    Navigator.of(context).pop(name);
  }

  Widget _row(String name, String words) {
    final on = _same(name, _picked);
    return Semantics(
      container: true,
      button: true,
      selected: on,
      child: InkWell(
        key: Key(name.isEmpty ? 'supplier-none' : 'pick-supplier-$name'),
        onTap: () => _pick(name),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    words,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: context.look.ink,
                    ),
                  ),
                ),
                if (on)
                  Icon(
                    SolarIconsBold.checkCircle,
                    size: 20,
                    color: context.look.ink,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typed = _find.text.trim();
    final now = widget.supplier.trim();
    // The one on the form first, wherever it is in the list.
    final all = [
      if (now.isNotEmpty) now,
      for (final s in widget.suppliers)
        if (!_same(s, now)) s,
    ];
    final rows = [
      if (typed.isEmpty) ...[
        if (now.isEmpty) _row('', l10n.walkInSeller),
        for (final s in all.take(now.isEmpty ? 0 : 1)) _row(s, s),
        if (now.isNotEmpty) _row('', l10n.walkInSeller),
        for (final s in all.skip(now.isEmpty ? 0 : 1)) _row(s, s),
      ] else
        for (final s in narrowChoices(all, normalizeOption(typed))) _row(s, s),
    ];
    final isNew = typed.isNotEmpty && !all.any((s) => _same(s, typed));
    final line = Divider(height: 1, thickness: 1, color: context.look.line);
    return SmallForm(
      title: l10n.supplier,
      help: l10n.helpSupplier,
      typed: () => typed.isNotEmpty || !_same(_picked, now),
      doneKey: const Key('supplier-done'),
      onDone: _done,
      children: [
        BigBox(
          controller: _find,
          child: TextField(
            key: const Key('purchase-supplier'),
            controller: _find,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.findOrAddSupplier,
              prefixIcon: const Icon(SolarIconsOutline.magnifier, size: 20),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: context.look.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isNew)
                InkWell(
                  key: const Key('add-supplier'),
                  onTap: _add,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          SolarIconsOutline.userPlus,
                          size: 20,
                          color: context.look.ink,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.addAsNewSupplier(typed),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: context.look.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (isNew && rows.isNotEmpty) line,
              // Six or so at a time; only the list scrolls.
              if (rows.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 306),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: rows.length,
                    itemBuilder: (_, i) => rows[i],
                    separatorBuilder: (_, _) => line,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
