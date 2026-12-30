import 'big_box.dart';

import 'package:flutter/material.dart';

import 'typed_count.dart';

import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../domain/common/contact_links.dart';
import '../../domain/products/product.dart';
import '../../domain/products/product_list.dart';
import '../../l10n/l10n.dart';
import 'contact_buttons.dart';
import 'shop_ui.dart' show FieldLabel;
import 'input_rules.dart';
import 'input_sheet.dart';

/// "WE ARE LOW": THE MESSAGE TO ONE SUPPLIER, READY TO SEND
///
/// Opens WhatsApp on the supplier's number with the message already written
/// (what is low, how many to send, how many are left). The app cannot press
/// Send for you: WhatsApp never lets another app send silently, so the last tap
/// is yours. The first time, it asks for the supplier's number and keeps it
/// with the supplier in Settings.
Future<void> messageSupplier(
  BuildContext context, {
  required String supplier,
  required List<Product> products,
}) async {
  final settings = context.read<SettingsRepository>();
  final shop = shopNameOf(context);
  var phone = settings.settings.supplierPhone(supplier);
  if (whatsAppNumber(phone) == null) {
    final typed = await askSupplierNumber(context, supplier: supplier);
    if (typed == null || !context.mounted) return;
    phone = typed;
    await settings.setSupplierPhone(supplier, phone);
    if (!context.mounted) return;
  }
  await openContactLink(
    context,
    whatsAppUri(
      phone,
      supplierOrderMessage(
        supplier: supplier,
        products: products,
        shopName: shop,
      ),
    ),
  );
}

/// Asks for a supplier's WhatsApp number; null when closed. The number is
/// checked in the sheet, so a wrong one is said before anything opens.
///
/// [initial] fills the box with the number saved now, and [title] replaces
/// "Message …" (the supplier page's "change the number"). With [canClear],
/// an emptied box comes back as '' to take the number off.
Future<String?> askSupplierNumber(
  BuildContext context, {
  required String supplier,
  String initial = '',
  String? title,
  bool canClear = false,
  String? label,
  String? help,
}) => showInputSheet<String>(
  context: context,
  builder: (sheet) => _NumberSheet(
    supplier: supplier,
    initial: initial,
    title: title,
    canClear: canClear,
    label: label,
    help: help,
  ),
);

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({
    required this.supplier,
    this.initial = '',
    this.title,
    this.canClear = false,
    this.label,
    this.help,
  });

  final String supplier;
  final String initial;
  final String? title;
  final bool canClear;

  /// The box's name and its (i), when the number is not a supplier's.
  final String? label;
  final String? help;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late final _c = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() {
    final v = _c.text.trim();
    if (v.isEmpty && widget.canClear) {
      Navigator.of(context).pop('');
      return;
    }
    if (whatsAppNumber(v) == null) {
      setState(() => _error = context.l10n.enterValidNumber);
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(widget.title ?? l10n.messageSupplierName(widget.supplier)),
      content: CountAbove(
        box: _c,
        most: kPhoneDigits,
        help: widget.help ?? l10n.supplierPhoneHelp,
        name: widget.label ?? l10n.supplierPhoneLabel,
        child: BigBox(
          controller: _c,
          child: TextField(
            key: const Key('supplier-number'),
            controller: _c,
            autofocus: true,
            keyboardType: TextInputType.phone,
            inputFormatters: phoneInput(),
            maxLength: kPhoneDigits,
            buildCounter: noCounter,
            decoration: InputDecoration(
              label: FieldLabel(widget.label ?? l10n.supplierPhoneLabel),
              errorText: _error,
            ),
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _done(),
          ),
        ),
      ),
      actions: [
        FilledButton(
          key: const Key('supplier-number-save'),
          onPressed: _done,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
