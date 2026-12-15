import '../../../l10n/value_labels.dart';
import '../../../data/last_payment_method.dart';
import '../../widgets/margins.dart';
import '../../widgets/discard_guard.dart';

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/new_option.dart';

import '../../../domain/common/money.dart';

import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../data/customer_repository.dart';
import '../../widgets/customer_picker.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/imei_scan.dart';
import '../../widgets/imei_scan_card.dart';
import 'technician_picker.dart';
import '../../widgets/form_steps.dart';
import '../../theme/app_theme.dart';
import '../../../app/auth_state.dart';
import '../../widgets/field_help.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/labels/intake_prefill.dart';
import '../../../domain/settings/option_learning.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/service/order_validation.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/pattern_lock.dart';
import '../../../domain/settings/option_set.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/settings/model_choices.dart';
import '../../widgets/model_records.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/photo_strip.dart';
import '../../../data/photo_uploader.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../theme/form_look.dart';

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
/// Returns the saved order, or null when the sheet was closed without one.
Future<ServiceOrder?> openServiceSheet(
  BuildContext context, {
  ServiceOrder? existing,
  IntakePrefill? prefill,
  ServiceOrder? sameVisitAs,
}) async {
  final service = context.read<ServiceRepository>();
  final customers = context.read<CustomerRepository>();
  final settings = context.read<SettingsRepository>();
  final drafts = context.read<DraftStore>();
  // Optional: without it the form has no photo slots (a test may pump it
  // bare).
  PhotoUploader? photos;
  try {
    photos = context.read<PhotoUploader>();
  } on ProviderNotFoundException {
    photos = null;
  }
  Future<Object?> open(ServiceOrder? visit) => showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    // The grab bar is the form header's own, small as on the boards
    // (FormSheetHeader); a swipe down on the header still closes the sheet.
    showDragHandle: false,
    useSafeArea: true,
    // Over the whole app, not inside the tab, so the bottom bar does not
    // sit under the form's own buttons.
    useRootNavigator: true,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        Provider<DraftStore>.value(value: drafts),
        if (photos != null) Provider<PhotoUploader>.value(value: photos),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: GreenWhiteForm(
          child: ServiceIntakeForm(
            existing: existing,
            prefill: visit == null ? prefill : null,
            sameVisitAs: visit,
          ),
        ),
      ),
    ),
  );

  // "Save & add another phone" closes the form with the saved job and opens
  // a fresh one for the same customer, in the same visit, until a plain
  // Save (or closing) ends it.
  ServiceOrder? first;
  var result = await open(sameVisitAs);
  while (result is AnotherPhone) {
    first ??= result.saved;
    if (!context.mounted) return first;
    result = await open(result.saved);
  }
  return first ?? (result is ServiceOrder ? result : null);
}

/// What the form answers with when "Save & add another phone" was pressed.
class AnotherPhone {
  const AnotherPhone(this.saved);

  final ServiceOrder saved;
}

class ServiceIntakeForm extends StatefulWidget {
  const ServiceIntakeForm({
    super.key,
    this.existing,
    this.prefill,
    this.sameVisitAs,
  });

  final ServiceOrder? existing;

  /// Another phone from the same customer as this job: the customer and the
  /// dates are filled in, and the new job joins the visit.
  final ServiceOrder? sameVisitAs;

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

  Customer? _customer;
  String _lockType = 'None';

  /// The staff member on the job (the name is in `_c['technician']`).
  String _technicianUid = '';
  String _advanceMethod = 'Cash';
  DateTime? _receivedAt;
  DateTime? _expectedAt;
  OrderValidation _result = const OrderValidation({}, {});
  bool _submitted = false;

