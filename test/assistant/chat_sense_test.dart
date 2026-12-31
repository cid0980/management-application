// What a sentence in the chat is for (owner, 31 December 2026). Names are
// made up.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/assistant/talk/buy_phone_talk.dart';
import 'package:fm_shop/domain/assistant/talk/chat_sense.dart';
import 'package:fm_shop/domain/assistant/talk/shop_answers.dart';
import 'package:fm_shop/domain/assistant/talk/word_help.dart';
import 'package:fm_shop/domain/customers/id_proof.dart';
import 'package:fm_shop/domain/settings/option_set.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  test('cancel, stop, undo and thanks', () {
    expect(readOrder('cancel'), ChatOrder.stop);
    expect(readOrder('stop'), ChatOrder.stop);
    expect(readOrder('undo'), ChatOrder.undo);
    expect(readOrder('thanks'), ChatOrder.thanks);
    expect(readOrder('samsung a12'), isNull);
  });

  test('forms by their name', () {
    expect(readForm('new customer'), ChatForm.customer);
    expect(readForm('make a bill'), ChatForm.bill);
    expect(readForm('how many repairs today'), isNull);
  });

  test('sam means samsung', () {
    expect(readTeaching('sam means Samsung'), ('sam', 'Samsung'));
    expect(withShortWords('sam a12', {'sam': 'Samsung'}), 'Samsung a12');
  });

  test('money, profit and who owes', () {
    expect(readQuestion('how much sold today?')?.about, AskAbout.money);
    expect(readQuestion('who owes money?')?.about, AskAbout.owing);
    expect(readQuestion('profit this month?')?.days, AskDays.month);
  });

  test('the kind and number of an ID, however it is typed', () {
    const said = {
      'aadhaar 1234 5678 9012': 'Aadhaar 123456789012',
      'aadjer': 'Aadhaar',
      'pan card': 'PAN',
      'pan abcde1234f': 'PAN ABCDE1234F',
      '1234 5678 9012': 'Aadhaar 123456789012',
      'ABCDE1234F': 'PAN ABCDE1234F',
      'lincence': 'Driving License',
      'voter id': 'Voter ID',
      'what': '',
      'I will bring it tomorrow': '',
    };
    for (final e in said.entries) {
      expect(readIdProof(e.key), e.value, reason: e.key);
    }
    final form = BuyPhoneTalk(settings: ShopSettings.initial());
    expect(
      form.problem('sellerIdProof', 'Aadhaar 1234', const {}),
      'An Aadhaar number is exactly 12 digits',
    );
    expect(form.problem('sellerIdProof', kNoId, const {}), isEmpty);
  });

  test('a brand or model told is not offered again', () {
    final help = WordHelp(
      ShopSettings.initial().copyWith(
        modelsByBrand: {
          'samsung': OptionSet(const ['Galaxy A12', 'Galaxy A15']),
        },
      ),
    );
    List<String> words(
      String text, {
      String asking = '',
      String brand = '',
      String model = '',
    }) => [
      for (final o in help.offers(
        text,
        asking: asking,
        brand: brand,
        model: model,
      ))
        o.word,
    ];
    expect(words('sam', asking: 'brand'), contains('Samsung'));
    expect(words('sam', asking: 'model', brand: 'Samsung'), isEmpty);
    // The model is still offered while it is what is asked.
    expect(
      words('a1', asking: 'model', brand: 'Samsung'),
      containsAll(['Galaxy A12', 'Galaxy A15']),
    );
    const told = 'Galaxy A12';
    expect(
      words('a1', asking: 'colour', brand: 'Samsung', model: told),
      isEmpty,
    );
    expect(words('sam', asking: 'sellerName', brand: 'Samsung'), isEmpty);
    expect(words('samsung galaxy a12 g'), isNot(contains('Galaxy A15')));
    // Asked to change it, the names are wanted again.
    expect(words('change brand to viv', brand: 'Samsung', model: told), [
      'Vivo',
    ]);
  });
}
