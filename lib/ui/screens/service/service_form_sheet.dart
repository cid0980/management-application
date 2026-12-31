import '../../../domain/inventory/phone_sizes.dart';
import '../../../domain/shops/permissions.dart';
import '../../widgets/raw_suppliers.dart';
import '../../widgets/profit_ring.dart';
import '../../widgets/typed_count.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/plain_notes.dart';
import '../../widgets/margins.dart';
import '../../widgets/discard_guard.dart';

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/big_box.dart';
import '../../widgets/calc_button.dart';
import '../../widgets/easy_numbers.dart';
import '../../widgets/shake.dart';
import '../../widgets/new_option.dart';

import '../../../domain/common/money.dart';
import '../../../domain/common/phone.dart';

import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../data/bill_points.dart';
import '../../../data/customer_repository.dart';
import '../../widgets/customer_picker.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/unseen_form.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/pay_row.dart' show kSplitWay, usualPayHere;
import '../../widgets/small_form.dart';
import '../../widgets/imei_scan.dart';
import '../../widgets/pay_note.dart';
import '../../widgets/pay_tiles.dart';
import '../../widgets/step_title.dart';
import '../../../app/checkup_watch.dart';
import '../../../domain/checkup/checkup.dart';
import '../../../domain/common/dates.dart';
import '../../theme/form_look.dart';
import '../../widgets/person_label.dart';
import 'intake_parts.dart';
import 'after_new_repair.dart';
import 'repair_print.dart';
import 'laptop_check.dart';
import 'service_list_screen.dart' show spacedPhone;
import '../../../domain/devices/tac_registry.dart';
import '../../../app/auth_state.dart';
import '../../../domain/service/intake_condition.dart';
import '../../../domain/service/repair_draft.dart';
import 'technician_picker.dart';
import '../../widgets/usual_price.dart';
import 'service_detail_screen.dart' show OutsidePersonRow;
import '../../widgets/form_steps.dart';
import '../../widgets/field_help.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/imei.dart' show imeiKey;
import '../../../domain/labels/shop_match.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/labels/intake_prefill.dart';
import '../../../domain/settings/option_learning.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/sales/card_charge.dart';
import '../../widgets/card_charge_picker.dart';
import '../../../domain/service/order_validation.dart';
import '../../../domain/sales/sale.dart' show Collection;
import '../../../domain/service/raw_buy.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/pattern_lock.dart';
import '../../../domain/settings/option_set.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/settings/model_choices.dart';
import '../../widgets/model_records.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/typing_to_top.dart';
import '../../../data/photo_uploader.dart';
import '../../../data/shop_photos.dart' show isShopPhoto;
import '../../theme/label_above_border.dart' show boxIcon;
import '../../widgets/page_buttons.dart';
import '../../widgets/more_sheet.dart';

/// SERVICE INTAKE
///
/// Four sections, in the order the phone is handled at the counter:
///
/// 1. **Customer** — picked from everyone served before, by number, so nobody
///    is added twice.
/// 2. **Device** — brand, model, IMEI, how it is locked, what was left with it.
/// 3. **Issues** — one or more complaints from the shop's shared vocabulary.
///    The job card and the final bill are both built from these.
/// 4. **Estimate & schedule** — the quote, the costs, profit live, and the two
///    dates.
///
/// Both dates are mandatory and checked in ONE place, so "Save" and
/// "Save & Print" cannot disagree about what a valid order is.
/// A new repair closed without saving waits as a draft of its own
/// (repair_draft.dart), behind the drafts line on Repairs. [draft] opens one
/// of those; an [enquiryId] that already has one opens it too.
///
/// Returns the saved order, or null when the sheet was closed without one.
Future<ServiceOrder?> openServiceSheet(
  BuildContext context, {
  ServiceOrder? existing,
  IntakePrefill? prefill,
  ServiceOrder? sameVisitAs,
  String? draft,
  String enquiryId = '',

  /// Given: [draft] is checked and saved without the form being shown, and
  /// this hears what is missing (unseen_form.dart).
  FormNeeds? saveUnseen,
}) async {
  // Taking repairs is a role switch (permissions.dart).
  if (!mayOrSay(context, Perm.repairTake)) return null;
  final service = context.read<ServiceRepository>();
  final customers = context.read<CustomerRepository>();
  final settings = context.read<SettingsRepository>();
  final drafts = context.read<DraftStore>();
  final laptop = checkupWatchOf(context);
  // Optional: without it the form has no photo slots (a test may pump it
  // bare).
  PhotoUploader? photos;
  try {
    photos = context.read<PhotoUploader>();
  } on ProviderNotFoundException {
    photos = null;
  }
  if (enquiryId.isNotEmpty && draft == null) {
    draft = (await readRepairDrafts(drafts))
        .where((d) => d.enquiryId == enquiryId)
        .firstOrNull
        ?.key;
    if (!context.mounted) return null;
  }
  final messenger = ScaffoldMessenger.maybeOf(context);
  final kept = context.l10n.repDraftKept;
  var slot = '';
  Future<Object?> open(ServiceOrder? visit, {String? resume}) =>
      (saveUnseen != null ? runUnseenForm<Object> : showFormOverPage)(
        context,
        (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<ServiceRepository>.value(value: service),
            ChangeNotifierProvider<CustomerRepository>.value(value: customers),
            ChangeNotifierProvider<SettingsRepository>.value(value: settings),
            Provider<DraftStore>.value(value: drafts),
            if (photos != null) Provider<PhotoUploader>.value(value: photos),
            if (laptop != null)
              ChangeNotifierProvider<CheckupWatch>.value(value: laptop),
          ],
          child: FractionallySizedBox(
            heightFactor: 0.95,
            child: GreenWhiteForm(
              calm: true,
              child: ServiceIntakeForm(
                existing: existing,
                prefill: visit == null && resume == null ? prefill : null,
                sameVisitAs: visit,
                draft: resume,
                newDraft: slot = resume ?? newRepairDraftKey(DateTime.now()),
                // The enquiry is answered by the first phone only.
                enquiryId: visit == null ? enquiryId : '',
                saveUnseen: saveUnseen,
              ),
            ),
          ),
        ),
      );

  // "Save & add another phone" closes the form with the saved job and opens
  // a fresh one for the same customer, in the same visit, until a plain
  // Save (or closing) ends it.
  ServiceOrder? first;
  // Every phone saved with "Save & add another phone", so the sheet after
  // the last one has them all, not only the last.
  final earlier = <ServiceOrder>[];
  var result = await open(sameVisitAs, resume: draft);
  while (result is AnotherPhone) {
    first ??= result.saved;
    earlier.add(result.saved);
    if (!context.mounted) return first;
    result = await open(result.saved);
  }
  if (existing == null) {
    if (saveUnseen == null &&
        result == null &&
        await drafts.read(slot) != null) {
      messenger?.showSnackBar(SnackBar(content: Text(kept)));
    }
    repairDraftsTick.value++;
  }
  final saved = result is SavedToPrint
      ? result.saved
      : result is ServiceOrder
      ? result
      : null;
  // "Save & print": the job card, from the page the form was opened over —
  // the form itself is gone. Not waited on: whoever opened the form carries
  // on with the saved job meanwhile.
  if (result is SavedToPrint) {
    if (context.mounted) {
      if (existing == null) {
        offerAfterNewRepair(
          context,
          result.saved,
          earlier: earlier,
          printed: true,
        );
      } else {
        printRepairPaper(context, result.saved);
      }
    }
  } else if (existing == null && result is ServiceOrder) {
    // A plain Save of a new job: print, WhatsApp or open it, from a small
    // sheet (after_new_repair.dart). Not after an edit. The visit's other
    // phones are on it too.
    if (context.mounted) {
      offerAfterNewRepair(context, result, earlier: earlier);
    }
  } else if (existing == null && result == null && earlier.isNotEmpty) {
    // The last form of a visit closed without a save: the phones already
    // saved still get their sheet.
    if (context.mounted) {
      offerAfterNewRepair(
        context,
        earlier.last,
        earlier: earlier.sublist(0, earlier.length - 1),
      );
    }
  }
  return first ?? saved;
}

/// Goes up when a repair form closes: the drafts line on Repairs reads again.
final repairDraftsTick = ValueNotifier<int>(0);

/// What the form answers with when "Save & add another phone" was pressed.
class AnotherPhone {
  const AnotherPhone(this.saved);

  final ServiceOrder saved;
}

/// What the form answers with when "Save & print" was pressed: the saved
/// job, whose job card is printed once the form has closed.
class SavedToPrint {
  const SavedToPrint(this.saved);

  final ServiceOrder saved;
}

class ServiceIntakeForm extends StatefulWidget {
  const ServiceIntakeForm({
    super.key,
    this.existing,
    this.prefill,
    this.sameVisitAs,
    this.draft,
    this.newDraft,
    this.enquiryId = '',
    this.saveUnseen,
  });

  /// The form is not shown: it saves its draft and closes, or says here what
  /// is missing.
  final FormNeeds? saveUnseen;

  final ServiceOrder? existing;

  /// Another phone from the same customer as this job: the customer and the
  /// dates are filled in, and the new job joins the visit.
  final ServiceOrder? sameVisitAs;

  /// The kept draft to go on with; null for a fresh form.
  final String? draft;

  /// Where a fresh form keeps itself.
  final String? newDraft;

  /// The enquiry this repair began as, remembered by its draft.
  final String enquiryId;

  /// From a scan of the phone's barcode. Prefills and stays editable — the
  /// device table is incomplete and can be wrong about a refurbished handset.
  final IntakePrefill? prefill;

  @override
  State<ServiceIntakeForm> createState() => _ServiceIntakeFormState();
}

