import 'package:flutter/widgets.dart';

/// Keeps a form's Save bar clear of the phone's own bottom buttons, but only
/// while the keyboard is down.
///
/// With the keyboard up those buttons are under the keyboard. A plain
/// [SafeArea] still left their room under Save, so Save floated over an empty
/// white gap above the keyboard and the form had less room to show the box
/// being typed in (RUNTIME_BUGS R-6, owner 2026-12-21).
class BarSafeArea extends StatelessWidget {
  const BarSafeArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: MediaQuery.viewInsetsOf(context).bottom == 0,
    child: child,
  );
}
