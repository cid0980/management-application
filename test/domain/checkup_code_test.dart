import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/checkup/checkup_code.dart';
import 'package:fm_shop/domain/inventory/condition_grade.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

/// The same sample as test/checkup_code_test.dart in the French Mobiles app:
/// if one changes, so must the other.
const sample =
    'FMC1|a|Redmi|22101316UG|29704890|'
    'camF:p,camB:f,spk:p,data:p,sim1:p,sim2:n';

PhoneCheckup read(String code) => PhoneCheckup.parse(code)!;

void main() {
  group('reading the code', () {
    test('the sample the other app writes', () {
      final c = read(sample);
      expect(c.apple, isFalse);
      expect(c.name, 'Redmi 22101316UG');
      expect(c.checkedAt.millisecondsSinceEpoch, 29704890 * 60000);
      expect(c.of(PhonePart.frontCamera), PartAnswer.works);
      expect(c.of(PhonePart.backCamera), PartAnswer.broken);
      expect(c.of(PhonePart.sim2), PartAnswer.notChecked);
      // Not in the code at all.
      expect(c.of(PhonePart.microphone), PartAnswer.notChecked);
    });

    test('any other code is not one, and a newer one is known as such', () {
      for (final other in [
        '',
        '8901234567890',
        'https://x.example/scan/12',
        'FMC1|a|b|c|0|spk:p',
        'FMC1|a|b|c|12|',
        'FMC1|a|b|c|99999999999999|spk:p',
      ]) {
        expect(PhoneCheckup.parse(other), isNull, reason: other);
        expect(PhoneCheckup.kindOf(other), CodeKind.other, reason: other);
      }
      expect(PhoneCheckup.kindOf('FMC2|a|x'), CodeKind.newer);
    });

    test('a part or an answer this app does not know is left out', () {
      final c = read('FMC1|i|Apple|iPhone 13|29704890|spk:p,laser:p,mic:z');
      expect(c.parts, {PhonePart.loudspeaker: PartAnswer.works});
      expect(c.name, 'iPhone 13');
    });
  });

  group('is it the right phone', () {
    final at = read(sample).checkedAt;
    CheckupDoubt? ask(
      String code,
      String brand,
      String model, [
      int hours = 1,
    ]) => doubtAbout(
      read(code),
      brand: brand,
      model: model,
      now: at.add(Duration(hours: hours)),
    );
    const iphone = 'FMC1|i|Apple|iPhone 13|29704890|spk:p';

    test('the same name is not asked about, however it is written', () {
      expect(ask(iphone, 'Apple', 'iPhone 13'), isNull);
      expect(ask(iphone, 'Apple', '13'), isNull);
      expect(ask(sample, 'Redmi', '22101316ug'), isNull);
      expect(ask(sample, '', ''), isNull);
    });
    test('a near name is still another phone', () {
      expect(ask(iphone, 'Apple', 'iPhone 13 Pro'), CheckupDoubt.otherName);
      expect(ask(sample, 'Redmi', 'Note 12'), CheckupDoubt.otherName);
    });
    test('an iPhone on another make', () {
      expect(ask(iphone, 'Samsung', 'Galaxy A54'), CheckupDoubt.otherKind);
      expect(ask(sample, 'Apple', 'iPhone 13'), CheckupDoubt.otherKind);
    });
    test('an old one', () {
      expect(ask(iphone, 'Apple', 'iPhone 13', 30), CheckupDoubt.old);
    });
  });

  test('Buy phone: not checked is left out, never a pass', () {
    expect(conditionFrom(read(sample), checklist: checklistFor('Redmi')), {
      'front_camera': true,
      'rear_camera': false,
      'loudspeaker': true,
      'mobile_data': true,
      'sim_slot_1': true,
    });
  });

  test('every condition check it answers is a real one', () {
    final keys = {
      for (final brand in ['Apple', 'Redmi'])
        for (final i in checklistFor(brand)) i.key,
    };
    expect(kConditionParts.keys.toSet().difference(keys), isEmpty);
  });

  group('hand-over', () {
    test('the usual lines have their test; the rest are by hand', () {
      expect(
        handOverTestFor('Front and rear camera', {}),
        HandOverTest.cameras,
      );
      expect(handOverTestFor('Display OK', {}), HandOverTest.byHand);
      expect(handOverTestFor('My own line', {}), HandOverTest.byHand);
    });
    test('the one picked in Settings wins, an unknown one does not', () {
      expect(
        handOverTestFor('Microphone', {'microphone': 'byHand'}),
        HandOverTest.byHand,
      );
      expect(
        handOverTestFor('Microphone', {'microphone': 'later'}),
        HandOverTest.microphone,
      );
    });
    test('a line about two parts passes only when both did', () {
      final c = read(sample);
      final cameras = handOverFinding(c, HandOverTest.cameras)!;
      expect(cameras.passed, isFalse);
      expect(cameras.broken, [PhonePart.backCamera]);
      final sims = handOverFinding(c, HandOverTest.sims)!;
      expect(sims.passed, isFalse);
      expect(sims.notChecked, [PhonePart.sim2]);
      expect(handOverFinding(c, HandOverTest.byHand), isNull);
    });
  });

  test('the picked tests are saved and read back; an old shop has none', () {
    final s = ShopSettings(checklistTests: {'microphone': 'byHand'});
    expect(ShopSettings.fromMap(s.toMap()).checklistTests, {
      'microphone': 'byHand',
    });
    expect(ShopSettings.fromMap(const {}).checklistTests, isEmpty);
    expect(s.copyWith(staffSeeCosts: true).checklistTests, isNotEmpty);
  });
}
