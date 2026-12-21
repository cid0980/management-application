// "Leave this form?" only when something was changed. The repair form stamps
// when a job was given to someone and when an advance was taken each time it
// is read, so a form left open past the minute looked changed (2026-12-19).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';

ServiceOrder order(
  DateTime now, {
  String technicianUid = 'u-1',
  num advance = 500,
  String method = 'Cash',
}) => ServiceOrder(
  id: 'new',
  orderNumber: '',
  customerName: 'Ramesh K',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy A54',
  technicianUid: technicianUid,
  assignedAt: now,
  advancePaid: advance,
  advanceMethod: method,
  payments: advanceAfterEdit(null, advance, method, now),
);

void main() {
  final opened = DateTime(2026, 12, 19, 10, 0, 59);
  final later = DateTime(2026, 12, 19, 10, 5);

  test('time going by is not a change', () {
    expect(repairFormState(order(later)), repairFormState(order(opened)));
  });

  test('a new technician, advance or way of paying is a change', () {
    final before = repairFormState(order(opened));
    expect(repairFormState(order(opened, technicianUid: 'u-2')), isNot(before));
    expect(repairFormState(order(opened, advance: 600)), isNot(before));
    expect(repairFormState(order(opened, method: 'UPI')), isNot(before));
  });
}
