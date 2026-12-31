import 'dart:async';

import 'big_box.dart';
import 'easy_numbers.dart';
import '../theme/form_look.dart';
import 'typed_count.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../data/customer_repository.dart';
import '../../domain/common/form_draft.dart';
import '../../domain/customers/aadhaar_text.dart';
import '../../domain/customers/customer.dart';
import '../../domain/customers/id_proof.dart';
import '../../l10n/l10n.dart';
import '../../l10n/rule_messages.dart';
import '../../l10n/value_labels.dart';
import 'address_fields.dart';
import 'busy_button.dart';
import 'id_card_address.dart';
import 'id_details_editor.dart';
import 'id_proof_field.dart';
import 'next_when_full.dart';
import 'person_card.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'save_guard.dart';
import 'small_form.dart';
import 'shop_ui.dart' show FieldLabel;
import 'smart_autocomplete.dart';
import '../theme/label_above_border.dart' show boxIcon;
import '../screens/customers/customer_form_sheet.dart' show openCustomerSheet;
import '../theme/green_white.dart';

/// THE CUSTOMER BOX: ONE FIELD, THE SAME ON EVERY FORM
///
/// What people expect from any app: one box, type a name or a number, tap who
/// you meant; somebody new is added right there with "Add ... as a new
/// customer". Once somebody is chosen their card shows, with "Edit" (their
/// own record: name, number), "Change" and an "Add more details" line for the
/// address. Somebody new and the address open as a small form over the form.
///
/// The form keeps its own [nameController] and [phoneController] (and
/// [addressController]): this box only fills and clears them, so each form's
/// save and validation work as before. When the app has no customer book to
/// search (offline, or a screen shown on its own) the box falls back to a name
/// and a number, each on its own line.
///
/// Keys: `<keyPrefix>-customerSearch` (the search box), `-add-customer`
/// (the "Add" row), `-customer-card`, `-customer-edit`, `-customer-change`,
/// `-customer-more`
/// (the address line) and, in the new-customer form, `-new-name`, `-new-phone`,
/// `-new-save`.
class CustomerPicker extends StatefulWidget {
  const CustomerPicker({
    super.key,
    required this.keyPrefix,
    required this.nameController,
    required this.phoneController,
    required this.onPicked,
    this.addressController,
    this.onCleared,
    this.errorText,
    this.required = true,
    this.hint,
    this.queryController,
  });

  /// The words in the empty search box, when not the usual ones: the bill
  /// says there that it may be left empty.
  final String? hint;

  /// The search box's own words, for a form that must know when something
  /// was typed and nobody picked. Null: the picker keeps its own.
  final TextEditingController? queryController;

  final String keyPrefix;
  final TextEditingController nameController;
  final TextEditingController phoneController;

  /// When given, the card has an "Add more details" line for the address.
  final TextEditingController? addressController;

  /// A customer was chosen or just added. The form fills itself from them.
  final ValueChanged<Customer> onPicked;

  /// "Change" was tapped: the form forgets the person.
  final VoidCallback? onCleared;

  final String? errorText;
  final bool required;

