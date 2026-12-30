/// IS THIS ORDER GOOD TO SAVE
///
/// One validator, both save paths. The service intake is where this rule came
/// from: the two dates were checked on "Save" and not on "Save & Print", so a
/// job card went out carrying an Invalid Date, and the order it was printed
/// for then read as neither overdue nor due nor anything else.
///
/// `requireOrderDates` is the one that throws, and it stays that way — a
/// caller cannot forget to look at an exception. This wraps it so a form can
/// put the message under the field instead of catching.
library;

import '../inventory/imei.dart';
import '../common/money.dart';
import 'checklist.dart';
import 'intake_condition.dart';
import 'order_state.dart';
import 'service_order.dart';

class OrderValidation {
  const OrderValidation(this.errors, this.warnings);

  final Map<String, String> errors;
  final Map<String, String> warnings;

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

/// [intake] is true on the form a new repair is taken in with: it asks
/// whether the phone works. The one photo a new repair needs is asked by the
/// form itself (service_form_sheet.dart), which knows whether photos can be
/// added; never here, so older jobs still open and print. [warrantyReturn]: the
/// phone came back under the shop's warranty ([isWarrantyReturn]), so a 0
/// estimate is allowed for it; every other job still needs one.
OrderValidation validateOrder(
  ServiceOrder order, {
  bool intake = false,
  bool warrantyReturn = false,
}) {
  final untestable = isUntestable(order.condition);
  final errors = <String, String>{};
  final warnings = <String, String>{};

  // The customer, because an order under nobody cannot be rung when the part
  // arrives, and cannot be chased when the phone sits here for a month.
  if (!order.isShopStock &&
      order.customerPhone.trim().isEmpty &&
      order.customerId == null) {
    errors['customer'] = 'A customer is needed — pick one or add them';
  }

  if (order.brand.trim().isEmpty) errors['brand'] = 'Brand is needed';
  // "Not sure" is an answer, for a phone that cannot be looked at.
  if (order.model.trim().isEmpty && !(untestable && order.modelNotSure)) {
    errors['model'] = 'Model is needed';
  }
  if (intake && !kIntakeConditions.contains(order.condition)) {
    errors['condition'] = 'Say whether the phone works';
  }
  if (order.imei.isEmpty) {
    // A dead phone has none to give: asked for once it turns on.
    if (!untestable) {
      warnings['imei'] =
          'No IMEI — take it off the phone if it powers on, not the box';
    }
  } else if (order.imei.length < 14 || order.imei.length > 16) {
    errors['imei'] = 'An IMEI is 14 to 16 digits; this is ${order.imei.length}';
  } else if (order.imei.length == 15 && !passesLuhn(order.imei)) {
    // A warning, not a refusal: some cheap phones carry a wrong one.
    warnings['imei'] = 'This IMEI\'s check digit does not add up — check it';
  }

  // At least one complaint: the job card and the final bill are both built
  // from these, so an order with none produces two blank documents.
  if (order.complaints.isEmpty) {
    errors['complaints'] = 'Say what is wrong with it — at least one complaint';
  }

  // Both dates, in the one place that decides.
  try {
    final dates = requireOrderDates(
      order.receivedAt,
      order.expectedCompletionAt,
    );
    if (dates.expected.isBefore(dates.received)) {
      errors['expectedCompletionAt'] =
          'The promised date is before the device came in';
    }
    // A day still to come would push today's advance out of today's
    // figures. A new job only: an old one keeps the day it was given.
    // "Still to come" starts at midnight: a cut at 23:59 refused a phone
    // taken in during the day's last minute.
    final now = DateTime.now();
    if (order.createdAt == null &&
        !dates.received.isBefore(DateTime(now.year, now.month, now.day + 1))) {
      errors['receivedAt'] = 'A phone cannot come in on a day still to come';
    }
  } on ArgumentError {
    if (order.receivedAt == null) {
      errors['receivedAt'] = 'When the device came in is needed';
    }
    if (order.expectedCompletionAt == null) {
      errors['expectedCompletionAt'] =
          'What the customer was promised is needed';
    }
  }

  if (order.estimatedPrice < 0) {
    errors['estimatedPrice'] = 'An estimate cannot be negative';
  } else if (order.estimatedPrice == 0 &&
      !order.isShopStock &&
      !warrantyReturn) {
    // Required: a phone is not taken in without telling the customer what
    // it will cost (the owner's rule).
    errors['estimatedPrice'] = 'Give the customer an estimate';
  }
  if (order.advancePaid < 0) {
    errors['advancePaid'] = 'An advance cannot be negative';
  }
  if (order.rawMaterialCost < 0 || order.outsideLabourCost < 0) {
    errors['costs'] = 'A cost cannot be negative';
  } else if (order.outsideLabourCost < order.outsideLabourPaid) {
    // Already paid more than the cost now says.
    errors['costs'] = outsideCostBelowPaid(order.outsideLabourPaid);
  }

  if (order.estimatedPrice > 0 && order.quotedAtALoss) {
    warnings['estimatedPrice'] =
        'Quoted ₹${formatIndianNumber(order.estimatedPrice)} against ₹${formatIndianNumber(order.costs)} of costs';
  }

  if (order.advanceExceedsCharge) {
    warnings['advancePaid'] =
        'The advance (₹${formatIndianNumber(order.advancePaid)}) is more than the job — there is '
        'change to give back';
  }

  // A locked phone with no way in cannot be tested, and an untested job comes
  // straight back. Worth saying; the shop decides.
  // A real Android pattern joins at least 4 dots; one dot is a stray swipe.
  if (order.lockType == 'Pattern' &&
      order.lockValue.trim().isNotEmpty &&
      order.lockValue.split('-').where((d) => d.trim().isNotEmpty).length < 4) {
    errors['lockValue'] = 'A pattern joins at least 4 dots — draw it again';
  }
  if (order.lockType != 'None' &&
      order.lockType != kLockUnchecked &&
      order.lockValue.trim().isEmpty) {
    warnings['lockValue'] =
        'Locked with ${order.lockType} but nothing recorded to unlock it';
  }

  // An outside labour person on the job counts as somebody on it.
  if (order.technician.trim().isEmpty &&
      order.outsideLabourBy.trim().isEmpty) {
    warnings['technician'] = 'Nobody is on this job yet';
  }

  return OrderValidation(errors, warnings);
}

/// Whether the job card can be printed.
///
/// The same errors as a save. Printing saves first, so there is nothing extra
/// to ask for — unlike the seller's declaration, which needs a signature.
///
/// A job already handed back always prints its bill: nothing on it can be
/// filled in any more, and a Rs 0 job or an old one without an estimate or a
/// promised day was refused its own bill (R-107).
OrderValidation validateJobCard(
  ServiceOrder order, {
  bool warrantyReturn = false,
}) => order.closed
    ? const OrderValidation({}, {})
    : validateOrder(order, warrantyReturn: warrantyReturn);

/// Whether [order] came in as a warranty return: the same phone (by IMEI)
/// was repaired here before, finished before this one came in, and was
/// still under the shop's warranty on that day. What the warranty line on
/// the repair form shows.
bool isWarrantyReturn(ServiceOrder order, Iterable<ServiceOrder> orders) {
  final at = order.receivedAt ?? order.createdAt ?? DateTime.now();
  final imei = order.imei.replaceAll(RegExp(r'\D'), '');
  if (imei.length < 14) return false;
  return orders.any(
    (o) =>
        o.id != order.id &&
        o.imei == imei &&
        o.completedAt != null &&
        !o.completedAt!.isAfter(at) &&
        o.underWarrantyAt(at),
  );
}

/// Why an order cannot be completed yet.
///
/// Completion is the one transition that is not a status change: it is passing
/// the pre-delivery checklist. This is the gate, and the only thing allowed to
/// open it.
enum CompletionBlock {
  /// Already handed back.
  alreadyClosed,

