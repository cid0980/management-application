import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// The clock and the battery, drawn dark: the app's pages are white.
///
/// A page with a dark top (Home) says so itself with its own region, and an
/// app bar does too. A page with neither kept whatever the page before it had
/// set: after Home, white on white (seen on the owner's phone, 2026-12-17).
class SystemBars extends StatelessWidget {
  const SystemBars({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: AppTheme.surface,
    ),
    child: child,
  );
}
