// A payment method stored in another spelling (another app, an older build)
// is read as the method it names (bug list §10).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/sales/payment_methods.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

void main() {
  test('the rule: known methods in this build\'s spelling, others kept', () {
    expect(canonicalMethod('cash'), 'Cash');
    expect(canonicalMethod(' UPI '), 'UPI');
    expect(canonicalMethod('bajaj finance'), 'Bajaj Finance');
    expect(canonicalMethod('GPay'), 'GPay');
    expect(canonicalMethod(null), 'Cash');
    expect(canonicalMethod('', empty: ''), '');
  });

  test('a bill paid "cash" counts as Cash; "bajaj finance" is finance', () {
    final cash = Sale.fromMap('s', {'paymentMethod': 'cash'});
    expect(cash.paymentMethod, 'Cash');
    final financed = Sale.fromMap('s', {'paymentMethod': 'bajaj finance'});
    expect(isFinanceMethod(financed.paymentMethod), isTrue);
    expect(
      Collection.fromMap({'amount': 100, 'method': ' upi '}).method,
      'UPI',
    );
  });

  test('a repair advance, an expense, a seller and a supplier payment', () {
    expect(
      ServiceOrder.fromMap('o', {'advanceMethod': 'upi'}).advanceMethod,
      'UPI',
    );
    expect(Expense.fromMap('e', {'method': 'CASH'}).method, 'Cash');
    expect(Expense.fromMap('e', {'method': 'CASH'}).isCash, isTrue);
    expect(SellerPayment.fromMap({'method': 'card'}).method, 'Card');
    expect(SupplierPayment.fromMap({'method': 'cash'}).method, 'Cash');
  });

  test('salary: an advance in "cash"; a month carried stays carried', () {
    expect(SalaryAdvance.fromMap('a', {'method': 'cash'}).method, 'Cash');
    expect(SalaryMonth.fromMap({'method': 'carried'}).method, kCarried);
    expect(SalaryMonth.fromMap(const {}).method, '');
  });
}
