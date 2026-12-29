import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/common/money.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/sales/exchange.dart';
import '../../../l10n/l10n.dart';
import '../../theme/form_look.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_buttons.dart';

/// The customer's phones the shop has not paid for yet: one of them is given
/// on this bill, or another one is added. `phone` null: add another.
/// Null when closed.
Future<({SecondHandDevice? phone})?> pickExchangePhone(
  BuildContext context,
  List<SecondHandDevice> waiting,
) => showInputSheet<({SecondHandDevice? phone})>(
  context: context,
  builder: (sheet) => InputSheet(
    title: Text(sheet.l10n.exchangeWhich),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in waiting)
          ListTile(
            key: Key('exchange-pick-${d.id}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(SolarIconsOutline.smartphone),
            title: Text(d.title),
            subtitle: d.imei.isEmpty ? null : Text('IMEI ${d.imei}'),
            trailing: Text(
              rupees(d.owedToSeller),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onTap: () => Navigator.of(sheet).pop((phone: d)),
          ),
        ListTile(
          key: const Key('exchange-pick-new'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(SolarIconsOutline.addCircle),
          title: Text(sheet.l10n.exchangeAnother),
          onTap: () => Navigator.of(sheet).pop((phone: null)),
        ),
      ],
    ),
    actions: const [],
  ),
);

/// The old phone on a bill being made: its name, its IMEI, what comes off,
/// and a ✕ to take it off.
class ExchangeLine extends StatelessWidget {
  const ExchangeLine({super.key, required this.phone, required this.onRemove});

  final ExchangePhone phone;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final style = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: look.accentInk,
    );
    return Material(
      color: look.soft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
        child: Row(
          children: [
            Icon(
              SolarIconsOutline.smartphoneUpdate,
              size: 20,
              color: look.accentInk,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.exchangeNamed(phone.title), style: style),
                  if (phone.imei.isNotEmpty)
                    Text(
                      'IMEI ${phone.imei}',
                      style: TextStyle(fontSize: 13, color: look.accentInk),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('− ${rupees(phone.value)}', style: style),
            IconButton(
              key: const Key('sale-exchange-remove'),
              tooltip: context.l10n.exchangeRemove,
              style: softIconLook(context, danger: true),
              icon: const Icon(SolarIconsOutline.closeCircle, size: 20),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
