/// WHAT A SENTENCE IN THE CHAT IS FOR (owner, 31 December 2026: "Chat is
/// still not effective")
///
/// Before a form or the shop's records are asked, this says which of them the
/// sentence means: buying, a repair, money spent, a page to open, a word to
/// learn, or stopping. Rules only, no online service.
library;

import 'said.dart';
import 'shop_answers.dart' show searchWords;

/// The forms the chat can start or open.
enum ChatForm {
  buy,
  repair,
  expense,
  bill,
  enquiry,
  customer,
  product,
  task,
  supplier,
}

enum ChatOrder { stop, undo, details, help, thanks }

final _orders = {
  ChatOrder.stop: RegExp(
    r'^(cancel|stop|stop it|start over|start again|close|exit|quit|forget it|'
    r'leave this|cancel (it|this|that|everything)|new chat|'
    r'ரத்து|रद्द|बंद करो|cancel karo|cancel pannu)$',
  ),
  ChatOrder.undo: RegExp(
    r'^(undo|undo (it|that)|go back|back|take (it|that) back|'
    r'previous|remove that)$',
  ),
  ChatOrder.details: RegExp(
    r'^((show|see|tell|check) (me )?(all )?(the |my )?(details?|form|everything|entered)|'
    r'details?|summary|so far|what (have|do) (you|we|i) (have|got|entered)( so far)?|'
    r'what is (left|entered|pending)|whats left)$',
  ),
  ChatOrder.help: RegExp(
    r'^(help( me)?|menu|hi+|hey+|hello|hai|vanakkam|namaste|வணக்கம்|नमस्ते|'
    r'what (can|do) you do|what can i (ask|say|do)|options|start|உதவி|मदद)$',
  ),
  ChatOrder.thanks: RegExp(
    r'^(thanks?( you)?( so much)?|thank u|ty|super|good|great|nice|nandri|'
    r'நன்றி|धन्यवाद|shukriya|ok thanks|okay thanks)$',
  ),
};

