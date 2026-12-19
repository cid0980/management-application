/// WHAT A RECORD PUTS ON ITS STICKER
///
/// Every detail the phone's page and the repair's page show, as the words a
/// sticker prints. One place, so the phone's page, the buy form, the repair's
/// page and the label list all print the same sticker. What a record does not
/// have is left out, so its part prints nothing.
///
/// What the shop paid, its repair costs and the seller's ID proof are never
/// here: the pages hide costs from staff, and a sticker is read by anyone.
library;

import '../service/intake_condition.dart' show kLockUnchecked;
import '../inventory/second_hand_device.dart';
import '../service/service_order.dart';
import 'sticker_layout.dart';

Map<StickerField, String> phoneStickerDetails(SecondHandDevice d) => _filled({
  StickerField.ram: d.ram,
  StickerField.storage: d.rom,
  StickerField.memory: d.memory,
  StickerField.brand: d.brand,
  StickerField.model: d.model,
  StickerField.colour: d.colour,
  StickerField.imei2: d.imei2,
  StickerField.serial: d.serial,
  StickerField.battery: d.batteryHealth == null ? '' : '${d.batteryHealth}%',
  StickerField.faults: d.computedGrade.faults.join(', '),
  StickerField.repairsDone: d.repairs.map((r) => r.description).join(', '),
  StickerField.warranty: _day(d.gradeDetails[kWarrantyExpiry] ?? ''),
  StickerField.accessories: d.gradeDetails[kAccessories] ?? '',
  StickerField.features: d.gradeDetails[kConditionDescription] ?? '',
  StickerField.notes: d.notes,
  StickerField.seller: d.sellerName,
  StickerField.sellerPhone: d.sellerPhone,
  StickerField.sellerAltPhone: d.sellerAltPhone,
  StickerField.sellerAddress: d.sellerAddress,
  StickerField.supplier: d.supplier,
  StickerField.boughtOn: StickerData.stickerDay(d.purchasedAt),
});

Map<StickerField, String> repairStickerDetails(ServiceOrder o) => _filled({
  StickerField.brand: o.brand,
  StickerField.model: o.model,
  StickerField.accessories: o.accessories.join(', '),
  StickerField.problemNotes: o.complaintNotes,
  StickerField.estimate: _money(o.estimatedPrice),
  StickerField.advance: _money(o.advancePaid),
  StickerField.charged: _money(o.finalPrice ?? 0),
  StickerField.balance: _money(billBalanceDue(o)),
  StickerField.status: o.status,
  // A sign-in email is not a name to print.
  // The outside labour person when nobody from the shop is on the job.
  StickerField.technician: o.outsideOnly
      ? o.workedBy
      : o.technician.split('@').first,
  StickerField.cameIn: StickerData.stickerDay(o.receivedAt),
  StickerField.handedBack: StickerData.stickerDay(o.completedAt),
  StickerField.warranty: StickerData.stickerDay(o.warrantyUntil),
  StickerField.lock: _lock(o),
  StickerField.customerAddress: o.customerAddress,
});

/// The code itself, or the kind of lock when the code was not given.
String _lock(ServiceOrder o) {
  if (o.lockType.isEmpty || o.lockType == 'None') return '';
  final value = o.lockValue.trim();
  // Nobody could try it: nothing to say on the sticker yet.
  if (value.isEmpty && o.lockType == kLockUnchecked) return '';
  return value.isEmpty ? o.lockType : value;
}

/// The form keeps this day as text (2027-03-09); anything else as typed.
String _day(String v) {
  final d = DateTime.tryParse(v.trim());
  return d == null ? v : StickerData.stickerDay(d);
}

String _money(num v) => v <= 0 ? '' : '₹${StickerData.amount(v)}';

/// One line each, and only what there is.
Map<StickerField, String> _filled(Map<StickerField, String> all) => {
  for (final e in all.entries)
    if (e.value.trim().isNotEmpty)
      e.key: e.value.trim().replaceAll(RegExp(r'\s+'), ' '),
};
