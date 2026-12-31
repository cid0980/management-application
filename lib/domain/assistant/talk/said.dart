/// WHAT SOMEBODY SAID, MADE READY TO READ
///
/// The assistant that fills forms (owner, 30 Dec 2026) uses no online service
/// and no model: only the rules in this folder, on the phone. The first step
/// is here: the words typed or spoken become small plain words and digits, so
/// "Six thousand five hundred", "6.5k", "6,500" and "6 hazaar 500" all read
/// 6500, and a brand said in Tamil or Hindi reads as its English name.
library;

/// Spoken in two words, or in Tamil or Hindi, and what it stands for.
const Map<String, String> _oneWord = {
  // Storage as it is read out, not digit by digit.
  'one twenty eight': '128',
  'one two eight': '128',
  'two fifty six': '256',
  'two five six': '256',
  'five twelve': '512',
  'five one two': '512',
  'sixty four': '64',
  'thirty two': '32',
  'one plus': 'oneplus',
  '1 plus': 'oneplus',
  'real me': 'realme',
  'red mi': 'redmi',
  'i phone': 'iphone',
  'i qoo': 'iqoo',
  'wi fi': 'wifi',
  'wi-fi': 'wifi',
  'finger print': 'fingerprint',
  'google pay': 'gpay',
  'g pay': 'gpay',
  'phone pe': 'phonepe',
  // What the listening engine wrote for these when it was tried (30 Dec
  // 2026), said by Indian voices.
  'g-pay': 'gpay',
  'g pace': 'gpay',
  'g-pace': 'gpay',
  'by gps': 'by gpay',
  'cellar name': 'seller name',
  'cellar number': 'seller number',
  'i found': 'iphone',
  'eye phone': 'iphone',
  'red me': 'redmi',
  'reed me': 'redmi',
  'read me': 'redmi',
};

const Map<String, String> _alias = {
  // Brands and families.
  'சாம்சங்': 'samsung', 'सैमसंग': 'samsung',
  'ரெட்மி': 'redmi', 'रेडमी': 'redmi',
  'விவோ': 'vivo', 'वीवो': 'vivo', 'विवो': 'vivo',
  'ஓப்போ': 'oppo', 'ஒப்போ': 'oppo', 'ओप्पो': 'oppo',
  'ரியல்மி': 'realme', 'रियलमी': 'realme',
  'ஐபோன்': 'iphone', 'आईफोन': 'iphone', 'आईफ़ोन': 'iphone',
  'ஆப்பிள்': 'apple', 'एप्पल': 'apple',
  'கேலக்ஸி': 'galaxy', 'गैलेक्सी': 'galaxy',
  'நோட்': 'note', 'नोट': 'note',
  'ப்ரோ': 'pro', 'प्रो': 'pro',
  'moto': 'motorola',
  // Memory.
  'ஜிபி': 'gb', 'जीबी': 'gb', 'gig': 'gb', 'gigs': 'gb',
  'ராம்': 'ram', 'ரேம்': 'ram', 'रैम': 'ram',
  'ரோம்': 'rom', 'रोम': 'rom',
  'ஸ்டோரேஜ்': 'storage', 'स्टोरेज': 'storage',
  'internal': 'storage', 'memory': 'storage',
  // Yes, no, later.
  'ஆமா': 'yes', 'ஆமாம்': 'yes', 'aama': 'yes', 'aamaa': 'yes', 'aam': 'yes',
  'சரி': 'yes', 'sari': 'yes', 'हाँ': 'yes', 'हां': 'yes', 'haan': 'yes',
  'ha': 'yes', 'yeah': 'yes', 'yep': 'yes', 'yup': 'yes', 'ok': 'yes',
  'okay': 'yes', 'correct': 'yes', 'right': 'yes', 'sure': 'yes',
  'இல்லை': 'no', 'இல்ல': 'no', 'illa': 'no', 'illai': 'no', 'नहीं': 'no',
  'nahi': 'no', 'nahin': 'no', 'nope': 'no', 'wrong': 'no',
  'தவிர்': 'skip', 'அப்புறம்': 'skip', 'appuram': 'skip', 'later': 'skip',
  'बाद': 'skip',
  // Money.
  'கொடுத்தேன்': 'paid', 'கொடுத்தாச்சு': 'paid', 'kuduthen': 'paid',
  'koduthen': 'paid', 'दिया': 'paid', 'दिए': 'paid', 'diya': 'paid',
  'gave': 'paid', 'given': 'paid', 'advance': 'paid', 'முன்பணம்': 'paid',
  'balance': 'owe', 'pending': 'owe', 'due': 'owe', 'owed': 'owe',
  'பாக்கி': 'owe', 'baaki': 'owe', 'baki': 'owe', 'बाकी': 'owe',
  'வாங்கினேன்': 'bought', 'vaanginen': 'bought', 'खरीदा': 'bought',
  'விலை': 'price', 'vilai': 'price', 'कीमत': 'price', 'दाम': 'price',
  'விற்க': 'selling', 'விற்பனை': 'selling', 'बेचना': 'selling',
  'பணம்': 'cash', 'नकद': 'cash', 'கேஷ்': 'cash', 'कैश': 'cash',
  'gpay': 'upi', 'phonepe': 'upi', 'paytm': 'upi', 'யுபிஐ': 'upi',
  'यूपीआई': 'upi', 'கார்டு': 'card', 'कार्ड': 'card',
  // Around the phone.
  'வாரண்டி': 'warranty', 'वारंटी': 'warranty', 'guarantee': 'warranty',
  'warrenty': 'warranty', 'waranty': 'warranty',
  'மாதம்': 'months', 'maasam': 'months', 'महीने': 'months', 'mahine': 'months',
  'month': 'months', 'பேட்டரி': 'battery', 'बैटरी': 'battery',
  'பெயர்': 'name', 'பேர்': 'name', 'peru': 'name', 'नाम': 'name',
  'naam': 'name',
  // Colours.
  'gray': 'grey', 'கருப்பு': 'black', 'karuppu': 'black', 'काला': 'black',
  'வெள்ளை': 'white', 'vellai': 'white', 'सफेद': 'white', 'सफ़ेद': 'white',
  'நீலம்': 'blue', 'नीला': 'blue', 'பச்சை': 'green', 'हरा': 'green',
  'சிவப்பு': 'red', 'लाल': 'red',
};

