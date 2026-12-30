/// IS THIS PURCHASE GOOD TO SAVE
///
/// **One** place answers that, for the same reason the service intake
/// validates its two dates in one place: "Save" and "Save & Print" must not
/// disagree about what a valid record is. The shop had a declaration printed
/// with a blank seller name on it, because printing took a different path to
/// saving and only one of them checked.
///
/// Errors block the save. Warnings do not — they are things worth a second
/// look that the shop is still allowed to decide for itself:
///
/// - an IMEI that fails its check digit, because a mis-scan is still the only
///   record of which handset this is and refusing it means refusing the
///   purchase;
/// - an asking price at or below cost, because a clearance is a decision.
///
/// What is required is what the shop's counter app requires: the seller, the
/// phone down to its RAM and storage, its IMEI (and serial, on an iPhone),
/// what was paid, what it will sell for, when it was bought, and a front
/// photo.
///
/// A phone bought dead, or with nothing on its display, cannot be asked
/// (owner, 2026-12-17): its IMEI and serial may be missing, and its model, RAM
/// and storage may be "Not sure". Everything else is still needed.
library;

import 'condition_grade.dart';
import 'imei.dart';
import 'phone_sizes.dart';
import 'second_hand_device.dart';
import '../common/phone.dart';
import '../service/intake_condition.dart' show isUntestable;

class ValidationResult {
  const ValidationResult(this.errors, this.warnings);

