/// TAMIL AND HINDI WORDS, AS THE FORM RULES KNOW THEM (owner, 31 Dec 2026)
///
/// The listening engine writes Tamil and Hindi in their own letters, brands
/// and sizes too: "சாம்சங் ஏ பன்னிரெண்டு எட்டு ஜிபி". The rules in this folder
/// read English words, so each word that has a meaning for a form becomes one
/// here ("samsung a twelve eight gb"). A word without one, a person's name,
/// stays as it was said.
library;

import 'said.dart' show lettersApart;

const _ones = [
  '', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', //
  'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen',
];
const _tens = [
  '', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', //
  'eighty', 'ninety',
];

String _spoken(int n) => n == 0
    ? 'zero'
    : n < 20
    ? _ones[n]
    : [_tens[n ~/ 10], if (n % 10 > 0) _ones[n % 10]].join(' ');

/// Hindi has its own word for every number to 99, some said two ways.
const _hindi = {
  0: 'शून्य ज़ीरो जीरो',
  1: 'एक',
  2: 'दो',
  3: 'तीन',
  4: 'चार',
  5: 'पांच पाँच', //
  6: 'छह छः छ छे', 7: 'सात', 8: 'आठ', 9: 'नौ', 10: 'दस', 11: 'ग्यारह',
  12: 'बारह', 13: 'तेरह', 14: 'चौदह', 15: 'पंद्रह पन्द्रह', 16: 'सोलह',
  17: 'सत्रह', 18: 'अठारह अट्ठारह', 19: 'उन्नीस', 20: 'बीस', 21: 'इक्कीस',
  22: 'बाईस बाइस', 23: 'तेईस तेइस', 24: 'चौबीस', 25: 'पच्चीस', 26: 'छब्बीस',
  27: 'सत्ताईस सत्ताइस', 28: 'अट्ठाईस अट्ठाइस अठाईस', 29: 'उनतीस', 30: 'तीस',
  31: 'इकतीस', 32: 'बत्तीस', 33: 'तैंतीस', 34: 'चौंतीस', 35: 'पैंतीस',
  36: 'छत्तीस', 37: 'सैंतीस', 38: 'अड़तीस', 39: 'उनतालीस', 40: 'चालीस',
  41: 'इकतालीस', 42: 'बयालीस', 43: 'तैंतालीस', 44: 'चवालीस', 45: 'पैंतालीस',
  46: 'छियालीस', 47: 'सैंतालीस', 48: 'अड़तालीस', 49: 'उनचास', 50: 'पचास',
  51: 'इक्यावन', 52: 'बावन', 53: 'तिरपन', 54: 'चौवन', 55: 'पचपन',
  56: 'छप्पन', 57: 'सत्तावन', 58: 'अट्ठावन', 59: 'उनसठ', 60: 'साठ',
  61: 'इकसठ', 62: 'बासठ', 63: 'तिरसठ', 64: 'चौंसठ चौसठ', 65: 'पैंसठ',
  66: 'छियासठ', 67: 'सड़सठ', 68: 'अड़सठ', 69: 'उनहत्तर', 70: 'सत्तर',
  71: 'इकहत्तर', 72: 'बहत्तर', 73: 'तिहत्तर', 74: 'चौहत्तर', 75: 'पचहत्तर',
  76: 'छिहत्तर', 77: 'सतहत्तर', 78: 'अठहत्तर', 79: 'उनासी', 80: 'अस्सी',
  81: 'इक्यासी', 82: 'बयासी', 83: 'तिरासी', 84: 'चौरासी', 85: 'पचासी',
  86: 'छियासी', 87: 'सत्तासी', 88: 'अट्ठासी', 89: 'नवासी', 90: 'नब्बे',
  91: 'इक्यानवे', 92: 'बानवे', 93: 'तिरानवे', 94: 'चौरानवे', 95: 'पचानवे',
  96: 'छियानवे', 97: 'सत्तानवे', 98: 'अट्ठानवे', 99: 'निन्यानवे',
};

