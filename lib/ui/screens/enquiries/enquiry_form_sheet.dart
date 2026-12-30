import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart';
import '../../widgets/typed_count.dart';

import '../../../l10n/value_labels.dart';
import '../../widgets/plain_notes.dart';
import '../../widgets/discard_guard.dart';
import '../../widgets/customer_picker.dart';

import 'dart:async';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../widgets/new_option.dart';

import '../../../app/auth_state.dart';
import '../service/technician_picker.dart';

import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../data/customer_repository.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/enquiries/enquiry.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/settings/option_learning.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../domain/settings/option_set.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/settings/model_choices.dart';
import '../../widgets/model_records.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/bar_safe_area.dart';

/// RECORDING A WALK-IN QUESTION
///
/// Short on purpose. A long form at the counter does not get filled in, and an
/// enquiry that was not written down is worth nothing at all — so the only
/// required fields are a number to ring back on and one line saying what was
/// asked.
///
/// The follow-up date is the field that makes the record useful, so the form
/// offers it with a sensible default rather than leaving it empty and hoping.
/// [initialPhone] and [initialName]: who a new enquiry starts with (from
/// the customer's page).
Future<void> openEnquirySheet(
  BuildContext context, {
  Enquiry? existing,
  String initialPhone = '',
  String initialName = '',
}) async {
  final repo = context.read<EnquiryRepository>();
  final customers = context.read<CustomerRepository>();
  final settings = context.read<SettingsRepository>();
  final drafts = context.read<DraftStore>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // No swipe-down close: a slip of the thumb lost a half-filled form
    // (owner, 2026-12-17). Back, a tap outside and the X close it, and
    // they ask first once something was typed (DiscardGuard.guardClose).
    showDragHandle: false,
    enableDrag: false,
    useSafeArea: true,
    // Over the whole app, not inside the tab, so the bottom bar does not
    // sit under the form's own buttons.
    useRootNavigator: true,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider<EnquiryRepository>.value(value: repo),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        Provider<DraftStore>.value(value: drafts),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: EnquiryForm(
          existing: existing,
          initialPhone: initialPhone,
          initialName: initialName,
        ),
      ),
    ),
  );
}

class EnquiryForm extends StatefulWidget {
  const EnquiryForm({
    super.key,
    this.existing,
    this.initialPhone = '',
    this.initialName = '',
  });

  final Enquiry? existing;

  /// The customer a new enquiry starts with (opened from their page).
  final String initialPhone;
  final String initialName;

  @override
  State<EnquiryForm> createState() => _EnquiryFormState();
}

