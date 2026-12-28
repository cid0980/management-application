// A PHONE CAME IN THAT SOMEBODY ASKED FOR
//
// The owner's rules of 24 December 2026, held down. The same cases are in
// functions/test/matches.test.js, so the assistant's card and the push sent
// to a closed phone agree.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/assistant/shop_messages.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/enquiries/stock_match.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/reminders/team_news.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/l10n/app_localizations_en.dart';
import 'package:fm_shop/l10n/app_localizations_hi.dart';
import 'package:fm_shop/l10n/app_localizations_ta.dart';
import 'package:fm_shop/ui/shell/reminder_scheduler.dart' show teamNewsText;
import 'package:fm_shop/ui/widgets/assistant/assistant_words.dart';

final _now = DateTime(2026, 12, 24, 18);
final _asked = DateTime(2026, 12, 20, 10);
final _came = DateTime(2026, 12, 24, 9);

Enquiry _enquiry({
  String id = 'e1',
  String about = 'Second-hand handset',
  String brand = 'Samsung',
  String model = 'M30',
  List<String> moreModels = const [],
  num budget = 0,
  num maxBudget = 0,
  String status = 'Open',
  DateTime? askedAt,
}) => Enquiry(
  id: id,
  customerName: 'Ravi',
  customerPhone: '9876543210',
  about: about,
  brand: brand,
  model: model,
  moreModels: moreModels,
  budget: budget,
  maxBudget: maxBudget,
  status: status,
  askedAt: askedAt ?? _asked,
);

SecondHandDevice _phone({
  String id = 'p1',
  String brand = 'Samsung',
  String model = 'M31',
  num askingPrice = 10500,
  String status = kAvailable,
  DateTime? createdAt,
  num? soldPrice,
  DateTime? soldAt,
}) => SecondHandDevice(
  id: id,
  brand: brand,
  model: model,
  askingPrice: askingPrice,
  status: status,
  createdAt: createdAt ?? _came,
  soldPrice: soldPrice,
  soldAt: soldAt,
);

List<StockMatch> _match(
  List<Enquiry> enquiries,
  List<SecondHandDevice> stock,
) => stockMatches(enquiries: enquiries, stock: stock, now: _now);