/// Tamil joins a ten and a one as two words ("இருபத்தி ஒன்னு").
const _tamil = {
  0: 'சைபர் பூஜ்யம் பூஜ்ஜியம் ஜீரோ', 1: 'ஒன்று ஒன்னு ஒண்ணு ஒரு', //
  2: 'இரண்டு ரெண்டு', 3: 'மூன்று மூணு', 4: 'நான்கு நாலு',
  5: 'ஐந்து அஞ்சு', 6: 'ஆறு', 7: 'ஏழு', 8: 'எட்டு', 9: 'ஒன்பது ஒம்போது',
  10: 'பத்து', 11: 'பதினொன்று பதினொன்னு பதினொண்ணு',
  12: 'பன்னிரண்டு பன்னிரெண்டு பன்னெண்டு', 13: 'பதின்மூன்று பதிமூன்று பதிமூணு',
  14: 'பதினான்கு பதினாலு', 15: 'பதினைந்து பதினஞ்சு', 16: 'பதினாறு',
  17: 'பதினேழு', 18: 'பதினெட்டு', 19: 'பத்தொன்பது',
  20: 'இருபது இருபத்தி இருபத்து', 30: 'முப்பது முப்பத்தி முப்பத்து',
  40: 'நாற்பது நாற்பத்தி நாப்பது நாப்பத்தி',
  50: 'ஐம்பது ஐம்பத்தி அம்பது அம்பத்தி', 60: 'அறுபது அறுபத்தி அறுபத்து',
  70: 'எழுபது எழுபத்தி எழுபத்து', 80: 'எண்பது எண்பத்தி எம்பது எம்பத்தி',
  90: 'தொண்ணூறு தொண்ணூற்றி தொண்ணூத்தி',
};

/// The two halves of "இருபத்தெட்டு", as they join.
const _tamilTens = {
  'இருபத்': 20, 'முப்பத்': 30, 'நாற்பத்': 40, 'நாப்பத்': 40, //
  'ஐம்பத்': 50, 'அம்பத்': 50, 'அறுபத்': 60, 'எழுபத்': 70, 'எண்பத்': 80,
  'எம்பத்': 80, 'தொண்ணூற்': 90,
};
const _tamilOnes = {
  1: 'தொன்று தொன்னு தொண்ணு', 2: 'திரண்டு திரெண்டு', 3: 'துமூன்று துமூணு', //
  4: 'துநான்கு துநாலு', 5: 'தைந்து தஞ்சு', 6: 'தாறு', 7: 'தேழு',
  8: 'தெட்டு', 9: 'தொன்பது',
};

/// How a Tamil number begins when it is joined to a hundred or a thousand.
const _tamilJoins = {
  'ஒரா': 1, 'இரா': 2, 'இரண்டா': 2, 'ரெண்டா': 2, 'மூவா': 3, 'மூணா': 3, //
  'மூன்றா': 3, 'நாலா': 4, 'நான்கா': 4, 'ஐயா': 5, 'ஐந்தா': 5, 'அஞ்சா': 5,
  'ஆறா': 6, 'ஏழா': 7, 'எட்டா': 8, 'எண்ணா': 8, 'ஒன்பதா': 9, 'பத்தா': 10,
  'பதினோரா': 11, 'பதினொன்றா': 11, 'பன்னிரண்டா': 12, 'பன்னிரெண்டா': 12,
  'பன்னெண்டா': 12, 'பதின்மூன்றா': 13, 'பதிமூணா': 13, 'பதினாலா': 14,
  'பதினான்கா': 14, 'பதினைந்தா': 15, 'பதினஞ்சா': 15, 'பதினாறா': 16,
  'பதினேழா': 17, 'பதினெட்டா': 18, 'பத்தொன்பதா': 19, 'இருபதா': 20,
  'முப்பதா': 30, 'நாற்பதா': 40, 'நாப்பதா': 40, 'ஐம்பதா': 50, 'அம்பதா': 50,
};
const _tamilHundreds = {
  'நூறு நூற்றி நூத்தி நூற்று': 1,
  'இருநூறு இருநூற்றி இருநூத்தி எரநூறு': 2,
  'முந்நூறு முன்னூறு முநூறு முன்னூத்தி முநூற்றி முந்நூற்றி': 3,
  'நானூறு நானூற்றி நாநூறு நானூத்தி': 4,
  'ஐநூறு ஐநூற்றி ஐநூத்தி ஐந்நூறு': 5,
  'அறுநூறு அறுநூற்றி அறநூறு': 6,
  'எழுநூறு எழுநூற்றி': 7,
  'எண்ணூறு எண்ணூற்றி எட்டுநூறு': 8,
  'தொள்ளாயிரம் தொள்ளாயிரத்து': 9,
};

