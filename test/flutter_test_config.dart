import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/last_payment_method.dart';
import 'package:fm_shop/ui/widgets/assistant/assistant_bubble.dart';
import 'package:fm_shop/ui/widgets/chase_border.dart';
import 'package:fm_shop/ui/widgets/shop_sound.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

/// Runs around every test file. What the app keeps for the session — the
/// words typed in each list's search box — must not leak from one test into
/// the next, as it would not between two people at the counter.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    SearchMemory.clear();
    ShopSound.enabled = true;
    LastPaymentMethod.reset();
    // The light round Home's box goes round once, so a page can settle.
    ChaseBorder.loops = false;
    // The assistant floats over every page: tests that are not about it
    // run without it, so their taps land where they always did
    // (test/ui/assistant_test.dart turns it on).
    AssistantBubble.enabled = false;
    // Nor does its line speak up over a page by itself.
    AssistantBubble.peek = false;
  });
  await testMain();
}
