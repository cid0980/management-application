/// THE APP'S OWN RULE MESSAGES, IN THE SHOP'S LANGUAGE
///
/// Validation errors and refusals are written once, in English, next to the
/// rule they come from (`lib/domain/…`), because that is where they are
/// tested. This translates them on their way to the screen: [ruleText] looks
/// the English up and returns Tamil or Hindi when the shop works in one.
///
/// A message with a number or a name in it ("An IMEI is 14 to 16 digits; this
/// is 12") is not in the table and is shown as written — see the test that
/// lists which ones.
library;

import 'package:flutter/widgets.dart';

const Map<String, (String, String)> kRuleTranslations = {
  // Without internet (data/offline_write.dart, data/shop_photos.dart,
  // domain/customers/wallet.dart).
  'This payment clears what is owed, so it needs internet. '
      'Take it when the phone is back online, or take part of it now.': (
    'இந்தப் பணம் நிலுவையை முழுவதும் தீர்க்கிறது, அதனால் இணையம் தேவை. '
        'போன் மீண்டும் இணையத்தில் வந்ததும் பெறுங்கள், அல்லது இப்போது ஒரு பகுதியை மட்டும் பெறுங்கள்.',
    'यह भुगतान पूरा बकाया चुका देता है, इसलिए इसके लिए इंटरनेट चाहिए। '
        'फ़ोन के फिर ऑनलाइन होने पर लें, या अभी इसका कुछ हिस्सा लें।',
  ),
  'Paying a staff reward needs internet, so it is not paid twice. '
      'Try again when the phone is back online.': (
    'இருமுறை கொடுக்காமல் இருக்க, ஊழியர் வெகுமதி கொடுக்க இணையம் தேவை. '
        'போன் மீண்டும் இணையத்தில் வந்ததும் முயற்சிக்கவும்.',
    'स्टाफ का इनाम दो बार न दिया जाए, इसलिए इसे देने के लिए इंटरनेट चाहिए। '
        'फ़ोन के फिर ऑनलाइन होने पर कोशिश करें।',
  ),
  'Selling stock needs internet, so two phones cannot sell the same item. '
      'Try again when the phone is back online.': (
    'ஒரே பொருளை இரண்டு போன்கள் விற்காமல் இருக்க, விற்பனைக்கு இணையம் தேவை. '
        'போன் மீண்டும் இணையத்தில் வந்ததும் முயற்சிக்கவும்.',
    'स्टॉक बेचने के लिए इंटरनेट चाहिए, ताकि दो फ़ोन एक ही चीज़ न बेच दें। '
        'फ़ोन के फिर ऑनलाइन होने पर कोशिश करें।',
  ),
  'This phone has no label numbers kept for printing offline. '
      'Try again when the phone is back online.': (
    'இணையம் இல்லாமல் அச்சிட இந்த போனில் லேபிள் எண்கள் இல்லை. '
        'போன் மீண்டும் இணையத்தில் வந்ததும் முயற்சிக்கவும்.',
    'बिना इंटरनेट छापने के लिए इस फ़ोन में लेबल नंबर नहीं बचे हैं। '
        'फ़ोन के फिर ऑनलाइन होने पर कोशिश करें।',
  ),
  "Money from the customer's wallet needs internet. "
      'Try again when the phone is back online.': (
    'வாடிக்கையாளரின் வாலட்டிலிருந்து பணம் எடுக்க இணையம் தேவை. '
        'போன் மீண்டும் இணையத்தில் வந்ததும் முயற்சிக்கவும்.',
    'ग्राहक के वॉलेट से पैसे लेने के लिए इंटरनेट चाहिए। '
        'फ़ोन के फिर ऑनलाइन होने पर कोशिश करें।',
  ),
  'This photo is still on the phone that took it. '
      'It shows here once that phone is online.': (
    'இந்தப் புகைப்படம் அதை எடுத்த போனில் இன்னும் உள்ளது. '
        'அந்த போன் இணையத்தில் வந்ததும் இங்கே தெரியும்.',
    'यह फ़ोटो अभी उसी फ़ोन में है जिससे ली गई थी। '
        'वह फ़ोन ऑनलाइन होते ही यहाँ दिखेगी।',
  ),
  'An Aadhaar number is exactly 12 digits': (
    'ஆதார் எண் சரியாக 12 இலக்கங்கள்',
    'आधार नंबर ठीक 12 अंकों का होता है',
  ),
  'A PAN is 5 letters, 4 digits, 1 letter (like ABCDE1234F)': (
    'PAN என்பது 5 எழுத்துகள், 4 எண்கள், 1 எழுத்து (ABCDE1234F போல)',
    'PAN में 5 अक्षर, 4 अंक, 1 अक्षर होते हैं (जैसे ABCDE1234F)',
  ),
  'This ID number is 6 to 20 letters and digits': (
    'இந்த அடையாள எண் 6 முதல் 20 எழுத்துகள் மற்றும் எண்கள்',
    'यह पहचान नंबर 6 से 20 अक्षर और अंक का होता है',
  ),
  'The most they will pay cannot be less than the budget': (
    'அதிகபட்ச தொகை பட்ஜெட்டை விடக் குறைவாக இருக்க முடியாது',
    'अधिकतम रकम बजट से कम नहीं हो सकती',
  ),
  'That is the same number as above': (
    'இது மேலே உள்ள அதே எண்',
    'यह ऊपर वाला ही नंबर है',
  ),
  'The down payment cannot be more than the bill': (
    'முன்பணம் பில்லை விட அதிகமாக இருக்க முடியாது',
    'डाउन पेमेंट बिल से ज़्यादा नहीं हो सकता',
  ),
  'This IMEI\'s check digit does not add up — check it': (
    'இந்த IMEI-யின் கடைசி சரிபார்ப்பு எண் பொருந்தவில்லை — சரிபார்க்கவும்',
    'इस IMEI का आख़िरी जाँच अंक मेल नहीं खाता — जाँच लें',
  ),
  'That call-back time has already passed': (
    'அந்த திரும்ப அழைக்கும் நேரம் ஏற்கனவே கடந்துவிட்டது',
    'वापस कॉल का वह समय निकल चुका है',
  ),
  'Say how much was paid each way': (
    'ஒவ்வொரு வழியிலும் எவ்வளவு கொடுத்தீர்கள் என்று சொல்லவும்',
    'हर तरीक़े से कितना दिया, वह लिखें',
  ),
  "Type the code, or tick that the customer won't say": (
    'குறியீட்டைத் தட்டச்சு செய்யவும், அல்லது வாடிக்கையாளர் சொல்லவில்லை என்பதை டிக் செய்யவும்',
    'कोड लिखें, या टिक करें कि ग्राहक नहीं बताएगा',
  ),
  "Type the IMEI, or tick that it can't be read": (
    'IMEI-ஐத் தட்டச்சு செய்யவும், அல்லது படிக்க முடியவில்லை என்பதை டிக் செய்யவும்',
    'IMEI लिखें, या टिक करें कि पढ़ा नहीं जा सकता',
  ),
  'Add at least one photo of the phone': (
    'போனின் ஒரு படமாவது சேர்க்கவும்',
    'फ़ोन की कम से कम एक फ़ोटो जोड़ें',
  ),
  'Pick how the advance was paid': (
    'முன்பணம் எப்படிச் செலுத்தப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்',
    'अग्रिम कैसे दिया गया, यह चुनें',
  ),
  'Pick how the money went back': (
    'பணம் எப்படித் திருப்பித் தரப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்',
    'पैसा कैसे वापस दिया गया, यह चुनें',
  ),
  'Pick which card the advance was paid by': (
    'முன்பணம் எந்த கார்டில் செலுத்தப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்',
    'अग्रिम किस कार्ड से दिया गया, यह चुनें',
  ),
  'Type what the outside person charges, or tick Not known yet': (
    'வெளி நபர் வாங்குவதைத் தட்டச்சு செய்யவும், அல்லது இன்னும் தெரியாது என்பதை டிக் செய்யவும்',
    'बाहर वाला कितना लेगा, यह लिखें, या अभी पता नहीं पर टिक करें',
  ),
  'Type how much was paid now': (
    'இப்போது எவ்வளவு கொடுக்கப்பட்டது என்பதைத் தட்டச்சு செய்யவும்',
    'अभी कितना दिया, यह लिखें',
  ),
  'Pick how the seller was paid': (
    'விற்பவருக்கு எப்படிப் பணம் கொடுக்கப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்',
    'बेचने वाले को भुगतान कैसे हुआ, यह चुनें',
  ),
  "Add the seller's ID, or tap Seller has no ID": (
    'விற்பவரின் அடையாள அட்டையைச் சேர்க்கவும், அல்லது அடையாள அட்டை இல்லை என்பதைத் தட்டவும்',
    'बेचने वाले की आईडी जोड़ें, या बेचने वाले के पास आईडी नहीं दबाएँ',
  ),
  'Paid now cannot be more than the price': (
    'இப்போது கொடுத்தது விலையை விட அதிகமாக இருக்க முடியாது',
    'अभी दिया कीमत से ज़्यादा नहीं हो सकता',
  ),
  'The refund cannot be less than zero': (
    'திருப்பித் தருவது பூஜ்ஜியத்தை விடக் குறைவாக இருக்க முடியாது',
    'वापसी शून्य से कम नहीं हो सकती',
  ),
  'Battery health is 1 to 100%': (
    'பேட்டரி நிலை 1 முதல் 100% வரை',
    'बैटरी हेल्थ 1 से 100% तक',
  ),
  'The discount cannot be more than the line': (
    'தள்ளுபடி அந்த வரியின் தொகையை விட அதிகமாக இருக்க முடியாது',
    'छूट उस लाइन की रकम से ज़्यादा नहीं हो सकती',
  ),
  'A pattern joins at least 4 dots — draw it again': (
    'பேட்டர்ன் குறைந்தது 4 புள்ளிகளை இணைக்கும் — மீண்டும் வரையுங்கள்',
    'पैटर्न में कम से कम 4 बिंदु जुड़ते हैं — फिर से बनाएँ',
  ),
  "This shop has used this month's photos. Ask the app's owner to raise the limit.":
      (
        'இந்தக் கடை இந்த மாதத்திற்கான படங்களை முடித்துவிட்டது. வரம்பை உயர்த்த ஆப் உரிமையாளரிடம் கேளுங்கள்.',
        'इस दुकान ने इस महीने की फ़ोटो पूरी कर ली हैं। सीमा बढ़ाने के लिए ऐप के मालिक से कहें।',
      ),
  'The photo is too big. Try again.': (
    'படம் மிகப் பெரியது. மீண்டும் முயற்சிக்கவும்.',
    'फ़ोटो बहुत बड़ी है। फिर कोशिश करें।',
  ),
  'Give the customer an estimate': (
    'வாடிக்கையாளருக்கு ஒரு மதிப்பீட்டுத் தொகையைச் சொல்லுங்கள்',
    'ग्राहक को अनुमानित कीमत बताएँ',
  ),
  "No internet connection. Check the shop's internet and try again.": (
    'இணைய இணைப்பு இல்லை. கடையின் இணையத்தைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.',
    'इंटरनेट कनेक्शन नहीं है। दुकान का इंटरनेट जाँचें और फिर कोशिश करें।',
  ),
  'Not allowed. Ask the shop owner to check your access.': (
    'அனுமதி இல்லை. உங்கள் அணுகலைச் சரிபார்க்க கடை உரிமையாளரிடம் கேளுங்கள்.',
    'अनुमति नहीं है। दुकान मालिक से अपनी पहुँच जाँचने को कहें।',
  ),
  'Please sign in again.': (
    'மீண்டும் உள்நுழையவும்.',
    'कृपया फिर से साइन इन करें।',
  ),
  'Too many tries. Wait a minute and try again.': (
    'பல முறை முயற்சித்தீர்கள். ஒரு நிமிடம் காத்திருந்து மீண்டும் முயற்சிக்கவும்.',
    'बहुत बार कोशिश हुई। एक मिनट रुककर फिर कोशिश करें।',
  ),
  'Somebody else changed this at the same moment. Try again.': (
    'இதே நேரத்தில் வேறொருவர் இதை மாற்றினார். மீண்டும் முயற்சிக்கவும்.',
    'इसी समय किसी और ने इसे बदला। फिर कोशिश करें।',
  ),
  'It is not there any more. It may have been removed.': (
    'இது இப்போது இல்லை. நீக்கப்பட்டிருக்கலாம்.',
    'यह अब नहीं है। शायद हटा दिया गया।',
  ),
  'Something went wrong. Please try again.': (
    'ஏதோ தவறு நடந்தது. மீண்டும் முயற்சிக்கவும்.',
    'कुछ गलत हुआ। फिर कोशिश करें।',
  ),
  'That account has been disabled': (
    'அந்தக் கணக்கு முடக்கப்பட்டுள்ளது',
    'वह खाता बंद कर दिया गया है',
  ),
  'No account with that email — sign up instead': (
    'அந்த மின்னஞ்சலில் கணக்கு இல்லை — புதிய கணக்கை உருவாக்கவும்',
    'उस ईमेल से कोई खाता नहीं — नया खाता बनाएँ',
  ),
  'Wrong password': ('தவறான கடவுச்சொல்', 'गलत पासवर्ड'),
  'That email and password do not match an account': (
    'அந்த மின்னஞ்சலும் கடவுச்சொல்லும் எந்தக் கணக்குடனும் பொருந்தவில்லை',
    'यह ईमेल और पासवर्ड किसी खाते से मेल नहीं खाते',
  ),
  'There is already an account with that email': (
    'அந்த மின்னஞ்சலில் ஏற்கனவே ஒரு கணக்கு உள்ளது',
    'उस ईमेल से पहले से एक खाता है',
  ),
  'That password is too short — use at least six characters': (
    'கடவுச்சொல் மிகச் சிறியது — குறைந்தது ஆறு எழுத்துகள் தேவை',
    'पासवर्ड बहुत छोटा है — कम से कम छह अक्षर रखें',
  ),
  "Could not reach the server. Check the shop's internet.": (
    'சர்வரை அடைய முடியவில்லை. கடையின் இணையத்தைச் சரிபார்க்கவும்.',
    'सर्वर तक नहीं पहुँच सके। दुकान का इंटरनेट जाँचें।',
  ),
  'Enter your email': ('உங்கள் மின்னஞ்சலை உள்ளிடவும்', 'अपना ईमेल डालें'),
  'Enter your password': (
    'உங்கள் கடவுச்சொல்லை உள்ளிடவும்',
    'अपना पासवर्ड डालें',
  ),
  'Something went wrong. Check the email and password.': (
    'ஏதோ தவறு நடந்தது. மின்னஞ்சலையும் கடவுச்சொல்லையும் சரிபார்க்கவும்.',
    'कुछ गलत हुआ। ईमेल और पासवर्ड जाँचें।',
  ),
  'Fill in every field': ('எல்லாப் புலங்களையும் நிரப்பவும்', 'हर खाना भरें'),
  'Google sign-in is not switched on for this app yet': (
    'இந்தச் செயலிக்கு Google உள்நுழைவு இன்னும் இயக்கப்படவில்லை',
    'इस ऐप के लिए Google साइन-इन अभी चालू नहीं है',
  ),
  'That email already has an account with a password — sign in with the password':
      (
        'அந்த மின்னஞ்சலுக்குக் கடவுச்சொல்லுடன் கணக்கு உள்ளது — கடவுச்சொல்லால் உள்நுழையவும்',
        'उस ईमेल का पासवर्ड वाला खाता पहले से है — पासवर्ड से साइन इन करें',
      ),
  'Google sign-in did not finish. Try again.': (
    'Google உள்நுழைவு முடியவில்லை. மீண்டும் முயலவும்.',
    'Google साइन-इन पूरा नहीं हुआ। फिर से कोशिश करें।',
  ),
  'Email sign-in is not switched on for this app yet': (
    'இந்த ஆப்பிற்கு மின்னஞ்சல் உள்நுழைவு இன்னும் இயக்கப்படவில்லை',
    'इस ऐप के लिए ईमेल साइन-इन अभी चालू नहीं है',
  ),
  'Could not create the account. Check the email and password, then try again.':
      (
        'கணக்கை உருவாக்க முடியவில்லை. மின்னஞ்சலையும் கடவுச்சொல்லையும் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.',
        'खाता नहीं बना। ईमेल और पासवर्ड जाँचकर फिर कोशिश करें।',
      ),
  'Could not sign in. Check the email and password, then try again.': (
    'உள்நுழைய முடியவில்லை. மின்னஞ்சலையும் கடவுச்சொல்லையும் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.',
    'साइन इन नहीं हुआ। ईमेल और पासवर्ड जाँचकर फिर कोशिश करें।',
  ),
  'Nothing on the bill yet': (
    'பில்லில் இன்னும் எதுவும் இல்லை',
    'बिल में अभी कुछ नहीं',
  ),
  'A customer is needed — pick one or add them': (
    'வாடிக்கையாளர் தேவை — ஒருவரைத் தேர்வுசெய்யவும் அல்லது சேர்க்கவும்',
    'ग्राहक चाहिए — किसी को चुनें या जोड़ें',
  ),
  'A line needs saying what it is': (
    'ஒவ்வொரு வரியிலும் அது என்ன என்று குறிப்பிட வேண்டும்',
    'हर लाइन में लिखें कि वह क्या है',
  ),
  'A line cannot have a negative price': (
    'ஒரு வரியின் விலை எதிர்மறையாக இருக்க முடியாது',
    'किसी लाइन का दाम माइनस में नहीं हो सकता',
  ),
  'A discount is larger than its line — it has been capped at the line total': (
    'தள்ளுபடி வரியை விடப் பெரியது — வரி மொத்தத்துக்குக் குறைக்கப்பட்டது',
    'छूट लाइन से ज़्यादा है — लाइन के कुल तक सीमित की गई',
  ),
  'An amount paid cannot be negative': (
    'செலுத்திய தொகை எதிர்மறையாக இருக்க முடியாது',
    'दी गई रकम माइनस में नहीं हो सकती',
  ),
  'Say why it is going back unrepaired': (
    'பழுது பார்க்காமல் ஏன் திருப்பப்படுகிறது என்று சொல்லவும்',
    'बिना ठीक किए क्यों लौटाया जा रहा है, बताएँ',
  ),
  'This bill was cancelled. Make a new one.': (
    'இந்த பில் ரத்து செய்யப்பட்டது. புதிய பில் போடவும்.',
    'यह बिल रद्द हो चुका है। नया बिल बनाएँ।',
  ),
  'Say why the bill is cancelled': (
    'பில் ஏன் ரத்து செய்யப்படுகிறது என்று சொல்லவும்',
    'बिल क्यों रद्द हो रहा है, बताएँ',
  ),
  'No phone has this much RAM. Check the number': (
    'இவ்வளவு RAM எந்த போனிலும் இல்லை. எண்ணைச் சரிபார்க்கவும்',
    'इतनी RAM किसी फ़ोन में नहीं होती. नंबर जाँचें',
  ),
  'No phone has this storage. Check the number': (
    'இந்த சேமிப்பு அளவு எந்த போனிலும் இல்லை. எண்ணைச் சரிபார்க்கவும்',
    'इतना स्टोरेज किसी फ़ोन में नहीं होता. नंबर जाँचें',
  ),
  'Write RAM as the box does, like 8GB': (
    'பெட்டியில் உள்ளபடி RAM எழுதவும், எ.கா. 8GB',
    'RAM डिब्बे जैसा लिखें, जैसे 8GB',
  ),
  'Write storage as the box does, like 128GB or 1TB': (
    'பெட்டியில் உள்ளபடி சேமிப்பை எழுதவும், எ.கா. 128GB அல்லது 1TB',
    'स्टोरेज डिब्बे जैसा लिखें, जैसे 128GB या 1TB',
  ),
  'Battery health is 0 to 100%': (
    'பேட்டரி நிலை 0 முதல் 100% வரை',
    'बैटरी हेल्थ 0 से 100% तक होती है',
  ),
  'This IMEI\'s check digit does not add up — re-scan it': (
    'இந்த IMEI-யின் சரிபார்ப்பு இலக்கம் பொருந்தவில்லை — மீண்டும் ஸ்கேன் செய்யவும்',
    'इस IMEI का चेक अंक नहीं मिलता — फिर से स्कैन करें',
  ),
  'This IMEI is already on a phone in stock': (
    'இந்த IMEI ஏற்கனவே கையிருப்பில் உள்ள ஒரு போனில் உள்ளது',
    'यह IMEI पहले से स्टॉक के एक फ़ोन पर है',
  ),
  'More from the wallet than the whole bill': (
    'முழு பில்லை விட வாலட்டிலிருந்து அதிகம்',
    'पूरे बिल से ज़्यादा वॉलेट से',
  ),
  'The wallet and the advance come to more than the bill': (
    'வாலட்டும் முன்பணமும் சேர்ந்து பில்லை விட அதிகம்',
    'वॉलेट और अग्रिम मिलकर बिल से ज़्यादा हैं',
  ),
  'The wallet and the old phone come to more than the bill': (
    'வாலட்டும் பழைய போனும் சேர்ந்து பில்லை விட அதிகம்',
    'वॉलेट और पुराना फ़ोन मिलकर बिल से ज़्यादा हैं',
  ),
  'The old phone is not in the shop any more, so it cannot be given back': (
    'பழைய போன் இப்போது கடையில் இல்லை, அதனால் திருப்பித் தர முடியாது',
    'पुराना फ़ोन अब दुकान में नहीं है, इसलिए वापस नहीं दिया जा सकता',
  ),
  'A repair on this bill is gone': (
    'இந்த பில்லில் உள்ள ஒரு பழுது இப்போது இல்லை',
    'इस बिल की एक मरम्मत अब नहीं है',
  ),
  'A phone number is needed — it is how the shop finds them': (
    'போன் எண் தேவை — கடை அவர்களைக் கண்டுபிடிப்பது அதன் மூலமே',
    'फ़ोन नंबर चाहिए — दुकान इसी से उन्हें ढूँढती है',
  ),
  'That is not a ten-digit mobile number': (
    'அது பத்து இலக்க மொபைல் எண் அல்ல',
    'यह दस अंकों का मोबाइल नंबर नहीं है',
  ),
  'Both numbers are the same': (
    'இரண்டு எண்களும் ஒன்றே',
    'दोनों नंबर एक ही हैं',
  ),
  'That is not an email address': (
    'அது மின்னஞ்சல் முகவரி அல்ல',
    'यह ईमेल पता नहीं है',
  ),
  'Brand is needed': ('பிராண்ட் தேவை', 'ब्रांड चाहिए'),
  'Model is needed': ('மாடல் தேவை', 'मॉडल चाहिए'),
  'Say whether the phone works': (
    'போன் வேலை செய்கிறதா என்று சொல்லுங்கள்',
    'बताएँ कि फ़ोन काम करता है या नहीं',
  ),
  'RAM is needed': ('RAM தேவை', 'RAM चाहिए'),
  'Storage (ROM) is needed': ('ஸ்டோரேஜ் (ROM) தேவை', 'स्टोरेज (ROM) चाहिए'),
  'The serial number is needed for an iPhone': (
    'ஐபோனுக்கு சீரியல் எண் தேவை',
    'आईफ़ोन के लिए सीरियल नंबर चाहिए',
  ),
  'IMEI is needed — take it off the phone, not the box': (
    'IMEI தேவை — பெட்டியிலிருந்து அல்ல, போனிலிருந்து எடுக்கவும்',
    'IMEI चाहिए — डिब्बे से नहीं, फ़ोन से लें',
  ),
  'Check digit does not add up — worth re-scanning': (
    'சரிபார்ப்பு இலக்கம் பொருந்தவில்லை — மீண்டும் ஸ்கேன் செய்வது நல்லது',
    'चेक अंक मेल नहीं खाता — दोबारा स्कैन करें',
  ),
  'An IMEI is 14 to 16 digits': (
    'IMEI 14 முதல் 16 இலக்கங்கள்',
    'IMEI 14 से 16 अंकों का होता है',
  ),
  'The two IMEIs are the same number': (
    'இரண்டு IMEI-களும் ஒரே எண்',
    'दोनों IMEI एक ही नंबर हैं',
  ),
  'What was paid for it is needed': (
    'அதற்குச் செலுத்திய தொகை தேவை',
    'इसके लिए दी गई रकम चाहिए',
  ),
  'A selling price cannot be negative': (
    'விற்பனை விலை எதிர்மறையாக இருக்க முடியாது',
    'बिक्री दाम माइनस में नहीं हो सकता',
  ),
  'The selling price is needed': ('விற்பனை விலை தேவை', 'बिक्री दाम चाहिए'),
  'The purchase date is needed': ('வாங்கிய தேதி தேவை', 'खरीद की तारीख चाहिए'),
  'A front view of the device is needed': (
    'சாதனத்தின் முன்பக்கப் படம் தேவை',
    'डिवाइस की सामने की फ़ोटो चाहिए',
  ),
  'The seller\'s name is needed for the declaration': (
    'அறிவிப்புக்கு விற்பவரின் பெயர் தேவை',
    'घोषणा के लिए बेचने वाले का नाम चाहिए',
  ),
  'The seller\'s phone number is needed': (
    'விற்பவரின் போன் எண் தேவை',
    'बेचने वाले का फ़ोन नंबर चाहिए',
  ),
  'A repair cannot cost a negative amount': (
    'பழுதுபார்ப்புச் செலவு எதிர்மறையாக இருக்க முடியாது',
    'मरम्मत का खर्च माइनस में नहीं हो सकता',
  ),
  'A costed repair needs saying what it was': (
    'செலவிட்ட பழுதுபார்ப்பு என்ன என்று குறிப்பிட வேண்டும்',
    'जिस मरम्मत का खर्च है, वह क्या थी लिखें',
  ),
  'The seller has to sign the declaration': (
    'விற்பவர் அறிவிப்பில் கையெழுத்திட வேண்டும்',
    'बेचने वाले को घोषणा पर दस्तख़त करने होंगे',
  ),
  'An ID proof reference is needed to print': (
    'அச்சிட அடையாளச் சான்று குறிப்பு தேவை',
    'प्रिंट के लिए पहचान पत्र का नंबर चाहिए',
  ),
  'Add the seller\'s ID: its number, or photos of both sides': (
    'விற்பவரின் அடையாள அட்டையைச் சேர்க்கவும்: எண், அல்லது இரு பக்கப் படங்கள்',
    'बेचने वाले की ID जोड़ें: उसका नंबर, या दोनों तरफ़ की फ़ोटो',
  ),
  'The shop\'s name is needed — it goes on every bill': (
    'கடையின் பெயர் தேவை — அது எல்லா பில்களிலும் வரும்',
    'दुकान का नाम चाहिए — यह हर बिल पर आता है',
  ),
  'That is too short to be a shop name': (
    'கடைப் பெயருக்கு அது மிகவும் சிறியது',
    'दुकान के नाम के लिए यह बहुत छोटा है',
  ),
  'No phone number, so bills will not carry one': (
    'போன் எண் இல்லை, எனவே பில்களில் அது வராது',
    'फ़ोन नंबर नहीं, इसलिए बिल पर नहीं आएगा',
  ),
  'No IMEI — take it off the phone if it powers on, not the box': (
    'IMEI இல்லை — போன் ஆன் ஆனால் பெட்டியிலிருந்து அல்ல, போனிலிருந்து எடுக்கவும்',
    'IMEI नहीं — फ़ोन चालू हो तो डिब्बे से नहीं, फ़ोन से लें',
  ),
  'Say what is wrong with it — at least one complaint': (
    'என்ன பிரச்சனை என்று சொல்லுங்கள் — குறைந்தது ஒரு புகார்',
    'क्या खराबी है बताएँ — कम से कम एक शिकायत',
  ),
  'A phone cannot come in on a day still to come': (
    'இன்னும் வராத நாளில் போன் வர முடியாது',
    'आने वाले दिन में फ़ोन नहीं आ सकता',
  ),
  'The promised date is before the device came in': (
    'வாக்களித்த தேதி சாதனம் வந்த தேதிக்கு முன்பு உள்ளது',
    'वादे की तारीख डिवाइस आने से पहले की है',
  ),
  'When the device came in is needed': (
    'சாதனம் எப்போது வந்தது என்பது தேவை',
    'डिवाइस कब आया, यह चाहिए',
  ),
  'What the customer was promised is needed': (
    'வாடிக்கையாளருக்கு வாக்களித்தது தேவை',
    'ग्राहक से किया वादा चाहिए',
  ),
  'An estimate cannot be negative': (
    'மதிப்பீடு எதிர்மறையாக இருக்க முடியாது',
    'अनुमान माइनस में नहीं हो सकता',
  ),
  'An advance cannot be negative': (
    'முன்பணம் எதிர்மறையாக இருக்க முடியாது',
    'अग्रिम माइनस में नहीं हो सकता',
  ),
  'Enter the outside labour cost first': (
    'முதலில் வெளி வேலைக்கான செலவை உள்ளிடவும்',
    'पहले बाहरी काम की लागत भरें',
  ),
  'Nothing is owed for the outside labour': (
    'வெளி வேலைக்கு எதுவும் தர வேண்டியதில்லை',
    'बाहरी काम का कुछ भी बाकी नहीं है',
  ),
  'A cost cannot be negative': (
    'செலவு எதிர்மறையாக இருக்க முடியாது',
    'खर्च माइनस में नहीं हो सकता',
  ),
  'No estimate given — the customer has not been quoted': (
    'மதிப்பீடு கொடுக்கப்படவில்லை — வாடிக்கையாளருக்கு விலை சொல்லப்படவில்லை',
    'अनुमान नहीं दिया — ग्राहक को दाम नहीं बताया गया',
  ),
  'Nobody is on this job yet': (
    'இந்த வேலையில் இன்னும் யாரும் இல்லை',
    'इस काम पर अभी कोई नहीं है',
  ),
  'That part is not on this job any more': (
    'அந்த பாகம் இப்போது இந்த வேலையில் இல்லை',
    'वह पुर्ज़ा अब इस काम पर नहीं है',
  ),
  'This order has already been handed back': (
    'இந்த ஆர்டர் ஏற்கனவே திருப்பிக் கொடுக்கப்பட்டது',
    'यह ऑर्डर पहले ही लौटाया जा चुका है',
  ),
  'Every pre-delivery check has to be ticked before the phone goes back': (
    'போன் திரும்பும் முன் ஒவ்வொரு சரிபார்ப்பும் டிக் செய்யப்பட வேண்டும்',
    'फ़ोन लौटाने से पहले हर जाँच पर टिक होना चाहिए',
  ),
  'Say what is being charged — zero is allowed, but say it': (
    'என்ன வசூலிக்கப்படுகிறது என்று சொல்லுங்கள் — பூஜ்ஜியமும் சரி, ஆனால் சொல்லுங்கள்',
    'कितना लिया जा रहा है बताएँ — शून्य भी चलेगा, पर बताएँ',
  ),
  'A name is needed — it is what the counter searches for': (
    'பெயர் தேவை — கவுண்டர் தேடுவது அதைத்தான்',
    'नाम चाहिए — काउंटर इसी से खोजता है',
  ),
  'No category, so this will not group with anything on the list': (
    'வகை இல்லை, எனவே இது பட்டியலில் எதனுடனும் சேராது',
    'श्रेणी नहीं, इसलिए यह सूची में किसी के साथ नहीं जुड़ेगा',
  ),
  'A selling price is needed': ('விற்பனை விலை தேவை', 'बिक्री दाम चाहिए'),
  'A price cannot be negative': (
    'விலை எதிர்மறையாக இருக்க முடியாது',
    'दाम माइनस में नहीं हो सकता',
  ),
  'A reorder level cannot be negative': (
    'மறுஆர்டர் அளவு எதிர்மறையாக இருக்க முடியாது',
    'दोबारा ऑर्डर का स्तर माइनस में नहीं हो सकता',
  ),
  'An order quantity cannot be negative': (
    'ஆர்டர் எண்ணிக்கை எதிர்மறையாக இருக்க முடியாது',
    'ऑर्डर की मात्रा माइनस में नहीं हो सकती',
  ),
  'No cost price, so the margin on this product cannot be worked out': (
    'அடக்க விலை இல்லை, எனவே இந்தப் பொருளின் லாபத்தைக் கணக்கிட முடியாது',
    'लागत दाम नहीं, इसलिए इस उत्पाद का मुनाफ़ा नहीं निकल सकता',
  ),
  'No photo — the counter has only the name to go on when searching': (
    'படம் இல்லை — தேடும்போது கவுண்டருக்குப் பெயர் மட்டுமே உள்ளது',
    'फ़ोटो नहीं — खोजते समय काउंटर के पास सिर्फ़ नाम है',
  ),
  'No reorder level, so this will never show as low — only as out of stock': (
    'மறுஆர்டர் அளவு இல்லை, எனவே இது குறைவாக எனக் காட்டாது — தீர்ந்ததாக மட்டுமே',
    'दोबारा ऑर्डर का स्तर नहीं, इसलिए यह कम नहीं दिखेगा — सिर्फ़ खत्म होने पर',
  ),
  'A number is needed — the point of recording this is ringing them back': (
    'எண் தேவை — இதைப் பதிவு செய்வதன் நோக்கமே அவர்களைத் திரும்ப அழைப்பதுதான்',
    'नंबर चाहिए — इसे दर्ज करने का मक़सद ही उन्हें वापस फ़ोन करना है',
  ),
  'Say what they asked': (
    'அவர்கள் என்ன கேட்டார்கள் என்று சொல்லுங்கள்',
    'उन्होंने क्या पूछा, बताएँ',
  ),
  'No follow-up date, so this will not come up again on its own': (
    'பின்தொடர்தல் தேதி இல்லை, எனவே இது தானாக மீண்டும் வராது',
    'फ़ॉलो-अप की तारीख नहीं, इसलिए यह अपने आप दोबारा नहीं आएगा',
  ),
  'Nobody recorded as having taken this': (
    'இதை யார் எடுத்தார்கள் என்று பதிவு இல்லை',
    'यह किसने लिया, दर्ज नहीं',
  ),
  'Enter an amount above zero': (
    'பூஜ்ஜியத்துக்கு மேல் தொகையை உள்ளிடவும்',
    'शून्य से ज़्यादा रकम लिखें',
  ),
  'That is more than is owed on this bill — put the extra in the wallet instead':
      (
        'இந்த பில்லில் நிலுவையை விட அதிகம் — கூடுதலை வாலட்டில் வைக்கவும்',
        'यह इस बिल के बकाये से ज़्यादा है — बाकी वॉलेट में डालें',
      ),
  'Only an admin may collect a balance': (
    'நிர்வாகி மட்டுமே நிலுவையை வசூலிக்க முடியும்',
    'सिर्फ़ एडमिन बकाया ले सकता है',
  ),
  'Nothing is owed on this bill': (
    'இந்த பில்லில் எந்த நிலுவையும் இல்லை',
    'इस बिल पर कुछ बकाया नहीं',
  ),
  'daily': ('தினசரி', 'रोज़'),
  'weekly': ('வாராந்திர', 'हर हफ़्ते'),
  'monthly': ('மாதாந்திர', 'हर महीने'),
  'one-time': ('ஒருமுறை', 'एक बार'),
  'Write what has to be done.': (
    'என்ன செய்ய வேண்டும் என்று எழுதுங்கள்.',
    'क्या करना है, लिखें।',
  ),
  'The seller has to sign before the phone is bought': (
    'போனை வாங்கும் முன் விற்பவர் கையொப்பமிட வேண்டும்',
    'फ़ोन ख़रीदने से पहले विक्रेता को हस्ताक्षर करना होगा',
  ),
  'Add both sides of the ID card': (
    'அடையாள அட்டையின் இரு பக்கங்களையும் சேர்க்கவும்',
    'पहचान-पत्र के दोनों तरफ़ की फ़ोटो जोड़ें',
  ),
  'Pick today or a later day.': (
    'இன்றோ அதற்குப் பிறகோ ஒரு நாளைத் தேர்வுசெய்யவும்.',
    'आज या बाद का कोई दिन चुनें।',
  ),
  'Pick the day this has to be done by.': (
    'இது எந்த நாளுக்குள் செய்ய வேண்டும் என்று தேர்வுசெய்யவும்.',
    'यह किस दिन तक करना है, चुनें।',
  ),
  'Only the shop owner can change tasks.': (
    'கடை உரிமையாளர் மட்டுமே பணிகளை மாற்ற முடியும்.',
    'सिर्फ़ दुकान का मालिक काम बदल सकता है।',
  ),
  'This task belongs to someone else.': (
    'இந்தப் பணி வேறொருவருடையது.',
    'यह काम किसी और का है।',
  ),
  'A wallet move needs an amount above zero and below ₹10 crore': (
    'வாலட் மாற்றத்துக்குப் பூஜ்ஜியத்துக்கு மேல், ₹10 கோடிக்குக் கீழ் தொகை தேவை',
    'वॉलेट लेन-देन के लिए शून्य से ज़्यादा और ₹10 करोड़ से कम रकम चाहिए',
  ),
  'The wallet does not hold that much — take the rest another way': (
    'வாலட்டில் அவ்வளவு இல்லை — மீதியை வேறு வழியில் பெறவும்',
    'वॉलेट में इतना नहीं है — बाकी किसी और तरीके से लें',
  ),
  'Say what this wallet move is for': (
    'இந்த வாலட் மாற்றம் எதற்கு என்று சொல்லுங்கள்',
    'यह वॉलेट लेन-देन किसलिए है, बताएँ',
  ),
  'Owner / admin': ('உரிமையாளர் / நிர்வாகி', 'मालिक / एडमिन'),
  'Staff': ('பணியாளர்', 'स्टाफ़'),
  'Technician': ('டெக்னீஷியன்', 'टेक्नीशियन'),
  'Only an admin can change who works here': (
    'நிர்வாகி மட்டுமே இங்கு யார் வேலை செய்கிறார்கள் என்பதை மாற்ற முடியும்',
    'सिर्फ़ एडमिन बदल सकता है कि यहाँ कौन काम करता है',
  ),
  'The shop\'s owner cannot be removed or changed to staff': (
    'கடை உரிமையாளரை நீக்கவோ பணியாளராக மாற்றவோ முடியாது',
    'दुकान के मालिक को हटाया या स्टाफ़ नहीं बनाया जा सकता',
  ),
  'That would leave the shop with no admin — make somebody else an admin first':
      (
        'அது கடையை நிர்வாகி இல்லாமல் விடும் — முதலில் வேறொருவரை நிர்வாகியாக்கவும்',
        'इससे दुकान बिना एडमिन रह जाएगी — पहले किसी और को एडमिन बनाएँ',
      ),
  'That person already works here': (
    'அந்த நபர் ஏற்கனவே இங்கு வேலை செய்கிறார்',
    'वह व्यक्ति पहले से यहाँ काम करता है',
  ),
  'Received': ('பெறப்பட்டது', 'प्राप्त'),
  'Sold': ('விற்கப்பட்டது', 'बिका'),
  'Returned': ('திருப்பி வந்தது', 'वापस आया'),
  'Stock-take: more than recorded': (
    'ஸ்டாக் சரிபார்ப்பு: பதிவை விட அதிகம்',
    'स्टॉक गिनती: दर्ज से ज़्यादा',
  ),
  'Stock-take: less than recorded': (
    'ஸ்டாக் சரிபார்ப்பு: பதிவை விட குறைவு',
    'स्टॉक गिनती: दर्ज से कम',
  ),
  'Damaged or written off': (
    'சேதமடைந்தது அல்லது கழிக்கப்பட்டது',
    'खराब या बट्टे खाते',
  ),
  'Used on a repair': (
    'பழுதுபார்ப்பில் பயன்படுத்தப்பட்டது',
    'मरम्मत में लगाया',
  ),
  'Enter a quantity above zero': (
    'பூஜ்ஜியத்துக்கு மேல் அளவை உள்ளிடவும்',
    'शून्य से ज़्यादा मात्रा लिखें',
  ),
  'There is not that much on the shelf — count it, or adjust the stock first': (
    'அலமாரியில் அவ்வளவு இல்லை — எண்ணுங்கள், அல்லது முதலில் ஸ்டாக்கைச் சரிசெய்யவும்',
    'शेल्फ़ पर इतना नहीं है — गिनें, या पहले स्टॉक ठीक करें',
  ),
  'Say what this stock movement is for': (
    'இந்த ஸ்டாக் மாற்றம் எதற்கு என்று சொல்லுங்கள்',
    'यह स्टॉक बदलाव किसलिए है, बताएँ',
  ),
  'That is not a GSTIN — it starts with two digits and then the PAN': (
    'இது GSTIN இல்லை — இரண்டு இலக்கங்கள், பிறகு PAN எண் வர வேண்டும்',
    'यह GSTIN नहीं है — पहले दो अंक, फिर PAN आता है',
  ),
  'That is not a web address — it starts with https:// like https://your-shop.web.app':
      (
        'இது இணைய முகவரி இல்லை — https:// என்று தொடங்க வேண்டும், உதா. https://your-shop.web.app',
        'यह वेब पता नहीं है — यह https:// से शुरू होता है, जैसे https://your-shop.web.app',
      ),
  'Pick a brand for this model first': (
    'முதலில் இந்த மாடலுக்கான பிராண்டைத் தேர்ந்தெடுக்கவும்',
    'पहले इस मॉडल का ब्रांड चुनें',
  ),
  'That record is gone — nothing to print a label for': (
    'அந்தப் பதிவு இல்லை — லேபிள் அச்சிட எதுவும் இல்லை',
    'वह रिकॉर्ड नहीं रहा — लेबल छापने को कुछ नहीं',
  ),
  'Printing was cancelled': ('அச்சிடுதல் ரத்து செய்யப்பட்டது', 'छपाई रद्द हुई'),
  'What is charged has to be between ₹0 and ₹9,99,99,999': (
    'வசூலிக்கும் தொகை ₹0 முதல் ₹9,99,99,999 வரை இருக்க வேண்டும்',
    'ली जाने वाली रकम ₹0 से ₹9,99,99,999 के बीच होनी चाहिए',
  ),
  'Each extra ID needs its type and a photo, or remove it': (
    'கூடுதல் அடையாளம் ஒவ்வொன்றுக்கும் அதன் வகையும் படமும் வேண்டும், இல்லையெனில் அதை நீக்கவும்',
    'हर अतिरिक्त पहचान के लिए उसका प्रकार और फ़ोटो चाहिए, नहीं तो उसे हटाएँ',
  ),
  'You already have a shop. Sign out and sign in again to open it.': (
    'உங்களுக்கு ஏற்கெனவே ஒரு கடை உள்ளது. அதைத் திறக்க வெளியேறி மீண்டும் உள்நுழையவும்.',
    'आपकी दुकान पहले से है। उसे खोलने के लिए साइन आउट करके फिर साइन इन करें।',
  ),
  'Cannot reach the server, so the shop was not created. Try again when the connection is back.':
      (
        'சேவையகத்தை அடைய முடியவில்லை, அதனால் கடை உருவாக்கப்படவில்லை. இணைப்பு வந்ததும் மீண்டும் முயலவும்.',
        'सर्वर तक नहीं पहुँच पाए, इसलिए दुकान नहीं बनी। कनेक्शन लौटने पर फिर कोशिश करें।',
      ),
  'Nothing is owed to the seller on this phone': (
    'இந்த போனுக்கு விற்பவருக்கு எதுவும் தர வேண்டியதில்லை',
    'इस फ़ोन पर बेचने वाले का कुछ बकाया नहीं है',
  ),
  "You do not have access to this shop's attendance.": (
    'இந்தக் கடையின் வருகைப் பதிவு உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की उपस्थिति तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's pay.": (
    'இந்தக் கடையின் சம்பள விவரம் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की वेतन की जानकारी तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's customers.": (
    'இந்தக் கடையின் வாடிக்கையாளர்கள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की ग्राहक तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's enquiries.": (
    'இந்தக் கடையின் விசாரணைகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की पूछताछ तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's expenses.": (
    'இந்தக் கடையின் செலவுகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की खर्च तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's label registry.": (
    'இந்தக் கடையின் லேபிள் பதிவு உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की लेबल रजिस्टर तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's products.": (
    'இந்தக் கடையின் பொருட்கள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की उत्पाद तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's ratings.": (
    'இந்தக் கடையின் மதிப்பீடுகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की रेटिंग तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's sales.": (
    'இந்தக் கடையின் விற்பனைகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की बिक्री तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's service orders.": (
    'இந்தக் கடையின் பழுதுபார்ப்புகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की मरम्मत ऑर्डर तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's settings.": (
    'இந்தக் கடையின் அமைப்புகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की सेटिंग्स तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's stock movements.": (
    'இந்தக் கடையின் இருப்பு நகர்வுகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की स्टॉक की गतिविधि तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's stock.": (
    'இந்தக் கடையின் இருப்பு உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की स्टॉक तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's tasks.": (
    'இந்தக் கடையின் பணிகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की कार्य तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's wallet history.": (
    'இந்தக் கடையின் வாலட் வரலாறு உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की वॉलेट इतिहास तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's staff list.": (
    'இந்தக் கடையின் பணியாளர் பட்டியல் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की कर्मचारी सूची तक आपकी पहुँच नहीं है।',
  ),
  "You do not have access to this shop's invites.": (
    'இந்தக் கடையின் அழைப்புகள் உங்களுக்குக் கிடைக்காது.',
    'इस दुकान की आमंत्रण तक आपकी पहुँच नहीं है।',
  ),
  'Cannot reach Firestore. The app keeps working on its local copy.': (
    'Firestore-ஐ அடைய முடியவில்லை. செயலி போனில் உள்ள நகலில் தொடர்ந்து வேலை செய்யும்.',
    'Firestore तक नहीं पहुँच पा रहे। ऐप फ़ोन की कॉपी पर काम करता रहेगा।',
  ),
  'The Google check was closed, so nothing was deleted': (
    'Google சரிபார்ப்பு மூடப்பட்டது, எதுவும் நீக்கப்படவில்லை',
    'Google जांच बंद हो गई, कुछ भी नहीं हटाया गया',
  ),
  'Pick the same Google account you sign in with to delete it': (
    'நீக்க, நீங்கள் உள்நுழையும் அதே Google கணக்கைத் தேர்வுசெய்யவும்',
    'हटाने के लिए वही Google खाता चुनें जिससे आप साइन इन करते हैं',
  ),
  'That password is not right': (
    'அந்தக் கடவுச்சொல் சரியில்லை',
    'वह पासवर्ड सही नहीं है',
  ),
  'Only the owner can cancel a finished bill': (
    'முடிந்த பில்லை உரிமையாளர் மட்டுமே ரத்து செய்ய முடியும்',
    'पूरा हुआ बिल सिर्फ़ मालिक रद्द कर सकते हैं',
  ),
  'Opening stock': ('தொடக்க இருப்பு', 'शुरुआती स्टॉक'),
  'Against this bill': ('இந்த பில்லுக்கு', 'इस बिल पर'),
  'Follow-up overdue': ('பின்தொடர்தல் தாமதம்', 'फ़ॉलो-अप में देर'),
  'Open': ('திறந்தது', 'खुली'),
  'Dealt with': ('முடிக்கப்பட்டது', 'निपटाया गया'),
  'Say which sale or repair this became — a won enquiry with nothing to point at cannot be counted':
      (
        'இது எந்த விற்பனை அல்லது பழுதுபார்ப்பாக மாறியது என்று சொல்லுங்கள் — சுட்டிக்காட்ட எதுவும் இல்லாத வென்ற விசாரணையைக் கணக்கிட முடியாது',
        'बताएँ यह कौन सी बिक्री या मरम्मत बनी — जिस जीती पूछताछ के पीछे कुछ न हो, उसे गिना नहीं जा सकता',
      ),
};