/// Said in more than one word, longest first.
const _phrases = {
  'வேலை செய்யலை': 'not working', 'வேலை செய்யல': 'not working', //
  'வேலை செய்யவில்லை': 'not working', 'வேலை செய்யாது': 'not working',
  'வேலை செய்து': 'working', 'வேலை செய்யுது': 'working',
  'வேலை செய்கிறது': 'working', 'ஒர்க் ஆகல': 'not working',
  'ஒர்க் ஆகுது': 'working', 'நல்லா இருக்கு': 'good condition',
  'விற்கும் விலை': 'selling price', 'விற்கிற விலை': 'selling price',
  'விக்கிற விலை': 'selling price', 'விற்பனை விலை': 'selling price',
  'வீக்கற விலை': 'selling price', 'டிஸ்ப்ளே இல்லை': 'no display',
  'டிஸ்ப்ளே இல்ல': 'no display', 'எவ்வளவு மொபைல்': 'how many mobile',
  'काम नहीं कर रहा': 'not working', 'काम नहीं कर रही': 'not working',
  'काम नहीं करता': 'not working', 'काम नहीं करती': 'not working',
  'ठीक काम कर रहा': 'working fine', 'काम कर रहा': 'working',
  'काम कर रही': 'working', 'काम करता': 'working', 'सब ठीक': 'all good',
  'बेचने वाले का नाम': 'seller name', 'बेचने वाले का नंबर': 'seller number',
  'बेचने वाले': 'seller', 'बेचने की कीमत': 'selling price',
  'बेचने का दाम': 'selling price', 'साढ़े': 'half more',
  'आए फोन': 'iphone', 'आई फोन': 'iphone', 'जी पे': 'gpay',
  'है क्या': 'available', 'डिस्प्ले नहीं': 'no display',
};

