/// THE NEXT STEP OF A REPAIR
///
/// A repair page shows ONE big button: what usually happens next. Received
/// phones are started, worked-on phones are marked ready, ready phones are
/// handed back, and a handed-back one is printed. Everything else (waiting for
/// parts, back a step, edit, charge, a part from stock) is in "More".
///
/// One rule in one place, so the page, its tests and the tour agree on what
/// the button is.
library;

import 'order_state.dart';

enum RepairStepKind {
  /// Received: start work.
  start,

  /// Being worked on: the work is done.
  ready,

  /// Waiting for a part or for the customer's yes: back to work.
  resume,

  /// Ready: the hand-over page (checks, price, how they paid).
  handBack,

  /// Handed back or returned: the final bill.
  printBill,
}

class RepairStep {
  const RepairStep(this.kind, {this.target, this.from});
  final RepairStepKind kind;

  /// The status this step sets, when it sets one.
  final String? target;

  /// The waiting status a [RepairStepKind.resume] picks up from.
  final String? from;
}

/// What the main button of a repair in [status] does.
RepairStep nextStepFor(String? status) {
  if (isClosed(status)) return const RepairStep(RepairStepKind.printBill);
  if (isReady(status)) return const RepairStep(RepairStepKind.handBack);
  return switch (status) {
    'Received' => const RepairStep(RepairStepKind.start, target: 'In Progress'),
    'Parts Awaiting' || 'Awaiting Customer Approval' => RepairStep(
      RepairStepKind.resume,
      target: 'In Progress',
      from: status,
    ),
    // In Progress, and a status this build does not know (an older
    // spelling): the work is under way, so the next step is "ready".
    _ => const RepairStep(RepairStepKind.ready, target: kReadyStatus),
  };
}
