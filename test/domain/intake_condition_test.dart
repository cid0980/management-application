import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/printing/sticker_details.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';
import 'package:fm_shop/domain/service/order_validation.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/option_learning.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

ServiceOrder job({
  String condition = '',
  String model = 'A16',
  bool notSure = false,
  String imei = '',
  String lockType = 'None',
  String lockValue = '',
  String front = '',
  String back = '',
}) => ServiceOrder(
  id: 'a',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: model,
  modelNotSure: notSure,
  condition: condition,
  imei: imei,
  lockType: lockType,
  lockValue: lockValue,
  frontPhoto: front,
  backPhoto: back,
  complaints: const ['Not charging'],
  estimatedPrice: 500,
  receivedAt: DateTime(2026, 3, 1),
  expectedCompletionAt: DateTime(2026, 3, 4),
);

void main() {
  test('the form asks whether the phone works; an old job is not asked', () {
    expect(
      validateOrder(job(), intake: true).errors.keys,
      contains('condition'),
    );
    expect(validateOrder(job()).errors, isEmpty);
    expect(
      validateOrder(job(condition: kIntakeWorks), intake: true).errors,
      isEmpty,
    );
  });

  test('"Not sure" is a model only for a phone that cannot be looked at', () {
    bool refused(String condition, bool notSure) =>
        validateOrder(job(condition: condition, model: '', notSure: notSure))
            .errors
            .containsKey('model');
    expect(refused(kIntakeDead, true), isFalse);
    expect(refused(kIntakeNoDisplay, true), isFalse);
    expect(refused(kIntakeDead, false), isTrue);
    expect(refused(kIntakeWorks, true), isTrue);
    expect(refused('', true), isTrue);
  });

  test('the shared check never asks for photos, so an older job without one '
      'still opens and prints; the form asks for the one a new job needs', () {
    expect(validateOrder(job(condition: kIntakeDead)).errors, isEmpty);
    expect(
      validateOrder(
        job(condition: kIntakeDead, front: 'fs://a', back: 'fs://b'),
      ).errors,
      isEmpty,
    );
    expect(validateOrder(job(condition: kIntakeWorks)).errors, isEmpty);
  });

  test('a dead phone is not nagged about its IMEI or its lock', () {
    final w = validateOrder(
      job(condition: kIntakeDead, lockType: kLockUnchecked),
    ).warnings;
    expect(w.containsKey('imei'), isFalse);
    expect(w.containsKey('lockValue'), isFalse);
    expect(
      validateOrder(job(condition: kIntakeWorks)).warnings.keys,
      contains('imei'),
    );
  });

  test('what is missing, and nothing for a phone that worked', () {
    expect(missingDetails(job(model: '')), isEmpty);
    expect(missingDetails(job(condition: kIntakeWorks)), isEmpty);
    expect(
      missingDetails(
        job(condition: kIntakeDead, model: '', lockType: kLockUnchecked),
      ),
      MissingDetail.values,
    );
    // The customer told us the code: that is enough to get in.
    expect(
      missingDetails(
        job(
          condition: kIntakeDead,
          imei: '356789104523871',
          lockType: kLockUnchecked,
          lockValue: '4821',
        ),
      ),
      isEmpty,
    );
  });

  test('kept through a save and a read; an old record reads as before', () {
    final back = ServiceOrder.fromMap(
      'a',
      job(
        condition: kIntakeDead,
        model: '',
        notSure: true,
        front: 'fs://a',
        back: 'fs://b',
      ).toMap(),
    );
    expect(back.condition, kIntakeDead);
    expect(back.modelNotSure, isTrue);
    expect((back.frontPhoto, back.backPhoto), ('fs://a', 'fs://b'));
    final old = ServiceOrder.fromMap('a', const {'brand': 'Samsung'});
    expect(old.condition, '');
    expect(isUntestable(old.condition), isFalse);
    expect(old.toMap().containsKey('condition'), isFalse);
  });

  test('"Can\'t check now" never joins the shop\'s lock types, nor the '
      'sticker', () {
    final learned = serviceIntakeValues(lockType: kLockUnchecked);
    expect(learned.values[OptionKind.lockTypes], isEmpty);
    // Nor does an old repair bring back a lock type that was taken out.
    expect(
      serviceIntakeValues(lockType: 'Fingerprint').values[OptionKind.lockTypes],
      isEmpty,
    );
    expect(
      repairStickerDetails(
        job(condition: kIntakeDead, lockType: kLockUnchecked),
      ).containsKey(StickerField.lock),
      isFalse,
    );
  });

  test('earlier repairs: the same number however written, newest first', () {
    ServiceOrder o(String id, String phone, int day) => ServiceOrder(
      id: id,
      customerPhone: phone,
      receivedAt: DateTime(2026, 3, day),
    );
    final all = [
      o('a', '9876543210', 1),
      o('b', '+91 98765 43210', 5),
      o('c', '9000000000', 6),
    ];
    expect(earlierRepairs(all, '98765 43210').map((x) => x.id), ['b', 'a']);
    expect(earlierRepairs(all, '9876543210', excludeId: 'b').map((x) => x.id), [
      'a',
    ]);
    // A half-typed number matches nobody.
    expect(earlierRepairs(all, '98765'), isEmpty);
    expect(earlierRepairs(all, ''), isEmpty);
  });
}
