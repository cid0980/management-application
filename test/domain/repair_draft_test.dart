import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/shared_prefs_draft_store.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/service/repair_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (name, make) in <(String, DraftStore Function())>[
    ('in memory', InMemoryDraftStore.new),
    ('on disk', SharedPrefsDraftStore.new),
  ]) {
    test('$name: every new repair is found, newest first; an edit, another '
        'form and another shop are not', () async {
      SharedPreferences.setMockInitialValues({});
      final store = make();
      // The one draft of the app before this one.
      await store.write(draftKey('service'), {'customerName': 'Old'});
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await store.write(newRepairDraftKey(DateTime(2026, 3, 2)), {
        'customerName': 'New',
        'shopId': 's1',
      });
      await store.write(draftKey('service', id: 'so-12'), {'brand': 'Edit'});
      await store.write(draftKey('sale'), {'customerName': 'Sale'});
      await store.write(newRepairDraftKey(DateTime(2026, 3, 3)), {
        'customerName': 'Elsewhere',
        'shopId': 's2',
      });
      await store.write(newRepairDraftKey(DateTime(2026, 3, 4)), {
        'technician': 'Suresh',
        'advanceMethod': 'Cash',
        'lockType': 'None',
      });
      final found = await readRepairDrafts(store, shopId: 's1');
      expect(found.map((d) => d.name), ['New', 'Old']);
    });
  }

  test('a damaged draft does not hide the others', () async {
    SharedPreferences.setMockInitialValues({
      '$kRepairDraftPrefix-1': 'not json',
      '$kRepairDraftPrefix-2': '{"customerName":"Priya"}',
    });
    final found = await readRepairDrafts(SharedPrefsDraftStore());
    expect(found.single.name, 'Priya');
  });

  test('what is left, step by step', () {
    List<IntakeStep> left(Map<String, Object?> v) =>
        RepairDraft(FormDraft(key: 'k', values: v)).left;
    final phone = {
      'customerPhone': '9876543210',
      'condition': 'dead',
      'brand': 'Samsung',
    };
    expect(left({}), IntakeStep.values);
    expect(left(phone), IntakeStep.values);
    expect(left({...phone, 'modelNotSure': true}), [
      IntakeStep.issues,
      IntakeStep.money,
    ]);
    expect(
      left({
        ...phone,
        'model': 'A16',
        'complaints': ['Not charging'],
        'estimatedPrice': '900',
      }),
      isEmpty,
    );
    // A dead phone's front and back photos are still to take.
    final rest = {
      ...phone,
      'model': 'A16',
      'complaints': ['Not charging'],
      'estimatedPrice': '900',
      'photosNeeded': true,
    };
    expect(left(rest), [IntakeStep.issues]);
    expect(left({...rest, 'frontPhoto': 'f'}), [IntakeStep.issues]);
    expect(left({...rest, 'frontPhoto': 'f', 'backPhoto': 'b'}), isEmpty);
    expect(left({...rest, 'condition': 'works'}), isEmpty);
  });
}
