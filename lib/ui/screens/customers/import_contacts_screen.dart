import 'package:solar_icons/solar_icons.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:provider/provider.dart';

import '../../../data/customer_repository.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/text_file.dart';
import '../../../domain/customers/contact_import.dart';
import '../../../domain/customers/customer.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/field_help.dart';
import '../../shell/plus_room.dart';
import '../../widgets/page_buttons.dart';

/// IMPORT CONTACTS — `/admin/import-contacts`
///
/// Ported from the French Mobiles Flutter port. For a shop starting out with
/// a phone book full of customers: paste it in, see who would be added, add
/// them. Nothing is written until the list is confirmed, and anyone already
/// on the books is skipped by number. The reading rules are in
/// `contact_import.dart`.
/// What reading the phone's contacts came back with.
class PhoneBookRead {
  const PhoneBookRead({this.book, this.blocked = false});

  /// Null when Contacts was not allowed.
  final List<(String, List<String>)>? book;

  /// Refused for good ("Don't ask again"): only Settings can allow it now.
  final bool blocked;
}

/// Reads the phone's contacts, asking for Contacts first. Swapped in tests.
@visibleForTesting
Future<PhoneBookRead> Function() readPhoneBook = _readPhoneBook;

/// Lets the person pick a .csv or .vcf file; what was read from it, or null
/// if none was picked. Swapped in tests.
@visibleForTesting
Future<TextFileRead?> Function() pickContactFile = _pickContactFile;

Future<PhoneBookRead> _readPhoneBook() async {
  final status = await fc.FlutterContacts.permissions.request(
    fc.PermissionType.read,
  );
  if (status != fc.PermissionStatus.granted &&
      status != fc.PermissionStatus.limited) {
    return PhoneBookRead(
      blocked: status == fc.PermissionStatus.permanentlyDenied,
    );
  }
  final all = await fc.FlutterContacts.getAll(
    properties: {fc.ContactProperty.phone},
  );
  return PhoneBookRead(
    book: [
      for (final c in all)
        (c.displayName ?? '', [for (final p in c.phones) p.number]),
    ],
  );
}

Future<TextFileRead?> _pickContactFile() async {
  // Every file is offered. Filtering by type greyed out CSV and contact
  // files that another app (WhatsApp, a file manager, Excel) had saved under
  // a different file type, so the person could not pick their own list.
  // What is picked is checked here instead.
  final file = await FilePicker.pickFile();
  if (file == null) return null;
  if ((await file.length() ?? 0) > kMaxTextFileBytes) {
    return const TextFileRead.problem(TextFileProblem.tooBig);
  }
  return readTextFile(await file.readAsBytes());
}

class ImportContactsScreen extends StatefulWidget {
  const ImportContactsScreen({super.key});

  @override
  State<ImportContactsScreen> createState() => _ImportContactsScreenState();
}

class _ImportContactsScreenState extends State<ImportContactsScreen> {
  final _paste = TextEditingController();
  List<ImportedContact> _found = const [];
  bool _read = false;
  bool _adding = false;

  /// Where what was read came from, so "nothing found" names the right
  /// place: 'paste', 'file' or 'phone'.
  String _source = 'paste';

  /// Numbers the person unticked: a plumber in the phone book is not a
  /// customer.
  final Set<String> _unticked = {};

  void _show(List<ImportedContact> found) {
    setState(() {
      _found = found;
      _unticked.clear();
      _read = true;
    });
  }

