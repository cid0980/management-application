import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../data/customer_repository.dart';
import '../../domain/common/form_draft.dart';
import '../../domain/common/initials.dart';
import '../../domain/customers/customer.dart';
import '../../l10n/l10n.dart';
import '../../l10n/rule_messages.dart';
import '../theme/app_theme.dart';
import 'address_fields.dart';
import 'busy_button.dart';
import 'next_when_full.dart';
import 'input_rules.dart';
import 'save_guard.dart';
import 'shop_ui.dart' show FieldLabel;
import 'smart_autocomplete.dart';
import '../theme/label_above_border.dart' show boxIcon;
import '../theme/form_look.dart';
import '../screens/customers/customer_form_sheet.dart' show openCustomerSheet;

/// THE CUSTOMER BOX: ONE FIELD, THE SAME ON EVERY FORM
///
/// What people expect from any app: one box, type a name or a number, tap who
/// you meant; somebody new is added right there with "Add ... as a new
/// customer". Once somebody is chosen their card shows, with "Edit" (their
/// own record: name, number), "Change" and an "Add more details" fold for the
/// address.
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
/// (the fold) and, in the new-customer form, `-new-name`, `-new-phone`,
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
    this.helper,
    this.oneLine = false,
    this.hint,
    this.queryController,
  });

  /// The words in the empty search box, when not the usual ones: the bill
  /// says there that it may be left empty.
  final String? hint;

  /// The search box's own words, for a form that must know when something
  /// was typed and nobody picked. Null: the picker keeps its own.
  final TextEditingController? queryController;

  /// The chosen person in a box like the search box, "Priya S · 98765 43210"
  /// with Change at its end (owner, 2026-12-17: Take in a repair), instead
  /// of the taller card.
  final bool oneLine;

  final String keyPrefix;
  final TextEditingController nameController;
  final TextEditingController phoneController;

  /// When given, the card has an "Add more details" fold with the address.
  final TextEditingController? addressController;

  /// A customer was chosen or just added. The form fills itself from them.
  final ValueChanged<Customer> onPicked;

  /// "Change" was tapped: the form forgets the person.
  final VoidCallback? onCleared;

  final String? errorText;
  final bool required;
  final String? helper;

  @override
  State<CustomerPicker> createState() => _CustomerPickerState();
}

/// A new customer half typed in the picker. Kept with the form's own name
/// box, which lives as long as the form: a step form drops the picker when
/// the worker moves to the next step, and the name, number and address typed
/// for somebody new were lost on the way back (bug review 7).
class _NewCustomerDraft {
  _NewCustomerDraft(this.seed);
  final String seed;
  String? name;
  String? phone;
  String address = '';
}

final _newDrafts = Expando<_NewCustomerDraft>('newCustomerDraft');

class _CustomerPickerState extends State<CustomerPicker> {
  late final _query = widget.queryController ?? TextEditingController();

  /// The search box starts on letters: staff type the name first (owner,
  /// 2026-12-23). "123" in the box switches to the number pad, "ABC" back.
  bool _letters = true;
  bool _adding = false;
  String _seed = '';
  bool _moreOpen = false;

  _NewCustomerDraft? get _draft => _newDrafts[widget.nameController];
  set _draft(_NewCustomerDraft? d) => _newDrafts[widget.nameController] = d;

  @override
  void initState() {
    super.initState();
    // Somebody new was being added when the picker was last shown: the
    // new-customer form comes back with what was typed in it.
    final draft = _draft;
    if (draft != null) {
      _adding = true;
      _seed = draft.seed;
    }
  }

  void _startAdding(String seed) {
    _draft = _NewCustomerDraft(seed);
    setState(() {
      _seed = seed;
      _adding = true;
    });
  }

