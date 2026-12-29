import '../../../domain/shops/permissions.dart';
import '../../../domain/inventory/cost_check.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/pay_row.dart' show kSplitWay;
import '../../widgets/record_label.dart';
import '../../widgets/plain_notes.dart';
import '../../widgets/cost_check.dart';
import '../../widgets/photo_progress.dart';
import '../../widgets/address_fields.dart';
import '../../widgets/id_proof_field.dart';
import '../../widgets/id_card_address.dart';
import '../../../domain/customers/aadhaar_text.dart';
import '../../../domain/customers/id_proof.dart';
import '../../widgets/busy_button.dart';
import '../../../domain/inventory/imei_reuse.dart';
import '../../../l10n/value_labels.dart';
import '../../../domain/common/dates.dart';
import '../../widgets/discard_guard.dart';
import '../../widgets/id_details_editor.dart';
import '../../../data/firestore_errors.dart';
import '../../../l10n/rule_messages.dart';

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../theme/forest.dart';
import '../../theme/green_white.dart';

import '../../widgets/margins.dart';

import '../../widgets/issue_picker.dart';

import '../../../app/auth_state.dart';
import '../../widgets/contact_buttons.dart';

import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../data/customer_repository.dart';
import '../customers/customer_form_sheet.dart' show openCustomerSheet;
import '../../../data/label_repository.dart';
import '../../../data/photo_uploader.dart';
import '../../widgets/photo_source.dart' show pickPhotoSource;
import '../../widgets/shots_camera.dart';
import '../../../data/shop_photos.dart';
import '../../widgets/shop_photo_image.dart';
import '../../widgets/photo_viewer.dart';
import '../../../data/print_server.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/devices/tac_registry.dart';
import '../../../domain/labels/shop_match.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/inventory/condition_grade.dart';
import '../../../domain/inventory/imei.dart';
import '../../../domain/inventory/purchase_costing.dart';
import '../../../domain/inventory/price_suggestion.dart';
import '../../../domain/inventory/purchase_validation.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/labels/intake_prefill.dart';
import '../../../domain/labels/label_target.dart';
import '../../../domain/settings/option_learning.dart';
import '../../../domain/settings/option_set.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/inventory/stock_state.dart';
import '../../../domain/inventory/stock_repair.dart'
    show complaintsFromPurchase;
import '../../../l10n/display_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/field_help.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/customer_picker.dart' show KeysSwitch;
import '../../widgets/form_steps.dart';
import '../../widgets/checkup_scan.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/print_errors.dart';
import '../../widgets/imei_scan.dart';
import '../../widgets/imei_scan_card.dart';
import 'send_stock_to_repair.dart';
import 'print_declaration.dart';
import 'locked_phone.dart';
import '../service/intake_parts.dart';
import '../service/laptop_check.dart';
import '../../../app/checkup_watch.dart';
import '../../../domain/checkup/checkup.dart';
import '../../../domain/checkup/checkup_code.dart';
import '../../../domain/inventory/purchase_draft.dart';
import '../../../domain/inventory/same_seller.dart';
import '../../../domain/service/intake_condition.dart';
import '../../widgets/kept_drafts.dart' show confirmThrowDraft;
import '../../../domain/service/service_order.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/signature_pad.dart';
import '../../widgets/smart_autocomplete.dart';
import '../../widgets/typing_to_top.dart';
import '../../../domain/inventory/stock_list.dart';
import '../../../domain/common/money.dart';
import '../../../domain/settings/model_choices.dart';
import '../../widgets/model_records.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/label_print_sheet.dart';
import '../../../domain/printing/sticker_layout.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/date_sheet.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../theme/form_look.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/pattern_lock.dart';

/// THE PURCHASE FORM
///
/// Five steps, one screen each, in the order the shop's counter app (the
/// French Mobiles POS) already asks them, so staff find the same questions in
/// the same place: **Seller → Phone → Condition → Price → Photos.** Each step
/// asks only what it must; what is optional is folded away under "Add more
/// details".
///
/// The things worth knowing about this screen:
///
/// - **One validator.** Next checks the step on screen against
///   [validatePurchase]; Save checks everything with the same function and
///   jumps back to the first step with a problem.
/// - **The checklist starts at Working** and staff tap only the faults; the
///   grade follows on every tap, and a hand-picked grade is recorded as such.
/// - **Profit is live**, with the repairs in it.
/// - **Save & print label** saves first, then has the registry assign the
///   sticker number and sends it to the shop printer.
/// - **Dragging the sheet down keeps the draft; the X discards it.**
///
/// A new purchase closed without saving waits as a draft of its own
/// (purchase_draft.dart), behind the drafts line on Mobiles. [draft] opens
/// one of those.
///
/// Returns the last phone saved, or null when it was closed without one.
Future<SecondHandDevice?> openPurchaseSheet(
  BuildContext context, {
  SecondHandDevice? existing,
  IntakePrefill? prefill,
  SecondHandDevice? sameSellerAs,
  ServiceOrder? fromRepair,
  String? draft,
  bool atPrice = false,
}) async {
  // Buying phones is a role switch (permissions.dart).
  if (!mayOrSay(context, Perm.phoneBuy)) return null;
  final repo = context.read<SecondHandRepository>();
  // Said in the shop's language, so it is worked out here, where the
  // language is known.
  final repairNote = fromRepair == null
      ? ''
      : boughtFromRepairNote(context.l10n, fromRepair);
  final settings = context.read<SettingsRepository>();
  final drafts = context.read<DraftStore>();
  // Optional: the form works without them (a test may pump it bare), it just
  // cannot search customers or print a label.
  final customers = _maybe<CustomerRepository>(context);
  final labels = _maybe<LabelRepository>(context);
  final printer = _maybe<PrintServer>(context);
  final photos = _maybe<PhotoUploader>(context);
  final laptop = checkupWatchOf(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final kept = context.l10n.buyDraftKept;
  var slot = '';
  Future<Object?> open(
    SecondHandDevice? seller, {
    String? resume,
    ServiceOrder? job,
    bool sameVisit = false,
  }) => showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    // No swipe-down close: a slip of the thumb lost a half-filled form
    // (owner, 2026-12-17). Back, a tap outside and the X close it, and
    // they ask first once something was typed (DiscardGuard.guardClose).
    showDragHandle: false,
    enableDrag: false,
    useSafeArea: true,
    // Over the whole app, not inside the tab: the title bar and the bottom
    // bar would otherwise take a third of a small phone away from the form.
    useRootNavigator: true,
    builder: (_) => MultiProvider(
      providers: [
        Provider<DraftStore>.value(value: drafts),
        // ChangeNotifierProvider, not Provider: the sheet sits over the list
        // and has to see a stock change made from anywhere else. A plain
        // Provider of a Listenable silently never updates its dependents.
        ChangeNotifierProvider<SecondHandRepository>.value(value: repo),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        if (customers != null)
          ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        if (labels != null)
          ChangeNotifierProvider<LabelRepository>.value(value: labels),
        if (printer != null) Provider<PrintServer>.value(value: printer),
        if (photos != null) Provider<PhotoUploader>.value(value: photos),
        if (laptop != null)
          ChangeNotifierProvider<CheckupWatch>.value(value: laptop),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: GreenWhiteForm(
          calm: true,
          child: PurchaseForm(
            existing: existing,
            atPrice: atPrice && existing != null,
            prefill: seller == null && resume == null ? prefill : null,
            sameSellerAs: seller,
            sameVisit: sameVisit,
            fromRepair: job,
            repairNote: repairNote,
            draft: resume,
            newDraft: slot = job != null
                ? draftKey('second_hand', id: 'repair-${job.id}')
                : resume ?? newPurchaseDraftKey(DateTime.now()),
          ),
        ),
      ),
    ),
  );

  // "…& buy another from this seller" closes the form with the phone just
  // bought and opens the next one with the seller already filled in.
  var result = await open(
    sameSellerAs,
    resume: draft,
    job: sameSellerAs == null ? fromRepair : null,
  );
  SecondHandDevice? last;
  while (result is AnotherPurchase && context.mounted) {
    last = result.saved;
    // The seller is still at the counter: this visit's signature comes too.
    result = await open(result.saved, sameVisit: true);
  }
  if (result is SecondHandDevice) last = result;
  if (existing == null) {
    if (result == null && await drafts.read(slot) != null) {
      messenger?.showSnackBar(SnackBar(content: Text(kept)));
    }
    purchaseDraftsTick.value++;
  }
  // A new purchase: thank the seller, one tap (not for an edit).
  final bought = last;
  if (existing == null &&
      bought != null &&
      bought.sellerPhone.isNotEmpty &&
      context.mounted) {
    String shop = '';
    try {
      shop = context.read<AuthState>().shopName ?? '';
    } on ProviderNotFoundException {
      shop = '';
    }
    // The declaration can be printed from here too, the same paper as the
    // phone's page; only once it is complete (signed, with an ID), since a
    // message about what is missing would be hidden under this sheet.
    await offerThankYou(
      context,
      phone: bought.sellerPhone,
      message: thankYouPurchaseText(context.l10n, shop: shop, phone: bought),
      extraAction: validateDeclaration(bought).isValid
          ? OutlinedButton.icon(
              key: const Key('purchase-print-declaration'),
              onPressed: () => printPurchaseDeclaration(context, bought),
              icon: const Icon(SolarIconsOutline.printer),
              label: Text(context.l10n.printDeclaration),
            )
          : null,
    );
  }
  return last;
}

/// The WhatsApp thank-you to the seller: what they were paid, and what the
/// shop still owes them. Nothing paid yet is said as what will be paid, not
/// "Paid to you: ₹0" (bug review 2026-12-23, #37).
String thankYouPurchaseText(
  AppLocalizations l10n, {
  required String shop,
  required SecondHandDevice phone,
}) {
  final paid = phone.paidToSeller;
  final owed = phone.owedToSeller;
  if (owed <= 0) {
    return l10n.thankYouPurchase(shop, phone.title, rupees(paid));
  }
  if (paid <= 0) {
    return l10n.thankYouPurchaseOwed(shop, phone.title, rupees(owed));
  }
  return l10n.thankYouPurchasePart(
    shop,
    phone.title,
    rupees(paid),
    rupees(owed),
  );
}

/// Goes up when a purchase form closes: the drafts line on Mobiles reads
/// again.
final purchaseDraftsTick = ValueNotifier<int>(0);

/// What a phone bought from a repair job says about where it came from: the
/// job, and what it came in for.
String boughtFromRepairNote(AppLocalizations l10n, ServiceOrder job) {
  final ref = job.orderNumber.isEmpty ? job.id : job.orderNumber;
  return job.complaints.isEmpty
      ? l10n.boughtFromRepair(ref)
      : l10n.boughtFromRepairFor(ref, job.complaints.join(', '));
}

/// What the purchase form answers with when another phone is coming from
/// the same seller.
class AnotherPurchase {
  const AnotherPurchase(this.saved);

  final SecondHandDevice saved;
}

T? _maybe<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}

class PurchaseForm extends StatefulWidget {
  const PurchaseForm({
    super.key,
    this.existing,
    this.prefill,
    this.sameSellerAs,
    this.sameVisit = false,
    this.fromRepair,
    this.repairNote = '',
    this.draft,
    this.newDraft,
    this.atPrice = false,
  });

  final SecondHandDevice? existing;

  /// An edit opened by "Set the price": it starts on the Money step.
  final bool atPrice;

  /// The kept draft to go on with; null for a fresh form.
  final String? draft;

  /// Where a fresh form keeps itself.
  final String? newDraft;

  /// A repair customer's phone, being bought into stock: the phone and the
  /// customer (as the seller) come from the job, and the purchase keeps a
  /// draft of its own, apart from any other half-typed purchase.
  final ServiceOrder? fromRepair;

  /// Put in the notes of a phone bought from [fromRepair]: which job it came
  /// from (see [boughtFromRepairNote]).
  final String repairNote;

  /// Another phone from the seller of this one: the seller step is filled in
  /// (name, numbers, ID, ID photos, signature) and the form opens on the
  /// phone step.
  final SecondHandDevice? sameSellerAs;

  /// [sameSellerAs] was saved just now with "Save & buy another": the seller
  /// is still here, so this visit's signature, agreement, "ID checked" tick
  /// and date come too. From the phone's page on a later day they do not:
  /// the seller signs again for the new phone (same_seller.dart).
  final bool sameVisit;

  /// From a scan of the phone's barcode. Prefills and stays editable — the
  /// device table is incomplete and can be wrong about a refurbished handset.
  final IntakePrefill? prefill;

  @override
  State<PurchaseForm> createState() => _PurchaseFormState();
}

/// The steps, in order.
const int _kSeller = 0;
const int _kPhone = 1;
const int _kCondition = 2;
const int _kPrice = 3;
const int _kPhotos = 4;

/// The seller's declaration and signature: a step of its own, not hidden
/// under the photos where nobody scrolled to it.
const int _kSign = 5;

