import 'dart:async';

import '../../widgets/typed_count.dart';

import '../../widgets/discard_guard.dart';
import '../../widgets/id_details_editor.dart';
import '../../widgets/address_fields.dart';
import '../../widgets/id_proof_field.dart';
import '../../widgets/id_card_address.dart';
import '../../../domain/customers/id_proof.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';
import '../../../domain/common/phone.dart';
import '../../../data/customer_repository.dart';
import '../../widgets/save_guard.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/customers/customer.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/photo_uploader.dart';
import '../../widgets/field_help.dart' show HelpAbove;
import '../../widgets/form_steps.dart' show FormSheetHeader;
import '../../theme/form_look.dart' show GreenWhiteForm;
import '../../widgets/bar_safe_area.dart';

/// ADDING SOMEONE TO THE BOOK
///
/// Short, because a long form at the counter does not get filled in. The
/// number is the only required field: a walk-in who gives nothing else is
/// still a customer, and refusing the record means the repair goes in under
/// nobody.
///
/// A number already in the book is refused with the name it is under, so the
/// person adding it can go and look rather than making a second record.
Future<Customer?> openCustomerSheet(
  BuildContext context, {
  Customer? existing,
  String? phone,
}) {
  final repo = context.read<CustomerRepository>();
  final drafts = context.read<DraftStore>();
  // Optional: without it the ID photos have no slots to add to (a test may
  // pump the form bare).
  PhotoUploader? photos;
  try {
    photos = context.read<PhotoUploader>();
  } on ProviderNotFoundException {
    photos = null;
  }
  return showModalBottomSheet<Customer>(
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
    // Slow enough to see it come up from the bottom (owner, 2026-12-19).
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 420),
      reverseDuration: Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
    builder: (_) => MultiProvider(
      providers: [
        Provider<DraftStore>.value(value: drafts),
        ChangeNotifierProvider<CustomerRepository>.value(value: repo),
        if (photos != null) Provider<PhotoUploader>.value(value: photos),
      ],
      // A sheet like the other forms: what it was opened from shows above.
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: GreenWhiteForm(
          child: CustomerForm(existing: existing, initialPhone: phone),
        ),
      ),
    ),
  );
}

class CustomerForm extends StatefulWidget {
  const CustomerForm({super.key, this.existing, this.initialPhone});

  final Customer? existing;