  @override
  State<CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<CustomerPicker> {
  late final _query = widget.queryController ?? TextEditingController();

  /// The search box starts on letters: staff type the name first (owner,
  /// 2026-12-23). "123" in the box switches to the number pad, "ABC" back.
  bool _letters = true;

  /// "Add ... as a new customer": a small form over this one (owner,
  /// 2026-12-29). Who it saves is chosen.
  Future<void> _add(CustomerRepository customers, String typed) async {
    final number = _looksLikePhone(typed);
    final done = await showInputSheet<({Customer who, bool known})>(
      context: context,
      askBeforeClose: true,
      builder: (_) => NewCustomerForm(
        keyPrefix: widget.keyPrefix,
        name: number ? '' : typed,
        phone: number ? typed : '',
        // Hidden customers too: the number is still theirs (C2).
        known: () => customers.withHidden,
        onSave: (c) => guardSave(context, () => customers.save(c)),
      ),
    );
    if (done == null || !mounted) return;
    if (done.known) {
      await _choose(customers, done.who);
    } else {
      widget.onPicked(done.who);
    }
  }

  /// "Add more details": the address, in a small form over this one.
  Future<void> _editAddress() async {
    final box = widget.addressController!;
    final name = widget.nameController.text.trim();
    final address = await showInputSheet<String>(
      context: context,
      askBeforeClose: true,
      builder: (_) => AddressForm(
        keyPrefix: '${widget.keyPrefix}-customerAddress',
        who: name.isEmpty ? widget.phoneController.text.trim() : name,
        address: box.text,
      ),
    );
    if (address == null || !mounted) return;
    box.text = address;
  }

  /// [c] chosen. A hidden customer is shown in the lists again first: their
  /// number is theirs, so "Add as new" could never take it (bug review 42).
  Future<void> _choose(CustomerRepository customers, Customer c) async {
    var who = c;
    if (c.hidden) {
      final back = await guardSave(
        context,
        () => customers.save(c.copyWith(hidden: false)),
      );
      if (back == null || !mounted) return;
      who = back;
    }
    _query.clear();
    widget.onPicked(who);
  }

  /// The customers to search: everyone on the lists, and a hidden one whose
  /// number is typed in full.
  static List<Customer> _searchable(CustomerRepository customers, String q) {
    final hidden = findByPhone(customers.withHidden.where((c) => c.hidden), q);
    return [...customers.customers, ?hidden];
  }

  @override
  void dispose() {
    if (widget.queryController == null) _query.dispose();
    super.dispose();
  }

  bool get _has =>
      widget.phoneController.text.trim().isNotEmpty ||
      widget.nameController.text.trim().isNotEmpty;

  void _clear() {
    widget.nameController.clear();
    widget.phoneController.clear();
    widget.addressController?.clear();
    _query.clear();
    widget.onCleared?.call();
  }

  /// The customer on the card, when they are in the book: the one "Edit"
  /// opens. Null for a name and number typed in, or with no book to edit
  /// (offline, or a screen shown on its own).
  Customer? _onCard(BuildContext context) {
    final customers = _maybeCustomers(context);
    if (customers == null) return null;
    try {
      context.read<DraftStore>();
    } on ProviderNotFoundException {
      return null;
    }
    return customers.byPhone(widget.phoneController.text);
  }

  /// "Edit": the customer's own form, over this one. What it saves is their
  /// record everywhere, and comes back into this form as if picked again
  /// (owner, 2026-12-16: a picked customer is fixed, not only changed).
  Future<void> _edit(Customer who) async {
    final saved = await openCustomerSheet(context, existing: who);
    if (saved == null || !mounted) return;
    widget.onPicked(saved);
  }

  static bool _looksLikePhone(String s) =>
      RegExp(r'^[+\d][\d\s-]*$').hasMatch(s.trim());

  @override
  Widget build(BuildContext context) {
    final customers = _maybeCustomers(context);
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.nameController,
        widget.phoneController,
      ]),
      builder: (context, _) {
        if (customers == null) return _plain(context);
        if (_has) return _card(context);
        return _search(context, customers);
      },
    );
  }

  Widget _search(BuildContext context, CustomerRepository customers) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SmartAutocomplete<Customer>(
          fieldKey: Key('$k-customerSearch'),
          controller: _query,
          loading: customers.loading,
          keyboardType: _letters ? TextInputType.text : TextInputType.phone,
          textCapitalization: _letters
              ? TextCapitalization.words
              : TextCapitalization.none,
          search: (q) =>
              suggestCustomers(_searchable(customers, q), q, limit: 5),
          titleOf: (c) => c.name.isEmpty ? c.phone : c.name,
          subtitleOf: (c) => c.hidden
              ? [if (c.name.isNotEmpty) c.phone, l10n.recHiddenPill].join(' · ')
              : (c.name.isEmpty ? null : c.phone),
          leadingOf: (c) => const Icon(SolarIconsOutline.user, size: 20),
          optionKey: (c) => Key('customer-${c.id}'),
          onSelected: (c) => _choose(customers, c),
          // The same number is the same person: no second record. A name
          // is not: two people called Asen with two numbers are two
          // customers, so "Add" stays offered for a name already in the
          // book (owner, 2026-12-21). The number box of the new customer
          // still refuses a number that is somebody's already.
          // A hidden customer's number too: it is still theirs, and they
          // are offered in the list instead (bug review 42).
          isExisting: (q) => findByPhone(customers.withHidden, q) != null,
          createKey: Key('$k-add-customer'),
          createLabel: l10n.addAsNewCustomer,
          onCreate: (q) => unawaited(_add(customers, q)),
          decoration: InputDecoration(
            label: FieldLabel(l10n.customer, required: widget.required),
            hintText: widget.hint ?? l10n.customerSearchHint,
            prefixIcon: boxIcon(
              const Icon(SolarIconsOutline.magnifier, size: 20),
            ),
            // Letters or the number pad (it starts on letters).
            suffixIcon: KeysSwitch(
              key: Key('$k-search-keys'),
              letters: _letters,
              onChanged: (v) => setState(() => _letters = v),
            ),
            errorText: widget.errorText,
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    final k = widget.keyPrefix;
    final name = widget.nameController.text.trim();
    final phone = widget.phoneController.text.trim();
    final who = _onCard(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PersonCard(
          key: Key('$k-customer-card'),
          name: name,
          phone: phone,
          wrong: widget.errorText != null,
          actions: _cardButtons(who),
          // The address's line sits in the same card (owner, 2026-12-23).
          below: widget.addressController == null ? null : _moreRow(context),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 0, 0),
            child: Text(
              widget.errorText!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }

  /// Edit (their own record) and Change (somebody else), as marks with no
  /// line round them, like the marks on an item (owner, 2026-12-23).
  List<Widget> _cardButtons(Customer? who) {
    final k = widget.keyPrefix;
    return [
      if (who != null)
        PersonAction(
          key: Key('$k-customer-edit'),
          tooltip: context.l10n.edit,
          icon: SolarIconsOutline.pen,
          onPressed: () => _edit(who),
        ),
      PersonAction(
        key: Key('$k-customer-change'),
        tooltip: context.l10n.change,
        icon: SolarIconsOutline.transferHorizontal,
        onPressed: _clear,
      ),
    ];
  }

  /// "Add more details": opens the address, and says it once there is one.
  Widget _moreRow(BuildContext context) => AnimatedBuilder(
    animation: widget.addressController!,
    builder: (context, _) {
      return PersonMoreRow(
        key: Key('${widget.keyPrefix}-customer-more'),
        value: widget.addressController!.text.trim(),
        onTap: _editAddress,
      );
    },
  );

  /// No customer book to search: a name and a number, each on its line.
  Widget _plain(BuildContext context) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigBox(
          controller: widget.nameController,
          child: TextField(
            key: Key('$k-customerName'),
            controller: widget.nameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.name),
          ),
        ),
        const SizedBox(height: 10),
        CountAbove(
          box: widget.phoneController,
          most: kPhoneDigits,
          child: NextWhenFull(
            digits: kPhoneDigits,
            controller: widget.phoneController,
            child: BigBox(
              controller: widget.phoneController,
              child: TextField(
                key: Key('$k-customerPhone'),
                controller: widget.phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInput(),
                maxLength: kPhoneDigits,
                buildCounter: noCounter,
                decoration: InputDecoration(
                  label: FieldLabel(
                    l10n.phoneNumber,
                    required: widget.required,
                  ),
                  errorText: widget.errorText,
                ),
              ),
            ),
          ),
        ),
        if (widget.addressController != null)
          AddressFields(
            controller: widget.addressController!,
            keyPrefix: '$k-customerAddress',
          ),
      ],
    );
  }
}