class _PurchaseFormState extends State<PurchaseForm>
    with DiscardGuard<PurchaseForm> {
  final _c = <String, TextEditingController>{};
  final _answers = <String, bool?>{};

  /// The Condition step's closed lines (board BuyFour, owner 2026-12-17):
  /// the one open now, and those already looked at. Only how the step
  /// looks; nothing here is saved. All closed to start (owner, 2026-12-29).
  String? _openLine;

  /// Edit was tapped on the Phone step's card: the boxes show again.
  bool _phoneEdit = false;

  /// The Money step's Supplier line was opened (board BuyFive-1).
  bool _supplierOpen = false;
  final _seenLines = <String>{};

  /// The checkup scanned off the phone (owner, 2026-12-23). While there is
  /// one, a check it could not do has no answer at all, and is asked about
  /// before going on.
  PhoneCheckup? _checkup;

  /// The checks it answered, and those a person did: a scan never writes
  /// over the second.
  final _fromCheckup = <String>{};
  final _byHand = <String>{};

  /// What nobody has looked at yet: only after a scan.
  List<ConditionItem> _checksLeft() => _checkup == null
      ? const []
      : [
          for (final i in checklistFor(_c['brand']!.text))
            if (!_answers.containsKey(i.key)) i,
        ];

  Future<void> _scanCheckup() async {
    final checkup = await scanCheckup(
      context,
      brand: _c['brand']!.text,
      model: _c['model']!.text,
    );
    if (checkup == null || !mounted) return;
    final found = conditionFrom(
      checkup,
      checklist: checklistFor(_c['brand']!.text),
    );
    setState(() {
      // The scan before this one was perhaps another phone's.
      for (final key in _fromCheckup) {
        if (_byHand.contains(key)) continue;
        final kept = widget.existing?.conditionAnswers[key];
        kept == null ? _answers.remove(key) : _answers[key] = kept;
      }
      _fromCheckup.clear();
      for (final MapEntry(:key, value: works) in found.entries) {
        if (_byHand.contains(key)) continue;
        _answers[key] = works;
        _fromCheckup.add(key);
        // A fault changes the letter, as when it is tapped.
        if (!works) _gradeOverride = null;
      }
      _checkup = checkup;
      _openLine = null;
    });
    _recompute();
    // Straight to where a person said it works and the checkup did not.
    if (checklistFor(_c['brand']!.text).any((i) => _faultOverruled(i.key))) {
      await _showByHand();
    }
  }

  /// "Check by hand", brought into sight.
  Future<void> _showByHand() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await jumpToFirstError(context, const [Key('check-hand')]);
  }

  /// A check the checkup answers, shown under "From the checkup". Before a
  /// scan that is every check it can do; after one, what it really did, so a
  /// check it could not do moves down to "Check by hand" (owner, 2026-12-29:
  /// the checks done by themselves in one part, the rest in another).
  bool _byCheckup(ConditionItem item) => _checkup == null
      ? kConditionParts.containsKey(item.key)
      : _fromCheckup.contains(item.key);

  /// The checkup found this not working, and a person's answer says it does.
  /// Theirs stands, but the fault is said under it.
  bool _faultOverruled(String key) {
    final part = kConditionParts[key];
    return part != null &&
        _checkup?.of(part) == PartAnswer.broken &&
        _answers[key] != false;
  }

  /// Before going on past checks nobody did. True when it may.
  Future<bool> _checksDone() async {
    final left = _checksLeft();
    if (left.isEmpty) return true;
    final fine = await askChecksLeft(context, [
      for (final i in left) checklistLabel(context, i.key, i.label),
    ]);
    if (!mounted) return false;
    if (fine) {
      for (final i in left) {
        _answers[i.key] = true;
        _byHand.add(i.key);
      }
      _recompute();
    } else {
      _goTo(_kCondition);
      unawaited(_showByHand());
    }
    return fine;
  }

  final _repairs = <RepairCost>[];

  /// Money spent on the phone that is not a repair, each with what it was
  /// for (owner, 2026-12-15).
  final _otherCosts = <RepairCost>[];

  /// One per slot of [kPhotoSlots]; empty where none was taken.
  final _photos = List<String>.filled(kPhotoSlots.length, '');

  /// Photos of an edited record after its six slots (added from its page
  /// when every slot was taken): kept and saved again, never dropped (P1).
  final _extraPhotos = <String>[];

  /// The seller's ID card: front, back.
  /// The seller's ID card: front, back, and one more photo if they want it.
  final _idCards = List<String>.filled(3, '');

  String? _gradeOverride;

  // ── Does the phone work, and the laptop check ───────────────────────────

  /// intake_condition.dart, the same question as a repair. Empty until
  /// picked.
  String _cameIn = '';

  /// How the phone's screen is locked (owner, 2026-12-28), one of
  /// [kScreenLocks]; the code is in the 'lockValue' box.
  String _lockType = kScreenLockNone;

  /// "Not sure" under Model, RAM or Storage, for a phone that cannot be
  /// looked at.
  final _notSure = <String>{};

  /// An IMEI was there when the phone was called dead: its box stays.
  bool _imeiStays = false;

  bool get _untestable => isUntestable(_cameIn);

  /// A record from before the question existed is not asked it.
  bool get _asksCameIn =>
      widget.existing == null || widget.existing!.cameIn.isNotEmpty;

  /// Another phone from the same seller opens on the Phone step, so it is
  /// asked there.
  int get _cameInStep => widget.sameSellerAs == null ? _kSeller : _kPhone;

  /// Null when editing, and where there is no laptop check.
  CheckupWatch? _watch;
  LaptopStand _laptop = LaptopStand.none;

  /// Nothing was in the phone's boxes when the check began.
  bool _laptopFills = false;
  String _checkupId = '';

  /// What the laptop read, by box. Kept as it was read: a box is "Measured"
  /// for as long as it holds the same.
  Map<String, String> _laptopRead = const {};

  /// The locks it found, until a new check says they are gone.
  List<PhoneLock> _locks = const [];

  /// What may be said about locks when none was found.
  bool _locksClear = false;

  /// The lock sheet is still to be shown: it waits for the code sheet, or a
  /// camera, to close.
  bool _lockDue = false;

  /// The boxes it fills, which the form cannot be saved without.
  static const _laptopBoxes = {
    'brand',
    'model',
    'ram',
    'rom',
    'imei',
    'serial',
  };

  bool get _laptopToFill => _laptop == LaptopStand.waiting && _laptopFills;

  bool get _phoneEmpty => _laptopBoxes.every((f) => _c[f]!.text.trim().isEmpty);

  bool _measured(String key) => switch (_laptopRead[key]) {
    final v? => sameReading(key, _c[key]!.text, v),
    null => false,
  };

  void _askLaptop() {
    final shop = _shopId;
    if (_watch == null || shop == null) return;
    setState(() {
      _laptop = LaptopStand.waiting;
      _laptopFills = _phoneEmpty;
      _checkupId = '';
    });
    // Shown on the laptop, so a number never goes in it.
    final name = _c['sellerName']!.text.trim();
    unawaited(
      _watch!.start(
        _draftKey,
        shopId: shop,
        purpose: CheckupPurpose.buy,
        label: name.isEmpty || RegExp(r'\d{4}').hasMatch(name)
            ? 'Buy'
            : 'Buy - $name',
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
    if (mounted && answer == LaptopSheetAnswer.skip) _skipLaptop();
  }

  void _checkAgain() {
    _askLaptop();
    unawaited(_openLaptopSheet());
  }

  void _skipLaptop() {
    setState(() => _laptop = LaptopStand.skipped);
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
    final fill = planBuyFill(
      result,
      current: {for (final e in _c.entries) e.key: e.value.text},
      // read, not _brands: this runs outside a build.
      shopBrands: context
          .read<SettingsRepository>()
          .settings
          .list(OptionKind.brands)
          .values,
    );
    _locks = locksAfter(result, _locks);
    _locksClear = _locks.isEmpty && result.locksClear;
    _lockDue = _locks.isNotEmpty;
    _laptop = fill.read.isEmpty && _locks.isEmpty && !_locksClear
        ? LaptopStand.failed
        : LaptopStand.read;
    _laptopRead = fill.read;
    // Empty boxes only: what somebody typed is never replaced.
    for (final MapEntry(:key, :value) in fill.fields.entries) {
      _c[key]!.text = value;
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

  void _pickCameIn(String cameIn) {
    setState(() {
      _cameIn = cameIn;
      _imeiStays =
          _c['imei']!.text.trim().isNotEmpty ||
          _c['imei2']!.text.trim().isNotEmpty;
      if (!_untestable) _notSure.clear();
      if (_untestable) _laptop = LaptopStand.none;
    });
    _recompute();
    final watch = _watch;
    if (watch == null) return;
    if (_untestable) {
      watch.stop(_draftKey);
    } else if (_laptop == LaptopStand.none && _laptopRead.isEmpty) {
      _checkAgain();
    }
  }

  Future<void> _openLocked() async {
    _lockDue = false;
    FocusScope.of(context).unfocus();
    final answer = await showLockedSheet(
      context,
      locks: _locks,
      device: [
        _c['brand']!.text.trim(),
        _c['model']!.text.trim(),
      ].where((p) => p.isNotEmpty).join(' '),
      canCheck: _watch != null && _laptop != LaptopStand.waiting,
    );
    if (!mounted) return;
    switch (answer) {
      case LockedAnswer.again:
        _checkAgain();
      case LockedAnswer.dontBuy:
        await _dontBuy();
      case LockedAnswer.carryOn || null:
    }
  }

  /// Is nothing open over this form?
  bool get _inFront => ModalRoute.of(context)?.isCurrent ?? true;

  String? get _shopId => _maybe<AuthState>(context)?.shopId;

  /// "Send to repair after saving": the phone is saved in stock, then the
  /// same Send-to-repair step as on its page makes a real job in Repairs.
  bool _sendToBench = false;
  String? _signature;

  /// Somebody looked at the seller's government photo ID.
  bool _idVerified = false;

  /// How the seller was paid now (the rest, if any, is paid later).
  /// Nothing picked until tapped (owner, 2026-12-24).
  String? _payMethod;

  /// "Seller has no ID" was tapped (owner, 2026-12-24).
  bool _noId = false;

  /// The tick was tried without the ID card photos: they are asked for
  /// right under it.
  bool _askIdPhotos = false;

  /// The ID card photos came from this seller's earlier purchase (its
  /// date), so nobody photographs the same card again.
  DateTime? _idFromEarlier;

  /// The ID card photos came from the seller's customer record (no earlier
  /// purchase had them).
  bool _idFromCustomer = false;

  /// Front and back; the third photo is never needed.
  bool get _idPhotosComplete =>
      _idCards.take(2).every((p) => p.trim().isNotEmpty);

  /// "ID checked" cannot stay ticked once a photo it stands on is gone.
  void _untickIdWithoutPhotos() {
    if (!_idPhotosComplete) _idVerified = false;
  }

  /// More ID proofs, after the first (fix prompt 108, B5).
  final _extraIds = <ExtraId>[];

  /// The seller's photo, taken at the counter (B6); optional.
  String _sellerPhoto = '';

  /// When the seller agreed to the declaration; null until they do.
  DateTime? _agreedAt;
  String? _sellerCustomerId;

  /// The seller's ID card as the camera read it and they checked it, as the
  /// lines their customer record keeps ("Name: ...", "Aadhaar number: ...").
  /// Shown under the ID box to correct, and filed on their record when the
  /// purchase is saved. Gone with "Change", so the next seller does not
  /// inherit it.
  String _scannedIdText = '';

  /// The seller's ID ("Aadhaar 1234...") and card words as their customer
  /// record had them when they were picked, or came back from Edit. What
  /// differs at save was changed in this form, and goes on their record as
  /// typed, an emptied box too. Null: not loaded from their record here
  /// (an older purchase opened again, a draft), and then only a value
  /// typed is added to the record, as before.
  String? _idFromRecord;
  String? _detailsFromRecord;
  DateTime _purchasedAt = _today();
  ValidationResult _result = const ValidationResult({}, {});
  bool _submitted = false;

  /// "+ Add new customer" is open on the Seller step.

  /// What was typed when "+ Add … as a new customer" was tapped, so the new
  /// customer form opens with it already filled in.

  /// The one search box for the seller: name or phone.
  final _sellerQuery = TextEditingController();

  /// Which step is on screen.
  int _step = _kSeller;

  /// The seller box starts on letters, as in the sale and repair forms: the
  /// name is typed first. "123" in it switches to the number pad (owner,
  /// 2026-12-23).
  bool _sellerLetters = true;

  /// Steps someone has tried to leave with Next. Errors show only for these
  /// (and for everything once Save is pressed): a step that shouts in red
  /// before anyone has typed a word feels like being told off.
  final _tried = <int>{};

  /// Steps whose "more details" fold has been opened.
  final _open = <int>{};

  /// Which step each field lives on, so Next checks only that step and a
  /// failed Save can jump to where the problem is.
  static const Map<int, Set<String>> _stepFields = {
    _kSeller: {
      'cameIn',
      'sellerName',
      'sellerPhone',
      'sellerAltPhone',
      'sellerAddress',
      'sellerIdProof',
    },
    _kPhone: {
      'brand',
      'model',
      'ram',
      'rom',
      'imei',
      'imei2',
      'serial',
      'colour',
    },
    _kCondition: {'grade', 'notes', 'batteryHealth', 'lockValue'},
    _kPrice: {
      'purchasePrice',
      'paidNow',
      'payMethod',
      'askingPrice',
      'purchasedAt',
      'supplier',
      'otherCost',
      'repairs',
      'status',
    },
    _kPhotos: {'photos'},
    _kSign: {'sellerSignature', 'sellerIdVerified', 'sellerExtraIds'},
  };

  /// The optional ones, kept folded away until someone wants them.
  static const Set<String> _folded = {'colour', 'otherCost', 'repairs'};

  int _stepOf(String field) => field == 'cameIn'
      ? _cameInStep
      : _stepFields.entries
            .firstWhere(
              (e) => e.value.contains(field),
              orElse: () => const MapEntry(_kSign, <String>{}),
            )
            .key;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Shows [step], opening its fold if one of its folded fields is wrong.
  void _goTo(int step, {Iterable<String> problems = const []}) {
    if (step == _kPrice) _suggestAskingPrice();
    setState(() {
      _step = step;
      _visited.add(step);
      if (problems.any(_folded.contains)) _open.add(step);
    });
  }

  /// The selling price the form itself put in the box, so a price the
  /// person typed is never written over.
  String? _suggestedAsking;

  /// The worker emptied a selling price that was in the box (the form's
  /// suggestion or their own): Back to Money does not put one in again
  /// (bug review 2026-12-23, #31). Kept with the draft.
  bool _askingCleared = false;

  /// The selling price box has held a price since it was last emptied.
  bool _askingHad = false;

  /// The form is writing the box itself: not the worker emptying it.
  bool _fillingAsking = false;

  void _watchAsking() {
    if (_fillingAsking) return;
    final text = _c['askingPrice']!.text.trim();
    if (text.isNotEmpty) {
      _askingHad = true;
      _askingCleared = false;
    } else if (_askingHad) {
      _askingHad = false;
      _askingCleared = true;
    }
  }

  /// A new purchase reaching the Money step with no selling price: the
  /// average this brand and model sold for before (the price history line's
  /// figure), as a starting point. The box stays required.
  void _suggestAskingPrice() {
    if (widget.existing != null) return;
    // Staff do not set a price, so none is guessed for them either.
    if (!isShopAdmin(context, listen: false)) return;
    final box = _c['askingPrice']!;
    final fill = askingPriceToFill(
      current: box.text,
      lastSuggested: _suggestedAsking,
      clearedByHand: _askingCleared,
      suggestion: suggestedSellingPrice(
        context.read<SecondHandRepository>().devices,
        brand: _c['brand']!.text,
        model: _c['model']!.text,
      ),
    );
    if (fill == null) return;
    _fillingAsking = true;
    try {
      box.text = fill;
    } finally {
      _fillingAsking = false;
    }
    // A suggestion is in the box (emptying it later is the worker's doing);
    // emptied by the form (a stale one), nothing the worker did.
    _askingHad = fill.isNotEmpty;
    _suggestedAsking = fill.isEmpty ? null : fill;
  }

  /// Steps opened at least once: only these can show a tick (#36).
  final _visited = <int>{0};

  /// Next: only this step's own required fields are checked.
  void _next() {
    final problems = _check(_asDevice()).errors.keys
        .where((k) => _stepOf(k) == _step)
        // Boxes the laptop is still to fill are not what to ask for now.
        .where((k) => !_laptopToFill || !_laptopBoxes.contains(k))
        .toList();
    setState(() => _tried.add(_step));
    if (problems.isNotEmpty) {
      _goTo(_step, problems: problems);
      // To the first box on this step that needs something. A seller card
      // hiding the problem opens first, so Next is never silent.
      unawaited(() async {
        await _openSellerProblem(problems);
        if (!mounted) return;
        await jumpToFirstError(context, problems.expand(_errorKeys));
      }());
      return;
    }
    if (_step == _kCondition && _checksLeft().isNotEmpty) {
      unawaited(
        _checksDone().then((go) {
          if (go && mounted) _goTo(_kCondition + 1);
        }),
      );
      return;
    }
    _goTo(_step + 1);
  }

  late final String _draftKey = switch ((widget.existing, widget.fromRepair)) {
    (final e?, _) => draftKey('second_hand', id: e.id),
    (_, final job?) => draftKey('second_hand', id: 'repair-${job.id}'),
    _ => widget.draft ?? widget.newDraft ?? newPurchaseDraftKey(DateTime.now()),
  };

  /// Also when its draft is gone on with and the job is too old to be in
  /// the list.
  bool get _fromRepair =>
      widget.fromRepair != null || _draftKey.startsWith(kFromRepairDraftPrefix);

  /// There was a draft under this form's key: it is not thrown away just
  /// because nothing was changed this time.
  late bool _hadDraft = widget.draft != null;

  /// Nothing is written until the draft has been read: the form's own first
  /// values would be saved over it.
  late bool _draftLoaded =
      widget.existing != null ||
      widget.draft == null && widget.fromRepair == null;

  /// Saved or thrown away: nothing may write the draft again.
  bool _finished = false;

  /// The boxes an error belongs to, by their widget keys.
  static List<Key> _errorKeys(String rule) => switch (rule) {
    // Whichever seller box is showing: the search, or the typed pair.
    'sellerName' || 'sellerPhone' => [
      const Key('purchase-sellerSearch'),
      Key('purchase-$rule'),
      // Or the card, which then says what is wrong.
      const Key('seller-card'),
    ],
    'purchasedAt' => [const Key('purchase-date')],
    // The box, or the line that says how it was split.
    'paidNow' => [const Key('purchase-paidNow'), const Key('purchase-split')],
    'payMethod' => [const Key('purchase-pay-method')],
    // In a small form: the line that opens it says what is wrong.
    'sellerAltPhone' || 'sellerAddress' => [const Key('purchase-seller-more')],
    'photos' => [const Key('photo-front')],
    'sellerSignature' => [const Key('signature-pad')],
    'sellerIdVerified' => [const Key('idcard-front')],
    _ => [Key('purchase-$rule')],
  };

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    for (final field in _fields) {
      final box = TextEditingController();
      // Before _recompute, so the draft it writes knows the price was
      // emptied by hand.
      if (field == 'askingPrice') box.addListener(_watchAsking);
      _c[field] = box..addListener(_recompute);
    }
    if (e != null) {
      _c['brand']!.text = e.brand;
      _c['model']!.text = e.model;
      _c['ram']!.text = e.ram;
      _c['rom']!.text = e.rom;
      _c['colour']!.text = e.colour;
      _c['imei']!.text = e.imei;
      _c['imei2']!.text = e.imei2;
      _c['serial']!.text = e.serial;
      _c['batteryHealth']!.text = e.batteryHealth?.toString() ?? '';
      _c['purchasePrice']!.text = _money(e.purchasePrice);
      _c['askingPrice']!.text = _money(e.askingPrice);
      _c['supplier']!.text = e.supplier;
      _c['sellerName']!.text = e.sellerName;
      _c['sellerPhone']!.text = e.sellerPhone;
      _c['sellerAltPhone']!.text = e.sellerAltPhone;
      _c['sellerAddress']!.text = e.sellerAddress;
      _c['sellerIdProof']!.text = e.sellerIdProof;
      _c['notes']!.text = e.notes;
      _c[kWarrantyExpiry]!.text = e.gradeDetails[kWarrantyExpiry] ?? '';
      _c[kAccessories]!.text = e.gradeDetails[kAccessories] ?? '';
      _c[kConditionDescription]!.text =
          e.gradeDetails[kConditionDescription] ?? '';
      _answers.addAll(e.conditionAnswers);
      // A saved fault was a person's word; the untouched ones are only saved
      // as passed.
      _byHand.addAll([
        for (final a in e.conditionAnswers.entries)
          if (a.value == false) a.key,
      ]);
      _repairs.addAll(e.repairs);
      _otherCosts.addAll(e.otherCostLines);
      _fill(_photos, e.photos);
      _extraPhotos.addAll([
        for (final p in e.photos.skip(kPhotoSlots.length))
          if (p.isNotEmpty) p,
      ]);
      _fill(_idCards, e.idCardPhotos);
      _extraIds.addAll(e.extraIds);
      _sellerPhoto = e.sellerPhoto;
      _gradeOverride = e.gradeOverridden ? e.grade : null;
      _signature = e.sellerSignature;
      _idVerified = e.sellerIdVerified;
      _noId = e.sellerHadNoId;
      _agreedAt = e.agreementAcceptedAt;
      _sellerCustomerId = e.sellerCustomerId;
      _purchasedAt = e.purchasedAt ?? _today();
      _cameIn = e.cameIn;
      _lockType = e.lockType;
      _c['lockValue']!.text = e.lockValue;
      _notSure.addAll(e.notSure);
      _checkupId = e.checkupId;
      // It may turn on by now: its IMEI can be added.
      _imeiStays = true;
      if (widget.atPrice) {
        _step = _kPrice;
        _visited.addAll([for (var i = 0; i <= _kPrice; i++) i]);
      }
    } else {
      _applyRepair();
      _applyIncoming();
      _watch = checkupWatchOf(context)
        ?..addListener(_onLaptop)
        ..attend(_draftKey);
      // A kept draft is laid over what was handed in.
      if (!_draftLoaded) unawaited(_restoreDraft());
    }
    // What this form looks like before anyone types: a draft that matches it
    // was not "carried on from" anything.
    _fresh = _draftValues();
    _recompute();
  }

  /// What was handed to the form: a scanned phone, the seller of the phone
  /// just bought. A new purchase is its own draft, so yesterday's half-typed
  /// one can never land on it.
  void _applyIncoming() {
    {
      final prefill = widget.prefill;
      if (prefill != null && !prefill.isEmpty) {
        if (prefill.imei.isNotEmpty) _c['imei']!.text = prefill.imei;
        if (prefill.brand.isNotEmpty) _c['brand']!.text = prefill.brand;
        if (prefill.model.isNotEmpty) _c['model']!.text = prefill.model;
      }
      final seller = widget.sameSellerAs;
      if (seller != null) {
        _c['sellerName']!.text = seller.sellerName;
        _c['sellerPhone']!.text = seller.sellerPhone;
        _c['sellerAltPhone']!.text = seller.sellerAltPhone;
        _c['sellerAddress']!.text = seller.sellerAddress;
        _c['sellerIdProof']!.text = seller.sellerIdProof;
        _c['supplier']!.text = seller.supplier;
        _fill(_idCards, seller.idCardPhotos);
        _extraIds.addAll(seller.extraIds);
        _sellerPhoto = seller.sellerPhoto;
        _sellerCustomerId = seller.sellerCustomerId;
        // What belongs to the visit comes only on the same visit. A later
        // one is bought today, and the seller signs and is checked again.
        if (sameSellerVisit(
          seller,
          justBought: widget.sameVisit,
          now: DateTime.now(),
        )) {
          _signature = seller.sellerSignature;
          _idVerified = seller.sellerIdVerified;
          _agreedAt = seller.agreementAcceptedAt;
          _purchasedAt = seller.purchasedAt ?? _purchasedAt;
        }
        // The seller is done: straight to the phone.
        _step = _kPhone;
      }
    }
  }

  /// A repair customer's phone, being bought (the owner, 2026-12-13): the
  /// phone and the customer, as the seller, come from the job. A customer on
  /// the books comes as if picked: other number, ID, and the ID photos of an
  /// earlier sale. Prefilled only; everything stays editable, the seller
  /// still signs, and the money is the purchase's own.
  void _applyRepair() {
    final job = widget.fromRepair;
    if (job == null) return;
    _c['brand']!.text = job.brand;
    _c['model']!.text = job.model;
    _c['imei']!.text = normalizeImei(job.imei);
    final id = job.customerId;
    final customer = id == null || id.isEmpty
        ? null
        : _maybe<CustomerRepository>(context)?.byId(id);
    String either(String? a, String b) =>
        (a ?? '').trim().isNotEmpty ? a!.trim() : b.trim();
    _c['sellerName']!.text = either(customer?.name, job.customerName);
    _c['sellerPhone']!.text = either(customer?.phone, job.customerPhone);
    _c['sellerAddress']!.text = either(customer?.address, job.customerAddress);
    _c['notes']!.text = widget.repairNote;
    // The repair already asked how it is locked: the same answer, when it
    // is one of the four this form asks about.
    if (kScreenLocks.contains(job.lockType) &&
        job.lockType != kScreenLockNone) {
      _lockType = job.lockType;
      _c['lockValue']!.text = job.lockValue;
    }
    if (customer == null) return;
    _sellerCustomerId = customer.id;
    _c['sellerAltPhone']!.text = customer.altPhone;
    if (customer.idType.isNotEmpty || customer.idNumber.isNotEmpty) {
      _c['sellerIdProof']!.text = [
        customer.idType,
        customer.idNumber,
      ].where((p) => p.isNotEmpty).join(' ');
    }
    if (customer.idDetails.isNotEmpty) _scannedIdText = customer.idDetails;
    _idFromRecord = joinIdProof(customer.idType, customer.idNumber);
    _detailsFromRecord = customer.idDetails;
    _fillIdFromEarlier(customer);
  }

  late Map<String, Object?> _fresh;

  /// What the scan at the top of the form found (see ImeiScanCard).
  final _imeiScan = ImeiScanStatus();

  @override
  void dispose() {
    _watch
      ?..removeListener(_onLaptop)
      ..leave(_draftKey);
    _imeiScan.dispose();
    _sellerQuery.dispose();
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  static String _money(num v) => v == 0 ? '' : v.toString();

  static void _fill(List<String> slots, Iterable<Object?> from) {
    var i = 0;
    for (final v in from) {
      if (i >= slots.length) break;
      slots[i++] = v == null ? '' : '$v';
    }
  }

  /// An unfinished purchase was picked up again: said at the top, with a
  /// way to start fresh (FM #20).
  bool _resumed = false;

  Future<void> _restoreDraft() async {
    try {
      await _readDraft();
    } finally {
      _draftLoaded = true;
    }
    if (!mounted) return;
    // What came back is where this sitting starts.
    rememberStart();
    _saveDraft();
    _pickUpLaptop();
  }

  Future<void> _readDraft() async {
    final draft = await context.read<DraftStore>().read(_draftKey);
    if (draft == null || draft.isEmpty || !mounted) return;
    _hadDraft = true;
    // Something the person did — not today's date, an empty photo list or
    // an unanswered checklist, which every new form saves on opening.
    final anything = draft.values.entries.any(
      (e) =>
          e.key != 'purchasedAt' &&
          // Only in drafts from before 2026-12-29.
          e.key != 'paidChoice' &&
          '${e.value}' != '${_fresh[e.key]}',
    );
    setState(() {
      // Opened from the Drafts page, it was asked for.
      _resumed = anything && widget.draft == null;
      for (final entry in draft.values.entries) {
        if (_c.containsKey(entry.key)) {
          _c[entry.key]!.text = (entry.value ?? '').toString();
        }
      }
      final answers = draft.values['conditionAnswers'];
      if (answers is Map) {
        answers.forEach((k, v) => _answers['$k'] = v as bool?);
      }
      _checkup = PhoneCheckup.parse('${draft.values['checkup'] ?? ''}');
      if (draft.values['checkupChecks'] case final Iterable<Object?> keys) {
        _fromCheckup.addAll(keys.map((k) => '$k'));
      }
      _byHand.addAll(switch (draft.values['handChecks']) {
        final Iterable<Object?> keys => keys.map((k) => '$k'),
        // A draft from before the scan: every answer in it was tapped.
        _ => widget.existing == null ? _answers.keys : const <String>[],
      });
      _sendToBench = draft.values['sendToBench'] == true;
      final costs = draft.values['otherCosts'];
      _otherCosts
        ..clear()
        ..addAll([
          if (costs is Iterable)
            for (final c in costs)
              if (c is Map) RepairCost.fromMap(Map<String, Object?>.from(c)),
        ]);
      // A draft from when there was one box with no name.
      final single = asAmount(draft.values['otherCost']);
      if (_otherCosts.isEmpty && single > 0) {
        _otherCosts.add(RepairCost(description: '', amount: single));
      }
      final repairs = draft.values['repairs'];
      if (repairs is Iterable) {
        _repairs
          ..clear()
          ..addAll([
            for (final c in repairs)
              if (c is Map) RepairCost.fromMap(Map<String, Object?>.from(c)),
          ]);
      }
      final grade = '${draft.values['gradeOverride'] ?? ''}';
      _gradeOverride = grade.isEmpty ? null : grade;
      final method = draft.values['payMethod'];
      if (method is String && method.isNotEmpty) _payMethod = method;
      // A draft from when "Paid now?" was all or part (before 2026-12-29):
      // all of it is the price, typed in the box for them.
      if (draft.values['paidChoice'] == 'all' &&
          _c['paidNow']!.text.trim().isEmpty) {
        _c['paidNow']!.text = _c['purchasePrice']!.text;
      }
      _noId = draft.values['sellerHadNoId'] == true;
      _askingCleared = draft.values['askingCleared'] == true;
      _cameIn = '${draft.values['cameIn'] ?? ''}';
      _lockType = screenLockOf(draft.values['lockType']);
      final unsure = draft.values['notSure'];
      if (unsure is Iterable) {
        _notSure
          ..clear()
          ..addAll(unsure.map((f) => '$f'));
      }
      _imeiStays = '${draft.values['imei'] ?? ''}'.trim().isNotEmpty;
      _laptop =
          LaptopStand.values.asNameMap()['${draft.values['laptop']}'] ??
          LaptopStand.none;
      _laptopFills = draft.values['laptopFills'] == true;
      _checkupId = '${draft.values['checkupId'] ?? ''}';
      if (draft.values['laptopRead'] case final Map<Object?, Object?> read) {
        _laptopRead = {for (final e in read.entries) '${e.key}': '${e.value}'};
      }
      if (draft.values['locks'] case final Iterable<Object?> locks) {
        _locks = [for (final l in locks) ?PhoneLock.tryParse(l)];
      }
      _locksClear = draft.values['locksClear'] == true;
      if (draft.values['step'] case final num step) {
        _step = step.toInt().clamp(_kSeller, _kSign);
        _visited.addAll([for (var i = 0; i <= _step; i++) i]);
      }
      final photos = draft.values['photos'];
      if (photos is Iterable) _fill(_photos, photos);
      final cards = draft.values['idCardPhotos'];
      if (cards is Iterable) _fill(_idCards, cards);
      final extra = draft.values['extraIds'];
      if (extra is Iterable) {
        _extraIds
          ..clear()
          ..addAll([
            for (final e in extra)
              if (e is Map) ExtraId.fromMap(Map<String, Object?>.from(e)),
          ]);
      }
      final face = draft.values['sellerPhoto'];
      if (face is String) _sellerPhoto = face;
      // The draft says who the seller is, an emptied one too: after
      // "Change" on a phone bought from a repair, the repair's customer
      // (put in again by _applyRepair) must not come back linked to the
      // name typed in their place (bug review 2026-12-23, #33).
      final customer = draft.values['sellerCustomerId'];
      if (customer is String) {
        final kept = customer.isEmpty ? null : customer;
        if (kept != _sellerCustomerId) {
          // What came with the customer put in before the draft was read.
          _idFromRecord = null;
          _detailsFromRecord = null;
          _idFromEarlier = null;
          _idFromCustomer = false;
        }
        _sellerCustomerId = kept;
      }
      final date = DateTime.tryParse('${draft.values['purchasedAt'] ?? ''}');
      if (date != null) _purchasedAt = date;
      // An emptied signature stays empty: "Change" took the last seller's.
      final signature = draft.values['sellerSignature'];
      if (signature is String) {
        _signature = signature.isEmpty ? null : signature;
      }
      _idVerified = draft.values['sellerIdVerified'] == true;
      _scannedIdText = '${draft.values['scannedIdText'] ?? ''}';
      _agreedAt = DateTime.tryParse(
        '${draft.values['agreementAcceptedAt'] ?? ''}',
      );
    });
    _recompute();
  }

  void _saveDraft() {
    // An edit keeps no draft: nothing ever reads one back, and it was
    // written on every key press (bug review 2026-12-23, #37).
    if (!_draftLoaded || _finished || widget.existing != null) return;
    final store = context.read<DraftStore>();
    final values = _draftValues();
    // A form only looked at leaves nothing behind, scanned or not.
    if (widget.existing == null &&
        !_hadDraft &&
        !(changedSinceOpen && hasPurchaseWork(values))) {
      store.clear(_draftKey);
      return;
    }
    store.write(_draftKey, values);
  }

  Map<String, Object?> _draftValues() => {
    for (final entry in _c.entries) entry.key: entry.value.text,
    'conditionAnswers': _answers,
    'checkup': _checkup?.code ?? '',
    'checkupChecks': _fromCheckup.toList(),
    'handChecks': _byHand.toList(),
    'sendToBench': _sendToBench,
    'otherCosts': [for (final c in _otherCosts) c.toMap()],
    'photos': _photos,
    'idCardPhotos': _idCards,
    'extraIds': [for (final e in _extraIds) e.toMap()],
    'sellerPhoto': _sellerPhoto,
    'sellerCustomerId': _sellerCustomerId ?? '',
    'purchasedAt': _purchasedAt.toIso8601String(),
    'sellerSignature': _signature ?? '',
    'sellerIdVerified': _idVerified,
    'agreementAcceptedAt': _agreedAt?.toIso8601String() ?? '',
    'scannedIdText': _scannedIdText,
    'repairs': [for (final c in _repairs) c.toMap()],
    'gradeOverride': _gradeOverride ?? '',
    'payMethod': _payMethod ?? '',
    'sellerHadNoId': _noId,
    'askingCleared': _askingCleared,
    'cameIn': _cameIn,
    'lockType': _lockType,
    'notSure': _notSure.toList(),
    'laptop': _laptop.name,
    'laptopFills': _laptopFills,
    'laptopRead': _laptopRead,
    'checkupId': _checkupId,
    'locks': [for (final l in _locks) l.toMap()],
    'locksClear': _locksClear,
    'sameSellerAs': widget.sameSellerAs?.id ?? '',
    'shopId': _shopId ?? '',
    'step': _step,
  };

  /// The form as the record it would be saved as. Built on every keystroke, so
  /// the grade, the profit and the validation all read the same thing the save
  /// will write — nothing is computed twice in two places.
  SecondHandDevice _asDevice() {
    final lists = context.read<SettingsRepository>().settings;
    // "apple" typed is saved as the shop's "Apple": one spelling per phone, so
    // search and the lists never split one brand into two.
    String spelled(OptionSet list, String key) {
      final typed = _c[key]!.text.trim();
      return list.canonical(typed) ?? typed;
    }

    final brand = spelled(lists.list(OptionKind.brands), 'brand');
    final checklist = checklistFor(brand);
    final grade = gradeForSave(
      override: _gradeOverride,
      answers: _answers,
      checklist: checklist,
    );
    return SecondHandDevice(
      id: widget.existing?.id ?? 'new',
      brand: brand,
      model: spelled(lists.modelsFor(brand), 'model'),
      // Only an old record still carries the one-box variant.
      variant:
          widget.existing?.ram.isEmpty == true &&
              widget.existing?.rom.isEmpty == true &&
              _c['ram']!.text.trim().isEmpty &&
              _c['rom']!.text.trim().isEmpty
          ? widget.existing!.variant
          : '',
      ram: spelled(lists.list(OptionKind.ram), 'ram'),
      rom: spelled(lists.list(OptionKind.rom), 'rom'),
      colour: spelled(lists.list(OptionKind.colours), 'colour'),
      imei: normalizeImei(_c['imei']!.text),
      imei2: normalizeImei(_c['imei2']!.text),
      serial: _c['serial']!.text.trim(),
      cameIn: _cameIn,
      notSure: [
        if (_untestable)
          for (final f in _notSure)
            if (_c[f]!.text.trim().isEmpty) f,
      ],
      // Only a check this purchase took something from.
      checkupId: _laptopRead.isNotEmpty
          ? _checkupId
          : widget.existing?.checkupId ?? '',
      batteryHealth: batteryPercent(_c['batteryHealth']!.text),
      lockType: _lockType,
      lockValue: _lockType == kScreenLockNone
          ? ''
          : _c['lockValue']!.text.trim(),
      status: statusForSave(
        current: widget.existing?.status,
        // A phone already on the bench stays there; a new one is in stock
        // until its repair job is made (after the save).
        stillBeingRepaired: widget.existing?.isBeingRepaired ?? false,
      ),
      grade: grade,
      gradeOverridden: _gradeOverride != null,
      conditionAnswers: answersForSave(_answers, checklist: checklist),
      gradeDetails: {
        for (final key in _detailKeysFor(grade))
          if (_c[key]!.text.trim().isNotEmpty) key: _c[key]!.text.trim(),
      },
      repairs: List.of(_repairs),
      purchasePrice: asAmount(_c['purchasePrice']!.text),
      otherCost: repairTotalOf(_otherCosts),
      otherCosts: List.of(_otherCosts),
      askingPrice: asAmount(_c['askingPrice']!.text),
      soldPrice: widget.existing?.soldPrice,
      // What a sale wrote on it stays as it was (P3).
      soldMethod: widget.existing?.soldMethod ?? '',
      saleId: widget.existing?.saleId ?? '',
      buyerName: widget.existing?.buyerName ?? '',
      buyerPhone: widget.existing?.buyerPhone ?? '',
      buyerCustomerId: widget.existing?.buyerCustomerId ?? '',
      // The locks the laptop found (P7). An edit, which has no laptop
      // check, keeps what the purchase found.
      locks: widget.existing != null && _laptopRead.isEmpty
          ? widget.existing!.locks
          : savedLocks(_locks),
      photos: [..._photos, ..._extraPhotos],
      // The third place only when it has a photo.
      idCardPhotos: _idCards.sublist(0, _idCards[2].isEmpty ? 2 : 3),
      extraIds: List.of(_extraIds),
      sellerPhoto: _sellerPhoto,
      supplier: spelled(lists.list(OptionKind.suppliers), 'supplier'),
      sellerCustomerId: _sellerCustomerId,
      sellerName: _c['sellerName']!.text.trim(),
      sellerPhone: _c['sellerPhone']!.text.trim(),
      sellerAltPhone: _c['sellerAltPhone']!.text.trim(),
      sellerAddress: _c['sellerAddress']!.text.trim(),
      sellerIdProof: _c['sellerIdProof']!.text.trim(),
      sellerSignature: _signature,
      sellerIdVerified: _idVerified,
      sellerHadNoId: _noId,
      agreementAcceptedAt: _agreedAt,
      labelNumber: widget.existing?.labelNumber,
      notes: _c['notes']!.text.trim(),
      purchasedAt: _purchasedAt,
      soldAt: widget.existing?.soldAt,
      createdAt: widget.existing?.createdAt,
      // A new purchase: what was handed over now. Empty "Paid now" is paid
      // in full. An edit keeps the payments as they are.
      sellerPayments:
          widget.existing?.sellerPayments ??
          (widget.existing != null ? null : _paymentsNow),
      batchId:
          widget.existing?.batchId ??
          switch (widget.sameSellerAs) {
            final b? => b.inBatch ? b.batchId : b.id,
            null => '',
          },
    );
  }

  /// Paid to the seller now: what was typed. An empty box is nothing typed,
  /// never "paid in full". Split: the cash and the UPI together.
  num get _paidNow => _split
      ? asAmount(_c['splitCash']!.text) + asAmount(_c['splitUpi']!.text)
      : asAmount(_c['paidNow']!.text);

  /// Paid now partly in cash and partly by UPI.
  bool get _split => _payMethod == kSplitWay;

  /// Split: how much in cash and how much by UPI, in a small form over this
  /// one. Split is picked only when it is filled (owner, 2026-12-29).
  Future<void> _editSplit() async {
    final typed = await showInputSheet<({String cash, String upi})>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _SplitSheet(
        price: asAmount(_c['purchasePrice']!.text),
        cash: _c['splitCash']!.text,
        upi: _c['splitUpi']!.text,
      ),
    );
    if (typed == null || !mounted) return;
    setState(() {
      _payMethod = kSplitWay;
      _c['splitCash']!.text = typed.cash;
      _c['splitUpi']!.text = typed.upi;
    });
    _recompute();
  }

  /// Each way the seller was paid now, as its own payment.
  List<SellerPayment> get _paymentsNow => [
    if (_split)
      for (final (method, field) in const [
        ('Cash', 'splitCash'),
        ('UPI', 'splitUpi'),
      ])
        if (asAmount(_c[field]!.text) > 0)
          SellerPayment(
            amount: asAmount(_c[field]!.text),
            method: method,
            at: _purchasedAt,
          ),
    if (!_split && _paidNow > 0 && _payMethod != null)
      SellerPayment(amount: _paidNow, method: _payMethod!, at: _purchasedAt),
  ];

  /// What a grade asks to be said about it — the warranty and accessories of
  /// an A, the wear or damage of anything less.
  static List<String> _detailKeysFor(String grade) => grade == kGradeA
      ? const [kWarrantyExpiry, kAccessories]
      : const [kConditionDescription];

  void _recompute() {
    final device = _asDevice();
    setState(() => _result = _check(device));
    _saveDraft();
  }

  /// The purchase rules, plus the one only the shop's stock can answer:
  /// the same IMEI on a phone still in stock is a double entry (or worse).
  ValidationResult _check(SecondHandDevice device) {
    final rules = validatePurchase(device);
    final raw = _asksCameIn && !kIntakeConditions.contains(_cameIn)
        ? ValidationResult({
            ...rules.errors,
            'cameIn': 'Say whether the phone works',
          }, rules.warnings)
        : rules;
    // What was typed, not what was kept: 150 used to become "nothing" before
    // the check and go through.
    final typedBattery = _c['batteryHealth']!.text.trim();
    final battery = int.tryParse(typedBattery);
    final checked =
        typedBattery.isNotEmpty &&
            (battery == null || battery < 1 || battery > 100)
        ? ValidationResult({
            ...raw.errors,
            'batteryHealth': 'Battery health is 1 to 100%',
          }, raw.warnings)
        : raw;
    // Never more handed over than the phone costs. Split: say how much
    // went each way.
    final paidCheck = widget.existing == null && _paidNow > device.purchasePrice
        ? ValidationResult({
            ...checked.errors,
            'paidNow': 'Paid now cannot be more than the price',
          }, checked.warnings)
        : widget.existing == null && _split && _paidNow <= 0
        ? ValidationResult({
            ...checked.errors,
            'paidNow': 'Say how much was paid each way',
          }, checked.warnings)
        // Nothing is assumed about the money (owner, 2026-12-24): how the
        // seller was paid is tapped, and how much is typed or tapped.
        : widget.existing == null && !_split && _paidNow <= 0
        ? ValidationResult({
            ...checked.errors,
            'paidNow': _kPaidPartNeeded,
          }, checked.warnings)
        : checked;
    final methodCheck = widget.existing == null && _payMethod == null
        ? ValidationResult({
            ...paidCheck.errors,
            'payMethod': _kPayMethodNeeded,
          }, paidCheck.warnings)
        : paidCheck;
    // An edit: the price cannot go below what the seller was already handed
    // (their payments stay as they are), or the shop would be owed money by
    // the seller with nothing to say so (bug review 2026-12-23, #34). A
    // record from before payments were kept was paid its price, whatever
    // the price becomes, so it is never caught by this.
    final priceCheck = widget.existing != null && priceBelowPaid(device)
        ? ValidationResult({
            ...methodCheck.errors,
            'purchasePrice': _kPriceBelowPaid,
          }, methodCheck.warnings)
        : methodCheck;
    // A new purchase is a declaration the seller signs; an old record from
    // before signing was asked for can still be corrected.
    final base = widget.existing == null && (_signature ?? '').isEmpty
        ? ValidationResult({
            ...priceCheck.errors,
            'sellerSignature':
                'The seller has to sign before the phone is bought',
          }, priceCheck.warnings)
        : priceCheck;
    // Bought from a repair customer (Buy this phone; owner, 2026-12-13):
    // their ID is needed before the phone is bought, its number or photos
    // of both sides. Other purchases keep it optional at save, as before.
    // Every new purchase now (owner, 2026-12-24): the ID, or "Seller has
    // no ID" tapped, so it is never skipped by accident. From a repair the
    // ID itself is still needed.
    final idNeeded =
        widget.existing == null && _fromRepair && !device.hasIdProof
        ? ValidationResult({
            ...base.errors,
            'sellerIdProof':
                'Add the seller\'s ID: its number, or photos of both sides',
          }, base.warnings)
        : widget.existing == null && !device.hasIdProof && !_noId
        ? ValidationResult({
            ...base.errors,
            'sellerIdProof': _kIdOrNoId,
          }, base.warnings)
        : base;
    final withId = _idVerified && !_idPhotosComplete
        ? _withIdError(idNeeded)
        : _extraIds.any((e) => !e.complete)
        // An extra ID is its type and its photo; half of one proves
        // nothing (B5).
        ? ValidationResult({
            ...idNeeded.errors,
            'sellerExtraIds':
                'Each extra ID needs its type and a photo, or remove it',
          }, idNeeded.warnings)
        : idNeeded;
    final all = _withImeiClash(device, withId);
    // "Set the price": what the phone already failed before today's checks
    // does not stop its price being set (bug review 2026-12-23, #32).
    final stored = widget.existing;
    if (!widget.atPrice || stored == null) return all;
    return withoutOldProblems(
      all,
      stored: stored,
      edited: device,
      storedProblems: _storedProblems,
    );
  }

  /// What the phone being priced fails today as it is stored: the same
  /// checks as [_check], on the stored record.
  late final Set<String> _storedProblems = () {
    final stored = widget.existing!;
    final battery = stored.batteryHealth;
    return {
      ..._withImeiClash(stored, validatePurchase(stored)).errors.keys,
      if (_asksCameIn && !kIntakeConditions.contains(stored.cameIn)) 'cameIn',
      if (battery != null && (battery < 1 || battery > 100)) 'batteryHealth',
      if (priceBelowPaid(stored)) 'purchasePrice',
      if (stored.sellerIdVerified && !stored.hasIdCardPhotos)
        'sellerIdVerified',
      if (stored.extraIds.any((e) => !e.complete)) 'sellerExtraIds',
    };
  }();

  ValidationResult _withImeiClash(
    SecondHandDevice device,
    ValidationResult base,
  ) {
    // A sold phone may come back (a new record, new label); a number still
    // on a phone in the shop is refused. Both IMEIs count (fix prompt 108,
    // B7; domain/inventory/imei_reuse.dart).
    if (device.imei.isEmpty && device.imei2.isEmpty) return base;
    final box = imeiStillInShop(
      device,
      context.read<SecondHandRepository>().devices,
    );
    if (box == null || base.errors.containsKey(box)) return base;
    return ValidationResult({
      ...base.errors,
      box: 'This IMEI is already on a phone in stock',
    }, base.warnings);
  }

  /// The price lowered below what was paid on an edit; said with the amount
  /// in the shop's language by [_ruleSaid].
  static const _kPriceBelowPaid =
      'The price cannot be less than what was already paid to the seller';

  /// "Was the extra ₹X paid to the seller?" The method it was paid by, ''
  /// for still owed, null when closed.
  Future<String?> _askExtraPaid(num extra) {
    String? choice;
    String? method;
    String? error;
    return showInputSheet<String>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) {
          final l10n = sheet.l10n;
          return InputSheet(
            title: Text(l10n.buyExtraPaidTitle(rupees(extra))),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChoiceRow<String>(
                  key: const Key('extra-paid-choice'),
                  values: const ['paid', 'owed'],
                  selected: choice,
                  labelOf: (c) => c == 'paid'
                      ? l10n.buyExtraPaidYes
                      : l10n.buyExtraStillOwed,
                  keyOf: (c) => Key('extra-$c'),
                  onPicked: (c) => set(() {
                    choice = c;
                    error = null;
                  }),
                ),
                if (choice == 'paid') ...[
                  const SizedBox(height: 10),
                  ChoiceRow<String>(
                    key: const Key('extra-method'),
                    values: const ['Cash', 'UPI', 'Card'],
                    selected: method,
                    labelOf: (m) => shopValue(sheet, m),
                    keyOf: (m) => Key('extra-method-$m'),
                    onPicked: (m) => set(() {
                      method = m;
                      error = null;
                    }),
                  ),
                ],
                PickError(error),
              ],
            ),
            actions: [
              FilledButton(
                key: const Key('extra-save'),
                onPressed: () {
                  if (choice == null) {
                    set(() => error = l10n.pickPaidNow);
                    return;
                  }
                  if (choice == 'paid' && method == null) {
                    set(() => error = l10n.pickHowPaid);
                    return;
                  }
                  Navigator.of(sheet).pop(choice == 'paid' ? method : '');
                },
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Said in the shop's language through rule_messages.dart.
  static const _kPaidPartNeeded = 'Type how much was paid now';
  static const _kPayMethodNeeded = 'Pick how the seller was paid';
  static const _kIdOrNoId = 'Add the seller\'s ID, or tap Seller has no ID';

  /// A rule's message as the worker reads it.
  String _ruleSaid(BuildContext context, String rule) =>
      rule == _kPriceBelowPaid
      ? context.l10n.buyPriceBelowPaid(rupees(_asDevice().paidToSeller))
      : ruleText(context, rule);

  ValidationResult _withIdError(ValidationResult base) => ValidationResult({
    ...base.errors,
    'sellerIdVerified': 'Add both sides of the ID card',
  }, base.warnings);

  Future<void> _save({required bool printLabel, bool another = false}) async {
    var device = _asDevice();
    final result = _check(device);
    setState(() {
      _submitted = true;
      _result = result;
    });
    // Boxes the laptop is still to fill are not what to ask for first.
    final asked = [
      for (final e in result.errors.entries)
        if (!_laptopToFill || !_laptopBoxes.contains(e.key)) e,
    ];
    if (!result.isValid && asked.isEmpty) {
      // Only what the laptop is about to bring is missing.
      setState(() => _submitted = false);
      final answer = await askStillChecking(
        context,
        body: context.l10n.buyStillB,
      );
      if (!mounted) return;
      switch (answer) {
        case StillChecking.keep:
          await _keepAsDraft();
        case StillChecking.type:
          _skipLaptop();
          _goTo(_kPhone);
        case StillChecking.wait || null:
      }
      return;
    }
    if (!result.isValid) {
      // Back to the earliest step with something wrong, and say what.
      final step = asked
          .map((e) => _stepOf(e.key))
          .reduce((a, b) => a < b ? a : b);
      final here = asked.where((e) => _stepOf(e.key) == step);
      _goTo(step, problems: here.map((e) => e.key));
      final messenger = ScaffoldMessenger.of(context);
      final said = _ruleSaid(context, here.first.value);
      // A seller card hiding the problem opens, as at Next.
      await _openSellerProblem(here.map((e) => e.key));
      if (!mounted) return;
      final jumped = await jumpToFirstError(
        context,
        here.map((e) => e.key).expand(_errorKeys),
      );
      if (!jumped) messenger.showSnackBar(SnackBar(content: Text(said)));
      return;
    }

    // A step can be jumped over from the bar at the top: asked here too, so
    // a check nobody did is never saved as passed.
    if (_checksLeft().isNotEmpty) {
      if (!await _checksDone() || !mounted) return;
      device = _asDevice();
    }

    // The price went up on an edit: was the extra handed over, or is it
    // owed? Asked, never assumed (owner, 2026-12-24).
    final before = widget.existing;
    if (before != null) {
      final extra = extraOwedAfterEdit(before, device);
      if (extra > 0) {
        final paid = await _askExtraPaid(extra);
        if (paid == null || !mounted) return;
        if (paid.isNotEmpty) {
          device = device.copyWith(
            sellerPayments: [
              ...?before.sellerPayments,
              SellerPayment(amount: extra, method: paid, at: DateTime.now()),
            ],
          );
        }
      }
    }
    if (!mounted) return;

    final repo = context.read<SecondHandRepository>();
    final drafts = context.read<DraftStore>();
    final settings = context.read<SettingsRepository>();
    final book = _maybe<CustomerRepository>(context);
    final labels = _maybe<LabelRepository>(context);
    final printer = _maybe<PrintServer>(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.maybeOf(context);
    final l10n = context.l10n;

    // Saved first, always: a label printed for unsaved state is a sticker for
    // a record that does not exist.
    // "Saving…" while it goes; a failure is said, and the form stays open
    // with everything still in it.
    final newId = 'sh-${DateTime.now().millisecondsSinceEpoch}';
    // The first phone of a batch names it.
    if (another && device.id == 'new' && !device.inBatch) {
      device = device.copyWith(batchId: newId);
    }
    final earlier = widget.sameSellerAs;
    final stored = await guardSave(context, () async {
      // The phone this one was added to joins the batch too, if it was alone.
      if (earlier != null && !earlier.inBatch) {
        await repo.save(earlier.copyWith(batchId: earlier.id), opened: earlier);
      }
      return repo.save(
        device.id == 'new'
            ? SecondHandDevice.fromMap(newId, {
                ...device.toMap(),
                'createdAt': DateTime.now().toIso8601String(),
              })
            : device,
        opened: widget.existing,
      );
    });
    if (stored == null) return;
    _finished = true;
    _watch?.stop(_draftKey);
    await drafts.clear(_draftKey);

    // The seller joins the book, or their address is kept on their record, so
    // the next form that finds them already has it. After the save; nothing
    // waits on it.
    final sellerId = splitIdProof(device.sellerIdProof, kIdTypes);
    // Changed here, on a seller picked from the customers: their record
    // takes it as typed (an emptied box clears it). Otherwise a value typed
    // is added and nothing is cleared.
    final picked = (device.sellerCustomerId ?? '').isNotEmpty;
    final idFromRecord = _idFromRecord;
    final detailsFromRecord = _detailsFromRecord;
    final idChanged =
        picked &&
        idFromRecord != null &&
        device.sellerIdProof.trim() != idFromRecord.trim();
    final detailsChanged =
        picked &&
        detailsFromRecord != null &&
        _scannedIdText.trim() != detailsFromRecord.trim();
    if (book != null) {
      unawaited(() async {
        final filed = await fileCustomer(
          book,
          name: device.sellerName,
          phone: device.sellerPhone,
          altPhone: device.sellerAltPhone,
          address: device.sellerAddress,
          // Their ID goes on their record too: the number as typed or
          // scanned, and the card's details when it was scanned.
          idType: sellerId.type,
          idNumber: sellerId.number,
          idDetails: _scannedIdText,
          replaceId: idChanged,
          replaceIdDetails: detailsChanged,
        );
        // A seller typed rather than picked: the phone is linked to the
        // customer record they were filed as (or already had), so the phone
        // shows on their page and the phone's page opens theirs (P4).
        if ((stored.sellerCustomerId ?? '').isNotEmpty) return;
        final id = (filed ?? book.byPhone(stored.sellerPhone))?.id;
        if (id == null || id.isEmpty) return;
        try {
          await repo.linkSeller(stored.id, id);
        } catch (_) {
          // The purchase is saved; a missing link is not a lost phone.
        }
      }());
    }

    // Filed AFTER the save, and nothing waits on it: a brand joining a
    // dropdown must never be able to fail the purchase that was just made.
    final filing = settings.learn(
      purchaseValues(
        brand: device.brand,
        model: device.model,
        ram: device.ram,
        rom: device.rom,
        colour: device.colour,
        supplier: device.supplier,
      ),
    );

    if (!mounted) return;
    var said = l10n.savedNamed(stored.title);
    // Which design and how many copies, asked once the phone is saved.
    // Closing that sheet keeps the phone saved and prints nothing; the
    // sticker can be printed from the phone's page.
    LabelPrintChoice? choice;
    // A sticker that did not print is said until it is closed (record_label).
    var labelFailed = false;
    if (printLabel && labels != null) {
      choice = await pickLabelPrint(context, StickerUse.secondHand);
      if (!mounted) return;
      if (choice == null) said = '$said · ${l10n.stkNotPrinted}';
    }
    if (printLabel && labels != null && choice != null) {
      final lang = Localizations.localeOf(context).languageCode;
      final picked = choice;
      // "Printing…" over the form while the number is minted and sent.
      said = await whileBusy(
        context,
        () async {
          // Through the registry, which is the only thing that mints a
          // number. Never silent: a number that could not be given is said,
          // and the form still closes on the saved phone (record_label).
          final r = await sendRecordLabel(
            labels: labels,
            printer: printer,
            kind: LabelTargetKind.secondHand,
            recordId: stored.id,
            lang: lang,
            job: (entry, _) =>
                LabelPrintJob.phone(stored, number: entry.number),
            choice: picked,
          );
          final number = r.number;
          labelFailed = number == null || !(r.print?.sent ?? true);
          if (number == null) return '$said · ${r.refused}';
          // The number is assigned either way: a failed print is not a failed
          // assignment, and the label can be reprinted from the phone's page.
          final sent = r.print;
          return sent == null || sent.sent
              ? l10n.labelPrinted('$number')
              : '${printErrorText(l10n, sent.error!)} — label $number';
        }(),
        label: l10n.printingNow,
        onCancel: () => l10n.printStopped,
      );
    }
    if (!mounted) return;
    // To the bench: the same step as the phone page's Repair, over this form
    // (asking what is wrong, who fixes it, by when), then a real job in
    // Repairs. Cancelled, the phone stays saved in stock.
    ServiceOrder? job;
    if (_sendToBench && !stored.isSold && !stored.isBeingRepaired) {
      job = await sendStockToRepair(context, stored);
      if (!mounted) return;
      if (job == null) said = '$said · ${l10n.notSentToRepair}';
    }
    navigator.pop(another ? AnotherPurchase(stored) : stored);
    if (labelFailed) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(another ? '$said · ${l10n.buyNextFromSeller}' : said),
          persist: true,
          showCloseIcon: true,
          duration: const Duration(minutes: 10),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          // Goes away by itself, button or not (R-13).
          persist: false,
          content: Text(another ? '$said · ${l10n.buyNextFromSeller}' : said),
          action: another || widget.existing != null || router == null
              ? null
              : SnackBarAction(
                  key: const Key('saved-open'),
                  label: l10n.openSaved,
                  onPressed: () =>
                      router.go('/inventory/second-hand/${stored.id}'),
                ),
        ),
      );
    }

    final filed = await filing;
    if (!filed.wroteSomething) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.addedToShopLists(filed.added))),
    );
  }

  /// The X: asks only when something was changed (report 2 #8).
  ///
  /// A new purchase asks "Leave this form?", and leaving keeps it as a draft
  /// (owner, 2026-12-19: the same one question as a repair). Throwing it away
  /// is on the drafts page.
  Future<void> _discard() async {
    final drafts = context.read<DraftStore>();
    final keepable =
        widget.existing == null &&
        (_hadDraft || changedSinceOpen && hasPurchaseWork(_draftValues()));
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

  /// "Don't buy this phone": the draft goes too, once that is confirmed.
  Future<void> _dontBuy() async {
    final drafts = context.read<DraftStore>();
    if (!await confirmThrowDraft(context) || !mounted) return;
    _finished = true;
    _watch?.stop(_draftKey);
    await drafts.clear(_draftKey);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _keepAsDraft() async {
    await context.read<DraftStore>().write(_draftKey, _draftValues());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  String formState() => formFingerprint(_asDevice().toMap());

  /// Back, or a tap outside, asks exactly what the X asks instead of closing
  /// quietly
  /// (owner, 2026-12-17: the ID card details "can be closed accidentally").
  /// What is typed is still written to the draft as it changes (_saveDraft).
  @override
  bool get keepsDraftOnClose => false;

  /// "Start fresh": the picked-up draft is cleared and the form is empty.
  Future<void> _startFresh() async {
    await context.read<DraftStore>().clear(_draftKey);
    if (!mounted) return;
    _watch?.stop(_draftKey);
    _hadDraft = false;
    setState(() {
      for (final c in _c.values) {
        c.clear();
      }
      _cameIn = '';
      _notSure.clear();
      _laptop = LaptopStand.none;
      _laptopRead = const {};
      _checkupId = '';
      _locks = const [];
      _lockDue = false;
      _answers.clear();
      _checkup = null;
      _fromCheckup.clear();
      _byHand.clear();
      _seenLines.clear();
      _openLine = null;
      _phoneEdit = false;
      _gradeOverride = null;
      _repairs.clear();
      _otherCosts.clear();
      _photos.fillRange(0, _photos.length, '');
      _idCards.fillRange(0, _idCards.length, '');
      _idFromCustomer = false;
      _idFromEarlier = null;
      _askIdPhotos = false;
      _extraIds.clear();
      _sellerPhoto = '';
      _sellerCustomerId = null;
      // The last seller's ID card words and what their record said: gone,
      // or they would be filed on the next customer at save (bug review
      // 2026-12-23, #30). The pay way starts with nothing picked again.
      _scannedIdText = '';
      _idFromRecord = null;
      _detailsFromRecord = null;
      _payMethod = null;
      _noId = false;
      _sellerQuery.clear();
      _sellerFieldsOpen = false;
      _imeiStays = false;
      _laptopFills = false;
      _locksClear = false;
      _signature = null;
      _idVerified = false;
      _agreedAt = null;
      _sendToBench = false;
      _suggestedAsking = null;
      _askingCleared = false;
      _askingHad = false;
      _lockType = kScreenLockNone;
      _purchasedAt = _today();
      _step = _kSeller;
      _resumed = false;
      // From a repair: fresh is what the job says, not an empty form.
      _applyRepair();
    });
    rememberStart();
    _recompute();
  }

  @override
  Widget build(BuildContext context) {
    final device = _asDevice();
    // Asked on every build, so this one is built again when what is over it
    // closes.
    if (_inFront && _lockDue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _lockDue && _inFront) _openLocked();
      });
    }
    final errors = <String, String>{
      for (final e in _result.errors.entries)
        // "Paid now" over the price is said while it is typed, not only at
        // Next (owner, 2026-12-15). Split with nothing typed yet waits for
        // Next, like any empty box.
        if (_submitted ||
            _tried.contains(_stepOf(e.key)) ||
            (e.key == 'paidNow' && device.purchasePrice > 0 && _paidNow > 0))
          e.key: _ruleSaid(context, e.value),
    };
    final steps = [
      _sellerStep(errors),
      _phoneStep(errors, device),
      _conditionStep(errors, device),
      _priceStep(errors, device),
      _photosStep(errors),
      _signStep(errors),
    ];
    final last = _step == steps.length - 1;

    final theme = Theme.of(context);
    final labels = [
      context.l10n.seller,
      context.l10n.wizPhone,
      context.l10n.wizCondition,
      context.l10n.wizMoney,
      context.l10n.photos,
      // "Sign" on the boards: what happens on this step.
      context.l10n.wizSign,
    ];
    // The fields take the app's own look (name above a white box), so the
    // form needs no field theme of its own.
    final fields = theme;

    final wholeForm = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSheetHeader(
              title: widget.existing == null
                  ? context.l10n.homeBuyPhone
                  : context.l10n.editPurchase,
              step: _step,
              steps: steps.length,
              closeLabel: MaterialLocalizations.of(context).closeButtonTooltip,
              onClose: _discard,
              bar: FormStepBar(
                step: _step,
                labels: labels,
                // A tick means finished, not merely passed over: a step
                // skipped by tapping ahead keeps its icon until it is done.
                done: {
                  for (var i = 0; i < steps.length; i++)
                    if (i < _step &&
                        _visited.contains(i) &&
                        !_result.errors.keys.any((k) => _stepOf(k) == i))
                      i,
                },
                onTap: (i) => _goTo(i),
              ),
            ),
            Expanded(
              child: Theme(
                data: fields,
                child: TypingToTop(
                  builder: (context, room) => ListView(
                    // A fresh scroll position per step: Next lands at the top.
                    key: ValueKey('step-body-$_step'),
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + room),
                    children: [
                      if (_locks.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 8),
                          child: LockedCard(
                            locks: _locks,
                            onSee: _openLocked,
                            onAgain:
                                _watch == null || _laptop == LaptopStand.waiting
                                ? null
                                : _checkAgain,
                          ),
                        ),
                      if (_showsStrip)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 8),
                          child: LaptopStrip(
                            stand: _laptop,
                            check: _watch?.of(_draftKey),
                            now: _watch?.now ?? DateTime.now,
                            filled: _laptopRead.keys.where(_measured).length,
                            step: _step,
                            phoneStep: _kPhone,
                            lastStep: _kSign,
                            elsewhere: context.l10n.buyFillPhone,
                            readTitle: _locksClear
                                ? context.l10n.buyNoLocks
                                : context.l10n.buyLocksUnread,
                            readBody: _locksClear
                                ? null
                                : context.l10n.buyLocksUnreadB,
                            good: _locksClear,
                            onOpen: _openLaptopSheet,
                            onSkip: _skipLaptop,
                            onKeep: _keepAsDraft,
                            onSee: () => _goTo(_kPhone),
                            onAgain: _checkAgain,
                          ),
                        ),
                      if (_resumed)
                        Card(
                          key: const Key('purchase-resumed'),
                          color: theme.colorScheme.secondaryContainer,
                          child: ListTile(
                            leading: const Icon(SolarIconsOutline.history),
                            title: Text(context.l10n.purchaseResumed),
                            trailing: TextButton(
                              key: const Key('purchase-start-fresh'),
                              onPressed: _startFresh,
                              child: Text(context.l10n.startFresh),
                            ),
                          ),
                        ),
                      // Scan first: the IMEI, brand and model below fill in
                      // from it. Not for a phone that cannot show its IMEI, nor
                      // when the laptop brings it or has brought it (the box
                      // keeps its own scan button).
                      if (_step == _kPhone &&
                          !_untestable &&
                          !_laptopToFill &&
                          !_measured('imei'))
                        _imeiCard(),
                      ...steps[_step],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // A white bar under the form, as on the boards.
      bottomNavigationBar: FormFooter(
        child: !last
            ? _withTotalCost(
                device,
                Row(
                  children: [
                    if (_step > 0) ...[
                      FormBackCircle(
                        size: 56,
                        onPressed: () => _goTo(_step - 1),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        key: const Key('wizard-next'),
                        style: _wide,
                        onPressed: _next,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                context.l10n.wizNextTo(labels[_step + 1]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            // A chevron, as on the boards.
                            const Icon(
                              SolarIconsOutline.altArrowRight,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Option B on the design canvas (owner, 2026-12-14):
                  // the main one across the width, the rest in one
                  // even row under it. Every button kept.
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: _wide,
                      onPressed: () => _save(printLabel: true),
                      icon: const Icon(SolarIconsOutline.printer, size: 20),
                      label: Text(context.l10n.saveAndPrintLabel),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      FormBackCircle(onPressed: () => _goTo(_step - 1)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: _outlinePill,
                          onPressed: () => _save(printLabel: false),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(context.l10n.save),
                          ),
                        ),
                      ),
                      // The same person is selling more than one phone.
                      if (widget.existing == null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: Tooltip(
                            message: context.l10n.wizSaveBuyAnother,
                            child: OutlinedButton(
                              key: const Key('purchase-save-another'),
                              style: _outlinePill.copyWith(
                                padding: const WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 8),
                                ),
                              ),
                              onPressed: () =>
                                  _save(printLabel: true, another: true),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      SolarIconsOutline.addCircle,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(context.l10n.wizBuyAnother),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
      ),
    );
    return guardClose(wholeForm, onClose: _discard);
  }

  /// With a lock found, the red card says it; skipped is said once.
  bool get _showsStrip => switch (_laptop) {
    LaptopStand.none => false,
    LaptopStand.read => _locks.isEmpty,
    LaptopStand.skipped => _step == _kSeller || _step == _kPhone,
    _ => true,
  };

  /// DOES THE PHONE WORK, first of all (board 2, owner, 2026-12-17).
  Widget _cameInQuestion(Map<String, String> errors) => Column(
    key: const Key('purchase-cameIn'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _StepTitle(
        icon: SolarIconsOutline.smartphone,
        title: context.l10n.repWorksQ,
        required: true,
      ),
      const SizedBox(height: 10),
      ConditionPicker(
        value: _cameIn,
        note: _watch == null ? '' : context.l10n.buyWorksNote,
        onPicked: _pickCameIn,
        onChange: () {
          setState(() => _cameIn = '');
          _recompute();
        },
      ),
      if (errors['cameIn'] case final e?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            e,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      const _PartLine(),
    ],
  );

  /// On the Money step, what the phone has cost so far, above Next; a tap
  /// opens what it is made of (design canvas, owner 2026-12-15). Not for
  /// staff who may not see the cost.
  Widget _withTotalCost(SecondHandDevice device, Widget buttons) =>
      _step != _kPrice || !_seeCost(context)
      ? buttons
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TotalCost(
              device: device,
              open: _costOpen,
              onToggle: () => setState(() => _costOpen = !_costOpen),
            ),
            const SizedBox(height: 6),
            buttons,
          ],
        );

  /// The list behind the total cost is open.
  bool _costOpen = false;

  /// Every point of the declaration is shown, not only the first three.
  bool _allTerms = false;

  static final ButtonStyle _outlinePill = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 12),
  );

  static final ButtonStyle _wide = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(56),
  );

  // ── Step 1: the seller ─────────────────────────────────────────────────
  //
  // First, as on the counter: the person is standing there, and someone who
  // has sold or bought here before fills the whole step with one tap.
  List<Widget> _sellerStep(Map<String, String> errors) {
    final customers = _maybe<CustomerRepository>(context);
    final picked = _sellerCustomerId != null;
    // What is wrong with the seller's name or number, said on the card too:
    // the card hides the boxes the error would sit under.
    final sellerProblem = errors['sellerName'] ?? errors['sellerPhone'];
    return [
      if (_asksCameIn && _cameInStep == _kSeller) _cameInQuestion(errors),
      _StepTitle(
        icon: SolarIconsOutline.user,
        title: context.l10n.wizSellerTitle,
      ),
      const SizedBox(height: 12),
      if (customers == null)
        // No customer book to search (offline, or a test pumping the form
        // bare): the seller is typed in by hand.
        _Panel([
          _SellerField(
            fieldKey: 'sellerName',
            label: context.l10n.fieldSellerName,
            help: context.l10n.helpSellerSearch,
            controller: _c['sellerName']!,
            error: errors['sellerName'],
            customers: null,
            onPicked: _pickCustomer,
          ),
          _SellerField(
            fieldKey: 'sellerPhone',
            label: context.l10n.fieldSellerPhone,
            help: context.l10n.helpSellerPhone,
            controller: _c['sellerPhone']!,
            error: errors['sellerPhone'],
            customers: null,
            keyboard: TextInputType.phone,
            onPicked: _pickCustomer,
          ),
          _altPhone(errors),
        ])
      else if (_hasSeller && _sellerFieldsOpen && !picked)
        // A typed seller with something wrong: the boxes, to fix it in.
        _Panel([
          _SellerField(
            fieldKey: 'sellerName',
            label: context.l10n.fieldSellerName,
            help: context.l10n.helpSellerSearch,
            controller: _c['sellerName']!,
            error: errors['sellerName'],
            customers: customers,
            onPicked: _pickCustomer,
          ),
          _SellerField(
            fieldKey: 'sellerPhone',
            label: context.l10n.fieldSellerPhone,
            help: context.l10n.helpSellerPhone,
            controller: _c['sellerPhone']!,
            error: errors['sellerPhone'],
            customers: customers,
            keyboard: TextInputType.phone,
            onPicked: _pickCustomer,
          ),
          _altPhone(errors),
        ])
      else if (_hasSeller)
        _Panel([
          _SellerCard(
            name: _c['sellerName']!.text.trim(),
            phone: _c['sellerPhone']!.text.trim(),
            problem: sellerProblem,
            fromCustomers: picked,
            // How many phones this number has sold the shop before: a
            // regular is worth knowing, and so is a stranger with five.
            soldBefore: _soldBefore(_c['sellerPhone']!.text),
            onChange: _clearSeller,
            // A picked customer's name or number is fixed on their record,
            // not by picking somebody else (owner, 2026-12-16).
            onEdit: picked ? () => _editSeller(customers) : null,
          ),
          const SizedBox(height: 12),
          _altPhone(
            errors,
            who: picked ? customers.byId(_sellerCustomerId!) : null,
          ),
        ])
      else
        _Panel([
          // Search first, select if they are there, add if they are not.
          HelpAbove(
            title: context.l10n.sellerSearchLabel,
            body: context.l10n.helpSellerSearch,
            child: SmartAutocomplete<Customer>(
              fieldKey: const Key('purchase-sellerSearch'),
              typeAtOnce: _typeSellerNow,
              controller: _sellerQuery,
              loading: customers.loading,
              keyboardType: _sellerLetters
                  ? TextInputType.text
                  : TextInputType.phone,
              textCapitalization: _sellerLetters
                  ? TextCapitalization.words
                  : TextCapitalization.none,
              search: (q) => suggestCustomers(customers.customers, q, limit: 5),
              titleOf: (c) => c.name.isEmpty ? c.phone : c.name,
              subtitleOf: (c) => c.name.isEmpty ? null : c.phone,
              leadingOf: (c) => const Icon(SolarIconsOutline.user, size: 20),
              optionKey: (c) => Key('customer-${c.id}'),
              onSelected: _pickCustomer,
              // The same person is the same number: no second record. A name
              // is not: a second Asen with another number is a new customer,
              // so "Add" stays offered (owner, 2026-12-21). The new
              // customer's number box still refuses a number already in use.
              isExisting: (q) => findByPhone(customers.customers, q) != null,
              createKey: const Key('add-customer'),
              createLabel: context.l10n.addAsNewCustomer,
              onCreate: (q) => unawaited(_addCustomer(customers, q)),
              decoration: InputDecoration(
                label: FieldLabel(
                  context.l10n.sellerSearchLabel,
                  required: true,
                ),
                hintText: context.l10n.sellerSearchHint,
                prefixIcon: boxIcon(
                  const Icon(SolarIconsOutline.magnifier, size: 20),
                ),
                // Letters or the number pad, as in the repair form's box.
                suffixIcon: KeysSwitch(
                  key: const Key('purchase-search-keys'),
                  letters: _sellerLetters,
                  onChanged: (v) => setState(() => _sellerLetters = v),
                ),
                errorText: errors['sellerName'] ?? errors['sellerPhone'],
              ),
            ),
          ),
        ]),
      // The ID card and a photo of the seller, here at the start, while
      // the card is in hand. The same photos step 6 asks for: taken here,
      // they show as done there (fix prompt 108, B6).
      // The card's kind and number sit with them, in the open (look B, owner,
      // 2026-12-19). It shows once the seller is chosen, so a customer's ID
      // already on file is filled in rather than asked again (owner,
      // 2026-12-21); anything already given (a draft, an edit) keeps it in
      // sight.
      if (_hasSeller || _hasSellerId) ...[
        const _PartLine(),
        // Bought from a repair customer the ID is needed, so it is not
        // called optional there.
        // Its (i) is here, small; the scanner has its place in the box
        // (owner, 2026-12-19).
        _StepTitle(
          icon: SolarIconsOutline.userId,
          title: widget.existing == null && _fromRepair
              ? context.l10n.sellerIdAndPhoto
              : context.l10n.wizIdDetails,
          helpTitle: context.l10n.idNumberLabel,
          help: context.l10n.helpIdNumber,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 12),
          child: IdProofField(
            controller: _c['sellerIdProof']!,
            keyPrefix: 'purchase-sellerIdProof',
            helpInside: false,
            errorText: errors['sellerIdProof'],
            onScanned: _idCardRead,
            savedTo: context.l10n.idScanSavesPurchase,
          ),
        ),
        // No ID at all: said with one tap, so it is never just skipped
        // (owner, 2026-12-24). The phone's page and list say so.
        if (widget.existing == null && !_fromRepair)
          // The tick starts where the boxes start.
          Transform.translate(
            offset: const Offset(-11, 0),
            child: CheckboxListTile(
              key: const Key('purchase-no-id'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              horizontalTitleGap: 2,
              dense: true,
              value: _noId,
              title: Text(
                context.l10n.sellerHasNoId,
                style: TextStyle(fontSize: 14.5, color: context.look.ink),
              ),
              onChanged: (v) {
                setState(() => _noId = v ?? false);
                _recompute();
              },
            ),
          ),
        // What the scan read, kept with this purchase until it is saved:
        // a line that opens every detail as a box to correct, and says where
        // it goes (owner, 2026-12-17: "not showing where we store").
        if (_scannedIdText.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SmallFormLine(
              key: const Key('purchase-seller-id-details'),
              title: context.l10n.idDetailsTitle,
              value: _scannedIdText.trim().replaceAll(
                RegExp(r'\s*\n\s*'),
                ' · ',
              ),
              action: context.l10n.edit,
              onTap: _editIdDetails,
            ),
          ),
        const SizedBox(height: 10),
        _PhotoGrid(
          across: 3,
          prefix: 'step1-idcard',
          keys: const ['front', 'back', 'face'],
          // The board's short names: three small boxes in a row.
          labels: [
            context.l10n.photoIdFront,
            context.l10n.photoIdBack,
            context.l10n.photoSeller,
          ],
          values: [..._idCards.take(2), _sellerPhoto],
          pick: _photoPicker(),
          pickMany: _photosPicker(),
          // More chosen than the card has sides go to the extra IDs.
          extraRoom: _extraIdRoom,
          onExtra: _addExtraIdPhoto,
          shoot: _shotsTaker(),
          cameraOnly: const {2},
          onChanged: (i, v) {
            setState(() {
              if (i == 2) {
                _sellerPhoto = v;
              } else {
                _idCards[i] = v;
                _idFromEarlier = null;
                _idFromCustomer = false;
                _untickIdWithoutPhotos();
              }
            });
            _recompute();
          },
        ),
      ],
    ];
  }

  /// Anything of the seller's ID already given: a number, a photo, what a
  /// scan read.
  bool get _hasSellerId =>
      _c['sellerIdProof']!.text.trim().isNotEmpty ||
      _idCards.any((p) => p.isNotEmpty) ||
      _sellerPhoto.isNotEmpty ||
      _scannedIdText.isNotEmpty;

  bool get _hasSeller =>
      _c['sellerName']!.text.trim().isNotEmpty ||
      _c['sellerPhone']!.text.trim().isNotEmpty;

  static bool _looksLikePhone(String s) =>
      RegExp(r'^[+\d][\d\s-]*$').hasMatch(s.trim());

  /// The second number and the address: one line, which opens them as a small
  /// form (owner, 2026-12-29). What the picked customer [who]
  /// already has on their record is not asked again (owner, 2026-12-19): it
  /// is in this purchase all the same, and Edit changes it. The line stays when
  /// this purchase says something else, or has something to fix.
  Widget _altPhone(Map<String, String> errors, {Customer? who}) {
    bool onRecord(String key, String? saved) =>
        who != null &&
        !errors.containsKey(key) &&
        _c[key]!.text.trim() == saved!.trim();
    final hasAddress =
        onRecord('sellerAddress', who?.address) && who!.address.trim() != '';
    // No second number is nothing missing, once the address is there.
    final hasNumber =
        onRecord('sellerAltPhone', who?.altPhone) &&
        (hasAddress || who!.altPhone.trim() != '');
    if (hasNumber && hasAddress) return const SizedBox.shrink();
    final l10n = context.l10n;
    final given = [
      if (!hasNumber) _c['sellerAltPhone']!.text.trim(),
      if (!hasAddress) _c['sellerAddress']!.text.trim(),
    ].where((v) => v.isNotEmpty).join(' · ');
    return _SmallFormLine(
      key: const Key('purchase-seller-more'),
      title: l10n.wizMoreDetails,
      value: given.isEmpty ? l10n.sellerMoreHint : given,
      action: given.isEmpty ? l10n.add : l10n.edit,
      error: errors['sellerAltPhone'] ?? errors['sellerAddress'],
      onTap: () => _editMore(number: !hasNumber, address: !hasAddress),
    );
  }

  Future<void> _editMore({required bool number, required bool address}) async {
    final typed = await showInputSheet<({String number, String address})>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _SellerMoreSheet(
        who: _c['sellerName']!.text.trim(),
        firstNumber: _c['sellerPhone']!.text,
        number: _c['sellerAltPhone']!.text,
        address: _c['sellerAddress']!.text,
        asksNumber: number,
        asksAddress: address,
      ),
    );
    if (typed == null || !mounted) return;
    if (number) _c['sellerAltPhone']!.text = typed.number;
    if (address) _c['sellerAddress']!.text = typed.address;
    _recompute();
  }

  Future<void> _editIdDetails() async {
    final text = await showInputSheet<String>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _IdDetailsSheet(text: _scannedIdText),
    );
    if (text == null || !mounted) return;
    setState(() => _scannedIdText = text);
    _saveDraft();
  }

  /// "Change": back to an empty search box. What came with a picked customer
  /// goes with them, so the next seller does not inherit their ID.
  /// A scanned ID card: the seller's name and address are filled where
  /// they are empty, and the card's words are kept on their customer record.
  Future<void> _idCardRead(AadhaarDetails d) async {
    _scannedIdText = d.toText();
    if (_c['sellerName']!.text.trim().isEmpty) _c['sellerName']!.text = d.name;
    final book = _maybe<CustomerRepository>(context);
    final id = _sellerCustomerId;
    final who = id == null ? null : book?.byId(id);
    // The seller's Address, City and Pincode from the card: filled when
    // empty, asked about when their address is different (owner,
    // 2026-12-22). Saving the purchase files it on their record.
    final tookAddress = await takeIdCardAddress(
      context,
      _c['sellerAddress']!,
      d,
    );
    if (!mounted) return;
    if (book != null && who != null) {
      // A picked seller with no address on their record gets the card's
      // now, with the ID, so it is not lost if the purchase is not saved.
      final address = tookAddress && who.address.trim().isEmpty
          ? _c['sellerAddress']!.text.trim()
          : who.address;
      final saved = await guardSave(
        context,
        () => book.save(
          who.copyWith(
            idType: d.type,
            idNumber: d.number,
            idDetails: d.toText(),
            address: address,
          ),
        ),
      );
      if (saved != null) {
        _idFromRecord = joinIdProof(saved.idType, saved.idNumber);
        _detailsFromRecord = saved.idDetails;
      }
    }
    if (!mounted) return;
    _recompute();
  }

  /// "+ Add": a small form over this one (owner, 2026-12-29). Who it saves is
  /// the seller.
  Future<void> _addCustomer(CustomerRepository book, String typed) async {
    final number = _looksLikePhone(typed);
    final saved = await showInputSheet<Customer>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _NewCustomerSheet(
        name: number ? '' : typed,
        phone: number ? typed : '',
        // Asked when Save is tapped, not when the form opens: the sheet is
        // over the page and cannot see the shop's records itself.
        known: () => book.customers,
        onSave: (c) => guardSave(context, () => book.save(c)),
      ),
    );
    if (saved == null || !mounted) return;
    _pickCustomer(saved);
  }

  /// "Edit" on a picked seller: the customer's own form, over this one. What
  /// it saves is their record everywhere, and comes back into this purchase.
  Future<void> _editSeller(CustomerRepository book) async {
    final id = _sellerCustomerId;
    final who = id == null ? null : book.byId(id);
    if (who == null) return;
    final saved = await openCustomerSheet(context, existing: who);
    if (saved == null || !mounted) return;
    _pickCustomer(saved);
    // What Edit saved is their ID now, an emptied one too: the purchase
    // must not keep the old number or card words and write them back over
    // the edit when it is saved.
    setState(() {
      _c['sellerIdProof']!.text = joinIdProof(saved.idType, saved.idNumber);
      _scannedIdText = saved.idDetails;
      _idFromRecord = joinIdProof(saved.idType, saved.idNumber);
      _detailsFromRecord = saved.idDetails;
    });
    _recompute();
  }

  /// "Change" was just tapped: the search box opens ready to type in (owner,
  /// 2026-12-19). Only that once, not each time the step is shown.
  bool _typeSellerNow = false;

  /// Next or Save found something wrong with a seller who was typed in, not
  /// picked (no name, a number that is not a mobile): their name and number
  /// show as boxes in place of the card, so the problem can be seen and
  /// fixed (bug review 2026-12-23, #28). Stays open until they are picked or
  /// changed, so the card does not snatch the box back mid-typing.
  bool _sellerFieldsOpen = false;

  /// What Next or Save does when the seller step's problem is the seller's
  /// name or number while the card hides the boxes: a typed seller's boxes
  /// open; a picked customer's own record opens to fix it there (their name
  /// and number are on their record). The card says what is wrong either way.
  Future<void> _openSellerProblem(Iterable<String> problems) async {
    final customers = _maybe<CustomerRepository>(context);
    if (customers == null || !_hasSeller) return;
    if (!problems.any((k) => k == 'sellerName' || k == 'sellerPhone')) {
      return;
    }
    if (_sellerCustomerId == null) {
      setState(() => _sellerFieldsOpen = true);
      await WidgetsBinding.instance.endOfFrame;
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) await _editSeller(customers);
  }

  void _clearSeller() {
    setState(() {
      _typeSellerNow = true;
      _sellerFieldsOpen = false;
      _sellerCustomerId = null;
      _scannedIdText = '';
      _idFromRecord = null;
      _detailsFromRecord = null;
      _sellerQuery.clear();
      _c['sellerName']!.clear();
      _c['sellerPhone']!.clear();
      _c['sellerAltPhone']!.clear();
      _c['sellerAddress']!.clear();
      // Everything of the last seller's goes with them: their ID, its
      // photos, their photo, the "ID checked" tick, their signature and
      // agreement, and where the ID photos came from. The next seller's own
      // load in their place (bug review 2026-12-23, #26).
      _c['sellerIdProof']!.clear();
      _idCards.fillRange(0, _idCards.length, '');
      _idFromEarlier = null;
      _idFromCustomer = false;
      _askIdPhotos = false;
      _extraIds.clear();
      _sellerPhoto = '';
      _idVerified = false;
      _signature = null;
      _agreedAt = null;
    });
    _recompute();
    WidgetsBinding.instance.addPostFrameCallback((_) => _typeSellerNow = false);
  }

  /// Someone who has been to the shop before: their name, numbers and ID
  /// come with them.
  void _pickCustomer(Customer c) {
    _sellerCustomerId = c.id;
    _sellerFieldsOpen = false;
    _c['sellerName']!.text = c.name;
    _c['sellerPhone']!.text = c.phone;
    _c['sellerAltPhone']!.text = c.altPhone;
    _c['sellerAddress']!.text = c.address;
    if (c.idType.isNotEmpty || c.idNumber.isNotEmpty) {
      _c['sellerIdProof']!.text = [
        c.idType,
        c.idNumber,
      ].where((p) => p.isNotEmpty).join(' ');
    }
    // The card's words on their record come too, to check or correct here.
    if (c.idDetails.isNotEmpty) _scannedIdText = c.idDetails;
    _idFromRecord = joinIdProof(c.idType, c.idNumber);
    _detailsFromRecord = c.idDetails;
    _fillIdFromEarlier(c);
    FocusScope.of(context).unfocus();
    _recompute();
  }

  /// A seller who has sold here before: their ID card photos from the last
  /// purchase are used again, rather than photographing the same card. A
  /// purchase older than the live list is asked of the server. With no
  /// earlier purchase that has them, the photos on their customer record are
  /// used (front, then back).
  void _fillIdFromEarlier(Customer c) {
    if (_idCards.any((p) => p.isNotEmpty)) return;
    final repo = context.read<SecondHandRepository>();
    if (_useIdFrom(c, repo.devices)) return;
    if (repo.liveSince == null) {
      _useIdFromCustomer(c);
      return;
    }
    // Only while [c] is still the seller: after "Change" (or a draft that
    // had another seller) the answer is somebody else's card.
    bool stillWanted() =>
        mounted &&
        _sellerCustomerId == c.id &&
        !_idCards.any((p) => p.isNotEmpty);
    repo
        .fetchOlder(sellerCustomerId: c.id, sellerPhone: c.phone)
        .then((older) {
          if (stillWanted()) {
            if (!_useIdFrom(c, older)) _useIdFromCustomer(c);
          }
        })
        .catchError((Object _) {
          if (stillWanted()) _useIdFromCustomer(c);
        });
  }

  /// Fills the ID card from the photos on [c]'s customer record, in order
  /// (front, back); false when the record has none.
  bool _useIdFromCustomer(Customer c) {
    final photos = c.idPhotos.where((p) => p.trim().isNotEmpty).toList();
    if (photos.isEmpty) return false;
    setState(() {
      _fill(_idCards, photos);
      _idFromCustomer = true;
    });
    return true;
  }

  /// Fills the ID card from [c]'s latest purchase among [devices] that has
  /// both sides; false when there is none.
  bool _useIdFrom(Customer c, Iterable<SecondHandDevice> devices) {
    final earlier =
        devices
            .where(
              (d) =>
                  d.id != widget.existing?.id &&
                  (d.sellerCustomerId == c.id ||
                      samePhone(d.sellerPhone, c.phone)) &&
                  d.hasIdCardPhotos,
            )
            .toList()
          ..sort(
            (a, b) => (b.purchasedAt ?? DateTime(2000)).compareTo(
              a.purchasedAt ?? DateTime(2000),
            ),
          );
    if (earlier.isEmpty) return false;
    final last = earlier.first;
    setState(() {
      _fill(_idCards, last.idCardPhotos);
      _idFromEarlier = last.purchasedAt ?? DateTime.now();
    });
    return true;
  }

  // ── Step 2: which phone ────────────────────────────────────────────────
  List<Widget> _phoneStep(Map<String, String> errors, SecondHandDevice device) {
    final brandTyped = _c['brand']!.text.trim().isNotEmpty;
    final apple = isApple(device.brand);
    final seller = widget.sameSellerAs;
    return [
      if (seller != null)
        Card(
          key: const Key('purchase-batch-banner'),
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: ListTile(
            leading: const Icon(SolarIconsOutline.galleryAdd),
            title: Text(
              context.l10n.buyAnotherFrom(
                seller.sellerName.isEmpty
                    ? seller.sellerPhone
                    : seller.sellerName,
              ),
            ),
            subtitle: Text(context.l10n.buyAnotherSameSeller),
          ),
        ),
      if (_asksCameIn && _cameInStep == _kPhone) _cameInQuestion(errors),
      _StepTitle(
        icon: SolarIconsOutline.smartphone,
        title: context.l10n.wizPhoneTitle,
      ),
      const SizedBox(height: 12),
      if (_laptopToFill) ...[
        // Empty boxes it is about to fill are not shown.
        Text(
          context.l10n.buyReadsNote,
          key: const Key('purchase-laptop-fills'),
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: context.look.inkMuted,
          ),
        ),
        const SizedBox(height: 12),
        _colourField(errors),
      ] else if (_phoneCardFits(errors, apple)) ...[
        // Board BuyThree-2 (owner, 2026-12-17): what the laptop read in one
        // card, Edit for the boxes, and only the colour left to pick.
        _PhoneCard(
          name: '${_c['brand']!.text.trim()} ${_c['model']!.text.trim()}',
          rows: [
            (context.l10n.optionRam, _c['ram']!.text.trim()),
            (context.l10n.optionRom, _c['rom']!.text.trim()),
            ('IMEI', _c['imei']!.text.trim()),
            (context.l10n.imei2, _c['imei2']!.text.trim()),
            (context.l10n.serial, _c['serial']!.text.trim()),
          ],
          onEdit: () => setState(() => _phoneEdit = true),
        ),
        const SizedBox(height: 16),
        _colourField(errors),
      ] else ...[
        _Panel([
          _PickField(
            fieldKey: 'brand',
            mark: _mark('brand'),
            under: _says('brand'),
            required: true,
            label: context.l10n.brand,
            help: context.l10n.helpBrand,
            controller: _c['brand']!,
            error: errors['brand'],
            newHint: _newHint(_brands, 'brand'),
            matched: _brands.contains(_c['brand']!.text),
            // A real one from the shop's own list, so the example is never a
            // brand this shop does not sell.
            example: _exampleFrom(_brands, 'Samsung'),
            // The brands this shop buys most, first.
            values: byUse(_brands.values, [
              for (final d in context.read<SecondHandRepository>().devices)
                d.brand,
            ]),
            onPicked: (v) => _pick('brand', v),
            searchHint: context.l10n.pickSearchBrand,
            createLabel: context.l10n.addAsNewBrand,
            onCreate: (v) => _addToList(
              'brand',
              v,
              () => _settings.addOption(OptionKind.brands, v),
            ),
          ),
          _PickField(
            fieldKey: 'model',
            mark: _mark('model'),
            under: _says('model'),
            first: _notSureChip('model'),
            required: true,
            label: context.l10n.model,
            help: context.l10n.helpModel,
            controller: _c['model']!,
            error: errors['model'],
            newHint: brandTyped ? _newHint(_models, 'model') : null,
            matched: _models.contains(_c['model']!.text),
            // This brand's models only.
            values: modelChoices(
              _models,
              _c['brand']!.text,
              modelRecords(context),
            ),
            emptyHint: brandTyped
                ? context.l10n.noModelsYet(_c['brand']!.text.trim())
                : null,
            waiting: brandTyped ? null : context.l10n.pickBrandFirst,
            // The chosen brand's own first model, once there is a brand.
            example: _exampleFrom(_models, 'Galaxy A54'),
            searchHint: brandTyped
                ? context.l10n.pickSearchModels(_c['brand']!.text.trim())
                : null,
            onPicked: (v) => _pick('model', v),
            createLabel: context.l10n.addAsNewModel,
            onCreate: brandTyped
                ? (v) => _addToList(
                    'model',
                    v,
                    () => _settings.addModel(_c['brand']!.text.trim(), v),
                  )
                : null,
          ),
          _PickField(
            fieldKey: 'ram',
            mark: _mark('ram'),
            under: _says('ram'),
            first: _notSureChip('ram'),
            required: true,
            label: context.l10n.optionRam,
            help: context.l10n.helpRam,
            controller: _c['ram']!,
            error: errors['ram'],
            newHint: _newHint(_ram, 'ram'),
            matched: _ram.contains(_c['ram']!.text),
            example: '6GB',
            values: _ram.sorted,
            onPicked: (v) => _pick('ram', v),
            createLabel: context.l10n.addAsNewRam,
            onCreate: (v) => _addToList(
              'ram',
              v,
              () => _settings.addOption(OptionKind.ram, v),
            ),
          ),
          _PickField(
            fieldKey: 'rom',
            mark: _mark('rom'),
            under: _says('rom'),
            first: _notSureChip('rom'),
            required: true,
            label: context.l10n.optionRom,
            help: context.l10n.helpRom,
            controller: _c['rom']!,
            error: errors['rom'],
            newHint: _newHint(_rom, 'rom'),
            matched: _rom.contains(_c['rom']!.text),
            example: '128GB',
            values: _rom.sorted,
            onPicked: (v) => _pick('rom', v),
            createLabel: context.l10n.addAsNewRom,
            onCreate: (v) => _addToList(
              'rom',
              v,
              () => _settings.addOption(OptionKind.rom, v),
            ),
          ),
          if (!_untestable || _imeiStays) ...[
            const SizedBox(height: 8),
            _field(
              'imei',
              'IMEI',
              context.l10n.helpImei,
              errors,
              keyboard: TextInputType.number,
              required: !_untestable,
              hint: _imeiHelp(_c['imei']!.text),
              // Fifteen digits nobody types right: scan them instead. One go
              // fills both IMEIs when the box has two.
              action: ImeiScanButton(
                onScanned: (first, second) {
                  _c['imei']!.text = first;
                  if (second != null) _c['imei2']!.text = second;
                  _recompute();
                  // The model follows the number, as with the scan card
                  // (owner, 2026-12-24).
                  unawaited(_fillModelFor(first));
                },
              ),
            ),
            _field(
              'imei2',
              context.l10n.imei2,
              context.l10n.helpImei2,
              errors,
              keyboard: TextInputType.number,
            ),
            _field(
              'serial',
              context.l10n.serial,
              apple ? context.l10n.helpSerialApple : context.l10n.helpSerial,
              errors,
              hint: apple ? context.l10n.serialAppleHint : null,
              required: apple && !_untestable,
              // Printed as a barcode on the box label: scanned, not typed.
              action: SerialScanButton(
                apple: apple,
                onScanned: (serial) {
                  _c['serial']!.text = serial;
                  _recompute();
                },
              ),
            ),
          ],
        ]),
        if (_untestable)
          _colourField(errors)
        else
          _MoreDetails(
            step: _kPhone,
            title: context.l10n.colour,
            value: _colourPicked(),
            open: _open.contains(_kPhone),
            onToggle: () => _toggleMore(_kPhone),
            children: [_colourField(errors)],
          ),
      ],
    ];
  }

  /// The Phone step shows one card, not the boxes, once the laptop has read
  /// the phone and everything the step asks for is there and right. Any
  /// problem, a reading not yet taken, or Edit brings the boxes back.
  bool _phoneCardFits(Map<String, String> errors, bool apple) {
    if (_phoneEdit || _untestable || _laptopRead.isEmpty) return false;
    if (!_measured('brand') || !_measured('model')) return false;
    const fields = ['brand', 'model', 'ram', 'rom', 'imei', 'imei2', 'serial'];
    for (final f in fields) {
      if (errors.containsKey(f)) return false;
      if (_laptopRead[f] != null && !_measured(f)) return false;
    }
    for (final f in ['ram', 'rom', 'imei', if (apple) 'serial']) {
      if (_c[f]!.text.trim().isEmpty) return false;
    }
    for (final f in ['imei', 'imei2']) {
      final n = _c[f]!.text.trim();
      if (n.isNotEmpty && (n.length != 15 || !passesLuhn(n))) return false;
    }
    return true;
  }

  /// What the closed Colour line shows: the colour picked with its dot, or
  /// nothing.
  Widget _colourPicked() {
    final picked = _c['colour']!.text.trim();
    if (picked.isEmpty) return const SizedBox.shrink();
    return Flexible(
      key: const Key('purchase-colour-picked'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Swatch(name: picked),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              picked,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Forest.ink900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _colourField(Map<String, String> errors) => _PickField(
    fieldKey: 'colour',
    label: context.l10n.colour,
    help: context.l10n.helpColour,
    controller: _c['colour']!,
    error: errors['colour'],
    newHint: _newHint(_colours, 'colour'),
    matched: _colours.contains(_c['colour']!.text),
    values: _colours.values,
    swatches: true,
    example: _exampleFrom(_colours, 'Black'),
    onPicked: (v) => _pick('colour', v),
    createLabel: context.l10n.addAsNewColour,
    onCreate: (v) => _addToList(
      'colour',
      v,
      () => _settings.addOption(OptionKind.colours, v),
    ),
  );

  /// "Measured", beside a box that holds what the laptop read.
  Widget? _mark(String key) => _measured(key) ? const MeasuredMark() : null;

  /// What the laptop read, under a box that holds something else.
  Widget? _says(String key) {
    final read = _laptopRead[key];
    if (read == null || _measured(key)) return null;
    return LaptopSays(
      key: Key('laptop-says-$key'),
      value: read,
      onUse: () {
        _c[key]!.text = read;
        _recompute();
      },
    );
  }

  /// "Not sure", for a phone that cannot be looked at.
  Widget? _notSureChip(String field) => !_untestable
      ? null
      : NotSureChip(
          key: Key('$field-not-sure'),
          selected: _notSure.contains(field) && _c[field]!.text.trim().isEmpty,
          onChanged: (on) {
            setState(() => on ? _notSure.add(field) : _notSure.remove(field));
            if (on) _c[field]!.clear();
            _recompute();
          },
        );

  int _soldBefore(String phone) {
    final number = normalizePhone(phone);
    if (number.isEmpty) return 0;
    return context
        .read<SecondHandRepository>()
        .devices
        .where(
          (d) =>
              d.id != widget.existing?.id &&
              normalizePhone(d.sellerPhone) == number,
        )
        .length;
  }

  // ── Step 3: condition and grade ────────────────────────────────────────
  List<Widget> _conditionStep(
    Map<String, String> errors,
    SecondHandDevice device,
  ) {
    final theme = Theme.of(context);
    final brand = device.brand;
    final checklist = checklistFor(brand);
    final grade = gradeFrom(_answers, checklist: checklist);
    final shown = _gradeOverride ?? grade.grade;

    // What the checkup answers: one closed line per part of the phone, in
    // the board's order. What only a person can see is under it, open.
    final lines = <String, List<ConditionItem>>{};
    for (final item in checklist.where(_byCheckup)) {
      lines.putIfAbsent(item.category, () => []).add(item);
    }
    final order = [
      for (final c in _kLineOrder)
        if (lines.containsKey(c)) c,
      for (final c in lines.keys)
        if (!_kLineOrder.contains(c)) c,
    ];
    // What it could not do comes first, then the checks that are always for
    // a person.
    final byHand = [
      for (final i in checklist)
        if (!_byCheckup(i) && kConditionParts.containsKey(i.key)) i,
      for (final i in checklist)
        if (!_byCheckup(i) && !kConditionParts.containsKey(i.key)) i,
    ];
    // A phone being edited, or a line with an answer kept, has been looked
    // at.
    final scanned = _checkup != null;
    int left(String line) => scanned
        ? lines[line]!.where((i) => !_answers.containsKey(i.key)).length
        : 0;
    final seen = {
      if (scanned)
        for (final c in order)
          if (left(c) == 0) c,
      if (!scanned) ..._seenLines,
      for (final c in order)
        if (!scanned &&
            (widget.existing != null ||
                lines[c]!.any((i) => _answers.containsKey(i.key))))
          c,
    };
    final open = _openLine;

    void close(String line, {required bool allFine}) {
      setState(() {
        if (allFine) {
          // The same as tapping Works (or No) on each check of the line.
          for (final i in lines[line]!) {
            if (!_answers.containsKey(i.key)) _byHand.add(i.key);
            _answers[i.key] = true;
          }
          _gradeOverride = null;
        }
        _seenLines.add(line);
        final at = order.indexOf(line);
        _openLine = order
            .skip(at + 1)
            .where(
              (c) => !seen.contains(c) && (scanned || !_seenLines.contains(c)),
            )
            .firstOrNull;
      });
      if (allFine) _recompute();
    }

    Widget tile(ConditionItem item) => _CheckTile(
      item: item,
      label: checklistLabel(context, item.key, item.label),
      passed: scanned && !_answers.containsKey(item.key)
          ? null
          : passed(item, _answers),
      note: _faultOverruled(item.key)
          ? context.l10n.ckBroken(
              phonePartLabel(context, kConditionParts[item.key]!),
            )
          : null,
      onChanged: (ok) {
        // A check was changed, so the letter follows the checks again. A
        // grade picked by hand used to stay put and the checks seemed to do
        // nothing; pick the letter again after the checks if it should be
        // different.
        setState(() {
          _answers[item.key] = ok;
          _byHand.add(item.key);
          _gradeOverride = null;
        });
        _recompute();
      },
    );

    Widget checkLine(String line) {
      final items = lines[line]!;
      final bad = items.where((i) => !passed(i, _answers)).length;
      final isOpen = open == line;
      return _CheckLine(
        line: line,
        first: line == order.first,
        name: checklistCategoryLabel(context, line),
        open: isOpen,
        bad: bad,
        seen: seen.contains(line),
        count: scanned ? left(line) : items.length,
        waiting: scanned,
        onToggle: () => setState(() {
          if (isOpen) {
            _seenLines.add(line);
            _openLine = null;
          } else {
            if (open != null) _seenLines.add(open);
            _openLine = line;
          }
        }),
        onFine: () => close(line, allFine: bad == 0),
        children: [
          for (final (n, item) in items.indexed) ...[
            if (n > 0) Divider(height: 1, color: context.look.line),
            tile(item),
          ],
        ],
      );
    }

    return [
      _StepTitle(
        icon: SolarIconsOutline.clipboardCheck,
        title: context.l10n.wizConditionTitle,
      ),
      const SizedBox(height: 12),
      KeyedSubtree(
        key: const Key('purchase-grade'),
        child: _GradePicker(
          shown: shown,
          manual: _gradeOverride != null,
          faults: grade.faults,
          onPick: (g) {
            // Tapping the letter already chosen by hand gives it back to the
            // checklist.
            setState(
              () => _gradeOverride =
                  _gradeOverride == g ||
                      (_gradeOverride == null && g == grade.grade)
                  ? null
                  : g,
            );
            _recompute();
          },
        ),
      ),
      const SizedBox(height: 12),
      // Battery health is the number buyers ask about first, so it is asked
      // here, as a number, rather than as a pass/fail check.
      _Panel([
        _field(
          'batteryHealth',
          context.l10n.batteryHealthLabel,
          context.l10n.batteryHealthHelp,
          errors,
          keyboard: TextInputType.number,
          // As the board: a battery at the start, % at the end, the example
          // greyed inside the box.
          icon: SolarIconsOutline.batteryHalf,
          suffix: '%',
          example: context.l10n.batteryHealthHint,
        ),
      ]),
      const SizedBox(height: 12),
      // Staff open the phone to check it: the lock first (owner,
      // 2026-12-28). The repair form's pieces, with the four locks asked for.
      const _PartLine(),
      _lockPanel(),
      const _PartLine(),
      if (_c['brand']!.text.trim().isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            context.l10n.checklistNeedsBrand,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      _Panel([
        // A phone that cannot be tested has no checkup to come from.
        _StepTitle(
          icon: _untestable
              ? SolarIconsOutline.smartphone
              : SolarIconsOutline.qrCode,
          title: _untestable ? context.l10n.checkThePhone : context.l10n.ckFrom,
        ),
        const SizedBox(height: 10),
        // A phone that cannot be tested cannot show a code either.
        if (!_untestable) ...[
          CheckupCard(
            checkup: _checkup,
            counts: [
              if (_checkup != null) ...[
                context.l10n.ckPassed(
                  _fromCheckup.where((k) => _answers[k] == true).length,
                ),
                if (checklist.where((i) => !passed(i, _answers)).length
                    case final bad when bad > 0)
                  context.l10n.notWorkingCount(bad),
                if (_checksLeft().length case final n when n > 0)
                  context.l10n.ckByHandCount(n),
              ],
            ],
            onScan: _scanCheckup,
          ),
          const SizedBox(height: 12),
        ],
        if (order.isNotEmpty)
          _ListCard(children: [for (final line in order) checkLine(line)]),
      ]),
      const _PartLine(),
      _Panel([
        _StepTitle(
          icon: SolarIconsOutline.checklistMinimalistic,
          title: context.l10n.ckByHand,
        ),
        const SizedBox(height: 10),
        _ListCard(
          key: const Key('check-hand'),
          children: [
            for (final (n, item) in byHand.indexed) ...[
              if (n > 0)
                Divider(
                  height: 1,
                  indent: 14,
                  endIndent: 14,
                  color: context.look.line,
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: tile(item),
              ),
            ],
            _HandEnd(
              bad: byHand.where((i) => !passed(i, _answers)).length,
              left: byHand.where((i) => !_answers.containsKey(i.key)).length,
              onFine: () {
                // Only what nobody answered: a fault that was tapped stays.
                setState(() {
                  for (final i in byHand) {
                    if (_answers.containsKey(i.key)) continue;
                    _answers[i.key] = true;
                    _byHand.add(i.key);
                  }
                });
                _recompute();
              },
            ),
          ],
        ),
      ]),
      const _PartLine(),
      _Panel([
        // A plain heading: the field under it already has this "?", the
        // same words, so a second one here was a repeat.
        _StepTitle(
          icon: SolarIconsOutline.notes,
          title: context.l10n.notesFeatures,
        ),
        const SizedBox(height: 10),
        if (shown == kGradeA) ...[
          _DateField(
            fieldKey: kWarrantyExpiry,
            label: context.l10n.warrantyExpiry,
            controller: _c[kWarrantyExpiry]!,
            optional: true,
          ),
          _field(
            kAccessories,
            context.l10n.accessoriesIncluded,
            context.l10n.helpGradeDetails,
            errors,
          ),
          // The shop's own list under the box, as RAM and storage have: a tap
          // puts one in the box, another tap takes it out. More than one.
          ToggleRow(
            values: _accessoryList.values,
            picked: {
              for (final v in _accessoryList.values)
                if (_accessoryParts.any(
                  (p) => normalizeOption(p) == normalizeOption(v),
                ))
                  v,
            },
            keyPrefix: 'purchase-accessory',
            // The accessories box above is the find box.
            typed: _accessoryTyped(_accessoryList),
            findBox: false,
            onToggle: (v, on) => _pick(kAccessories, _accessoriesWith(v, on)),
            onAdd: (v) {
              // Commas part one accessory from the next in the box.
              final name = v.replaceAll(',', ' ').trim();
              if (name.isEmpty) return;
              _addToList(
                kAccessories,
                _accessoriesWith(name, true),
                () => _settings.addOption(OptionKind.accessories, name),
              );
            },
          ),
        ] else
          _field(
            kConditionDescription,
            switch (shown) {
              kGradeB => context.l10n.describeWear,
              kGradeC => context.l10n.describeCondition,
              _ => context.l10n.describeDamage,
            },
            context.l10n.helpGradeDetails,
            errors,
            lines: 2,
          ),
        _field(
          'notes',
          context.l10n.notes,
          context.l10n.helpNotes,
          errors,
          lines: 2,
        ),
      ]),
    ];
  }

  // ── Step 4: the money ──────────────────────────────────────────────────
  List<Widget> _priceStep(Map<String, String> errors, SecondHandDevice device) {
    return [
      _StepTitle(icon: SolarIconsOutline.wallet, title: context.l10n.money),
      const SizedBox(height: 12),
      // Live, with the repairs in it — the reason to cost repairs here. At
      // the top, so the figure moves under the thumb as the prices are typed
      // (Buy step 4 board, 2026-12-08).
      // Board "Money costs B", Colour 1 (owner, 2026-12-21): the repairs
      // and other costs sit in the profit card, as the sum that makes the
      // profit. Still at the top of the step (owner, 2026-12-15).
      _costCard(device, errors),
      // Nothing to ask under it when staff edit a phone.
      if (_seeCost(context) || widget.existing == null)
        _MoneyQuestion(SolarIconsOutline.banknote2, context.l10n.buyWhatPaid),
      _Panel([
        // Staff without "see cost and profit": the price paid is asked only
        // on a new purchase (they are paying it); an edit hides it, and the
        // profit line is never shown to them (report 2, #1).
        if (_seeCost(context))
          _field(
            'purchasePrice',
            context.l10n.paidToSeller,
            context.l10n.helpPaid,
            errors,
            keyboard: TextInputType.number,
            money: true,
            required: true,
          ),
        // An advance now and the rest later: only what was handed over, in
        // one box right under the price (owner, 2026-12-29). Empty until
        // typed; "All" puts the whole price in.
        if (widget.existing == null) ...[
          if (!_split)
            _field(
              'paidNow',
              context.l10n.paidNowPartLabel,
              context.l10n.paidNowPartHelp,
              errors,
              keyboard: TextInputType.number,
              money: true,
              required: true,
              action: asAmount(_c['purchasePrice']!.text) <= 0
                  ? null
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: FillAllAction(
                          key: const Key('purchase-paid-all'),
                          amount: asAmount(_c['purchasePrice']!.text),
                          controller: _c['paidNow']!,
                          onFilled: _recompute,
                        ),
                      ),
                    ),
            ),
          if (asAmount(_c['purchasePrice']!.text) - _paidNow > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                context.l10n.balanceToSeller(
                  rupees(asAmount(_c['purchasePrice']!.text) - _paidNow),
                ),
                key: const Key('purchase-balance'),
                style: TextStyle(
                  color: context.shopColors.wait,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          // Nothing is picked for them (owner, 2026-12-24). Card too
          // (owner, 2026-12-22); Split stays cash and UPI.
          FieldLabel(context.l10n.wizHow, required: true),
          const SizedBox(height: 8),
          _PayTiles(
            key: const Key('purchase-pay-method'),
            picked: _payMethod,
            onPicked: (m) {
              // Two boxes to fill: a small form over this one.
              if (m == kSplitWay) {
                unawaited(_editSplit());
                return;
              }
              setState(() => _payMethod = m);
              _recompute();
            },
          ),
          if (errors['payMethod'] case final e?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _ErrorText(e),
            ),
          if (_split) ...[
            const SizedBox(height: 10),
            _SmallFormLine(
              key: const Key('purchase-split'),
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
              error: errors['paidNow'],
              onTap: _editSplit,
            ),
          ],
        ],
      ]),
      // Staff set no selling price, so they are not asked (21 Dec).
      if (isShopAdmin(context))
        _MoneyQuestion(SolarIconsOutline.tagPrice, context.l10n.buyWhatSell),
      // The shop's own memory of this model's prices, just above the selling
      // price (board BuyFive-1).
      Builder(
        builder: (context) {
          final h = priceHistoryFor(
            context.read<SecondHandRepository>().devices,
            brand: device.brand,
            model: device.model,
            excludeId: widget.existing?.id,
          );
          if (h == null) return const SizedBox.shrink();
          final paid = h.paidLow == h.paidHigh
              ? rupees(h.paidLow)
              : '${rupees(h.paidLow)}–${rupees(h.paidHigh)}';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DefaultTextStyle.merge(
              key: const Key('price-history'),
              style: TextStyle(fontSize: 12.5, color: context.look.inkMuted),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.pricePaidBefore(h.bought, paid)),
                  if (h.soldAverage != null)
                    Text(
                      context.l10n.priceSoldBefore(
                        h.sold,
                        rupees(h.soldAverage),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
      _Panel([
        // Only an admin sets the selling price, and may leave it for later:
        // with none the phone waits and cannot be sold (owner, 2026-12-21).
        // Staff never see the box; on their edit it keeps what is stored.
        if (isShopAdmin(context)) ...[
          _field(
            'askingPrice',
            context.l10n.fieldAskingPrice,
            context.l10n.helpAsking,
            errors,
            keyboard: TextInputType.number,
            money: true,
            hint: context.l10n.askingPriceLater,
          ),
          const SizedBox(height: 14),
        ],
      ]),
      // The rest of the step as one tidy list.
      _ListCard(
        children: [
          _DateTile(
            label: context.l10n.purchaseDate,
            help: context.l10n.helpPurchaseDate,
            value: _purchasedAt,
            error: errors['purchasedAt'],
            onChanged: (d) {
              setState(() => _purchasedAt = d);
              _recompute();
            },
          ),
          Divider(height: 1, color: context.look.line),
          // A walk-in seller has no supplier, so the line stays closed until
          // it is tapped, or there is a problem with it.
          _FoldLine(
            lineKey: 'purchase-supplier-line',
            label: context.l10n.supplier,
            value: _c['supplier']!.text.trim().isEmpty
                ? context.l10n.walkInSeller
                : _c['supplier']!.text.trim(),
            open: _supplierOpen || errors.containsKey('supplier'),
            onToggle: () => setState(() => _supplierOpen = !_supplierOpen),
            child: _PickField(
              fieldKey: 'supplier',
              label: context.l10n.fieldSupplier,
              help: context.l10n.helpSupplier,
              controller: _c['supplier']!,
              error: errors['supplier'],
              newHint: _newHint(_suppliers, 'supplier'),
              matched: _suppliers.contains(_c['supplier']!.text),
              values: _suppliers.values,
              example: _exampleFrom(_suppliers, 'Local market'),
              onPicked: (v) => _pick('supplier', v),
              createLabel: context.l10n.addAsNewSupplier,
              onCreate: (v) => _addToList(
                'supplier',
                v,
                () => _settings.addOption(OptionKind.suppliers, v),
              ),
            ),
          ),
          // Out of the fold, so it is seen on the Money step.
          // Already on the bench: its job is in Repairs, not a switch here.
          if (widget.existing?.isBeingRepaired != true) ...[
            Divider(height: 1, color: context.look.line),
            _HelpSwitch(
              value: _sendToBench,
              title: context.l10n.stillOnTheBench,
              // Turned on, it says what comes next (owner, 2026-12-15).
              note: _sendToBench ? context.l10n.benchNext : null,
              help: context.l10n.helpBench,
              onChanged: (v) {
                setState(() => _sendToBench = v);
                _recompute();
              },
            ),
          ],
        ],
      ),
      if (_result.hasWarnings) PlainNotes(_result.warnings.values),
    ];
  }

  // ── Step 5: photos ─────────────────────────────────────────────────────
  //
  // Last, as on the counter: the phone has been handled and checked, and the
  // photos show it as it was bought. Only the front is required.
  List<Widget> _photosStep(Map<String, String> errors) {
    final slotLabels = [
      context.l10n.photoSlotFront,
      context.l10n.photoSlotBack,
      context.l10n.photoSlotLeft,
      context.l10n.photoSlotRight,
      context.l10n.photoSlotTopBottom,
      context.l10n.photoSlotExtra,
    ];
    return [
      _StepTitle(
        icon: SolarIconsOutline.camera,
        title: context.l10n.wizPhotosHeading,
        help: context.l10n.helpPhotos,
      ),
      // How far along, and which one is a must (board Buy-5).
      Text(
        context.l10n.wizPhotosTaken(
          _photos.where((p) => p.isNotEmpty).length,
          _photos.length,
        ),
        style: const TextStyle(fontSize: 12.5, color: Forest.ink600),
      ),
      const SizedBox(height: 12),
      _PhotoGrid(
        prefix: 'photo',
        nextCard: true,
        across: 3,
        keys: kPhotoSlots,
        labels: slotLabels,
        values: _photos,
        required: const {0},
        errorAt: errors.containsKey('photos') ? 0 : null,
        pick: _photoPicker(),
        pickMany: _photosPicker(),
        shoot: _shotsTaker(),
        onChanged: (i, v) {
          setState(() => _photos[i] = v);
          _recompute();
        },
      ),
      if (errors.containsKey('photos'))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _ErrorText(errors['photos']!),
        ),
    ];
  }

  /// The shop's own purchase declaration, when it wrote one in Settings.
  List<String>? _customPurchaseTerms() {
    try {
      return context
          .read<SettingsRepository>()
          .settings
          .printDetails
          .purchaseTerms;
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The declaration read to the seller, the ID check and the signature —
  /// its own step, last, once the price is agreed.
  List<Widget> _signStep(Map<String, String> errors) => [
    // Last, as on the counter: the price is agreed, so the declaration's
    // "the amount stated above" means something when it is read out.
    _Declaration(
      // What the shop set in Settings (read out as it will print), else the
      // standard declaration in the app's language.
      terms:
          _customPurchaseTerms() ??
          [
            context.l10n.purchaseTerm1,
            context.l10n.purchaseTerm2,
            context.l10n.purchaseTerm3,
            context.l10n.purchaseTerm4,
            context.l10n.purchaseTerm5,
            context.l10n.purchaseTerm6,
            context.l10n.purchaseTerm7,
            context.l10n.purchaseTerm8,
            context.l10n.purchaseTerm9,
          ],
      showAll: _allTerms,
      onShowAll: () => setState(() => _allTerms = !_allTerms),
      agreed: _agreedAt != null,
      idVerified: _idVerified,
      signature: _signature,
      signatureError: errors['sellerSignature'],
      onAgreed: (v) {
        setState(() => _agreedAt = v ? DateTime.now() : null);
        _recompute();
      },
      onIdVerified: (v) {
        setState(() {
          if (v && !_idPhotosComplete) {
            // No ticking "I checked their ID" with no ID to show for it:
            // the two photos are asked for, here.
            _askIdPhotos = true;
            _idVerified = false;
          } else {
            _idVerified = v;
          }
        });
        _recompute();
      },
      idPhotos:
          _askIdPhotos ||
              _idFromEarlier != null ||
              _idFromCustomer ||
              _idCards.any((p) => p.isNotEmpty) ||
              _extraIds.isNotEmpty ||
              errors.containsKey('sellerIdVerified')
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_idPhotosComplete)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ErrorText(context.l10n.idPhotosFirst),
                  ),
                if (_idFromEarlier != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      context.l10n.idFromEarlier(formatDay(_idFromEarlier!)),
                      key: const Key('idcard-from-earlier'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (_idFromEarlier == null && _idFromCustomer)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      context.l10n.phonesIdFromCustomer,
                      key: const Key('idcard-from-customer'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                _PhotoGrid(
                  across: 3,
                  prefix: 'idcard',
                  // A third box fills the row; it can stay empty (owner,
                  // 2026-12-22).
                  keys: const ['front', 'back', 'more'],
                  labels: [
                    context.l10n.idCardFront,
                    context.l10n.idCardBack,
                    context.l10n.idCardMore,
                  ],
                  values: _idCards,
                  required: const {0, 1},
                  pick: _photoPicker(),
                  pickMany: _photosPicker(),
                  // More chosen than the card has sides go to the extra IDs.
                  extraRoom: _extraIdRoom,
                  onExtra: _addExtraIdPhoto,
                  shoot: _shotsTaker(),
                  onChanged: (i, v) {
                    setState(() {
                      _idCards[i] = v;
                      _idFromEarlier = null;
                      _idFromCustomer = false;
                      _untickIdWithoutPhotos();
                    });
                    _recompute();
                  },
                ),
                ..._extraIdRows(errors),
              ],
            )
          : null,
      onSigned: (dataUrl) {
        setState(() => _signature = dataUrl);
        _recompute();
      },
    ),
  ];

  /// Take or choose a real photo, when this build can upload one. Null when
  /// it cannot, and the tile records that the photo was taken instead.
  /// After the first ID: up to [kMaxExtraIds] more, each its type and a
  /// photo (fix prompt 108, B5). Every photo is counted in the shop's
  /// month like any other.
  List<Widget> _extraIdRows(Map<String, String> errors) => [
    for (var i = 0; i < _extraIds.length; i++) ...[
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.extraIdTitle(i + 2),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          IconButton(
            key: Key('extra-id-remove-$i'),
            tooltip: context.l10n.remove,
            icon: const Icon(SolarIconsOutline.closeCircle),
            onPressed: () {
              setState(() => _extraIds.removeAt(i));
              _recompute();
            },
          ),
        ],
      ),
      ChoiceRow<String>(
        key: Key('extra-id-type-$i'),
        values: kIdTypes,
        selected: _extraIds[i].type.isEmpty ? null : _extraIds[i].type,
        labelOf: (t) => shopValue(context, t),
        keyOf: (t) => Key('extra-id-$i-$t'),
        onPicked: (t) {
          setState(() => _extraIds[i] = _extraIds[i].copyWith(type: t));
          _recompute();
        },
      ),
      const SizedBox(height: 6),
      _PhotoGrid(
        prefix: 'extra-id-$i',
        keys: const ['photo'],
        labels: [context.l10n.extraIdPhoto],
        values: [_extraIds[i].photo],
        required: const {0},
        // Camera or gallery, as the card's sides; several from the gallery
        // fill the other extra IDs too.
        pick: _photoPicker(),
        pickMany: _photosPicker(),
        extraRoom: _extraIdRoom - 1,
        onExtra: _addExtraIdPhoto,
        onChanged: (_, v) {
          setState(() => _extraIds[i] = _extraIds[i].copyWith(photo: v));
          _recompute();
        },
      ),
    ],
    if (errors['sellerExtraIds'] != null)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: _ErrorText(errors['sellerExtraIds']!),
      ),
    if (_idPhotosComplete && _extraIds.length < kMaxExtraIds)
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: AddAnotherButton(
          key: const Key('add-extra-id'),
          label: context.l10n.addAnotherId,
          quiet: true,
          onPressed: () {
            setState(() => _extraIds.add(const ExtraId()));
            _recompute();
          },
        ),
      ),
  ];

  /// Room for photos of more IDs: the extra IDs still without a photo, and
  /// those not added yet.
  int get _extraIdRoom {
    final more = kMaxExtraIds - _extraIds.length;
    return _extraIds.where((e) => e.photo.isEmpty).length +
        (more > 0 ? more : 0);
  }

  /// A photo chosen with the ID card's, past its two sides: the next extra
  /// ID without a photo, or a new one (its type is picked after).
  void _addExtraIdPhoto(String url) {
    if (!mounted) return;
    setState(() {
      final empty = _extraIds.indexWhere((e) => e.photo.isEmpty);
      if (empty >= 0) {
        _extraIds[empty] = _extraIds[empty].copyWith(photo: url);
      } else if (_extraIds.length < kMaxExtraIds) {
        _extraIds.add(ExtraId(photo: url));
      }
    });
    _recompute();
  }

  _PhotoTaker? _photoPicker() {
    final uploader = _maybe<PhotoUploader>(context);
    if (uploader == null || !uploader.isConfigured) return null;
    return (onProgress, {camera}) async {
      final messenger = ScaffoldMessenger.of(context);
      final lang = Localizations.localeOf(context).languageCode;
      final l10n = context.l10n;
      // Asked here unless the grid already knows (a live photo of the
      // seller is the camera, never the gallery).
      camera ??= await pickPhotoSource(context);
      if (camera == null) return null;
      try {
        final url = await uploader.pickAndUpload(
          camera: camera,
          onProgress: onProgress,
        );
        if (url != null) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.photoSaved)));
        }
        return url;
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
        );
        return null;
      }
    };
  }

  /// The app's own camera, kept open for several slots, when this build can
  /// upload; null otherwise, and slots take one photo at a time.
  _ShotsTaker? _shotsTaker() {
    final uploader = _maybe<PhotoUploader>(context);
    if (uploader == null || !uploader.isConfigured || !uploader.shootsInARow) {
      return null;
    }
    return ({
      required List<String> labels,
      required List<ShotGuide> guides,
      required Set<int> liveOnly,
      required void Function(int index) onStart,
      required PhotoProgress onProgress,
      required void Function(int index, String url) onEach,
    }) async {
      final messenger = ScaffoldMessenger.of(context);
      final lang = Localizations.localeOf(context).languageCode;
      final l10n = context.l10n;
      try {
        final sent = await shootAndSend(
          context,
          uploader,
          labels: labels,
          guides: guides,
          liveOnly: liveOnly,
          onStart: onStart,
          onProgress: onProgress,
          onEach: onEach,
        );
        if (sent != null && sent > 0) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                sent == 1 ? l10n.photoSaved : l10n.photosSaved(sent),
              ),
            ),
          );
        }
        return sent;
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
        );
        return 0;
      }
    };
  }

  /// Several photos from the gallery for a grid's empty places, sent one
  /// after another; says how it went.
  _PhotosTaker? _photosPicker() {
    final uploader = _maybe<PhotoUploader>(context);
    if (uploader == null || !uploader.isConfigured) return null;
    return ({
      required int limit,
      required PhotoCount onCount,
      required PhotoProgress onProgress,
      required void Function(String url) onEach,
    }) async {
      final messenger = ScaffoldMessenger.of(context);
      final lang = Localizations.localeOf(context).languageCode;
      final l10n = context.l10n;
      var saved = 0;
      var count = 0;
      try {
        count = await uploader.pickManyAndUpload(
          limit: limit,
          onCount: (number, total) {
            count = total;
            onCount(number, total);
          },
          onProgress: onProgress,
          onEach: (url) async {
            onEach(url);
            saved++;
          },
        );
        if (saved > 0) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                saved == 1 ? l10n.photoSaved : l10n.photosSaved(saved),
              ),
            ),
          );
        }
      } catch (e) {
        final reason = ruleTextIn(lang, plainError(e));
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              saved > 0 ? l10n.photosSavedSome(saved, count, reason) : reason,
            ),
          ),
        );
      }
    };
  }

  void _toggleMore(int step) => setState(
    () => _open.contains(step) ? _open.remove(step) : _open.add(step),
  );

  ShopSettings get _shopSettings =>
      context.watch<SettingsRepository>().settings;

  OptionSet get _brands => _shopSettings.list(OptionKind.brands);
  OptionSet get _models => _shopSettings.modelsFor(_c['brand']!.text);
  OptionSet get _colours => _shopSettings.list(OptionKind.colours);
  OptionSet get _suppliers => _shopSettings.list(OptionKind.suppliers);

  /// A shop made before RAM and storage were lists has no such field in its
  /// settings yet, so it is offered the counter app's own list until its
  /// first save files one.
  OptionSet get _ram => _orDefault(OptionKind.ram, kDefaultRam);
  OptionSet get _rom => _orDefault(OptionKind.rom, kDefaultRom);

  OptionSet get _accessoryList => _shopSettings.list(OptionKind.accessories);

  /// The word being typed after the last comma in the accessories box,
  /// which narrows the row under it (R-12, owner 2026-12-21: one box, not a
  /// second find box). A word already on [list] narrows nothing.
  String _accessoryTyped(OptionSet list) {
    final text = _c[kAccessories]!.text;
    final last = text.split(',').last.trim();
    if (last.isEmpty) return '';
    final key = normalizeOption(last);
    return list.values.any((v) => normalizeOption(v) == key) ? '' : last;
  }

  /// What the accessories box holds, one by one.
  List<String> get _accessoryParts => [
    for (final p in _c[kAccessories]!.text.split(','))
      if (p.trim().isNotEmpty) p.trim(),
  ];

  /// The box's words with [value] in or out; anything typed by hand stays.
  String _accessoriesWith(String value, bool on) {
    // Picked while the start of it was typed ("cha" for Charger): the pick
    // takes its place. Any other word typed by hand stays.
    // read, not watch: this runs from a tap, outside a build.
    final list = context.read<SettingsRepository>().settings.list(
      OptionKind.accessories,
    );
    final half = on ? _accessoryTyped(list) : '';
    final parts =
        half.isEmpty ||
            !normalizeOption(value).startsWith(normalizeOption(half))
        ? _accessoryParts
        : _accessoryParts.sublist(0, _accessoryParts.length - 1);
    final rest = parts.where(
      (p) => normalizeOption(p) != normalizeOption(value),
    );
    return [...rest, if (on) value].join(', ');
  }

  OptionSet _orDefault(OptionKind kind, List<String> fallback) {
    final list = _shopSettings.list(kind);
    return list.isEmpty ? OptionSet(fallback) : list;
  }

  /// "New — will be added to your list" under a field holding something the
  /// shop has not seen, so nobody wonders whether they spelled it wrong.
  String? _newHint(OptionSet list, String key) =>
      list.isNew(_c[key]!.text) ? context.l10n.newToShopList : null;

  String _exampleFrom(OptionSet list, String fallback) =>
      list.isEmpty ? fallback : list.values.first;

  SettingsRepository get _settings => context.read<SettingsRepository>();

  /// "+ Add … as a new brand": it goes into the shop's list now, so it is
  /// there to pick next time — and into the field.
  ///
  /// A failed write does not lose what was typed: the field keeps it, and
  /// the save files it as it always has.
  Future<void> _addToList(
    String key,
    String value,
    Future<OptionWriteResult> Function() write,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    final result = await write();
    if (!mounted) return;
    _pick(key, value);
    if (!result.ok) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            l10n.couldNotAddToList(ruleText(context, result.error!)),
          ),
        ),
      );
    }
  }

  Widget _imeiCard() => ImeiScanCard(
    status: _imeiScan,
    onImei: (first, second) {
      _c['imei']!.text = first;
      if (second != null) _c['imei2']!.text = second;
      _recompute();
    },
    onFill: (brand, model) {
      if (brand != null) _pick('brand', brand);
      if (model != null) _pick('model', model);
    },
    brand: () => _c['brand']!.text,
    model: () => _c['model']!.text,
    // Read, not watched: asked after a scan, not while drawing (B-3).
    shopBrands: () => context
        .read<SettingsRepository>()
        .settings
        .list(OptionKind.brands)
        .values,
  );

  /// Brand and model for a scanned IMEI, into empty boxes only: the shop's
  /// own records first (a phone it had or fixed before), then the model
  /// table.
  Future<void> _fillModelFor(String imei) async {
    var repairs = const <ServiceOrder>[];
    try {
      repairs = context.read<ServiceRepository>().orders;
    } on ProviderNotFoundException {
      // Pumped without repairs: the phones still answer.
    }
    final known = shopModelFor(
      findInShop(
        imei,
        devices: context.read<SecondHandRepository>().devices,
        repairs: repairs,
      ),
    );
    if (known != null) {
      if (_c['brand']!.text.trim().isEmpty && known.brand.isNotEmpty) {
        _pick('brand', known.brand);
      }
      if (_c['model']!.text.trim().isEmpty && known.model.isNotEmpty) {
        _pick('model', known.model);
      }
      return;
    }
    TacRegistry tacs;
    try {
      tacs = context.read<TacRegistry>();
    } on ProviderNotFoundException {
      return;
    }
    TacEntry? entry;
    try {
      entry = (await tacs.find(imei)).entry;
    } catch (_) {
      return;
    }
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
    if (fill.brand != null) _pick('brand', fill.brand!);
    if (fill.model != null) _pick('model', fill.model!);
  }

  void _pick(String key, String value) {
    // read, not watch: this runs from a tap, outside a build.
    final lists = context.read<SettingsRepository>().settings;
    final oldModels = lists.modelsFor(_c['brand']!.text);
    _c[key]!.text = value;
    final model = _c['model']!.text;
    final newModels = lists.modelsFor(_c['brand']!.text);
    // Picking a different brand empties a model that belonged to the old one
    // — but not a model typed by hand, which may be the new brand's.
    if (key == 'brand' &&
        oldModels.contains(model) &&
        !newModels.contains(model)) {
      _c['model']!.clear();
    }
    _recompute();
  }

  String? _imeiHelp(String imei) {
    if (imei.isEmpty) return null;
    if (!looksLikeImei(imei)) return null;
    final tac = tacOf(imei);
    // The TAC is what the device database is keyed on, so a scan can prefill
    // brand and model instead of a dropdown of four hundred models.
    return 'TAC $tac${imei.length == 15 && !passesLuhn(imei) ? ' · check digit does not add up' : ''}';
  }

  /// Costs on this form: always for the owner; for staff only while buying
  /// (they enter what they pay), never on an edit unless allowed.
  bool _seeCost(BuildContext context) =>
      canSeeMargins(context) || widget.existing == null;

  /// One thing spent on the phone: what it was, how much, and Remove.
  /// The sum that makes the profit, one line each: selling price, paid to
  /// the seller, repairs and other costs, each cost under its line with
  /// Remove, and "Add" on the line itself; the profit bar at the bottom.
  /// Staff who may not see the profit get the same card with the repairs
  /// (and, on a new purchase, the other costs), and no sums.
  /// Room an (i) and an add button need after a name on the cost card.
  static const double _kAddRoom = 190;

  Widget _costCard(SecondHandDevice device, Map<String, String> errors) {
    final margins = canSeeMargins(context);
    final money = _seeCost(context);
    final costing = device.costing;
    final look = context.look;
    final labelStyle = TextStyle(fontSize: 14.5, color: look.inkMuted);
    // The widest name that has an add button after it.
    final nameWidth = [context.l10n.repairs, if (money) context.l10n.otherCosts]
        .map((t) {
          final painter = TextPainter(
            // In the font the card draws with, not the bare default.
            text: TextSpan(
              text: t,
              style: DefaultTextStyle.of(context).style.merge(labelStyle),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final w = painter.width;
          painter.dispose();
          return w;
        })
        .reduce((a, b) => a > b ? a : b)
        .ceilToDouble();
    Widget line(
      String label, {
      num? amount,
      bool minus = true,
      String? help,
      Widget? add,
      Key? key,
    }) => Padding(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final name = Text(label, style: labelStyle);
                final helpButton = help == null
                    ? null
                    : HelpButton(title: label, body: help, size: 18);
                // The names before an add button take the same width, so
                // the (i) and the add buttons line up (owner, 2026-12-21).
                // Long words (Tamil, Hindi) on a narrow phone put "Add"
                // under the name instead, never past the edge.
                if (add != null && box.maxWidth >= nameWidth + _kAddRoom) {
                  return Row(
                    children: [
                      SizedBox(
                        width: nameWidth,
                        child: Text(
                          label,
                          style: labelStyle,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                      ?helpButton,
                      // Never past the edge: a little smaller instead.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: add,
                        ),
                      ),
                    ],
                  );
                }
                return Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [name, ?helpButton, ?add],
                );
              },
            ),
          ),
          if (amount != null)
            Text(
              '${minus ? '− ' : ''}${rupees(amount)}',
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Forest.ink900,
              ),
            ),
        ],
      ),
    );
    Widget addButton(String key, String label, VoidCallback onTap) =>
        TextButton.icon(
          key: Key(key),
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: look.accentInk,
            backgroundColor: Colors.transparent,
            side: BorderSide.none,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(0, 44),
          ),
          icon: const Icon(SolarIconsOutline.addCircle, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
    return Material(
      key: const Key('purchase-cost-card'),
      color: Forest.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: look.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (margins) ...[
                  line(
                    context.l10n.fieldAskingPrice,
                    amount: costing.askingPrice,
                    minus: false,
                  ),
                  line(
                    context.l10n.paidToSeller,
                    amount: costing.purchasePrice,
                  ),
                ],
                // Costed here, not as a service order: a service order
                // assumes a customer owes money, which lands this in Due
                // Payments as a debt and in Reports as revenue nobody paid.
                line(
                  context.l10n.repairs,
                  key: const Key('purchase-repairs-line'),
                  amount: money ? costing.repairTotal : null,
                  help: context.l10n.helpRepairs,
                  add: addButton(
                    'purchase-add-repair',
                    context.l10n.addARepair,
                    _addRepair,
                  ),
                ),
                for (final r in _repairs)
                  _costRow(
                    r,
                    name: r.description,
                    onRemove: () => _repairs.remove(r),
                  ),
                if (errors.containsKey('repairs'))
                  _ErrorText(errors['repairs']!),
                if (money) ...[
                  line(
                    context.l10n.otherCosts,
                    key: const Key('purchase-costs-line'),
                    amount: costing.otherCost,
                    help: context.l10n.helpOtherCost,
                    add: addButton(
                      'purchase-add-cost',
                      context.l10n.addACost,
                      _addOtherCost,
                    ),
                  ),
                  for (final c in _otherCosts)
                    _costRow(
                      c,
                      name: c.description.isEmpty
                          ? context.l10n.otherCosts
                          : c.description,
                      onRemove: () => _otherCosts.remove(c),
                    ),
                ],
              ],
            ),
          ),
          if (margins)
            KeyedSubtree(
              key: const Key('purchase-profit'),
              child: _ProfitLine(costing: costing, inCard: true),
            ),
        ],
      ),
    );
  }

  Widget _costRow(
    RepairCost cost, {
    required String name,
    required VoidCallback onRemove,
  }) => ListTile(
    dense: true,
    contentPadding: const EdgeInsetsDirectional.only(start: 14),
    visualDensity: VisualDensity.compact,
    title: Text(name),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_seeCost(context))
          Text(
            rupees(cost.amount),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        Tooltip(
          message: context.l10n.remove,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: context.shopColors.stop,
              backgroundColor: Colors.transparent,
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            icon: const Icon(SolarIconsOutline.trashBinMinimalistic, size: 18),
            label: Text(context.l10n.remove),
            onPressed: () {
              setState(onRemove);
              _recompute();
            },
          ),
        ),
      ],
    ),
  );

  Future<void> _addOtherCost() async {
    final picked = await showInputSheet<(RepairCost, bool)>(
      context: context,
      builder: (_) => _OtherCostDialog(
        buyPrice: asAmount(_c['purchasePrice']!.text),
        canPrice: _canAddToPrice,
      ),
    );
    if (picked == null || !mounted) return;
    final (cost, addToPrice) = picked;
    setState(() => _otherCosts.add(cost));
    _addToSellingPrice(cost.amount, addToPrice);
    _recompute();
  }

  Future<void> _addRepair() async {
    final picked = await showInputSheet<(RepairCost, bool)>(
      context: context,
      builder: (_) => _RepairDialog(
        buyPrice: asAmount(_c['purchasePrice']!.text),
        canPrice: _canAddToPrice,
        // What the Condition step (and "does it work") already found, less
        // what a repair line here already names: not picked a second time.
        found: complaintsFromPurchase(_asDevice()),
      ),
    );
    if (picked == null || !mounted) return;
    final (repair, addToPrice) = picked;
    setState(() => _repairs.add(repair));
    _addToSellingPrice(repair.amount, addToPrice);
    _recompute();
  }

  /// "Add it to the selling price" is offered to an admin, and only once
  /// there is a selling price to add to: with none, the cost alone would
  /// become the price (bug review 2026-12-23, #27). The same as the phone
  /// page's Repair done screen, which offers it only on a priced phone.
  bool get _canAddToPrice =>
      isShopAdmin(context, listen: false) &&
      asAmount(_c['askingPrice']!.text) > 0;

  /// "Add it to the selling price" was ticked: the selling price box goes
  /// up by the cost.
  void _addToSellingPrice(num cost, bool add) {
    if (!add || !_canAddToPrice) return;
    final box = _c['askingPrice']!;
    final now = asAmount(box.text);
    box.text = '${priceWithCost(now, cost, add: true)}';
  }

  /// Every field has its "?" at the right edge, in the same place every
  /// time, so it is found once and then always.
  /// "How is it locked?": None, PIN, Pattern or Password, one tap each.
  /// A PIN or password is typed (number keyboard for a PIN); a pattern is
  /// drawn on its own page, as on the repair form. The code may stay empty:
  /// the phone page then says "Not given".
  Future<void> _editLockCode(String type) async {
    final code = await showInputSheet<String>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _LockCodeSheet(
        type: type,
        // Another kind of lock: the code typed for the old one goes.
        code: type == _lockType ? _c['lockValue']!.text : '',
      ),
    );
    if (code == null || !mounted) return;
    setState(() {
      _lockType = type;
      _c['lockValue']!.text = code;
    });
    _recompute();
  }

  Widget _lockPanel() {
    final pattern = _c['lockValue']!.text.trim();
    return _Panel([
      _StepTitle(
        icon: SolarIconsOutline.lockKeyhole,
        title: context.l10n.repHowLocked,
      ),
      const SizedBox(height: 10),
      PickRow(
        key: const Key('purchase-lockType'),
        values: kScreenLocks,
        typed: _lockType,
        keyPrefix: 'purchase-lock',
        wrap: true,
        findBox: false,
        onPicked: (t) {
          // The one picked, tapped again: nothing changes.
          if (t.isEmpty || t == _lockType) return;
          // A code to type opens over the form; the lock is picked with it,
          // so Cancel leaves the old one (owner, 2026-12-29).
          if (t != 'Pattern' && t != kScreenLockNone) {
            unawaited(_editLockCode(t));
            return;
          }
          setState(() {
            // Another kind of lock: the code typed for the old one goes.
            _c['lockValue']!.clear();
            _lockType = t;
          });
          _recompute();
        },
      ),
      const SizedBox(height: 8),
      if (_lockType == 'Pattern')
        Row(
          children: [
            if (pattern.isNotEmpty) ...[
              PatternView(value: pattern, size: 90),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('purchase-pattern-open'),
                onPressed: () async {
                  final drawn = await drawPatternSheet(
                    context,
                    initial: _c['lockValue']!.text,
                  );
                  if (drawn == null || !mounted) return;
                  setState(() => _c['lockValue']!.text = drawn);
                  _recompute();
                },
                icon: const Icon(SolarIconsOutline.routing),
                label: Text(
                  pattern.isEmpty
                      ? context.l10n.patternDrawButton
                      : context.l10n.patternRedraw,
                ),
              ),
            ),
          ],
        )
      else if (_lockType != kScreenLockNone)
        _SmallFormLine(
          key: const Key('purchase-lock-code'),
          title: context.l10n.code,
          value: _c['lockValue']!.text.trim().isEmpty
              ? context.l10n.codeNotTyped
              : _c['lockValue']!.text.trim(),
          action: _c['lockValue']!.text.trim().isEmpty
              ? context.l10n.add
              : context.l10n.edit,
          onTap: () => _editLockCode(_lockType),
        ),
    ]);
  }

  Widget _field(
    String key,
    String label,
    String help,
    Map<String, String> errors, {
    TextInputType? keyboard,
    int lines = 1,
    String? hint,
    bool money = false,
    Widget? action,
    bool required = false,
    IconData? icon,
    String? suffix,
    String? example,
  }) {
    // Its own node for screen readers: without it the box merged into the
    // seller card above it and was reported 105 px too high (report 2 #14).
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _withSays(
          key,
          HelpAbove(
            title: label,
            body: help,
            count: maxDigitsFor(key) == null
                ? null
                : _TypedCount(_c[key]!, maxDigitsFor(key)!),
            child: NextWhenFull(
              digits: maxDigitsFor(key),
              controller: _c[key]!,
              child: TextField(
                textInputAction: lines == 1
                    ? TextInputAction.next
                    : TextInputAction.newline,
                // Keyed so a test can drive the field by name. The label alone is not
                // enough: Material renders it in more than one place.
                key: Key('purchase-$key'),
                controller: _c[key],
                keyboardType: keyboardFor(key) ?? keyboard,
                textCapitalization: capitalizationFor(key),
                maxLines: lines,
                // The app-wide typing rule for this kind of box (input_rules.dart).
                inputFormatters: inputRuleFor(key),
                maxLength: maxDigitsFor(key),
                // The count is beside the name, not under the box.
                buildCounter: (
                  _, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => null,
                // Money is the number people check twice, so it is written big.
                style: money
                    ? Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)
                    : null,
                decoration: InputDecoration(
                  label: FieldLabel(
                    label,
                    required: required,
                    mark: _mark(key),
                  ),
                  floatingLabelBehavior: money
                      ? FloatingLabelBehavior.always
                      : null,
                  // The ₹ in front says "money" before the label is read.
                  prefixText: money ? '₹ ' : null,
                  errorText: errors[key],
                  helperText: hint,
                  hintText: example,
                  prefixIcon: boxIcon(
                    icon == null ? null : Icon(icon, size: 20),
                  ),
                  suffixText: suffix,
                  suffixIconConstraints: action == null ? kBareBoxEnd : null,
                  suffixIcon: boxIcon(action ?? kBareEnd),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One shape either way: a box being typed in must not be built anew.
  Widget _withSays(String key, Widget box) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [box, ?_says(key)],
  );
}

const List<String> _fields = [
  // Paid now in two ways at once (owner, 2026-12-21): cash and UPI.
  'splitCash',
  'splitUpi',
  'brand',
  'model',
  'ram',
  'rom',
  'colour',
  'imei',
  'imei2',
  'serial',
  'purchasePrice',
  'paidNow',
  'askingPrice',
  'supplier',
  'sellerName',
  'sellerPhone',
  'sellerAltPhone',
  'sellerAddress',
  'sellerIdProof',
  'notes',
  kWarrantyExpiry,
  kAccessories,
  kConditionDescription,
  'batteryHealth',
  'lockValue',
];

/// The seller's name or phone, with the shop's customers matching what is
/// typed listed underneath — the same as the counter app's customer search.
/// Tapping one fills in the whole seller.
class _SellerField extends StatefulWidget {
  const _SellerField({
    required this.fieldKey,
    required this.label,
    required this.help,
    required this.controller,
    required this.error,
    required this.customers,
    required this.onPicked,
    this.keyboard,
  });

  final String fieldKey;
  final String label;
  final String help;
  final TextEditingController controller;
  final String? error;
  final CustomerRepository? customers;
  final ValueChanged<Customer> onPicked;
  final TextInputType? keyboard;

  @override
  State<_SellerField> createState() => _SellerFieldState();
}

class _SellerFieldState extends State<_SellerField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Customers like what is typed, listed while the box has the cursor.
  List<Customer> get _matches {
    final typed = widget.controller.text.trim();
    return widget.customers == null || typed.isEmpty || !_focus.hasFocus
        ? const <Customer>[]
        : suggestCustomers(widget.customers!.customers, typed, limit: 5);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final matches = _matches;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFieldTapRegion(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HelpAbove(
              title: widget.label,
              body: widget.help,
              child: NextWhenFull(
                digits: maxDigitsFor(widget.fieldKey),
                controller: widget.controller,
                stay: () => _matches.isNotEmpty,
                child: TextField(
                  textInputAction: TextInputAction.search,
                  key: Key('purchase-${widget.fieldKey}'),
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: keyboardFor(widget.fieldKey) ?? widget.keyboard,
                  textCapitalization: TextCapitalization.words,
                  inputFormatters: inputRuleFor(widget.fieldKey),
                  maxLength: maxDigitsFor(widget.fieldKey),
                  decoration: InputDecoration(
                    label: FieldLabel(widget.label, required: true),
                    hintText: context.l10n.sellerSearch,
                    prefixIcon: boxIcon(
                      const Icon(SolarIconsOutline.magnifier, size: 20),
                    ),
                    errorText: widget.error,
                  ),
                ),
              ),
            ),
            if (matches.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                // A Material of its own, so a row's tap ripple shows.
                child: Material(
                  color: theme.colorScheme.surface,
                  elevation: 3,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < matches.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ListTile(
                          key: Key('customer-${matches[i].id}'),
                          leading: CircleAvatar(
                            backgroundColor:
                                theme.colorScheme.secondaryContainer,
                            child: Text(
                              matches[i].initials,
                              style: TextStyle(color: context.look.accentInk),
                            ),
                          ),
                          title: Text(
                            matches[i].name.isEmpty
                                ? matches[i].phone
                                : matches[i].name,
                          ),
                          subtitle: Text(matches[i].phone),
                          onTap: () {
                            widget.onPicked(matches[i]);
                            _focus.unfocus();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The seller, once chosen: who they are, whether they came from the
/// customer book, and a way to choose someone else.
class _SellerCard extends StatelessWidget {
  const _SellerCard({
    required this.name,
    required this.phone,
    required this.fromCustomers,
    required this.onChange,
    this.onEdit,
    this.soldBefore = 0,
    this.problem,
  });

  final String name;
  final String phone;

  /// What is wrong with the name or number (Next or Save found it), said
  /// under the card in red; null when nothing is.
  final String? problem;
  final bool fromCustomers;
  final int soldBefore;
  final VoidCallback onChange;

  /// Changes the picked customer's own record; null for a seller typed in.
  final VoidCallback? onEdit;

  /// Drawn like the "Works" card above it (look B, owner, 2026-12-19): the
  /// green line says picked, Change is at the right, and what the shop knows
  /// of them has a line of its own, with Edit.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = context.look;
    final title = name.isEmpty ? phone : name;
    final small = TextStyle(fontSize: 13, color: look.inkMuted);
    final plain = TextButton.styleFrom(
      alignment: AlignmentDirectional.centerEnd,
      side: BorderSide.none,
      backgroundColor: Colors.transparent,
    );
    return Container(
      key: const Key('seller-card'),
      padding: const EdgeInsets.fromLTRB(18, 8, 6, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: look.brand, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(SolarIconsOutline.user, size: 24, color: look.ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: look.ink,
                      ),
                    ),
                    if (name.isNotEmpty && phone.isNotEmpty)
                      Text(phone, style: small.copyWith(fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const Key('change-seller'),
                style: plain,
                onPressed: onChange,
                child: Text(l10n.changeSeller),
              ),
            ],
          ),
          if (fromCustomers || soldBefore > 0 || onEdit != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 12),
              child: Divider(height: 1, thickness: 1, color: look.line),
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      [
                        if (fromCustomers) l10n.sellerPicked,
                        if (soldBefore > 0) l10n.sellerSoldBefore(soldBefore),
                      ].join(' · '),
                      key: const Key('seller-facts'),
                      style: small,
                    ),
                  ),
                ),
                if (onEdit != null)
                  TextButton(
                    key: const Key('edit-seller'),
                    style: plain,
                    onPressed: onEdit,
                    child: Text(l10n.edit),
                  ),
              ],
            ),
          ],
          if (problem case final said?)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 12, bottom: 4),
              child: Text(
                said,
                key: const Key('seller-card-problem'),
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A LINE THAT OPENS A SMALL FORM OVER THIS ONE (owner, 2026-12-29: "every
/// subform"). It says what is in it; the word at its end is Add or Edit.
class _SmallFormLine extends StatelessWidget {
  const _SmallFormLine({
    super.key,
    required this.title,
    required this.value,
    required this.action,
    required this.onTap,
    this.error,
  });

  final String title;
  final String value;
  final String action;
  final VoidCallback onTap;

  /// Something typed in the small form is wrong: said here, where it shows.
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        container: true,
        button: true,
        child: Material(
          color: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: error == null
                  ? context.look.line
                  : Theme.of(context).colorScheme.error,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.look.ink,
                          ),
                        ),
                        if (value.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            value,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.look.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    action,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.look.accentInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (error case final e?) _ErrorText(e),
    ],
  );
}

/// The shape of every small form: the word that was tapped, a line under it,
/// the boxes, Cancel and Done. ×, Back and a tap outside ask first when
/// something was typed; Cancel changes nothing.
class _SmallForm extends StatelessWidget {
  const _SmallForm({
    required this.title,
    required this.typed,
    required this.doneKey,
    required this.onDone,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool Function() typed;
  final Key doneKey;
  final VoidCallback onDone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AskBeforeClose(
    typed: typed,
    child: InputSheet(
      title: Text(title),
      subtitle: subtitle,
      closable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
      actions: [
        TextButton(
          key: const Key('small-form-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: doneKey,
          onPressed: onDone,
          child: Text(context.l10n.done),
        ),
      ],
    ),
  );
}

/// SPLIT: how much in cash, how much by UPI.
class _SplitSheet extends StatefulWidget {
  const _SplitSheet({
    required this.price,
    required this.cash,
    required this.upi,
  });

  final num price;
  final String cash;
  final String upi;

  @override
  State<_SplitSheet> createState() => _SplitSheetState();
}

class _SplitSheetState extends State<_SplitSheet> {
  late final _cash = TextEditingController(text: widget.cash);
  late final _upi = TextEditingController(text: widget.upi);
  bool _tried = false;

  @override
  void dispose() {
    _cash.dispose();
    _upi.dispose();
    super.dispose();
  }

  num get _total => asAmount(_cash.text) + asAmount(_upi.text);

  /// The form's own two rules, said here where the boxes are.
  String? get _wrong => widget.price > 0 && _total > widget.price
      ? 'Paid now cannot be more than the price'
      : _tried && _total <= 0
      ? 'Say how much was paid each way'
      : null;

  void _done() {
    setState(() => _tried = true);
    if (_wrong != null) return;
    Navigator.of(context).pop((cash: _cash.text.trim(), upi: _upi.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = widget.price - _total;
    Widget box(String field, String way, TextEditingController c) => Expanded(
      child: TextField(
        key: Key('purchase-$field'),
        controller: c,
        autofocus: field == 'splitCash',
        textInputAction: field == 'splitCash'
            ? TextInputAction.next
            : TextInputAction.done,
        keyboardType: TextInputType.number,
        inputFormatters: inputRuleFor(field),
        onChanged: (_) => setState(() {}),
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w800),
        decoration: InputDecoration(
          label: FieldLabel(shopValue(context, way)),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          prefixText: '₹ ',
        ),
      ),
    );
    return _SmallForm(
      title: shopValue(context, kSplitWay),
      subtitle: widget.price > 0
          ? '${l10n.paidToSeller}: ${rupees(widget.price)}'
          : null,
      typed: () => _cash.text != widget.cash || _upi.text != widget.upi,
      doneKey: const Key('split-done'),
      onDone: _done,
      children: [
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box('splitCash', 'Cash', _cash),
            const SizedBox(width: 10),
            box('splitUpi', 'UPI', _upi),
          ],
        ),
        const SizedBox(height: 10),
        if (_wrong case final wrong?)
          _ErrorText(ruleText(context, wrong))
        else if (widget.price > 0 && _total > 0)
          Text(
            left > 0
                ? l10n.balanceToSeller(rupees(left))
                : l10n.splitAllPaid(rupees(_total)),
            key: const Key('split-left'),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: left > 0
                  ? context.shopColors.wait
                  : context.shopColors.good,
            ),
          ),
      ],
    );
  }
}

/// THE CODE OF THE PHONE'S LOCK, a PIN or a password.
class _LockCodeSheet extends StatefulWidget {
  const _LockCodeSheet({required this.type, required this.code});

  /// One of [kScreenLocks].
  final String type;
  final String code;

  @override
  State<_LockCodeSheet> createState() => _LockCodeSheetState();
}

class _LockCodeSheetState extends State<_LockCodeSheet> {
  late final _code = TextEditingController(text: widget.code);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_code.text.trim());

  @override
  Widget build(BuildContext context) => _SmallForm(
    title: shopValue(context, widget.type),
    subtitle: context.l10n.lockMayStayEmpty,
    typed: () => _code.text != widget.code,
    doneKey: const Key('lock-done'),
    onDone: _done,
    children: [
      HelpAbove(
        title: context.l10n.code,
        body: context.l10n.buyLockCodeHelp,
        child: TextField(
          key: const Key('purchase-lockValue'),
          controller: _code,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _done(),
          keyboardType: widget.type == 'PIN'
              ? TextInputType.number
              : keyboardFor('lockValue'),
          textCapitalization: capitalizationFor('lockValue'),
          inputFormatters: inputRuleFor('lockValue'),
          decoration: InputDecoration(label: FieldLabel(context.l10n.code)),
        ),
      ),
    ],
  );
}

/// THE SELLER'S SECOND NUMBER AND ADDRESS.
class _SellerMoreSheet extends StatefulWidget {
  const _SellerMoreSheet({
    required this.who,
    required this.firstNumber,
    required this.number,
    required this.address,
    required this.asksNumber,
    required this.asksAddress,
  });

  final String who;

  /// Their first number: the second one has to be another.
  final String firstNumber;
  final String number;
  final String address;

  /// What their record has already is not asked again.
  final bool asksNumber;
  final bool asksAddress;

  @override
  State<_SellerMoreSheet> createState() => _SellerMoreSheetState();
}

class _SellerMoreSheetState extends State<_SellerMoreSheet> {
  late final _number = TextEditingController(text: widget.number);
  late final _address = TextEditingController(text: widget.address);
  String? _wrong;

  @override
  void dispose() {
    _number.dispose();
    _address.dispose();
    super.dispose();
  }

  void _done() {
    final number = _number.text.trim();
    // The purchase's own rules (purchase_validation.dart), said here where
    // the box is.
    final wrong = !widget.asksNumber || number.isEmpty
        ? null
        : normalizePhone(number) == normalizePhone(widget.firstNumber)
        ? 'That is the same number as above'
        : !isDiallablePhone(number)
        ? 'That is not a ten-digit mobile number'
        : null;
    if (wrong != null) {
      setState(() => _wrong = wrong);
      return;
    }
    Navigator.of(context).pop((number: number, address: _address.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SmallForm(
      title: l10n.wizMoreDetails,
      subtitle: widget.who.isEmpty ? null : widget.who,
      typed: () =>
          _number.text != widget.number || _address.text != widget.address,
      doneKey: const Key('seller-more-done'),
      onDone: _done,
      children: [
        if (widget.asksNumber)
          // Its own node for screen readers (report 2 #14).
          Semantics(
            container: true,
            child: HelpAbove(
              title: l10n.fieldAltPhone,
              body: l10n.helpAltPhone,
              count: _TypedCount(_number, kPhoneDigits),
              child: TextField(
                key: const Key('purchase-sellerAltPhone'),
                controller: _number,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInput(),
                maxLength: kPhoneDigits,
                buildCounter: (
                  _, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => null,
                onChanged: (_) {
                  if (_wrong != null) setState(() => _wrong = null);
                },
                decoration: InputDecoration(
                  label: FieldLabel(l10n.fieldAltPhone),
                  errorText: _wrong == null ? null : ruleText(context, _wrong!),
                ),
              ),
            ),
          ),
        if (widget.asksNumber && widget.asksAddress) const SizedBox(height: 12),
        // Where the seller lives: on the declaration, and filed on their
        // record so the next purchase and every other form already has it.
        if (widget.asksAddress)
          AddressFields(
            roomy: true,
            controller: _address,
            keyPrefix: 'purchase-sellerAddress',
          ),
      ],
    );
  }
}

/// WHAT THE ID CARD SAID, every line as a box to correct.
class _IdDetailsSheet extends StatefulWidget {
  const _IdDetailsSheet({required this.text});

  final String text;

  @override
  State<_IdDetailsSheet> createState() => _IdDetailsSheetState();
}

class _IdDetailsSheetState extends State<_IdDetailsSheet> {
  late final _lines = splitIdDetails(widget.text);
  late final _before = _joined;

  String get _joined =>
      joinIdDetails([for (final (name, box) in _lines) (name, box.text)]);

  @override
  void initState() {
    super.initState();
    // Read now, before anything is typed.
    _before;
  }

  @override
  void dispose() {
    for (final (_, box) in _lines) {
      box.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SmallForm(
    title: context.l10n.idDetailsTitle,
    subtitle: context.l10n.idDetailsFix,
    typed: () => _joined != _before,
    doneKey: const Key('id-details-done'),
    onDone: () => Navigator.of(context).pop(_joined),
    children: [
      for (final (i, (name, box)) in _lines.indexed)
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 10),
          child: TextField(
            key: Key('purchase-seller-id-detail-$i'),
            controller: box,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(labelText: name.isEmpty ? null : name),
          ),
        ),
      Text(
        context.l10n.idScanSavesPurchase,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

/// "+ Add new customer", as a small form over this one: name, phone, the ID
/// they showed and its number, as the counter app asks. Saved to the shop's customers and picked
/// as the seller in one go.
class _NewCustomerSheet extends StatefulWidget {
  const _NewCustomerSheet({
    required this.name,
    required this.phone,
    required this.known,
    required this.onSave,
  });

  final String name;
  final String phone;

  /// The shop's customers, to refuse a number that is somebody's already.
  final List<Customer> Function() known;

  /// The customer as saved, or null when that failed (which it says itself).
  final Future<Customer?> Function(Customer) onSave;

  @override
  State<_NewCustomerSheet> createState() => _NewCustomerSheetState();
}

class _NewCustomerSheetState extends State<_NewCustomerSheet> {
  late final _name = TextEditingController(text: widget.name);
  late final _phone = TextEditingController(text: widget.phone);
  // "Aadhaar" to start: the number pad is open from the first tap.
  final _idProof = TextEditingController(text: kAadhaar);
  final _address = TextEditingController();
  String _idDetails = '';
  Map<String, String> _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _idProof.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = splitIdProof(_idProof.text, kIdTypes);
    final customer = Customer(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      idType: id.type,
      idNumber: id.number,
      idDetails: _idDetails,
      address: _address.text.trim(),
    );
    final idProblem = idNumberProblem(id.type, id.number);
    final errors = <String, String>{
      if (customer.name.isEmpty) 'name': context.l10n.fieldSellerName,
      if (idProblem != null) 'id': ruleText(context, idProblem),
      // The same check as Customers > Add: a number already in the book is
      // that customer, not a second record (FM #9).
      ...ruleTexts(
        context,
        validateCustomer(customer, existing: widget.known()).errors,
      ),
    };
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await widget.onSave(customer);
      if (saved != null && mounted) Navigator.of(context).pop(saved);
    } finally {
      // A save that failed (said by guardSave) leaves the form to try again,
      // not stuck on "Saving..." (bug review 2026-12-23, #36).
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AskBeforeClose(
      typed: () =>
          _name.text != widget.name ||
          _phone.text != widget.phone ||
          _address.text.isNotEmpty ||
          _idDetails.isNotEmpty ||
          splitIdProof(_idProof.text, kIdTypes).number.isNotEmpty,
      child: InputSheet(
        title: Text(context.l10n.addNewCustomer),
        subtitle: context.l10n.newCustomerNote,
        closable: true,
        actions: [
          TextButton(
            key: const Key('small-form-cancel'),
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          BusyButton(
            key: const Key('new-customer-save'),
            busy: _saving,
            busyLabel: context.l10n.savingNow,
            onPressed: _save,
            label: context.l10n.saveAndSelect,
          ),
        ],
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            TextField(
              textInputAction: TextInputAction.next,
              key: const Key('new-customer-name'),
              controller: _name,
              // The cursor goes on where typing left off: a name typed in the
              // search waits for its number, a number for its name.
              autofocus: widget.phone.isNotEmpty,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.fieldSellerName, lift: true),
                errorText: _errors.containsKey('name') ? _errors['name'] : null,
              ),
            ),
            const SizedBox(height: 20),
            NextWhenFull(
              digits: kPhoneDigits,
              controller: _phone,
              child: TextField(
                textInputAction: TextInputAction.next,
                key: const Key('new-customer-phone'),
                controller: _phone,
                autofocus: widget.phone.isEmpty,
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInput(),
                maxLength: kPhoneDigits,
                decoration: InputDecoration(
                  label: FieldLabel(context.l10n.fieldSellerPhone, lift: true),
                  errorText: _errors['phone'],
                ),
              ),
            ),
            const SizedBox(height: 12),
            HelpAbove(
              title: context.l10n.idNumberLabel,
              body: context.l10n.helpIdNumber,
              child: IdProofField(
                controller: _idProof,
                keyPrefix: 'new-customer-id',
                helpInside: false,
                errorText: _errors['id'],
                savedTo: context.l10n.idScanSavesCustomer,
                onScanned: (d) {
                  setState(() {
                    _idDetails = d.toText();
                    if (_name.text.trim().isEmpty) _name.text = d.name;
                  });
                  // Address, City and Pincode from the card (filled when
                  // empty, asked about when different).
                  unawaited(takeIdCardAddress(context, _address, d));
                },
              ),
            ),
            if (_idDetails.isNotEmpty) ...[
              const SizedBox(height: 10),
              IdDetailsEditor(
                keyPrefix: 'new-customer',
                text: _idDetails,
                savedTo: context.l10n.idScanSavesCustomer,
                onChanged: (t) => setState(() => _idDetails = t),
                onRemove: () => setState(() => _idDetails = ''),
              ),
            ],
            const SizedBox(height: 20),
            AddressFields(
              roomy: true,
              controller: _address,
              keyPrefix: 'new-customer-address',
            ),
          ],
        ),
      ),
    );
  }
}

/// HOW THE SELLER WAS PAID: four square tiles, a picture and a word each
/// (owner, 2026-12-29: no round buttons here). The picked one has a black
/// line round it.
class _PayTiles extends StatelessWidget {
  const _PayTiles({super.key, required this.picked, required this.onPicked});

  final String? picked;
  final ValueChanged<String> onPicked;

  static const _ways = [
    ('Cash', SolarIconsOutline.banknote2),
    ('UPI', SolarIconsOutline.smartphone),
    ('Card', SolarIconsOutline.card),
    (kSplitWay, SolarIconsOutline.pieChart2),
  ];

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, (way, icon)) in _ways.indexed) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            button: true,
            selected: picked == way,
            child: Material(
              color: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: picked == way
                    ? BorderSide(color: context.look.ink, width: 2)
                    : BorderSide(color: context.look.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('purchase-pay-$way'),
                onTap: () => onPicked(way),
                child: SizedBox(
                  height: 70,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 22, color: context.look.ink),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            shopValue(context, way),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.look.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

/// A question that heads part of the Money step (board BuyFive-1).
class _MoneyQuestion extends StatelessWidget {
  const _MoneyQuestion(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PartLine(),
        _StepTitle(icon: icon, title: text),
      ],
    ),
  );
}

/// A closed line that names a box and what is in it; a tap opens the box
/// under it.
class _FoldLine extends StatelessWidget {
  const _FoldLine({
    required this.lineKey,
    required this.label,
    required this.value,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final String lineKey;
  final String label;
  final String value;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: Key(lineKey),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              child: Row(
                children: [
                  Flexible(
                    flex: 0,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    open
                        ? SolarIconsOutline.altArrowUp
                        : SolarIconsOutline.altArrowDown,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: child,
          ),
      ],
    );
  }
}

/// The Phone step once the laptop has read the phone: its name with
/// Measured and Edit, then what was read, one line each.
class _PhoneCard extends StatelessWidget {
  const _PhoneCard({
    required this.name,
    required this.rows,
    required this.onEdit,
  });

  final String name;
  final List<(String, String)> rows;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final r in rows)
        if (r.$2.isNotEmpty) r,
    ];
    return Container(
      key: const Key('purchase-phone-card'),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const MeasuredMark(narrow: true),
                  ],
                ),
              ),
              TextButton.icon(
                key: const Key('purchase-phone-edit'),
                onPressed: onEdit,
                icon: const Icon(SolarIconsOutline.pen, size: 16),
                label: Text(context.l10n.edit),
              ),
            ],
          ),
          for (final (label, value) in shown) ...[
            Divider(height: 1, color: context.look.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 8, 10),
              child: Row(
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The order of the Condition step's lines, as on the board.
const _kLineOrder = [
  'Display',
  'Physical',
  'SIM',
  'Camera',
  'Audio',
  'Connectivity',
  'Security',
  'Battery',
];

/// One part of the phone on the Condition step: a closed line saying what
/// is in it ("3 to check", "All fine", "1 not working") that opens to its
/// checks, with All fine (or Done, once something is not working) at the
/// end, which closes it and opens the next.
class _CheckLine extends StatelessWidget {
  const _CheckLine({
    required this.line,
    required this.first,
    required this.name,
    required this.open,
    required this.bad,
    required this.seen,
    required this.count,
    this.waiting = false,
    required this.onToggle,
    required this.onFine,
    required this.children,
  });

  final String line;

  /// The top one of the card: no line over it.
  final bool first;
  final String name;
  final bool open;
  final int bad;
  final bool seen;
  final int count;

  /// After a scan, what is left is asked for: amber, not grey.
  final bool waiting;
  final VoidCallback onToggle;
  final VoidCallback onFine;
  final List<Widget> children;

  static IconData _iconOf(String line) => switch (line) {
    'Physical' => SolarIconsOutline.smartphone,
    'SIM' => SolarIconsOutline.simCard,
    'Camera' => SolarIconsOutline.camera,
    'Audio' => SolarIconsOutline.volumeLoud,
    'Connectivity' => SolarIconsOutline.wifiRouter,
    'Security' => SolarIconsOutline.shieldCheck,
    'Battery' => SolarIconsOutline.batteryHalf,
    _ => SolarIconsOutline.smartphone2,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final l10n = context.l10n;
    final (String says, Color colour, IconData? icon) = bad > 0
        ? (l10n.notWorkingCount(bad), c.stop, SolarIconsOutline.dangerCircle)
        : seen
        ? (l10n.allFine, c.good, SolarIconsOutline.checkCircle)
        : (
            l10n.toCheckCount(count),
            waiting ? c.wait : AppTheme.textSecondary,
            null,
          );
    return Container(
      key: Key('check-line-$line'),
      decoration: first
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: context.look.line)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: Key('check-line-$line-toggle'),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 15, 12, 15),
              child: Row(
                children: [
                  Icon(_iconOf(line), size: 20, color: context.look.inkMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: colour),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    says,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colour,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    open
                        ? SolarIconsOutline.altArrowUp
                        : SolarIconsOutline.altArrowDown,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          if (open) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: OutlinedButton.icon(
                key: Key('check-line-$line-fine'),
                onPressed: onFine,
                icon: Icon(
                  bad == 0
                      ? SolarIconsOutline.checkCircle
                      : SolarIconsOutline.altArrowRight,
                  size: 18,
                ),
                label: Text(bad == 0 ? l10n.allFine : l10n.done),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The white card round a list: the checks, the last lines of Money.
class _ListCard extends StatelessWidget {
  const _ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.look.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// The end of "Check by hand": All fine for what nobody answered yet, then
/// what came of it.
class _HandEnd extends StatelessWidget {
  const _HandEnd({required this.bad, required this.left, required this.onFine});

  final int bad;
  final int left;
  final VoidCallback onFine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.shopColors;
    final colour = bad > 0 ? c.stop : c.good;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
      child: left > 0
          ? OutlinedButton.icon(
              key: const Key('check-hand-fine'),
              onPressed: onFine,
              icon: const Icon(SolarIconsOutline.checkCircle, size: 18),
              label: Text(bad == 0 ? l10n.allFine : l10n.othersFine),
            )
          : Row(
              key: const Key('check-hand-done'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  bad > 0
                      ? SolarIconsOutline.dangerCircle
                      : SolarIconsOutline.checkCircle,
                  size: 18,
                  color: colour,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    bad > 0 ? l10n.notWorkingCount(bad) : l10n.allFine,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colour,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// One checklist line: its words, and two answers. "Working / Not working",
/// or "Yes / No" for a fault question, where "Yes" is the fault and so is the
/// red one. Starts on the passing answer; tap the other to mark a fault.
/// One check as a tile: what it is, and a tick or a cross. Every check
/// starts as passing, so staff tap only what is wrong — one tap flips it.
///
/// The key names the answer the tap gives, so a test (or anyone reading the
/// tree) can tell which way a tap will go: `-no` marks a fault, `-yes` takes
/// it back.
class _CheckTile extends StatelessWidget {
  const _CheckTile({
    required this.item,
    required this.label,
    required this.passed,
    this.note,
    required this.onChanged,
  });

  final ConditionItem item;
  final String label;

  /// Null: nobody has checked it yet, so neither answer is picked.
  final bool? passed;

  /// Said in red under the check: a fault the answer passes over.
  final String? note;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.shopColors;
    final working = item.kind == CheckKind.working;
    // The two answers, the good one first. For a question ("iCloud locked?")
    // the good answer is No.
    final good = working ? context.l10n.checkWorks : context.l10n.answerNo;
    final bad = working ? context.l10n.checkNotWorking : context.l10n.answerYes;

    // The button that would change the answer carries the key a tap on the
    // old tile had: check-<item>-no when it passes, -yes when it fails.
    // Board Buy-3: the two answers sit in one grey track; the answer in
    // force is a dark pill (red when it is the fault).
    Widget answer(String text, bool forGood) {
      final on = passed == forGood;
      return Material(
        color: on
            ? (forGood ? context.look.picked : c.stop)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          key: on ? null : Key('check-${item.key}-${forGood ? 'yes' : 'no'}'),
          borderRadius: BorderRadius.circular(18),
          onTap: on ? null : () => onChanged(forGood),
          // 36 high, not 28: each phone check is answered with one thumb,
          // two dozen times a phone (one hand, owner 2026-12-24).
          child: Container(
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: on ? const Color(0xFFF4F7F2) : AppTheme.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    final words = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: passed == false ? c.stop : null,
      ),
    );
    final question = note == null
        ? words
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              words,
              Text(note!, style: TextStyle(fontSize: 12.5, color: c.stop)),
            ],
          );
    final track = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.look.track,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [answer(good, true), answer(bad, false)],
      ),
    );

    // The two answers sit beside the question when they leave it room. In a
    // longer language ("வேலை செய்யவில்லை") they go under it, at the right,
    // instead of running past the edge of the phone.
    double wordsWidth(String text) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, box) {
          // Each answer has 12 a side; the grey track 3 all round.
          final trackWidth = wordsWidth(good) + wordsWidth(bad) + 4 * 12 + 6;
          if (box.maxWidth - trackWidth - 8 >= 120) {
            return Row(
              children: [
                Expanded(child: question),
                const SizedBox(width: 8),
                track,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              question,
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: FittedBox(fit: BoxFit.scaleDown, child: track),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Grade A–D as four big buttons, the one in force filled in its colour.
/// Says whether the checklist worked it out or a person chose it, and names
/// the faults behind it.
class _GradePicker extends StatelessWidget {
  const _GradePicker({
    required this.shown,
    required this.manual,
    required this.faults,
    required this.onPick,
  });

  final String shown;
  final bool manual;
  final List<String> faults;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.shopColors;
    Color colourOf(String g) => switch (g) {
      kGradeA => c.good,
      kGradeB => theme.colorScheme.secondary,
      kGradeC => c.wait,
      _ => c.stop,
    };

    // Board Buy-3: the letter big on lime, "Grade B" beside it, and the
    // four letters in one grey track to choose another by hand.
    // One "?" for the step, pinned in the card's top-right corner (design
    // canvas, owner 2026-12-14). It says what the grade is and how the checks
    // below make it, so the heading needs none of its own.
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.look.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: shown == kGradeA || shown == kGradeB
                          ? (context.look.greenWhite
                                ? context.look.brand
                                : AppTheme.lime)
                          : colourOf(shown),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      shown,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: shown == kGradeA || shown == kGradeB
                            ? (context.look.greenWhite
                                  ? context.look.onBrand
                                  : AppTheme.text)
                            : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${context.l10n.gradeTitle} $shown',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          manual
                              ? context.l10n.gradeManual
                              : context.l10n.gradeAuto,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          faults.isEmpty
                              ? context.l10n.noFaults
                              : context.l10n.faultsFound(faults.join(', ')),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: faults.isEmpty ? c.good : c.stop,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Room for the "?" in the corner.
                  const SizedBox(width: 26),
                ],
              ),
              const SizedBox(height: 12),
              // To choose a different grade by hand.
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: context.look.track,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    for (final g in kGradeOrder)
                      Expanded(
                        child: Material(
                          color: shown == g
                              ? context.look.picked
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(19),
                          child: InkWell(
                            key: Key('grade-$g'),
                            borderRadius: BorderRadius.circular(19),
                            onTap: () => onPick(g),
                            child: Container(
                              height: 38,
                              alignment: Alignment.center,
                              child: Text(
                                g,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: shown == g
                                      ? const Color(0xFFF4F7F2)
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: HelpButton(
            title: context.l10n.gradeTitle,
            body: '${context.l10n.helpGrade}\n\n${context.l10n.helpChecklist}',
            size: 18,
          ),
        ),
      ],
    );
  }
}

/// The purchase date: today, unless someone changes it. A tap opens the
/// calendar; nothing is typed.
class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.help,
    required this.value,
    required this.error,
    required this.onChanged,
  });

  final String label;
  final String help;
  final DateTime value;
  final String? error;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: const Key('purchase-date'),
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await pickDateSheet(
          context,
          initial: value,
          first: DateTime(2015),
          last: DateTime.now(),
        );
        if (picked != null) onChanged(picked);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            text: label,
                            children: [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      HelpButton(title: label, body: help, size: 18),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // "Mon 7 Dec 2026" on the board: the day of the week helps.
                Expanded(
                  flex: 4,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      DateFormat(
                        'EEE d MMM y',
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(value),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: context.look.inkMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(SolarIconsOutline.calendar, size: 18),
              ],
            ),
            if (error case final e?) _ErrorText(e),
          ],
        ),
      ),
    );
  }
}

/// A date typed as text — the warranty expiry, which is optional and often
/// only roughly known.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    this.optional = false,
  });

  final String fieldKey;
  final String label;
  final TextEditingController controller;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        textInputAction: TextInputAction.next,
        key: Key('purchase-$fieldKey'),
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          label: FieldLabel(label),
          prefixIcon: boxIcon(const Icon(SolarIconsOutline.calendar)),
          suffixIcon: boxIcon(
            controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    icon: const Icon(SolarIconsOutline.closeCircle),
                    onPressed: controller.clear,
                  ),
          ),
        ),
        onTap: () async {
          final now = DateTime.now();
          final picked = await pickDateSheet(
            context,
            initial: DateTime.tryParse(controller.text) ?? now,
            first: DateTime(now.year - 2),
            last: DateTime(now.year + 3),
            // A warranty is a length of time: 1, 3, 6 months, 1 year.
            afterMonths: const [1, 3, 6, 12],
          );
          if (picked != null) {
            controller.text = picked.toIso8601String().substring(0, 10);
          }
        },
      ),
    );
  }
}