const _words = {
  // Brands and families.
  'samsung': 'சாம்சங் சாம்சுங் சம்சங் सैमसंग सैमसन सेमसंग सैमसुंग',
  'galaxy': 'கேலக்ஸி கேலக்சி गैलेक्सी गेलेक्सी',
  'vivo': 'விவோ வீவோ वीवो विवो', 'oppo': 'ஓப்போ ஒப்போ ஓபோ ओप्पो ओपो',
  'redmi': 'ரெட்மி ரெட்மீ ரெட்மை रेडमी रेडमि',
  'realme': 'ரியல்மி ரியல்மீ रियलमी',
  'xiaomi': 'ஷாவ்மி சியோமி शाओमी', 'poco': 'போகோ போக்கோ पोको',
  'oneplus': 'ஒன்பிளஸ் ஒன்ப்ளஸ் वनप्लस', 'nokia': 'நோக்கியா नोकिया',
  'motorola': 'மோட்டோரோலா மோட்டோ मोटोरोला मोटो', 'apple': 'ஆப்பிள் एप्पल',
  'iphone': 'ஐபோன் ஐஃபோன் आईफोन आइफोन', 'iqoo': 'ஐக்யூ आईक्यू',
  'lava': 'லாவா लावा',
  'tecno': 'டெக்னோ टेक्नो',
  'infinix': 'இன்ஃபினிக்ஸ் इंफिनिक्स',
  'note': 'நோட் நோட்டு नोट',
  'pro': 'ப்ரோ புரோ प्रो',
  'plus': 'பிளஸ் ப்ளஸ் प्लस',
  'max': 'மேக்ஸ் मैक्स', 'lite': 'லைட் लाइट', 'mini': 'மினி मिनी',
  // The letters of a model.
  'a': 'ஏ ए', 'c': 'சி सी', 'e': 'ஈ ई', 'f': 'எஃப் எப் एफ', 'm': 'எம் एम',
  's': 'எஸ் एस', 't': 'டி टी', 'v': 'வி वी', 'x': 'எக்ஸ் एक्स',
  'y': 'ஒய் வொய் வாய் वाय वाई', 'k': 'கே के',
  // Memory and parts.
  'gb': 'ஜிபி ஜீபி டிபி ஜிவி जीबी', 'ram': 'ராம் ரேம் रैम', 'rom': 'ரோம் रोम',
  'storage': 'ஸ்டோரேஜ் ஸ்டோரேஜ் स्टोरेज', 'battery': 'பேட்டரி பாட்டரி बैटरी',
  'percent': 'பர்சன்ட் பர்சென்ட் சதவீதம் परसेंट प्रतिशत',
  'camera': 'கேமரா கேமிரா कैमरा', 'display': 'டிஸ்ப்ளே டிஸ்பிளே डिस्प्ले',
  'screen': 'ஸ்கிரீன் स्क्रीन',
  'speaker': 'ஸ்பீக்கர் स्पीकर',
  'mic': 'மைக் माइक',
  'charging': 'சார்ஜிங் சார்ஜ் चार्जिंग चार्ज', 'imei': 'ஐஎம்இஐ आईएमईआई',
  'warranty': 'வாரண்டி வாரன்டி वारंटी',
  'months': 'மாதம் மாசம் மாதங்கள் महीने महीना',
  'dead': 'டெட் डेड',
  'condition': 'கண்டிஷன் कंडीशन',
  'good': 'நல்லா நல்ல ठीक अच्छा',
  'all': 'எல்லாம் எல்லாமே सब',
  // Money.
  'thousand': 'ஆயிரம் ஆயிரத்து हजार', 'hundred': 'सौ', 'lakh': 'லட்சம் लाख',
  'price': 'விலை कीमत दाम', 'selling': 'விற்க விற்பனை बेचना',
  'paid':
      'கொடுத்தேன் கொடுத்தாச்சு குடுத்தேன் கொடுத்தோம் முன்பணம் दिया दिए दिये',
  'owe': 'பாக்கி बाकी',
  'full': 'முழுசும் முழுவதும் पूरा',
  'cash': 'பணம் கேஷ் नकद कैश',
  'upi': 'யுபிஐ यूपीआई', 'gpay': 'ஜிபே ஜீபே जीपे', 'card': 'கார்டு कार्ड',
  'bought': 'வாங்கினேன் வாங்கினோம் வாங்குனேன் खरीदा',
  'buy': 'வாங்கணும் வாங்க खरीदना',
  // People.
  'name': 'பெயர் பேர் பேரு नाम', 'number': 'நம்பர் எண் नंबर',
  'seller': 'விக்கிறவர் விற்பவர் விற்கிறவர் விக்கறவர்',
  'customer': 'கஸ்டமர் कस्टमर',
  // Colours.
  'colour': 'கலர் நிறம் कलर रंग', 'black': 'கருப்பு பிளாக் ப்ளாக் काला ब्लैक',
  'white': 'வெள்ளை ஒயிட் வொய்ட் सफेद व्हाइट',
  'blue': 'நீலம் ப்ளூ புளூ नीला ब्लू',
  'green': 'பச்சை கிரீன் हरा ग्रीन', 'red': 'சிவப்பு ரெட் लाल रेड',
  'gold': 'கோல்டு தங்கம் गोल्ड सुनहरा',
  'silver': 'சில்வர் सिल्वर',
  'grey': 'கிரே ग्रे',
  'purple': 'பர்பிள் ஊதா पर्पल बैंगनी', 'pink': 'பிங்க் गुलाबी पिंक',
  // Answers.
  'yes': 'ஆமா ஆமாம் சரி ஓகே हाँ हां ओके', 'no': 'இல்லை இல்ல வேண்டாம் नहीं',
  'skip': 'தவிர் அப்புறம் ஸ்கிப் बाद स्किप छोड़ो',
  'change': 'மாத்து மாற்று மாற்ற மாத்தணும் மாத்தனும் बदलो बदलना करो बदल',
  // Questions.
  'today': 'இன்று இன்னைக்கு இன்னிக்கு आज', 'yesterday': 'நேற்று நேத்து कल',
  'how many': 'எத்தனை कितने कितना कितनी',
  'mobile': 'மொபைல் போன் ஃபோன் मोबाइल फोन',
  'came': 'வந்துச்சு வந்தது வந்திருக்கு வந்துருக்கு आए आया आये',
  'sold': 'வித்தது விற்றது வித்துச்சு बिके बिका बिक',
  'repairs': 'ரிப்பேர் சர்வீஸ் ரிப்பேரு रिपेयर सर्विस',
  'available': 'இருக்கா இருக்கிறதா இருக்குமா मिलेगा',
  'find': 'தேடு தேடுங்க கண்டுபிடி खोजो ढूंढो ढूँढो',
};

