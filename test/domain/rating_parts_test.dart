import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/ratings/rating_parts.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

const _order = ServiceOrder(
  id: 'o1',
  orderNumber: 'SO-1',
  customerName: 'Ravi Kumar',
  customerPhone: '9876543210',
  status: 'Completed',
);

Rating _ask(List<String>? choices) => ratingRequestFor(
  order: _order,
  shopId: 's',
  shopName: 'FM',
  now: DateTime(2026),
  choices: choices,
);

void main() {
  test('the usual answers are the same in the app, the web page and the '
      'rules', () {
    List<String> inside(String path, String from, String to) {
      final text = File(path).readAsStringSync();
      final start = text.indexOf(from);
      return RegExp(r"'([a-z]+/(?:high|low)/@[a-z]+)'")
          .allMatches(text.substring(start, text.indexOf(to, start)))
          .map((m) => m.group(1)!)
          .toList();
    }

    expect(
      inside('hosting/rate-core.js', 'var CHOICES', '];'),
      kUsualRatingChoices,
    );
    expect(
      inside('firestore.rules', 'function usualChoices()', '];'),
      kUsualRatingChoices,
    );
  });

  test('a plain repair asks as it always did: no new keys', () {
    for (final choices in [null, kUsualRatingChoices]) {
      final m = _ask(choices).toRequestMap();
      expect(m.containsKey('choices'), isFalse);
      expect(m.containsKey('kind'), isFalse);
    }
  });

  test(
    "the shop's changed answers go on the request, only the parts asked",
    () {
      final m = _ask(['who/high/Smiled', 'sale/low/Old box']).toRequestMap();
      expect(m['choices'], ['who/high/Smiled']);
      // All taken off stays none, on the request and when read back.
      expect(Rating.fromMap('t', _ask([]).toRequestMap()).choices, isEmpty);
    },
  );

  test('a rating from before the parts opens, and stands for the person', () {
    final r = Rating.fromMap('t', {'shopId': 's', 'orderId': 'o', 'stars': 4});
    expect(r.partStars, isEmpty);
    expect(r.picked, isEmpty);
    expect(r.isSale, isFalse);
    expect(r.personStars, 4);
    expect(r.choices, kUsualRatingChoices);
  });

  test('stars that make no sense are left out', () {
    final r = Rating.fromMap('t', {
      'stars': 4,
      'partStars': {'who': 9, 'time': 2, 'price': 3},
    });
    expect(r.partStars, {RatingPart.time: 2});
  });

  test('an outside person who did the job is named, not "nobody"', () {
    final job = ServiceOrder.fromMap('o', {
      ..._order.toMap(),
      'outsideLabourBy': 'Babu',
    });
    final g = ratingsByTechnician([
      const Rating(token: 't', shopId: 's', orderId: 'o', stars: 4),
    ], (_) => job).single;
    expect(g.name, 'Babu');
    expect(g.key, isNot(isEmpty));
  });

  test('the ready answers in Settings: usual until changed, saved, and an '
      'empty list stays empty', () {
    expect(ShopSettings.fromMap({}).ratingChoices, kUsualRatingChoices);
    final own = ShopSettings.initial().copyWith(ratingChoices: ['time/low/x']);
    expect(ShopSettings.fromMap(own.toMap()).ratingChoices, ['time/low/x']);
    final none = own.copyWith(ratingChoices: []);
    expect(ShopSettings.fromMap(none.toMap()).ratingChoices, isEmpty);
  });
}