  /// Field key to message. Keyed so the form can put the message under the
  /// field rather than in a snackbar nobody reads.
  final Map<String, String> errors;
  final Map<String, String> warnings;

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

/// The one validator. Both save paths call this and nothing else.
ValidationResult validatePurchase(SecondHandDevice d) {
  final errors = <String, String>{};
  final warnings = <String, String>{};

  if (d.brand.trim().isEmpty) errors['brand'] = 'Brand is needed';
  final untestable = isUntestable(d.cameIn);
  bool unknown(String field) => untestable && d.notSure.contains(field);
  if (d.model.trim().isEmpty && !unknown('model')) {
    errors['model'] = 'Model is needed';
  }
  // Records from before RAM and storage were asked apart carry the old
  // one-box variant, and are not made invalid by this.
  if (d.variant.isEmpty) {
    if (d.ram.trim().isEmpty && !unknown('ram')) {
      errors['ram'] = 'RAM is needed';
    }
    if (d.rom.trim().isEmpty && !unknown('rom')) {
      errors['rom'] = 'Storage (ROM) is needed';
    }
  }
  // A size, as the box prints it: 8GB, 128GB, 1TB.
  final size = RegExp(r'^\d{1,4}(\.\d)?\s?(MB|GB|TB)$', caseSensitive: false);
  if (d.ram.trim().isNotEmpty && !size.hasMatch(d.ram.trim())) {
    errors['ram'] = 'Write RAM as the box does, like 8GB';
  } else if (!isRealSize(d.ram, kRealRam)) {
    errors['ram'] = kNoSuchRam;
  }
  if (d.rom.trim().isNotEmpty && !size.hasMatch(d.rom.trim())) {
    errors['rom'] = 'Write storage as the box does, like 128GB or 1TB';
  } else if (!isRealSize(d.rom, kRealStorage)) {
    errors['rom'] = kNoSuchStorage;
  }
  final battery = d.batteryHealth;
  if (battery != null && (battery < 0 || battery > 100)) {
    errors['batteryHealth'] = 'Battery health is 0 to 100%';
  }
  // An iPhone's serial is what Apple's own checks run on.
  if (isApple(d.brand) && d.serial.trim().isEmpty && !untestable) {
    errors['serial'] = 'The serial number is needed for an iPhone';
  }

  // The IMEI is the handset's identity: without it a warranty claim, a
  // blacklist check and a scan all have nothing to go on.
  if (d.imei.isEmpty) {
    if (!untestable) {
      errors['imei'] = 'IMEI is needed — take it off the phone, not the box';
    }
  } else if (!looksLikeImei(d.imei)) {
    errors['imei'] = 'An IMEI is 14 to 16 digits; this is ${d.imei.length}';
  } else if (d.imei.length == 15 && !passesLuhn(d.imei)) {
    // Stock is bought on its IMEI: one that cannot be real is refused.
    errors['imei'] = 'This IMEI\'s check digit does not add up — re-scan it';
  }

  if (d.imei2.isNotEmpty && !looksLikeImei(d.imei2)) {
    errors['imei2'] = 'An IMEI is 14 to 16 digits';
  }
  if (d.imei2.isNotEmpty && sameImeiNumber(d.imei2, d.imei)) {
    errors['imei2'] = 'The two IMEIs are the same number';
  }

  if (d.purchasePrice <= 0) {
    errors['purchasePrice'] = 'What was paid for it is needed';
  }
  // No selling price is allowed: the phone waits, and cannot be sold, until
  // an admin sets one (owner, 2026-12-21).
  if (d.askingPrice < 0) {
    errors['askingPrice'] = 'A selling price cannot be negative';
  }
  if (d.purchasedAt == null) {
    errors['purchasedAt'] = 'The purchase date is needed';
  }

  // A listing with no picture of the front is not a listing.
  if (d.frontPhoto == null) {
    errors['photos'] = 'A front view of the device is needed';
  }

  if (d.sellerName.trim().isEmpty) {
    errors['sellerName'] = "The seller's name is needed for the declaration";
  }
  if (d.sellerPhone.trim().isEmpty) {
    errors['sellerPhone'] = "The seller's phone number is needed";
  } else if (!isDiallablePhone(d.sellerPhone)) {
    errors['sellerPhone'] = 'That is not a ten-digit mobile number';
  }
  if (d.sellerAltPhone.isNotEmpty &&
      normalizePhone(d.sellerAltPhone) == normalizePhone(d.sellerPhone)) {
    // Report #37: the other number is a second way to reach them.
    errors['sellerAltPhone'] = 'That is the same number as above';
  } else if (d.sellerAltPhone.isNotEmpty &&
      !isDiallablePhone(d.sellerAltPhone)) {
    errors['sellerAltPhone'] = 'That is not a ten-digit mobile number';
  }

  for (final r in d.repairs) {
    if (r.amount < 0) {
      errors['repairs'] = 'A repair cannot cost a negative amount';
      break;
    }
    if (r.description.trim().isEmpty && r.amount > 0) {
      errors['repairs'] = 'A costed repair needs saying what it was';
      break;
    }
  }

  final grade = d.computedGrade;

  if (d.costing.atALoss) {
    warnings['askingPrice'] =
        'Asking price is at or below the ${d.costing.totalCost} this handset '
        'has cost';
  }

  // A phone that is damaged or locked should be on the bench, not on the
  // shelf. Worth saying, but the shop decides.
  if (d.isSellable && grade.gradeFaults.isNotEmpty) {
    warnings['status'] = 'Marked sellable with ${grade.gradeFaults.join(', ')}';
  }

  return ValidationResult(errors, warnings);
}

/// Whether the seller's declaration can be printed.
///
/// The same errors as a save, plus the signature. Printing a declaration
/// nobody signed is worse than not printing one: it looks like proof.
ValidationResult validateDeclaration(SecondHandDevice d) {
  final base = validatePurchase(d);
  // A phone saved before sizes were checked still prints its paper.
  final errors = Map<String, String>.from(base.errors)
    ..removeWhere((_, e) => e == kNoSuchRam || e == kNoSuchStorage);
  if ((d.sellerSignature ?? '').isEmpty) {
    errors['sellerSignature'] = 'The seller has to sign the declaration';
  }
  // The ID number typed in, or photos of the card: either is a proof.
  if (!d.hasIdProof) {
    errors['sellerIdProof'] =
        'Add the seller\'s ID: its number, or photos of both sides';
  }
  return ValidationResult(errors, base.warnings);
}

/// An edited purchase whose price is now less than what the seller was
/// already handed (bug review 2026-12-23, #34): refused on edit as it is on
/// a new purchase, where "Paid now" can never be more than the price. A
/// record from before payments were kept was paid its price, whatever the
/// price becomes, so it is never caught.
bool priceBelowPaid(SecondHandDevice edited) =>
    edited.sellerPayments != null &&
    edited.purchasePrice > 0 &&
    edited.purchasePrice < edited.paidToSeller;

/// What an error key is saved as, where the two differ.
const Map<String, String> _savedAs = {'sellerExtraIds': 'extraIds'};

/// "Set the price" on a phone already in stock (bug review 2026-12-23, #32):
/// a phone bought before today's checks (an IMEI whose check digit does not
/// add up, an old landline number, no front photo) could not be given a
/// price at all. Here, a problem the stored record already had, on a box this
/// edit left as it was, does not stop the save. The selling price is always
/// checked, and anything changed is checked as on any edit.
///
/// [storedProblems] are the error keys [stored] fails today.
ValidationResult withoutOldProblems(
  ValidationResult now, {
  required SecondHandDevice stored,
  required SecondHandDevice edited,
  required Set<String> storedProblems,
}) {
  final before = stored.toMap();
  final after = edited.toMap();
  // As the form holds it: six photo places, empty ones too; 6000 or 6000.0.
  String plain(Object? v) => switch (v) {
    final Iterable<Object?> list => [
      for (final x in list)
        if ('${x ?? ''}'.isNotEmpty) '$x',
    ].join('|'),
    final num n when n.isFinite && n == n.roundToDouble() => '${n.toInt()}',
    _ => '${v ?? ''}',
  };
  bool unchanged(String key) {
    final saved = _savedAs[key] ?? key;
    return plain(before[saved]) == plain(after[saved]);
  }

  return ValidationResult({
    for (final e in now.errors.entries)
      if (e.key == 'askingPrice' ||
          !storedProblems.contains(e.key) ||
          !unchanged(e.key))
        e.key: e.value,
  }, now.warnings);
}

/// A price raised on an edit (owner, 2026-12-24): the payments stay as they
/// were, so the rise quietly became money owed to the seller, and money
/// actually handed over was never written down. This is how much of the
/// rise is now owed, to ask "Was the extra paid?" about. Zero when the
/// price did not go up, or on a record from before payments were kept
/// (it was paid its price, whatever the price becomes).
num extraOwedAfterEdit(SecondHandDevice stored, SecondHandDevice edited) {
  if (stored.sellerPayments == null) return 0;
  final rise = edited.purchasePrice - stored.purchasePrice;
  if (rise <= 0) return 0;
  final owedNow = edited.purchasePrice - stored.paidToSeller;
  final extra = rise < owedNow ? rise : owedNow;
  return extra > 0 ? extra : 0;
}