/// [english] in the shop's language when it is a known rule message.
String ruleText(BuildContext context, String english) =>
    ruleTextIn(Localizations.localeOf(context).languageCode, english);

/// [english] in the language with code [lang] (`ta`, `hi`, `en`).
String ruleTextIn(String lang, String english) {
  final t = kRuleTranslations[english];
  if (t == null) return _patternText(lang, english);
  return switch (lang) {
    'ta' => t.$1,
    'hi' => t.$2,
    _ => english,
  };
}

/// Every value of a field-to-message map through [ruleText].
Map<String, String> ruleTexts(BuildContext context, Map<String, String> m) => {
  for (final e in m.entries) e.key: ruleText(context, e.value),
};

/// Messages with a number or a name inside, matched by shape. Each pattern's
/// groups are put back into the Tamil or Hindi line as {1}, {2}, ….
final List<(RegExp, String, String)> _patterns = [
  (
    RegExp(r'^That is more than is owed for the outside labour \((.+)\)$'),
    'வெளி வேலைக்குத் தர வேண்டிய தொகையை ({1}) விட அதிகம்',
    'बाहरी काम के बाकी ({1}) से ज़्यादा है',
  ),
  (
    RegExp(
      r'^Already paid (.+) to the outside person: the cost cannot be less than that$',
    ),
    'வெளி வேலை செய்தவருக்கு ஏற்கெனவே {1} கொடுத்தாகிவிட்டது: செலவு அதற்குக் குறைவாக இருக்க முடியாது',
    'बाहरी काम वाले को पहले ही {1} दे चुके हैं: लागत उससे कम नहीं हो सकती',
  ),
  (
    RegExp(
      r'^Already paid (.+) on this job, so the outside person cannot be changed$',
    ),
    'இந்த வேலைக்கு {1}-க்கு ஏற்கெனவே பணம் கொடுத்தாகிவிட்டது, அதனால் வெளி நபரை மாற்ற முடியாது',
    'इस काम के लिए {1} को पहले ही पैसे दे चुके हैं, इसलिए बाहर वाला व्यक्ति नहीं बदल सकते',
  ),
  (
    RegExp(r'^That is more than the (.+) still owed to the seller$'),
    'விற்பவருக்குத் தர வேண்டிய {1}-ஐ விட அதிகம்',
    'बेचने वाले को देने बाकी {1} से ज़्यादा है',
  ),
  (
    RegExp(r'^The refund cannot be more than was paid \((.+)\)$'),
    'திருப்பித் தரும் தொகை செலுத்தியதை ({1}) விட அதிகமாக இருக்க முடியாது',
    'वापसी चुकाई गई रकम ({1}) से ज़्यादा नहीं हो सकती',
  ),
  (
    RegExp(r'^Google sign-in did not finish\. Try again\. \(code: (.+)\)$'),
    'Google உள்நுழைவு முடியவில்லை. மீண்டும் முயலவும். (குறியீடு: {1})',
    'Google साइन-इन पूरा नहीं हुआ। फिर से कोशिश करें। (कोड: {1})',
  ),
  // "Could not save. <why>": the action failed, then the reason as the
  // phone gave it.
  (
    RegExp(r'^Could not [^.]+\.\s*(.*)$'),
    'செய்ய முடியவில்லை. {1}',
    'नहीं हो सका। {1}',
  ),
  // Stock and wallet history lines, written in English when they happen
  // and shown in the shop's language (sweep after report 2).
  (RegExp(r'^Sold on (.+)$'), '{1} இல் விற்பனை', '{1} पर बिका'),
  (RegExp(r'^Used on (.+)$'), '{1} இல் பயன்படுத்தப்பட்டது', '{1} पर लगाया'),
  (RegExp(r'^Taken off (.+)$'), '{1} இலிருந்து நீக்கப்பட்டது', '{1} से हटाया'),
  (
    RegExp(r'^Counted (\d+) on the shelf$'),
    'அலமாரியில் {1} எண்ணப்பட்டது',
    'शेल्फ़ पर {1} गिने गए',
  ),
  (
    RegExp(r'^Points taken back: bill (.+) cancelled$'),
    'புள்ளிகள் திரும்பப் பெறப்பட்டன: பில் {1} ரத்து',
    'पॉइंट वापस लिए: बिल {1} रद्द',
  ),
  (RegExp(r'^Bill (.+) cancelled$'), 'பில் {1} ரத்து', 'बिल {1} रद्द'),
  (
    RegExp(r'^An IMEI is 14 to 16 digits; this is (\d+)$'),
    'IMEI 14 முதல் 16 இலக்கங்கள்; இது {1}',
    'IMEI 14 से 16 अंकों का होता है; यह {1} का है',
  ),
  (
    RegExp(r'^Quoted ₹(\S+) against ₹(\S+) of costs$'),
    '₹{2} செலவுக்கு எதிராக ₹{1} மதிப்பிடப்பட்டது',
    '₹{2} खर्च के मुकाबले ₹{1} बताया गया',
  ),
  (
    RegExp(
      r'^The advance \(₹(\S+)\) is more than the job — there is change to give back$',
    ),
    'முன்பணம் (₹{1}) வேலையை விட அதிகம் — மீதியைத் திருப்பித் தர வேண்டும்',
    'अग्रिम (₹{1}) काम से ज़्यादा है — बाकी लौटाना है',
  ),
  (
    RegExp(r'^Locked with (.+) but nothing recorded to unlock it$'),
    '{1} மூலம் பூட்டப்பட்டுள்ளது, ஆனால் திறக்க எதுவும் பதிவு இல்லை',
    '{1} से लॉक है, पर खोलने के लिए कुछ दर्ज नहीं',
  ),
  (
    RegExp(r'^Already in the book as (.+)$'),
    'ஏற்கனவே பதிவேட்டில் {1} என உள்ளது',
    'पहले से रजिस्टर में {1} के रूप में है',
  ),
  (
    RegExp(r'^Already on the list as "(.+)"$'),
    'ஏற்கனவே பட்டியலில் "{1}" என உள்ளது',
    'पहले से सूची में "{1}" के रूप में है',
  ),
  (
    RegExp(r'^That SKU is already on "(.+)"$'),
    'அந்த SKU ஏற்கனவே "{1}" இல் உள்ளது',
    'यह SKU पहले से "{1}" पर है',
  ),
  (
    RegExp(r'^Selling at ₹(\S+) against a ₹(\S+) cost$'),
    '₹{2} அடக்கத்துக்கு எதிராக ₹{1}-க்கு விற்பனை',
    '₹{2} लागत के मुकाबले ₹{1} में बिक्री',
  ),
  (
    RegExp(r'^Priced above the printed maximum of ₹(\S+)$'),
    'அச்சிடப்பட்ட அதிகபட்ச விலையான ₹{1}-ஐ விட அதிகம்',
    'छपी अधिकतम कीमत ₹{1} से ज़्यादा',
  ),
  (
    RegExp(r'^Quoted ₹(\S+) against a ₹(\S+) budget$'),
    '₹{2} பட்ஜெட்டுக்கு எதிராக ₹{1} சொல்லப்பட்டது',
    '₹{2} बजट के मुकाबले ₹{1} बताया गया',
  ),
  (
    RegExp(r'^A GSTIN is 15 characters — this one is (\d+)$'),
    'GSTIN 15 எழுத்துகள் — இது {1}',
    'GSTIN 15 अक्षरों का होता है — यह {1} का है',
  ),
  (
    RegExp(r'^Asking price is at or below the (\S+) this handset has cost$'),
    'கேட்கும் விலை இந்தப் போனுக்கான செலவான {1}-க்குச் சமம் அல்லது குறைவு',
    'माँगी कीमत इस फ़ोन की लागत {1} के बराबर या कम है',
  ),
  (
    RegExp(r'^Marked sellable with (.+)$'),
    '{1} இருந்தும் விற்கத் தயார் எனக் குறிக்கப்பட்டது',
    '{1} होते हुए भी बिक्री योग्य चिह्नित',
  ),
  (
    RegExp(r'^₹(\S+) left on this bill — only an admin may collect it$'),
    'இந்த பில்லில் ₹{1} மீதம் — நிர்வாகி மட்டுமே வசூலிக்க முடியும்',
    'इस बिल पर ₹{1} बाकी — सिर्फ़ एडमिन ले सकता है',
  ),
  (
    RegExp(r'^Paid ₹(\S+) against a ₹(\S+) bill — ₹(\S+) to give back$'),
    '₹{2} பில்லுக்கு ₹{1} செலுத்தப்பட்டது — ₹{3} திருப்பித் தர வேண்டும்',
    '₹{2} के बिल पर ₹{1} दिए — ₹{3} लौटाने हैं',
  ),
  (
    RegExp(
      r'^Financed through (.+): recorded as fully paid, and it will not appear in Due Payments$',
    ),
    '{1} மூலம் நிதி: முழுமையாகச் செலுத்தியதாகப் பதிவு, நிலுவைப் பட்டியலில் வராது',
    '{1} से फ़ाइनेंस: पूरा भुगतान दर्ज, बकाया सूची में नहीं आएगा',
  ),
  (
    RegExp(
      r"^(.+) is not one of the shop's payment methods — treated as a direct payment$",
    ),
    '{1} கடையின் கட்டண முறைகளில் இல்லை — நேரடிக் கட்டணமாகக் கருதப்படுகிறது',
    '{1} दुकान के भुगतान तरीकों में नहीं — सीधा भुगतान माना गया',
  ),
];

String _patternText(String lang, String english) {
  if (lang != 'ta' && lang != 'hi') return english;
  for (final (re, ta, hi) in _patterns) {
    final m = re.firstMatch(english);
    if (m == null) continue;
    var out = lang == 'ta' ? ta : hi;
    for (var i = 1; i <= m.groupCount; i++) {
      out = out.replaceAll('{$i}', m.group(i) ?? '');
    }
    return out;
  }
  return english;
}
