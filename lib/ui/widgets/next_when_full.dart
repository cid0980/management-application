import 'package:flutter/widgets.dart';

import '../../domain/inventory/imei.dart' show passesLuhn;
import 'input_rules.dart';

/// ON TO THE NEXT BOX WHEN A NUMBER IS COMPLETE
///
/// The tenth digit of a phone number or the fifteenth of an IMEI takes the
/// cursor to the next box to type in, with the keyboard still up (owner,
/// 2026-12-15).
///
/// Only the first time the number is completed. Somebody who comes back to
/// put one digit right stays in the box until they tap another one or press
/// Next; emptying the box starts it over. A number that was scanned, picked
/// or already on the record moves nothing, and an IMEI whose check digit
/// does not add up stays where its warning is.
class NextWhenFull extends StatefulWidget {
  const NextWhenFull({
    super.key,
    required this.digits,
    required this.controller,
    required this.child,
    this.stay,
  });

  /// How many digits complete the box ([maxDigitsFor]); null for a box with
  /// no fixed length, which never moves on.
  final int? digits;
  final TextEditingController controller;

  /// True when there is still something to do here: a list of people with
  /// this number, open under the box.
  final bool Function()? stay;
  final Widget child;

  @override
  State<NextWhenFull> createState() => _NextWhenFullState();
}

class _NextWhenFullState extends State<NextWhenFull> {
  late int _length = widget.controller.text.length;
  late bool _completed = _isFull;

  bool get _isFull =>
      widget.digits != null && widget.controller.text.length >= widget.digits!;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(NextWhenFull old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_changed);
    widget.controller.addListener(_changed);
    _length = widget.controller.text.length;
    _completed = _isFull;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final text = widget.controller.text;
    final grew = text.length > _length;
    _length = text.length;
    if (text.isEmpty) _completed = false;
    if (!_isFull || _completed) return;
    if (text.length == kImeiDigits && !passesLuhn(text)) return;
    _completed = true;
    final at = widget.controller.selection;
    if (!grew || !at.isCollapsed || at.extentOffset != text.length) return;
    // After the frame: the box has shown its last digit by then.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isFull && !(widget.stay?.call() ?? false)) _moveOn();
    });
  }

  void _moveOn() {
    final here = FocusManager.instance.primaryFocus;
    final inThisBox =
        here?.context?.findAncestorStateOfType<_NextWhenFullState>() == this;
    final scope = here?.enclosingScope;
    if (here == null || !inThisBox || scope == null) return;
    // The next box to type in: the scan and (i) buttons between two boxes
    // are passed over, or the keyboard would close on them.
    final inOrder = ReadingOrderTraversalPolicy()
        .sortDescendants(scope.traversalDescendants, here)
        .toList();
    for (final node in inOrder.skip(inOrder.indexOf(here) + 1)) {
      final box = node.context?.findAncestorWidgetOfExactType<EditableText>();
      if (box != null && !box.readOnly) {
        node.requestFocus();
        return;
      }
    }
    here.unfocus();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