/// Both the word said and the words in the lists: without the dot below a
/// Hindi letter, and with one kind of nasal sign, which are written either way.
String _plain(String w) => w
    .replaceAll('\u093c', '')
    .replaceAll('\u0958', 'क')
    .replaceAll('\u0959', 'ख')
    .replaceAll('\u095a', 'ग')
    .replaceAll('\u095b', 'ज')
    .replaceAll('\u095c', 'ड')
    .replaceAll('\u095d', 'ढ')
    .replaceAll('\u095e', 'फ')
    .replaceAll('\u0901', '\u0902')
    .replaceAll('\u200c', '')
    .replaceAll('\u200d', '');

final Map<String, String> _known = () {
  final out = <String, String>{};
  void put(String forms, String english) {
    for (final f in forms.split(' ')) {
      out.putIfAbsent(_plain(f), () => english);
    }
  }

  for (final e in _words.entries) {
    put(e.value, e.key);
  }
  for (final e in {..._hindi}.entries) {
    put(e.value, _spoken(e.key));
  }
  for (final e in _tamil.entries) {
    put(e.value, _spoken(e.key));
  }
  // "இருபத்தெட்டு": a ten and a one said as one word.
  for (final ten in _tamilTens.entries) {
    for (final one in _tamilOnes.entries) {
      for (final o in one.value.split(' ')) {
        put('${ten.key}$o', _spoken(ten.value + one.key));
      }
    }
  }
  for (final e in _tamilHundreds.entries) {
    put(e.key, '${_spoken(e.value)} hundred');
  }
  for (final e in _tamilJoins.entries) {
    put('${e.key}யிரம் ${e.key}யிரத்து', '${_spoken(e.value)} thousand');
  }
  return out;
}();

final _native = RegExp('[\u0900-\u097f\u0b80-\u0bff]');

String? _word(String w) {
  final exact = _known[w];
  if (exact != null) return exact;
  // "ஐநூறுக்கு", "குமாருக்கு": for so much, to somebody.
  for (final end in const ['க்கு', 'வுக்கு', 'ல', 'யில்', 'இல்']) {
    if (w.length > end.length + 2 && w.endsWith(end)) {
      final stem = _known[w.substring(0, w.length - end.length)];
      if (stem != null) return stem;
    }
  }
  // Written a letter off, as an engine does. Short words mean too many
  // things to guess.
  if (w.length < 6) return null;
  for (final e in _known.entries) {
    if (e.key.length >= 6 &&
        e.key[0] == w[0] &&
        lettersApart(w, e.key, cap: 1) == 1) {
      return e.value;
    }
  }
  return null;
}

/// [text] with its Tamil and Hindi words in English where a form or a
/// question needs them. English text comes back as it was.
String fromNative(String text) {
  if (!_native.hasMatch(text)) return text;
  var s = ' ${_plain(text).replaceAll(RegExp(r'\s+'), ' ').trim()} ';
  s = s.replaceAllMapped(RegExp(r'([,.?!।])'), (m) => ' ${m[1]} ');
  s = s.replaceAll('।', ',');
  for (final e in _phrases.entries) {
    s = s.replaceAll(' ${_plain(e.key)} ', ' ${e.value} ');
  }
  // After "name", what follows is the name, whatever else it could mean.
  final out = <String>[];
  for (final w in s.trim().split(RegExp(r'\s+'))) {
    final word = _native.hasMatch(w)
        ? (out.isNotEmpty && out.last.endsWith('name') ? _known[w] : _word(w))
        : null;
    out.add(word ?? w);
  }
  s = out.join(' ');
  // Six and a half thousand: "साढ़े छह हजार".
  s = s.replaceAllMapped(
    RegExp(r'half more (\w+(?: \w+)?) (thousand|hundred|lakh)'),
    (m) => m[2] == 'thousand'
        ? '${m[1]} thousand five hundred'
        : '${m[1]}.5 ${m[2]}',
  );
  // The wish stands last in both: "colour blue change".
  if (RegExp(r' change[ ,.]*$').hasMatch(s)) {
    s = 'change ${s.replaceFirst(RegExp(r' change[ ,.]*$'), '')}';
  }
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}
