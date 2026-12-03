// When a new option looks like one the shop already has.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/settings/similar_options.dart';

const _issues = [
  'Battery draining',
  'Not charging',
  'Charging port loose',
  'Speaker not working',
  'Earpiece not working',
  'Display broken',
  'Front camera fault',
  'Water damaged',
];

void main() {
  group('words the shop says (complaints, accessories, expense types)', () {
    List<String> close(String typed) =>
        similarOptions(typed, _issues, sharedWords: true);

    test('"Battery dropping" is close to "Battery draining" (the owner\'s '
        'example)', () {
      expect(close('Battery dropping'), ['Battery draining']);
      expect(close('battery drain'), ['Battery draining']);
    });

    test('a shared part is close, whatever else is said', () {
      expect(close('Slow charging'), contains('Not charging'));
      expect(close('Charging problem'), contains('Not charging'));
      expect(close('Camera not working'), contains('Front camera fault'));
    });

    test('sharing only "not working" is not close: different parts', () {
      expect(close('Microphone not working'), isEmpty);
      expect(close('Fingerprint not working'), isEmpty);
    });

    test('exactly the same is never listed as "similar" to itself: it is '
        'the same one', () {
      expect(close('not charging'), isNot(contains('Not charging')));
      expect(close('  NOT   CHARGING '), isNot(contains('Not charging')));
    });

    test('one inside the other is close', () {
      expect(close('Display'), ['Display broken']);
    });

    test('something different is not close', () {
      expect(close('Data recovery'), isEmpty);
      expect(close('SIM tray stuck'), isEmpty);
    });

    test('at most three, the closest first', () {
      final r = similarOptions('Charging', [
        'Charging port loose',
        'Not charging',
        'Slow charging',
        'Wireless charging',
      ], sharedWords: true);
      expect(r.length, 3);
    });
  });

  group('names of things (brands, colours, models): a typo, not a word', () {
    List<String> close(String typed, List<String> list) =>
        similarOptions(typed, list);

    test('a typo is close', () {
      expect(close('Samsng', ['Samsung', 'Apple']), ['Samsung']);
      expect(close('Realmi', ['Realme', 'Redmi']), contains('Realme'));
    });

    test('sharing a word is NOT close: iPhone 11 and iPhone 12 are two', () {
      expect(close('iPhone 12', ['iPhone 11', 'iPhone 13']), isEmpty);
      expect(close('Galaxy A54', ['Galaxy A34']), isEmpty);
    });

    test('short values are never typo-close (6GB, 8GB)', () {
      expect(close('8GB', ['6GB', '4GB']), isEmpty);
    });
  });

  test('which lists share words', () {
    expect(optionKindSharesWords(OptionKind.complaintTypes), isTrue);
    expect(optionKindSharesWords(OptionKind.accessories), isTrue);
    expect(optionKindSharesWords(OptionKind.expenseKinds), isTrue);
    expect(optionKindSharesWords(OptionKind.categories), isTrue);
    expect(optionKindSharesWords(OptionKind.brands), isFalse);
    expect(optionKindSharesWords(OptionKind.colours), isFalse);
    expect(optionKindSharesWords(OptionKind.ram), isFalse);
  });
}