CustomerRepository? _maybeCustomers(BuildContext context) {
  try {
    return context.watch<CustomerRepository>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// SOMEBODY NEW: the one form for it, over whichever form is open (Buy phone,
/// Repair, Sales, Enquiry; owner, 2026-12-29). Name, number (on the number
/// keypad), address, and the ID card on a line that opens its own small form.
/// Saved to the customer book, then chosen.
class NewCustomerForm extends StatefulWidget {
  const NewCustomerForm({
    super.key,
    required this.keyPrefix,
    required this.name,
    required this.phone,
    required this.known,
    required this.onSave,
    this.nameNeeded = false,
  });

  /// A seller's name is asked for; a customer may be just a number.
  final bool nameNeeded;

  final String keyPrefix;
  final String name;
  final String phone;

  /// Every customer, hidden ones too: a number that is somebody's already is
  /// refused, and the form offers to pick them instead.
  final List<Customer> Function() known;

  /// The customer as saved, or null when that failed (which it says itself).
  final Future<Customer?> Function(Customer) onSave;

  @override
  State<NewCustomerForm> createState() => _NewCustomerFormState();
}

class _NewCustomerFormState extends State<NewCustomerForm> {
  late final _name = TextEditingController(text: widget.name);
  // In two groups where the form has that (Buy phone for now).
  late final TextEditingController _phone = context.bigTyping
      ? GroupedDigitsController.phone(text: widget.phone)
      : TextEditingController(text: widget.phone);
  final _address = TextEditingController();

  /// The ID card, as the ID box writes it ("PAN ABCDE1234F"), and the card's
  /// own words when it was scanned.
  String _idProof = '';
  String _idDetails = '';
  Map<String, String> _errors = const {};
  bool _saving = false;

  /// The customer the number typed belongs to, when Save found one.
  Customer? _known;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _editId() async {
    final got = await askIdCard(
      context,
      keyPrefix: widget.keyPrefix,
      proof: _idProof,
      details: _idDetails,
    );
    if (got == null || !mounted) return;
    setState(() {
      _idProof = got.proof;
      _idDetails = got.details;
      if (got.card case final card? when _name.text.trim().isEmpty) {
        _name.text = card.name;
      }
    });
    // Address, City and Pincode from the card (filled when empty, asked
    // about when different).
    if (got.card case final card?) {
      await takeIdCardAddress(context, _address, card);
    }
  }

  Future<void> _save() async {
    final id = splitIdProof(_idProof, kIdTypes);
    final customer = Customer(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      idType: id.type,
      idNumber: id.number,
      idDetails: _idDetails,
    );
    final errors = {
      if (widget.nameNeeded && customer.name.isEmpty)
        'name': context.l10n.contactNameNeeded,
      ...ruleTexts(
        context,
        validateCustomer(customer, existing: widget.known()).errors,
      ),
    };
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _known = findByPhone(widget.known(), customer.phone);
      });
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await widget.onSave(customer);
      if (saved != null && mounted) {
        Navigator.of(context).pop((who: saved, known: false));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The ID on its line: the kind in the app's language, and the number.
  String get _idWords {
    final id = splitIdProof(_idProof, kIdTypes);
    if (id.number.isEmpty) {
      return _idDetails.isEmpty ? '' : context.l10n.idDetailsTitle;
    }
    return [
      if (id.type.isNotEmpty) shopValue(context, id.type),
      id.number,
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    return AskBeforeClose(
      typed: () =>
          _name.text != widget.name ||
          _phone.text != widget.phone ||
          _address.text.isNotEmpty ||
          _idProof.isNotEmpty ||
          _idDetails.isNotEmpty,
      child: InputSheet(
        title: Text(l10n.addNewCustomer),
        closable: true,
        actions: [
          TextButton(
            key: Key('$k-new-cancel'),
            // Not while saving; it is not drawn grey (busy_button_test).
            onPressed: () {
              if (!_saving) Navigator.of(context).pop();
            },
            child: Text(l10n.cancel),
          ),
          BusyButton(
            key: Key('$k-new-save'),
            busy: _saving,
            busyLabel: l10n.savingNow,
            onPressed: _save,
            label: l10n.saveAndSelect,
          ),
        ],
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            BigBox(
              controller: _name,
              child: TextField(
                key: Key('$k-new-name'),
                controller: _name,
                // The cursor goes on where typing left off: a name typed in the
                // search waits for its number, a number for its name.
                autofocus: widget.phone.isNotEmpty,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  label: FieldLabel(
                    l10n.name,
                    lift: true,
                    required: widget.nameNeeded,
                  ),
                  errorText: _errors['name'],
                ),
              ),
            ),
            const SizedBox(height: 20),
            CountAbove(
              box: _phone,
              most: kPhoneDigits,
              lift: true,
              child: NextWhenFull(
                digits: kPhoneDigits,
                controller: _phone,
                child: BigBox(
                  controller: _phone,
                  child: TextField(
                    key: Key('$k-new-phone'),
                    controller: _phone,
                    autofocus: widget.phone.isEmpty,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.phone,
                    inputFormatters: phoneInput(),
                    maxLength: kPhoneDigits,
                    buildCounter: noCounter,
                    decoration: InputDecoration(
                      label: FieldLabel(
                        l10n.phoneNumber,
                        lift: true,
                        required: true,
                      ),
                      errorText: _errors['phone'],
                    ),
                  ),
                ),
              ),
            ),
            if (_known != null && _errors.containsKey('phone'))
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: Key('$k-new-pick-known'),
                  icon: const Icon(
                    SolarIconsOutline.userCheckRounded,
                    size: 20,
                  ),
                  label: Text(
                    l10n.pickKnownCustomer(
                      _known!.name.isEmpty ? _known!.phone : _known!.name,
                    ),
                  ),
                  onPressed: () =>
                      Navigator.of(context).pop((who: _known!, known: true)),
                ),
              ),
            // Clear of the red words under the number, when there are any.
            SizedBox(height: _errors.containsKey('phone') ? 20 : 12),
            AddressFields(
              roomy: true,
              controller: _address,
              keyPrefix: '$k-new-address',
            ),
            const SizedBox(height: 12),
            SmallFormLine(
              key: Key('$k-new-id-line'),
              title: l10n.customerIdLine,
              value: _idWords,
              action: _idWords.isEmpty ? l10n.add : l10n.edit,
              onTap: _editId,
            ),
          ],
        ),
      ),
    );
  }
}