String _bare(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r"[?!.,']+"), '')
    .replaceAll(RegExp(r'\b(please|pls|plz|bro|sir|anna|bhai)\b'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// "Stop", "undo", "what is left": meant for the chat itself.
ChatOrder? readOrder(String text) {
  final said = _bare(text);
  for (final e in _orders.entries) {
    if (e.value.hasMatch(said)) return e.key;
  }
  return null;
}

const _things = {
  ChatForm.buy:
      'purchase|second hand|used (?:phone|mobile)|phone|mobile|handset',
  ChatForm.repair: 'repairs?|service|job|job ?card',
  ChatForm.expense: 'expenses?|spending',
  ChatForm.bill: 'bills?|sale|invoice',
  ChatForm.enquiry: 'enquiry|enquiries|inquiry|enquire',
  ChatForm.customer: 'customers?|contact',
  ChatForm.product: 'products?|item|accessory|stock item',
  ChatForm.task: 'tasks?|todo|reminder',
  ChatForm.supplier: 'supplier|vendor|supplier purchase|stock in',
};
final _starts = {
  for (final e in _things.entries)
    e.key: RegExp(
      r'\b(?:new|add|make|create|start|take|enter|write|put|fill)\b'
      '(?: \\w+){0,2}? (?:${e.value})(?: form)?\\b',
    ),
};
final _billWords = RegExp(
  r'^(?:bill|sale|billing)\b|\b(?:make|do) (?:a )?bill|\bsell (?:a|the|this)\b',
);

/// "New customer", "make a bill": the form asked for by its name.
ChatForm? readForm(String text) {
  final said = _bare(text);
  if (RegExp(r'\b(how|what|which|who|when|list|count|any)\b|\?')
      .hasMatch(text.toLowerCase())) {
    return null;
  }
  if (_billWords.hasMatch(said)) return ChatForm.bill;
  // "New repair" before "new phone repair": the later noun says it best.
  ChatForm? best;
  var at = -1;
  for (final e in _starts.entries) {
    final m = e.value.firstMatch(said);
    if (m != null && m.end > at) (best, at) = (e.key, m.end);
  }
  return best;
}

final _repairNoun = RegExp(
  r'\b(repair\w*|service|servicing|fix(?:ing)?|complaint|ripair|repar)\b|'
  r'ரிப்பேர்|சர்வீஸ்|रिपेयर|सर्विस|மரம்மத்து|मरम्मत',
);
final _buyNoun = RegExp(
  r'\b(buy|buying|bought|purchase\w*|sell\w*|seller|second hand|used phone|'
  r'exchange)\b|வாங்க|खरीद|बेच|விற்க',
);
final _arrives = RegExp(
  r'\b(coming|came|comes|brought|bring|aaya|vandhuruku|vandhirukku)\b|வந்து|आया',
);

/// What a phone was brought for.
enum BroughtFor { buy, repair, askWhich }

/// A sentence about a phone: to buy it or to repair it. [faults]: something
/// is wrong with it. [sizes]: its memory or its price was told, as a seller
/// does. Null when it says neither.
BroughtFor? broughtFor(
  String text, {
  required bool faults,
  required bool sizes,
}) {
  final said = _bare(text);
  final repair = _repairNoun.hasMatch(said);
  final buy = _buyNoun.hasMatch(said);
  if (repair != buy) return repair ? BroughtFor.repair : BroughtFor.buy;
  if (repair && buy) return BroughtFor.askWhich;
  if (faults && sizes) return BroughtFor.askWhich;
  if (faults) return BroughtFor.repair;
  return _arrives.hasMatch(said) || sizes ? BroughtFor.buy : null;
}

final _spent = RegExp(
  r'\b(spent|spend|spending|expense|expenses|selavu|selavachu|kharcha|kharch)\b|'
  r'செலவு|खर्च',
);

/// "Spent 60 on tea", or the shop's own kind of money out with an amount.
bool readSpent(String text, {required bool kind, required bool amount}) =>
    _spent.hasMatch(text.toLowerCase()) || kind && amount;

final _opens = RegExp(
  r'^(?:open|go to|goto|take me to|show me|show|see) (?:the |my )?(.+?)(?: page| screen| list)?$',
);

/// The page "open customers" names, or null.
String? readPage(String text) {
  final page = _opens.firstMatch(_bare(text))?[1]?.trim();
  return page == null || page.isEmpty ? null : page;
}

final _teaches = [
  RegExp(
    r'''^["']?([^\s"']{2,20})["']? (?:means|is short for|stands for) ["']?(.{2,40}?)["']?$''',
  ),
  RegExp(
    r'''^(?:when i (?:say|type) )["']?([^\s"']{2,20})["']?,? (?:i mean|it is|it means) ["']?(.{2,40}?)["']?$''',
  ),
];

/// "Sam means Samsung": the short word and what it stands for.
(String, String)? readTeaching(String text) {
  final said = text.trim().replaceAll(RegExp(r'[.!]+$'), '');
  for (final p in _teaches) {
    final m = RegExp(p.pattern, caseSensitive: false).firstMatch(said);
    if (m == null) continue;
    final short = m[1]!.toLowerCase();
    // "It means …" and a bare number teach nothing.
    if (const {
          'it',
          'this',
          'that',
          'what',
          'which',
          'he',
          'she',
        }.contains(short) ||
        RegExp(r'^\d+$').hasMatch(short)) {
      return null;
    }
    return (short, m[2]!.trim());
  }
  return null;
}

/// [text] with the shop's own short words written out in full.
String withShortWords(String text, Map<String, String> words) {
  if (words.isEmpty) return text;
  return text.replaceAllMapped(RegExp(r'[^\s,.;?!]+'), (m) {
    final full = words[m[0]!.toLowerCase()];
    return full == null || full.isEmpty ? m[0]! : full;
  });
}

/// The name or number a new form can start with: "new customer Ramesh
/// 9876543210".
({String name, String phone}) whoIn(String text) {
  final phone = RegExp(r'(?<!\d)(?:\+?91[\s-]?)?([6-9]\d{4}[\s-]?\d{5})(?!\d)')
      .firstMatch(text)?[1]
      ?.replaceAll(RegExp(r'\D'), '');
  final after = RegExp(
    r'\b(?:customer|enquiry|name is|named|for|bill)\s+(?:for\s+|name\s+)?([^\d,]+)',
    caseSensitive: false,
  ).firstMatch(text)?[1];
  final name = (after ?? '')
      .split(RegExp(r'\s+'))
      .where(
        (w) =>
            w.isNotEmpty &&
            !const {
              'a', 'the', 'new', 'number', 'phone', 'mobile', 'is', 'please', //
              'for', 'form', 'name', 'and',
            }.contains(w.toLowerCase()),
      )
      .take(3)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
  return (name: name, phone: phone ?? '');
}

/// Whether two names are the same person's as it is said: "ramesh" for
/// "Ramesh K".
bool sameName(String said, String name) {
  final want = plainWords(searchWords(said)).where((w) => w.length > 1);
  final has = plainWords(name);
  return want.isNotEmpty &&
      want.every(
        (w) => has.any(
          (h) => h == w || w.length > 4 && lettersApart(h, w, cap: 1) == 1,
        ),
      );
}
