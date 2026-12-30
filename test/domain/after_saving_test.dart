import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/settings/after_saving.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  test('a shop that never chose works as before', () {
    final s = ShopSettings.fromMap(const {});
    for (final step in AfterStep.values) {
      expect(s.afterDo(step), step.usual, reason: step.name);
    }
    expect(s.afterDo(AfterStep.billPrint), AfterDo.ask);
    expect(s.afterDo(AfterStep.repairTerms), AfterDo.off);
    expect(s.afterDo(AfterStep.backRating), AfterDo.off);
  });

  test('what is chosen is read back, and nonsense reads as usual', () {
    final s = ShopSettings().copyWith(
      afterSaving: {
        AfterStep.billPrint: AfterDo.auto,
        AfterStep.repairLink: AfterDo.off,
      },
    );
    final back = ShopSettings.fromMap(s.toMap());
    expect(back.afterSaving, s.afterSaving);
    expect(afterSavingFrom('x'), isEmpty);
    // A part of a message is on or off only.
    expect(
      afterSavingFrom(const {
        'billPrint': 'often',
        'repairLink': 'ask',
        'gone': 'auto',
      }),
      isEmpty,
    );
  });
}