  Future<void> _fromPhone() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    PhoneBookRead result;
    try {
      result = await readPhoneBook();
    } catch (_) {
      result = const PhoneBookRead();
    }
    if (!mounted) return;
    final book = result.book;
    if (book == null) {
      messenger.showSnackBar(
        SnackBar(
          // Goes away by itself, button or not (R-13).
          persist: false,
          content: Text(l10n.importContactsDenied),
          action: result.blocked
              ? SnackBarAction(
                  label: l10n.importOpenSettings,
                  onPressed: () =>
                      fc.FlutterContacts.permissions.openSettings(),
                )
              : null,
        ),
      );
      return;
    }
    _source = 'phone';
    _show(contactsFromPhoneBook(book));
  }

  Future<void> _fromFile() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    TextFileRead? read;
    try {
      read = await pickContactFile();
    } catch (_) {
      read = const TextFileRead.problem(TextFileProblem.unreadable);
    }
    if (!mounted || read == null) return;
    final text = read.text;
    if (text == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            read.problem == TextFileProblem.spreadsheet
                ? l10n.importFileIsExcel
                : l10n.importFileUnreadable,
          ),
        ),
      );
      return;
    }
    _source = 'file';
    _show(parseContactFile(text));
  }

  @override
  void dispose() {
    _paste.dispose();
    super.dispose();
  }

  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text == null) return;
    _paste.text = data!.text!;
    _readIt();
  }

  void _readIt() {
    _source = 'paste';
    _show(parseContacts(_paste.text));
  }

  Future<void> _add(List<ImportedContact> fresh) async {
    final repo = context.read<CustomerRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _adding = true);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    var added = 0;
    var failed = 0;
    try {
      for (final (i, c) in fresh.indexed) {
        try {
          await repo.save(
            Customer(
              id: 'c-$stamp-$i',
              name: c.name,
              phone: c.phone,
              createdAt: DateTime.now(),
            ),
          );
          added++;
        } catch (_) {
          // Said below; the ones not saved stay on the list to try again.
          failed++;
        }
      }
    } finally {
      // Add comes back whatever happened (bug review 43: a failed save left
      // it greyed out for good).
      if (mounted) setState(() => _adding = false);
    }
    if (!mounted) return;
    if (failed > 0) {
      // The list stays: those added drop off it, as they are in the book now.
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.importSomeFailed(added, failed))),
      );
      return;
    }
    setState(() {
      _found = const [];
      _read = false;
      _unticked.clear();
      _paste.clear();
    });
    messenger.showSnackBar(SnackBar(content: Text(l10n.importAdded(added))));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    // Hidden customers too: their numbers are still theirs (bug review 43).
    final existing = context.watch<CustomerRepository>().withHidden;
    final fresh = newContacts(_found, existing);
    final skipped = _found.length - fresh.length;
    final ticked = [
      for (final c in fresh)
        if (!_unticked.contains(c.phone)) c,
    ];

    // ONE HAND (owner, 2026-12-24): "Add" stays at the foot of the page,
    // where the thumb is, instead of after the last of hundreds of
    // contacts. It keeps clear of the shell's + at the right.
    final addBar = ticked.isEmpty
        ? null
        : Padding(
            key: const Key('import-add-bar'),
            padding: EdgeInsetsDirectional.fromSTEB(
              16,
              8,
              // The + is 56 wide, 16 from the edge (action_dial.dart).
              PlusRoom.of(context) > 0 ? 16 + 56 + 12 : 16,
              12,
            ),
            child: FilledButton.icon(
              key: const Key('import-add'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: _adding ? null : () => _add(ticked),
              icon: const Icon(SolarIconsOutline.checkCircle),
              label: Text(l10n.importAddAll(ticked.length)),
            ),
          );
    final list = ListView(
      padding: addBar == null
          ? PlusRoom.under(context, const EdgeInsets.all(16))
          : const EdgeInsets.fromLTRB(16, 16, 16, 8),
      children: [
        HelpTitle(
          icon: SolarIconsOutline.userRounded,
          text: l10n.importTitle,
          help: l10n.helpImport,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(l10n.importHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        // The two easy ways: the phone's own contacts, or an exported file.
        FilledButton.icon(
          key: const Key('import-from-phone'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _fromPhone,
          icon: const Icon(SolarIconsOutline.phoneCalling),
          label: Text(l10n.importFromPhone),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('import-from-file'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: _fromFile,
          icon: const Icon(SolarIconsOutline.upload),
          label: Text(l10n.importFromFile),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('import-paste'),
          controller: _paste,
          minLines: 6,
          maxLines: 12,
          decoration: InputDecoration(
            hintText: 'Ramesh Kumar, 98765 43210\nPriya S  9123456780',
          ),
          onChanged: (_) => setState(() => _read = false),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('import-from-clipboard'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _pasteClipboard,
                icon: const Icon(SolarIconsOutline.clipboard),
                label: Text(l10n.importPaste),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                key: const Key('import-read'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _readIt,
                icon: const Icon(SolarIconsOutline.magnifier),
                label: Text(l10n.importRead),
              ),
            ),
          ],
        ),
        if (_read) ...[
          const SizedBox(height: 20),
          Text(
            _found.isEmpty
                ? switch (_source) {
                    'file' => l10n.importNoneInFile,
                    'phone' => l10n.importNoneOnPhone,
                    _ => l10n.importNoneFound,
                  }
                : l10n.importSummary('${fresh.length}', '$skipped'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (fresh.length > 1)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: BoxAction(
                key: const Key('import-tick-all'),
                onPressed: () => setState(() {
                  if (_unticked.isEmpty) {
                    _unticked.addAll(fresh.map((c) => c.phone));
                  } else {
                    _unticked.clear();
                  }
                }),
                label: _unticked.isEmpty
                    ? l10n.importUntickAll
                    : l10n.importTickAll,
              ),
            ),
          for (final c in fresh)
            CheckboxListTile(
              key: Key('import-${c.phone}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: !_unticked.contains(c.phone),
              onChanged: (on) => setState(() {
                if (on == true) {
                  _unticked.remove(c.phone);
                } else {
                  _unticked.add(c.phone);
                }
              }),
              title: Text(c.name.isEmpty ? l10n.noNameGiven : c.name),
              subtitle: Text(formatPhone(c.phone)),
            ),
        ],
      ],
    );
    if (addBar == null) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: list),
        addBar,
      ],
    );
  }
}
