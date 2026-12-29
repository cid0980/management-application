/// HALF-TAKEN-IN REPAIRS (owner, 2026-12-17)
///
/// A repair can be put down and picked up again, and more than one at a time:
/// the customer went out for the box, the phone is charging, somebody else
/// wants a bill. Each is its own draft, on this phone only, until it is saved
/// or thrown away.
library;

import '../common/form_draft.dart';
import '../common/laptop_draft.dart';

/// Every new repair's draft starts with this. It is also, whole, the one key
/// the app used when there was only one draft: that one is still found. An
/// edit's key carries the job's own id, so it is never among these.
final String kRepairDraftPrefix = draftKey('service');

/// A drawer of its own for a repair being started now.
String newRepairDraftKey(DateTime now) =>
    '$kRepairDraftPrefix-${now.microsecondsSinceEpoch}';

enum IntakeStep { customer, issues, money }

class RepairDraft extends LaptopDraft {
  const RepairDraft(super.draft);

  List<String> _list(String field) => switch (draft.values[field]) {
    final Iterable<Object?> v => [for (final x in v) '$x'],
    _ => const [],
  };

  @override
  String get name => text('customerName');
  @override
  String get phone => text('customerPhone');
  bool get modelNotSure =>
      draft.values['modelNotSure'] == true && text('model').isEmpty;
  List<String> get complaints => _list('complaints');

  RepairDraft withReadings(Map<String, String> read) =>
      RepairDraft(filledWith(read));

  /// The job this phone came in with, and the enquiry it began as.
  String get visitOf => text('visitOf');
  String get enquiryId => text('enquiryId');

  /// The steps with something they cannot be saved without. A guide for the
  /// list; the form itself checks everything.
  List<IntakeStep> get left => [
    if (phone.isEmpty ||
        text('condition').isEmpty ||
        text('brand').isEmpty ||
        (text('model').isEmpty && !modelNotSure))
      IntakeStep.customer,
    // One photo is a must (owner, 2026-12-29).
    if (complaints.isEmpty || _list('photos').isEmpty) IntakeStep.issues,
    if ((num.tryParse(text('estimatedPrice')) ?? 0) <= 0) IntakeStep.money,
  ];
}

/// Whether there is anything in it somebody would miss. The technician, the
/// dates and the payment method start filled, so they do not count.
bool hasRepairWork(Map<String, Object?> values) => !FormDraft(
  key: '',
  values: {
    for (final f in const [
      'customerPhone',
      'customerName',
      'customerAddress',
      'condition',
      'brand',
      'model',
      'imei',
      'complaints',
      'complaintNotes',
      'lockValue',
      'accessories',
      'photos',
      'frontPhoto',
      'backPhoto',
      'estimatedPrice',
      'rawMaterialCost',
      'outsideLabourCost',
      'advancePaid',
    ])
      f: values[f],
  },
).isEmpty;

/// The drafts of this shop, newest first. One phone can be signed in to
/// another shop: that shop's customers are not shown here. With no [shopId],
/// every shop's.
Future<List<RepairDraft>> readRepairDrafts(
  DraftStore store, {
  String? shopId,
}) async => [
  for (final d in await store.list(kRepairDraftPrefix))
    if (RepairDraft(d) case final r
        when hasRepairWork(d.values) &&
            (shopId == null || r.shopId.isEmpty || r.shopId == shopId))
      r,
];
