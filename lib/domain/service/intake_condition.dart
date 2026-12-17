/// DOES THE PHONE WORK, AS IT CAME IN
///
/// The first question when a repair is taken in (owner, 2026-12-17). A phone
/// that is dead, or shows nothing, cannot be tested or read: its model may
/// not be known, its lock cannot be tried, and what else is wrong with it
/// shows only once it turns on. So the form asks for less, the job card says
/// what could not be tested, and the job is asked for the rest before it is
/// marked Ready.
///
/// It is how the phone was WHEN RECEIVED, and stays so after the repair.
library;

import 'service_order.dart';

/// Turns on and the display shows.
const String kIntakeWorks = 'works';

/// Turns on, but nothing to see.
const String kIntakeNoDisplay = 'noDisplay';

/// Does not turn on.
const String kIntakeDead = 'dead';

const List<String> kIntakeConditions = [
  kIntakeWorks,
  kIntakeNoDisplay,
  kIntakeDead,
];

/// The lock of a phone nobody could try. Not one of the shop's lock types
/// (Settings): it is offered only for a phone that cannot be tested.
const String kLockUnchecked = "Can't check now";

/// Nothing on this phone could be tested when it came in. Empty (a job from
/// before the question existed) is not "dead": nothing is claimed about it.
bool isUntestable(String condition) =>
    condition == kIntakeDead || condition == kIntakeNoDisplay;

/// The issue such a phone always has, ticked by the form.
String? issueForCondition(String condition) => switch (condition) {
  kIntakeDead => 'Dead / no power',
  kIntakeNoDisplay => 'Display broken',
  _ => null,
};

enum MissingDetail { model, imei, lock }

/// What could not be taken down when [o] came in, and still is not there.
/// Only for a phone that came in dead or with no display.
List<MissingDetail> missingDetails(ServiceOrder o) {
  if (!isUntestable(o.condition)) return const [];
  return [
    if (o.model.trim().isEmpty) MissingDetail.model,
    if (o.imei.isEmpty) MissingDetail.imei,
    // A code the customer told us is enough to get in.
    if (o.lockType == kLockUnchecked && o.lockValue.trim().isEmpty)
      MissingDetail.lock,
  ];
}

/// This customer's earlier repairs, newest first: matched on the number, as
/// the IMEI of a dead phone cannot be read.
List<ServiceOrder> earlierRepairs(
  Iterable<ServiceOrder> orders,
  String phone, {
  String? excludeId,
}) {
  String digits(String s) {
    final d = s.replaceAll(RegExp(r'\D'), '');
    return d.length > 10 ? d.substring(d.length - 10) : d;
  }

  final number = digits(phone);
  if (number.length < 10) return const [];
  DateTime when(ServiceOrder o) => o.receivedAt ?? o.createdAt ?? DateTime(0);
  return [
    for (final o in orders)
      if (o.id != excludeId && digits(o.customerPhone) == number) o,
  ]..sort((a, b) => when(b).compareTo(when(a)));
}
