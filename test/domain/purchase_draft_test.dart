import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/checkup/checkup.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_repair.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  group('the drafts of phones being bought', () {
    test('the old single draft and a repair\'s are found; edits, empty ones '
        'and another shop\'s are not', () async {
      final store = InMemoryDraftStore();
      await store.write(draftKey('second_hand'), {'brand': 'Old'});
      await store.write(newPurchaseDraftKey(DateTime(2026)), {'brand': 'New'});
      await store.write(draftKey('second_hand', id: 'repair-so-9'), {
        'brand': 'Job',
      });
      await store.write(draftKey('second_hand', id: 'sh-1'), {'brand': 'Edit'});
      await store.write('$kPurchaseDraftPrefix-5', {
        'purchasedAt': '2026-12-17T00:00:00.000',
        'payMethod': 'Cash',
        'photos': ['', ''],
        'step': 2,
      });
      await store.write('$kPurchaseDraftPrefix-6', {
        'brand': 'Other',
        'shopId': 'b',
      });
      final found = await readPurchaseDrafts(store, shopId: 'a');
      expect({for (final d in found) d.device}, {'Old', 'New', 'Job'});
      expect(found.firstWhere((d) => d.device == 'Job').jobId, 'so-9');
      expect(found.firstWhere((d) => d.device == 'Old').jobId, '');
    });

    test('what is left to do, for a dead phone', () {
      PurchaseDraft d(Map<String, Object?> v) =>
          PurchaseDraft(FormDraft(key: 'k', values: v));
      final dead = {
        'cameIn': kIntakeDead,
        'sellerName': 'Ravi',
        'sellerPhone': '9000000001',
        'brand': 'Vivo',
        'notSure': ['model', 'ram', 'rom'],
        'purchasePrice': '900',
        'askingPrice': '1500',
        'photos': ['p', ''],
        'sellerSignature': 's',
      };
      expect(d(dead).left, isEmpty);
      expect(d(dead).modelNotSure, isTrue);
      expect(d({...dead, 'cameIn': kIntakeWorks}).left, [PurchaseStep.phone]);
      expect(d(const {}).left, PurchaseStep.values);
      // No selling price yet is nothing left to do on Money: the phone
      // waits for an admin to set it (bug review 2026-12-23, #35).
      expect(d({...dead, 'askingPrice': ''}).left, isEmpty);
      expect(d({...dead, 'purchasePrice': ''}).left, [PurchaseStep.money]);
    });
  });

  group('locks, check after check', () {
    CheckupResult result(Map<String, String> locks) => CheckupResult.fromMap({
      'findings': [
        for (final e in locks.entries)
          {
            'key': e.key,
            'status': e.value,
            'value': 'r***@gmail.com',
            'blocking': true,
          },
      ],
    });

    test('one goes only when it was read as gone', () {
      final first = locksAfter(
        result({kGoogleLock: 'fail', kBrandLock: 'fail'}),
        const [],
      );
      expect(first.map((l) => l.key), [kGoogleLock, kBrandLock]);
      final second = locksAfter(
        result({kGoogleLock: 'pass', kBrandLock: 'unknown'}),
        first,
      );
      expect(second.map((l) => l.key), [kBrandLock]);
      expect(locksAfter(result({kBrandLock: 'pass'}), second), isEmpty);
      expect(PhoneLock.tryParse(second.single.toMap())!.key, kBrandLock);
    });

    test('"No locks" needs every lock answered', () {
      expect(result({kGoogleLock: 'pass'}).locksClear, isTrue);
      expect(result(const {}).locksClear, isFalse);
      expect(
        result({kGoogleLock: 'pass', kCompanyLock: 'unknown'}).locksClear,
        isFalse,
      );
    });
  });

  test('a dead phone takes its model and IMEI from its repair, and nothing '
      'else changes', () {
    const phone = SecondHandDevice(
      id: 'p',
      brand: 'Vivo',
      model: '',
      cameIn: kIntakeDead,
      notSure: ['model', 'ram'],
    );
    const job = ServiceOrder(
      id: 'j',
      brand: 'Vivo',
      model: 'Y21',
      imei: '356938035643809',
    );
    final d = withDetailsFromJob(phone, job);
    expect((d.model, d.imei), ('Y21', '356938035643809'));
    expect(d.notSure, ['ram']);
    final known = phone.copyWith(model: 'Y20', imei: '490154203237518');
    final kept = withDetailsFromJob(known, job);
    expect((kept.model, kept.imei), ('Y20', '490154203237518'));
    final works = phone.copyWith(cameIn: kIntakeWorks);
    expect(withDetailsFromJob(works, job).imei, '');
  });
}
