import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import 'big_box.dart';
import 'typed_count.dart';

import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../domain/common/contact_links.dart' show whatsAppNumber;
import '../../domain/settings/option_set.dart' show normalizeOption;
import '../../domain/settings/shop_settings.dart' show OptionKind;
import '../../l10n/l10n.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'new_option.dart';
import 'save_guard.dart';

/// Who the form is for: a supplier the shop buys from, or an outside labour
/// person the shop sends repair work to.
enum ContactKind { supplier, outsidePerson }

/// What the form gives back: the name, a number ('' for none), a note.
typedef ContactDetails = ({String name, String phone, String note});

/// ADD OR EDIT A SUPPLIER OR AN OUTSIDE PERSON
///
/// The one form for this, wherever a supplier or an outside person is added
/// (owner, 2026-12-29): the name and the mobile number, and on an edit a
/// note too. A supplier
/// and an outside person are names on bills and repairs, so the name is the
/// link: it is typed once, when they are added, and then kept as it is, so
/// every old purchase and job still finds them. The number and the note can
/// be changed at any time.
///
/// [name] null is a new one, with [typed] in its name box already; [existing] are the names already on the list,
/// so the same person is not added twice.
Future<ContactDetails?> showContactForm(
  BuildContext context, {
  required ContactKind kind,
  String? name,
  String typed = '',
  String phone = '',
  String note = '',
  List<String> existing = const [],
}) => showInputSheet<ContactDetails>(
  context: context,
  builder: (_) => _ContactSheet(
    kind: kind,
    name: name,
    typed: typed,
    phone: phone,
    note: note,
    existing: existing,
  ),
);

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({
    required this.kind,
    required this.name,
    required this.typed,
    required this.phone,
    required this.note,
    required this.existing,
  });

  final ContactKind kind;
  final String? name;
  final String typed;
  final String phone;
  final String note;
  final List<String> existing;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  late final _name = TextEditingController(text: widget.name ?? widget.typed);
  late final _phone = TextEditingController(text: widget.phone);
  late final _note = TextEditingController(text: widget.note);
  String? _nameError;
  String? _phoneError;

  bool get _adding => widget.name == null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = context.l10n;
    final name = _adding ? _name.text.trim() : widget.name!.trim();
    final phone = _phone.text.trim();
    String? nameError;
    String? phoneError;
    if (name.isEmpty) {
      nameError = l10n.contactNameNeeded;
    } else if (_adding) {
      for (final n in widget.existing) {
        if (normalizeOption(n) == normalizeOption(name)) {
          nameError = l10n.contactNameTaken(n);
          break;
        }
      }
    }
    if (phone.isNotEmpty && whatsAppNumber(phone) == null) {
      phoneError = l10n.enterValidNumber;
    }
    if (nameError != null || phoneError != null) {
      setState(() {
        _nameError = nameError;
        _phoneError = phoneError;
      });
      return;
    }
    Navigator.of(context)
        .pop((name: name, phone: phone, note: _note.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final supplier = widget.kind == ContactKind.supplier;
    final title = switch ((supplier, _adding)) {
      (true, true) => l10n.contactAddSupplier,
      (true, false) => l10n.contactEditSupplier,
      (false, true) => l10n.contactAddOutside,
      (false, false) => l10n.contactEditOutside,
    };
    return InputSheet(
      title: Text(title),
      help: _adding ? null : l10n.contactNameFixed,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_adding)
            BigBox(
              controller: _name,
              child: TextField(
                key: const Key('contact-name'),
                controller: _name,
                // A name already typed waits for its number.
                autofocus: widget.typed.isEmpty,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.name,
                  errorText: _nameError,
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
            )
          else ...[
            Text(
              widget.name!,
              key: const Key('contact-name-fixed'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          CountAbove(
            box: _phone,
            most: kPhoneDigits,
            child: BigBox(
              controller: _phone,
              child: TextField(
                key: const Key('contact-phone'),
                controller: _phone,
                autofocus: !_adding || widget.typed.isNotEmpty,
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInput(),
                maxLength: kPhoneDigits,
                buildCounter: noCounter,
                textInputAction: _adding
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.contactPhoneOptional,
                  errorText: _phoneError,
                ),
                onChanged: (_) {
                  if (_phoneError != null) setState(() => _phoneError = null);
                },
              ),
            ),
          ),
          if (!_adding) ...[
            const SizedBox(height: 12),
            BigBox(
              controller: _note,
              lines: 3,
              child: TextField(
                key: const Key('contact-note'),
                controller: _note,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                  labelText: l10n.contactNote,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('contact-save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Adds a supplier ([name] null) or edits one, and keeps what was typed in
/// the shop's settings: the name on the Suppliers list, the number and the
/// note with it. Returns the name saved, or null when nothing was.
Future<String?> addOrEditSupplier(BuildContext context, {String? name}) =>
    _addOrEdit(context, ContactKind.supplier, name);

/// The same for an outside labour person.
Future<String?> addOrEditOutsidePerson(BuildContext context, {String? name}) =>
    _addOrEdit(context, ContactKind.outsidePerson, name);

/// ADD ONE FROM A FORM: a new supplier or outside person while buying,
/// billing or repairing, in the same small form. [typed] is what was typed in
/// the search already.
///
/// The name comes back even when keeping it in the shop's list failed (which
/// is said): the form that asked goes on with it, as before. Null: cancelled.
/// [settings] is given by the form, which may itself be over the page, where
/// the shop's settings cannot be looked up.
Future<String?> addContactPerson(
  BuildContext context,
  ContactKind kind, {
  required SettingsRepository? settings,
  String typed = '',
}) async {
  final list = kind == ContactKind.supplier
      ? OptionKind.suppliers
      : OptionKind.outsideLabour;
  final existing = settings?.settings.list(list).values ?? const <String>[];
  final got = await showContactForm(
    context,
    kind: kind,
    typed: typed,
    existing: existing,
  );
  if (got == null || !context.mounted) return null;
  // A name close to one on the list is asked about, as on every list. One
  // that was typed in the search has been asked about there.
  if (normalizeOption(got.name) != normalizeOption(typed)) {
    final sure = await askNewOption(
      context,
      existing: existing,
      typed: got.name,
    );
    if (sure == null) return null;
    if (!sure.isNew) return sure.value;
  }
  if (settings == null || !context.mounted) return got.name;
  await _keep(context, settings, kind, got, isNew: true);
  return got.name;
}

/// The name on the shop's list, its number and its note with it.
Future<bool> _keep(
  BuildContext context,
  SettingsRepository settings,
  ContactKind kind,
  ContactDetails who, {
  required bool isNew,
}) {
  final supplier = kind == ContactKind.supplier;
  final list = supplier ? OptionKind.suppliers : OptionKind.outsideLabour;
  return guardRun(context, () async {
    Future<void> write(Future<OptionWriteResult> w) async {
      final r = await w;
      if (!r.ok) throw r.error ?? '';
    }

    // A name not on the list yet joins it (an edit of someone who is only
    // on old bills puts them on the list too).
    if (!settings.settings
        .list(list)
        .values
        .any((n) => normalizeOption(n) == normalizeOption(who.name))) {
      await write(settings.addOption(list, who.name));
    }
    // A new one has no note box; an empty number clears nothing that an old
    // bill's supplier may have.
    if (!isNew || who.phone.isNotEmpty) {
      await write(
        supplier
            ? settings.setSupplierPhone(who.name, who.phone)
            : settings.setLabourPhone(who.name, who.phone),
      );
    }
    if (isNew) return;
    await write(
      supplier
          ? settings.setSupplierNote(who.name, who.note)
          : settings.setLabourNote(who.name, who.note),
    );
  });
}

Future<String?> _addOrEdit(
  BuildContext context,
  ContactKind kind,
  String? name,
) async {
  final SettingsRepository settings;
  try {
    settings = context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    return null;
  }
  final s = settings.settings;
  final supplier = kind == ContactKind.supplier;
  final list = supplier ? OptionKind.suppliers : OptionKind.outsideLabour;
  final picked = await showContactForm(
    context,
    kind: kind,
    name: name,
    phone: name == null
        ? ''
        : supplier
        ? s.supplierPhone(name)
        : s.labourPhone(name),
    note: name == null
        ? ''
        : supplier
        ? s.supplierNote(name)
        : s.labourNote(name),
    existing: s.list(list).values,
  );
  if (picked == null || !context.mounted) return null;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final done = await _keep(
    context,
    settings,
    kind,
    picked,
    isNew: name == null,
  );
  if (!done) return null;
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.contactSaved(picked.name))),
  );
  return picked.name;
}
