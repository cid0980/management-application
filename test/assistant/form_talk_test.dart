// The assistant that fills forms (owner, 30 Dec 2026): what it reads out of
// plain sentences, and a whole purchase by talking. Names are made up.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/assistant/talk/buy_phone_talk.dart';
import 'package:fm_shop/domain/assistant/talk/form_talk.dart';
import 'package:fm_shop/domain/assistant/talk/heard.dart';
import 'package:fm_shop/domain/assistant/talk/phone_reader.dart';
import 'package:fm_shop/domain/assistant/talk/said.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/settings/option_set.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  group('words and numbers', () {
    const said = {
      'Six thousand five hundred': '6500',
      '6.5k': '6500',
      '6.5 k': '6500',
      '₹6,500': '6500',
      '1,25,000': '125000',
      '6 thousand 500': '6500',
      'twenty five thousand': '25000',
      '5 ஆயிரம்': '5000',
      '6 हजार': '6000',
      '௫௦௦௦': '5000',
      'nine eight seven double six five four three two one': '9876654321',
      'one plus': 'oneplus',
      'சாம்சங்': 'samsung',
    };
    for (final e in said.entries) {
      test('"${e.key}" is ${e.value}', () {
        expect(plainWords(e.key).join(' '), e.value);
      });
    }
  });

  // Word for word what the listening engine wrote down when it was tried.
  group('as the engine hears it', () {
    final reader = PhoneReader(ShopSettings.initial());
    const heard = {
      'Galaxy A12 8GB RAM 128GB storage Black color': [
        'brand=Samsung', 'model=Galaxy A12', 'ram=8GB', 'rom=128GB', //
        'colour=Black',
      ],
      'Why 21, 4GB, 64GB. Camera not working.': [
        'brand=Vivo', 'model=Y21', 'ram=4GB', 'rom=64GB', //
        'check.rear_camera=false', 'cameIn=works',
      ],
      'Price 6,500 Paid 4000 by G-Pace': [
        'purchasePrice=6500', 'paidNow=4000', 'payMethod=UPI', //
      ],
      'I found 13 blue color, battery 87%.': [
        'brand=Apple', 'model=iPhone 13', 'colour=Blue', 'batteryHealth=87', //
      ],
      'Cellar name is Kumar, #9876543210.': [
        'sellerName=Kumar', 'sellerPhone=9876543210', //
      ],
      'Selling price 9000.': ['askingPrice=9000'],
    };
    for (final e in heard.entries) {
      test(e.key, () {
        expect([
          for (final h in reader.read(e.key)) '$h',
        ], unorderedEquals(e.value));
      });
    }
  });

  group('a sentence', () {
    final reader = PhoneReader(ShopSettings.initial());
    const says = {
      'samsung galaxy a12 is coming in 8gb 12rom and warranty': [
        'brand=Samsung', 'model=Galaxy A12', 'ram=8GB', //
        'rom=128GB (size? "12")', 'warrantySaid=yes',
      ],
      'samsug a54 black 8/128': [
        'brand=Samsung (spelling? "samsug")', 'model=Galaxy A54', //
        'colour=Black', 'ram=8GB', 'rom=128GB',
      ],
      'iphone 13 128gb blue battery 87 price 32k paid 20k upi': [
        'brand=Apple', 'model=iPhone 13', 'rom=128GB', 'colour=Blue', //
        'batteryHealth=87', 'purchasePrice=32000', 'paidNow=20000',
        'payMethod=UPI',
      ],
      'redmi note 12 6gb 128gb bought for 6500 paid 4000 cash': [
        'brand=Xiaomi', 'model=Redmi Note 12', 'ram=6GB', 'rom=128GB', //
        'purchasePrice=6500', 'paidNow=4000', 'payMethod=Cash',
      ],
      'redmi note 10 back broken': [
        'brand=Redmi', 'model=Note 10', 'check.physical_damage=true', //
      ],
      '6500 price 4000 paid': ['purchasePrice=6500', 'paidNow=4000'],
      '6500 paid 4000 now selling 9000': [
        'purchasePrice=6500', 'paidNow=4000', 'askingPrice=9000', //
      ],
      'price 6500 balance 1500': ['purchasePrice=6500', 'paidNow=5000'],
      'bought from suresh for 7000 fully paid': [
        'sellerName=Suresh', 'purchasePrice=7000', 'paidNow=full', //
      ],
      '2000 cash 1500 upi': [
        'payMethod=Split', 'splitCash=2000', 'splitUpi=1500', //
      ],
      'seller priya number 9123456780 galxy a34': [
        'sellerName=Priya', 'sellerPhone=9123456780', //
        'brand=Samsung (spelling? "galxy")', 'model=Galaxy A34',
      ],
      'name is ramesh kumar 98765 43210': [
        'sellerName=Ramesh Kumar', 'sellerPhone=9876543210', //
      ],
      'realme 11 pro 8+256 white spots': [
        'brand=Realme', 'model=11 Pro', 'ram=8GB', 'rom=256GB', //
        'check.white_spots=true',
      ],
      'one plus nord ce 3 lite 8gb 128gb': [
        'brand=OnePlus', 'model=Nord CE 3 Lite', 'ram=8GB', 'rom=128GB', //
      ],
      'iphone 11 warranty 3 months mic and speaker not working': [
        'brand=Apple', 'model=iPhone 11', 'warranty=3', //
        'check.microphone=false', 'check.loudspeaker=false', 'cameIn=works',
      ],
      'moto g54 no warranty with box and charger': [
        'brand=Motorola', 'model=G54', 'warranty=no', //
        'accessories=Charger, Box',
      ],
      'a54 good condition': [
        'brand=Samsung', 'model=Galaxy A54', 'cameIn=works', //
      ],
      'oppo dead phone': ['brand=Oppo', 'cameIn=dead'],
      'சாம்சங் a14 4gb 64gb கருப்பு விலை 5 ஆயிரம்': [
        'brand=Samsung', 'model=Galaxy A14', 'ram=4GB', 'rom=64GB', //
        'colour=Black', 'purchasePrice=5000',
      ],
      'six thousand five hundred': ['purchasePrice=6500 (amount? "6500")'],
      'display cost 800 and raw material cost 450': [
        'cost.Display=800', 'cost.Raw Material=450', //
      ],
      'spent 300 on battery': ['cost.Battery=300'],
      'supplier city mobiles price 5000': [
        'supplier=City Mobiles', 'purchasePrice=5000', //
      ],
      'mic not working send to repair': [
        'check.microphone=false', 'sendToBench=yes', 'cameIn=works', //
      ],
      'good phone come back later': <String>[],
    };
    for (final e in says.entries) {
      test(e.key, () {
        expect([
          for (final h in reader.read(e.key)) '$h',
        ], unorderedEquals(e.value));
      });
    }

    test('an A12 is never taken for the A14 the shop has', () {
      final model = reader
          .read('samsung a12')
          .firstWhere((h) => h.field == 'model');
      expect(model.value, 'Galaxy A12');
      expect(model.doubt, isNull);
    });
  });

  group('talking', () {
    /// Every photo asked for, left for the form.
    TalkTurn noPhotos(FormTalk t, TalkTurn turn) {
      while (const {
        kPhonePhotos,
        kSellerPhoto,
        kIdPhotos,
      }.contains(turn.field)) {
        // The front is a must; the others may wait.
        turn = turn.field == kPhonePhotos
            ? t.photos(kPhonePhotos, ['f.jpg'])
            : t.hear('skip');
      }
      return turn;
    }

    FormTalk talk() => FormTalk(
      BuyPhoneTalk(
        settings: ShopSettings.initial(),
        customers: const [
          Customer(id: 'c1', name: 'Ramesh K', phone: '9876543210'),
        ],
        now: () => DateTime(2026, 12, 30),
      ),
    )..start();

    test('a misspelt brand is asked, and goes in only after yes', () {
      final t = talk();
      final turn = t.hear('samsug');
      expect(turn.say, Say.didYouMean);
      expect(turn.doubt!.value, 'Samsung');
      expect(turn.doubt!.doubt, Doubt.spelling);
      expect(t.have, isEmpty);
      final next = t.hear('yes');
      expect(t.have['brand'], 'Samsung');
      expect(next.field, 'model');
    });

    test('"no, oppo" puts Oppo in instead', () {
      final t = talk()
        ..hear('samsug')
        ..hear('no, oppo');
      expect(t.have['brand'], 'Oppo');
    });

    test('a whole purchase, with things changed on the way', () {
      final t = talk();
      expect(
        t.hear('samsug galaxy a12 in 8gb 12rom and warranty').say,
        Say.didYouMean,
      );
      expect(t.hear('yes').doubt!.value, '128GB');
      expect(t.hear('yes').field, 'cameIn');
      expect(t.hear('camera not working').field, 'colour');
      expect(t.hear('black').field, 'imei');
      expect(t.hear('356938035643809').field, 'warranty');
      expect(noPhotos(t, t.hear('6 months')).field, 'purchasePrice');
      expect(t.hear('6500').field, 'paidNow');
      // More than the price: asked again, nothing put in.
      final over = t.hear('7000');
      expect((over.say, over.problem), (Say.problem, kPaidOver));
      expect(t.have['paidNow'], isNull);
      expect(t.hear('4000 gpay').field, 'askingPrice');
      expect(t.hear('9000').field, 'sellerPhone');
      final who = t.hear('98765 43210');
      expect((who.say, who.person!.name), (Say.sameCustomer, 'Ramesh K'));
      expect(t.hear('yes').field, 'sellerIdProof');
      // A fault was said: does it go to Repairs?
      expect(noPhotos(t, t.hear('no id')).field, kSendToRepair);
      expect(t.hear('no').field, kSignature);
      expect(t.put({kSignature: 'data:x', kAgreed: 'yes'}).say, Say.ready);

      expect(t.hear('I want to change imie').field, 'imei');
      expect(t.hear('490154203237518').say, Say.ready);
      t.hear('change colour to blue');
      expect(t.hear('change modal').field, 'model');
      t.hear('a14');
      expect(t.hear('change customer name').field, 'sellerName');
      final named = t.hear('Priya');
      expect(named.changed, {'sellerName': 'Ramesh K'});
      // Another person: their own ID and their own signature.
      expect(named.field, 'sellerIdProof');
      expect(noPhotos(t, t.hear('no id')).field, kSignature);
      t.put({kSignature: 'data:y', kAgreed: 'yes'});

      final draft = t.draft;
      expect(draft, containsPair('brand', 'Samsung'));
      expect(draft, containsPair('model', 'Galaxy A14'));
      expect(draft, containsPair('ram', '8GB'));
      expect(draft, containsPair('rom', '128GB'));
      expect(draft, containsPair('colour', 'Blue'));
      expect(draft, containsPair('imei', '490154203237518'));
      expect(draft, containsPair('purchasePrice', '6500'));
      expect(draft, containsPair('paidNow', '4000'));
      expect(draft, containsPair('payMethod', 'UPI'));
      expect(draft, containsPair('askingPrice', '9000'));
      expect(draft, containsPair('warrantyExpiry', '2027-06-30'));
      expect(draft, containsPair('conditionAnswers', {'rear_camera': false}));
      expect(draft, containsPair('sellerName', 'Priya'));
      // Another name is not the customer that was confirmed.
      expect(draft, containsPair('sellerCustomerId', ''));
      expect(draft, containsPair('sellerHadNoId', true));
      // Nothing is left for the form itself to ask.
      expect(PurchaseDraft(FormDraft(key: 'x', values: draft)).left, isEmpty);
    });

    test('"works fine" is an answer', () {
      final t = talk()..hear('vivo y21 4gb 64gb works fine black');
      expect(t.have['cameIn'], 'works');
      expect(t.have['colour'], 'Black');
    });

    test('the photos are asked for in their turn, and reach the form', () {
      final t = talk()..hear('vivo y21 4gb 64gb green good condition');
      expect(t.hear('356938035643809').field, kPhonePhotos);
      // Words are no photo.
      expect(t.hear('hello').field, kPhonePhotos);
      expect(
        t.photos(kPhonePhotos, ['f.jpg', '', 'l.jpg', '', '', '']).field,
        'purchasePrice',
      );
      t
        ..hear('5000')
        ..hear('0')
        ..hear('skip')
        ..hear('9123456780')
        ..hear('Kumar');
      expect(t.hear(kIdByPhoto).field, kIdPhotos);
      // Chosen in place of the number: both sides are wanted.
      expect(t.photos(kIdPhotos, ['a.jpg', '']).problem, kNeedBoth);
      expect(t.hear('skip').field, kIdPhotos);
      expect(t.photos(kIdPhotos, ['a.jpg', 'b.jpg']).field, kSellerPhoto);
      expect(t.photos(kSellerPhoto, ['s.jpg']).field, kSignature);
      final draft = t.draft;
      expect(draft['photos'], ['f.jpg', '', 'l.jpg', '', '', '']);
      expect(draft['sellerPhoto'], 's.jpg');
      expect(draft['idCardPhotos'], ['a.jpg', 'b.jpg']);
    });

    test('56GB of RAM: no phone has it, so it is asked again', () {
      for (final said in ['56 gb ram', '7gb ram', '50 gb']) {
        final t = talk()..hear('vivo y21');
        final turn = t.hear(said);
        expect((turn.say, turn.problem), (Say.problem, kNoSuchSize));
        expect(turn.choices, contains('8GB'));
        expect(t.have['ram'], isNull);
        expect(t.hear('4').field, 'rom');
        expect(t.have['ram'], '4GB');
      }
    });

    test('44GB of storage: refused, and the real sizes offered', () {
      for (final said in ['44', 'rom 44', '44gb storage']) {
        final t = talk()..hear('vivo y21 4gb ram');
        final turn = t.hear(said);
        expect((turn.field, turn.problem), ('rom', kNoSuchSize));
        expect(turn.choices, containsAll(['16GB', '32GB', '64GB']));
        expect(t.hear('32').field, 'cameIn');
        expect(t.have['rom'], '32GB');
      }
    });

    test('56 as the storage is asked as 256GB', () {
      final t = talk()..hear('vivo y21 4gb ram');
      expect(t.hear('56').doubt!.value, '256GB');
    });

    test('"64GB ram" is asked as the storage', () {
      final t = talk();
      final turn = t.hear('vivo y21 64gb ram');
      expect(
        (turn.doubt!.field, turn.doubt!.value, turn.doubt!.doubt),
        ('rom', '64GB', Doubt.otherBox),
      );
      expect(t.hear('yes').field, 'ram');
    });

    test('selling below cost, and a price far from the usual, are asked', () {
      const old = SecondHandDevice(
        id: 'a',
        brand: 'Samsung',
        model: 'Galaxy A14',
        purchasePrice: 6000,
      );
      final t = FormTalk(
        BuyPhoneTalk(settings: ShopSettings.initial(), stock: const [old]),
      )..start();
      final dear = t.hear('samsung a14 price 65000');
      expect(dear.doubt!.doubt, Doubt.unusual);
      t.hear('6500');
      expect(t.have['purchasePrice'], '6500');
      expect(t.hear('change selling price to 5000').doubt!.doubt, Doubt.loss);
      t.hear('yes');
      expect(t.have['askingPrice'], '5000');
    });

    group("the shop's own records", () {
      SecondHandDevice phone(
        String id, {
        String ram = '4GB',
        String rom = '64GB',
        String imei = '',
        num paid = 5000,
        num? sold,
      }) => SecondHandDevice(
        id: id,
        brand: 'Vivo',
        model: 'Y18e',
        ram: ram,
        rom: rom,
        colour: 'Green',
        imei: imei,
        purchasePrice: paid,
        soldPrice: sold,
        status: sold == null ? kAvailable : kSold,
      );
      FormTalk withStock(List<SecondHandDevice> stock) =>
          FormTalk(BuyPhoneTalk(settings: ShopSettings.initial(), stock: stock))
            ..start();

      test(
        'a model only the records have is read, its sizes offered first',
        () {
          final t = withStock([
            phone('1'),
            phone('2', ram: '6GB', rom: '128GB'),
            phone('3', ram: '6GB', rom: '128GB'),
          ]);
          final turn = t.hear('y18e');
          expect(t.have['brand'], 'Vivo');
          expect(t.have['model'], 'Y18e');
          expect(turn.choices.take(2), ['6GB', '4GB']);
          expect(t.hear('6').choices.first, '128GB');
        },
      );

      test('a size this model never came in is asked', () {
        final t = withStock([phone('1'), phone('2'), phone('3')]);
        t.hear('vivo y18e');
        expect(t.hear('8').doubt!.doubt, Doubt.unusual);
        expect(t.hear('yes').field, 'rom');
        expect(t.have['ram'], '8GB');
      });

      test('the price offered is from the same RAM and storage', () {
        final t = withStock([
          phone('1', sold: 7000),
          phone('2', sold: 7400),
          phone('3', ram: '6GB', rom: '128GB', sold: 9900),
        ]);
        t.hear('vivo y18e 4gb 64gb good condition price 5000 paid 5000 cash');
        t.hear('green');
        expect(noPhotos(t, t.hear('356938035643809')).suggestion, 7200);
      });

      test('a phone sold before fills itself in after a yes', () {
        final t = withStock([phone('1', imei: '356938035643809', sold: 7000)]);
        final turn = t.hear('imei 356938035643809');
        expect(turn.say, Say.samePhone);
        expect(turn.phone!.facts, containsPair('model', 'Y18e'));
        expect(t.hear('yes').field, 'cameIn');
        expect(t.have['rom'], '64GB');
        expect(t.have['colour'], 'Green');
      });

      test('a phone still in the shop cannot be bought again', () {
        final t = withStock([phone('1', imei: '356938035643809')]);
        expect(t.hear('imei 356938035643809').problem, kStillInShop);
        expect(t.have['imei'], isNull);
      });
    });

    test('supplier, costs and send to repair reach the form', () {
      final settings = ShopSettings.initial();
      final t = FormTalk(
        BuyPhoneTalk(
          settings: settings.copyWith(
            lists: {
              for (final k in OptionKind.values) k: settings.list(k),
              OptionKind.suppliers: OptionSet(const ['Anna Traders']),
            },
          ),
        ),
      )..start();
      // The shop's own supplier, misspelt: asked.
      expect(t.hear('supplier ana traders').doubt!.value, 'Anna Traders');
      t
        ..hear('yes')
        ..hear('battery cost 300')
        ..hear('speaker not working send to repair');
      expect(t.draft, containsPair('supplier', 'Anna Traders'));
      expect(t.draft, containsPair('sendToBench', true));
      expect(
        t.draft,
        containsPair('otherCosts', [
          {'description': 'Battery', 'amount': 300},
        ]),
      );
    });

    test('a fault asks whether it goes to repair', () {
      final t = talk()
        ..hear('vivo y21 4gb 64gb green camera not working')
        ..hear('356938035643809')
        ..hear('price 5000 paid 5000 cash')
        ..photos(kPhonePhotos, ['f.jpg'])
        ..hear('skip')
        ..hear('9123456780')
        ..hear('Kumar');
      expect(noPhotos(t, t.hear('no id')).field, kSendToRepair);
      expect(t.hear('yes').field, kSignature);
      expect(t.have[kSendToRepair], 'yes');
    });

    test('a saved phone is changed by saying so, and nothing is asked', () {
      const saved = SecondHandDevice(
        id: 'a',
        brand: 'Vivo',
        model: 'Y21',
        ram: '4GB',
        rom: '64GB',
        colour: 'Black',
        imei: '356938035643809',
        purchasePrice: 5000,
        sellerName: 'Kumar',
        sellerPhone: '9123456780',
      );
      final t = FormTalk(
        BuyPhoneTalk(
          settings: ShopSettings.initial(),
          stock: const [saved],
          editing: saved,
        ),
        have: BuyPhoneTalk.saved(saved),
      );
      expect(t.start().say, Say.ready);
      expect(t.hear('change colour to blue').changed, {'colour': 'Black'});
      expect(t.hear('change customer name').field, 'sellerName');
      expect(t.hear('Priya').say, Say.ready);
      expect(t.hear('change ram to 56').problem, kNoSuchSize);
      expect(t.hear('6').say, Say.ready);
      expect(t.have['ram'], '6GB');
      expect(t.have['imei'], '356938035643809');
    });

    test('a wrong IMEI is not taken; the rest of the sentence is', () {
      final t = talk();
      final turn = t.hear('samsung a14 imei 356938035643800 black');
      expect((turn.say, turn.problem), (Say.problem, kBadImei));
      expect(t.have['imei'], isNull);
      expect(t.have['model'], 'Galaxy A14');
      expect(t.have['colour'], 'Black');
    });

    test('an iPhone is asked for its serial number, an Android is not', () {
      final t = talk()
        ..hear('iphone 13 4gb 128gb blue good condition')
        ..hear('356938035643809');
      expect(t.hear('hello there').field, 'serial');
      expect(t.hear('F2LX1234ABCD').field, 'batteryHealth');
    });

    test('"128" to the RAM question is the storage', () {
      final t = talk()..hear('vivo y21');
      expect(t.hear('128').field, 'ram');
      expect(t.have['rom'], '128GB');
    });

    test('something needed cannot be skipped, the rest can', () {
      final t = talk();
      expect(t.hear('skip').say, Say.notClear);
      t.hear('oppo a17 4gb 64gb good condition');
      expect(t.hear('skip').field, 'imei');
    });

    test('a name that sounds like "yes" is still a name', () {
      final t = talk()
        ..hear('oppo a17 4gb 64gb dead')
        ..hear('skip')
        ..hear('skip')
        ..photos(kPhonePhotos, ['f.jpg'])
        ..hear('2000')
        ..hear('nothing')
        ..hear('skip')
        ..hear('9123456780');
      expect(t.hear('sari').field, 'sellerIdProof');
      expect(t.have['sellerName'], 'Sari');
      expect(t.have['paidNow'], '0');
    });
  });
}