/// Named photo slots, two to a row (or [across] to a row). An empty slot is
/// a dashed tile with a camera and its name inside (boards Buy-1, Buy-5); a
/// taken one shows the photo with its name on a small tick label, and can be
/// retaken or removed.
///
/// With a [pick] (a shop with Firebase Storage — see photo_uploader.dart) a
/// tap takes a real photo; without one it records that the photo was taken,
/// so a purchase can still be saved.
/// Takes one photo and returns its address; asks camera or gallery unless
/// [camera] is given.
typedef _PhotoTaker = Future<String?> Function(
  PhotoProgress onProgress, {
  bool? camera,
});

/// Chooses up to [limit] photos from the gallery and hands each address to
/// [onEach] as soon as it is up.
typedef _PhotosTaker = Future<void> Function({
  required int limit,
  required PhotoCount onCount,
  required PhotoProgress onProgress,
  required void Function(String url) onEach,
});

/// Opens the app's own camera for several slots in a row and sends each
/// photo as it is taken (or chosen with the camera's gallery button, never
/// for a place in [liveOnly]). Null back when the camera did not open.
typedef _ShotsTaker = Future<int?> Function({
  required List<String> labels,
  required List<ShotGuide> guides,
  required Set<int> liveOnly,
  required void Function(int index) onStart,
  required PhotoProgress onProgress,
  required void Function(int index, String url) onEach,
});