/// The ID as typed, the scanned card's words, and the card itself when it was
/// scanned just now.
typedef IdTyped = ({String proof, String details, AadhaarDetails? card});

/// The ID card's small form, for every place that asks for one. A [proof] of
/// a kind alone ("PAN") opens on that kind.
Future<IdTyped?> askIdCard(
  BuildContext context, {
  required String keyPrefix,
  String proof = '',
  String details = '',
}) => showInputSheet<IdTyped>(
  context: context,
  askBeforeClose: true,
  builder: (_) =>
      _CustomerIdForm(keyPrefix: keyPrefix, proof: proof, details: details),
);

/// THE ID CARD of somebody new: which one, its number (or a scan of it), and
/// what the scan read, to correct.
class _CustomerIdForm extends StatefulWidget {
  const _CustomerIdForm({
    required this.keyPrefix,
    required this.proof,
    required this.details,
  });

  final String keyPrefix;
  final String proof;
  final String details;

  @override
  State<_CustomerIdForm> createState() => _CustomerIdFormState();
}

class _CustomerIdFormState extends State<_CustomerIdForm> {
  // "Aadhaar" to start: the number pad is open from the first tap.
  late final _proof = TextEditingController(
    text: widget.proof.isEmpty ? kAadhaar : widget.proof,
  );
  late String _details = widget.details;
  AadhaarDetails? _card;
  String? _wrong;

