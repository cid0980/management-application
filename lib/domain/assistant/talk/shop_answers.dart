/// QUESTIONS ABOUT THE SHOP (owner, 30 December 2026)
///
/// "How many mobiles came in today?", "how many repairs today": answered from
/// the shop's own records, by rules on the phone. No online service.
library;

import '../../common/dates.dart';
import '../../inventory/second_hand_device.dart';
import '../../service/order_state.dart';
import '../../service/service_order.dart';

enum AskAbout { phonesIn, phonesSold, repairs }

class ShopQuestion {
  const ShopQuestion(this.about, {this.yesterday = false});

  final AskAbout about;
  final bool yesterday;

  DateTime day(DateTime now) =>
      yesterday ? DateTime(now.year, now.month, now.day - 1) : now;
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

/// The question [text] asks, or null when it asks none. "Samsung phone came
/// in today" is a phone to buy, not a question. [strict]: only "how many", for
/// a sentence said in the middle of a form.
ShopQuestion? readQuestion(String text, {bool strict = false}) {
  final said = text.toLowerCase().replaceAll("'", '').trim();
  final short = said.split(RegExp(r'\s+')).length <= 3;
  // "repairs today", "today mobiles".
  if (strict && !_howMany.hasMatch(said)) return null;
  final bare = short && (_today.hasMatch(said) || _yesterday.hasMatch(said));
  if (!_asks.hasMatch(said) && !bare) return null;
  final yesterday = _yesterday.hasMatch(said);
  if (_repair.hasMatch(said)) {
    return ShopQuestion(AskAbout.repairs, yesterday: yesterday);
  }
  if (!_phone.hasMatch(said)) return null;
  return ShopQuestion(
    _sold.hasMatch(said) ? AskAbout.phonesSold : AskAbout.phonesIn,
    yesterday: yesterday,
  );
}

/// The phones bought on [day], the newest first.
List<SecondHandDevice> phonesInOn(
  Iterable<SecondHandDevice> stock,
  DateTime day,
) => _newest([
  for (final d in stock)
    if (isSameDay(d.purchasedAt ?? d.createdAt, day)) d,
], (d) => d.purchasedAt ?? d.createdAt);

List<SecondHandDevice> phonesSoldOn(
  Iterable<SecondHandDevice> stock,
  DateTime day,
) => _newest([
  for (final d in stock)
    if (d.isSold && isSameDay(d.soldAt, day)) d,
], (d) => d.soldAt);

/// A day's repairs: what came in, what was handed over, and what stands ready
/// now.
class RepairDay {
  RepairDay(Iterable<ServiceOrder> orders, DateTime day)
    : cameIn = _newest([
        for (final o in orders)
          if (isSameDay(o.receivedAt ?? o.createdAt, day)) o,
      ], (o) => o.receivedAt ?? o.createdAt),
      handedOver = [
        for (final o in orders)
          if (isClosed(o.status) && isSameDay(o.completedAt, day)) o,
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
String searchWords(String said) => said
    .toLowerCase()
    .replaceAll(RegExp(r'[?!,]'), ' ')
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