class _PhotoGrid extends StatefulWidget {
  const _PhotoGrid({
    required this.prefix,
    required this.keys,
    required this.labels,
    required this.values,
    required this.onChanged,
    this.required = const {},
    this.errorAt,
    this.pick,
    this.pickMany,
    this.shoot,
    this.cameraOnly = const {},
    this.across = 2,
    this.extraRoom = 0,
    this.onExtra,
    this.nextCard = false,
  });

  /// A big card above the slots for the next photo to take, with Take a
  /// photo and Choose from gallery (board BuySix-1, one after another).
  final bool nextCard;

  /// Places outside this grid that a batch from the gallery fills after
  /// its own empty ones (the seller's other IDs), and where each goes.
  final int extraRoom;
  final void Function(String url)? onExtra;

  /// Takes the tapped slot and the empty ones after it with the camera
  /// kept open, one shot after another. Null: one photo at a time.
  final _ShotsTaker? shoot;

  /// Slots to a row. Three makes short, wide slots (104 high), as the
  /// seller's ID card and photo are on the board.
  final int across;

  /// Slots taken with the camera only (the seller's live photo): never
  /// from the gallery, and never filled by a batch.
  final Set<int> cameraOnly;

  /// Takes a real photo and returns its address, telling [PhotoProgress]
  /// how it is getting on. Without it, a tap records that the photo was
  /// taken.
  final _PhotoTaker? pick;

