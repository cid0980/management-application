// A phone they asked for, sold to them however it got on the bill: their
// open enquiry is Won with the bill's number (flow review #4).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/bill_enquiries.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

void main() {
  const asked = Enquiry(
    id: 'w1',
    customerName: 'Ravi',
    customerPhone: '9876543210',
    about: 'Second-hand handset',
    brand: 'Samsung',
    model: 'M30',
  );
  const sold = SecondHandDevice(
    id: 'p1',
    brand: 'Samsung',
    model: 'M31',
    askingPrice: 10500,
    status: kSold,
  );
  const bill = Sale(
    id: 's1',
    invoiceNumber: 'INV-7',
    customerPhone: '9876543210',
    status: SaleStatus.completed,
    items: [
      SaleItem(
        description: 'Samsung M31',
        unitPrice: 10500,
        source: LineSource.secondHand,
        recordId: 'p1',
      ),
    ],
  );

  test('a finished bill with the phone marks the enquiry Won', () async {
    final enquiries = InMemoryEnquiryStore(seed: [asked]);
    final stock = InMemorySecondHandStore(seed: [sold]);
    addTearDown(enquiries.dispose);
    addTearDown(stock.dispose);
    await closeEnquiriesOnBill(enquiries, stock, bill);
    final e = enquiries.byId('w1')!;
    expect(e.status, 'Won');
    expect(e.outcomeRef, 'INV-7');
  });

  test('a bill still waiting leaves it open', () async {
    final enquiries = InMemoryEnquiryStore(seed: [asked]);
    final stock = InMemorySecondHandStore(seed: [sold]);
    addTearDown(enquiries.dispose);
    addTearDown(stock.dispose);
    await closeEnquiriesOnBill(
      enquiries,
      stock,
      bill.copyWith(status: SaleStatus.draft),
    );
    expect(enquiries.byId('w1')!.status, 'Open');
  });
}
