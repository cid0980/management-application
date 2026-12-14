// A status stored in another spelling (another app, an older build) is read
// as the status it names, not as something else (bug list §10).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  group('a repair', () {
    test('"completed" is Completed, and closed', () {
      final o = ServiceOrder.fromMap('o', {'status': 'completed'});
      expect(o.status, 'Completed');
      expect(o.closed, isTrue);
    });

    test('" READY " is Ready; "in progress" is In Progress', () {
      expect(ServiceOrder.fromMap('o', {'status': ' READY '}).status, 'Ready');
      expect(
        ServiceOrder.fromMap('o', {'status': 'in progress'}).status,
        'In Progress',
      );
    });

    test('none is Received; one this build does not know stays as written', () {
      expect(ServiceOrder.fromMap('o', const {}).status, 'Received');
      expect(
        ServiceOrder.fromMap('o', {'status': 'With courier'}).status,
        'With courier',
      );
    });
  });

  group('a bill', () {
    test('"Completed" and " CANCELLED " are read as they say', () {
      expect(
        Sale.fromMap('s', {'status': 'Completed'}).status,
        SaleStatus.completed,
      );
      expect(
        Sale.fromMap('s', {'status': ' CANCELLED '}).status,
        SaleStatus.cancelled,
      );
    });

    test('an unknown one is still a draft, which moves nothing', () {
      expect(Sale.fromMap('s', {'status': 'pending'}).status, SaleStatus.draft);
    });
  });

  group('an enquiry', () {
    test('"won" is Won; an unknown one stays as written', () {
      expect(Enquiry.fromMap('e', {'status': 'won'}).status, 'Won');
      expect(
        Enquiry.fromMap('e', {'status': 'waiting for stock'}).status,
        'Waiting For Stock',
      );
      expect(Enquiry.fromMap('e', {'status': 'Called'}).status, 'Called');
      expect(Enquiry.fromMap('e', const {}).status, 'Open');
    });
  });

  test('a salary month stored as "Paid" is paid, so it is not paid twice', () {
    expect(SalaryMonth.fromMap({'status': 'Paid'}).status, SalaryStatus.paid);
    expect(SalaryMonth.fromMap({'status': 'draft'}).status, SalaryStatus.draft);
  });

  test('a punch request stored as "Approved" is approved', () {
    expect(
      PunchRequest.fromMap('r', {'status': 'Approved'}).status,
      RequestStatus.approved,
    );
    expect(
      PunchRequest.fromMap('r', {'status': 'odd'}).status,
      RequestStatus.pending,
    );
  });

  test(
    'a repair part used "2" times and a "30"-day warranty, stored as text',
    () {
      final o = ServiceOrder.fromMap('o', {
        'warrantyDays': ' 30 ',
        'partsUsed': [
          {'productId': 'p-1', 'name': 'Battery', 'quantity': '2'},
        ],
      });
      expect(o.warrantyDays, 30);
      expect(o.partsUsed.single.quantity, 2);
    },
  );
}
