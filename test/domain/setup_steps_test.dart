import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/dashboard/setup_steps.dart';

void main() {
  test('a step whose state is not known is left out, never shown as to do', () {
    final list = SetupChecklist(
      const SetupFacts(rewardsOn: false, hasDiscounts: true),
    );
    expect(list.steps.map((s) => s.step), [
      SetupStep.rewards,
      SetupStep.discounts,
    ]);
    expect(list.done, 1);
    expect(list.total, 2);
    expect(list.toDo, [SetupStep.rewards]);
    expect(list.allKnown, isFalse);
    expect(list.worthShowing, isTrue);
  });

  test('steps keep the card order, whatever is done', () {
    final list = SetupChecklist(
      const SetupFacts(
        hasPhoneAndAddress: true,
        hasLogo: false,
        rewardsOn: false,
        hasDiscounts: true,
        hasWarranty: false,
        hasStaff: false,
        hasCustomers: true,
        hasProducts: false,
      ),
    );
    expect(list.allKnown, isTrue);
    expect(list.finished, isFalse);
    expect(list.toDo, [
      SetupStep.logo,
      SetupStep.rewards,
      SetupStep.warranty,
      SetupStep.staff,
      SetupStep.products,
    ]);
    expect(list.done, 3);
  });

  test('finished only when every known step is done', () {
    const all = SetupFacts(
      hasPhoneAndAddress: true,
      hasLogo: true,
      rewardsOn: true,
      hasDiscounts: true,
      hasWarranty: true,
      hasStaff: true,
      hasCustomers: true,
      hasProducts: true,
    );
    final list = SetupChecklist(all);
    expect(list.finished, isTrue);
    expect(list.allKnown, isTrue);
    expect(list.worthShowing, isFalse);
    // Nothing known is not "finished": it is simply not shown.
    final none = SetupChecklist(const SetupFacts());
    expect(none.finished, isFalse);
    expect(none.worthShowing, isFalse);
  });

  test('each step opens the page that sets it up', () {
    expect(SetupStep.rewards.route, '/admin/settings/rewards');
    expect(SetupStep.discounts.route, '/admin/settings/discounts');
    expect(SetupStep.warranty.route, '/admin/settings/warranty');
    expect(SetupStep.shopDetails.route, '/admin/settings/shop');
    // The logo is set on the print details page.
    expect(SetupStep.logo.route, '/admin/settings/printing');
    expect(SetupStep.staff.route, '/admin/staff');
    expect(SetupStep.customers.route, '/admin/import-contacts');
    expect(SetupStep.products.route, '/products');
  });
}
