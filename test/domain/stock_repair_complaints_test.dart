import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/condition_grade.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_repair.dart';
import 'package:fm_shop/domain/service/complaints.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';

SecondHandDevice _phone({
  String brand = 'Redmi',
  String cameIn = '',
  Map<String, bool?> answers = const {},
}) => SecondHandDevice(
  id: 'sh-1',
  brand: brand,
  model: 'Note 12',
  cameIn: cameIn,
  conditionAnswers: answers,
);

void main() {
  test('every complaint a checklist line maps to is on the default list', () {
    for (final complaint in kChecklistComplaints.values) {
      expect(kComplaintTypes, contains(complaint));
    }
  });

  test('every mapped line is a real checklist line', () {
    final keys = {
      for (final i in [...kCommonChecks, ...kIphoneChecks, ...kAndroidChecks])
        i.key,
    };
    for (final key in kChecklistComplaints.keys) {
      expect(keys, contains(key));
    }
  });

  test('nothing ticked wrong: nothing starts ticked', () {
    expect(complaintsFromPurchase(_phone()), isEmpty);
  });

  test('faults found when bought start ticked, in checklist order, once', () {
    final complaints = complaintsFromPurchase(
      _phone(
        answers: const {
          'rear_camera': false,
          'front_camera': false,
          'power_button': false,
          'volume_buttons': false,
          'wifi': true,
          'loudspeaker': null,
        },
      ),
    );
    expect(complaints, [
      'Front camera fault',
      'Rear camera fault',
      'Buttons not working',
    ]);
  });

  test('a fault with no clear complaint is left for the person', () {
    expect(
      complaintsFromPurchase(
        _phone(answers: const {'display_clarity': false, 'flashlight': false}),
      ),
      isEmpty,
    );
  });

  test('an iPhone uses its own checklist', () {
    expect(
      complaintsFromPurchase(
        _phone(brand: 'Apple', answers: const {'sim_slot': false}),
      ),
      ['SIM not detected'],
    );
  });

  test('bought dead: goes to the bench as dead', () {
    expect(complaintsFromPurchase(_phone(cameIn: kIntakeDead)), [
      'Dead / no power',
    ]);
  });
}
