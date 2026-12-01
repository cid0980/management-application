import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';

/// A person as stored on an old record: a name, or (before names were kept)
/// a login email. Shown as a name: the signed-in person's own name for their
/// own email, otherwise the part before the @ (report 3 #7).
String personLabel(BuildContext context, String stored) {
  final s = stored.trim();
  if (!s.contains('@')) return s;
  try {
    final me = context.read<AuthState>().user;
    if (me != null && me.email.toLowerCase() == s.toLowerCase()) {
      return me.label;
    }
  } on ProviderNotFoundException {
    // Pumped bare in a test.
  }
  return s.split('@').first;
}