const Map<String, int> _units = {
  'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, //
  'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'eleven': 11,
  'twelve': 12, 'thirteen': 13, 'fourteen': 14, 'fifteen': 15,
  'sixteen': 16, 'seventeen': 17, 'eighteen': 18, 'nineteen': 19,
  'twenty': 20, 'thirty': 30, 'forty': 40, 'fourty': 40, 'fifty': 50,
  'sixty': 60, 'seventy': 70, 'eighty': 80, 'ninety': 90,
};

const Map<String, int> _times = {
  'hundred': 100, 'nooru': 100, 'நூறு': 100, 'sau': 100, 'सौ': 100, //
  'thousand': 1000, 'k': 1000, 'aayiram': 1000, 'ayiram': 1000,
  'ஆயிரம்': 1000, 'hazaar': 1000, 'hazar': 1000, 'हजार': 1000, 'हज़ार': 1000,
  'lakh': 100000, 'lakhs': 100000, 'லட்சம்': 100000, 'लाख': 100000,
};

/// Tamil and Hindi digits, zero first.
const _digits = ['௦௧௨௩௪௫௬௭௮௯', '०१२३४५६७८९'];

/// The words of [text] in small letters, numbers as digits, a comma or full
/// stop between two parts kept as its own word (",").
List<String> plainWords(String text) {
  var s = text.toLowerCase().replaceAll('\u200c', '').replaceAll('\u200d', '');
  for (final row in _digits) {
    for (var i = 0; i < 10; i++) {
      s = s.replaceAll(row[i], '$i');
    }
  }
  s = s
      .replaceAll(RegExp(r'₹|\brs\b\.?|\brupees?\b|ரூபாய்|रुपये|रुपए'), ' ')
      // 1,25,000 and 6,500 are one number.
      .replaceAllMapped(
        RegExp(r'\d{1,3}(?:,\d{2,3})+(?!\d)'),
        (m) => m[0]!.replaceAll(',', ''),
      )
      // "Why 21" is Y21; "Y 21" and "A 12" are one word on the box.
      .replaceAllMapped(
        RegExp(
          r'(?<![^\s])(?:why|([afmstvxy]))[\s-](\d{2,3})(?![\d\s]*\d|\s*gb)(?![^\s,.])',
        ),
        (m) => '${m[1] ?? 'y'}${m[2]}',
      )
      .replaceAll('#', ' ')
      .replaceAll('+', ' + ')
      .replaceAllMapped(RegExp(r'[,;!?\n]|\.(?!\d)'), (_) => ' , ')
      .replaceAll(RegExp(r'''['"()]'''), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  for (final e in _oneWord.entries) {
    s = s.replaceAll(
      RegExp('(?<![^ ])${RegExp.escape(e.key)}(?![^ ])'),
      e.value,
    );
  }
  final words = [
    for (final w in s.split(' '))
      if (w.isNotEmpty) _alias[w] ?? w,
  ];
  return _onTheBox(_numbers(words));
}

/// [said] with its numbers as digits and nothing else changed: "a twelve" is
/// "a12", "red me note twelve" is "redmi note 12".
String asDigits(String said) {
  var s = said.replaceAll(RegExp(r'\s+'), ' ').trim();
  for (final e in _oneWord.entries) {
    s = s.replaceAll(
      RegExp('(?<![^ ])${RegExp.escape(e.key)}(?![^ ])'),
      e.value,
    );
  }
  return _onTheBox(_numbers(s.isEmpty ? [] : s.split(' '))).join(' ');
}

/// "a", "12" is A12, as it stands on the box: said in words ("a twelve"), the
/// number is known only now. "a 4 gb phone" is no A4.
List<String> _onTheBox(List<String> words) {
  final out = <String>[];
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    final next = i + 1 < words.length ? words[i + 1] : '';
    final after = i + 2 < words.length ? words[i + 2] : '';
    if (RegExp(r'^[acfkmstvxy]$').hasMatch(w) &&
        RegExp(r'^\d{2,3}$').hasMatch(next) &&
        after != 'gb') {
      out.add('$w$next');
      i++;
    } else {
      out.add(w);
    }
  }
  return out;
}