  /// Prefilled when the counter searched a number, found nobody, and chose to
  /// add them. Making them read it out again is how the number got mistyped.
  final String? initialPhone;

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm>
    with DiscardGuard<CustomerForm> {
  final _c = <String, TextEditingController>{};
  Map<String, String> _errors = const {};
  bool _submitted = false;
  final _idProof = TextEditingController();
  String _idDetails = '';

  /// Photos of their ID cards, several at once from the gallery or the
  /// camera (C3). Kept on the customer record.
  final List<String> _idPhotos = [];

  /// The book, held from the start: a photo still going up when Save was
  /// pressed arrives after the form has closed (see [_keepPhotoAfterClose]).
  late final CustomerRepository _repo;

  /// The record this form saved, once it has.
  String? _savedId;

  /// True while the form fills itself as it opens: nothing is written to the
  /// draft until the worker changes something, so a form opened for one
  /// number never writes over a draft kept for somebody else (bug review 44).
  bool _filling = true;

  /// True once the draft is this form's own: filled back in from it, or
  /// written by what the worker typed. Only then does the X clear it.
  bool _ownsDraft = false;

  String get _draftKey => draftKey('customer', id: widget.existing?.id);

  /// Not "kept as a draft" on Back: the draft holds the typed boxes of a
  /// new customer only, not the ID card or its details, and an edit is never
  /// filled back in from it. So Back asks the X's question instead.
  @override
  bool get keepsDraftOnClose => false;

  @override
  void initState() {
    super.initState();
    _repo = context.read<CustomerRepository>();
    for (final f in _fields) {
      _c[f] = TextEditingController()..addListener(_revalidate);
    }
    final e = widget.existing;
    if (e != null) {
      _c['name']!.text = e.name;
      _c['phone']!.text = e.phone;
      _c['altPhone']!.text = e.altPhone;
      _c['email']!.text = e.email;
      _c['address']!.text = e.address;
      _c['notes']!.text = e.notes;
      _idProof.text = joinIdProof(e.idType, e.idNumber);
      _idDetails = e.idDetails;
      _idPhotos.addAll(e.idPhotos);
    } else {
      if (widget.initialPhone != null) {
        _c['phone']!.text = widget.initialPhone!;
      }
      _restoreDraft();
    }
    _filling = false;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _idProof.dispose();
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    final draft = await context.read<DraftStore>().read(_draftKey);
    if (draft == null || draft.isEmpty || !mounted) return;
    // Opened for one number, with a draft about another person: the draft
    // is not this customer. Filling the empty boxes from it would save the
    // new number under someone else's name and address.
    final opened = widget.initialPhone;
    final drafted = '${draft.values['phone'] ?? ''}';
    if (opened != null &&
        normalizePhone(drafted).isNotEmpty &&
        !samePhone(opened, drafted)) {
      return;
    }
    _ownsDraft = true;
    setState(() {
      for (final entry in draft.values.entries) {
        final c = _c[entry.key];
        // A number the counter just typed in beats whatever the draft held.
        if (c != null && c.text.isEmpty) {
          c.text = (entry.value ?? '').toString();
        }
      }
    });
  }

  Customer _asCustomer() {
    final old = widget.existing;
    // An ID left as it was keeps its kind and number exactly as stored: a
    // kind the list does not have ("Ration card") would otherwise move
    // into the number on every edit.
    final typed = splitIdProof(_idProof.text, kIdTypes);
    final id =
        old != null && _idProof.text == joinIdProof(old.idType, old.idNumber)
        ? (type: old.idType, number: old.idNumber)
        // Changed: a kind with no number is no ID, so emptying the number
        // clears it (the kind row cannot be tapped off).
        : (type: typed.number.isEmpty ? '' : typed.type, number: typed.number);
    return Customer(
      id: widget.existing?.id ?? 'new',
      idType: id.type,
      idNumber: id.number,
      idDetails: _idDetails,
      name: _c['name']!.text.trim(),
      phone: _c['phone']!.text.trim(),
      altPhone: _c['altPhone']!.text.trim(),
      email: _c['email']!.text.trim(),
      address: _c['address']!.text.trim(),
      notes: _c['notes']!.text.trim(),
      walletBalance: widget.existing?.walletBalance ?? 0,
      createdAt: widget.existing?.createdAt,
      // Carried, not reset: an edit of a hidden customer used to put them
      // back on every list (C1).
      hidden: widget.existing?.hidden ?? false,
      deleted: widget.existing?.deleted ?? false,
      idPhotos: List.unmodifiable(_idPhotos),
    );
  }

  /// Why the ID number just typed cannot be right, or null. A number saved
  /// earlier is left alone: only a changed number is judged.
  String? _idProblem() {
    final id = splitIdProof(_idProof.text, kIdTypes);
    final old = widget.existing;
    if (old != null && old.idType == id.type && old.idNumber == id.number) {
      return null;
    }
    return idNumberProblem(id.type, id.number);
  }

  void _revalidate() {
    final repo = context.read<CustomerRepository>();
    setState(() {
      _errors = validateCustomer(
        _asCustomer(),
        existing: repo.withHidden,
      ).errors;
    });
    if (_filling) return;
    _ownsDraft = true;
    context.read<DraftStore>().write(_draftKey, {
      for (final e in _c.entries) e.key: e.value.text,
    });
  }

  /// The X. The only thing that throws the draft away — dragging the sheet
  /// down keeps it, because that is as often a slip as a decision.
  @override
  String formState() => formFingerprint(_asCustomer().toMap());

  /// The X: asks only when something was changed (report 2 #8).
  Future<void> _discard() {
    final drafts = context.read<DraftStore>();
    // A draft kept for somebody else is left alone (bug review 44).
    return closeForm(
      onDiscard: _ownsDraft ? () => drafts.clear(_draftKey) : null,
    );
  }

  Future<void> _save() async {
    final repo = context.read<CustomerRepository>();
    final drafts = context.read<DraftStore>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final customer = _asCustomer();
    final result = validateCustomer(customer, existing: repo.withHidden);
    final idProblem = _idProblem();
    setState(() {
      _submitted = true;
      _errors = {...result.errors, 'id': ?idProblem};
    });
    if (idProblem != null && result.isValid) {
      await jumpToFirstError(context, const [Key('customer-id')]);
      return;
    }
    if (!result.isValid) {
      // To the first field that needs something; its error is under it.
      final firstError = ruleText(context, result.errors.values.first);
      final said = ScaffoldMessenger.of(context);
      final jumped = await jumpToFirstError(
        context,
        result.errors.keys.map((rule) => Key('customer-$rule')),
      );
      if (!jumped) said.showSnackBar(SnackBar(content: Text(firstError)));
      return;
    }

    final stored = await guardSave(
      context,
      () => repo.save(
        customer.id == 'new'
            ? Customer.fromMap('c-${DateTime.now().millisecondsSinceEpoch}', {
                ...customer.toMap(),
                'createdAt': DateTime.now().toIso8601String(),
              })
            : customer,
      ),
    );
    if (stored == null) {
      return;
    }
    _savedId = stored.id;
    await drafts.clear(_draftKey);
    if (!mounted) return;
    navigator.pop(stored);
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.savedNamed(stored.display))),
    );
  }

  /// An ID photo that finished going up after Save closed the form: it goes
  /// straight onto the saved record instead of being lost. Nothing is
  /// written when the form was closed without saving.
  Future<void> _keepPhotoAfterClose(String url) async {
    final id = _savedId;
    if (id == null) return;
    final who = _repo.byId(id);
    if (who == null || who.idPhotos.contains(url)) return;
    await _repo.save(who.copyWith(idPhotos: [...who.idPhotos, url]));
  }

  @override
  Widget build(BuildContext context) {
    final errors = _submitted
        ? ruleTexts(context, _errors)
        : const <String, String>{};
    final wholeForm = Padding(
      // Clear of the keyboard, with Save on top of it.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Scaffold(
        // The padding above already made room for the keyboard. A Scaffold
        // makes room for it too by itself, so the form lost the keyboard's
        // height twice and the boxes being typed in had a sliver to show in.
        resizeToAvoidBottomInset: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSheetHeader(
              title: widget.existing == null
                  ? context.l10n.addACustomer
                  : context.l10n.edit,
              draftSaved: false,
              onClose: _discard,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  _field(
                    'phone',
                    context.l10n.phoneNumber,
                    errors,
                    keyboard: TextInputType.phone,
                    help: context.l10n.howTheShopFindsThem,
                    required: true,
                  ),
                  _field(
                    'name',
                    context.l10n.name,
                    errors,
                    help: context.l10n.nameOptionalHelp,
                  ),
                  _field(
                    'altPhone',
                    context.l10n.secondNumber,
                    errors,
                    keyboard: TextInputType.phone,
                  ),
                  _field(
                    'email',
                    context.l10n.email,
                    errors,
                    keyboard: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 4),
                  AddressFields(
                    roomy: true,
                    controller: _c['address']!,
                    keyPrefix: 'customer-address',
                  ),
                  HelpAbove(
                    title: context.l10n.idNumberLabel,
                    body: context.l10n.helpIdNumber,
                    child: IdProofField(
                      controller: _idProof,
                      keyPrefix: 'customer-id',
                      helpInside: false,
                      errorText: errors['id'],
                      savedTo: context.l10n.idScanSavesCustomer,
                      onScanned: (d) {
                        setState(() {
                          _idDetails = d.toText();
                          if (_c['name']!.text.trim().isEmpty) {
                            _c['name']!.text = d.name;
                          }
                        });
                        // Address, City and Pincode from the card: filled
                        // when empty, asked about when different.
                        unawaited(
                          takeIdCardAddress(context, _c['address']!, d),
                        );
                      },
                    ),
                  ),
                  // Always here, so the card's details can be typed or fixed on
                  // an edit even when no card was scanned (an empty box saves
                  // nothing; Remove clears them on the record).
                  const SizedBox(height: 10),
                  IdDetailsEditor(
                    keyPrefix: 'customer',
                    text: _idDetails,
                    savedTo: context.l10n.idScanSavesCustomer,
                    canAdd: true,
                    onChanged: (t) => setState(() => _idDetails = t),
                    onRemove: _idDetails.isEmpty
                        ? null
                        : () => setState(() => _idDetails = ''),
                  ),
                  const SizedBox(height: 10),
                  // Aadhaar and other ID cards: several photos at once from the
                  // gallery, or the camera kept open (owner, 2026-12-19).
                  PhotoStrip(
                    keyPrefix: 'customer-id-photos',
                    title: context.l10n.customerIdPhotosTitle,
                    note: context.l10n.customerIdPhotosNote,
                    photos: _idPhotos,
                    slots: 2,
                    onAdd: (url) async {
                      if (!mounted) {
                        await _keepPhotoAfterClose(url);
                        return;
                      }
                      setState(() => _idPhotos.add(url));
                    },
                    onRemove: (url) => setState(() => _idPhotos.remove(url)),
                  ),
                  const SizedBox(height: 24),
                  _field('notes', context.l10n.notes, errors, lines: 3),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: BarSafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              onPressed: _save,
              child: Text(context.l10n.save),
            ),
          ),
        ),
      ),
    );
    return guardClose(wholeForm, onClose: _discard);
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
      padding: const EdgeInsets.only(bottom: 20),
      child: CountAbove(
        box: _c[key]!,
        most: maxDigitsFor(key),
        help: help,
        name: label,
        lift: true,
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
              key: Key('customer-$key'),
              controller: _c[key],
              keyboardType: keyboardFor(key) ?? keyboard,
              textCapitalization: capitalizationFor(key),
              maxLines: lines,
              // The app-wide typing rule for this kind of box (input_rules.dart).
              inputFormatters: inputRuleFor(key),
              maxLength: maxDigitsFor(key),
              buildCounter: noCounter,
              decoration: InputDecoration(
                label: FieldLabel(label, required: required, lift: true),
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
  'name',
  'phone',
  'altPhone',
  'email',
  'address',
  'notes',
];
