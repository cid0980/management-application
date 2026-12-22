import 'package:flutter/widgets.dart';

/// The room the shell's + takes at the foot of a page under More (Expenses,
/// Tasks, More itself…). The page runs on under the +, to the bar, with no
/// empty band; its list adds this room after its last row, so that row can
/// still be scrolled up clear of the + (owner, 2026-12-22: "There is a
/// invisible bar in the app for that floting add").
///
/// 0 where there is no + (a record page, the keyboard up) and for a page
/// pumped on its own (a test).
///
/// It is not put in the page's MediaQuery padding: a sheet opened from the
/// page would read it and leave the same empty band under its Save.
class PlusRoom extends InheritedWidget {
  const PlusRoom({super.key, required this.room, required super.child});

  /// How far the + stands up above the bar.
  final double room;

  /// The room under the + here, 0 outside the shell.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlusRoom>()?.room ?? 0;

  /// A list's [padding] with the room under the + added after its last row.
  static EdgeInsets under(BuildContext context, EdgeInsets padding) =>
      padding.copyWith(bottom: padding.bottom + of(context));

  @override
  bool updateShouldNotify(PlusRoom oldWidget) => oldWidget.room != room;
}
