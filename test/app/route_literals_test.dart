// Every page address written in the app's code must be one the router has.
// A wrong one (the "Set up attendance" button went to /settings/attendance
// instead of /admin/settings/attendance) shows "No screen for ..." and no
// other test notices, because widget tests do not run the real router.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every literal page address in lib/ starts with a real router path', () {
    final router = File('lib/app/router.dart').readAsStringSync();
    final tops = RegExp(r"path: '(/[^':]*)")
        .allMatches(router)
        .map((m) => m.group(1)!)
        .toSet();
    tops.add('/more'); // kMorePath, written as a constant in the router
    expect(tops, contains('/admin/settings'));

    final call = RegExp(
      r"""(?:openPage\(\s*context,|\.go\(|\.push\(|route:|payload:)\s*'(/[^'$?]*)""",
    );
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      for (final m in call.allMatches(text)) {
        final path = m.group(1)!;
        final ok = tops.any((t) => path == t || path.startsWith('$t/'));
        if (!ok) bad.add('${f.path}: $path');
      }
    }
    expect(bad, isEmpty, reason: 'No such page in the router: $bad');
  });
}
