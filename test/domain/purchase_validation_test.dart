import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/condition_grade.dart';
import 'package:fm_shop/domain/inventory/phone_sizes.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/purchase_validation.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';

/// A record that saves cleanly, which each test then breaks in one place.
SecondHandDevice _good({
  String brand = 'Samsung',
  String ram = '8GB',
  String rom = '128GB',
  String serial = '',
  DateTime? purchasedAt,
  String imei = '490154203237518',
  String imei2 = '',
  num purchasePrice = 6000,
  num askingPrice = 9000,
  List<String> photos = const ['photo://front'],
  String sellerName = 'Ramesh K',
  String sellerPhone = '9876543210',
  String sellerIdProof = 'Aadhaar 4412',
  String? signature = 'signature://captured',
  List<RepairCost> repairs = const [],
  String status = kAvailable,
  Map<String, bool?>? answers,
}) {
  final conditionAnswers = answers ?? const <String, bool?>{};
  return SecondHandDevice(
    id: 'x',
    brand: brand,
    model: 'Galaxy A54',
    ram: ram,
    rom: rom,
    serial: serial,
    purchasedAt: purchasedAt ?? DateTime(2026, 10, 26),
    imei: imei,
    imei2: imei2,
    status: status,
    grade: gradeForSave(
      answers: conditionAnswers,
      checklist: checklistFor(brand),
    ),
    conditionAnswers: conditionAnswers,
    repairs: repairs,
    purchasePrice: purchasePrice,
    askingPrice: askingPrice,
    photos: photos,
    sellerName: sellerName,
    sellerPhone: sellerPhone,
    sellerIdProof: sellerIdProof,
    sellerSignature: signature,
  );
}

