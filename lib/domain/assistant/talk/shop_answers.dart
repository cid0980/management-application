/// QUESTIONS ABOUT THE SHOP (owner, 30 December 2026)
///
/// "How many mobiles came in today?", "how many repairs today": answered from
/// the shop's own records, by rules on the phone. No online service.
library;

import '../../common/dates.dart';
import '../../inventory/second_hand_device.dart';
import '../../service/order_state.dart';
import '../../service/service_order.dart';
import 'said.dart' show asDigits;

enum AskAbout {
  phonesIn,
  phonesSold,
  repairs,

  /// "How much did we sell today", "money today": bills, repairs, cash, UPI.
  money,
  profit,

  /// "Who owes money", "how much does Ramesh owe".
  owing,

  /// "How many mobiles in stock".
  stock,
  readyRepairs,
  openRepairs,
}

enum AskDays { today, yesterday, week, month }

class ShopQuestion {
  const ShopQuestion(this.about, {this.days = AskDays.today, this.who = ''});

  final AskAbout about;
  final AskDays days;

  /// "How much does Ramesh owe": the name.
  final String who;

  /// The week is the last seven days, today with them, as in Reports.
  DateRange range(DateTime now) => switch (days) {
    AskDays.today => DateRange.day(now),
    AskDays.yesterday => DateRange.day(
      DateTime(now.year, now.month, now.day - 1),
    ),
    AskDays.week => DateRange.lastDays(7, ending: now),
    AskDays.month => DateRange(DateTime(now.year, now.month), now),
  };
}

final _asks = RegExp(
  r'\?|\b(how many|how much|show|list|count|total|which|what|tell me|evlo|'
  r'ethana|ethanai|kitne|kitna|kitni)\b|எத்தனை|எவ்வளவு|कितन',
);
final _howMany = RegExp(r'\bhow many\b|\bethana|\bevlo\b|\bkitn|எத்தனை|कितन');
final _repair = RegExp(
  r'\b(repairs?|services?|jobs?)\b|ரிப்பேர்|சர்வீஸ்|रिपेयर|सर्विस',
);
final _phone = RegExp(
  r'\b(mobiles?|phones?|handsets?|cell|purchases?|bought)\b|மொபைல்|போன்|ஃபோன்|'
  r'मोबाइल|फ़ोन|फोन',
);
final _sold = RegExp(
  r'\b(sold|sales?|sell|vitha|vithathu|biki|bika)\b|விற்ற|बिक|बेच',
);
final _yesterday = RegExp(r'\b(yesterday|yesterdays|nethu|kal)\b|நேற்று|कल');
final _today = RegExp(
  r'\b(today|todays|now|innaiku|inniki|aaj)\b|இன்று|இன்னைக்கு|आज',
);

final _week = RegExp(
  r'\b(week|weekly|7 days|seven days)\b|வாரம்|வார|हफ्ते|हफ़्ते',
);
final _month = RegExp(r'\b(this month|month|monthly|maasam)\b|மாதம்|மாத|महीने');
final _owe = RegExp(
  r'\b(owe|owes|owed|owing|due|dues|unpaid|balance|pending (?:money|payments?|amount)|'
  r'not paid|udhaar|udhar|baaki|baki|kadan)\b|பாக்கி|கடன்|उधार|बाकी',
);
final _profit = RegExp(
  r'\b(profit|profits|laabam|labam|munafa|earn\w*)\b|லாபம்|मुनाफा',
);
final _money = RegExp(
  r'\b(money|cash|upi|collection|collected|income|revenue|business|turnover|'
  r'sales?|sold|sell|vyabaram|viyabaram|panam|paisa)\b|வியாபாரம்|பணம்|விற்பனை|पैसा|बिक्री',
);
final _inStock = RegExp(
  r'\b(in (?:the )?(?:stock|shop)|stock|available|left|unsold|have)\b|ஸ்டாக்|स्टॉक',
);
final _ready = RegExp(r'\bready\b|ரெடி|तैयार');
final _open = RegExp(
  r'\b(pending|open|not (?:done|finished|ready)|unfinished|in progress|waiting|left|remaining)\b|'
  r'பெண்டிங்|पेंडिंग',
);
final _bareMoney = RegExp(
  r'^(?:sales?|business|collection|cash|money|income|profit|dues?|stock)$',
);

