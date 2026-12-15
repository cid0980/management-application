import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/domain/service/service_order.dart';

String _said(StickerData data, StickerField f, {bool named = true}) =>
    data.textOf(
      StickerItem(
        id: 'a',
        kind: StickerKind.field,
        field: f,
        text: named ? stickerLeadOf(f) : '',
        x: 0,
        y: 0,
        w: 10,
        h: 4,
      ),
    );

void main() {
  test('a phone\'s RAM, storage and other details print on its sticker', () {
    final data = LabelPrintJob.phone(
      const SecondHandDevice(
        id: 'd',
        brand: 'Samsung',
        model: 'A54',
        ram: '8GB',
        rom: '128GB',
        colour: 'Black',
        batteryHealth: 87,
        purchasePrice: 9999,
        askingPrice: 18500,
        sellerIdProof: 'ID 4455',
        gradeDetails: {kWarrantyExpiry: '2027-03-09'},
      ),
      number: 7,
    ).data();
    expect(_said(data, StickerField.ram), 'RAM 8GB');
    expect(_said(data, StickerField.ram, named: false), '8GB');
    expect(_said(data, StickerField.storage), 'Storage 128GB');
    expect(_said(data, StickerField.memory), '8GB/128GB');
    expect(_said(data, StickerField.battery), 'Battery 87%');
    expect(_said(data, StickerField.warranty), 'Warranty till 09/03/2027');
    // Not recorded: nothing at all, not a word with nothing after it.
    expect(_said(data, StickerField.serial), '');
    expect(_said(data, StickerField.boughtOn), '');
    // What the shop paid and the seller's ID proof never reach a sticker.
    final all = data.more.values.join(' ');
    expect(all, isNot(contains('9,999')));
    expect(all, isNot(contains('ID 4455')));
  });

  test('a repair\'s details print on its sticker', () {
    final data = LabelPrintJob.repair(
      ServiceOrder(
        id: 'o',
        orderNumber: 'S-9',
        customerName: 'Ravi',
        customerPhone: '98400 12345',
        brand: 'Redmi',
        model: 'Note 12',
        imei: '861234567890123',
        lockType: 'PIN',
        lockValue: '4321',
        accessories: const ['SIM', 'Cover'],
        estimatedPrice: 2500,
        advancePaid: 500,
        rawMaterialCost: 777,
        technician: 'arun@shop.test',
        receivedAt: DateTime(2026, 12, 15),
      ),
      number: 7,
    ).data();
    expect(_said(data, StickerField.number), 'S-9');
    expect(_said(data, StickerField.imei), 'IMEI 861234567890123');
    expect(_said(data, StickerField.lock), 'Lock: 4321');
    expect(_said(data, StickerField.accessories), 'With: SIM, Cover');
    expect(_said(data, StickerField.estimate), 'Estimate ₹2,500');
    expect(_said(data, StickerField.advance), 'Advance ₹500');
    expect(_said(data, StickerField.balance), 'To pay ₹2,000');
    expect(_said(data, StickerField.technician), 'Tech: arun');
    expect(_said(data, StickerField.cameIn), 'In 15/12/2026');
    expect(_said(data, StickerField.charged), '');
    expect(data.more.values.join(' '), isNot(contains('777')));
  });

  test('every part offered has an example to show in the editor', () {
    for (final use in StickerUse.values) {
      final data = StickerData.sampleFor(use);
      for (final f in [
        ...stickerFieldsFor(use),
        ...stickerMoreFieldsFor(use),
      ]) {
        expect(_said(data, f), isNotEmpty, reason: '${use.name} ${f.name}');
      }
    }
  });

  test('the new parts survive saving', () {
    final layout = StickerLayout.standard().added(
      const StickerItem(
        id: 'r',
        kind: StickerKind.field,
        field: StickerField.ram,
        text: 'RAM ',
        x: 1,
        y: 1,
        w: 10,
        h: 4,
      ),
    );
    final back = StickerLayout.decode(layout.encode())!.byId('r')!;
    expect(back.field, StickerField.ram);
    expect(back.text, 'RAM ');
  });
}
