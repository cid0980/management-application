// Questions, searches and the words offered while typing (owner, 30 and 31
// December 2026). Names are made up.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/assistant/talk/shop_answers.dart';
import 'package:fm_shop/domain/assistant/talk/word_help.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/option_set.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  test('questions about the day', () {
    const asks = {
      'how many mobiles came in today?': (AskAbout.phonesIn, AskDays.today),
      'today mobiles': (AskAbout.phonesIn, AskDays.today),
      'how many phones sold yesterday': (
        AskAbout.phonesSold,
        AskDays.yesterday,
      ),
      'how many repairs today?': (AskAbout.repairs, AskDays.today),
      'show services today': (AskAbout.repairs, AskDays.today),
      'இன்று எத்தனை மொபைல் வந்தது': (AskAbout.phonesIn, AskDays.today),
      'aaj kitne repair': (AskAbout.repairs, AskDays.today),
    };
    for (final e in asks.entries) {
      final q = readQuestion(e.key);
      expect((q?.about, q?.days), e.value, reason: e.key);
    }
    for (final no in [
      'samsung phone came in today for 5000',
      'samsung a12 4gb 64gb',
      'black',
    ]) {
      expect(readQuestion(no), isNull, reason: no);
    }
    // In the middle of a form only "how many" is a question.
    expect(readQuestion('total paid 4000 for phone', strict: true), isNull);
    expect(readQuestion('how many repairs today', strict: true), isNotNull);
  });

  test('every way of asking to find something', () {
    const finds = {
      'search samsung a15': 'samsung a15',
      'samsung a15 available?': 'samsung a15',
      'find me a samsung a15': 'samsung a15',
      'do we have samsung a15 in stock?': 'samsung a15',
      'is there any samsung a15 mobile': 'samsung a15',
      'where is the iphone 13': 'iphone 13',
      'look for modal y21': 'y21',
      'samsung a15 irukka': 'samsung a15',
      'samsung a15 இருக்கா': 'samsung a15',
      'serch vivo y21': 'vivo y21',
      'find': '',
    };
    for (final e in finds.entries) {
      expect(readSearch(e.key), e.value, reason: e.key);
    }
    expect(readSearch('samsung a12 is coming in'), isNull);
    // A form being filled is left only by a plain "find …".
    expect(readSearch('warranty available', strict: true), isNull);
    expect(readSearch('find y21', strict: true), 'y21');
  });

  test('a phone coming in is a purchase', () {
    expect(readBuy('samsung galaxy a12 is coming in 8gb'), isTrue);
    expect(readBuy('buy a phone'), isTrue);
    expect(readBuy('samsung a12'), isFalse);
  });

  test("the day's phones and repairs, from the records", () {
    final day = DateTime(2026, 12, 31, 15);
    SecondHandDevice phone(String id, DateTime inAt, {DateTime? sold}) =>
        SecondHandDevice(
          id: id,
          brand: 'Vivo',
          model: 'Y21',
          purchasedAt: inAt,
          soldAt: sold,
          status: sold == null ? kAvailable : kSold,
        );
    final stock = [
      phone('morning', DateTime(2026, 12, 31, 9)),
      phone('noon', DateTime(2026, 12, 31, 12)),
      phone('old', DateTime(2026, 12, 2), sold: DateTime(2026, 12, 31, 10)),
    ];
    expect(phonesInOn(stock, DateRange.day(day)).map((d) => d.id), [
      'noon',
      'morning',
    ]);
    expect(phonesSoldOn(stock, DateRange.day(day)).map((d) => d.id), ['old']);

    final repairs = RepairDay([
      ServiceOrder(id: 'new', status: 'Received', receivedAt: day),
      ServiceOrder(
        id: 'ready',
        status: 'Ready',
        receivedAt: DateTime(2026, 12, 29),
      ),
      ServiceOrder(
        id: 'gone',
        status: 'Completed',
        receivedAt: DateTime(2026, 12, 28),
        completedAt: day,
      ),
    ], DateRange.day(day));
    expect(repairs.cameIn.map((o) => o.id), ['new']);
    expect(repairs.handedOver.map((o) => o.id), ['gone']);
    expect(repairs.ready.map((o) => o.id), ['ready']);
  });

  group('words offered while typing', () {
    final help = WordHelp(
      ShopSettings.initial().copyWith(
        modelsByBrand: {
          'samsung': OptionSet(const [
            'Galaxy A12',
            'Galaxy A15',
            'Galaxy M14',
          ]),
          'vivo': OptionSet(const ['Y21']),
        },
      ),
      phones: const ['Samsung A16', 'Redmi 8'],
    );
    List<String> words(String text) => [
      for (final o in help.offers(text)) o.word,
    ];

    test('"sam" is Samsung, and so is "samsug"', () {
      expect(words('sam').first, 'Samsung');
      expect(help.offers('sam').first.text, 'Samsung ');
      expect(words('samsug').first, 'Samsung');
      expect(help.offers('find samsug').first.text, 'find Samsung ');
      expect(words('rlm').first, 'Realme');
    });

    test('after a brand, its models', () {
      expect(
        words('samsung a1'),
        containsAll(['Galaxy A12', 'Galaxy A15', 'A16']),
      );
      expect(
        help.offers('samsung galaxy a1').first.text,
        'samsung Galaxy A12 ',
      );
    });

    test('a model alone brings its brand', () {
      expect(words('y2'), contains('Vivo Y21'));
    });

    test('a misspelt asking word, and nothing for a right one', () {
      expect(words('serch'), contains('search'));
      expect(words('Samsung'), isEmpty);
      expect(words(''), isEmpty);
      expect(words('samsung '), isEmpty);
    });
  });
}