  /// Chooses several photos from the gallery at once: the tapped slot and
  /// the empty ones after it are filled in order. Null: one at a time.
  final _PhotosTaker? pickMany;

  final String prefix;
  final List<String> keys;
  final List<String> labels;
  final List<String> values;
  final void Function(int index, String value) onChanged;
  final Set<int> required;
  final int? errorAt;

  @override
  State<_PhotoGrid> createState() => _PhotoGridState();
}

class _PhotoGridState extends State<_PhotoGrid> {
  /// The slot a photo is on its way to, and how far it has got.
  int? _busy;
  PhotoStage? _stage;
  double? _fraction;

  /// Which photo of a batch (from 1) and how many: "2 of 5".
  (int, int)? _batch;

  String get prefix => widget.prefix;
  List<String> get keys => widget.keys;
  List<String> get labels => widget.labels;
  List<String> get values => widget.values;
  Set<int> get required => widget.required;
  int? get errorAt => widget.errorAt;

  @override
  Widget build(BuildContext context) {
    final grid = _grid();
    final next = values.indexWhere((v) => v.isEmpty);
    if (!widget.nextCard || next < 0) return grid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_nextCard(context, next), const SizedBox(height: 14), grid],
    );
  }

  /// The next photo to take: its name, which one it is, and the two ways.
  Widget _nextCard(BuildContext context, int i) {
    final l10n = context.l10n;
    final busy = _busy != null;
    return Container(
      key: Key('$prefix-next'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.look.track,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(SolarIconsOutline.cameraAdd, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels[i],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.photoNOfM(i + 1, keys.length),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Full width, one under the other (owner, 2026-12-22).
          // Black: the green one is the form's own Next (2026-12-29).
          FilledButtonTheme(
            data: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: context.look.ink,
                foregroundColor: Colors.white,
              ).merge(Theme.of(context).filledButtonTheme.style),
            ),
            child: WideButton(
              key: Key('$prefix-next-camera'),
              filled: true,
              onPressed: busy ? null : () => _take(i, source: true),
              icon: SolarIconsOutline.camera,
              label: l10n.photoTake,
            ),
          ),
          const SizedBox(height: ButtonGap.between),
          WideButton(
            key: Key('$prefix-next-gallery'),
            onPressed: busy ? null : () => _take(i, source: false),
            icon: SolarIconsOutline.gallery,
            label: l10n.photoChoose,
          ),
        ],
      ),
    );
  }

  Widget _grid() {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.across,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: widget.across >= 3 ? 104 : null,
      ),
      children: [for (var i = 0; i < keys.length; i++) _tile(context, i)],
    );
  }

  /// The slots a batch chosen at slot [i] fills: [i], then the empty ones
  /// after it that may come from the gallery.
  List<int> _roomFrom(int i) => [
    i,
    for (var j = i + 1; j < keys.length; j++)
      if (values[j].isEmpty && !widget.cameraOnly.contains(j)) j,
  ];

  /// The slots one camera session fills from slot [i]: [i], then every
  /// empty one after it, the seller's live photo included.
  List<int> _shotsFrom(int i) => [
    i,
    for (var j = i + 1; j < keys.length; j++)
      if (values[j].isEmpty) j,
  ];

  /// Takes (or, with [retake], takes again) the photo for slot [i]. From
  /// an empty slot with empty ones after it, the gallery takes several at
  /// once and fills them in order.
  ///
  /// [source] true is the camera and false the gallery, already chosen on
  /// the next photo's card; null asks.
  Future<void> _take(int i, {bool retake = false, bool? source}) async {
    final take = widget.pick;
    if (take == null) {
      widget.onChanged(
        i,
        values[i].isNotEmpty ? values[i] : '$prefix://${keys[i]}',
      );
      return;
    }
    var at = i;
    void show(PhotoStage stage, double? fraction) {
      if (!mounted) return;
      setState(() {
        _busy = at;
        _stage = stage;
        _fraction = fraction;
      });
    }

    // The camera kept open for [slots], each photo going to its slot as
    // soon as it is up. False when the camera did not open.
    Future<bool> inARow(List<int> slots) async {
      final idCard = prefix.contains('idcard');
      final sent = await widget.shoot!(
        labels: [for (final s in slots) labels[s]],
        guides: [for (final s in slots) guideForSlot(keys[s], idCard: idCard)],
        // The seller's live photo is never taken from the gallery.
        liveOnly: {
          for (var n = 0; n < slots.length; n++)
            if (widget.cameraOnly.contains(slots[n])) n,
        },
        onStart: (n) => at = slots[n],
        onProgress: show,
        onEach: (n, url) => widget.onChanged(slots[n], url),
      );
      return sent != null;
    }

    try {
      final shots = retake ? [i] : _shotsFrom(i);
      final canRow = widget.shoot != null && shots.length >= 2;
      if (widget.cameraOnly.contains(i)) {
        if (canRow && await inARow(shots)) return;
        final url = await take(show, camera: true);
        if (url != null) widget.onChanged(i, url);
        return;
      }
      final room = retake ? [i] : _roomFrom(i);
      final onExtra = widget.onExtra;
      final extra = retake || onExtra == null || widget.extraRoom < 0
          ? 0
          : widget.extraRoom;
      final many = widget.pickMany;
      final batch = many != null && room.length + extra >= 2;
      if (!batch && !canRow) {
        final url = await take(show, camera: source);
        if (url != null) widget.onChanged(i, url);
        return;
      }
      final camera =
          source ??
          await pickPhotoSource(context, many: batch ? room.length + extra : 1);
      if (camera == null || !mounted) return;
      if (camera) {
        if (canRow && await inARow(shots)) return;
        final url = await take(show, camera: true);
        if (url != null) widget.onChanged(i, url);
        return;
      }
      if (!batch) {
        final url = await take(show, camera: false);
        if (url != null) widget.onChanged(i, url);
        return;
      }
      var placed = 0;
      await many(
        limit: room.length + extra,
        onCount: (number, count) {
          // One for another ID shows on this grid's last place.
          at = number <= room.length ? room[number - 1] : room.last;
          if (mounted) {
            setState(() {
              _busy = at;
              _batch = count > 1 ? (number, count) : null;
            });
          }
        },
        onProgress: show,
        onEach: (url) {
          if (placed < room.length) {
            widget.onChanged(room[placed++], url);
          } else {
            onExtra?.call(url);
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = null;
          _stage = null;
          _fraction = null;
          _batch = null;
        });
      }
    }
  }

  /// One slot: the picture, or a dashed box with a camera and the slot's
  /// name inside it. Tapping a taken photo opens it big; the small buttons
  /// on it retake or remove it.
  Widget _tile(BuildContext context, int i) {
    final theme = Theme.of(context);
    final c = context.shopColors;
    final l10n = context.l10n;
    final has = values[i].isNotEmpty;
    final real = isShopPhoto(values[i]);
    final isRequired = required.contains(i);
    final wrong = errorAt == i;
    final small = widget.across >= 3;
    final busy = _busy == i;
    Widget corner(Key k, IconData icon, String tip, VoidCallback onTap) =>
        Material(
          color: Colors.white,
          elevation: 1,
          shape: const CircleBorder(),
          child: InkWell(
            key: k,
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Tooltip(
              message: tip,
              // 34 on every tile: 28 was too small for a thumb, beside
              // Retake (one hand, owner 2026-12-24).
              child: SizedBox(
                width: 34,
                height: 34,
                child: Icon(icon, size: small ? 16 : 18, color: c.stop),
              ),
            ),
          ),
        );
    Widget worded(Key k, String words, Color color, VoidCallback onTap) =>
        Material(
          color: Colors.white.withValues(alpha: 0.94),
          shape: StadiumBorder(side: BorderSide(color: context.look.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: k,
            onTap: onTap,
            child: Container(
              height: 34,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  words,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        );
    final radius = BorderRadius.circular(16);
    // The empty slot: its name in the middle, under a camera.
    // Small ones start at the same height, so a "Required" or a longer name
    // under one does not push its camera out of line.
    final empty = Align(
      alignment: small ? Alignment.topCenter : Alignment.center,
      child: Padding(
        padding: EdgeInsets.fromLTRB(6, small ? 18 : 0, 6, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              SolarIconsOutline.cameraAdd,
              size: small ? 24 : 26,
              color: AppTheme.text,
            ),
            const SizedBox(height: 6),
            Text(
              labels[i],
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: small ? 12 : 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.text,
                height: 1.2,
              ),
            ),
            if (isRequired)
              Text(
                l10n.required,
                style: TextStyle(fontSize: 11, color: theme.colorScheme.error),
              ),
          ],
        ),
      ),
    );
    // Taken but not a real picture (a build that cannot upload): a green
    // tile with a tick and the slot's name.
    final recorded = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            SolarIconsBold.checkCircle,
            size: small ? 24 : 30,
            color: c.good,
          ),
          const SizedBox(height: 6),
          Text(
            labels[i],
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: small ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.text,
            ),
          ),
          Text(l10n.photoTaken, style: TextStyle(fontSize: 11, color: c.good)),
        ],
      ),
    );
    return Semantics(
      label: labels[i],
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              // Dashed while empty: nothing here yet.
              foregroundPainter: has
                  ? null
                  : DashedOutline(
                      wrong
                          ? theme.colorScheme.error
                          : isRequired
                          ? AppTheme.text
                          : context.look.dash,
                      radius: 16,
                      width: wrong || isRequired ? 2 : 1.5,
                    ),
              child: Material(
                color: has
                    ? (real ? AppTheme.text : c.goodSoft)
                    : Colors.transparent,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: has && !real
                      ? BorderSide(color: c.good)
                      : BorderSide.none,
                ),
                child: InkWell(
                  key: Key('$prefix-${keys[i]}'),
                  onTap: busy
                      ? null
                      : (real && _busy == null
                            ? () => openPhotoViewer(context, values[i])
                            : (_busy == null ? () => _take(i) : null)),
                  child: real
                      ? ShopPhotoImage(values[i])
                      : (has ? recorded : empty),
                ),
              ),
            ),
          ),
          // A big tile has room for the two buttons' names (the boards).
          if (has && !busy && !small)
            Positioned(
              left: 6,
              right: 6,
              bottom: 6,
              child: Row(
                children: [
                  if (widget.pick != null) ...[
                    Expanded(
                      child: worded(
                        Key('$prefix-${keys[i]}-retake'),
                        l10n.photoRetake,
                        AppTheme.text,
                        () => _take(i, retake: true),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: worded(
                      Key('$prefix-${keys[i]}-remove'),
                      l10n.remove,
                      c.stop,
                      () => widget.onChanged(i, ''),
                    ),
                  ),
                ],
              ),
            ),
          if (has && !busy && small)
            Positioned(
              top: 6,
              right: 6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.pick != null) ...[
                    corner(
                      Key('$prefix-${keys[i]}-retake'),
                      SolarIconsOutline.refresh,
                      l10n.photoRetake,
                      () => _take(i, retake: true),
                    ),
                    const SizedBox(width: 6),
                  ],
                  corner(
                    Key('$prefix-${keys[i]}-remove'),
                    SolarIconsOutline.closeCircle,
                    l10n.remove,
                    () => widget.onChanged(i, ''),
                  ),
                ],
              ),
            ),
          // A real photo: its name on a small tick label (board Buy-5).
          if (real && !busy)
            Positioned(
              left: 6,
              top: small ? null : 6,
              bottom: small ? 6 : null,
              right: 6,
              child: Align(
                alignment: small ? Alignment.bottomLeft : Alignment.topLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        SolarIconsOutline.checkCircle,
                        size: 13,
                        color: c.good,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.text,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (busy)
            Positioned.fill(
              child: Container(
                key: Key('$prefix-${keys[i]}-uploading'),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.94),
                  borderRadius: radius,
                ),
                child: Stack(
                  children: [
                    Center(
                      child: PhotoProgressBody(
                        key: ValueKey(_batch?.$1),
                        stage: _stage ?? PhotoStage.uploading,
                        fraction: _fraction,
                        compact: small,
                      ),
                    ),
                    if (_batch != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        right: 6,
                        child: Text(
                          l10n.photoBatch(_batch!.$1, _batch!.$2),
                          key: Key('$prefix-batch'),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the shop's lists as a field: a box to type in, and the list in one
/// sideways row under it ([PickRow]) — the same as New repair.
class _PickField extends StatelessWidget {
  const _PickField({
    required this.fieldKey,
    required this.label,
    required this.help,
    required this.controller,
    required this.error,
    required this.newHint,
    required this.matched,
    required this.values,
    required this.example,
    required this.onPicked,
    this.waiting,
    this.swatches = false,
    this.createLabel,
    this.onCreate,
    this.emptyHint,
    this.required = false,
    this.searchHint,
    this.mark,
    this.under,
    this.first,
  });

  /// Beside the name ("Measured").
  final Widget? mark;

  /// Between the box and its choices (what the laptop read instead).
  final Widget? under;

  /// An answer that is not on the list, before the choices ("Not sure").
  final Widget? first;

  /// Makes the box read as a search over the chips under it ("Search or
  /// type a brand"), with a magnifier at its start (Sheet 1, 2026-12-07).
  final String? searchHint;

  /// Must be filled to save: a red * on the label.
  final bool required;

  /// Said under the box when the list has nothing to offer yet.
  final String? emptyHint;

  final String fieldKey;
  final String label;
  final String help;
  final TextEditingController controller;
  final String? error;

  /// "New — will be added to your list", for something the shop never had.
  final String? newHint;

  /// The field holds a value from the shop's list.
  final bool matched;

  /// The whole list, in the order it is offered. Typing narrows it.
  final List<String> values;

  /// Shown greyed in the empty box — "e.g. Samsung".
  final String example;
  final ValueChanged<String> onPicked;

  /// Shown under the box when this field needs an earlier one first.
  final String? waiting;

  /// Colours carry a dot of their colour.
  final bool swatches;

  /// The words on the "+ Add" chip, and what it does.
  final String Function(String value)? createLabel;
  final FutureOr<void> Function(String value)? onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.shopColors;
    final typed = controller.text.trim();
    final key = normalizeOption(typed);
    // "New" only once nothing on the list matches what is typed: while it
    // still might be one of them, the row is the answer, not a warning.
    final anyMatch = values.any((v) => normalizeOption(v).contains(key));
    final create = onCreate;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HelpAbove(
            title: label,
            body: help,
            child: TextField(
              textInputAction: TextInputAction.next,
              // Keyed so a test can drive the field by name.
              key: Key('purchase-$fieldKey'),
              controller: controller,
              enabled: waiting == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                label: FieldLabel(label, required: required, mark: mark),
                hintText: searchHint ?? context.l10n.exampleHint(example),
                prefixIcon: boxIcon(
                  searchHint == null
                      ? null
                      : const Icon(SolarIconsOutline.magnifier, size: 20),
                ),
                errorText: error,
                helperText:
                    waiting ??
                    (values.isEmpty && typed.isEmpty ? emptyHint : null) ??
                    // The "+ Add" button under the box already says it is new:
                    // one message, not two (owner, 2026-12-15).
                    (anyMatch || create != null ? null : newHint),
                helperMaxLines: 2,
                helperStyle: waiting != null
                    ? theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      )
                    : theme.textTheme.bodySmall?.copyWith(color: c.wait),
                suffixIconConstraints: matched ? null : kBareBoxEnd,
                suffixIcon: boxIcon(
                  matched
                      ? Icon(SolarIconsBold.checkCircle, color: c.good)
                      : kBareEnd,
                ),
              ),
            ),
          ),
          ?under,
          // Close to the box it fills (owner's drawing, 2026-12-29).
          const SizedBox(height: 4),
          if (waiting != null && first != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: first,
              ),
            ),
          if (waiting == null)
            PickRow(
              first: first,
              values: values,
              typed: typed,
              keyPrefix: fieldKey,
              onPicked: onPicked,
              leadingOf: swatches ? (v) => _Swatch(name: v) : null,
              addLabel: createLabel,
              onAdd: create == null ? null : (v) => create(v),
            ),
        ],
      ),
    );
  }
}

