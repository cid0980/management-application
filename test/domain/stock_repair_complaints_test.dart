import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/condition_grade.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_repair.dart';
import 'package:fm_shop/domain/service/complaints.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';

SecondHandDevice _phone({
  String brand = 'Redmi',
  String cameIn = '',
  Map<String, bool?> answers = const {},
  List<RepairCost> repairs = const [],
}) => SecondHandDevice(
  id: 'sh-1',
  brand: brand,
  model: 'Note 12',
  cameIn: cameIn,
  conditionAnswers: answers,
  repairs: repairs,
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

  test('bought showing nothing: goes to the bench with the display broken, '
      'as Take in a repair ticks it', () {
    expect(complaintsFromPurchase(_phone(cameIn: kIntakeNoDisplay)), [
      'Display broken',
    ]);
    expect(complaintsFromPurchase(_phone(cameIn: kIntakeWorks)), isEmpty);
  });

  test('a fault a repair line already names was fixed: not ticked again', () {
    final complaints = complaintsFromPurchase(
      _phone(
        cameIn: kIntakeNoDisplay,
        answers: const {'rear_camera': false, 'wifi': false},
        repairs: const [
          RepairCost(description: 'display broken, Wi-Fi not working', amount: 900),
          RepairCost(description: 'Battery', amount: 300),
        ],
      ),
    );
    expect(complaints, ['Rear camera fault']);
  });

  test('the purchase form asks the same way before the phone is saved', () {
    expect(
      complaintsFromCondition(
        brand: 'Apple',
        cameIn: kIntakeDead,
        answers: const {'sim_slot': false, 'front_camera': true},
      ),
      ['Dead / no power', 'SIM not detected'],
    );
  });

  test('notYetRepaired keeps the order and matches whole names only', () {
    expect(
      notYetRepaired(
        ['Display broken', 'Battery draining', 'Not charging'],
        const [RepairCost(description: 'Battery', amount: 400)],
      ),
      ['Display broken', 'Battery draining', 'Not charging'],
    );
    expect(
      notYetRepaired(
        ['Display broken', 'Back glass, frame'],
        const [RepairCost(description: 'Back glass, frame', amount: 400)],
      ),
      ['Display broken'],
    );
    expect(notYetRepaired(['Other'], const []), ['Other']);
  });
}