  void _stopAdding() {
    _draft = null;
    if (mounted) setState(() => _adding = false);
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
    _stopAdding();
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
    final k = widget.keyPrefix;
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.nameController,
        widget.phoneController,
      ]),
      builder: (context, _) {
        if (customers == null) return _plain(context);
        if (_adding) {
          final draft = _draft;
          return NewCustomerForm(
            keyPrefix: k,
            name: draft?.name ?? (_looksLikePhone(_seed) ? '' : _seed),
            phone: draft?.phone ?? (_looksLikePhone(_seed) ? _seed : ''),
            address: draft?.address ?? '',
            onChanged: (name, phone, address) {
              final d = _draft;
              if (d == null) return;
              d
                ..name = name
                ..phone = phone
                ..address = address;
            },
            onCancel: _stopAdding,
            onExisting: (c) => _choose(customers, c),
            onSave: (c) async {
              final saved = await guardSave(context, () => customers.save(c));
              if (saved == null || !mounted) return;
              _stopAdding();
              widget.onPicked(saved);
            },
          );
        }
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
              ? [
                  if (c.name.isNotEmpty) c.phone,
                  l10n.recHiddenPill,
                ].join(' · ')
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
          onCreate: _startAdding,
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
            helperText: widget.helper,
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
    final title = name.isEmpty ? phone : name;
    final initials = initialsOf(name, fallback: '');
    final who = _onCard(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.oneLine)
          _line(context, name, phone)
        else
          Material(
            key: Key('$k-customer-card'),
            color: AppTheme.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: widget.errorText == null
                    ? context.look.stepOff
                    : theme.colorScheme.error,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.onPrimaryContainer,
                        child: Text(
                          initials.isEmpty ? '?' : initials,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: theme.textTheme.titleMedium),
                            if (name.isNotEmpty && phone.isNotEmpty)
                              Text(phone, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      ..._cardButtons(who),
                    ],
                  ),
                ),
                // The fold sits in the same card (owner, 2026-12-23).
                if (widget.addressController != null) ...[
                  Divider(height: 1, color: context.look.stepOff),
                  _moreRow(context),
                  if (_moreOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: _moreFields(),
                    ),
                ],
              ],
            ),
          ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 0, 0),
            child: Text(
              widget.errorText!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (widget.oneLine && widget.addressController != null) ...[
          const SizedBox(height: 2),
          Material(color: Colors.transparent, child: _moreRow(context)),
          if (_moreOpen)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _moreFields(),
            ),
        ],
      ],
    );
  }

  /// Edit (their own record) and Change (somebody else), as marks with no
  /// line round them, like the marks on an item (owner, 2026-12-23).
  List<Widget> _cardButtons(Customer? who) {
    final k = widget.keyPrefix;
    const size = BoxConstraints.tightFor(width: 42, height: 44);
    return [
      if (who != null)
        IconButton(
          key: Key('$k-customer-edit'),
          tooltip: context.l10n.edit,
          constraints: size,
          padding: EdgeInsets.zero,
          icon: const Icon(SolarIconsOutline.pen, size: 20),
          onPressed: () => _edit(who),
        ),
      IconButton(
        key: Key('$k-customer-change'),
        tooltip: context.l10n.change,
        constraints: size,
        padding: EdgeInsets.zero,
        icon: const Icon(SolarIconsOutline.transferHorizontal, size: 20),
        onPressed: _clear,
      ),
    ];
  }

  /// "Add more details": opens and folds the address.
  Widget _moreRow(BuildContext context) => InkWell(
    key: Key('${widget.keyPrefix}-customer-more'),
    onTap: () => setState(() => _moreOpen = !_moreOpen),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.oneLine ? 0 : 14,
        vertical: 12,
      ),
      child: Row(
        children: [
          Icon(
            _moreOpen
                ? SolarIconsOutline.minusCircle
                : SolarIconsOutline.addCircle,
            size: 20,
            color: context.look.accentInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _moreOpen
                  ? context.l10n.wizHideDetails
                  : context.l10n.wizMoreDetails,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: context.look.accentInk),
            ),
          ),
          Icon(
            _moreOpen
                ? SolarIconsOutline.altArrowUp
                : SolarIconsOutline.altArrowDown,
            size: 20,
            color: context.look.accentInk,
          ),
        ],
      ),
    ),
  );

  Widget _moreFields() => AddressFields(
    controller: widget.addressController!,
    keyPrefix: '${widget.keyPrefix}-customerAddress',
  );

  Widget _line(BuildContext context, String name, String phone) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    final who = _onCard(context);
    const style = TextStyle(fontSize: 15.5);
    return InputDecorator(
      key: Key('$k-customer-card'),
      decoration: InputDecoration(
        label: FieldLabel(l10n.customer, required: widget.required),
        prefixIcon: boxIcon(const Icon(SolarIconsOutline.magnifier, size: 20)),
        // The words of the error are under the box, as on the card.
        enabledBorder: widget.errorText == null
            ? null
            : theme.inputDecorationTheme.errorBorder,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [..._cardButtons(who)],
        ),
      ),
      // A long name takes its own line; the number is never cut. The dot
      // goes with the name only when both are on one line.
      child: LayoutBuilder(
        builder: (context, box) {
          final both = name.isNotEmpty && phone.isNotEmpty;
          final line = TextPainter(
            text: TextSpan(
              text: '$name · $phone',
              style: DefaultTextStyle.of(context).style.merge(style),
            ),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final fits = line.width <= box.maxWidth;
          line.dispose();
          final nameText = Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
          final phoneText = Text(phone, maxLines: 1, style: style);
          if (!both) return name.isNotEmpty ? nameText : phoneText;
          if (!fits) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [nameText, phoneText],
            );
          }
          return Row(
            children: [
              Flexible(child: nameText),
              const Text(' · ', style: style),
              phoneText,
            ],
          );
        },
      ),
    );
  }

  /// No customer book to search: a name and a number, each on its line.
  Widget _plain(BuildContext context) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: Key('$k-customerName'),
          controller: widget.nameController,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.name),
        ),
        const SizedBox(height: 10),
        NextWhenFull(
          digits: kPhoneDigits,
          controller: widget.phoneController,
          child: TextField(
            key: Key('$k-customerPhone'),
            controller: widget.phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: phoneInput(),
            maxLength: kPhoneDigits,
            decoration: InputDecoration(
              label: FieldLabel(l10n.phoneNumber, required: widget.required),
              errorText: widget.errorText,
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

/// Somebody new, added in place: name, number (on the number keypad) and an
/// address if wanted. Saved to the customer book, then chosen.
class NewCustomerForm extends StatefulWidget {
  const NewCustomerForm({
    super.key,
    required this.keyPrefix,
    required this.name,
    required this.phone,
    required this.onCancel,
    required this.onSave,
    this.nameRequired = false,
    this.address = '',
    this.onChanged,
    this.onExisting,
  });

  final String keyPrefix;
  final String name;
  final String phone;
  final String address;

  /// Each change to the name, number or address, for a picker that keeps
  /// them while its form is on another step.
  final void Function(String name, String phone, String address)? onChanged;

  /// The number typed is somebody's already (a hidden customer too): the
  /// form offers to pick them instead of refusing in a dead end.
  final ValueChanged<Customer>? onExisting;

  /// The name is optional, as on the full customer form; a form that needs
  /// one says so here.
  final bool nameRequired;
  final VoidCallback onCancel;
  final Future<void> Function(Customer) onSave;

  @override
  State<NewCustomerForm> createState() => _NewCustomerFormState();
}

class _NewCustomerFormState extends State<NewCustomerForm> {
  late final _name = TextEditingController(text: widget.name);
  late final _phone = TextEditingController(text: widget.phone);
  late final _address = TextEditingController(text: widget.address);
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  Map<String, String> _errors = const {};
  bool _saving = false;

  /// The customer the number typed belongs to, when Save found one.
  Customer? _known;

  void _changed() =>
      widget.onChanged?.call(_name.text, _phone.text, _address.text);

  @override
  void initState() {
    super.initState();
    _name.addListener(_changed);
    _phone.addListener(_changed);
    _address.addListener(_changed);
    // The cursor goes on where typing left off: a name typed in the search
    // waits for its number, a number for its name.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (widget.phone.isEmpty ? _phoneFocus : _nameFocus).requestFocus();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final customer = Customer(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
    );
    CustomerRepository? repo;
    try {
      repo = context.read<CustomerRepository>();
    } on ProviderNotFoundException {
      repo = null;
    }
    final errors = <String, String>{
      if (widget.nameRequired && customer.name.isEmpty)
        'name': context.l10n.setDiscountNeedName,
      ...ruleTexts(
        context,
        validateCustomer(
          customer,
          // Hidden customers too: the number is still theirs (C2).
          existing: repo?.withHidden ?? const [],
        ).errors,
      ),
    };
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _known = widget.onExisting == null
            ? null
            : findByPhone(repo?.withHidden ?? const [], customer.phone);
      });
      return;
    }
    setState(() => _saving = true);
    await widget.onSave(customer);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  SolarIconsOutline.userPlus,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.addNewCustomer,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  key: Key('$k-new-cancel'),
                  icon: const Icon(SolarIconsOutline.closeCircle),
                  tooltip: l10n.cancel,
                  onPressed: widget.onCancel,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: Key('$k-new-name'),
              controller: _name,
              focusNode: _nameFocus,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.name,
                errorText: _errors['name'],
              ),
            ),
            const SizedBox(height: 10),
            NextWhenFull(
              digits: kPhoneDigits,
              controller: _phone,
              child: TextField(
                key: Key('$k-new-phone'),
                controller: _phone,
                focusNode: _phoneFocus,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInput(),
                maxLength: kPhoneDigits,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  errorText: _errors['phone'],
                ),
              ),
            ),
            if (_known != null && _errors.containsKey('phone'))
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: Key('$k-new-pick-known'),
                  icon: const Icon(SolarIconsOutline.userCheckRounded, size: 20),
                  label: Text(
                    l10n.pickKnownCustomer(
                      _known!.name.isEmpty ? _known!.phone : _known!.name,
                    ),
                  ),
                  onPressed: () => widget.onExisting?.call(_known!),
                ),
              ),
            const SizedBox(height: 4),
            AddressFields(controller: _address, keyPrefix: '$k-new-address'),
            const SizedBox(height: 12),
            BusyButton(
              key: Key('$k-new-save'),
              busy: _saving,
              busyLabel: l10n.savingNow,
              onPressed: _save,
              label: l10n.saveAndSelect,
            ),
          ],
        ),
      ),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 4),
    child: TextButton(
      style: TextButton.styleFrom(
        side: BorderSide.none,
        backgroundColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(48, 40),
      ),
      onPressed: () => _switch(context),
      child: Text(
        letters ? context.l10n.billsKeysNumbers : context.l10n.billsKeysLetters,
      ),
    ),
  );
}
