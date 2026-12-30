import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/shop_sound.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <String>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ShopSound.enabled = true;
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemSound.play' ||
              call.method == 'HapticFeedback.vibrate') {
            calls.add('${call.method} ${call.arguments}');
          }
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  test('a scan or a save is a click and a firm buzz', () async {
    ShopSound.done();
    await Future<void>.delayed(Duration.zero);
    expect(calls, hasLength(2));
    expect(calls.join(), contains('SystemSoundType.click'));
    expect(calls.join(), contains('mediumImpact'));
  });

  test('a row of a wheel is a click and a buzz that can be felt', () async {
    ShopSound.tick();
    await Future<void>.delayed(Duration.zero);
    expect(calls, hasLength(2));
    expect(calls.join(), contains('lightImpact'));
  });

  test('a problem is two buzzes, no click', () async {
    ShopSound.problem();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(calls.where((c) => c.contains('heavyImpact')), hasLength(2));
    expect(calls.join(), isNot(contains('SystemSoundType.click')));
  });

  test(
    'switched off in Settings, nothing at all — and it is remembered',
    () async {
      await ShopSound.setEnabled(false);
      ShopSound.done();
      ShopSound.tick();
      ShopSound.problem();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(calls, isEmpty);

      ShopSound.enabled = true;
      await ShopSound.load();
      expect(ShopSound.enabled, isFalse);
      await ShopSound.setEnabled(true);
      await ShopSound.load();
      expect(ShopSound.enabled, isTrue);
    },
  );
}