class _ServiceIntakeFormState extends State<ServiceIntakeForm>
    with DiscardGuard<ServiceIntakeForm> {
  final _c = <String, TextEditingController>{};
  final _complaints = <String>[];
  final _accessories = <String>[];

  /// What the phone looked like when it came in (`fs://` addresses).
  final _photos = <String>[];
  final _complaintFind = TextEditingController();

  /// The lock's code box: a pick of PIN or Password moves on into it, as a
  /// pick moves on to the next box in Buy phone (R-10, owner 2026-12-21).

  Customer? _customer;
  String _lockType = 'None';

  /// Does the phone work (intake_condition.dart). Empty until picked.
  String _condition = '';

  /// "Not sure" under Model, for a phone that cannot be looked at.
  bool _modelNotSure = false;
  String _frontPhoto = '';
  String _backPhoto = '';

  /// The issue ticked by the condition, not by a person: changed with it.
  String? _autoIssue;

  /// The shop's lines on the last step that are open.
  final _open = <String>{};

  bool get _untestable => isUntestable(_condition);

  /// A job from before the question existed is not asked it.
  bool get _asksCondition =>
      widget.existing == null || widget.existing!.condition.isNotEmpty;

  bool get _phoneEmpty => [
    for (final f in const ['brand', 'model', 'imei']) _c[f]!.text,
  ].every((t) => t.trim().isEmpty);

  /// Brand and model open after the question is answered, or when something
  /// is in them already (a scan, an enquiry, a draft). While the laptop is
  /// about to fill them they stay away.
  bool get _showsPhone =>
      !_laptopToFill &&
      (!_asksCondition || _condition.isNotEmpty || !_phoneEmpty);

  // ── The laptop check (laptop_check.dart) ────────────────────────────────

  /// Null when editing, and where there is no laptop check.
  CheckupWatch? _watch;
  LaptopStand _laptop = LaptopStand.none;

  /// Nothing was in the boxes when the check began.
  bool _laptopFills = false;

  bool get _laptopToFill => _laptop == LaptopStand.waiting && _laptopFills;
  String _checkupId = '';

  /// What the laptop read, by box. Kept as it was read: a box is "Measured"
  /// for as long as it holds the same.
  Map<String, String> _laptopRead = const {};

  /// The customer and "Phone works" as one line.
  bool _whoLine = false;

  // ── The same phone back again ("Repair this phone again") ───────────────

  /// The earlier job this phone came back from; empty for a fresh job. Only
  /// the link is kept on the new job: the earlier one is never changed.
  String _previousId = '';

  /// Its number, for the line at the top and the photo line.
  String _previousNumber = '';

  /// The earlier job's photos, carried over until replaced or kept.
  final _oldPhotos = <String>[];

  /// Earlier repairs on this number older than the ones kept loaded (a phone
  /// can come back after months), read once per number.
  List<ServiceOrder> _older = const [];
  String _olderFor = '';

  /// Earlier jobs on this phone's IMEI past the loaded window, read once
  /// per IMEI (R-108): a warranty claim can come back after the 90 days the
  /// list keeps, and was charged again.
  List<ServiceOrder> _byImei = const [];
  String _byImeiFor = '';

  bool _measured(String key) => switch (_laptopRead[key]) {
    final v? => sameReading(key, _c[key]!.text, v),
    null => false,
  };

  bool get _showsSpecs =>
      _laptopRead.isNotEmpty || (widget.existing?.checkupId ?? '').isNotEmpty;

  void _foldWho() => _whoLine =
      _laptop != LaptopStand.none &&
      _condition == kIntakeWorks &&
      _c['customerPhone']!.text.replaceAll(RegExp(r'\D'), '').length >= 10;

  void _askLaptop() {
    final shop = _shopId;
    if (_watch == null || shop == null) return;
    setState(() {
      _laptop = LaptopStand.waiting;
      _laptopFills = _phoneEmpty;
      _checkupId = '';
    });
    // Shown on the laptop, so a number never goes in it.
    final name = _c['customerName']!.text.trim();
    unawaited(
      _watch!.start(
        _draftKey,
        shopId: shop,
        label: name.isEmpty || RegExp(r'\d{4}').hasMatch(name)
            ? 'Repair'
            : 'Repair - $name',
      ),
    );
    _saveDraft();
  }

  Future<void> _openLaptopSheet() async {
    final watch = _watch;
    if (watch == null) return;
    FocusScope.of(context).unfocus();
    final answer = await showLaptopSheet(
      context,
      watch: watch,
      checkKey: _draftKey,
      onAgain: _askLaptop,
    );
    if (!mounted) return;
    if (answer == LaptopSheetAnswer.skip) return _skipLaptop();
    setState(_foldWho);
    // Nothing left to do on the first step: on to what is wrong.
    if (answer == LaptopSheetAnswer.carryOn && _step == 0 && _whoLine) {
      _goTo(1);
    }
  }

  void _skipLaptop() {
    setState(() {
      _laptop = LaptopStand.skipped;
      _foldWho();
    });
    _watch?.stop(_draftKey);
    _saveDraft();
  }

  /// The check moved on, or came in.
  void _onLaptop() {
    final check = _watch?.of(_draftKey);
    if (check == null || !mounted || _finished || !_draftLoaded) return;
    if (check.sessionId.isNotEmpty) _checkupId = check.sessionId;
    final result = check.result;
    if (check.stage != LaptopStage.read || result == null) {
      setState(() => _laptop = check.stand);
      _saveDraft();
      return;
    }
    final read = repairReadings(
      result,
      shopBrands: context
          .read<SettingsRepository>()
          .settings
          .list(OptionKind.brands)
          .values,
    );
    _laptop = read.isEmpty ? LaptopStand.failed : LaptopStand.read;
    _laptopRead = read;
    for (final MapEntry(:key, :value) in read.entries) {
      // What somebody typed is never replaced.
      if (_c[key]!.text.trim().isEmpty) _c[key]!.text = value;
    }
    _recompute();
    _watch!.stop(_draftKey);
  }

  /// A draft that was waiting for the laptop goes on waiting.
  void _pickUpLaptop() {
    final watch = _watch;
    if (_laptop != LaptopStand.waiting) return;
    if (watch != null && watch.of(_draftKey) == null) {
      watch.resume(_draftKey, _checkupId);
    }
    if (watch?.of(_draftKey) == null) {
      // Closed before there was a code, or no laptop check here.
      setState(() => _laptop = LaptopStand.failed);
      _saveDraft();
    } else {
      _onLaptop();
    }
  }

  /// One photo is a must, of any side (owner, 2026-12-29): on a new job, and
  /// on an old one that already had a photo. An older job without one still
  /// opens and saves.
  bool get _photoRequired =>
      _canAddPhotos && (widget.existing?.photos.any(isShopPhoto) ?? true);

  /// Photos can be added here at all: the tour's practice shop cannot.
  bool get _canAddPhotos {
    try {
      return context.read<PhotoUploader>().isConfigured;
    } on ProviderNotFoundException {
      return false;
    }
  }

  void _pickCondition(String condition) {
    setState(() {
      _condition = condition;
      if (_autoIssue != null) _complaints.remove(_autoIssue);
      _autoIssue = null;
      final issue = issueForCondition(condition);
      if (issue != null && !_complaints.contains(issue)) {
        _complaints.add(issue);
        _autoIssue = issue;
      }
      if (_untestable && _lockType == 'None') {
        _lockType = kLockUnchecked;
      } else if (!_untestable && _lockType == kLockUnchecked) {
        _lockType = 'None';
      }
      if (!_untestable) _modelNotSure = false;
      if (condition != kIntakeWorks) _laptop = LaptopStand.none;
    });
    _recompute();
    final watch = _watch;
    if (watch == null) return;
    if (condition != kIntakeWorks) {
      watch.stop(_draftKey);
    } else if (_laptop == LaptopStand.none && _laptopRead.isEmpty) {
      _askLaptop();
      unawaited(_openLaptopSheet());
    }
  }

  /// The IMEI off the camera, and the brand and model it belongs to where
  /// their boxes are empty: what somebody typed is never replaced.
  Future<void> _scanned(String imei) async {
    _c['imei']!.text = imei;
    _recompute();
    // The shop's own records first (owner, 2026-12-24): a phone it sold or
    // fixed before was checked in the hand, so its brand and model are the
    // best guess. Only empty boxes are filled.
    final known = _shopModel(imei);
    if (known != null) {
      var filled = false;
      if (_c['brand']!.text.trim().isEmpty && known.brand.isNotEmpty) {
        _c['brand']!.text = known.brand;
        filled = true;
      }
      if (_c['model']!.text.trim().isEmpty && known.model.isNotEmpty) {
        _c['model']!.text = known.model;
        filled = true;
      }
      if (filled) {
        _recompute();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.imeiTopFound(
                [known.brand, known.model].where((p) => p.isNotEmpty).join(' '),
              ),
            ),
          ),
        );
        return;
      }
    }
    final TacRegistry tacs;
    try {
      tacs = context.read<TacRegistry>();
    } on ProviderNotFoundException {
      return;
    }
    final entry = (await tacs.find(imei)).entry;
    if (entry == null || !mounted) return;
    final fill = planTacFill(
      entry,
      brand: _c['brand']!.text,
      model: _c['model']!.text,
      shopBrands: context
          .read<SettingsRepository>()
          .settings
          .list(OptionKind.brands)
          .values,
    );
    if (fill.brand != null) _c['brand']!.text = fill.brand!;
    if (fill.model != null) _c['model']!.text = fill.model!;
    _recompute();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          fill.differs
              ? context.l10n.imeiTopDiffers(entry.device)
              : context.l10n.imeiTopFound(entry.device),
        ),
      ),
    );
  }

  /// The brand and model the shop's phones and repairs give [imei], or null.
  ({String brand, String model})? _shopModel(String imei) {
    List<T> read<R, T>(List<T> Function(R) of) {
      try {
        return of(context.read<R>());
      } on ProviderNotFoundException {
        return const [];
      }
    }

    return shopModelFor(
      findInShop(
        imei,
        devices: read<SecondHandRepository, SecondHandDevice>((r) => r.devices),
        repairs: read<ServiceRepository, ServiceOrder>((r) => r.orders),
      ),
    );
  }

  /// The shop's own phone with [imei], still in the shop (in stock, on the
  /// bench, waiting for a price), by the one IMEI rule; null when none.
  SecondHandDevice? _shopPhoneWith(String imei) {
    if (imeiKey(imei).isEmpty) return null;
    try {
      return findInShop(
        imei,
        devices: context.read<SecondHandRepository>().devices,
      ).inShop;
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _toggleFold(String name) => setState(
    () => _open.contains(name) ? _open.remove(name) : _open.add(name),
  );

  /// The staff member on the job (the name is in `_c['technician']`).
  String _technicianUid = '';
  String _advanceMethod = 'Cash';

  /// How the advance was paid was tapped (owner, 2026-12-24): a new job no
  /// longer starts on the last repair's way. [_advanceMethod] is only a
  /// stand-in for the sums until then; Save waits for a tap when an advance
  /// is taken.
  bool _advanceMethodPicked = false;

  /// The advance by card: which card, for the card charge. Nothing picked
  /// until tapped (owner, 2026-12-24).
  String? _cardKind;

  /// Ticked on a new job (owner, 2026-12-24): the customer would not give
  /// the lock code, and the IMEI could not be read. Each is a tap, so
  /// neither is skipped by accident.
  bool _noLockCode = false;
  bool _imeiUnreadable = false;

  /// The lock picked is one the customer would have a code for.
  bool get _lockAsksCode => _lockType != 'None' && _lockType != kLockUnchecked;

  /// The outside person's charge is not known yet: ticked, not assumed.
  bool _outsideCostUnknown = false;

  /// How the money went back when an edit brings the advance down: asked
  /// on the form, the advance's own way to start with, else the shop's
  /// usual one, else nothing until tapped (owner, 2026-12-30).
  String? _refundMethod;

  /// What an edit gives back: the advance as it was less what it is now.
  num get _advanceBack {
    final e = widget.existing;
    if (e == null) return 0;
    final back = roundMoney(e.advancePaid - _advanceNow);
    return back > 0 ? back : 0;
  }

  /// The ways the money can go back: cash or UPI, and the card when the
  /// advance was taken by card.
  List<String> get _refundWays => [
    'Cash',
    'UPI',
    if (widget.existing case final e?
        when e.advanceMethod == 'Card' ||
            advanceLedger(e).any((p) => p.method == 'Card'))
      'Card',
  ];

  /// The part of the advance taken now: all of it on a new job, only what
  /// was added on an edit. The card charge is on this.
  num get _advanceAdded {
    final added = roundMoney(_advanceNow - (widget.existing?.advancePaid ?? 0));
    return added > 0 ? added : 0;
  }

  DateTime? _receivedAt;
  DateTime? _expectedAt;
  OrderValidation _result = const OrderValidation({}, {});
  bool _submitted = false;

  /// The step on screen: 0 whose phone, 1 lock and issues, 2 money and dates.
  int _step = 0;

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (_step == 0 && step != 0) _foldWho();
      _step = step;
    });
  }

  /// Steps whose Next was pressed: their boxes say what is missing from
  /// then on, as after Save.
  final _tried = <int>{};

  /// Next: this step's own required boxes are checked the way Save checks
  /// them, and the form stays on the step, at the first box missing, until
  /// they are filled (owner, 2026-12-25: Next went on with no customer).
  Future<void> _next() async {
    final result = _check(_asOrder());
    final here = [
      for (final k in result.errors.keys)
        if (_stepOf(k) == _step &&
            // Boxes the laptop is still to fill are not what to ask for now.
            (!_laptopToFill || k != 'brand' && k != 'model'))
          k,
    ];
    setState(() {
      _result = result;
      _tried.add(_step);
      if (here.any((k) => k.startsWith('customer') || k == 'condition')) {
        _whoLine = false;
      }
    });
    if (here.isEmpty) {
      _goTo(_step + 1);
      return;
    }
    // The condition is asked first, so it is the first to go back to.
    if (here.remove('condition')) here.insert(0, 'condition');
    final messenger = ScaffoldMessenger.of(context);
    final firstError = ruleText(context, result.errors[here.first]!);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final jumped = await jumpToFirstError(context, here.map(_errorKey));
    if (mounted) setState(() => _refused++);
    if (!jumped) messenger.showSnackBar(SnackBar(content: Text(firstError)));
  }

  /// The step a rule's field is on, so a save that is refused opens the step
  /// with the problem.
  static int _stepOf(String rule) => switch (rule) {
    'customer' ||
    'customerPhone' ||
    'customerName' ||
    'customerAddress' ||
    'brand' ||
    'model' ||
    'condition' ||
    'imei' => 0,
    'lockType' ||
    'lockValue' ||
    'accessories' ||
    'complaints' ||
    'photos' ||
    'complaintNotes' => 1,
    _ => 2,
  };

  /// Two boxes side by side (Quoted · Advance, Parts · Labour).
  /// The advance paid partly in cash and partly by UPI. Only on a new job,
  /// as in Buy phone (board A, owner 2026-12-22).
  bool get _split => _advanceMethod == 'Split';

  /// The advance taken now: what was typed, or the two parts of a split.
  num get _advanceNow => _split
      ? asAmount(_c['splitCash']!.text) + asAmount(_c['splitUpi']!.text)
      : asAmount(_c['advancePaid']!.text);

  /// How the advance is kept on the job: a real way of paying, never
  /// "Split" (refunds and change go back the way it came). A split is kept
  /// as its bigger part; each part is its own payment.
  String get _advanceKept => !_split
      ? _advanceMethod
      : asAmount(_c['splitUpi']!.text) > asAmount(_c['splitCash']!.text)
      ? 'UPI'
      : 'Cash';

  /// The ledger for this save: a split is one payment per part, on a new
  /// job; anything else as before.
  List<Collection> _advancePayments(DateTime now) => _split
      ? [
          for (final (method, field) in const [
            ('Cash', 'splitCash'),
            ('UPI', 'splitUpi'),
          ])
            if (asAmount(_c[field]!.text) > 0)
              Collection(
                amount: asAmount(_c[field]!.text),
                method: method,
                at: now,
                note: _c['payNote']!.text.trim(),
              ),
        ]
      : advanceAfterEdit(
          widget.existing,
          _advanceNow,
          _advanceKept,
          now,
          cardKind: _cardKind ?? '',
          cardChargePct: _cardKind == null
              ? 0
              : shopSettingsOf(context)?.cardPct(_cardKind!) ?? 0,
          refundMethod: _advanceBack > 0 ? _refundMethod ?? '' : '',
          note: _c['payNote']!.text.trim(),
        );

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 10),
      Expanded(child: b),
    ],
  );

  late final String _draftKey = widget.existing != null
      ? draftKey('service', id: widget.existing!.id)
      : widget.draft ?? widget.newDraft ?? newRepairDraftKey(DateTime.now());

  late String _enquiryId = widget.enquiryId;

  /// Saved or thrown away: nothing may write the draft again.
  bool _finished = false;

  /// The id a new job is saved under: made once for this form, so pressing
  /// Save again after "Not confirmed" cannot make a second job.
  late final String _newId = 'so-${DateTime.now().millisecondsSinceEpoch}';

  /// When Save was first pressed (and passed the checks) on this form. The
  /// advance lines are dated with it, so a save sent twice writes the same
  /// lines both times.
  DateTime? _savingAt;

  /// Who does the outside work on a new job, picked beside its cost. An
  /// existing job's person is changed on its own page (Costs), not here.
  String _outsideBy = '';

  /// The suppliers the raw material was bought from; the cost box is their
  /// sum.
  List<RawBuy> _rawFrom = const [];

  /// The "Keep as usual price" tick under the outside labour cost: null
  /// until it is touched (usual_price.dart).
  bool? _keepUsual;

  /// Money with its commas, an IMEI and a phone number in groups
  /// (easy_numbers.dart; owner, 2026-12-30).
  static TextEditingController _boxFor(String field) => switch (field) {
    'estimatedPrice' ||
    'advancePaid' ||
    'rawMaterialCost' ||
    'outsideLabourCost' ||
    'splitCash' ||
    'splitUpi' => MoneyBoxController(),
    'imei' => GroupedDigitsController.imei(),
    'customerPhone' => GroupedDigitsController.phone(),
    _ => TextEditingController(),
  };

  /// How many times Next or Save was refused: a wrong amount shakes.
  int _refused = 0;

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      _c[f] = _boxFor(f)..addListener(_recompute);
    }
    final e = widget.existing;
    // Only a kept draft has something to wait for. An edit may have one
    // too: what Back kept last time ("kept as a draft").
    _draftLoaded = widget.draft == null && e == null;
    if (e != null) {
      _c['customerPhone']!.text = e.customerPhone;
      _c['customerName']!.text = e.customerName;
      // Loaded back: the save writes the box, so an empty box wiped the
      // address on every edit.
      _c['customerAddress']!.text = e.customerAddress;
      _c['brand']!.text = e.brand;
      _c['model']!.text = e.model;
      _c['imei']!.text = e.imei;
      _c['ram']!.text = e.ram;
      _c['storage']!.text = e.storage;
      _c['serial']!.text = e.serial;
      _checkupId = e.checkupId;
      _c['lockValue']!.text = e.lockValue;
      _c['complaintNotes']!.text = e.complaintNotes;
      _c['estimatedPrice']!.text = _money(e.estimatedPrice);
      _c['rawMaterialCost']!.text = _money(e.rawMaterialCost);
      _c['outsideLabourCost']!.text = _money(e.outsideLabourCost);
      _outsideBy = e.outsideLabourBy;
      _rawFrom = e.rawMaterialFrom;
      _c['advancePaid']!.text = _money(e.advancePaid);
      _c['payNote']!.text = lastAdvanceNote(e);
      _c['technician']!.text = e.technician;
      _technicianUid = e.technicianUid;
      _complaints.addAll(e.complaints);
      _accessories.addAll(e.accessories);
      _photos.addAll(e.photos);
      _condition = e.condition;
      _modelNotSure = e.modelNotSure;
      _frontPhoto = e.frontPhoto;
      _backPhoto = e.backPhoto;
      _lockType = e.lockType;
      // Saved with the job (flow review 45), so an edit shows them again.
      _noLockCode = e.lockCodeNotGiven;
      _imeiUnreadable = e.imeiNotRead;
      _advanceMethod = e.advanceMethod;
      _advanceMethodPicked = true;
      if (e.advancePaid <= 0 && advanceLedger(e).isEmpty) {
        // Nothing was ever paid on it, so its stored way is only the empty
        // one (Cash): a first advance added now is asked as on a new job.
        final usual = usualPayHere(context);
        _advanceMethodPicked = usual != null;
        if (usual != null) {
          _advanceMethod = usual.method;
          if (shopSettingsOf(context)?.chargesForCards ?? false) {
            _cardKind = usual.cardKind;
          }
        }
      }
      if (_refundWays.contains(e.advanceMethod)) {
        _refundMethod = e.advanceMethod;
      } else if (usualPayHere(context, ways: _refundWays) case final usual?) {
        // Not one the money can go back by: the shop's usual way to pay.
        _refundMethod = usual.method;
      }
      _receivedAt = e.receivedAt;
      _expectedAt = e.expectedCompletionAt;
      _restoreEditDraft(e);
    } else {
      // Whoever is signed in has the job, until somebody else is picked.
      final me = signedInPerson(context);
      // The id first: setting the name saves a draft, and a draft saved with
      // the name but no id is read back over the default.
      _technicianUid = me.uid;
      _c['technician']!.text = me.name;
      // A phone handed over now, promised in three days: the usual case, so
      // the form starts there rather than empty. Both are still editable, and
      // both are still validated.
      final now = DateTime.now();
      _receivedAt = now;
      _expectedAt = DateTime(now.year, now.month, now.day + 3, 18);
      // Nothing picked (owner, 2026-12-24); it used to start on where the
      // last advance on this phone was paid (2026-12-14). Since 29 December
      // it starts on the shop's usual way to pay when the owner set one, by
      // card with its kind where the shop has a card charge; the Advance box
      // still starts empty. Who is on the job is in sight, not folded away.
      if (usualPayHere(context) case final usual?) {
        _advanceMethod = usual.method;
        _advanceMethodPicked = true;
        if (shopSettingsOf(context)?.chargesForCards ?? false) {
          _cardKind = usual.cardKind;
        }
      }
      _open.add('technician');
      _applyIncoming();
      _watch = checkupWatchOf(context)
        ?..addListener(_onLaptop)
        ..attend(_draftKey);
      if (widget.draft != null) _restoreDraft();
    }
    _recompute();
  }

  @override
  void dispose() {
    _watch
      ?..removeListener(_onLaptop)
      ..leave(_draftKey);
    for (final c in _c.values) {
      c.dispose();
    }
    _complaintFind.dispose();
    super.dispose();
  }

  static String _money(num v) => v == 0 ? '' : v.toString();

  /// Whether a cost box says "no cost on purpose": a 0 typed in it, or,
  /// left empty, what the job already had ([kept]).
  static bool _costNone(String text, {required bool kept}) =>
      text.trim().isEmpty ? kept : asAmount(text) == 0;

  /// What was handed to the form — a scanned phone, an enquiry's customer,
  /// the visit of the phone just taken in. A kept draft is opened on its
  /// own and laid over this, so yesterday's half-typed customer can never
  /// land on a new job.
  void _applyIncoming() {
    final prefill = widget.prefill;

    if (prefill != null && !prefill.isEmpty) {
      if (prefill.imei.isNotEmpty) _c['imei']!.text = prefill.imei;
      if (prefill.brand.isNotEmpty) _c['brand']!.text = prefill.brand;
      if (prefill.model.isNotEmpty) _c['model']!.text = prefill.model;
      if (prefill.customerPhone.isNotEmpty) {
        _c['customerPhone']!.text = prefill.customerPhone;
      }
      if (prefill.customerName.isNotEmpty) {
        _c['customerName']!.text = prefill.customerName;
      }
      if (prefill.notes.isNotEmpty) {
        _c['complaintNotes']!.text = prefill.notes;
      }
      // The price an enquiry was quoted, as the estimate, only into an
      // empty box.
      if (prefill.estimate > 0 && _c['estimatedPrice']!.text.trim().isEmpty) {
        _c['estimatedPrice']!.text = _money(prefill.estimate);
      }
    }
    final visit = widget.sameVisitAs;
    if (visit != null) {
      _c['customerPhone']!.text = visit.customerPhone;
      _c['customerName']!.text = visit.customerName;
      if (visit.customerAddress.isNotEmpty) {
        _c['customerAddress']!.text = visit.customerAddress;
      }
      _c['technician']!.text = visit.technician;
      _technicianUid = visit.technicianUid;
      _receivedAt = visit.receivedAt ?? _receivedAt;
      _expectedAt = visit.expectedCompletionAt ?? _expectedAt;
    }
  }

  /// Nothing is written until the saved draft has been read: the form's own
  /// first change (the technician filled in at the start) used to save the
  /// near-empty new form over the draft before it was read, so a closed form
  /// came back empty.
  bool _draftLoaded = false;

  Future<void> _restoreDraft() async {
    try {
      await _readDraft();
    } finally {
      _draftLoaded = true;
    }
    if (!mounted) return;
    // What came back is where this sitting starts.
    rememberStart();
    if (widget.saveUnseen case final needs?) {
      unawaited(_saveUnseen(needs));
      return;
    }
    _saveDraft();
    _pickUpLaptop();
  }

  /// True when an edit opened with what Back kept the last time: said at
  /// the top of the form.
  bool _editDraftBack = false;

  /// An edit closed with Back keeps what was changed as a draft. Opening
  /// Edit again on the same job brings it back, when it is newer than the
  /// job's last change; an older one is thrown away (the job changed since,
  /// on this phone or another).
  Future<void> _restoreEditDraft(ServiceOrder e) async {
    final store = context.read<DraftStore>();
    try {
      final draft = await store.read(_draftKey);
      final at = draft?.savedAt;
      final changed = e.updatedAt;
      if (draft == null || draft.isEmpty) return;
      if (at == null || (changed != null && !at.isAfter(changed))) {
        await store.clear(_draftKey);
        return;
      }
      if (!mounted) return;
      final asJob = formState();
      await _readDraft(draft);
      // Only opened and closed last time: nothing came back to say.
      if (mounted && formState() != asJob) {
        setState(() => _editDraftBack = true);
      }
    } finally {
      _draftLoaded = true;
      // Not rememberStart: the form opened as the job is, so what came back
      // counts as changed, and Back and X ask first.
      if (mounted) _saveDraft();
    }
  }

  Future<void> _readDraft([FormDraft? given]) async {
    final draft = given ?? await context.read<DraftStore>().read(_draftKey);
    if (draft == null || draft.isEmpty || !mounted) return;
    setState(() {
      for (final entry in draft.values.entries) {
        final c = _c[entry.key];
        if (c != null) c.text = (entry.value ?? '').toString();
      }
      final complaints = draft.values['complaints'];
      if (complaints is Iterable) {
        _complaints
          ..clear()
          ..addAll(complaints.map((c) => '$c'));
      }
      final accessories = draft.values['accessories'];
      if (accessories is Iterable) {
        _accessories
          ..clear()
          ..addAll(accessories.map((a) => '$a'));
      }
      // Already uploaded, so kept: a closed form does not lose its photos.
      final photos = draft.values['photos'];
      if (photos is Iterable) {
        _photos
          ..clear()
          ..addAll(photos.map((p) => '$p'));
      }
      _lockType = (draft.values['lockType'] ?? 'None').toString();
      _condition = (draft.values['condition'] ?? '').toString();
      _modelNotSure = draft.values['modelNotSure'] == true;
      _frontPhoto = (draft.values['frontPhoto'] ?? '').toString();
      _backPhoto = (draft.values['backPhoto'] ?? '').toString();
      final auto = (draft.values['autoIssue'] ?? '').toString();
      _autoIssue = auto.isEmpty ? null : auto;
      // How the advance was paid comes back too: UPI must not turn into
      // Cash (it put UPI money in the cash figure).
      _advanceMethod = (draft.values['advanceMethod'] ?? _advanceMethod)
          .toString();
      _advanceMethodPicked = draft.values['advanceMethodPicked'] == true;
      _noLockCode = draft.values['noLockCode'] == true;
      _imeiUnreadable = draft.values['imeiUnreadable'] == true;
      _outsideCostUnknown = draft.values['outsideCostUnknown'] == true;
      if (draft.values['refundMethod'] case final String m
          when _refundWays.contains(m)) {
        _refundMethod = m;
      }
      if (kCardKinds.contains(draft.values['cardKind'])) {
        _cardKind = '${draft.values['cardKind']}';
      }
      _technicianUid = (draft.values['technicianUid'] ?? '').toString();
      _outsideBy = (draft.values['outsideLabourBy'] ?? '').toString();
      _rawFrom = readRawBuys(
        draft.values['rawMaterialFrom'],
        asAmount(draft.values['rawMaterialCost']),
      );
      _enquiryId = (draft.values['enquiryId'] ?? '').toString();
      _previousId = (draft.values['previousOrderId'] ?? '').toString();
      _previousNumber = (draft.values['previousNumber'] ?? '').toString();
      final oldPhotos = draft.values['oldPhotos'];
      if (oldPhotos is Iterable) {
        _oldPhotos
          ..clear()
          ..addAll(oldPhotos.map((p) => '$p'));
      }
      // When it came in, not when it was finished.
      _receivedAt = _date(draft.values['receivedAt']) ?? _receivedAt;
      _expectedAt = _date(draft.values['expectedAt']) ?? _expectedAt;
      _laptop =
          LaptopStand.values.asNameMap()['${draft.values['laptop']}'] ??
          LaptopStand.none;
      _laptopFills = draft.values['laptopFills'] == true;
      _checkupId = (draft.values['checkupId'] ?? '').toString();
      if (draft.values['laptopRead'] case final Map<Object?, Object?> read) {
        _laptopRead = {for (final e in read.entries) '${e.key}': '${e.value}'};
      }
      _foldWho();
      final step = draft.values['step'];
      if (step is num) _step = step.toInt().clamp(0, 2);
    });
    _recompute();
  }

  static DateTime? _date(Object? v) => DateTime.tryParse('${v ?? ''}');

  void _saveDraft() {
    if (!_draftLoaded || _finished) return;
    final store = context.read<DraftStore>();
    final values = _draftValues();
    // A form only looked at leaves nothing behind, scanned or not.
    if (widget.existing == null &&
        widget.draft == null &&
        !(changedSinceOpen && hasRepairWork(values))) {
      store.clear(_draftKey);
      return;
    }
    store.write(_draftKey, values);
  }

  String? get _shopId {
    try {
      return context.read<AuthState>().shopId;
    } on ProviderNotFoundException {
      return null;
    }
  }

  Map<String, Object?> _draftValues() => {
    for (final e in _c.entries) e.key: plainWords(e.value),
    'complaints': _complaints,
    'accessories': _accessories,
    'photos': _photos,
    'lockType': _lockType,
    'condition': _condition,
    'modelNotSure': _modelNotSure,
    'frontPhoto': _frontPhoto,
    'backPhoto': _backPhoto,
    'autoIssue': _autoIssue ?? '',
    'advanceMethod': _advanceMethod,
    'advanceMethodPicked': _advanceMethodPicked,
    'noLockCode': _noLockCode,
    'imeiUnreadable': _imeiUnreadable,
    'outsideCostUnknown': _outsideCostUnknown,
    'refundMethod': _refundMethod,
    'cardKind': _cardKind ?? '',
    'technicianUid': _technicianUid,
    'outsideLabourBy': _outsideBy,
    'rawMaterialFrom': [for (final b in _rawFrom) b.toMap()],
    'receivedAt': _receivedAt?.toIso8601String() ?? '',
    'expectedAt': _expectedAt?.toIso8601String() ?? '',
    'step': _step,
    'laptop': _laptop.name,
    'laptopFills': _laptopFills,
    'laptopRead': _laptopRead,
    'checkupId': _checkupId,
    'visitOf': widget.sameVisitAs?.id ?? '',
    'enquiryId': _enquiryId,
    'previousOrderId': _previousId,
    'previousNumber': _previousNumber,
    'oldPhotos': _oldPhotos,
    'shopId': _shopId ?? '',
  };

  /// A customer tapped from the matches (found by number or by name): their
  /// number, name and address fill the form.
  void _pickCustomer(Customer c) {
    setState(() {
      _customer = c;
      _c['customerName']!.text = c.name;
      _c['customerPhone']!.text = c.phone;
      _c['customerAddress']!.text = c.address;
    });
    _recompute();
  }

  /// The customer for the number typed: the one picked from the matches, or
  /// the one the book already has on that number (FM #18) — so a known
  /// customer's name is on the record even when the match was not tapped.
  Customer? get _bookMatch {
    if (_customer != null) return _customer;
    try {
      return findByPhone(
        context.read<CustomerRepository>().customers,
        _c['customerPhone']!.text,
      );
    } on ProviderNotFoundException {
      return null;
    }
  }

  ServiceOrder _asOrder() => ServiceOrder(
    id: widget.existing?.id ?? 'new',
    orderNumber: widget.existing?.orderNumber ?? '',
    customerId:
        _bookMatch?.id ??
        (keepsCustomerLink(
              widget.existing?.customerPhone,
              _c['customerPhone']!.text,
            )
            ? widget.existing?.customerId
            : null),
    customerName: _c['customerName']!.text.trim().isNotEmpty
        ? _c['customerName']!.text.trim()
        : _bookMatch?.name ?? '',
    customerPhone: _c['customerPhone']!.text.trim(),
    customerAddress: _c['customerAddress']!.text.trim(),
    brand: _c['brand']!.text.trim(),
    model: _c['model']!.text.trim(),
    imei: _c['imei']!.text.replaceAll(RegExp(r'\D'), ''),
    ram: _c['ram']!.text.trim(),
    storage: _c['storage']!.text.trim(),
    serial: _c['serial']!.text.trim(),
    // Only a check this job took something from.
    checkupId: _laptopRead.isNotEmpty
        ? _checkupId
        : widget.existing?.checkupId ?? '',
    condition: _condition,
    modelNotSure: _modelNotSure && _c['model']!.text.trim().isEmpty,
    frontPhoto: _frontPhoto,
    backPhoto: _backPhoto,
    lockType: _lockType,
    lockValue: _c['lockValue']!.text.trim(),
    // Kept on the job (flow review 45) only while the box is still empty:
    // a code or an IMEI typed later takes the tick's place.
    lockCodeNotGiven:
        _noLockCode && _lockAsksCode && _c['lockValue']!.text.trim().isEmpty,
    imeiNotRead: _imeiUnreadable && _c['imei']!.text.trim().isEmpty,
    accessories: List.of(_accessories),
    complaints: List.of(_complaints),
    complaintNotes: _c['complaintNotes']!.text.trim(),
    photos: List.of(_photos),
    estimatedPrice: asAmount(_c['estimatedPrice']!.text),
    rawMaterialCost: asAmount(_c['rawMaterialCost']!.text),
    rawMaterialFrom: _rawFrom,
    outsideLabourCost: asAmount(_c['outsideLabourCost']!.text),
    // A 0 typed is no cost on purpose; an empty box keeps what the job had
    // (an edit shows a 0 as empty), so "No cost" from the hand-over or the
    // Costs sheet is not lost (flow review 16).
    rawCostNone: _costNone(
      _c['rawMaterialCost']!.text,
      kept: widget.existing?.rawCostNone ?? false,
    ),
    outsideCostNone:
        !_outsideCostUnknown &&
        _costNone(
          _c['outsideLabourCost']!.text,
          kept: widget.existing?.outsideCostNone ?? false,
        ),
    // Picked here on a new job; on an edit it is the job page's, kept.
    outsideLabourBy: _outsideBy.trim(),
    outsideLabourPayments: widget.existing?.outsideLabourPayments ?? const [],
    finalPrice: widget.existing?.finalPrice,
    priceNote: widget.existing?.priceNote ?? '',
    warrantyDays: widget.existing?.warrantyDays ?? 0,
    // Kept through an edit: they were written by the job page, not this form.
    partsUsed: widget.existing?.partsUsed ?? const [],
    pickupPayment: widget.existing?.pickupPayment,
    pickupParts: widget.existing?.pickupParts ?? const [],
    // Credit given at hand-over and what was collected since: written by
    // the hand-over and Collect pages, kept through an edit.
    creditLeft: widget.existing?.creditLeft ?? 0,
    duePayments: widget.existing?.duePayments ?? const [],
    cardCharge: widget.existing?.cardCharge ?? 0,
    cardKind: widget.existing?.cardKind ?? '',
    cardChargePct: widget.existing?.cardChargePct ?? 0,
    discount: widget.existing?.discount ?? 0,
    discountReason: widget.existing?.discountReason ?? '',
    discountBy: widget.existing?.discountBy ?? '',
    walletUsed: widget.existing?.walletUsed ?? 0,
    stockDeviceId: widget.existing?.stockDeviceId ?? '',
    history: widget.existing?.history ?? const [],
    advancePaid: _advanceNow,
    advanceMethod: _advanceKept,
    // Each change to the advance is an entry on the day it was made.
    payments: _advancePayments(_savingAt ?? DateTime.now()),
    status: widget.existing?.status ?? 'Received',
    technician: _c['technician']!.text.trim(),
    technicianUid: _technicianUid,
    // Stamped when the job goes to somebody new, kept otherwise.
    assignedAt:
        _technicianUid.isNotEmpty &&
            _technicianUid != widget.existing?.technicianUid
        ? DateTime.now()
        : widget.existing?.assignedAt,
    assignedBy:
        _technicianUid.isNotEmpty &&
            _technicianUid != widget.existing?.technicianUid
        ? (context.read<AuthState>().user?.uid ?? '')
        : (widget.existing?.assignedBy ?? ''),
    checklist: widget.existing?.checklist ?? const {},
    previousOrderId: widget.existing?.previousOrderId ?? _previousId,
    receivedAt: _receivedAt,
    expectedCompletionAt: _expectedAt,
    completedAt: widget.existing?.completedAt,
    createdAt: widget.existing?.createdAt,
    visitId:
        widget.existing?.visitId ??
        switch (widget.sameVisitAs) {
          final v? => v.inVisit ? v.visitId : v.id,
          null => '',
        },
  );

  /// The picked outside person's usual price for this job's problems, into
  /// an empty outside labour box.
  void _fillUsualPrice() => fillUsualPrice(
    context,
    person: _outsideBy,
    problems: _complaints,
    cost: _c['outsideLabourCost']!,
  );

  void _recompute() {
    setState(() => _result = _check(_asOrder()));
    _saveDraft();
    _readOlder();
    _readByImei();
  }

  /// The jobs on this IMEI past the loaded window, once per IMEI of 14 or
  /// more digits, for the warranty check. An edit too: its 0 estimate is
  /// allowed only on a warranty return.
  void _readByImei() {
    final digits = _c['imei']!.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 14 || digits == _byImeiFor) return;
    _byImeiFor = digits;
    final ServiceRepository repo;
    try {
      repo = context.read<ServiceRepository>();
    } on ProviderNotFoundException {
      return;
    }
    repo
        .fetchOlder(imei: digits)
        .then((found) {
          if (!mounted || _byImeiFor != digits) return;
          setState(() => _byImei = found);
        })
        // Only the loaded ones then: the form goes on as before.
        .catchError((Object _) {});
  }

  /// Where a warranty is looked for: the loaded jobs, and the older ones
  /// read for this number and this IMEI.
  List<ServiceOrder> _warrantyJobs(Iterable<ServiceOrder> live) => [
    ...live,
    ..._older,
    ..._byImei,
  ];

  /// A new job's earlier repairs past the loaded window, once per number.
  void _readOlder() {
    if (widget.existing != null) return;
    final digits = _c['customerPhone']!.text.replaceAll(RegExp(r'\D'), '');
    final number = digits.length > 10
        ? digits.substring(digits.length - 10)
        : digits;
    if (number.length < 10 || number == _olderFor) return;
    _olderFor = number;
    final ServiceRepository repo;
    try {
      repo = context.read<ServiceRepository>();
    } on ProviderNotFoundException {
      return;
    }
    repo
        .fetchOlder(phone: number)
        .then((found) {
          if (!mounted || _olderFor != number) return;
          setState(() => _older = found);
        })
        // Only the loaded ones then: the form goes on as before.
        .catchError((Object _) {});
  }

  /// This customer's earlier repairs, loaded and older, each once.
  List<ServiceOrder> _earlier(BuildContext context) {
    final live = context.read<ServiceRepository>().orders;
    final ids = {for (final o in live) o.id};
    return earlierRepairs(
      [
        ...live,
        for (final o in _older)
          if (!ids.contains(o.id)) o,
      ],
      _c['customerPhone']!.text,
      excludeId: widget.existing?.id,
    );
  }

  /// "Repair this phone again": the form takes the earlier job's phone, its
  /// lock and its problems (ticked, to untick what is fixed), and its photos
  /// until replaced. The price, the advance and what was left with the phone
  /// are today's, so they stay as they are. No warranty, no free repair: it
  /// is a new job like any other, linked to the earlier one.
  void _repairAgain(ServiceOrder o) {
    setState(() {
      _previousId = o.id;
      _previousNumber = o.orderNumber;
      for (final f in const [
        'brand',
        'model',
        'imei',
        'ram',
        'storage',
        'serial',
      ]) {
        final v = switch (f) {
          'brand' => o.brand,
          'model' => o.model,
          'imei' => o.imei,
          'ram' => o.ram,
          'storage' => o.storage,
          _ => o.serial,
        };
        if (v.trim().isNotEmpty) _c[f]!.text = v;
      }
      if (o.model.trim().isNotEmpty) _modelNotSure = false;
      // A lock the shop knew; "could not check" says nothing about today.
      if (o.lockType != kLockUnchecked && o.lockType.isNotEmpty) {
        _lockType = o.lockType;
        _c['lockValue']!.text = o.lockValue;
      }
      for (final c in o.complaints) {
        if (!_complaints.contains(c)) _complaints.add(c);
      }
      // The earlier photos, unless photos were taken already.
      _oldPhotos.clear();
      if (_photos.isEmpty && o.photos.isNotEmpty) {
        _photos.addAll(o.photos);
        _oldPhotos.addAll(o.photos);
        if (o.photos.contains(o.frontPhoto)) _frontPhoto = o.frontPhoto;
        if (o.photos.contains(o.backPhoto)) _backPhoto = o.backPhoto;
      }
    });
    _recompute();
  }

  /// Off go the earlier job's photos, so new ones are taken.
  void _replaceOldPhotos() {
    setState(() {
      _photos.removeWhere(_oldPhotos.contains);
      if (_oldPhotos.contains(_frontPhoto)) _frontPhoto = '';
      if (_oldPhotos.contains(_backPhoto)) _backPhoto = '';
      _oldPhotos.clear();
    });
    _recompute();
  }

  /// Skip: the earlier photos stay as this job's, and the line goes.
  void _keepOldPhotos() {
    setState(_oldPhotos.clear);
    _recompute();
  }

  /// "Save" and "Save & print" ask the same (validateJobCard is
  /// validateOrder).
  OrderValidation _check(ServiceOrder order) => _withFormChecks(
    order,
    validateOrder(
      order,
      intake: _asksCondition,
      // A phone back under the shop's warranty may be taken in at 0.
      warrantyReturn: _warrantyReturn(order),
    ),
  );

  /// What only this form can ask (owner, 2026-12-24): on a new job the lock
  /// code and the IMEI are typed or ticked as not given, and an advance says
  /// how it was paid; with an outside person picked, what they charge is
  /// typed or ticked as not known yet. Said under each box, and Save waits.
  OrderValidation _withFormChecks(ServiceOrder order, OrderValidation base) {
    final errors = {...base.errors};
    final warnings = {...base.warnings};
    final fresh = widget.existing == null;
    // "56GB RAM" (owner, 30 Dec 2026). One the saved job already had stays.
    if (order.ram != (widget.existing?.ram ?? '') &&
        !isRealSize(order.ram, kRealRam)) {
      errors.putIfAbsent('ram', () => kNoSuchRam);
    }
    if (order.storage != (widget.existing?.storage ?? '') &&
        !isRealSize(order.storage, kRealStorage)) {
      errors.putIfAbsent('storage', () => kNoSuchStorage);
    }
    final locked =
        order.lockType != 'None' &&
        order.lockType != kLockUnchecked &&
        order.lockType.trim().isNotEmpty;
    if (fresh && locked && order.lockValue.trim().isEmpty) {
      warnings.remove('lockValue');
      if (!_noLockCode) errors.putIfAbsent('lockValue', () => _kLockOrTick);
    }
    // While the laptop is still to bring it, the IMEI is not asked for.
    if (fresh && order.imei.isEmpty && !_untestable && !_laptopToFill) {
      warnings.remove('imei');
      if (!_imeiUnreadable) errors.putIfAbsent('imei', () => _kImeiOrTick);
    }
    if (_photoRequired && !order.photos.any(isShopPhoto)) {
      errors.putIfAbsent('photos', () => _kPhotoNeeded);
    }
    if (_advanceAdded > 0) {
      if (!_advanceMethodPicked) {
        errors.putIfAbsent('advanceMethod', () => _kAdvanceHow);
      } else if (fresh &&
          _advanceMethod == 'Card' &&
          (shopSettingsOf(context)?.chargesForCards ?? false) &&
          _cardKind == null) {
        errors.putIfAbsent('advanceMethod', () => _kAdvanceCard);
      }
    }
    if (_advanceBack > 0 && _refundMethod == null) {
      errors.putIfAbsent('advanceMethod', () => _kAdvanceBackHow);
    }
    final costsShown = canSeeMargins(context, listen: false) || fresh;
    if (costsShown &&
        _outsideBy.trim().isNotEmpty &&
        _c['outsideLabourCost']!.text.trim().isEmpty &&
        !_outsideCostUnknown) {
      errors.putIfAbsent('outsideLabourCost', () => _kOutsideCostOrTick);
    }
    return OrderValidation(errors, warnings);
  }

  /// Said in the shop's language through rule_messages.dart.
  static const _kLockOrTick =
      "Type the code, or tick that the customer won't say";
  static const _kImeiOrTick = "Type the IMEI, or tick that it can't be read";
  static const _kPhotoNeeded = 'Add at least one photo of the phone';
  static const _kAdvanceHow = 'Pick how the advance was paid';
  static const _kAdvanceBackHow = 'Pick how the money went back';
  static const _kAdvanceCard = 'Pick which card the advance was paid by';
  static const _kOutsideCostOrTick =
      'Type what the outside person charges, or tick Not known yet';

  bool _warrantyReturn(ServiceOrder order) {
    try {
      return isWarrantyReturn(
        order,
        _warrantyJobs(context.read<ServiceRepository>().orders),
      );
    } on ProviderNotFoundException {
      return false;
    }
  }

  /// Checked and saved at once, for the assistant's chat ([ServiceIntakeForm.saveUnseen]).
  Future<void> _saveUnseen(FormNeeds needs) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final navigator = Navigator.of(context);
    final result = _check(_asOrder());
    if (result.isValid) {
      await _save(print: false);
      if (!mounted || _finished) return;
    }
    needs(result.errors);
    navigator.pop();
  }

  /// Both save paths come through here, so neither can have its own idea of
  /// what a valid order is.
  Future<void> _save({required bool print, bool another = false}) async {
    var order = _asOrder();
    final result = _check(order);
    setState(() {
      _submitted = true;
      _result = result;
      // A problem inside a closed line is not left hidden.
      if (result.errors.containsKey('costs') ||
          result.errors.containsKey('outsideLabourCost')) {
        _open.add('costs');
      }
      if (result.errors.containsKey('receivedAt')) _open.add('cameIn');
    });
    if (_laptopToFill &&
        result.errors.isNotEmpty &&
        result.errors.keys.every((k) => k == 'brand' || k == 'model')) {
      // Only what the laptop is about to bring is missing.
      setState(() => _submitted = false);
      final answer = await askStillChecking(context);
      if (!mounted) return;
      switch (answer) {
        case StillChecking.keep:
          await _keepAsDraft();
        case StillChecking.type:
          _skipLaptop();
          _goTo(0);
        case StillChecking.wait || null:
      }
      return;
    }
    if (!mounted) return;
    if (!result.isValid) {
      // Take them to the step, then the field, that needs something; its
      // error is already under it.
      final messenger = ScaffoldMessenger.of(context);
      // Boxes the laptop is still to fill are not what to ask for first.
      final shown = [
        for (final k in result.errors.keys)
          if (!_laptopToFill || k != 'brand' && k != 'model') k,
      ];
      if (shown.any((k) => k.startsWith('customer') || k == 'condition')) {
        setState(() => _whoLine = false);
      }
      // The condition is asked first, so it is the first to go back to.
      if (shown.remove('condition')) shown.insert(0, 'condition');
      final firstError = ruleText(context, result.errors[shown.first]!);
      final step = _stepOf(shown.first);
      if (step != _step) {
        _goTo(step);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
      }
      final jumped = await jumpToFirstError(context, shown.map(_errorKey));
      if (mounted) setState(() => _refused++);
      if (!jumped) {
        messenger.showSnackBar(SnackBar(content: Text(firstError)));
      }
      return;
    }

    final repo = context.read<ServiceRepository>();
    final drafts = context.read<DraftStore>();
    final settings = context.read<SettingsRepository>();
    final customers = context.read<CustomerRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.maybeOf(context);
    // Whoever may type the costs here may keep a usual price from them.
    final mayCost =
        canSeeMargins(context, listen: false) || widget.existing == null;

    // One time for every press of Save on this form: a save that was "not
    // confirmed" and pressed again writes the same advance lines, which the
    // save knows as its own (repairEdit), so they are not added twice.
    _savingAt ??= DateTime.now();
    order = _asOrder();
    // Made once per form, so Save pressed again after "Not confirmed"
    // writes the same job, not a second one.
    final newId = _newId;
    // The first phone of a visit names it: its own id is the visit's.
    if (another && order.id == 'new' && !order.inVisit) {
      order = order.copyWith(visitId: newId);
    }
    final visit = widget.sameVisitAs;
    // Printing saves first, always.
    final stored = await guardSave(context, () async {
      // The job this one was added to joins the visit too, if it was alone.
      if (visit != null && !visit.inVisit) {
        await repo.save(visit.copyWith(visitId: visit.id), opened: visit);
      }
      final saved = await repo.save(
        order.id == 'new'
            ? ServiceOrder.fromMap(newId, {
                ...order.toMap(),
                'createdAt': _savingAt!.toIso8601String(),
              })
            : order,
        opened: widget.existing,
      );
      // An edit that changed who did the outside work, a name taken off
      // included: a save merges, so the name goes through the costs write.
      final before = widget.existing;
      if (before != null && before.outsideLabourBy != order.outsideLabourBy) {
        return repo.setCosts(
          saved.id,
          rawMaterial: saved.rawMaterialCost,
          outsideLabour: saved.outsideLabourCost,
          outsideBy: order.outsideLabourBy,
        );
      }
      return saved;
    });
    if (stored == null) {
      return;
    }
    _finished = true;
    _watch?.stop(_draftKey);
    await drafts.clear(_draftKey);

    // The customer joins the book if they are new — after the save, unawaited.
    // A new customer's advance earns its wallet points once they are in the
    // book (flow review 39); one already in it got them with the save.
    unawaited(
      fileCustomer(
            customers,
            name: order.customerName,
            phone: order.customerPhone,
            address: _c['customerAddress']!.text,
          )
          .then((filed) async {
            if (filed == null || (stored.customerId ?? '').isNotEmpty) return;
            await giveRepairPoints(
              customers: customers,
              settings: settings.settings,
              order: stored,
            );
          })
          .then<void>((_) {}, onError: (Object _) {}),
    );

    // The outside person's usual price for this problem, when the tick says
    // so: after the save, and nothing waits on it.
    if (mayCost) {
      unawaited(
        keepUsualPriceIfTicked(
          settings,
          person: order.outsideLabourBy,
          problems: order.complaints,
          price: order.outsideLabourCost,
          keep: _keepUsual,
        ),
      );
    }

    // Filed AFTER the save, and nothing waits on it. A brand joining a
    // dropdown must never be able to fail the order that was just taken in.
    final filing = settings.learn(
      serviceIntakeValues(
        brand: order.brand,
        model: order.model,
        // Ticked by the form: not a word the shop asked to have listed.
        complaints: [
          for (final c in order.complaints)
            if (c != _autoIssue) c,
        ],
        accessories: order.accessories,
        lockType: order.lockType,
      ),
    );

    if (!mounted) return;
    navigator.pop(
      another
          ? AnotherPhone(stored)
          : print
          ? SavedToPrint(stored)
          : stored,
    );
    messenger.showSnackBar(
      SnackBar(
        // Goes away by itself, button or not (R-13).
        persist: false,
        content: Text(
          another
              ? context.l10n.savedAddAnother(stored.orderNumber)
              // The print sheet opens next (openServiceSheet): nothing is
              // queued until Print is tapped there.
              : context.l10n.savedNamed(stored.orderNumber),
        ),
        // A new job saved to print: straight to its page from here. A
        // plain Save of a new job offers the same in its own sheet
        // (openServiceSheet).
        action: !print || another || widget.existing != null || router == null
            ? null
            : SnackBarAction(
                key: const Key('saved-open'),
                label: context.l10n.openSaved,
                onPressed: () => router.go('/service/${stored.id}'),
              ),
      ),
    );

    // Reported separately, once it lands, because it is not what anybody is
    // waiting for.
    final filed = await filing;
    if (!mounted || !filed.wroteSomething) return;
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.addedToShopLists(filed.added))),
    );
  }

  /// The field an error belongs to, by its widget key.
  Key _errorKey(String rule) => Key(switch (rule) {
    // Split: the Advance box is hidden, the parts are where to go.
    'advancePaid' when _split => 'service-split',
    // In a small form: the line that opens it, or the pattern's button.
    'lockValue' =>
      _lockType == 'Pattern' ? 'pattern-open' : 'service-lock-code',
    'customer' => 'service-customerSearch',
    'complaints' => 'service-complaintFind',
    'condition' => 'service-condition',
    'photos' => 'intake-photo-strip',
    'costs' => 'service-rawMaterialCost',
    'expectedCompletionAt' => 'service-expectedAt',
    _ => 'service-$rule',
  });

  @override
  String formState() => repairFormState(_asOrder());

  /// A saved repair, a kept draft, or a new one with repair work on it is
  /// written to its draft as it changes (_saveDraft); anything else would
  /// be lost by closing, so it asks first.
  @override
  bool get keepsDraftOnClose =>
      widget.existing != null ||
      widget.draft != null ||
      hasRepairWork(_draftValues());

  /// The X: asks only when something was changed (report 2 #8).
  ///
  /// A new repair asks what Back and a tap outside ask, "Leave this form?",
  /// and leaving keeps it as a draft (owner, 2026-12-19: one question, not
  /// two).
  Future<void> _discard() async {
    final drafts = context.read<DraftStore>();
    final keepable =
        widget.existing == null &&
        (widget.draft != null ||
            changedSinceOpen && hasRepairWork(_draftValues()));
    if (!keepable) {
      return closeForm(
        onDiscard: () {
          _watch?.stop(_draftKey);
          return drafts.clear(_draftKey);
        },
      );
    }
    // Nothing new in it: the draft stays as it was, nothing to ask.
    if (!changedSinceOpen) return _keepAsDraft();
    return askToLeave(onLeave: _keepAsDraft);
  }

  Future<void> _keepAsDraft() async {
    await context.read<DraftStore>().write(_draftKey, _draftValues());
    if (mounted) Navigator.of(context).pop();
  }

  Widget _stepTitle(int step, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: StepTitle(
      key: Key('repair-step-title-$step'),
      icon: const [
        SolarIconsOutline.user,
        SolarIconsOutline.checklistMinimalistic,
        SolarIconsOutline.wallet,
      ][step],
      title: text,
      // At least one issue is needed.
      required: step == 1,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final order = _asOrder();
    final errors = _submitted
        ? ruleTexts(context, _result.errors)
        : {
            for (final e in ruleTexts(context, _result.errors).entries)
              if (_tried.contains(_stepOf(e.key))) e.key: e.value,
          };

    final labels = [
      context.l10n.repStepCustomer,
      context.l10n.repStepLock,
      context.l10n.repStepMoney,
    ];
    final titles = [
      context.l10n.repStepCustomerQ,
      context.l10n.repWhatWrong,
      context.l10n.repToldQ,
    ];
    final problems = {
      for (final k in _result.errors.keys)
        if (_submitted || _tried.contains(_stepOf(k))) _stepOf(k),
    };
    final steps = <List<Widget>>[
      [
        if (widget.sameVisitAs case final v?)
          Card(
            key: const Key('service-visit-banner'),
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(SolarIconsOutline.galleryAdd),
              title: Text(
                context.l10n.visitAnotherPhoneFor(
                  v.customerName.isEmpty ? v.customerPhone : v.customerName,
                ),
              ),
              subtitle: Text(context.l10n.visitSameAs(v.orderNumber)),
            ),
          ),
        if (_previousId.isNotEmpty && widget.existing == null)
          Card(
            key: const Key('repair-again-banner'),
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(SolarIconsOutline.restart),
              title: Text(
                context.l10n.repAgainBanner(
                  _previousNumber.isEmpty ? _previousId : _previousNumber,
                ),
              ),
            ),
          ),
        // The phone's condition first, then whose it is, as Buy phone asks
        // (owner, 2026-12-22).
        if (_asksCondition && !_whoLine)
          Column(
            key: const Key('service-condition'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepTitle(
                icon: SolarIconsOutline.smartphone,
                title: context.l10n.repWorksQ,
                help: context.l10n.repAfterPick,
                required: true,
              ),
              const SizedBox(height: 8),
              ConditionPicker(
                value: _condition,
                onPicked: _pickCondition,
                onChange: () {
                  setState(() => _condition = '');
                  _recompute();
                },
              ),
              if (errors['condition'] case final e?) _ErrorText(e),
              const SizedBox(height: 12),
              Divider(height: 1, color: context.look.line),
              const SizedBox(height: 10),
              _stepTitle(0, titles[0]),
            ],
          ),
        if (_whoLine)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 10),
            child: WhoLine(
              who: [
                if (order.customerName.isNotEmpty) order.customerName,
                spacedPhone(order.customerPhone),
              ].join(' · '),
              onChange: () => setState(() => _whoLine = false),
            ),
          ),
        if (_whoLine && widget.existing == null)
          EarlierRepairsLine(
            repairs: _earlier(context),
            onRepairAgain: _repairAgain,
          )
        else if (!_whoLine)
          _Section(null, [
            CustomerPicker(
              keyPrefix: 'service',
              nameController: _c['customerName']!,
              phoneController: _c['customerPhone']!,
              addressController: _c['customerAddress']!,
              errorText: errors['customerPhone'] ?? errors['customer'],
              onPicked: _pickCustomer,
              onCleared: () {
                setState(() => _customer = null);
                _recompute();
              },
            ),
            EarlierRepairsLine(
              repairs: _earlier(context),
              onRepairAgain: widget.existing == null ? _repairAgain : null,
            ),
          ]),
        if (_showsPhone)
          _Section(null, [
            _field(
              'brand',
              'Brand',
              errors,
              required: true,
              search: context.l10n.pickSearchBrand,
              before: 6,
              after: 4,
            ),
            // Suggestions, not a dropdown: a brand the shop has never seen is
            // typed in and joins the list on save.
            PickRow(
              typed: _c['brand']!.text,
              keyPrefix: 'brand',
              values: byUse(
                _shopSettings.list(OptionKind.brands).values,
                context.read<ServiceRepository>().orders.map((o) => o.brand),
              ),
              onPicked: (v) {
                _c['brand']!.text = v;
                _recompute();
              },
              // A brand the shop has not got: "+ New", filed on the list.
              addLabel: context.l10n.addOptionNamed,
              onAdd: (v) {
                fileOption(context, OptionKind.brands, v);
                _c['brand']!.text = v;
                _recompute();
              },
            ),
            _field(
              'model',
              'Model',
              errors,
              help: _noModelsHint(context),
              required: true,
              search: _c['brand']!.text.trim().isEmpty
                  ? null
                  : context.l10n.pickSearchModels(_c['brand']!.text.trim()),
              before: 6,
              after: 4,
            ),
            PickRow(
              typed: _c['model']!.text,
              keyPrefix: 'model',
              // Only this brand's models. A flat list of four hundred is
              // unusable, and "Galaxy A54" under Apple is a mistake nobody
              // catches.
              values: _modelChoices(context),
              first: _untestable
                  ? NotSureChip(
                      key: const Key('model-not-sure'),
                      selected:
                          _modelNotSure && _c['model']!.text.trim().isEmpty,
                      onChanged: (on) {
                        setState(() => _modelNotSure = on);
                        if (on) _c['model']!.clear();
                        _recompute();
                      },
                    )
                  : null,
              onPicked: (v) {
                _c['model']!.text = v;
                _recompute();
              },
              // Under the brand picked: a model the shop has not got.
              addLabel: context.l10n.addOptionNamed,
              onAdd: _c['brand']!.text.trim().isEmpty
                  ? null
                  : (v) {
                      context.read<SettingsRepository>().addModel(
                        _c['brand']!.text.trim(),
                        v,
                      );
                      _c['model']!.text = v;
                      _recompute();
                    },
            ),
            // A dead phone has no IMEI to read: no box, unless one came with it.
            if (!_untestable || _c['imei']!.text.trim().isNotEmpty)
              _field(
                'imei',
                'IMEI',
                errors,
                keyboard: TextInputType.number,
                about: context.l10n.imeiOffPhoneHint,
                // The phone is in the hand. If it switches on, *#06# puts the
                // IMEI barcode on its own screen.
                suffix: ImeiScanButton(
                  hint: context.l10n.imeiScanPointPhone,
                  onScanned: (first, _) => _scanned(first),
                ),
              ),
            if ((widget.existing == null ||
                    (widget.existing?.imeiNotRead ?? false)) &&
                !_untestable &&
                _c['imei']!.text.trim().isEmpty)
              CheckboxListTile(
                key: const Key('imei-unreadable'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                value: _imeiUnreadable,
                title: Text(context.l10n.imeiCannotRead),
                onChanged: (v) {
                  setState(() => _imeiUnreadable = v ?? false);
                  _recompute();
                },
              ),
            // The IMEI is the shop's own phone (flow review #9): it goes to
            // the bench through Send to repair on its page, which marks it
            // being repaired, not as a customer's job. Said in one plain
            // line; the save is not stopped.
            if ((widget.existing?.stockDeviceId ?? '').isEmpty)
              if (_shopPhoneWith(_c['imei']!.text) case final mine?)
                PlainNotes(
                  [context.l10n.repairImeiIsShopPhone(mine.title)],
                  key: const Key('imei-is-shop-phone'),
                  padding: const EdgeInsets.only(bottom: 8),
                ),
            if (_showsSpecs) ...[
              _pair(
                _field('ram', 'RAM', errors),
                _field('storage', context.l10n.stkStorage, errors),
              ),
              _field('serial', context.l10n.serial, errors),
            ],
            // A phone this shop fixed before, still under its warranty: said
            // at the counter, so a warranty claim is not charged again.
            Builder(
              builder: (context) {
                final hit = warrantyMatch(
                  _warrantyJobs(context.read<ServiceRepository>().orders),
                  _c['imei']!.text,
                  now: DateTime.now(),
                  excludeId: widget.existing?.id,
                );
                if (hit == null) return const SizedBox.shrink();
                String d(DateTime t) =>
                    '${t.day.toString().padLeft(2, '0')}/'
                    '${t.month.toString().padLeft(2, '0')}/${t.year}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    key: const Key('warranty-hit'),
                    margin: EdgeInsets.zero,
                    color: Theme.of(context).colorScheme.tertiaryContainer,
                    child: ListTile(
                      leading: const Icon(SolarIconsOutline.shieldCheck),
                      title: Text(
                        context.l10n.warrantyReturning(
                          d(hit.completedAt!),
                          hit.orderNumber,
                          d(hit.warrantyUntil!),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ]),
      ],
      [
        _Section(null, gap: 0, [
          // The job card and the final bill are both built from these, which
          // is why they come off one shared list rather than being typed.
          // One row, the shop's most common first; typing finds the rest.
          BigBox(
            controller: _complaintFind,
            child: TextField(
              textInputAction: TextInputAction.search,
              key: const Key('service-complaintFind'),
              controller: _complaintFind,
              onChanged: (_) => setState(() {}),
              // A search over the chips under it, no name over it (the
              // boards): the section's name is above.
              decoration: InputDecoration(
                hintText: context.l10n.findAnIssue,
                prefixIcon: boxIcon(
                  const Icon(SolarIconsOutline.magnifier, size: 20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ToggleRow(
            values: byUse(
              _complaintOptions,
              context.read<ServiceRepository>().orders.expand(
                (o) => o.complaints,
              ),
            ),
            picked: _complaints.toSet(),
            typed: _complaintFind.text,
            keyPrefix: 'complaint',
            onToggle: (c, on) {
              setState(() {
                on ? _complaints.add(c) : _complaints.remove(c);
                // Picked: back to the whole row for the next one.
                if (on) _complaintFind.clear();
              });
              _recompute();
            },
            // An issue the list does not have: "+ New", or "+ Add …" for
            // what is typed in the find box. Close to one it has (battery
            // dropping ~ battery drain): asked first.
            onAdd: (c) {
              fileOption(context, OptionKind.complaintTypes, c);
              setState(() {
                _complaints.add(c);
                _complaintFind.clear();
              });
              _recompute();
            },
          ),
          if (errors.containsKey('complaints'))
            _ErrorText(errors['complaints']!),
        ]),
        _Section(null, [
          // PIN, Pattern or Password; the picked one tapped again comes off,
          // and nothing picked is no lock (owner, 2026-12-29).
          StepTitle(
            icon: SolarIconsOutline.lockKeyhole,
            title: context.l10n.repHowLocked,
          ),
          const SizedBox(height: 8),
          PickRow(
            key: const Key('service-lockType'),
            values: _lockTypeOptions,
            typed: _lockType == 'None' ? '' : _lockType,
            keyPrefix: 'lock',
            // [typed] is the lock picked, not a box.
            findBox: true,
            onPicked: (picked) {
              // Taken off: no lock. A phone nobody could check goes back to
              // "Can't check now" first.
              final t = picked.isNotEmpty
                  ? picked
                  : _untestable && _lockType != kLockUnchecked
                  ? kLockUnchecked
                  : 'None';
              // A code to type opens over the form; the lock is picked with
              // it, so Cancel leaves the old one (owner, 2026-12-29).
              if (_typesCode(t) && t != _lockType) {
                unawaited(_editLockCode(t));
                return;
              }
              setState(() => _pickLock(t));
              _recompute();
            },
          ),
          // A phone that cannot be unlocked cannot be tested, and an
          // untested job comes straight back.
          // A pattern is drawn, not typed: the person at the counter is
          // copying a shape off the phone in front of them.
          if (_lockType == 'Pattern') ...[
            // Drawn in its own sheet: a pad in the middle of a scrolling
            // form caught ordinary scrolls as patterns (#3).
            PatternLine(
              key: const Key('pattern-open'),
              value: _c['lockValue']!.text.trim(),
              error: errors['lockValue'],
              onTap: () async {
                final drawn = await drawPatternSheet(
                  context,
                  initial: _c['lockValue']!.text,
                );
                if (drawn == null || !mounted) return;
                setState(() => _c['lockValue']!.text = drawn);
                _recompute();
              },
            ),
            const SizedBox(height: 12),
          ] else if (_lockType != 'None' && _lockType.isNotEmpty) ...[
            SmallFormLine(
              key: const Key('service-lock-code'),
              title: _lockCodeName(_lockType),
              value: _c['lockValue']!.text.trim().isEmpty
                  ? context.l10n.codeNotTyped
                  : _c['lockValue']!.text.trim(),
              action: _c['lockValue']!.text.trim().isEmpty
                  ? context.l10n.add
                  : context.l10n.edit,
              error: errors['lockValue'],
              onTap: () => _editLockCode(_lockType),
            ),
            const SizedBox(height: 10),
          ],
          if ((widget.existing == null ||
                  (widget.existing?.lockCodeNotGiven ?? false)) &&
              _lockAsksCode &&
              _c['lockValue']!.text.trim().isEmpty)
            CheckboxListTile(
              key: const Key('lock-no-code'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              value: _noLockCode,
              title: Text(context.l10n.lockCustomerWontSay),
              onChanged: (v) {
                setState(() => _noLockCode = v ?? false);
                _recompute();
              },
            ),
          // One line however long the shop's list is; the list opens over the
          // form (owner, 2026-12-29).
          SmallFormLine(
            key: const Key('service-accessories'),
            title: context.l10n.leftWithTheDevice,
            value: [for (final a in _accessories) shopValue(context, a)]
                .join(', '),
            lines: null,
            action: _accessories.isEmpty ? context.l10n.add : context.l10n.edit,
            onTap: _editAccessories,
          ),
          const SizedBox(height: 18),
          _field(
            'complaintNotes',
            context.l10n.whatTheCustomerSaid,
            errors,
            lines: 3,
            before: 8,
          ),
        ]),
        if (_oldPhotos.isNotEmpty) ...[
          Text(
            context.l10n.repOldPhotos(
              _previousNumber.isEmpty ? _previousId : _previousNumber,
            ),
            key: const Key('old-photos-line'),
            style: TextStyle(fontSize: 12, color: context.look.inkMuted),
          ),
          const SizedBox(height: 6),
          // Two answers side by side, the same size (owner, 2026-12-22).
          Row(
            children: [
              Expanded(
                child: WideButton(
                  key: const Key('old-photos-replace'),
                  compact: true,
                  onPressed: _replaceOldPhotos,
                  label: context.l10n.repReplaceOldPhotos,
                ),
              ),
              const SizedBox(width: ButtonGap.between),
              Expanded(
                child: WideButton(
                  key: const Key('old-photos-keep'),
                  compact: true,
                  onPressed: _keepOldPhotos,
                  label: context.l10n.repKeepOldPhotos,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        // What it looked like when it came in: scratches, a cracked back.
        PhotoStrip(
          keyPrefix: 'intake-photo',
          photos: _photos,
          required: _photoRequired,
          error: errors['photos'],
          note: _untestable && _photoRequired
              ? context.l10n.repPhotosNeeded
              : null,
          named: [
            if (_untestable) ...[
              NamedPhoto(
                name: 'front',
                label: context.l10n.repPhotoFront,
                url: _frontPhoto,
                onAdd: (url) async {
                  setState(() {
                    _frontPhoto = url;
                    _photos.add(url);
                  });
                  _recompute();
                },
              ),
              NamedPhoto(
                name: 'back',
                label: context.l10n.repPhotoBack,
                url: _backPhoto,
                onAdd: (url) async {
                  setState(() {
                    _backPhoto = url;
                    _photos.add(url);
                  });
                  _recompute();
                },
              ),
            ],
          ],
          onAdd: (url) async {
            setState(() => _photos.add(url));
            _recompute();
          },
          onRemove: (url) {
            setState(() {
              _photos.remove(url);
              if (_frontPhoto == url) _frontPhoto = '';
              if (_backPhoto == url) _backPhoto = '';
            });
            _recompute();
          },
        ),
        const SizedBox(height: 12),
      ],
      [
        _Section(null, [
          _pair(
            _field(
              'estimatedPrice',
              context.l10n.estimateQuoted,
              errors,
              keyboard: TextInputType.number,
              required: true,
              money: true,
              about: context.l10n.repHelpEstimate,
            ),
            // Split: the line under "How" says it instead.
            _split
                ? const SizedBox.shrink()
                : _field(
                    'advancePaid',
                    context.l10n.advancePaid,
                    errors,
                    keyboard: TextInputType.number,
                    money: true,
                    about: context.l10n.repHelpAdvance,
                  ),
          ),
          // How the advance came in, for the day's report. Stays while
          // Split is picked, so it can be unpicked.
          if (_advanceNow > 0 || _split) ...[
            Text(
              context.l10n.salePaidBy,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PayTiles(
                // Split only on a new job, as in Buy phone.
                ways: [
                  'Cash',
                  'UPI',
                  'Card',
                  if (widget.existing == null) 'Split',
                ],
                picked: _advanceMethodPicked ? _advanceMethod : null,
                keyOf: (m) => Key('advance-$m'),
                onPicked: (m) {
                  // Two boxes to fill: a small form over this one.
                  if (m == kSplitWay) {
                    unawaited(_editSplit());
                    return;
                  }
                  setState(() {
                    // Back from a split: the parts become the one advance.
                    if (_split) {
                      final sum = _advanceNow;
                      _c['advancePaid']!.text = sum > 0 ? _money(sum) : '';
                    }
                    _advanceMethod = m;
                    _advanceMethodPicked = true;
                  });
                  _recompute();
                },
              ),
            ),
            if (errors['advanceMethod'] case final e?)
              KeyedSubtree(
                key: const Key('service-advanceMethod'),
                child: _ErrorText(e),
              ),
            if (_advanceMethod == 'Card' && _advanceAdded > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CardChargePicker(
                  name: 'advance',
                  settings: shopSettingsOf(context),
                  kind: _cardKind,
                  amount: _advanceAdded,
                  onKind: (k) {
                    setState(() => _cardKind = k);
                    _recompute();
                  },
                ),
              ),
            if (_split) ...[
              SmallFormLine(
                key: const Key('service-split'),
                title: shopValue(context, kSplitWay),
                value: [
                  for (final (way, field) in const [
                    ('Cash', 'splitCash'),
                    ('UPI', 'splitUpi'),
                  ])
                    if (asAmount(_c[field]!.text) > 0)
                      '${shopValue(context, way)} '
                          '${rupees(asAmount(_c[field]!.text))}',
                ].join(' · '),
                action: context.l10n.edit,
                // The Advance box is hidden while split: what it would say
                // is said here.
                error: errors['advancePaid'],
                onTap: _editSplit,
              ),
              const SizedBox(height: 10),
            ],
            if (_advanceMethodPicked || _split) ...[
              PayNoteBox(name: 'service', controller: _c['payNote']!),
              const SizedBox(height: 12),
            ],
          ],
          // An edit that brings the advance down asks how the money went
          // back, also when none is left (the row above is gone then).
          if (_advanceBack > 0) ...[
            Text(
              context.l10n.repAdvanceBackHow(rupees(_advanceBack)),
              key: const Key('advance-back-how'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PayTiles(
                ways: _refundWays,
                picked: _refundMethod,
                keyOf: (m) => Key('advance-back-$m'),
                onPicked: (m) {
                  setState(() => _refundMethod = m);
                  _recompute();
                },
              ),
            ),
            if (errors['advanceMethod'] case final e? when _advanceNow <= 0)
              KeyedSubtree(
                key: const Key('service-advanceMethod'),
                child: _ErrorText(e),
              ),
          ],
          // What is left once the advance is off: the same figure the bill
          // and the hand-over use.
          if (order.estimatedPrice > 0) ...[
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.repLeftToPay,
                    style: TextStyle(color: context.look.inkMuted),
                  ),
                ),
                Text(
                  rupees(order.toCollect),
                  key: const Key('service-leftToPay'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          _DateRow(
            label: context.l10n.promisedToCustomer,
            fieldKey: 'service-expectedAt',
            value: _expectedAt,
            error: errors['expectedCompletionAt'],
            onPicked: (d) {
              setState(() => _expectedAt = d);
              _recompute();
            },
          ),
          _PromiseQuickPicks(
            value: _expectedAt,
            onPicked: (d) {
              setState(() => _expectedAt = d);
              _recompute();
            },
          ),
        ]),
        _Section(null, [
          StepTitle(
            icon: SolarIconsOutline.documentText,
            title: context.l10n.repForShop,
          ),
          const SizedBox(height: 8),
          IntakeFold(
            name: 'technician',
            title: context.l10n.technician,
            summary: _c['technician']!.text.trim().isNotEmpty
                ? personLabel(context, _c['technician']!.text)
                : _outsideBy.trim().isNotEmpty
                ? context.l10n.technicianOutside(_outsideBy.trim())
                : context.l10n.nobodyYet,
            open: _open.contains('technician'),
            onToggle: () => _toggleFold('technician'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // No box to put the "?" in: the answers are buttons.
                HelpTitle(
                  text: context.l10n.technician,
                  help: context.l10n.technicianPickHint,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                TechnicianPicker(
                  key: const Key('service-technician'),
                  uid: _technicianUid,
                  name: _c['technician']!.text,
                  onPicked: (uid, name) {
                    setState(() {
                      _technicianUid = uid;
                      _c['technician']!.text = name;
                    });
                    // Checked again, so "Nobody is on this job yet" goes
                    // (it saves the draft too).
                    _recompute();
                  },
                  // Outside labour can be the one on the job: the same
                  // person as "who did the outside work" in the costs.
                  outsideBy: _outsideBy,
                  onOutsidePicked: (name) {
                    _outsideBy = name;
                    _fillUsualPrice();
                    // What they charge is shown, not filled out of sight
                    // (owner, 2026-12-24).
                    _open.add('costs');
                    _recompute();
                  },
                ),
              ],
            ),
          ),
          // Staff without "see cost and profit" type the costs on a new
          // job only, and never see the profit (report 2 #1, the same rule
          // as the handset form).
          if (canSeeMargins(context) || widget.existing == null)
            IntakeFold(
              name: 'costs',
              title: canSeeMargins(context)
                  ? context.l10n.repCostsProfit
                  : context.l10n.repCosts,
              summary: canSeeMargins(context)
                  ? context.l10n.repCostsAndProfit(
                      rupees(order.costs),
                      rupees(order.estimatedProfit),
                    )
                  : context.l10n.repCostsOnly(rupees(order.costs)),
              danger: canSeeMargins(context) && order.quotedAtALoss,
              open: _open.contains('costs'),
              onToggle: () => _toggleFold('costs'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (canSeeMargins(context) || widget.existing == null) ...[
                    _pair(
                      _field(
                        'rawMaterialCost',
                        context.l10n.rawMaterial,
                        errors,
                        keyboard: TextInputType.number,
                        money: true,
                        about: context.l10n.repHelpRawMaterial,
                        // Their sum once a supplier is picked.
                        readOnly: _rawFrom.isNotEmpty,
                      ),
                      _field(
                        'outsideLabourCost',
                        context.l10n.outsideLabour,
                        errors,
                        keyboard: TextInputType.number,
                        money: true,
                        about: context.l10n.repHelpOutsideLabour,
                      ),
                    ),
                    if (errors.containsKey('costs'))
                      _ErrorText(errors['costs']!),
                    // Several parts on one job, added up. Once a supplier
                    // is picked the box is their sum, so not then.
                    if (_rawFrom.isEmpty)
                      CalcAction(
                        _c['rawMaterialCost']!,
                        key: const Key('service-parts-calc'),
                        name: context.l10n.rawMaterial,
                      ),
                    RawSuppliers(
                      value: _rawFrom,
                      cost: _c['rawMaterialCost']!,
                      onChanged: (v) {
                        _rawFrom = v;
                        _recompute();
                      },
                    ),
                    // Picked here, on a new job or an edit, and already
                    // picked when the phone is handed over.
                    const SizedBox(height: 10),
                    OutsidePersonRow(
                      value: _outsideBy,
                      onChanged: (v) {
                        _outsideBy = v;
                        _fillUsualPrice();
                        _recompute();
                      },
                    ),
                    // Their usual price for this problem, and a tick to
                    // keep a new one (owner, 2026-12-22).
                    if (_outsideBy.trim().isNotEmpty &&
                        _c['outsideLabourCost']!.text.trim().isEmpty)
                      CheckboxListTile(
                        key: const Key('outside-cost-unknown'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        value: _outsideCostUnknown,
                        title: Text(context.l10n.outsideCostNotKnownYet),
                        onChanged: (v) {
                          setState(() => _outsideCostUnknown = v ?? false);
                          _recompute();
                        },
                      ),
                    UsualPriceBox(
                      person: _outsideBy,
                      problems: _complaints,
                      cost: _c['outsideLabourCost']!.text,
                      keep: _keepUsual,
                      onKeepChanged: (v) => setState(() => _keepUsual = v),
                      onUse: (v) {
                        _c['outsideLabourCost']!.text = formatMoneyInput(v);
                        _recompute();
                      },
                    ),
                  ],
                  if (canSeeMargins(context)) ...[
                    // Live, so a quote below cost is visible before it is
                    // given: the sum that makes the profit, as in Buy phone
                    // (board A, owner 2026-12-22).
                    _RepairCostCard(order: order),
                  ],
                ],
              ),
            ),
          IntakeFold(
            name: 'cameIn',
            title: context.l10n.deviceCameIn,
            summary: _receivedAt == null ? '' : formatDayTime(_receivedAt!),
            open: _open.contains('cameIn'),
            onToggle: () => _toggleFold('cameIn'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DateRow(
                  label: context.l10n.deviceCameIn,
                  fieldKey: 'service-receivedAt',
                  value: _receivedAt,
                  error: errors['receivedAt'],
                  onPicked: (d) {
                    setState(() => _receivedAt = d);
                    _recompute();
                  },
                ),
              ],
            ),
          ),
        ]),
        if (_result.hasWarnings) PlainNotes(_result.warnings.values),
      ],
    ];

    final wholeForm = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // THREE STEPS (owner's pick, 2026-12-08): whose phone, how it is
            // locked and what is wrong, then money and dates. Every field of
            // the one long form is still here, just on its step.
            FormSheetHeader(
              title: widget.existing == null
                  ? context.l10n.takeInARepair
                  : context.l10n.editNamed(widget.existing!.orderNumber),
              step: _step,
              steps: steps.length,
              closeLabel: MaterialLocalizations.of(context).closeButtonTooltip,
              onClose: _discard,
              bar: FormStepBar(
                step: _step,
                labels: labels,
                problems: problems,
                onTap: _goTo,
              ),
            ),
            Expanded(
              // The box being typed in goes to the top, so what is under it
              // (names to pick, the next questions) shows over the keyboard,
              // as in Buy phone (owner, 2026-12-21: the repair form too).
              child: TypingToTop(
                builder: (context, room) => ListView(
                  // A fresh scroll position per step: Next lands at the top.
                  key: ValueKey('repair-step-$_step'),
                  padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + room),
                  children: [
                    if (_laptop != LaptopStand.none &&
                        (_laptop != LaptopStand.skipped || _step == 0))
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: LaptopStrip(
                          stand: _laptop,
                          check: _watch?.of(_draftKey),
                          now: _watch?.now ?? DateTime.now,
                          filled: _laptopRead.keys.where(_measured).length,
                          step: _step,
                          onOpen: _openLaptopSheet,
                          onSkip: _skipLaptop,
                          onKeep: _keepAsDraft,
                          onSee: () => _goTo(0),
                          onAgain: () {
                            _askLaptop();
                            _openLaptopSheet();
                          },
                        ),
                      ),
                    // What could not be tested, over the step it changes.
                    if (_step == 1 && _untestable)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 4),
                        child: IntakeNote(
                          key: const Key('intake-untested'),
                          title: _condition == kIntakeDead
                              ? context.l10n.repDeadReceived
                              : context.l10n.repNoDisplayReceived,
                          body: context.l10n.repNotTestedNote,
                        ),
                      ),
                    // "Whose phone is it?" is answered by the line under it.
                    // On step 1 it stands under the phone's condition.
                    if (_step != 0 || !_whoLine && !_asksCondition)
                      _stepTitle(_step, titles[_step]),
                    // What Back kept last time came back: said on whichever
                    // step the form opens at.
                    if (_editDraftBack)
                      Card(
                        key: const Key('repair-edit-draft-banner'),
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: ListTile(
                          leading: const Icon(SolarIconsOutline.restart),
                          title: Text(context.l10n.repEditDraftBack),
                        ),
                      ),
                    ...steps[_step],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // A white bar under the form, as on the boards.
      bottomNavigationBar: FormFooter(
        child: _step < steps.length - 1
            ? Row(
                children: [
                  if (_step > 0) ...[
                    FormBackCircle(size: 56, onPressed: () => _goTo(_step - 1)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      key: const Key('repair-next'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: _next,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              context.l10n.wizNextTo(labels[_step + 1]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(SolarIconsOutline.altArrowRight),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : FormSaveRow(
                onBack: () => _goTo(_step - 1),
                more: [
                  MoreAction(
                    key: 'service-save-print',
                    icon: SolarIconsOutline.printer,
                    label: context.l10n.saveAndPrint,
                    onTap: () => _save(print: true),
                  ),
                  // The same customer brought more than one phone.
                  if (widget.existing == null)
                    MoreAction(
                      key: 'service-save-another',
                      icon: SolarIconsOutline.addCircle,
                      label: context.l10n.saveAddAnotherPhone,
                      onTap: () => _save(print: false, another: true),
                    ),
                ],
                main: FilledButton(
                  key: const Key('service-save'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: () => _save(print: false),
                  child: Text(context.l10n.save),
                ),
              ),
      ),
    );
    return guardClose(wholeForm, onClose: _discard);
  }

  ShopSettings get _shopSettings =>
      context.watch<SettingsRepository>().settings;

  /// The shop's list, plus whatever this record already carries.
  ///
  /// A value written by an older build, or one an admin has since removed from
  /// settings, must not vanish from the chips when somebody opens the form to
  /// change a price — and for a dropdown it must not vanish at all, because a
  /// value that is not among its items throws.
  List<String> _withExisting(OptionKind kind, Iterable<String> current) {
    final list = _shopSettings.list(kind);
    return [
      ...list.values,
      for (final value in current)
        if (value.trim().isNotEmpty && !list.contains(value)) value,
    ];
  }

  /// This brand's models: the shop's list plus what its records carry.
  List<String> _modelChoices(BuildContext context) => modelChoices(
    _shopSettings.modelsFor(_c['brand']!.text),
    _c['brand']!.text,
    modelRecords(context),
  );

  /// Said under Model when the brand has nothing to offer yet.
  String? _noModelsHint(BuildContext context) {
    final brand = _c['brand']!.text.trim();
    if (brand.isEmpty || _c['model']!.text.trim().isNotEmpty) return null;
    if (_modelChoices(context).isNotEmpty) return null;
    return context.l10n.noModelsYet(brand);
  }

  List<String> get _lockTypeOptions => [
    if (_untestable || _lockType == kLockUnchecked) kLockUnchecked,
    ...kRepairLocks,
    // An old repair keeps the lock it was saved with.
    if (_lockType.isNotEmpty &&
        _lockType != 'None' &&
        _lockType != kLockUnchecked &&
        !kRepairLocks.contains(_lockType))
      _lockType,
  ];

  List<String> get _complaintOptions =>
      _withExisting(OptionKind.complaintTypes, _complaints);

  List<String> get _accessoryOptions =>
      _withExisting(OptionKind.accessories, _accessories);

  /// Another kind of lock: the code typed for the old one goes, as in
  /// Missing details. A PIN kept under "None" was still saved and printed.
  void _pickLock(String type) {
    if (type != _lockType) _c['lockValue']!.clear();
    _lockType = type;
  }

  /// A lock with a code to type. Not None, a pattern (drawn on its own
  /// page), "Not checked" (nobody was asked), or a tap that took the pick off.
  static bool _typesCode(String type) =>
      type.isNotEmpty &&
      type != 'None' &&
      type != 'Pattern' &&
      type != kLockUnchecked;

  /// A finger or a face goes home with the customer: what opens the phone
  /// after a restart is the code behind it. Only old repairs have one now.
  String _lockCodeName(String type) => type == kLockUnchecked
      ? context.l10n.repCodeIfTold
      : type == 'Fingerprint' || type == 'Face Unlock'
      ? context.l10n.lockBackupCode
      : context.l10n.code;

  /// The lock's code, in a small form over this one.
  Future<void> _editLockCode(String type) async {
    final code = await showInputSheet<String>(
      context: context,
      askBeforeClose: true,
      builder: (_) => LockCodeForm(
        keyPrefix: 'service',
        type: type,
        name: _lockCodeName(type),
        // Another kind of lock: the code typed for the old one goes.
        code: type == _lockType ? _c['lockValue']!.text : '',
      ),
    );
    if (code == null || !mounted) return;
    setState(() {
      _pickLock(type);
      _c['lockValue']!.text = code;
    });
    _recompute();
  }

  /// What was left with the phone, in a small form over this one.
  Future<void> _editAccessories() async {
    final r = await showInputSheet<({List<String> picked, List<String> added})>(
      context: context,
      askBeforeClose: true,
      builder: (_) => PickManyForm(
        keyPrefix: 'accessory',
        title: context.l10n.leftWithTheDevice,
        values: _accessoryOptions,
        picked: [..._accessories],
      ),
    );
    if (r == null || !mounted) return;
    for (final a in r.added) {
      fileOption(context, OptionKind.accessories, a);
    }
    setState(() {
      _accessories
        ..clear()
        ..addAll(r.picked);
    });
    _recompute();
  }

  /// Split: the advance in cash and by UPI, in a small form over this one.
  /// Split is picked only when it is filled.
  Future<void> _editSplit() async {
    final fresh =
        !_split &&
        _c['splitCash']!.text.trim().isEmpty &&
        _c['splitUpi']!.text.trim().isEmpty;
    final typed = await showInputSheet<SplitTyped>(
      context: context,
      askBeforeClose: true,
      builder: (_) => SplitForm(
        keyPrefix: 'service',
        // What was typed as the advance starts as the cash part.
        cash: fresh ? _c['advancePaid']!.text : _c['splitCash']!.text,
        upi: _c['splitUpi']!.text,
        subtitle: context.l10n.advancePaid,
        summary: (total) => (
          words: '${context.l10n.advancePaid}: ${rupees(total)}',
          waiting: false,
        ),
      ),
    );
    if (typed == null || !mounted) return;
    setState(() {
      _advanceMethod = kSplitWay;
      _advanceMethodPicked = true;
      _c['splitCash']!.text = typed.cash;
      _c['splitUpi']!.text = typed.upi;
    });
    _recompute();
  }

  Widget _field(
    String key,
    String label,
    Map<String, String> errors, {
    TextInputType? keyboard,
    int lines = 1,
    String? help,
    Widget? suffix,
    bool required = false,
    String? search,
    FocusNode? focus,
    bool money = false,
    bool readOnly = false,
    String? about,
    double before = 0,
    double after = 4,
  }) => Semantics(
    // Each box its own node, reported where it is drawn (report 2 #14).
    container: true,
    child: Padding(
      padding: EdgeInsets.only(top: before, bottom: after),
      child: _withLaptop(
        key,
        CountAbove(
          box: _c[key]!,
          most: maxDigitsFor(key),
          help: about,
          name: label,
          child: NextWhenFull(
            digits: maxDigitsFor(key),
            controller: _c[key]!,
            child: Shake(
              tries: _refused,
              wrong: money && errors[key] != null,
              child: BigBox(
                controller: _c[key]!,
                lines: lines,
                money: money,
                child: Builder(
                  builder: (context) => TextField(
                    textInputAction: lines == 1
                        ? TextInputAction.next
                        : TextInputAction.newline,
                    key: Key('service-$key'),
                    controller: _c[key],
                    readOnly: readOnly,
                    focusNode: focus,
                    keyboardType: keyboardFor(key) ?? keyboard,
                    textCapitalization: capitalizationFor(key),
                    maxLines: lines,
                    // The app-wide typing rule for this kind of box (input_rules.dart).
                    inputFormatters: money
                        ? commaMoneyInput()
                        : inputRuleFor(key),
                    maxLength: maxDigitsFor(key),
                    buildCounter: noCounter,
                    // Money is written big, as in Buy phone (board A, owner
                    // 2026-12-22).
                    style: money
                        ? Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)
                        : null,
                    decoration: InputDecoration(
                      label: FieldLabel(
                        label,
                        required: required,
                        mark: _measured(key)
                            ? MeasuredMark(
                                narrow: key == 'ram' || key == 'storage',
                              )
                            : null,
                      ),
                      floatingLabelBehavior: money
                          ? FloatingLabelBehavior.always
                          : null,
                      // The ₹ in front says "money" before the name is read.
                      prefixText: money ? '₹ ' : null,
                      // A search over the chips under it (the boards, 2026-12-08).
                      hintText: search,
                      prefixIcon: boxIcon(
                        search == null
                            ? null
                            : const Icon(SolarIconsOutline.magnifier, size: 20),
                      ),
                      errorText: errors[key],
                      helperText: help,
                      suffixIcon: boxIcon(suffix),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  /// The box, and under it what the laptop read when that is something else.
  Widget _withLaptop(String key, Widget box) {
    final read = _laptopRead[key];
    // One shape either way: a box being typed in must not be built anew.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        box,
        if (read != null && !_measured(key))
          LaptopSays(
            key: Key('laptop-says-$key'),
            value: read,
            onUse: () => _c[key]!.text = read,
          ),
      ],
    );
  }
}

const List<String> _fields = [
  // The advance in two ways at once (owner, 2026-12-22): cash and UPI.
  'splitCash',
  'splitUpi',
  'payNote',
  'customerPhone',
  'customerName',
  'customerAddress',
  'brand',
  'model',
  'imei',
  'ram',
  'storage',
  'serial',
  'lockValue',
  'complaintNotes',
  'estimatedPrice',
  'rawMaterialCost',
  'outsideLabourCost',
  'advancePaid',
  'technician',
];

/// One of the two mandatory dates.
///
/// A row rather than a text field: a date typed by hand is how an unparseable
/// value got into the record in the first place, where it then read as neither
/// overdue nor due nor anything else.
/// One tap for the usual promises — today, tomorrow, 2 or 3 days, a week —
/// instead of opening the calendar. The time stays what it was (6 PM unless
/// changed). Today is offered only before 5 PM: a promise for 6 PM made at
/// 5:55 is not one anybody keeps.
class _PromiseQuickPicks extends StatelessWidget {
  const _PromiseQuickPicks({required this.value, required this.onPicked});

  final DateTime? value;
  final ValueChanged<DateTime> onPicked;

  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = now();
    final today = DateTime(at.year, at.month, at.day);
    final days = [if (at.hour < 17) 0, 1, 2, 3, 7];
    final v = value;
    final chosen = v == null
        ? null
        : DateTime(v.year, v.month, v.day).difference(today).inHours ~/ 24;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ChoiceRow<int>(
        values: days,
        selected: days.contains(chosen) ? chosen : null,
        keyOf: (n) => Key('promise-$n'),
        labelOf: (n) => switch (n) {
          0 => l10n.promiseToday,
          1 => l10n.promiseTomorrow,
          7 => l10n.promiseWeek,
          _ => l10n.promiseInDays(n),
        },
        onPicked: (n) => onPicked(
          DateTime(
            today.year,
            today.month,
            today.day + n,
            n == 0 ? 18 : (v?.hour ?? 18),
            n == 0 ? 0 : (v?.minute ?? 0),
          ),
        ),
      ),
    );
  }
}

/// The estimate, what the job costs the shop, and the profit: the same ring
/// as Buy phone's money box (owner, 2026-12-29: one single style). Only for
/// people who may see profit; the (i) says so.
class _RepairCostCard extends StatelessWidget {
  const _RepairCostCard({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final line = Divider(height: 1, color: context.look.line);
    return Container(
      key: const Key('service-profit'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: context.look.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfitRing(
            price: order.estimatedPrice,
            priceName: l10n.estimateQuoted,
            cost: order.rawMaterialCost + order.outsideLabourCost,
            profit: order.estimatedProfit,
            known: order.estimatedPrice > 0,
            isLoss: order.quotedAtALoss,
            parts: [
              (order.rawMaterialCost, ProfitRing.paid),
              (order.outsideLabourCost, ProfitRing.repairs),
            ],
            help: '${l10n.repHelpProfit} ${l10n.ownerOnly}.',
            amountKey: const Key('service-profit-amount'),
          ),
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RingLegendRow(
                  name: l10n.rawMaterial,
                  colour: ProfitRing.paid,
                  amount: order.rawMaterialCost,
                ),
                line,
                RingLegendRow(
                  name: l10n.outsideLabour,
                  colour: ProfitRing.repairs,
                  amount: order.outsideLabourCost,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.label,
    required this.fieldKey,
    required this.value,
    required this.onPicked,
    this.error,
  });

  final String label;
  final String fieldKey;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // Both dates are needed to save; the day and the time each have a
    // button (the time used to be fixed at 6 PM).
    return DayTimeField(
      label: FieldLabel(label, required: true),
      fieldKey: fieldKey,
      value: value,
      onPicked: onPicked,
      first: DateTime(now.year - 2),
      last: DateTime(now.year + 2),
      error: error,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children, {this.gap = 8});

  /// Over a section with no name. None over a box with no name of its own:
  /// it keeps an empty strip for one.
  final double gap;

  /// No name: the fields carry their own (the boards have no heading
  /// over them).
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title case final t?) FormSection(t) else SizedBox(height: gap),
      ...children,
    ],
  );
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// What the person typed or picked on a repair form, as one comparable
/// string.
///
/// When the job was given to someone, and the day of the advance, are left
/// out: the form stamps them with "now" each time it is read, so one left
/// open past the minute looked changed. Who it was given to, the advance and
/// how it was paid are all still compared.
String repairFormState(ServiceOrder order) => formFingerprint(
  Map.of(order.toMap())
    ..remove('assignedAt')
    ..remove('payments'),
);