  /// The list is not fully ticked.
  checklistIncomplete,

  /// Nothing has been charged. A completed order with no final price is a
  /// phone handed back for free, which is sometimes true and never implicit.
  noFinalPrice,
}

const Map<CompletionBlock, String> kCompletionBlockMessages = {
  CompletionBlock.alreadyClosed: 'This order has already been handed back',
  CompletionBlock.checklistIncomplete:
      'Every pre-delivery check has to be ticked before the phone goes back',
  CompletionBlock.noFinalPrice:
      'Say what is being charged — zero is allowed, but say it',
};

/// Refused on a job already handed back or returned unrepaired (R-105): it
/// cannot be returned again, moved to another status, re-priced, or have a
/// part put on or taken off, from a page opened before it closed or from a
/// second phone. Asked inside each write, of the job as it is now.
void refuseIfClosed(ServiceOrder order) {
  if (order.closed) {
    throw kCompletionBlockMessages[CompletionBlock.alreadyClosed]!;
  }
}

class CompletionCheck {
  const CompletionCheck(this.blocks, this.remaining);

  final List<CompletionBlock> blocks;

  /// The labels still unticked, so the page names them instead of saying the
  /// list is incomplete.
  final List<String> remaining;

  bool get allowed => blocks.isEmpty;

  String? get firstMessage =>
      blocks.isEmpty ? null : kCompletionBlockMessages[blocks.first];
}

/// Whether [order] may be completed against [checklistItems] from settings.
///
/// An empty checklist passes: a shop that has not configured one has nothing
/// to verify, and failing it would stop every order in the shop from being
/// finished until somebody built a list nobody asked for.
CompletionCheck canComplete(
  ServiceOrder order, {
  required List<String> checklistItems,
}) {
  final blocks = <CompletionBlock>[];
  if (order.closed) blocks.add(CompletionBlock.alreadyClosed);
  if (!allChecked(checklistItems, order.checklist)) {
    blocks.add(CompletionBlock.checklistIncomplete);
  }
  // The shop's own phone is not charged: its cost goes on the phone.
  if (order.finalPrice == null && !order.isShopStock) {
    blocks.add(CompletionBlock.noFinalPrice);
  }

  final remaining = [
    for (final e in checklistEntries(checklistItems))
      if (order.checklist[e.key] != true) e.item,
  ];
  return CompletionCheck(blocks, remaining);
}

/// The shop's default pre-delivery checklist. Lives in `settings` once the
/// backend is wired; these are the checks a fresh shop starts with.
///
/// Deliberately includes two labels a person reads as different — they are
/// exactly the case `checklistEntries` resolves, and keeping them here means a
/// collision is caught by the default list rather than by a shop that typed
/// one.
const List<String> kDefaultPreDeliveryChecklist = [
  'Display OK',
  'Touch working across the screen',
  'Charging tested',
  'Battery holds charge',
  'Both SIM slots register',
  'Wi-Fi and Bluetooth',
  'Speaker and earpiece',
  'Microphone',
  'Front and rear camera',
  'Fingerprint / face unlock',
  'Original complaint fixed',
  'Accessories returned to the customer',
  'Device cleaned',
];