/// A dot in the colour a name says, for the colours the shop sees most. A
/// colour it does not know gets a plain ring, not a guess.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.name});

  final String name;

  static const Map<String, Color> _known = {
    'black': Color(0xFF1F1F1F),
    'white': Color(0xFFFFFFFF),
    'blue': Color(0xFF1E5BD6),
    'green': Color(0xFF2E8B57),
    'red': Color(0xFFD32F2F),
    'gold': Color(0xFFD4AF37),
    'silver': Color(0xFFC0C0C0),
    'grey': Color(0xFF8A8F98),
    'gray': Color(0xFF8A8F98),
    'purple': Color(0xFF7B3FBF),
    'pink': Color(0xFFE91E63),
    'yellow': Color(0xFFFBC02D),
    'orange': Color(0xFFF57C00),
    'brown': Color(0xFF6D4C41),
  };

  @override
  Widget build(BuildContext context) {
    // "Midnight Black", "Ocean Blue": the colour word inside the shop's own
    // name. A name with none ("Aurora") is an empty ring.
    final key = normalizeOption(name);
    final colour =
        _known[key] ??
        [
          for (final w in key.split(RegExp(r'[^a-z]+')))
            if (_known[w] != null) _known[w]!,
        ].firstOrNull;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: colour ?? Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
    );
  }
}

