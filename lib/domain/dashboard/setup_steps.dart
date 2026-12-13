/// GET YOUR SHOP READY
///
/// The owner's checklist on Home: the things a new shop sets once so the
/// app's best parts start working (wallet points, discounts, the logo on
/// bills…), each with one tap to the page that sets it.
///
/// A step is shown only when the app **knows** whether it is done. A fact
/// that could not be read (no internet, no shop account) leaves its step
/// out: the card never tells the owner to do something already done.
library;

/// One thing to set up, in the order the card lists them.
enum SetupStep {
  shopDetails,
  logo,
  rewards,
  discounts,
  warranty,
  staff,
  customers,
  products;

  /// The page that sets it up.
  String get route => switch (this) {
    shopDetails => '/admin/settings/shop',
    logo => '/admin/settings/printing',
    rewards => '/admin/settings/rewards',
    discounts => '/admin/settings/discounts',
    warranty => '/admin/settings/warranty',
    staff => '/admin/staff',
    customers => '/admin/import-contacts',
    products => '/products',
  };
}

/// What the app knows about the shop. Null: not known (not read yet, or
/// could not be read), so that step is left out.
class SetupFacts {
  const SetupFacts({
    this.hasPhoneAndAddress,
    this.hasLogo,
    this.rewardsOn,
    this.hasDiscounts,
    this.hasWarranty,
    this.hasStaff,
    this.hasCustomers,
    this.hasProducts,
  });

  final bool? hasPhoneAndAddress;
  final bool? hasLogo;
  final bool? rewardsOn;
  final bool? hasDiscounts;
  final bool? hasWarranty;

  /// Somebody besides the owner works here, or has been invited.
  final bool? hasStaff;
  final bool? hasCustomers;
  final bool? hasProducts;

  bool? of(SetupStep step) => switch (step) {
    SetupStep.shopDetails => hasPhoneAndAddress,
    SetupStep.logo => hasLogo,
    SetupStep.rewards => rewardsOn,
    SetupStep.discounts => hasDiscounts,
    SetupStep.warranty => hasWarranty,
    SetupStep.staff => hasStaff,
    SetupStep.customers => hasCustomers,
    SetupStep.products => hasProducts,
  };
}

/// The checklist: every step whose state is known, in order.
class SetupChecklist {
  SetupChecklist(SetupFacts facts)
    : steps = [
        for (final s in SetupStep.values)
          if (facts.of(s) case final done?) (step: s, done: done),
      ];

  final List<({SetupStep step, bool done})> steps;

  int get done => steps.where((s) => s.done).length;
  int get total => steps.length;

  /// The steps still to do, in order.
  List<SetupStep> get toDo => [
    for (final s in steps)
      if (!s.done) s.step,
  ];

  /// Nothing left to do among what is known. A card with nothing known
  /// (everything unread) is not "finished": it is simply not shown.
  bool get finished => total > 0 && done == total;

  /// Every step's state is known (nothing left unread).
  bool get allKnown => total == SetupStep.values.length;

  /// Whether the card has anything to show.
  bool get worthShowing => toDo.isNotEmpty;
}