  /// The step on screen: 0 whose phone, 1 lock and issues, 2 money and dates.
  int _step = 0;

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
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
    'imei' => 0,
    'lockType' ||
    'lockValue' ||
    'accessories' ||
    'complaints' ||
    'complaintNotes' => 1,
    _ => 2,
  };

  /// Two boxes side by side (Quoted · Advance, Parts · Labour).
  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 10),
      Expanded(child: b),
    ],
  );

  String get _draftKey => draftKey('service', id: widget.existing?.id);

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      _c[f] = TextEditingController()..addListener(_recompute);
    }
    final e = widget.existing;
    // An edit has no draft to wait for.
    _draftLoaded = e != null;
    if (e != null) {
      _c['customerPhone']!.text = e.customerPhone;
      _c['customerName']!.text = e.customerName;
      _c['brand']!.text = e.brand;
      _c['model']!.text = e.model;
      _c['imei']!.text = e.imei;
      _c['lockValue']!.text = e.lockValue;
      _c['complaintNotes']!.text = e.complaintNotes;
      _c['estimatedPrice']!.text = _money(e.estimatedPrice);
      _c['rawMaterialCost']!.text = _money(e.rawMaterialCost);
      _c['outsideLabourCost']!.text = _money(e.outsideLabourCost);
      _c['advancePaid']!.text = _money(e.advancePaid);
      _c['technician']!.text = e.technician;
      _technicianUid = e.technicianUid;
      _complaints.addAll(e.complaints);
      _accessories.addAll(e.accessories);
      _photos.addAll(e.photos);
      _lockType = e.lockType;
      _advanceMethod = e.advanceMethod;
      _receivedAt = e.receivedAt;
      _expectedAt = e.expectedCompletionAt;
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
      // Where the last advance on this phone was paid (owner, 2026-12-14).
      _advanceMethod = LastPaymentMethod.of(LastPaymentMethod.advance);
      _restoreDraft();
      _applyIncoming();
    }
    _recompute();
  }

  /// What the scan at the top of the form found (see ImeiScanCard).
  final _imeiScan = ImeiScanStatus();

  @override
  void dispose() {
    _imeiScan.dispose();
    for (final c in _c.values) {
      c.dispose();
    }
    _complaintFind.dispose();
    super.dispose();
  }

  static String _money(num v) => v == 0 ? '' : v.toString();

  /// What was handed to the form — a scanned phone, an enquiry's customer,
  /// the visit of the phone just taken in. Applied at the start and again
  /// after the draft loads, so it beats a stale draft: the draft loads a
  /// moment later and used to put yesterday's half-typed customer on the
  /// job.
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
    }
    final visit = widget.sameVisitAs;
    if (visit != null) {
      _c['customerPhone']!.text = visit.customerPhone;
      _c['customerName']!.text = visit.customerName;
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
    if (mounted) _saveDraft();
  }

  Future<void> _readDraft() async {
    final draft = await context.read<DraftStore>().read(_draftKey);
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
      // How the advance was paid comes back too: UPI must not turn into
      // Cash (it put UPI money in the cash figure).
      _advanceMethod = (draft.values['advanceMethod'] ?? _advanceMethod)
          .toString();
      _technicianUid = (draft.values['technicianUid'] ?? '').toString();
      // The scan, the enquiry or the visit still wins over the draft.
      _applyIncoming();
    });
    _recompute();
  }

  void _saveDraft() {
    if (!_draftLoaded) return;
    context.read<DraftStore>().write(_draftKey, {
      for (final e in _c.entries) e.key: e.value.text,
      'complaints': _complaints,
      'accessories': _accessories,
      'photos': _photos,
      'lockType': _lockType,
      'advanceMethod': _advanceMethod,
      'technicianUid': _technicianUid,
    });
  }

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
    customerId: _bookMatch?.id ?? widget.existing?.customerId,
    customerName: _c['customerName']!.text.trim().isNotEmpty
        ? _c['customerName']!.text.trim()
        : _bookMatch?.name ?? '',
    customerPhone: _c['customerPhone']!.text.trim(),
    customerAddress: _c['customerAddress']!.text.trim(),
    brand: _c['brand']!.text.trim(),
    model: _c['model']!.text.trim(),
    imei: _c['imei']!.text.replaceAll(RegExp(r'\D'), ''),
    lockType: _lockType,
    lockValue: _c['lockValue']!.text.trim(),
    accessories: List.of(_accessories),
    complaints: List.of(_complaints),
    complaintNotes: _c['complaintNotes']!.text.trim(),
    photos: List.of(_photos),
    estimatedPrice: asAmount(_c['estimatedPrice']!.text),
    rawMaterialCost: asAmount(_c['rawMaterialCost']!.text),
    outsideLabourCost: asAmount(_c['outsideLabourCost']!.text),
    // Written by the job page, kept through an edit.
    outsideLabourBy: widget.existing?.outsideLabourBy ?? '',
    outsideLabourPayments: widget.existing?.outsideLabourPayments ?? const [],
    finalPrice: widget.existing?.finalPrice,
    warrantyDays: widget.existing?.warrantyDays ?? 0,
    // Kept through an edit: they were written by the job page, not this form.
    partsUsed: widget.existing?.partsUsed ?? const [],
    pickupPayment: widget.existing?.pickupPayment,
    // Credit given at hand-over and what was collected since: written by
    // the hand-over and Collect pages, kept through an edit.
    creditLeft: widget.existing?.creditLeft ?? 0,
    duePayments: widget.existing?.duePayments ?? const [],
    advancePaid: asAmount(_c['advancePaid']!.text),
    advanceMethod: _advanceMethod,
    // Each change to the advance is an entry on the day it was made.
    payments: advanceAfterEdit(
      widget.existing,
      asAmount(_c['advancePaid']!.text),
      _advanceMethod,
      DateTime.now(),
    ),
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

  void _recompute() {
    setState(() => _result = validateOrder(_asOrder()));
    _saveDraft();
  }

  /// Both save paths come through here, so neither can have its own idea of
  /// what a valid order is.
  Future<void> _save({required bool print, bool another = false}) async {
    var order = _asOrder();
    final result = print ? validateJobCard(order) : validateOrder(order);
    setState(() {
      _submitted = true;
      _result = result;
    });
    if (!result.isValid) {
      // Take them to the step, then the field, that needs something; its
      // error is already under it.
      final firstError = ruleText(context, result.errors.values.first);
      final messenger = ScaffoldMessenger.of(context);
      final step = _stepOf(result.errors.keys.first);
      if (step != _step) {
        _goTo(step);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
      }
      final jumped = await jumpToFirstError(
        context,
        result.errors.keys.map(_errorKey),
      );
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

    final newId = 'so-${DateTime.now().millisecondsSinceEpoch}';
    // The first phone of a visit names it: its own id is the visit's.
    if (another && order.id == 'new' && !order.inVisit) {
      order = order.copyWith(visitId: newId);
    }
    final visit = widget.sameVisitAs;
    // Printing saves first, always.
    final stored = await guardSave(context, () async {
      // The job this one was added to joins the visit too, if it was alone.
      if (visit != null && !visit.inVisit) {
        await repo.save(visit.copyWith(visitId: visit.id));
      }
      return repo.save(
        order.id == 'new'
            ? ServiceOrder.fromMap(newId, {
                ...order.toMap(),
                'createdAt': DateTime.now().toIso8601String(),
              })
            : order,
      );
    });
    if (stored == null) {
      return;
    }
    await drafts.clear(_draftKey);
    if (order.advancePaid > 0) {
      unawaited(
        LastPaymentMethod.remember(LastPaymentMethod.advance, _advanceMethod),
      );
    }

    // The customer joins the book if they are new — after the save, unawaited.
    unawaited(
      fileCustomer(
        customers,
        name: order.customerName,
        phone: order.customerPhone,
        address: _c['customerAddress']!.text,
      ),
    );

    // Filed AFTER the save, and nothing waits on it. A brand joining a
    // dropdown must never be able to fail the order that was just taken in.
    final filing = settings.learn(
      serviceIntakeValues(
        brand: order.brand,
        model: order.model,
        complaints: order.complaints,
        accessories: order.accessories,
        lockType: order.lockType,
      ),
    );

    if (!mounted) return;
    navigator.pop(another ? AnotherPhone(stored) : stored);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          another
              ? context.l10n.savedAddAnother(stored.orderNumber)
              : print
              ? context.l10n.savedJobCard(stored.orderNumber)
              : context.l10n.savedNamed(stored.orderNumber),
        ),
        // A new job: straight to its page (print, WhatsApp, status).
        action: another || widget.existing != null || router == null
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
  static Key _errorKey(String rule) => Key(switch (rule) {
    'customer' => 'service-customerSearch',
    'complaints' => 'service-complaintFind',
    'costs' => 'service-rawMaterialCost',
    'expectedCompletionAt' => 'service-expectedAt',
    _ => 'service-$rule',
  });

  @override
  String formState() => formFingerprint(_asOrder().toMap());

  /// The X: asks only when something was changed (report 2 #8).
  Future<void> _discard() {
    final drafts = context.read<DraftStore>();
    return closeForm(onDiscard: () => drafts.clear(_draftKey));
  }

  @override
  Widget build(BuildContext context) {
    final order = _asOrder();
    final errors = _submitted
        ? ruleTexts(context, _result.errors)
        : <String, String>{};

    final labels = [
      context.l10n.repStepCustomer,
      context.l10n.repStepLock,
      context.l10n.repStepMoney,
    ];
    final titles = [
      context.l10n.repStepCustomerQ,
      context.l10n.repStepLockQ,
      context.l10n.repStepMoney,
    ];
    final problems = {
      if (_submitted)
        for (final k in _result.errors.keys) _stepOf(k),
    };
    final steps = <List<Widget>>[
      [
        // Scan first: the IMEI, brand and model below fill in from it.
        ImeiScanCard(
          status: _imeiScan,
          // The phone is in the hand. If it switches on, *#06# puts the
          // IMEI barcode on its own screen.
          hint: context.l10n.imeiScanPointPhone,
          onImei: (first, _) {
            _c['imei']!.text = first;
            _recompute();
          },
          onFill: (brand, model) {
            if (brand != null) _c['brand']!.text = brand;
            if (model != null) _c['model']!.text = model;
            _recompute();
          },
          brand: () => _c['brand']!.text,
          model: () => _c['model']!.text,
          shopBrands: () => _shopSettings.list(OptionKind.brands).values,
        ),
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
        ]),
        _Section(null, [
          _field(
            'brand',
            'Brand',
            errors,
            required: true,
            search: context.l10n.pickSearchBrand,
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
          ),
          PickRow(
            typed: _c['model']!.text,
            keyPrefix: 'model',
            // Only this brand's models. A flat list of four hundred is
            // unusable, and "Galaxy A54" under Apple is a mistake nobody
            // catches.
            values: _modelChoices(context),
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
          _field(
            'imei',
            'IMEI',
            errors,
            keyboard: TextInputType.number,
            // Short label, the advice under the box (#21).
            help: context.l10n.imeiOffPhoneHint,
            // The phone is in the hand. If it switches on, *#06# puts the
            // IMEI barcode on its own screen.
            suffix: ImeiScanButton(
              hint: context.l10n.imeiScanPointPhone,
              onScanned: (first, _) {
                _c['imei']!.text = first;
                _recompute();
              },
            ),
          ),
          // A phone this shop fixed before, still under its warranty: said
          // at the counter, so a warranty claim is not charged again.
          Builder(
            builder: (context) {
              final hit = warrantyMatch(
                context.read<ServiceRepository>().orders,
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
        _Section(null, [
          // Four or five answers: one tap each, no menu to open.
          Text(
            context.l10n.lock,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          PickRow(
            key: const Key('service-lockType'),
            values: _lockTypeOptions,
            typed: _lockType,
            keyPrefix: 'lock',
            onPicked: (t) {
              setState(() => _lockType = t);
              _recompute();
            },
            addLabel: context.l10n.addOptionNamed,
            onAdd: (t) {
              fileOption(context, OptionKind.lockTypes, t);
              setState(() => _lockType = t);
              _recompute();
            },
          ),
          // A phone that cannot be unlocked cannot be tested, and an
          // untested job comes straight back.
          // A pattern is drawn, not typed: the person at the counter is
          // copying a shape off the phone in front of them.
          if (_lockType == 'Pattern') ...[
            Text(
              context.l10n.patternTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            // Drawn in its own sheet, behind a button: a pad in the middle
            // of a scrolling form caught ordinary scrolls as patterns (#3).
            Row(
              children: [
                if (_c['lockValue']!.text.trim().isNotEmpty) ...[
                  PatternView(value: _c['lockValue']!.text, size: 90),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pattern-open'),
                    onPressed: () async {
                      final drawn = await drawPatternSheet(
                        context,
                        initial: _c['lockValue']!.text,
                      );
                      if (drawn == null) return;
                      setState(() => _c['lockValue']!.text = drawn);
                      _recompute();
                    },
                    icon: const Icon(SolarIconsOutline.routing),
                    label: Text(
                      _c['lockValue']!.text.trim().isEmpty
                          ? context.l10n.patternDrawButton
                          : context.l10n.patternRedraw,
                    ),
                  ),
                ),
              ],
            ),
            if (errors['lockValue'] != null)
              Text(
                errors['lockValue']!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
          ] else if (_lockType != 'None')
            // A finger or a face goes home with the customer: what opens the
            // phone after a restart is the code behind it.
            _field(
              'lockValue',
              _lockType == 'Fingerprint' || _lockType == 'Face Unlock'
                  ? context.l10n.lockBackupCode
                  : context.l10n.code,
              errors,
            ),
          Text(
            context.l10n.leftWithTheDevice,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          ToggleRow(
            values: _accessoryOptions,
            picked: _accessories.toSet(),
            keyPrefix: 'accessory',
            onToggle: (a, on) {
              setState(() => on ? _accessories.add(a) : _accessories.remove(a));
              _recompute();
            },
            onAdd: (a) {
              fileOption(context, OptionKind.accessories, a);
              setState(() => _accessories.add(a));
              _recompute();
            },
          ),
        ]),
        _Section(context.l10n.issuesAndComplaints, required: true, [
          // The job card and the final bill are both built from these, which
          // is why they come off one shared list rather than being typed.
          // One row, the shop's most common first; typing finds the rest.
          TextField(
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
          const SizedBox(height: 10),
          _field(
            'complaintNotes',
            context.l10n.whatTheCustomerSaid,
            errors,
            lines: 3,
          ),
        ]),
        // What it looked like when it came in: scratches, a cracked back.
        PhotoStrip(
          keyPrefix: 'intake-photo',
          photos: _photos,
          onAdd: (url) async {
            setState(() => _photos.add(url));
            _saveDraft();
          },
          onRemove: (url) {
            setState(() => _photos.remove(url));
            _saveDraft();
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
            ),
            _field(
              'advancePaid',
              context.l10n.advancePaid,
              errors,
              keyboard: TextInputType.number,
            ),
          ),
          // How the advance came in, for the day's report.
          if (asAmount(_c['advancePaid']!.text) > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceRow(
                values: const ['Cash', 'UPI', 'Card'],
                selected: _advanceMethod,
                labelOf: (m) => shopValue(context, m),
                keyOf: (m) => Key('advance-$m'),
                onPicked: (m) {
                  setState(() => _advanceMethod = m);
                  _saveDraft();
                },
              ),
            ),
          // Staff without "see cost and profit" type the costs on a new
          // job only, and never see the profit (report 2 #1, the same rule
          // as the handset form).
          if (canSeeMargins(context) || widget.existing == null) ...[
            _pair(
              _field(
                'rawMaterialCost',
                context.l10n.rawMaterial,
                errors,
                keyboard: TextInputType.number,
              ),
              _field(
                'outsideLabourCost',
                context.l10n.outsideLabour,
                errors,
                keyboard: TextInputType.number,
              ),
            ),
            if (errors.containsKey('costs')) _ErrorText(errors['costs']!),
          ],
          if (canSeeMargins(context)) ...[
            // Live, so a quote below cost is visible before it is given.
            Container(
              key: const Key('service-profit'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: order.quotedAtALoss
                    ? context.shopColors.stopSoft
                    : context.shopColors.goodSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    SolarIconsOutline.wallet,
                    size: 18,
                    color: order.quotedAtALoss
                        ? context.shopColors.stop
                        : context.shopColors.good,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.costsProfitNamed(
                        formatIndianNumber(order.costs),
                        formatIndianNumber(order.estimatedProfit),
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: order.quotedAtALoss
                            ? context.shopColors.stop
                            : context.shopColors.good,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // At most a third of the line: a longer language wraps to
                  // two lines here instead of running past the edge.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Text(
                      context.l10n.ownerOnly,
                      maxLines: 2,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.shopColors.good,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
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
              _saveDraft();
            },
          ),
          const SizedBox(height: 10),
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
        if (_result.hasWarnings) _Warnings(warnings: _result.warnings),
      ],
    ];

    return Scaffold(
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
              onClose: _discard,
              bar: FormStepBar(
                step: _step,
                labels: labels,
                problems: problems,
                onTap: _goTo,
              ),
            ),
            Expanded(
              child: ListView(
                // A fresh scroll position per step: Next lands at the top.
                key: ValueKey('repair-step-$_step'),
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                children: [
                  // The scan row, where a step has one, comes first; then
                  // the step's question (the boards, 2026-12-08).
                  if (_step == 0) steps[0].first,
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: Text(
                      titles[_step],
                      key: Key('repair-step-title-$_step'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ...(_step == 0 ? steps[0].skip(1) : steps[_step]),
                ],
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
                      onPressed: () => _goTo(_step + 1),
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
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      FormBackCircle(
                        size: 56,
                        onPressed: () => _goTo(_step - 1),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('service-save-print'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: const Size.fromHeight(56),
                          ),
                          onPressed: () => _save(print: true),
                          icon: const Icon(SolarIconsOutline.printer, size: 20),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(context.l10n.saveAndPrint, maxLines: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          key: const Key('service-save'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                          ),
                          onPressed: () => _save(print: false),
                          child: Text(context.l10n.save),
                        ),
                      ),
                    ],
                  ),
                  // The same customer brought more than one phone.
                  if (widget.existing == null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('service-save-another'),
                      onPressed: () => _save(print: false, another: true),
                      icon: const Icon(SolarIconsOutline.addCircle),
                      label: Text(context.l10n.saveAddAnotherPhone),
                    ),
                  ],
                ],
              ),
      ),
    );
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

  List<String> get _lockTypeOptions {
    final values = _withExisting(OptionKind.lockTypes, [_lockType]);
    // 'None' has to be offerable even if somebody removed it from settings:
    // it is the value a form opens on.
    return values.contains('None') ? values : ['None', ...values];
  }

  List<String> get _complaintOptions =>
      _withExisting(OptionKind.complaintTypes, _complaints);

  List<String> get _accessoryOptions =>
      _withExisting(OptionKind.accessories, _accessories);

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
  }) => Semantics(
    // Each box its own node, reported where it is drawn (report 2 #14).
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NextWhenFull(
        digits: maxDigitsFor(key),
        controller: _c[key]!,
        child: TextField(
          textInputAction: lines == 1
              ? TextInputAction.next
              : TextInputAction.newline,
          key: Key('service-$key'),
          controller: _c[key],
          keyboardType: keyboardFor(key) ?? keyboard,
          textCapitalization: capitalizationFor(key),
          maxLines: lines,
          // The app-wide typing rule for this kind of box (input_rules.dart).
          inputFormatters: inputRuleFor(key),
          maxLength: maxDigitsFor(key),
          decoration: InputDecoration(
            label: FieldLabel(label, required: required),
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
  );
}

const List<String> _fields = [
  'customerPhone',
  'customerName',
  'customerAddress',
  'brand',
  'model',
  'imei',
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
  const _Section(this.title, this.children, {this.required = false});

  /// No name: the fields carry their own (the boards have no heading
  /// over them).
  final String? title;
  final List<Widget> children;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title case final t?)
        FormSection(t, required: required)
      else
        const SizedBox(height: 8),
      ...children,
    ],
  );
}

class _Warnings extends StatelessWidget {
  const _Warnings({required this.warnings});

  final Map<String, String> warnings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.worthALook, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            // Warnings never block a save: a goodwill repair and a phone taken
            // in at closing time are decisions, not mistakes.
            for (final w in warnings.values) Text('• ${ruleText(context, w)}'),
          ],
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