/// The question [text] asks, or null when it asks none. "Samsung phone came
/// in today" is a phone to buy, not a question. [strict]: only "how many", for
/// a sentence said in the middle of a form.
ShopQuestion? readQuestion(String text, {bool strict = false}) {
  final said = text
      .toLowerCase()
      .replaceAll("'", '')
      .replaceAll(RegExp(r'[.!,]+'), ' ')
      .trim();
  final short = said.split(RegExp(r'\s+')).length <= 3;
  if (strict && !_howMany.hasMatch(said)) return null;
  final days = _yesterday.hasMatch(said)
      ? AskDays.yesterday
      : _week.hasMatch(said)
      ? AskDays.week
      : _month.hasMatch(said)
      ? AskDays.month
      : AskDays.today;
  // "Repairs today", "today mobiles", "sales this week".
  final bare =
      short && (_today.hasMatch(said) || days != AskDays.today) ||
      _bareMoney.hasMatch(said);
  final asks = _asks.hasMatch(said) || bare;
  final repair = _repair.hasMatch(said);
  final phone = _phone.hasMatch(said);

  if (_owe.hasMatch(said) && !(repair && _open.hasMatch(said))) {
    final who = _owerIn(said);
    if (asks || who.isNotEmpty || RegExp(r'\bwho\b').hasMatch(said) || short) {
      return ShopQuestion(AskAbout.owing, who: who);
    }
  }
  if (repair && (asks || short)) {
    if (_ready.hasMatch(said)) return const ShopQuestion(AskAbout.readyRepairs);
    if (_open.hasMatch(said)) return const ShopQuestion(AskAbout.openRepairs);
  }
  if (!asks) return null;
  if (_profit.hasMatch(said)) return ShopQuestion(AskAbout.profit, days: days);
  if (repair) return ShopQuestion(AskAbout.repairs, days: days);
  if (phone) {
    if (_sold.hasMatch(said)) {
      return ShopQuestion(AskAbout.phonesSold, days: days);
    }
    final dated = _today.hasMatch(said) || days != AskDays.today;
    // "Which phones do we have" is a search when it names one.
    if (!dated && _inStock.hasMatch(said) && _namesNone(said)) {
      return const ShopQuestion(AskAbout.stock);
    }
    if (!_namesNone(said)) return null;
    return ShopQuestion(AskAbout.phonesIn, days: days);
  }
  if (_bareMoney.hasMatch(said) && said == 'stock') {
    return const ShopQuestion(AskAbout.stock);
  }
  if (_money.hasMatch(said) && _namesNone(said)) {
    return ShopQuestion(AskAbout.money, days: days);
  }
  return null;
}

/// Words a question is made of; anything else in it is a name.
final _plainAsk = RegExp(
  r'\b(how|many|much|show|list|count|total|which|what|whats|tell|me|we|i|did|do|does|'
  r'have|has|had|is|are|was|were|the|a|an|in|on|of|for|our|my|came|come|coming|'
  r'got|get|there|all|from|by|and|today|todays|yesterday|yesterdays|this|last|'
  r'week|month|day|days|weekly|monthly|7|seven|now|so|far|made|make|taken|take|'
  r'shop|stock|available|left|unsold|please|can|you|us|be|been|it|to|'
  r'mobiles?|phones?|handsets?|cell|purchases?|bought|second|hand|used|'
  r'money|cash|upi|card|collection|collected|income|revenue|business|turnover|'
  r'sales?|sold|sell|profits?|earn\w*|amount|bills?|evlo|ethana|ethanai|kitne|'
  r'kitna|kitni|innaiku|inniki|nethu|aaj|kal|hai|vandhuchu|vanthathu|panam|paisa|'
  r'irukku|iruku|irukku|aaye|aaya|maasam|vitha|vithathu|vyabaram|viyabaram)\b',
);
bool _namesNone(String said) =>
    !RegExp(r'[a-z0-9]')
        .hasMatch(said.replaceAll('?', ' ').replaceAll(_plainAsk, ' '));