/// The heading of one part of a step: a small picture on a grey tile, and
/// the question in plain words. The same everywhere in the form (owner's
/// drawing, 2026-12-29).
class _StepTitle extends StatelessWidget {
  const _StepTitle({
    required this.icon,
    required this.title,
    this.help,
    this.helpTitle,
    this.required = false,
  });

  final IconData icon;
  final String title;
  final String? help;

  /// The bubble's own title; [title] when left out.
  final String? helpTitle;

  /// A red * after the words.
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 4),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.look.track,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: context.look.ink),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                if (required)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: context.look.ink,
            ),
          ),
        ),
        if (help != null) ...[
          HelpButton(title: helpTitle ?? title, body: help!, size: 18),
          // In line with the marks beside the boxes.
          const SizedBox(width: 6),
        ],
      ],
    ),
  );
}

/// The thin line between two parts of a step.
class _PartLine extends StatelessWidget {
  const _PartLine();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 14),
    child: Divider(height: 1, thickness: 1, color: context.look.line),
  );
}

/// The white card the step's must-have fields sit on.
/// "4/15" beside a box's name.
class _TypedCount extends StatelessWidget {
  const _TypedCount(this.box, this.most);

  final TextEditingController box;
  final int most;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: box,
    builder: (context, _) => Text(
      '${box.text.length}/$most',
      style: TextStyle(fontSize: 12.5, color: context.look.inkMuted),
    ),
  );
}

