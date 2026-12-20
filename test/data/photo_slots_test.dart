// One storage number, one photo: a number kept from a failed upload goes to
// the next photo only, so two photos sent at the same time can never be
// stored under the same name (20 Dec 2026: a phone's front photo was
// replaced by the seller's ID card that way).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/photo_slots.dart';

void main() {
  test('nothing kept: every photo asks the counter for a new number', () {
    final slots = PhotoSlotKeeper();
    expect(slots.take('2026-12'), isNull);
    expect(slots.take('2026-12'), isNull);
  });

  test('a number given back goes to one photo, not two', () {
    final slots = PhotoSlotKeeper();
    slots.giveBack('2026-12', 41);
    expect(slots.take('2026-12'), 41);
    // A second photo sent at the same time gets a new number.
    expect(slots.take('2026-12'), isNull);
  });

  test('a number from another month is not used', () {
    final slots = PhotoSlotKeeper();
    slots.giveBack('2026-11', 7);
    expect(slots.take('2026-12'), isNull);
  });

  test('a photo whose upload failed again gives the number back', () {
    final slots = PhotoSlotKeeper();
    slots.giveBack('2026-12', 41);
    final taken = slots.take('2026-12')!;
    slots.giveBack('2026-12', taken);
    expect(slots.take('2026-12'), 41);
  });
}
