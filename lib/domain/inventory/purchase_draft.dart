/// HALF-BOUGHT PHONES (owner, 2026-12-17)
///
/// The same as half-taken-in repairs (repair_draft.dart): each new purchase is
/// its own draft, on this phone only, until it is saved or thrown away.
library;

import '../common/form_draft.dart';
import '../common/laptop_draft.dart';
import '../service/intake_condition.dart' show isUntestable;

/// Every new purchase's draft starts with this. It is also, whole, the one
/// key the app used when there was only one draft: that one is still found.
/// An edit's key carries the phone's own id, so it is never among these.
final String kPurchaseDraftPrefix = draftKey('second_hand');

/// A phone bought from a repair customer keeps one draft per job.
final String kFromRepairDraftPrefix = draftKey('second_hand', id: 'repair-');

String newPurchaseDraftKey(DateTime now) =>
    '$kPurchaseDraftPrefix-${now.microsecondsSinceEpoch}';

enum PurchaseStep { seller, phone, money, photos, sign }

class PurchaseDraft extends LaptopDraft {
  const PurchaseDraft(super.draft);

  @override
  String get name => text('sellerName');
  @override
  String get phone => text('sellerPhone');

  /// The repair job the phone is being bought from.
  String get jobId => key.startsWith(kFromRepairDraftPrefix)
      ? key.substring(kFromRepairDraftPrefix.length)
      : '';

  /// The phone bought from this seller just before.
  String get sameSellerAs => text('sameSellerAs');

  PurchaseDraft withReadings(Map<String, String> read) =>
      PurchaseDraft(filledWith(read));

  bool get modelNotSure =>
      isUntestable(text('cameIn')) && _missing('model') && !_unknown('model');

  /// The laptop found a lock on it.
  bool get locked => switch (draft.values['locks']) {
    final Iterable<Object?> v => v.isNotEmpty,
    _ => false,
  };

  bool _missing(String field) => text(field).isEmpty;

  bool _unknown(String field) =>
      _missing(field) &&
      !switch (draft.values['notSure']) {
        final Iterable<Object?> v => v.contains(field),
        _ => false,
      };

  /// The steps with something they cannot be saved without. A guide for the
  /// list; the form itself checks everything.
  List<PurchaseStep> get left => [
    if (_missing('sellerName') ||
        _missing('sellerPhone') ||
        _missing('cameIn') && sameSellerAs.isEmpty)
      PurchaseStep.seller,
    if (_missing('brand') ||
        _missing('cameIn') && sameSellerAs.isNotEmpty ||
        const ['model', 'ram', 'rom'].any(_unknown) ||
        _missing('imei') && !isUntestable(text('cameIn')))
      PurchaseStep.phone,
    // The selling price is not needed: the phone waits for an admin to set
    // one (owner, 2026-12-21; bug review 2026-12-23, #35).
    if ((num.tryParse(text('purchasePrice')) ?? 0) <= 0) PurchaseStep.money,
    if (switch (draft.values['photos']) {
      final Iterable<Object?> v => v.isEmpty || '${v.first ?? ''}'.isEmpty,
      _ => true,
    })
      PurchaseStep.photos,
    if (_missing('sellerSignature')) PurchaseStep.sign,
  ];
}

/// Whether there is anything in it somebody would miss. The date and the
/// payment method start filled, so they do not count.
bool hasPurchaseWork(Map<String, Object?> values) => !FormDraft(
  key: '',
  values: {
    for (final f in const [
      'cameIn',
      'brand',
      'model',
      'ram',
      'rom',
      'colour',
      'imei',
      'imei2',
      'serial',
      'batteryHealth',
      'lockValue',
      'conditionAnswers',
      'gradeOverride',
      'purchasePrice',
      'paidNow',
      'askingPrice',
      'supplier',
      'repairs',
      'otherCosts',
      'sellerName',
      'sellerPhone',
      'sellerAltPhone',
      'sellerAddress',
      'sellerIdProof',
      'extraIds',
      'sellerPhoto',
      'sellerSignature',
      'notes',
      'warrantyExpiry',
      'accessories',
      'description',
    ])
      f: values[f],
    // A slot for each photo is always there, empty or not.
    for (final f in const ['photos', 'idCardPhotos'])
      f: switch (values[f]) {
        final Iterable<Object?> v => v.where((p) => '${p ?? ''}'.isNotEmpty),
        _ => null,
      },
  },
).isEmpty;

/// The drafts of this shop, newest first; see `readRepairDrafts`.
Future<List<PurchaseDraft>> readPurchaseDrafts(
  DraftStore store, {
  String? shopId,
}) async {
  final found = [
    ...await store.list(kPurchaseDraftPrefix),
    ...await store.list(kFromRepairDraftPrefix),
  ]..sort(newestDraftFirst);
  return [
    for (final d in found)
      if (PurchaseDraft(d) case final p
          when hasPurchaseWork(d.values) &&
              (shopId == null || p.shopId.isEmpty || p.shopId == shopId))
        p,
  ];
}