class _EnquiryFormState extends State<EnquiryForm>
    with DiscardGuard<EnquiryForm> {
  final _c = <String, TextEditingController>{};

  Customer? _customer;
  String _about = '';
  DateTime? _followUpAt;

  /// Other phones asked about ("Brand Model"), after the one in the boxes.
  final _moreModels = <String>[];

  /// The staff member who took it (their name is in `_c['handledBy']`).
  String _handledByUid = '';
  EnquiryValidation _result = const EnquiryValidation({}, {});
  bool _submitted = false;

  /// True while the form fills itself as it opens: nothing is written to the
  /// draft until the worker changes something, so a form opened for one
  /// customer never writes over a draft kept for somebody else (bug review
  /// 44).
  bool _filling = true;

  /// True once the draft is this form's own: filled back in from it, or
  /// written by what the worker did. Only then does the X clear it.
  bool _ownsDraft = false;

  String get _draftKey => draftKey('enquiry', id: widget.existing?.id);

  /// Every change is written to the draft as it is typed, so closing the
  /// sheet by accident loses nothing.
  @override
  // Only a new one is filled back in from its draft; an edit is not.
  bool get keepsDraftOnClose => widget.existing == null;

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      _c[f] = TextEditingController()..addListener(_recompute);
    }
    final e = widget.existing;
    if (e != null) {
      _c['customerPhone']!.text = e.customerPhone;
      _c['customerName']!.text = e.customerName;
      _c['question']!.text = e.question;
      _c['brand']!.text = e.brand;
      _c['model']!.text = e.model;
      _c['budget']!.text = e.budget == 0 ? '' : e.budget.toString();
      _c['maxBudget']!.text = e.maxBudget == 0 ? '' : e.maxBudget.toString();
      _c['quotedPrice']!.text = e.quotedPrice == 0
          ? ''
          : e.quotedPrice.toString();
      _c['handledBy']!.text = e.handledBy;
      _handledByUid = e.handledByUid;
      _c['notes']!.text = e.notes;
      _about = e.about;
      _moreModels.addAll(e.moreModels);
      _followUpAt = e.followUpAt;
      // The address is kept on the customer, not the enquiry: shown again
      // from their record so an edit does not open with an empty box (E10).
      final known = _customerOf(e);
      if (known != null && _c['customerAddress']!.text.trim().isEmpty) {
        _c['customerAddress']!.text = known.address;
      }
    } else {
      // Two days out: long enough that the answer may have changed, short
      // enough that the customer has not gone elsewhere. Editable, and the
      // X next to it clears it for an enquiry answered on the spot.
      final now = DateTime.now();
      _followUpAt = DateTime(now.year, now.month, now.day + 2, 11);
      // Taken by whoever is signed in, unless somebody else is picked.
      try {
        final me = context.read<AuthState>().user;
        _c['handledBy']!.text = me?.label ?? '';
        _handledByUid = me?.uid ?? '';
      } on ProviderNotFoundException {
        // A test pumping the form bare.
      }
      if (widget.initialPhone.isNotEmpty || widget.initialName.isNotEmpty) {
        // Opened for this customer: their name and number, not a draft
        // kept for somebody else.
        _c['customerPhone']!.text = widget.initialPhone;
        _c['customerName']!.text = widget.initialName;
        final known = _bookMatch;
        if (known != null) _c['customerAddress']!.text = known.address;
      } else {
        _restoreDraft();
      }
    }
    _recompute();
    _filling = false;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    final draft = await context.read<DraftStore>().read(_draftKey);
    if (draft == null || draft.isEmpty || !mounted) return;
    _ownsDraft = true;
    setState(() {
      for (final entry in draft.values.entries) {
        final c = _c[entry.key];
        if (c != null) c.text = (entry.value ?? '').toString();
      }
      _about = (draft.values['about'] ?? '').toString();
      // A cleared date comes back cleared; a draft kept before these were in
      // it keeps the form's own (B-24).
      if (draft.values.containsKey('followUpAt')) {
        _followUpAt = DateTime.tryParse('${draft.values['followUpAt']}');
      }
      if (draft.values.containsKey('handledByUid')) {
        _handledByUid = '${draft.values['handledByUid']}';
      }
      final more = draft.values['moreModels'];
      if (more is Iterable) {
        _moreModels
          ..clear()
          ..addAll(more.map((m) => '$m'));
      }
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

  /// The customer an enquiry being edited points at: by its customer id,
  /// else by its number. Hidden customers count; null with no book.
  Customer? _customerOf(Enquiry e) {
    try {
      final book = context.read<CustomerRepository>();
      final id = e.customerId;
      return (id != null && id.isNotEmpty ? book.byId(id) : null) ??
          book.byPhone(e.customerPhone);
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The customer link to save. The one in the book for the number typed;
  /// else the old link, but only while the number is still the one it was
  /// saved with — a changed number is a different person (E8).
  String? get _customerId {
    final match = _bookMatch;
    if (match != null) return match.id;
    final old = widget.existing;
    if (old == null) return null;
    return samePhone(old.customerPhone, _c['customerPhone']!.text)
        ? old.customerId
        : null;
  }

  Enquiry _asEnquiry() => Enquiry(
    id: widget.existing?.id ?? 'new',
    customerId: _customerId,
    customerName: _c['customerName']!.text.trim().isNotEmpty
        ? _c['customerName']!.text.trim()
        : _bookMatch?.name ?? '',
    customerPhone: _c['customerPhone']!.text.trim(),
    about: _about,
    question: _c['question']!.text.trim(),
    brand: _c['brand']!.text.trim(),
    model: _c['model']!.text.trim(),
    moreModels: List.of(_moreModels),
    budget: asAmount(_c['budget']!.text),
    maxBudget: asAmount(_c['maxBudget']!.text),
    quotedPrice: asAmount(_c['quotedPrice']!.text),
    status: widget.existing?.status ?? 'Open',
    outcomeRef: widget.existing?.outcomeRef ?? '',
    notes: _c['notes']!.text.trim(),
    handledBy: _c['handledBy']!.text.trim(),
    handledByUid: _handledByUid,
    askedAt: widget.existing?.askedAt,
    followUpAt: _followUpAt,
    closedAt: widget.existing?.closedAt,
    createdAt: widget.existing?.createdAt,
  );

  void _recompute() {
    setState(
      () => _result = validateEnquiry(
        _asEnquiry(),
        now: DateTime.now(),
        previousFollowUp: widget.existing?.followUpAt,
      ),
    );
    if (_filling) return;
    _ownsDraft = true;
    context.read<DraftStore>().write(_draftKey, {
      for (final e in _c.entries) e.key: e.value.text,
      'about': _about,
      'moreModels': _moreModels,
      'followUpAt': _followUpAt?.toIso8601String() ?? '',
      'handledByUid': _handledByUid,
    });
  }

  Future<void> _save() async {
    final enquiry = _asEnquiry();
    final result = validateEnquiry(
      enquiry,
      now: DateTime.now(),
      previousFollowUp: widget.existing?.followUpAt,
    );
    setState(() {
      _submitted = true;
      _result = result;
    });
    if (!result.isValid) {
      // To the first field that needs something; its error is under it.
      final firstError = ruleText(context, result.errors.values.first);
      final said = ScaffoldMessenger.of(context);
      final jumped = await jumpToFirstError(
        context,
        result.errors.keys.map(
          (rule) => Key(
            rule == 'customerPhone'
                ? 'enquiry-customerSearch'
                : 'enquiry-$rule',
          ),
        ),
      );
      if (!jumped) said.showSnackBar(SnackBar(content: Text(firstError)));
      return;
    }

    final repo = context.read<EnquiryRepository>();
    final settings = context.read<SettingsRepository>();
    final customers = context.read<CustomerRepository>();
    final drafts = context.read<DraftStore>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final stored = await guardSave(
      context,
      () => repo.save(
        enquiry.id == 'new'
            ? Enquiry.fromMap('enq-${DateTime.now().millisecondsSinceEpoch}', {
                ...enquiry.toMap(),
                'createdAt': DateTime.now().toIso8601String(),
              })
            : enquiry,
      ),
    );
    if (stored == null) {
      return;
    }
    await drafts.clear(_draftKey);
    unawaited(
      fileCustomer(
        customers,
        name: enquiry.customerName,
        phone: enquiry.customerPhone,
        address: _c['customerAddress']!.text,
      ),
    );

    // Filed after the save and not waited on: a brand joining a dropdown must
    // never be able to fail the enquiry that was just recorded.
    final filing = settings.learn(
      purchaseValues(brand: enquiry.brand, model: enquiry.model),
    );

    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.savedColon(stored.headline))),
    );
    await filing;
  }

  @override
  String formState() => formFingerprint(_asEnquiry().toMap());

  /// The X: asks only when something was changed (report 2 #8).
  Future<void> _discard() {
    final drafts = context.read<DraftStore>();
    // A draft kept for somebody else is left alone (bug review 44).
    return closeForm(
      onDiscard: _ownsDraft ? () => drafts.clear(_draftKey) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final errors = _submitted
        ? ruleTexts(context, _result.errors)
        : const <String, String>{};
    final settings = context.watch<SettingsRepository>().settings;

    final wholeForm = Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null
              ? context.l10n.recordAnEnquiry
              : context.l10n.editEnquiry,
        ),
        leading: IconButton(
          key: const Key('form-close'),
          icon: const Icon(SolarIconsOutline.closeCircle),
          tooltip: context.l10n.discardThisDraft,
          onPressed: _discard,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Section(
            context.l10n.whoAsked,
            help: context.l10n.pointIsRingingBack,
            [
              CustomerPicker(
                keyPrefix: 'enquiry',
                nameController: _c['customerName']!,
                phoneController: _c['customerPhone']!,
                addressController: _c['customerAddress']!,
                errorText: errors['customerPhone'],
                onPicked: (c) {
                  setState(() {
                    _customer = c;
                    _c['customerName']!.text = c.name;
                    _c['customerPhone']!.text = c.phone;
                    _c['customerAddress']!.text = c.address;
                  });
                  _recompute();
                },
                onCleared: () {
                  setState(() => _customer = null);
                  _recompute();
                },
              ),
            ],
          ),
          _Section(context.l10n.whatTheyAsked, [
            // One sideways row, not a pop-up list.
            Text(
              context.l10n.about,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ChoiceRow<String>(
              key: const Key('enquiry-about'),
              values: _aboutOptions,
              selected: _about.isEmpty ? null : _about,
              labelOf: (a) => shopValue(context, a),
              keyOf: (a) => Key('about-$a'),
              onPicked: (a) {
                setState(() => _about = a);
                _recompute();
              },
            ),
            const SizedBox(height: 10),
            _field(
              'question',
              context.l10n.whatTheyAsked,
              errors,
              lines: 3,
              help: context.l10n.inTheirWordsHelp,
              // Needed only when no topic is picked above (FM #47).
              required: _about.isEmpty,
            ),
            _field('brand', context.l10n.brandIfNamed, errors),
            PickRow(
              typed: _c['brand']!.text,
              keyPrefix: 'brand',
              values: byUse(
                settings.list(OptionKind.brands).values,
                context.read<EnquiryRepository>().enquiries.map((e) => e.brand),
              ),
              onPicked: (v) {
                _c['brand']!.text = v;
                _recompute();
              },
              addLabel: context.l10n.addOptionNamed,
              onAdd: (v) {
                fileOption(context, OptionKind.brands, v);
                _c['brand']!.text = v;
                _recompute();
              },
            ),
            _field('model', context.l10n.modelIfNamed, errors),
            // No brand yet: every model in Settings as "Brand Model", so one
            // tap fills both and nothing is typed.
            if (_c['brand']!.text.trim().isEmpty)
              Builder(
                builder: (context) {
                  final byLabel = <String, (String, String)>{
                    for (final b in settings.brands)
                      for (final m in settings.modelsFor(b).values)
                        '$b $m': (b, m),
                  };
                  return PickRow(
                    typed: _c['model']!.text,
                    keyPrefix: 'model',
                    values: byLabel.keys.toList(),
                    onPicked: (v) {
                      final (brand, model) = byLabel[v]!;
                      _c['brand']!.text = brand;
                      _c['model']!.text = model;
                      _recompute();
                    },
                  );
                },
              )
            else
              PickRow(
                typed: _c['model']!.text,
                keyPrefix: 'model',
                values: modelChoices(
                  settings.modelsFor(_c['brand']!.text),
                  _c['brand']!.text,
                  modelRecords(context),
                ),
                onPicked: (v) {
                  _c['model']!.text = v;
                  _recompute();
                },
                addLabel: context.l10n.addOptionNamed,
                onAdd: (v) {
                  context.read<SettingsRepository>().addModel(
                    _c['brand']!.text.trim(),
                    v,
                  );
                  _c['model']!.text = v;
                  _recompute();
                },
              ),
            // More than one phone: the one in the boxes goes on the list
            // and the boxes are free for the next (owner's ask).
            if (_moreModels.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final m in _moreModels) ...[
                      InputChip(
                        key: Key('enquiry-more-$m'),
                        label: Text(m),
                        onDeleted: () {
                          setState(() => _moreModels.remove(m));
                          _recompute();
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            // As wide as the boxes above it, like every "Add another"
            // (owner, 2026-12-22).
            AddAnotherButton(
              key: const Key('enquiry-add-model'),
              onPressed: () {
                final device = [
                  _c['brand']!.text.trim(),
                  _c['model']!.text.trim(),
                ].where((p) => p.isNotEmpty).join(' ');
                if (device.isEmpty || _moreModels.contains(device)) return;
                setState(() {
                  _moreModels.add(device);
                  _c['brand']!.clear();
                  _c['model']!.clear();
                });
                _recompute();
              },
              label: context.l10n.addAnotherModel,
            ),
          ]),
          _Section(context.l10n.money, [
            _field(
              'budget',
              context.l10n.whatTheyWouldSpend,
              errors,
              keyboard: TextInputType.number,
              // Zero is not the same as a zero budget.
              help: context.l10n.leaveEmptyIfNotSaid,
            ),
            _field(
              'maxBudget',
              context.l10n.maximumBudget,
              errors,
              keyboard: TextInputType.number,
              help: context.l10n.leaveEmptyIfNotSaid,
            ),
            _field(
              'quotedPrice',
              context.l10n.whatTheyWereQuoted,
              errors,
              keyboard: TextInputType.number,
            ),
          ]),
          _Section(context.l10n.followUp, [
            DayTimeField(
              key: const Key('enquiry-followUpAt'),
              error: _submitted && errors['followUpAt'] != null
                  ? ruleText(context, errors['followUpAt']!)
                  : null,
              fieldKey: 'enquiry-followup',
              label: Text(context.l10n.ringThemBackOn),
              value: _followUpAt,
              // Not an error: plenty of enquiries are answered on the spot.
              // But it will not come up again on its own.
              emptyText: context.l10n.notSetWillNotComeUp,
              defaultHour: 11,
              // Today or later (FM #22).
              first: DateTime.now(),
              last: DateTime(DateTime.now().year + 2),
              onPicked: (d) {
                setState(() => _followUpAt = d);
                _recompute();
              },
              clearTooltip: context.l10n.noFollowUpNeeded,
              onCleared: () {
                setState(() => _followUpAt = null);
                _recompute();
              },
            ),
            // Picked from the staff, not typed.
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                context.l10n.takenBy,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            TechnicianPicker(
              key: const Key('enquiry-handledBy'),
              uid: _handledByUid,
              name: _c['handledBy']!.text,
              onPicked: (uid, name) {
                setState(() {
                  _handledByUid = uid;
                  _c['handledBy']!.text = name;
                });
                _recompute();
              },
            ),
            const SizedBox(height: 12),
            _field('notes', context.l10n.notes, errors, lines: 3),
          ]),
          if (_result.hasWarnings) PlainNotes(_result.warnings.values),
        ],
      ),
      bottomNavigationBar: BarSafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(onPressed: _save, child: Text(context.l10n.save)),
        ),
      ),
    );
    return guardClose(wholeForm, onClose: _discard);
  }

  /// The shop's list, plus whatever this record already carries, so a value
  /// from an older build does not vanish from the dropdown — and a dropdown
  /// whose value is not among its items throws.
  List<String> get _aboutOptions {
    final existing = _about.trim();
    if (existing.isEmpty || kEnquiryAbout.contains(existing)) {
      return kEnquiryAbout;
    }
    return [existing, ...kEnquiryAbout];
  }

  Widget _field(
    String key,
    String label,
    Map<String, String> errors, {
    TextInputType? keyboard,
    int lines = 1,
    String? help,
    bool required = false,
  }) => Semantics(
    // Each box its own node, reported where it is drawn (report 2 #14).
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CountAbove(
        box: _c[key]!,
        most: maxDigitsFor(key),
        help: help,
        name: label,
        child: NextWhenFull(
          digits: maxDigitsFor(key),
          controller: _c[key]!,
          child: BigBox(
            controller: _c[key]!,
            lines: lines,
            child: TextField(
              textInputAction: lines == 1
                  ? TextInputAction.next
                  : TextInputAction.newline,
              key: Key('enquiry-$key'),
              controller: _c[key],
              keyboardType: keyboardFor(key) ?? keyboard,
              textCapitalization: capitalizationFor(key),
              maxLines: lines,
              // The app-wide typing rule for this kind of box (input_rules.dart).
              inputFormatters: inputRuleFor(key),
              maxLength: maxDigitsFor(key),
              buildCounter: noCounter,
              decoration: InputDecoration(
                label: FieldLabel(label, required: required),
                errorText: errors[key],
              ),
            ),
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
  'question',
  'brand',
  'model',
  'budget',
  'maxBudget',
  'quotedPrice',
  'handledBy',
  'notes',
];

class _Section extends StatelessWidget {
  const _Section(this.title, this.children, {this.help});

  /// Behind the (i) after the title.
  final String? help;

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (help case final h?)
        Row(
          children: [
            Flexible(child: FormSection(title)),
            HelpButton(title: title, body: h, size: 18),
          ],
        )
      else
        FormSection(title),
      ...children,
    ],
  );
}
