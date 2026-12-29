import 'package:flutter/material.dart';

import 'typed_count.dart';

import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../domain/common/contact_links.dart' show whatsAppNumber;
import '../../domain/settings/option_set.dart' show normalizeOption;
import '../../domain/settings/shop_settings.dart' show OptionKind;
import '../../l10n/l10n.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'save_guard.dart';

/// Who the form is for: a supplier the shop buys from, or an outside labour
/// person the shop sends repair work to.
enum ContactKind { supplier, outsidePerson }

/// What the form gives back: the name, a number ('' for none), a note.
typedef ContactDetails = ({String name, String phone, String note});

/// ADD OR EDIT A SUPPLIER OR AN OUTSIDE PERSON
///
/// Name, phone number and a note, in one sheet from the bottom. A supplier
/// and an outside person are names on bills and repairs, so the name is the
/// link: it is typed once, when they are added, and then kept as it is, so
/// every old purchase and job still finds them. The number and the note can
/// be changed at any time.
///
/// [name] null is a new one; [existing] are the names already on the list,
/// so the same person is not added twice.
Future<ContactDetails?> showContactForm(
  BuildContext context, {
  required ContactKind kind,
  String? name,
  String phone = '',
  String note = '',
  List<String> existing = const [],
}) => showInputSheet<ContactDetails>(
  context: context,
  builder: (_) => _ContactSheet(
    kind: kind,
    name: name,
    phone: phone,
    note: note,
    existing: existing,
  ),
);

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({
    required this.kind,
    required this.name,
    required this.phone,
    required this.note,
    required this.existing,
  });

  final ContactKind kind;
  final String? name;
  final String phone;
  final String note;
  final List<String> existing;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  late final _name = TextEditingController(text: widget.name ?? '');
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
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_adding)
            TextField(
              key: const Key('contact-name'),
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.name,
                errorText: _nameError,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            )
          else ...[
            Text(
              widget.name!,
              key: const Key('contact-name-fixed'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(l10n.contactNameFixed, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 12),
          CountAbove(
            box: _phone,
            most: kPhoneDigits,
            child: TextField(
              key: const Key('contact-phone'),
              controller: _phone,
              autofocus: !_adding,
              keyboardType: TextInputType.phone,
              inputFormatters: phoneInput(),
              maxLength: kPhoneDigits,
              buildCounter: noCounter,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.contactPhoneOptional,
                errorText: _phoneError,
              ),
              onChanged: (_) {
                if (_phoneError != null) setState(() => _phoneError = null);
              },
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('contact-note'),
            controller: _note,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.contactNote),
          ),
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
  final done = await guardRun(context, () async {
    Future<void> write(Future<OptionWriteResult> w) async {
      final r = await w;
      if (!r.ok) throw r.error ?? '';
    }

    // A name not on the list yet joins it (an edit of someone who is only
    // on old bills puts them on the list too).
    if (!s
        .list(list)
        .values
        .any((n) => normalizeOption(n) == normalizeOption(picked.name))) {
      await write(
        supplier
            ? settings.addOption(OptionKind.suppliers, picked.name)
            : settings.addOption(OptionKind.outsideLabour, picked.name),
      );
    }
    await write(
      supplier
          ? settings.setSupplierPhone(picked.name, picked.phone)
          : settings.setLabourPhone(picked.name, picked.phone),
    );
    await write(
      supplier
          ? settings.setSupplierNote(picked.name, picked.note)
          : settings.setLabourNote(picked.name, picked.note),
    );
  });
  if (!done) return null;
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.contactSaved(picked.name))),
  );
  return picked.name;
}
