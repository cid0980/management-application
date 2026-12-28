import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/due_split.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';

DueItem _bill(String id, num owed, DateTime? at) =>
    DueItem(kind: DueKind.bill, id: id, owed: owed, at: at);

DueItem _repair(String id, num owed, DateTime? at) =>
    DueItem(kind: DueKind.repair, id: id, owed: owed, at: at);

Map<String, num> _byId(List<DuePart> parts) => {
  for (final p in parts) p.item.id: p.amount,
};

void main() {
  group('one amount over what a person owes, oldest first', () {
    final items = [
      _bill('new-bill', 500, DateTime(2026, 3, 10)),
      _repair('old-repair', 300, DateTime(2026, 3, 1)),
      _bill('mid-bill', 400, DateTime(2026, 3, 5)),
    ];

    test('the oldest is cleared first, the newest is left owing', () {
      final parts = splitOldestFirst(items, 900);
      expect(parts.map((p) => p.item.id), [
        'old-repair',
        'mid-bill',
        'new-bill',
      ]);
      expect(_byId(parts), {'old-repair': 300, 'mid-bill': 400, 'new-bill': 200});
      expect(parts[0].clears, isTrue);
      expect(parts[1].clears, isTrue);
      expect(parts[2].clears, isFalse);
    });

    test('less than the oldest owes goes on the oldest alone', () {
      final parts = splitOldestFirst(items, 100);
      expect(_byId(parts), {'old-repair': 100});
      expect(parts.single.clears, isFalse);
    });

    test('exactly everything clears everything', () {
      final parts = splitOldestFirst(items, 1200);
      expect(parts.length, 3);
      expect(parts.every((p) => p.clears), isTrue);
      expect(parts.fold<num>(0, (t, p) => t + p.amount), 1200);
    });

    test('more than is owed places only what is owed', () {
      final parts = splitOldestFirst(items, 5000);
      expect(parts.fold<num>(0, (t, p) => t + p.amount), 1200);
    });

    test('nothing, or a negative amount, places nothing', () {
      expect(splitOldestFirst(items, 0), isEmpty);
      expect(splitOldestFirst(items, -50), isEmpty);
    });

    test('paise add up without drift', () {
      final parts = splitOldestFirst([
        _bill('a', 10.1, DateTime(2026, 1, 1)),
        _bill('b', 20.2, DateTime(2026, 1, 2)),
      ], 30.3);
      expect(_byId(parts), {'a': 10.1, 'b': 20.2});
      expect(parts.last.clears, isTrue);
    });
  });

  test('one with no date counts as the oldest; the same day keeps the '
      'order given', () {
    final parts = splitOldestFirst([
      _bill('b1', 100, DateTime(2026, 3, 1)),
      _repair('r1', 100, DateTime(2026, 3, 1)),
      _bill('undated', 100, null),
    ], 300);
    expect(parts.map((p) => p.item.id), ['undated', 'b1', 'r1']);
  });

  test('something owing nothing is never paid', () {
    final parts = splitOldestFirst([
      _bill('paid', 0, DateTime(2026, 1, 1)),
      _bill('owing', 200, DateTime(2026, 2, 1)),
    ], 200);
    expect(_byId(parts), {'owing': 200});
  });

  group('what a person owes, counted as Due payments counts it', () {
    final owing = Sale(
      id: 's-owing',
      customerPhone: '9876543210',
      items: const [SaleItem(description: 'Cover', unitPrice: 1000)],
      amountPaid: 400,
      status: SaleStatus.completed,
      completedAt: DateTime(2026, 3, 2),
    );
    final paid = Sale(
      id: 's-paid',
      customerPhone: '9876543210',
      items: const [SaleItem(description: 'Cover', unitPrice: 1000)],
      amountPaid: 1000,
      status: SaleStatus.completed,
      completedAt: DateTime(2026, 3, 1),
    );
    const draft = Sale(
      id: 's-draft',
      customerPhone: '9876543210',
      items: [SaleItem(description: 'Cover', unitPrice: 1000)],
    );
    final handedBack = ServiceOrder(
      id: 'r-owing',
      orderNumber: 'RO-1',
      customerPhone: '9876543210',
      brand: 'Honor',
      model: 'X9b',
      estimatedPrice: 1000,
      finalPrice: 1000,
      status: 'Completed',
      completedAt: DateTime(2026, 3, 1),
      creditLeft: 600,
    );
    const onBench = ServiceOrder(
      id: 'r-bench',
      orderNumber: 'RO-2',
      customerPhone: '9876543210',
      brand: 'Honor',
      model: 'X9b',
      estimatedPrice: 1000,
      status: 'Ready',
      creditLeft: 600,
    );

    test('a completed bill with a balance and a handed-back repair with '
        'credit left; nothing paid in full, drafted or still on the bench', () {
      final items = dueItemsOf(
        bills: [owing, paid, draft],
        repairs: [handedBack, onBench],
      );
      expect({for (final i in items) i.id: i.owed}, {
        's-owing': 600,
        'r-owing': 600,
      });
      expect(totalDue(items), 1200);
      expect(items.firstWhere((i) => i.id == 'r-owing').kind, DueKind.repair);
    });

    test('collected oldest first: the repair, then the bill', () {
      final parts = splitOldestFirst(
        dueItemsOf(bills: [owing], repairs: [handedBack]),
        700,
      );
      expect(_byId(parts), {'r-owing': 600, 's-owing': 100});
    });
  });

  group('a split payment over what a person owes (change A)', () {
    final items = [
      _bill('new-bill', 500, DateTime(2026, 3, 10)),
      _repair('old-repair', 300, DateTime(2026, 3, 1)),
      _bill('mid-bill', 400, DateTime(2026, 3, 5)),
    ];

    test('the cash part goes on first, the UPI part from where it stopped',
        () {
      final placed = splitEachOldestFirst(items, [500, 300]);
      expect(placed.length, 2);
      expect(_byId(placed[0]), {'old-repair': 300, 'mid-bill': 200});
      expect(_byId(placed[1]), {'mid-bill': 200, 'new-bill': 100});
    });

    test('together they go exactly where one payment of their total goes', () {
      final placed = splitEachOldestFirst(items, [250, 650]);
      final together = <String, num>{};
      for (final part in placed.expand((p) => p)) {
        together[part.item.id] = (together[part.item.id] ?? 0) + part.amount;
      }
      expect(together, _byId(splitOldestFirst(items, 900)));
    });

    test('a part of nothing places nothing; one payment is as before', () {
      final placed = splitEachOldestFirst(items, [0, 100]);
      expect(placed[0], isEmpty);
      expect(_byId(placed[1]), {'old-repair': 100});
      expect(
        _byId(splitEachOldestFirst(items, [900]).single),
        _byId(splitOldestFirst(items, 900)),
      );
    });
  });
}
