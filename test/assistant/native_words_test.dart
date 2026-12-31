// What the listening engine wrote for shop talk in Tamil and Hindi (tried on
// 31 December 2026), read by the rules.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/assistant/talk/buy_phone_talk.dart';
import 'package:fm_shop/domain/assistant/talk/form_talk.dart';
import 'package:fm_shop/domain/assistant/talk/native_words.dart';
import 'package:fm_shop/domain/assistant/talk/shop_answers.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  FormTalk talk() =>
      FormTalk(BuyPhoneTalk(settings: ShopSettings.initial()))..start();
  Map<String, String> read(String said) =>
      (talk()..hear(fromNative(said))).have;

  test('English is left alone', () {
    expect(fromNative('samsung a12 4gb'), 'samsung a12 4gb');
  });

  test('numbers', () {
    const said = {
      'ஆறாயிரத்து ஐநூறு': 'six thousand five hundred',
      'நாலாயிரம்': 'four thousand',
      'இருபத்தி ஒண்ணு': 'twenty one',
      'நூத்தி இருபத்தெட்டு': 'one hundred twenty eight',
      'एक सौ अट्ठाईस': 'one hundred twenty eight',
      'छः हज़ार पाँच सौ': 'six thousand five hundred',
      'साढ़े सात हज़ार': 'seven thousand five hundred',
    };
    for (final e in said.entries) {
      expect(fromNative(e.key), e.value, reason: e.key);
    }
  });

  test('a phone coming in, in Hindi', () {
    final have = read(
      'सैमसन गैलेक्सी ए बारह आठ जीबी रैम एक सौ अट्ठाईस जीबी स्टोरेज काला रंग',
    );
    expect(have, containsPair('brand', 'Samsung'));
    expect(have, containsPair('model', 'Galaxy A12'));
    expect(have, containsPair('ram', '8GB'));
    expect(have, containsPair('rom', '128GB'));
    expect(have, containsPair('colour', 'Black'));
  });

  test('a phone coming in, in Tamil', () {
    final have = read(
      'சாம்சங் கேலக்ஸி ஏ பன்னிரெண்டு எட்டு ஜிபி ரேம் நூத்தி இருபத்தெட்டு ஜிபி '
      'ஸ்டோரேஜ் கருப்பு கலர்',
    );
    expect(have, containsPair('brand', 'Samsung'));
    expect(have, containsPair('model', 'Galaxy A12'));
    expect(have, containsPair('ram', '8GB'));
    expect(have, containsPair('rom', '128GB'));
    expect(have, containsPair('colour', 'Black'));
  });

  test('sizes, a fault and money', () {
    final ta = read('விவோ ஒய் இருபத்தி ஒண்ணு நாலு ஜிபி அறுபத்தி நாலு ஜிபி');
    expect(ta, containsPair('model', 'Y21'));
    expect(ta, containsPair('ram', '4GB'));
    expect(ta, containsPair('rom', '64GB'));
    final hi = read('वीवो वाय इक्कीस चार जीबी चौसठ जीबी कैमरा काम नहीं कर रहा');
    expect(hi, containsPair('model', 'Y21'));
    expect(hi, containsPair('rom', '64GB'));
    expect(hi, containsPair('check.rear_camera', 'false'));
    for (final said in [
      'விலை ஆறாயிரத்து ஐநூறு நாலாயிரம் கொடுத்தேன் ஜிபே',
      'कीमत छह हज़ार पाँच सौ चार हज़ार दिया जीपे से',
    ]) {
      final have = read(said);
      expect(have, containsPair('purchasePrice', '6500'), reason: said);
      expect(have, containsPair('paidNow', '4000'), reason: said);
      expect(have, containsPair('payMethod', 'UPI'), reason: said);
    }
  });

  test('a name stays as it was said', () {
    final have = read(
      'बेचने वाले का नाम कुमार नंबर नौ आठ सात छः पाँच चार तीन दो एक शून्य',
    );
    expect(have, containsPair('sellerName', 'कुमार'));
    expect(have, containsPair('sellerPhone', '9876543210'));
  });

  test('changing something', () {
    for (final said in ['கலர் நீலம் மாத்து', 'कलर नीला करो']) {
      final t = talk()..hear('vivo y21 black');
      t.hear(fromNative(said));
      expect(t.have['colour'], 'Blue', reason: said);
    }
  });

  test('said in English words, as an engine writes them', () {
    final have = read(
      'Samsung Galaxy A twelve eight GB RAM one twenty eight GB storage black '
      'color',
    );
    expect(have, containsPair('model', 'Galaxy A12'));
    expect(have, containsPair('ram', '8GB'));
    expect(have, containsPair('rom', '128GB'));
    expect(
      read('Reed me note twelve bought for seven thousand five hundred.'),
      allOf(
        containsPair('model', 'Redmi Note 12'),
        containsPair('purchasePrice', '7500'),
      ),
    );
    expect(readSearch('Find iPhone thirteen.'), 'iphone 13');
    expect(readSearch('do we have samsung a fifteen'), 'samsung a15');
  });

  test('questions and searches', () {
    expect(
      readQuestion(fromNative('இன்னைக்கு எத்தனை மொபைல் வந்துச்சு'))?.about,
      AskAbout.phonesIn,
    );
    expect(
      readQuestion(fromNative('आज कितने मोबाइल आए'))?.about,
      AskAbout.phonesIn,
    );
    expect(
      readQuestion(fromNative('இன்னைக்கு எத்தனை சர்வீஸ்'))?.about,
      AskAbout.repairs,
    );
    expect(
      readQuestion(fromNative('आज कितने रिपेयर'))?.about,
      AskAbout.repairs,
    );
    expect(readSearch(fromNative('சாம்சங் ஏ பதினஞ்சு இருக்கா')), 'samsung a15');
    expect(readSearch(fromNative('सैमसंग ए पंद्रह है क्या')), 'samsung a15');
  });
}