void main() {
  group('the series', () {
    test('is the letters in front of the number', () {
      expect(phoneKey('Samsung', 'Galaxy M30s').series, 'm');
      expect(phoneKey('Samsung', 'Samsung Galaxy M30').model, 'm30');
      expect(phoneKey('Redmi', 'Note 12').series, 'redmi note');
      expect(phoneKey('Xiaomi', 'Redmi Note 12 Pro').series, 'redmi note');
      expect(phoneKey('Redmi', 'Note 12').brand, 'xiaomi');
      expect(phoneKey('Apple', '13').series, 'iphone');
      expect(phoneKey('Apple', 'iPhone 14').series, 'iphone');
    });
  });

  group('the price', () {
    test('same series inside 2,000 of the budget: call now', () {
      final x = _match([_enquiry(budget: 10000)], [_phone()]).single;
      expect(x.strength, MatchStrength.callNow);
      expect(x.basis, MatchBasis.budget);
      expect(x.asked, 'Samsung M30');
      expect(x.key, 'match:e1:p1');
    });

    test('same series outside the window: maybe', () {
      final x = _match(
        [_enquiry(budget: 10000)],
        [_phone(askingPrice: 15000)],
      ).single;
      expect(x.strength, MatchStrength.maybe);
    });

    test('the most they will pay widens the top of the window', () {
      final x = _match(
        [_enquiry(budget: 10000, maxBudget: 12000)],
        [_phone(askingPrice: 13500)],
      ).single;
      expect(x.callNow, isTrue);
    });

    test('the same model is call now whatever the price', () {
      final x = _match(
        [_enquiry(budget: 10000)],
        [_phone(model: 'Galaxy M30', askingPrice: 30000)],
      ).single;
      expect(x.callNow, isTrue);
      expect(x.sameModel, isTrue);
    });

    test('no budget: the last price the shop sold that model at', () {
      final x = _match(
        [_enquiry()],
        [
          _phone(),
          _phone(
            id: 's1',
            model: 'M30',
            status: kSold,
            soldPrice: 8000,
            soldAt: DateTime(2026, 11, 1),
            createdAt: DateTime(2026, 10, 1),
          ),
          _phone(
            id: 's2',
            model: 'M30',
            status: kSold,
            soldPrice: 11000,
            soldAt: DateTime(2026, 12, 1),
            createdAt: DateTime(2026, 11, 20),
          ),
        ],
      ).single;
      expect(x.basis, MatchBasis.lastSold);
      expect(x.basisPrice, 11000);
      expect(x.callNow, isTrue);
    });

    test('no budget and never sold: only a maybe', () {
      final x = _match([_enquiry()], [_phone()]).single;
      expect(x.basis, MatchBasis.none);
      expect(x.callNow, isFalse);
    });

    test('a phone that cannot be sold yet is no match until it can '
        '(flow review #25)', () {
      expect(_match([_enquiry(budget: 10000)], [_phone(askingPrice: 0)]),
          isEmpty);
      expect(
        _match([
          _enquiry(budget: 10000),
        ], [_phone(model: 'M30', askingPrice: 0)]),
        isEmpty,
      );
      expect(
        _match([
          _enquiry(budget: 10000),
        ], [_phone(model: 'M30', status: kRepairing)]),
        isEmpty,
      );
    });
  });

  group('what is not a match', () {
    test('brand alone: an S24 for an M30 enquiry, or another brand', () {
      expect(_match([_enquiry(budget: 10000)], [_phone(model: 'S24')]), isEmpty);
      expect(
        _match([_enquiry()], [_phone(brand: 'Vivo', model: 'M30')]),
        isEmpty,
      );
    });

    test('closed, repair and earlier enquiries are left alone', () {
      expect(_match([_enquiry(status: 'Won')], [_phone()]), isEmpty);
      expect(_match([_enquiry(status: 'Lost')], [_phone()]), isEmpty);
      expect(_match([_enquiry(about: 'Repair')], [_phone()]), isEmpty);
      // The phone was already in the shop when they asked.
      expect(
        _match([_enquiry(askedAt: DateTime(2026, 12, 24, 12))], [_phone()]),
        isEmpty,
      );
    });

    test('a sold phone, or one that came in weeks ago', () {
      expect(_match([_enquiry()], [_phone(status: kSold)]), isEmpty);
      expect(
        _match(
          [_enquiry(askedAt: DateTime(2026, 11, 1))],
          [_phone(createdAt: DateTime(2026, 11, 20))],
        ),
        isEmpty,
      );
    });
  });

  test('another phone they asked about counts too', () {
    final x = _match(
      [_enquiry(budget: 10000, moreModels: ['Vivo Y21'])],
      [_phone(brand: 'Vivo', model: 'Y22', askingPrice: 9000)],
    ).single;
    expect(x.asked, 'Vivo Y21');
    expect(x.callNow, isTrue);
  });

  group('the assistant', () {
    test('shows a call card to staff too, opening the enquiry', () {
      final m = shopMessages(
        now: _now,
        isAdmin: false,
        enquiries: [_enquiry(budget: 10000)],
        stock: [_phone()],
      ).singleWhere((x) => x.need == Need.stockMatch);
      expect(m.act, NextAct.call);
      expect(m.who!.phone, '9876543210');
      expect(m.what!.kind, MentionKind.enquiry);
      expect(m.route, '/enquiries/e1?phone=p1');
      expect(m.key, 'match:e1:p1');
      expect(
        plainSentence(sentenceOf(AppLocalizationsEn(), m)),
        'A Samsung M31 just came in. It is close to the Samsung M30 Ravi '
        'asked for, and in their price. Give them a call.',
      );
      expect(
        metaLine(
          AppLocalizationsEn(),
          m,
          now: _now,
          shortDate: (d) => '${d.day}/${d.month}',
        ),
        'Price ₹10,500 · They said ₹10,000',
      );
    });

    test('a maybe says so, and many are said together', () {
      final maybe = shopMessages(
        now: _now,
        isAdmin: true,
        enquiries: [_enquiry()],
        stock: [_phone()],
      ).singleWhere((x) => x.need == Need.stockMaybe);
      expect(
        plainSentence(sentenceOf(AppLocalizationsEn(), maybe)),
        'A Samsung M31 just came in. Ravi asked for a Samsung M30, so it may '
        'suit them.',
      );
      final many = shopMessages(
        now: _now,
        isAdmin: true,
        enquiries: [for (var i = 0; i < 4; i++) _enquiry(id: 'e$i')],
        stock: [_phone()],
      );
      expect(many.singleWhere((x) => x.need == Need.stockMatches).count, 4);
    });

    test('every match sentence in all three languages keeps its names', () {
      final x = _match([_enquiry(budget: 10000)], [_phone()]).single;
      for (final need in [Need.stockMatch, Need.stockMaybe]) {
        final m = ShopMessage(
          key: 'k',
          need: need,
          rank: 0,
          act: NextAct.call,
          who: const Mention(kind: MentionKind.customer, label: 'Ravi'),
          what: const Mention(kind: MentionKind.enquiry, label: 'Samsung M30'),
          match: x,
        );
        for (final l10n in <AppLocalizations>[
          AppLocalizationsEn(),
          AppLocalizationsTa(),
          AppLocalizationsHi(),
        ]) {
          final parts = sentenceOf(l10n, m);
          final taps = [
            for (final p in parts)
              if (p is Tap) p.mention.label,
          ];
          expect(taps, containsAll(['Ravi', 'Samsung M30']));
          expect(plainSentence(parts), contains('Samsung M31'));
        }
      }
    });
  });

  group('the phone itself says it', () {
    test('once, with the push key, to everybody', () {
      final news = newsForMatches(
        enquiries: [_enquiry(budget: 10000)],
        devices: [_phone()],
        seen: const {},
        since: DateTime(2026, 12, 23),
        now: _now,
      );
      expect(news.single.kind, TeamNewsKind.enquiryMatch);
      expect(news.single.key, 'match:e1:p1');
      expect(news.single.route, '/enquiries/e1?phone=p1');
      final (title, body) = teamNewsText(AppLocalizationsEn(), news.single);
      expect(title, 'A phone came in for Ravi');
      expect(
        body,
        'Samsung M31 · they asked about a Samsung M30. Give them a call.',
      );
      expect(
        newsForMatches(
          enquiries: [_enquiry(budget: 10000)],
          devices: [_phone()],
          seen: {'match:e1:p1'},
          since: DateTime(2026, 12, 23),
          now: _now,
        ),
        isEmpty,
      );
    });
  });
}