/// The name in "how much does ramesh owe", "ramesh balance".
String _owerIn(String said) => said
    .replaceAll('?', ' ')
    .replaceAll(_owe, ' ')
    .replaceAll(_plainAsk, ' ')
    .replaceAll(
      RegExp(
        r'\b(who|whom|give|gives|pay|payments?|still|customers?|people|persons?|'
        r'money|not|paid|pending|open|page|need|needs|should|any|anyone|everyone)\b',
      ),
      ' ',
    )
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The phones bought in [days], the newest first.
List<SecondHandDevice> phonesInOn(
  Iterable<SecondHandDevice> stock,
  DateRange days,
) => _newest([
  for (final d in stock)
    if (days.contains(d.purchasedAt ?? d.createdAt)) d,
], (d) => d.purchasedAt ?? d.createdAt);

List<SecondHandDevice> phonesSoldOn(
  Iterable<SecondHandDevice> stock,
  DateRange days,
) => _newest([
  for (final d in stock)
    if (d.isSold && days.contains(d.soldAt)) d,
], (d) => d.soldAt);

/// A day's repairs: what came in, what was handed over, and what stands ready
/// now.
class RepairDay {
  RepairDay(Iterable<ServiceOrder> orders, DateRange days)
    : cameIn = _newest([
        for (final o in orders)
          if (days.contains(o.receivedAt ?? o.createdAt)) o,
      ], (o) => o.receivedAt ?? o.createdAt),
      handedOver = [
        for (final o in orders)
          if (isClosed(o.status) && days.contains(o.completedAt)) o,
      ],
      ready = [
        for (final o in orders)
          if (isReady(o.status)) o,
      ];

  final List<ServiceOrder> cameIn;
  final List<ServiceOrder> handedOver;
  final List<ServiceOrder> ready;
}

List<T> _newest<T>(List<T> rows, DateTime? Function(T) at) =>
    rows
      ..sort((a, b) => (at(b) ?? DateTime(0)).compareTo(at(a) ?? DateTime(0)));

// "Find iPhone 13", "do we have a Y21?" ----------------------------------------

final _finds = RegExp(
  r'\b(search|serch|seach|find|look for|looking for|where is|wheres|'
  r'(do|did) (we|you|i) have|have (we|you) got|is there|any|in stock|'
  r'available|irukka|iruka|irukkuma|thedu|dhoondo|dhundo|milega)\b|'
  r'இருக்கா|தேடு|கண்டுபிடி|खोजो|ढूंढो|ढूँढो|मिलेगा',
);

final _findsFirst = RegExp(
  r'^(please )?(can you )?(search|serch|seach|find|look for)\b|தேடு|खोजो|ढूंढो|ढूँढो',
);

/// Said around the name, never part of it.
final _around = RegExp(
  r'(?<![^\s])(please|can|could|you|for|me|us|a|an|the|in|our|my|shop|stock|'
  r'mobiles?|phones?|handsets?|modal|model|modals|models|with|name|named|'
  r'is|are|there|have|we|got|to|and|it|anything|something|on|of|now|hai|kya|'
  r'show|list|மொபைல்|போன்|ஃபோன்|मोबाइल|फोन|फ़ोन|है|क्या)(?![^\s])',
);

/// What [text] asks to be searched for: the words left once the asking is
/// taken off. Empty when it asks for a search and not for what; null when it
/// asks for none. [strict]: only when it begins with the asking, for a
/// sentence said in the middle of a form.
String? readSearch(String text, {bool strict = false}) {
  final said = text
      .toLowerCase()
      .replaceAll(RegExp(r'[?!,."]+(?=\s|$)'), ' ')
      .replaceAll("'", '')
      .trim();
  if (!(strict ? _findsFirst : _finds).hasMatch(said)) return null;
  return searchWords(said.replaceAll(_finds, ' '));
}

/// [said] without the small words round a name ("the samsung a12 mobile").
String searchWords(String said) =>
    // "A twelve" is A12 before "a" is taken for a small word.
    asDigits(said.toLowerCase().replaceAll(RegExp(r'[?!,]'), ' '))
        .replaceAll(_around, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

final _buys = RegExp(
  r'\b(buy|buying|purchase|coming|came|comes|bring|brought|selling|sells|'
  r'vaanganum|vanganum|vandhuruku|vandhirukku|kharidna|aaya)\b|'
  r'வாங்க|வந்து|खरीद|आया',
);

/// "A Y21 is coming in", "buy a phone": a purchase, whatever else it says.
bool readBuy(String text) => _buys.hasMatch(text.toLowerCase());
