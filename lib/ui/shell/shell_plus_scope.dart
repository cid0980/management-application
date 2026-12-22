import 'package:flutter/widgets.dart';

/// Says a page sits in the signed-in frame (AppShell), whose + above the bar
/// opens the page's own form on Expenses, Enquiries, Products, Customers,
/// Suppliers (owner, 2026-12-20) and the owner's Tasks (2026-12-22; see
/// `ActionDial.direct`). Those pages then
/// draw no Add button of their own, which used to stand right above the +
/// and open something else. Pumped on its own (a test), a page keeps its Add.
class ShellPlusScope extends InheritedWidget {
  const ShellPlusScope({super.key, required super.child});

  /// Whether the shell's + is this page's Add.
  static bool covers(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellPlusScope>() != null;

  @override
  bool updateShouldNotify(ShellPlusScope oldWidget) => false;
}
