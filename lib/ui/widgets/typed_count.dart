import 'package:flutter/material.dart';

import '../theme/form_look.dart';
import 'field_help.dart' show HelpAbove;

/// "4/10": how much of a phone number or an IMEI is typed. It counts by
/// itself.
class TypedCount extends StatelessWidget {
  const TypedCount(this.box, this.most, {super.key});

  final TextEditingController box;
  final int most;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: box,
    builder: (context, _) => Text(
      '${box.text.length}/$most',
      style: TextStyle(fontSize: 12.5, color: context.look.inkMuted),
    ),
  );
}

/// The count on the line of the box's name, at its end, as in Buy phone
/// (owner, 2026-12-29). The box itself takes [noCounter], so it is not said
/// a second time under it. With [help], the box's name line has its (i) at
/// the end and the count before it.
class CountAbove extends StatelessWidget {
  const CountAbove({
    super.key,
    required this.box,
    required this.most,
    this.lift = false,
    this.help,
    this.name = '',
    required this.child,
  }) : assert(help == null || name != '');

  /// What the box is for, behind an (i). No note sits under a box (owner,
  /// 2026-12-29).
  final String? help;

  /// The box's name, the title of that bubble.
  final String name;

  final TextEditingController box;

  /// The most the box takes (`maxDigitsFor`). Null: no count.
  final int? most;

  /// The name is a `FieldLabel(lift: true)`, which stands a little higher.
  final bool lift;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (most) {
    final most when help != null => HelpAbove(
      title: name,
      body: help!,
      count: most == null ? null : TypedCount(box, most),
      child: child,
    ),
    null => child,
    final most => Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          top: lift ? -13 : -7,
          end: 6,
          child: TypedCount(box, most),
        ),
      ],
    ),
  };
}

/// `TextField.buildCounter` for a box whose count is on its name's line.
Widget? noCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => null;