void main() {
  test('a complete purchase saves with no errors', () {
    final result = validatePurchase(_good());
    expect(result.isValid, isTrue);
    expect(result.errors, isEmpty);
  });

  group('the device has to be identifiable', () {
    test('brand and model are needed', () {
      final result = validatePurchase(
        SecondHandDevice(id: 'x', brand: '', model: ''),
      );
      expect(result.errors, contains('brand'));
      expect(result.errors, contains('model'));
    });

    test('a size no phone has is refused (owner, 30 December 2026)', () {
      for (final ram in ['56GB', '7GB', '128GB']) {
        expect(validatePurchase(_good(ram: ram)).errors['ram'], kNoSuchRam);
      }
      for (final rom in ['44GB', '100GB', '3TB']) {
        expect(validatePurchase(_good(rom: rom)).errors['rom'], kNoSuchStorage);
      }
      for (final ram in ['4GB', '12GB', '1.5GB', '512MB']) {
        expect(
          validatePurchase(_good(ram: ram)).errors,
          isNot(contains('ram')),
        );
      }
      expect(validatePurchase(_good(rom: '1 TB')).isValid, isTrue);
      // Saved before this was checked: its paper still prints.
      expect(
        validateDeclaration(_good(ram: '56GB')).errors,
        isNot(contains('ram')),
      );
    });

    test('a missing IMEI blocks the save', () {
      expect(validatePurchase(_good(imei: '')).errors, contains('imei'));
    });

    test('a shop label typed into the IMEI field is refused', () {
      final result = validatePurchase(_good(imei: '26001'));
      expect(result.errors['imei'], contains('14 to 16 digits'));
    });

    test('the same number in both IMEI fields is a slip', () {
      final result = validatePurchase(
        _good(imei: '490154203237518', imei2: '490154203237518'),
      );
      expect(result.errors, contains('imei2'));
    });
  });

  group('stock is bought on a real IMEI (FM #40)', () {
    test('a bad check digit is refused', () {
      final result = validatePurchase(_good(imei: '123456789012345'));
      expect(result.errors, contains('imei'));
    });
  });

  group('sizes and battery (FM #21, #41)', () {
    test('battery health is 0 to 100', () {
      expect(
        validatePurchase(_good().copyWith(batteryHealth: 150)).errors,
        contains('batteryHealth'),
      );
      expect(
        validatePurchase(_good().copyWith(batteryHealth: 87)).errors,
        isNot(contains('batteryHealth')),
      );
    });
    test('RAM and storage are sizes, not any number', () {
      expect(
        validatePurchase(_good().copyWith(ram: '1234567890123')).errors,
        contains('ram'),
      );
      expect(
        validatePurchase(_good().copyWith(ram: '8GB', rom: '1 TB')).errors,
        isNot(contains('rom')),
      );
    });
  });

  test('a listing with no front view is not a listing', () {
    expect(
      validatePurchase(_good(photos: const [])).errors,
      contains('photos'),
    );
  });

  group('the seller, for the declaration', () {
    test('a name is needed', () {
      expect(
        validatePurchase(_good(sellerName: '  ')).errors,
        contains('sellerName'),
      );
    });

    test('a number that cannot be rung is refused', () {
      expect(
        validatePurchase(_good(sellerPhone: '12345')).errors,
        contains('sellerPhone'),
      );
    });

    test('a number written with +91 and spaces is accepted', () {
      expect(
        validatePurchase(_good(sellerPhone: '+91 98765 43210')).isValid,
        isTrue,
      );
    });
  });

  test('what was paid is needed', () {
    expect(
      validatePurchase(_good(purchasePrice: 0)).errors,
      contains('purchasePrice'),
    );
  });

  group('repairs', () {
    test('a negative repair cost is refused', () {
      final result = validatePurchase(
        _good(
          repairs: const [RepairCost(description: 'Display', amount: -100)],
        ),
      );
      expect(result.errors, contains('repairs'));
    });

    test('a costed repair has to say what it was', () {
      final result = validatePurchase(
        _good(repairs: const [RepairCost(description: '', amount: 500)]),
      );
      expect(result.errors, contains('repairs'));
    });

    test('a zero-cost note is allowed', () {
      final result = validatePurchase(
        _good(repairs: const [RepairCost(description: 'Cleaned', amount: 0)]),
      );
      expect(result.isValid, isTrue);
    });
  });

  group('what the counter app also requires', () {
    test('RAM and storage are needed', () {
      final result = validatePurchase(_good(ram: '', rom: ''));
      expect(result.errors.keys, containsAll(['ram', 'rom']));
    });

    test('an old record with the one-box variant is not made invalid', () {
      final old = _good(ram: '', rom: '');
      final legacy = SecondHandDevice.fromMap('x', {
        ...old.toMap(),
        'variant': '8/128',
      });
      final result = validatePurchase(legacy);
      expect(result.errors.keys, isNot(contains('ram')));
    });

    test('an iPhone needs its serial; anything else does not', () {
      expect(
        validatePurchase(_good(brand: 'Apple')).errors,
        contains('serial'),
      );
      expect(
        validatePurchase(_good(brand: 'Apple', serial: 'F2LX1234')).isValid,
        isTrue,
      );
      expect(validatePurchase(_good()).errors, isNot(contains('serial')));
    });

    // Owner, 2026-12-21: staff buy with no selling price; the phone waits
    // until an admin sets one. A price below nothing is still wrong.
    test('no selling price is allowed: the phone waits for one', () {
      final r = validatePurchase(_good(askingPrice: 0));
      expect(r.errors, isNot(contains('askingPrice')));
      expect(r.warnings, isNot(contains('askingPrice')));
      expect(
        validatePurchase(_good(askingPrice: -5)).errors,
        contains('askingPrice'),
      );
    });

    test('an unchecked phone is not a warning — every check starts passed', () {
      final result = validatePurchase(_good(answers: const {}));
      expect(result.isValid, isTrue);
      expect(result.warnings, isNot(contains('grade')));
    });
  });

  group('warnings the shop is allowed to overrule', () {
    test('a clearance price warns but saves', () {
      final result = validatePurchase(
        _good(purchasePrice: 9000, askingPrice: 8500),
      );
      expect(result.isValid, isTrue);
      expect(result.warnings, contains('askingPrice'));
    });

    test('sellable while damaged is called out', () {
      final result = validatePurchase(
        _good(status: kAvailable, answers: const {'physical_damage': false}),
      );
      expect(result.isValid, isTrue);
      expect(result.warnings['status'], contains('Physical Damage'));
    });
  });

  group('printing the declaration asks for more than saving does', () {
    test('the same record that saves cannot print unsigned', () {
      final unsigned = _good(signature: null);
      expect(validatePurchase(unsigned).isValid, isTrue);
      expect(validateDeclaration(unsigned).errors, contains('sellerSignature'));
    });

    test('an ID proof reference is needed to print', () {
      final noId = _good(sellerIdProof: '');
      expect(validatePurchase(noId).isValid, isTrue);
      expect(validateDeclaration(noId).errors, contains('sellerIdProof'));
    });

    test('photos of both sides of the ID card are a proof too: it prints, and '
        'the record says so (the bug was: photos taken, "no ID proof")', () {
      final photos = _good(sellerIdProof: '')
          .copyWith(idCardPhotos: const ['fs://front.jpg', 'fs://back.jpg']);
      expect(photos.hasIdProof, isTrue);
      expect(photos.idWasChecked, isTrue);
      expect(
        validateDeclaration(photos).errors,
        isNot(contains('sellerIdProof')),
      );
      // One side only is not enough.
      final half = _good(sellerIdProof: '')
          .copyWith(idCardPhotos: const ['fs://front.jpg', '']);
      expect(half.hasIdProof, isFalse);
      expect(validateDeclaration(half).errors, contains('sellerIdProof'));
    });

    test('a fully signed record prints', () {
      expect(validateDeclaration(_good()).isValid, isTrue);
    });

    test('a save error is a print error too — one validator', () {
      final result = validateDeclaration(_good(photos: const []));
      expect(result.errors, contains('photos'));
    });
  });

  group('a phone bought dead or with no display (owner, 2026-12-17)', () {
    SecondHandDevice dead(String cameIn, List<String> notSure) => _good(
      brand: 'Apple',
      imei: '',
      ram: '',
      rom: '',
    ).copyWith(model: '', cameIn: cameIn, notSure: notSure);

    test('no IMEI or serial is needed, and Not sure is an answer', () {
      for (final c in [kIntakeDead, kIntakeNoDisplay]) {
        final r = validatePurchase(dead(c, ['model', 'ram', 'rom']));
        expect(r.errors, isEmpty);
      }
    });

    test('left empty is not an answer', () {
      final r = validatePurchase(dead(kIntakeDead, const []));
      expect(r.errors.keys, {'model', 'ram', 'rom'});
    });

    test('everything else is still needed', () {
      final r = validatePurchase(
        dead(kIntakeDead, ['model', 'ram', 'rom']).copyWith(
          brand: '',
          purchasePrice: 0,
          photos: const [''],
          sellerName: '',
        ),
      );
      expect(
        r.errors.keys,
        containsAll(['brand', 'purchasePrice', 'photos', 'sellerName']),
      );
    });

    test('a wrong IMEI is still refused', () {
      final r = validatePurchase(
        dead(kIntakeDead, ['model', 'ram', 'rom']).copyWith(imei: '1234'),
      );
      expect(r.errors, contains('imei'));
    });

    test('a working phone, or one from before the question, is as before', () {
      for (final c in ['', kIntakeWorks]) {
        final r = validatePurchase(dead(c, ['model', 'ram', 'rom']));
        expect(
          r.errors.keys,
          containsAll(['model', 'ram', 'rom', 'imei', 'serial']),
        );
      }
    });

    test('it is kept on the record, and not written on others', () {
      final d = dead(kIntakeDead, ['model']).copyWith(checkupId: 's1');
      final back = SecondHandDevice.fromMap('x', d.toMap());
      expect(
        (back.cameIn, back.notSure.single, back.checkupId),
        (kIntakeDead, 'model', 's1'),
      );
      expect(_good().toMap().keys, isNot(contains('cameIn')));
    });
  });

  group('bug review 2026-12-23', () {
    test('#29: only the ID kind picked, with no number, is no ID proof', () {
      final kindOnly = _good(sellerIdProof: 'Aadhaar');
      expect(kindOnly.hasIdProof, isFalse);
      expect(validateDeclaration(kindOnly).errors, contains('sellerIdProof'));
      expect(_good(sellerIdProof: 'Other').hasIdProof, isFalse);
      // A number, with or without its kind, is a proof, as before.
      expect(_good(sellerIdProof: 'Aadhaar 4412').hasIdProof, isTrue);
      expect(_good(sellerIdProof: '4412').hasIdProof, isTrue);
      // Photos of both sides still count without a number.
      expect(
        _good(sellerIdProof: 'Aadhaar')
            .copyWith(idCardPhotos: const ['fs://front.jpg', 'fs://back.jpg'])
            .hasIdProof,
        isTrue,
      );
    });

    test('#34: a price lowered below what was already paid is caught', () {
      final paid = _good(purchasePrice: 6000).copyWith(
        sellerPayments: const [SellerPayment(amount: 5000, method: 'Cash')],
      );
      expect(priceBelowPaid(paid), isFalse);
      expect(priceBelowPaid(paid.copyWith(purchasePrice: 5000)), isFalse);
      expect(priceBelowPaid(paid.copyWith(purchasePrice: 4000)), isTrue);
      // A record from before payments were kept was paid its price, so its
      // price can be corrected.
      expect(priceBelowPaid(_good(purchasePrice: 4000)), isFalse);
    });

    test('#32: setting the price on an old phone skips what it already '
        'failed, on boxes left as they were', () {
      // Bought before the check digit was checked, and with no front photo.
      final old = _good(imei: '490154203237519', photos: const []);
      final storedProblems = validatePurchase(old).errors.keys.toSet();
      expect(storedProblems, containsAll(['imei', 'photos']));

      // Only the price changed, with the form's six empty photo places.
      final priced = old.copyWith(
        askingPrice: 11000,
        photos: const ['', '', '', '', '', ''],
      );
      final left = withoutOldProblems(
        validatePurchase(priced),
        stored: old,
        edited: priced,
        storedProblems: storedProblems,
      );
      expect(left.isValid, isTrue);

      // An IMEI typed now is checked as on any edit.
      final retyped = priced.copyWith(imei: '490154203237510');
      expect(
        withoutOldProblems(
          validatePurchase(retyped),
          stored: old,
          edited: retyped,
          storedProblems: storedProblems,
        ).errors.keys,
        contains('imei'),
      );

      // The selling price itself is always checked.
      final negative = priced.copyWith(askingPrice: -1);
      expect(
        withoutOldProblems(
          validatePurchase(negative),
          stored: old.copyWith(askingPrice: -1),
          edited: negative,
          storedProblems: {...storedProblems, 'askingPrice'},
        ).errors.keys,
        contains('askingPrice'),
      );
    });
  });
}
