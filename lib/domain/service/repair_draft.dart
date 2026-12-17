/// HALF-TAKEN-IN REPAIRS (owner, 2026-12-17)
///
/// A repair can be put down and picked up again, and more than one at a time:
/// the customer went out for the box, the phone is charging, somebody else
/// wants a bill. Each is its own draft, on this phone only, until it is saved
/// or thrown away.
library;

import '../common/form_draft.dart';

/// Every new repair's draft starts with this. It is also, whole, the one key
/// the app used when there was only one draft: that one is still found. An
/// edit's key carries the job's own id, so it is never among these.
final String kRepairDraftPrefix = draftKey('service');

/// A drawer of its own for a repair being started now.
String newRepairDraftKey(DateTime now) =>
    '$kRepairDraftPrefix-${now.microsecondsSinceEpoch}';

enum IntakeStep { customer, issues, money }

class RepairDraft {
  const RepairDraft(this.draft);

  final FormDraft draft;

  String get key => draft.key;

  String _s(String field) => (draft.values[field] ?? '').toString().trim();

  List<String> _list(String field) => switch (draft.values[field]) {
    final Iterable<Object?> v => [for (final x in v) '$x'],
    _ => const [],
  };

  String get name => _s('customerName');
  String get phone => _s('customerPhone');
  String get device =>
      [_s('brand'), _s('model')].where((p) => p.isNotEmpty).join(' ');
  bool get modelNotSure =>
      draft.values['modelNotSure'] == true && _s('model').isEmpty;
  List<String> get complaints => _list('complaints');

  /// Where the laptop check stands (LaptopStand by name), and which it is.
  String get laptop => _s('laptop');
  String get checkupId => _s('checkupId');

  /// This draft with what the laptop [read] in its empty boxes, as the form
  /// will fill them when it opens.
  RepairDraft withReadings(Map<String, String> read) => RepairDraft(
    FormDraft(
      key: key,
      savedAt: draft.savedAt,
      values: {
        ...draft.values,
        for (final e in read.entries)
          if (_s(e.key).isEmpty) e.key: e.value,
      },
    ),
  );

  /// The job this phone came in with, and the enquiry it began as.
  String get visitOf => _s('visitOf');
  String get enquiryId => _s('enquiryId');
  String get shopId => _s('shopId');

  /// The steps with something they cannot be saved without. A guide for the
  /// list; the form itself checks everything.
  List<IntakeStep> get left => [
    if (phone.isEmpty ||
        _s('condition').isEmpty ||
        _s('brand').isEmpty ||
        (_s('model').isEmpty && !modelNotSure))
      IntakeStep.customer,
    if (complaints.isEmpty) IntakeStep.issues,
    if ((num.tryParse(_s('estimatedPrice')) ?? 0) <= 0) IntakeStep.money,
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