/// Number words and "6.5 k" as digits.
List<String> _numbers(List<String> words) {
  // "nine eight seven double six ...": a number read out digit by digit.
  final said = <String>[];
  for (var i = 0; i < words.length;) {
    final run = StringBuffer();
    var j = i;
    while (j < words.length) {
      final again = switch (words[j]) {
        'double' => 2,
        'triple' => 3,
        _ => 1,
      };
      final at = again == 1 ? j : j + 1;
      final d = at < words.length ? _digit(words[at]) : null;
      if (d == null) break;
      run.write(d * again);
      j = at + 1;
    }
    if (run.length >= 5) {
      said.add('$run');
      i = j;
    } else {
      said.add(words[i++]);
    }
  }

  final out = <String>[];
  for (var i = 0; i < said.length;) {
    final joined = RegExp(r'^(\d+(?:\.\d+)?)k$').firstMatch(said[i]);
    num? whole;
    num part = 0;
    num last = double.infinity;
    var j = i;
    if (joined != null) {
      whole = num.parse(joined[1]!) * 1000;
      last = 1000;
      j++;
    }
    while (j < said.length) {
      final w = said[j];
      final unit = _units[w];
      final times = _times[w];
      if (unit != null) {
        // Twenty five, one hundred twenty eight; not "five six".
        final goesOn =
            part == 0 ||
            part >= 100 && part % 100 == 0 ||
            part % 10 == 0 && part % 100 >= 20 && unit < 10;
        if (!goesOn) break;
        // "Six thousand five hundred, four thousand": two amounts.
        if (whole != null && _startsBigger(said, j, last)) break;
        part += unit;
      } else if (times != null && (part > 0 || (j == i && w != 'k'))) {
        final value = (part == 0 ? 1 : part) * times;
        if (times == 100) {
          part = value;
        } else {
          if (times >= last) break;
          whole = (whole ?? 0) + value;
          part = 0;
          last = times;
        }
      } else if (part == 0 &&
          RegExp(r'^\d+(\.\d+)?$').hasMatch(w) &&
          // A bare number starts one only when "thousand" follows; after
          // "6 thousand", only something smaller goes on with it.
          (whole == null
              ? j + 1 < said.length && _times.containsKey(said[j + 1])
              : num.parse(w) < last && last >= 1000 && num.parse(w) >= 100)) {
        part = num.parse(w);
      } else {
        break;
      }
      j++;
    }
    if (j == i) {
      out.add(said[i++]);
      continue;
    }
    final total = (whole ?? 0) + part;
    out.add(total == total.roundToDouble() ? '${total.round()}' : '$total');
    i = j;
  }
  return out;
}

/// Whether the number words from [at] end in a "thousand" of their own.
bool _startsBigger(List<String> said, int at, num last) {
  while (at < said.length && _units.containsKey(said[at])) {
    at++;
  }
  final times = at < said.length ? _times[said[at]] : null;
  return times != null && times >= last;
}

String? _digit(String w) {
  if (w == 'oh') return '0';
  final n = _units[w];
  if (n != null && n < 10) return '$n';
  return RegExp(r'^\d$').hasMatch(w) ? w : null;
}

/// How many letters apart two words are, at most [cap] + 1.
int lettersApart(String a, String b, {int cap = 2}) {
  if ((a.length - b.length).abs() > cap) return cap + 1;
  var row = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      final same = a[i - 1] == b[j - 1] ? 0 : 1;
      next.add(
        [
          row[j] + 1,
          next[j - 1] + 1,
          row[j - 1] + same,
        ].reduce((x, y) => x < y ? x : y),
      );
    }
    row = next;
  }
  return row.last;
}