  @override
  void dispose() {
    _proof.dispose();
    super.dispose();
  }

  void _done() {
    final id = splitIdProof(_proof.text, kIdTypes);
    final problem = idNumberProblem(id.type, id.number);
    if (problem != null) {
      setState(() => _wrong = ruleText(context, problem));
      return;
    }
    Navigator.of(context).pop((
      // A kind with no number is no ID.
      proof: id.number.isEmpty ? '' : _proof.text.trim(),
      details: _details.trim(),
      card: _card,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final k = '${widget.keyPrefix}-new-id';
    return SmallForm(
      title: l10n.customerIdLine,
      help: '${l10n.helpIdNumber}\n\n${l10n.idScanSavesCustomer}',
      typed: () =>
          _details != widget.details ||
          splitIdProof(_proof.text, kIdTypes).number !=
              splitIdProof(widget.proof, kIdTypes).number,
      doneKey: Key('$k-done'),
      onDone: _done,
      children: [
        const SizedBox(height: 8),
        IdProofField(
          controller: _proof,
          keyPrefix: k,
          helpInside: false,
          errorText: _wrong,
          savedTo: l10n.idScanSavesCustomer,
          onScanned: (d) => setState(() {
            _card = d;
            _details = d.toText();
            _wrong = null;
          }),
        ),
        if (_details.isNotEmpty) ...[
          const SizedBox(height: 10),
          IdDetailsEditor(
            keyPrefix: k,
            text: _details,
            savedTo: l10n.idScanSavesCustomer,
            onChanged: (t) => setState(() => _details = t),
            onRemove: () => setState(() => _details = ''),
          ),
        ],
      ],
    );
  }
}

/// "ABC" / "123" at the end of a name-or-number box: it switches the phone's
/// keyboard between letters and the number pad. One button for the customer
/// box and the seller box of Buy phone (owner, 2026-12-22).
class KeysSwitch extends StatelessWidget {
  const KeysSwitch({super.key, required this.letters, required this.onChanged});

  /// Letters now, so the button offers "123".
  final bool letters;
  final ValueChanged<bool> onChanged;

  /// The phone picks its keyboard when the box takes focus, so a box being
  /// typed in lets go and takes focus again on the next frame, with the other
  /// keyboard. A box not being typed in is left alone.
  void _switch(BuildContext context) {
    final box = context.findAncestorWidgetOfExactType<TextField>();
    final focus = FocusManager.instance.primaryFocus;
    final typing =
        box != null &&
        focus?.context?.findAncestorWidgetOfExactType<TextField>() == box;
    if (typing) focus!.unfocus();
    onChanged(!letters);
    if (typing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) focus!.requestFocus();
      });
    }
  }

  @override
  // boxIcon: into the middle of the white box, as the magnifier is.
  Widget build(BuildContext context) => boxIcon(
    Padding(
      // Clear of the box's own line all round: it was a circle on top of it
      // (owner, 30 Dec 2026).
      padding: const EdgeInsets.fromLTRB(4, 6, 7, 6),
      child: TextButton(
        style: TextButton.styleFrom(
          side: const BorderSide(color: GreenWhite.edge),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(48, 34),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: context.look.soft,
          foregroundColor: context.look.accentInk,
        ),
        onPressed: () => _switch(context),
        child: Text(
          letters
              ? context.l10n.billsKeysNumbers
              : context.l10n.billsKeysLetters,
        ),
      ),
    ),
  )!;
}