/// The step's must-have fields. No card behind them any more: each field is
/// its own white box on the page.
class _Panel extends StatelessWidget {
  const _Panel(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// The optional fields of a step, folded away under one row. Closed unless
/// someone opens it — or one of its fields has a problem, in which case it
/// opens itself so the problem is not hidden.
class _MoreDetails extends StatelessWidget {
  const _MoreDetails({
    required this.step,
    required this.open,
    required this.onToggle,
    required this.children,
    this.title,
    this.value,
  });

  final int step;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;

  /// The board's name for what is folded here ("ID details (optional)").
  /// Null keeps the general "Add more details" / "Hide extra details".
  final String? title;

  /// Board B (owner, 2026-12-21): one line named after its only field, with
  /// "optional" and what is picked (empty: nothing) beside the name, and no
  /// plus or minus. Null keeps the plus / minus line.
  final Widget? value;

  @override
  Widget build(BuildContext context) {
    final words =
        title ??
        (open ? context.l10n.wizHideDetails : context.l10n.wizMoreDetails);
    // One white card: the row on top, the fields inside it when open
    // (boards, owner 2026-12-14).
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: Forest.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.look.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: Key('more-$step'),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
                child: Row(
                  children: [
                    if (value == null) ...[
                      Icon(
                        open
                            ? SolarIconsOutline.minusCircle
                            : SolarIconsOutline.addCircle,
                        size: 20,
                        color: Forest.ink900,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      flex: value == null ? 1 : 0,
                      fit: value == null ? FlexFit.tight : FlexFit.loose,
                      child: Text(
                        words,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Forest.ink900,
                        ),
                      ),
                    ),
                    if (value != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.optionalWord,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: context.look.inkMuted,
                          ),
                        ),
                      ),
                      if (!open) ...[value!, const SizedBox(width: 6)],
                    ],
                    Icon(
                      open
                          ? SolarIconsOutline.altArrowUp
                          : SolarIconsOutline.altArrowDown,
                      size: 20,
                      color: Forest.ink900,
                    ),
                  ],
                ),
              ),
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                child: _Panel(children),
              ),
          ],
        ),
      ),
    );
  }
}

/// A switch with its "?" beside it. The whole row toggles, so a tap on the
/// words works as well as a tap on the switch.
class _HelpSwitch extends StatelessWidget {
  const _HelpSwitch({
    required this.value,
    required this.title,
    required this.help,
    required this.onChanged,
    this.note,
  });

  final bool value;
  final String title;
  final String help;

  /// A line under the title.
  final String? note;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SwitchListTile(
            contentPadding: const EdgeInsetsDirectional.only(start: 14),
            value: value,
            title: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: note == null
                ? null
                : Text(note!, key: const Key('switch-note')),
            onChanged: onChanged,
          ),
        ),
        HelpButton(title: title, body: help, size: 18),
      ],
    );
  }
}

/// Profit, live, with the repairs in it — green while it is a profit, red
/// the moment the price would lose money.
class _ProfitLine extends StatelessWidget {
  const _ProfitLine({required this.costing, this.inCard = false});

  final Costing costing;

  /// The bottom of the cost card (board "Money costs B", Colour 1): only
  /// its bottom corners are round.
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final loss = costing.atALoss;
    final margin = costing.expectedMargin;
    // Board Buy-4: a dark card, the profit big in lime (a loss in soft red)
    // and the sum behind it small underneath.
    // On the green and white form: a green card, or a red one for a loss,
    // with white words.
    // The calm look: white under the sums, only the figure and its bar are
    // green (owner, 2026-12-29).
    final look = context.look;
    final soft = look.calm
        ? look.inkMuted
        : look.greenWhite
        ? look.onBrand
        : const Color(0xFFC9D3CB);
    final figure = look.calm
        ? (loss ? context.shopColors.stop : context.shopColors.good)
        : look.greenWhite
        ? look.onBrand
        : loss
        ? const Color(0xFFFF9A8F)
        : AppTheme.lime;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 14),
      decoration: BoxDecoration(
        border: look.calm ? Border(top: BorderSide(color: look.line)) : null,
        color: look.calm
            ? null
            : !look.greenWhite
            ? AppTheme.text
            : loss
            ? context.shopColors.stop
            : look.brand,
        borderRadius: look.calm
            ? null
            : inCard
            ? const BorderRadius.vertical(bottom: Radius.circular(15))
            : BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                loss ? SolarIconsOutline.graphDown : SolarIconsOutline.graphUp,
                color: figure,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  loss ? context.l10n.lossTitle : context.l10n.profitTitle,
                  style: TextStyle(fontSize: 13, color: soft),
                ),
              ),
              HelpButton(
                title: context.l10n.profitTitle,
                body: context.l10n.helpProfit,
                onDark: !look.calm,
                size: 18,
              ),
            ],
          ),
          Text(
            // No selling price yet: no profit to show. The amount used to
            // read the cost back as profit ("Your profit ₹6,000" with
            // nothing priced), easy to misread now the line sits at the top
            // of the step.
            costing.askingPrice <= 0
                ? '—'
                : '${loss ? '−' : '+'}${rupees(costing.expectedProfit.abs())}'
                      // A margin is a share of the price; on a loss it reads
                      // as "-400%", which says nothing useful, so it is left
                      // off.
                      '${margin == null || loss ? '' : '  (${(margin * 100).toStringAsFixed(0)}%)'}',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: figure,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          // The profit as a share of the price, drawn (the boards).
          if (margin != null && !loss && costing.askingPrice > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 8, 8),
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: margin.clamp(0, 1).toDouble(),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  color: look.calm ? GreenWhite.green : figure,
                  backgroundColor: look.calm
                      ? look.track
                      : const Color(0x33FFFFFF),
                ),
              ),
            ),
          Text(
            '${context.l10n.costNamed(formatIndianNumber(costing.totalCost))}'
            ' (${rupees(costing.purchasePrice)}'
            ' + ${rupees(costing.repairTotal)}'
            ' + ${rupees(costing.otherCost)})',
            style: TextStyle(fontSize: 13, color: soft),
          ),
        ],
      ),
    );
  }
}

/// The seller's declaration, ported from the French Mobiles Flutter port:
/// the lines read out to the seller, a tick that they agreed, a tick that
/// their ID was looked at, and their signature.
class _Declaration extends StatelessWidget {
  const _Declaration({
    required this.terms,
    required this.showAll,
    required this.onShowAll,
    required this.agreed,
    required this.idVerified,
    required this.signature,
    required this.signatureError,
    required this.onAgreed,
    required this.onIdVerified,
    required this.onSigned,
    this.idPhotos,
  });

  /// The ID card photos, under the tick they prove.
  final Widget? idPhotos;

  final List<String> terms;

  /// Three points first, the rest behind "See more details" (owner,
  /// 2026-12-15).
  final bool showAll;
  final VoidCallback onShowAll;
  static const _first = 3;
  final bool agreed;
  final bool idVerified;
  final String? signature;
  final String? signatureError;
  final ValueChanged<bool> onAgreed;
  final ValueChanged<bool> onIdVerified;
  final ValueChanged<String?> onSigned;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    Widget card(List<Widget> children) => Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    // One point over is shown, not hidden behind a button as tall as it.
    final folds = terms.length > _first + 1;
    Widget point(int i) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Board Buy-6: the number in a small grey circle.
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(right: 10, top: 1),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.look.track,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${i + 1}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.text,
              ),
            ),
          ),
          Expanded(
            child: Text(
              terms[i],
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppTheme.text,
              ),
            ),
          ),
        ],
      ),
    );
    // The boards: the lines to read in one card, the two answers and the ID
    // photos in the next, the signature under them.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepTitle(
          icon: SolarIconsOutline.documentText,
          title: l10n.declarationTitle,
          help: l10n.helpDeclaration,
        ),
        Text(l10n.declarationHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        card([
          for (var i = 0; i < (showAll || !folds ? terms.length : _first); i++)
            point(i),
          if (folds) ...[
            // The next point fades out, so it is plain there are more.
            if (!showAll)
              ExcludeSemantics(
                child: ShaderMask(
                  shaderCallback: (box) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xB3000000), Color(0x00000000)],
                  ).createShader(box),
                  blendMode: BlendMode.dstIn,
                  child: SizedBox(
                    height: 40,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topCenter,
                        maxHeight: double.infinity,
                        child: point(_first),
                      ),
                    ),
                  ),
                ),
              ),
            TextButton(
              key: const Key('declaration-more'),
              style: TextButton.styleFrom(
                foregroundColor: context.look.greenWhite
                    ? context.look.accentInk
                    : GreenWhite.greenInk,
                backgroundColor: Colors.transparent,
                side: BorderSide.none,
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: onShowAll,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      showAll
                          ? l10n.showLess
                          : l10n.seeMoreDetails(terms.length - _first),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    showAll
                        ? SolarIconsOutline.altArrowUp
                        : SolarIconsOutline.altArrowDown,
                    size: 18,
                  ),
                ],
              ),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        card([
          _TickRow(
            key: const Key('declaration-agreed'),
            value: agreed,
            title: l10n.declarationAgreed,
            onChanged: onAgreed,
          ),
          const Divider(height: 8),
          _TickRow(
            key: const Key('declaration-id-checked'),
            value: idVerified,
            title: l10n.idCheckedTitle,
            subtitle: l10n.idCheckedHint,
            onChanged: onIdVerified,
          ),
          if (idPhotos != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
              child: idPhotos!,
            ),
        ]),
        const _PartLine(),
        SignatureField(
          value: signature,
          onChanged: onSigned,
          heading: _StepTitle(
            icon: SolarIconsOutline.pen,
            title: l10n.signatureLabel,
            required: true,
          ),
          required: true,
          error: signatureError,
        ),
      ],
    );
  }
}

/// A question with a tick box before it; the whole row is the target.
class _TickRow extends StatelessWidget {
  const _TickRow({
    super.key,
    required this.value,
    required this.title,
    required this.onChanged,
    this.subtitle,
  });

  final bool value;
  final String title;
  final String? subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // Read out as a tick box, ticked or not.
    return Semantics(
      checked: value,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A tick box, not a switch (owner, 2026-12-15). The row does
              // the work, so the box only shows the answer.
              IgnorePointer(
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 24,
                    child: Transform.scale(
                      scale: 1.25,
                      child: Checkbox(value: value, onChanged: (_) {}),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

/// The dialog owns its own controllers.
///
/// It has to: the dialog's widgets keep rebuilding while the route animates
/// out, so controllers disposed by the caller the moment it pops are used
/// after being disposed.
class _RepairDialog extends StatefulWidget {
  const _RepairDialog({
    required this.buyPrice,
    this.found = const [],
    this.canPrice = true,
  });

  /// An admin, with a selling price set: offered "Add it to the selling
  /// price". Staff set no price.
  final bool canPrice;

  /// What was paid for the phone: a cost as big is asked about.
  final num buyPrice;

  /// The faults the purchase already found: they start picked (and can be
  /// taken off) rather than being picked again.
  final List<String> found;

  @override
  State<_RepairDialog> createState() => _RepairDialogState();
}

class _RepairDialogState extends State<_RepairDialog> {
  /// Picked from the shop's issues list (the same one as Take in a repair).
  late List<String> _what = [...widget.found];
  final _amount = TextEditingController();
  String? _whatError;
  String? _amountError;
  bool _addToPrice = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.repairDoneBeforeResale),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(l10n.whatWasDone, style: Theme.of(context).textTheme.titleSmall),
          IssuePicker(
            key: const Key('repair-description'),
            keyPrefix: 'resale-repair',
            picked: _what,
            error: _whatError,
            onChanged: (v) => setState(() {
              _what = v;
              _whatError = null;
            }),
          ),
          TextField(
            key: const Key('repair-amount'),
            inputFormatters: moneyInput(),
            controller: _amount,
            keyboardType: moneyKeyboard,
            onChanged: (_) => setState(() => _amountError = null),
            decoration: InputDecoration(
              label: FieldLabel(l10n.cost, required: true),
              prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              errorText: _amountError,
            ),
          ),
          if (widget.canPrice && asAmount(_amount.text) > 0)
            AddToPriceTick(
              key: const Key('repair-add-to-price'),
              amount: asAmount(_amount.text),
              value: _addToPrice,
              onChanged: (v) => setState(() => _addToPrice = v),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('repair-add'),
          onPressed: () async {
            setState(() {
              _whatError = _what.isEmpty ? l10n.repairDoneWhatNeeded : null;
              _amountError = asAmount(_amount.text) <= 0
                  ? l10n.amountNeeded
                  : null;
            });
            if (_whatError != null || _amountError != null) return;
            final amount = asAmount(_amount.text);
            if (!await confirmCostIfBig(
              context,
              cost: amount,
              buyPrice: widget.buyPrice,
            )) {
              return;
            }
            if (!context.mounted) return;
            Navigator.of(context).pop((
              RepairCost(description: _what.join(', '), amount: amount),
              _addToPrice,
            ));
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

/// One other cost: what it was for, and how much.
class _OtherCostDialog extends StatefulWidget {
  const _OtherCostDialog({required this.buyPrice, this.canPrice = true});

  /// What was paid for the phone: a cost as big is asked about.
  final num buyPrice;

  /// An admin, with a selling price set: offered "Add it to the selling
  /// price". Staff set no price.
  final bool canPrice;

  @override
  State<_OtherCostDialog> createState() => _OtherCostDialogState();
}

class _OtherCostDialogState extends State<_OtherCostDialog> {
  final _what = TextEditingController();
  final _amount = TextEditingController();
  String? _whatError;
  String? _amountError;
  bool _addToPrice = false;

  @override
  void dispose() {
    _what.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l10n = context.l10n;
    setState(() {
      _whatError = _what.text.trim().isEmpty ? l10n.costWhatNeeded : null;
      _amountError = asAmount(_amount.text) <= 0 ? l10n.amountNeeded : null;
    });
    if (_whatError != null || _amountError != null) return;
    final amount = asAmount(_amount.text);
    if (!await confirmCostIfBig(
      context,
      cost: amount,
      buyPrice: widget.buyPrice,
    )) {
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop((
      RepairCost(description: _what.text.trim(), amount: amount),
      _addToPrice,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.otherCosts),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            key: const Key('cost-what'),
            controller: _what,
            autofocus: true,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() => _whatError = null),
            decoration: InputDecoration(
              label: FieldLabel(l10n.costWhatFor, required: true),
              hintText: l10n.costWhatExample,
              errorText: _whatError,
            ),
          ),
          TextField(
            key: const Key('cost-amount'),
            inputFormatters: moneyInput(),
            controller: _amount,
            keyboardType: moneyKeyboard,
            onChanged: (_) => setState(() => _amountError = null),
            decoration: InputDecoration(
              label: FieldLabel(l10n.cost, required: true),
              prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              errorText: _amountError,
            ),
          ),
          if (widget.canPrice && asAmount(_amount.text) > 0)
            AddToPriceTick(
              key: const Key('cost-add-to-price'),
              amount: asAmount(_amount.text),
              value: _addToPrice,
              onChanged: (v) => setState(() => _addToPrice = v),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('cost-add'),
          onPressed: _add,
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

/// What the phone has cost: the total, and on a tap the price, each repair
/// and each other cost it is made of.
class _TotalCost extends StatelessWidget {
  const _TotalCost({
    required this.device,
    required this.open,
    required this.onToggle,
  });

  final SecondHandDevice device;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.look.inkMuted;
    Widget line(String what, num amount) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(what, style: TextStyle(fontSize: 14, color: muted)),
          ),
          const SizedBox(width: 12),
          Text(
            rupees(amount),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (open) ...[
          // A long list scrolls inside itself: Next stays in reach.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.4,
            ),
            child: SingleChildScrollView(
              key: const Key('cost-list'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.phoneCostTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  line(l10n.paidToSeller, device.purchasePrice),
                  for (final r in device.repairs)
                    line(l10n.repairNamed(r.description), r.amount),
                  for (final c in device.otherCostLines)
                    line(
                      c.description.isEmpty ? l10n.otherCosts : c.description,
                      c.amount,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: context.look.line),
        ],
        InkWell(
          key: const Key('cost-total'),
          onTap: onToggle,
          child: SizedBox(
            height: 46,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.totalCost,
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                ),
                Text(
                  rupees(device.costing.totalCost),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  open
                      ? SolarIconsOutline.altArrowDown
                      : SolarIconsOutline.altArrowUp,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
