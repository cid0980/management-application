// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'शॉप मैनेजर';

  @override
  String get navDashboard => 'होम';

  @override
  String get navCustomers => 'ग्राहक';

  @override
  String get navSecondHand => 'पुराने मोबाइल';

  @override
  String get navProducts => 'सामान';

  @override
  String get navService => 'सर्विस';

  @override
  String get navSales => 'बिक्री';

  @override
  String get navDuePayments => 'बकाया भुगतान';

  @override
  String get navEnquiries => 'पूछताछ';

  @override
  String get navScanner => 'स्कैनर';

  @override
  String get navLabels => 'लेबल';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get navStaff => 'स्टाफ';

  @override
  String get navLogout => 'लॉग आउट';

  @override
  String get tabHome => 'होम';

  @override
  String get tabMobiles => 'मोबाइल';

  @override
  String get tabScan => 'स्कैन';

  @override
  String get tabMore => 'और';

  @override
  String get signInSubtitle => 'अपनी दुकान में साइन इन करें।';

  @override
  String get email => 'ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get signUp => 'साइन अप करें';

  @override
  String get setUpNewShop => 'खाता बनाएँ (नई दुकान या बुलाया गया स्टाफ़)';

  @override
  String get forgottenPassword => 'पासवर्ड भूल गए';

  @override
  String get createShopTitle => 'अपनी दुकान सेट करें';

  @override
  String get shopName => 'दुकान का नाम';

  @override
  String get shopPhone => 'फ़ोन';

  @override
  String get shopAddress => 'पता';

  @override
  String get shopGstin => 'GSTIN';

  @override
  String get createShop => 'दुकान बनाएँ';

  @override
  String get language => 'भाषा';

  @override
  String get languageHint =>
      'इस दुकान की भाषा। यहाँ सभी को यही दिखेगी; बाद में सेटिंग्स में बदल सकते हैं।';

  @override
  String get languageSaved => 'भाषा सेव हो गई';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get goodAfternoon => 'नमस्कार';

  @override
  String get goodEvening => 'शुभ संध्या';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get overdueServiceOrders => 'देरी वाले सर्विस ऑर्डर';

  @override
  String get dateTomorrow => 'कल (आने वाला)';

  @override
  String get dateYesterday => 'कल (बीता)';

  @override
  String get dateNextWeek => 'अगले हफ़्ते';

  @override
  String dateInDays(int count) {
    return '$count दिन में';
  }

  @override
  String dateDaysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String get navExpenses => 'खर्च';

  @override
  String get expenseAgain => 'फिर से? एक टैप में भर जाएगा';

  @override
  String get expenseNew => 'खर्च जोड़ें';

  @override
  String get expenseEdit => 'खर्च';

  @override
  String get expenseSaved => 'खर्च सेव हुआ';

  @override
  String get expenseDeleteConfirm => 'यह खर्च हटाएँ?';

  @override
  String get expenseOwnerOnly =>
      'सेव होने के बाद खर्च सिर्फ़ मालिक बदल या हटा सकता है।';

  @override
  String get expenseNeedAmount => 'कितना दिया, वह लिखें';

  @override
  String get expenseNeedKind => 'किसके लिए, वह चुनें';

  @override
  String get expenseWhatFor => 'किसके लिए';

  @override
  String get expensePaidHow => 'कैसे दिया';

  @override
  String get expenseDay => 'दिन';

  @override
  String get expenseNote => 'नोट';

  @override
  String get expenseNoteHint => 'जैसे सप्लायर से A54 डिस्प्ले';

  @override
  String get expenseCash => 'नकद';

  @override
  String get expenseKindParts => 'पार्ट्स';

  @override
  String get expenseKindTea => 'चाय-नाश्ता';

  @override
  String get expenseKindRent => 'किराया';

  @override
  String get expenseKindPower => 'बिजली';

  @override
  String get expenseKindSalary => 'तनख़्वाह';

  @override
  String get expenseKindTransport => 'आना-जाना';

  @override
  String get expenseKindSupplies => 'दुकान का सामान';

  @override
  String get expenseKindOther => 'अन्य';

  @override
  String get expensesCouldNotLoad => 'खर्च लोड नहीं हो सके';

  @override
  String get loadingExpenses => 'खर्च ला रहे हैं…';

  @override
  String get expensesEmpty => 'अभी कोई खर्च नहीं';

  @override
  String get expensesEmptyDetail =>
      'दुकान किस चीज़ के पैसे देती है — पार्ट्स, चाय, किराया — लिखें, रिपोर्ट बताएगी कितना बचा।';

  @override
  String get expenseThisMonth => 'इस महीने';

  @override
  String expenseCashPart(String amount) {
    return '$amount नकद';
  }

  @override
  String get reportMoneyOut => 'बाहर गया पैसा';

  @override
  String get reportMoneyOutNone => 'इस समय में कोई खर्च नहीं।';

  @override
  String get reportCashLeft => 'गल्ले में बची नकदी';

  @override
  String get reportCashLeftHint => 'कुल नकद आया, कुल नकद गया घटाकर।';

  @override
  String get reportAfterExpenses => 'गया पैसा घटाकर बचा';

  @override
  String get exportExpenses => 'खर्च, स्प्रेडशीट में (CSV)';

  @override
  String homeSpentToday(String amount) {
    return 'आज $amount खर्च';
  }

  @override
  String get loadingShopDetails => 'दुकान की जानकारी ला रहे हैं…';

  @override
  String get shopDetailsCouldNotLoad => 'दुकान की जानकारी नहीं खुली';

  @override
  String get shopDetailsNoAccount =>
      'यह फ़ोन दुकान के खाते से नहीं जुड़ा है। इंटरनेट चालू करके साइन आउट और फिर साइन इन करें।';

  @override
  String get shopDetailsNotFound => 'दुकान का रिकॉर्ड नहीं मिला।';

  @override
  String get handOverCheck => 'फ़ोन जाँचें';

  @override
  String get handOverPay => 'वे कितना देंगे';

  @override
  String get handOverHowPaid => 'कैसे दिया';

  @override
  String get handOverToCollect => 'अभी लेना है';

  @override
  String get handOverNeedPrice => 'कितना लिया, लिखें (मुफ़्त हो तो 0)';

  @override
  String handOverChecksLeft(int count) {
    return '$count जाँच बाक़ी';
  }

  @override
  String handOverAndCollect(String amount) {
    return 'सौंपें · $amount लें';
  }

  @override
  String get handOverButton => 'फ़ोन सौंपें';

  @override
  String get handOverCard => 'सौंपने से पहले';

  @override
  String get saveAddAnotherPhone => 'सेव करें और एक और फ़ोन जोड़ें';

  @override
  String savedAddAnother(String number) {
    return '$number सेव हुआ — अब अगला फ़ोन';
  }

  @override
  String visitAnotherPhoneFor(String name) {
    return '$name का एक और फ़ोन';
  }

  @override
  String visitSameAs(String number) {
    return '$number वाली ही विज़िट: सबका एक जॉब कार्ड और एक बिल';
  }

  @override
  String get visitPhones => 'इस विज़िट के फ़ोन';

  @override
  String get visitAddPhone => 'एक और फ़ोन जोड़ें';

  @override
  String visitPhoneCount(int count) {
    return '$count फ़ोन, एक जॉब कार्ड और एक बिल';
  }

  @override
  String get saveBuyAnotherFromSeller =>
      'सेव करें, लेबल छापें और इसी विक्रेता से एक और खरीदें';

  @override
  String get buyNextFromSeller => 'अब इसी विक्रेता का अगला फ़ोन';

  @override
  String buyAnotherFrom(String name) {
    return '$name से एक और फ़ोन';
  }

  @override
  String get buyAnotherSameSeller =>
      'विक्रेता, ID और हस्ताक्षर वही: सबका एक घोषणा-पत्र';

  @override
  String get boughtTogether => 'साथ खरीदे गए';

  @override
  String boughtTogetherCount(int count) {
    return 'इस विक्रेता से $count फ़ोन, एक घोषणा-पत्र';
  }

  @override
  String get buyAnotherFromSeller => 'इसी विक्रेता से एक और खरीदें';

  @override
  String billsCount(int count) {
    return '$count बिल';
  }

  @override
  String itemsCount(int count) {
    return '$count आइटम';
  }

  @override
  String get alreadyOnBill => 'पहले से इस बिल पर';

  @override
  String get allOnThisBill => 'सब पहले से इस बिल पर हैं';

  @override
  String leftCount(int count) {
    return '$count बचे';
  }

  @override
  String onShelfCount(int count) {
    return 'शेल्फ़ पर $count';
  }

  @override
  String onlyLeftCount(int count) {
    return 'सिर्फ़ $count बचे — बस इतने ही हैं';
  }

  @override
  String get quantityAtLeastOne => 'कम से कम 1';

  @override
  String walletHoldsOnly(String amount) {
    return 'इनके वॉलेट में ₹$amount ही है';
  }

  @override
  String get splitSayHowMuch => 'हर तरीक़े से कितना आया, वह लिखें';

  @override
  String get downPaymentAtCounter => 'काउंटर पर डाउन पेमेंट';

  @override
  String get downPaymentEmptyMeansNone =>
      'खाली मतलब कोई डाउन पेमेंट नहीं — फ़ाइनेंसर पूरा देगा';

  @override
  String get downPaymentPaidBy => 'डाउन पेमेंट कैसे दिया';

  @override
  String get changeToGiveBack => 'वापस देने वाले पैसे';

  @override
  String draftTotal(String total) {
    return '₹$total · ड्राफ़्ट, अभी कुछ नहीं दिया';
  }

  @override
  String cancelledTotal(String total) {
    return '₹$total · रद्द';
  }

  @override
  String otherMethods(int count) {
    return '$count अन्य';
  }

  @override
  String get billCancelledDone => 'बिल रद्द हुआ';

  @override
  String get billCancelKept => 'बिल रद्द के रूप में रिकॉर्ड में रहेगा।';

  @override
  String refundHow(String amount) {
    return '$amount दिया गया था — वापस कैसे दिया?';
  }

  @override
  String get refundToWallet => 'उनके वॉलेट में रखें';

  @override
  String get cancelNeedReason => 'कारण लिखें — यह रिकॉर्ड में जाएगा';

  @override
  String advanceWhatHappened(String amount) {
    return '$amount का एडवांस';
  }

  @override
  String get advanceGivenBack => 'वापस दिया';

  @override
  String get advanceKeptAsFee => 'फ़ीस के रूप में रखा';

  @override
  String get returnNeedReason => 'कारण लिखें — यह रिकॉर्ड में जाएगा';

  @override
  String get changeGiveBack => 'वापस देना है';

  @override
  String enquiryMarkAs(String status) {
    return '$status चिह्नित करें';
  }

  @override
  String get enquiryMarkAsBody =>
      'पूछताछ निपट जाएगी और खुली सूची से हट जाएगी। फिर से खोली जा सकती है।';

  @override
  String get makeABill => 'बिल बनाएँ';

  @override
  String get stocktakeTypeCount => 'शेल्फ़ पर जितना है लिखें — खाली हो तो 0';

  @override
  String get purchaseResumed => 'अधूरी ख़रीद से जारी';

  @override
  String get startFresh => 'नए सिरे से शुरू करें';

  @override
  String get discardPurchaseTitle => 'यह ख़रीद हटाएँ?';

  @override
  String get discardPurchaseBody => 'छहों स्टेप में लिखा सब मिट जाएगा।';

  @override
  String get discardPurchaseYes => 'हटाएँ';

  @override
  String daysCount(int count) {
    return '$count दिन';
  }

  @override
  String get today => 'आज';

  @override
  String get completedBillsOnly => 'सिर्फ़ पूरे हुए बिल';

  @override
  String get quickActions => 'तुरंत काम';

  @override
  String get newServiceOrder => 'नया सर्विस ऑर्डर';

  @override
  String get newPurchase => 'नई ख़रीद';

  @override
  String get newSale => 'नई बिक्री';

  @override
  String get tilePendingOrders => 'बाकी ऑर्डर';

  @override
  String get tileOverdue => 'देरी';

  @override
  String get tileDueToday => 'आज देने हैं';

  @override
  String get tileLowStock => 'कम स्टॉक';

  @override
  String get tileDuePayments => 'बकाया भुगतान';

  @override
  String get tilePendingBills => 'अधूरे बिल';

  @override
  String get tileOpenEnquiries => 'खुली पूछताछ';

  @override
  String get tileCustomers => 'ग्राहक';

  @override
  String get tileNewToday => 'आज नए';

  @override
  String get recentOrders => 'हाल के ऑर्डर';

  @override
  String get nothingTakenInYet => 'अभी कुछ नहीं आया';

  @override
  String get couldNotBeRead => 'पढ़ा नहीं जा सका';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get signUpSubtitle =>
      'किसी दुकान ने बुलाया है? वही ईमेल डालें जिस पर बुलाया गया, आप सीधे जुड़ जाएँगे। नहीं तो आगे अपनी दुकान बनाएँ।';

  @override
  String get createAccount => 'खाता बनाएँ';

  @override
  String get haveAccount => 'मेरा खाता पहले से है';

  @override
  String resetLinkSent(String email) {
    return '$email पर रीसेट लिंक भेज दिया गया';
  }

  @override
  String get customerBookFailed => 'ग्राहक सूची लोड नहीं हो सकी';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get searchNameOrNumber => 'नाम या नंबर';

  @override
  String get add => 'जोड़ें';

  @override
  String addNamed(String what) {
    return '$what जोड़ें';
  }

  @override
  String get noNameGiven => 'नाम नहीं दिया';

  @override
  String get nobodyInBookYet => 'अभी कोई नहीं';

  @override
  String noMatchFor(String query) {
    return '\"$query\" से कुछ नहीं मिला';
  }

  @override
  String noCustomer(String id) {
    return 'ग्राहक $id नहीं है';
  }

  @override
  String get edit => 'बदलें';

  @override
  String get details => 'विवरण';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get secondNumber => 'दूसरा नंबर';

  @override
  String get name => 'नाम';

  @override
  String get address => 'पता';

  @override
  String get notes => 'नोट्स';

  @override
  String get soldToTheShop => 'दुकान को बेचा';

  @override
  String get nothingYet => 'अभी कुछ नहीं।';

  @override
  String wallet(String amount) {
    return 'वॉलेट ₹$amount';
  }

  @override
  String get addCredit => 'पैसे जोड़ें';

  @override
  String get spend => 'खर्च';

  @override
  String get noWalletMoves => 'वॉलेट में कोई लेन-देन नहीं।';

  @override
  String get addCreditToWallet => 'वॉलेट में पैसे जोड़ें';

  @override
  String get spendFromWallet => 'वॉलेट से खर्च';

  @override
  String get amount => 'रकम';

  @override
  String get whatItIsFor => 'किस लिए';

  @override
  String get required => 'ज़रूरी';

  @override
  String get apply => 'लागू करें';

  @override
  String walletIsNow(String amount) {
    return 'वॉलेट अब ₹$amount';
  }

  @override
  String get addACustomer => 'ग्राहक जोड़ें';

  @override
  String get discardThisDraft => 'यह ड्राफ़्ट हटाएँ';

  @override
  String get howTheShopFindsThem => 'दुकान उन्हें फिर कैसे ढूँढेगी';

  @override
  String get nameOptionalHelp =>
      'ख़ाली छोड़ सकते हैं: सिर्फ़ नंबर भी ग्राहक है।';

  @override
  String savedNamed(String what) {
    return '$what सेव हो गया';
  }

  @override
  String noSecondHandRecord(String id) {
    return 'पुराने मोबाइल का रिकॉर्ड $id नहीं है।';
  }

  @override
  String get deletedLabelNote =>
      'हटाए गए रिकॉर्ड का लेबल स्कैन करने पर यही दिखता है — लेबल नंबर नोट कर लेना बेहतर है।';

  @override
  String gradeNamed(String grade) {
    return 'ग्रेड $grade';
  }

  @override
  String labelNamed(String number) {
    return 'लेबल $number';
  }

  @override
  String get device => 'डिवाइस';

  @override
  String get money => 'पैसा';

  @override
  String get repairs => 'मरम्मत';

  @override
  String get condition => 'हालत';

  @override
  String get seller => 'बेचने वाला';

  @override
  String get brand => 'ब्रांड';

  @override
  String get model => 'मॉडल';

  @override
  String get variant => 'वेरिएंट';

  @override
  String get colour => 'रंग';

  @override
  String get imei2 => 'IMEI 2';

  @override
  String get serial => 'सीरियल';

  @override
  String get paidToSeller => 'बेचने वाले को दिया';

  @override
  String get otherCosts => 'अन्य खर्च';

  @override
  String get totalCost => 'कुल लागत';

  @override
  String get asking => 'माँग रहे हैं';

  @override
  String get expectedProfit => 'अनुमानित मुनाफ़ा';

  @override
  String get realisedProfit => 'मिला मुनाफ़ा';

  @override
  String get notSoldYet => 'अभी बिका नहीं';

  @override
  String get storedGrade => 'दर्ज ग्रेड';

  @override
  String get fromTheChecklist => 'चेकलिस्ट के अनुसार';

  @override
  String get answered => 'जवाब दिए';

  @override
  String outOf(String done, String total) {
    return '$total में से $done';
  }

  @override
  String get setByHand => 'हाथ से सेट किया';

  @override
  String get criticalFaultsOpen => 'गंभीर खराबी बाकी';

  @override
  String get notGraded => 'ग्रेड नहीं';

  @override
  String get idProof => 'पहचान पत्र';

  @override
  String get notRecorded => 'दर्ज नहीं';

  @override
  String get signed => 'हस्ताक्षर';

  @override
  String get yes => 'हाँ';

  @override
  String get no => 'नहीं';

  @override
  String get backOnTheShelf => 'वापस शेल्फ़ पर';

  @override
  String get movedToTheBench => 'मरम्मत के लिए भेजा';

  @override
  String get repairFinished => 'मरम्मत पूरी';

  @override
  String get sendToTheBench => 'मरम्मत के लिए भेजें';

  @override
  String get markSold => 'बिका हुआ चिह्नित करें';

  @override
  String get assignAndPrintLabel => 'लेबल देकर प्रिंट करें';

  @override
  String get takeInAHandset => 'मोबाइल ख़रीदें';

  @override
  String get editPurchase => 'खरीद बदलें';

  @override
  String get imeiAndSerial => 'IMEI और सीरियल';

  @override
  String get pricing => 'क़ीमत';

  @override
  String get repairAndRefurb => 'मरम्मत और रीफ़र्बिशमेंट';

  @override
  String get addARepair => 'मरम्मत जोड़ें';

  @override
  String get stillOnTheBench => 'मरम्मत में भेजें';

  @override
  String get stillOnTheBenchHint =>
      'फ़ोन सेव करके पूछेगा कि क्या ख़राबी है और कौन ठीक करेगा। यह रिपेयर में एक जॉब बनता है और मरम्मत पूरी होने पर स्टॉक में लौट आता है।';

  @override
  String get conditionAndGrade => 'हालत और ग्रेड';

  @override
  String get photos => 'फ़ोटो';

  @override
  String get frontView => 'सामने का फ़ोटो';

  @override
  String photoNumbered(String number) {
    return 'फ़ोटो $number';
  }

  @override
  String get addTheFrontView => 'सामने का फ़ोटो जोड़ें';

  @override
  String get addAPhoto => 'फ़ोटो जोड़ें';

  @override
  String get sellerSigned => 'बेचने वाले ने घोषणा पर हस्ताक्षर किए';

  @override
  String get sellerSignedHint =>
      'सिर्फ़ प्रिंट के लिए ज़रूरी — बिना हस्ताक्षर की घोषणा सबूत जैसी लगती है।';

  @override
  String get saveAndPrint => 'सेव करके प्रिंट करें';

  @override
  String get repairDoneBeforeResale => 'बिक्री से पहले की मरम्मत';

  @override
  String get whatWasDone => 'क्या किया गया';

  @override
  String get cost => 'लागत';

  @override
  String get notGradedNothingAnswered => 'ग्रेड नहीं — अभी कोई जवाब नहीं';

  @override
  String criticalNamed(String faults) {
    return 'गंभीर: $faults';
  }

  @override
  String get overrideLabel => 'बदलें: ';

  @override
  String get criticalCapsGrade => 'गंभीर — ग्रेड सीमित करता है';

  @override
  String expectedProfitNamed(String amount) {
    return 'अनुमानित मुनाफ़ा ₹$amount';
  }

  @override
  String get stockCouldNotBeLoaded => 'स्टॉक लोड नहीं हो सका';

  @override
  String get searchStock => 'मॉडल, IMEI या लेबल';

  @override
  String askingTotal(String amount) {
    return 'माँग ₹$amount';
  }

  @override
  String nothingInTab(String tab) {
    return '$tab में कुछ नहीं';
  }

  @override
  String get takeAHandsetIn => 'नीचे दिए + से मोबाइल ख़रीदें।';

  @override
  String get stockSearchCovers =>
      'खोज में ब्रांड, मॉडल, IMEI, लेबल नंबर और बेचने वाला शामिल है।';

  @override
  String get takeIn => 'ख़रीदें';

  @override
  String soldMade(String price, String profit) {
    return 'बिका ₹$price · मुनाफ़ा ₹$profit';
  }

  @override
  String askingCost(String asking, String cost) {
    return 'माँग ₹$asking · लागत ₹$cost';
  }

  @override
  String declarationQueued(String what) {
    return '$what सेव हो गया — घोषणा प्रिंट के लिए भेजी';
  }

  @override
  String addedToShopLists(int count) {
    return 'दुकान की सूचियों में जोड़ा: $count नई वैल्यू';
  }

  @override
  String noProduct(String id) {
    return 'सामान $id नहीं है।';
  }

  @override
  String get deletedShelfLabelNote =>
      'हटाए गए सामान का शेल्फ़ लेबल स्कैन करने पर यही दिखता है — लेबल नंबर नोट कर लेना बेहतर है।';

  @override
  String get outOfStockCannotSell => 'स्टॉक खत्म — नया आने तक बेच नहीं सकते।';

  @override
  String atOrBelowReorder(String level) {
    return 'रीऑर्डर स्तर $level पर या नीचे';
  }

  @override
  String historyDisagreesStock(String ledger, String count) {
    return 'इतिहास $ledger बनता है, $count नहीं। इस रिकॉर्ड को देखना होगा।';
  }

  @override
  String get whatItIs => 'यह क्या है';

  @override
  String get category => 'श्रेणी';

  @override
  String get notCategorised => 'कोई श्रेणी नहीं';

  @override
  String get supplier => 'सप्लायर';

  @override
  String get costPrice => 'लागत क़ीमत';

  @override
  String get sellingPrice => 'बिक्री क़ीमत';

  @override
  String get printedMaximum => 'प्रिंटेड अधिकतम';

  @override
  String get printedMaximumMrp => 'प्रिंटेड अधिकतम (MRP)';

  @override
  String get profitPerUnit => 'प्रति नग मुनाफ़ा';

  @override
  String profitPerUnitNamed(String amount) {
    return 'प्रति नग मुनाफ़ा ₹$amount';
  }

  @override
  String get stockAtCost => 'स्टॉक लागत पर';

  @override
  String get stockAtRetail => 'स्टॉक बिक्री क़ीमत पर';

  @override
  String get reordering => 'रीऑर्डर';

  @override
  String get reorderLevel => 'रीऑर्डर स्तर';

  @override
  String get noReorderLevelSet => 'सेट नहीं — सिर्फ़ स्टॉक खत्म होने पर दिखेगा';

  @override
  String get suggestedOrder => 'सुझाया ऑर्डर';

  @override
  String get stockHistory => 'स्टॉक इतिहास';

  @override
  String get noStockHistory =>
      'अभी कुछ नहीं। पहली डिलीवरी दर्ज करें, फिर इतिहास बताएगा स्टॉक कहाँ से आया।';

  @override
  String get receive => 'आया';

  @override
  String get stockTake => 'स्टॉक गिनती';

  @override
  String get damaged => 'खराब';

  @override
  String reprintLabel(String number) {
    return 'लेबल $number फिर प्रिंट करें';
  }

  @override
  String nowOnTheShelf(String count) {
    return 'अब $count शेल्फ़ पर';
  }

  @override
  String savedReceiveStock(String what) {
    return '$what सेव हो गया — गिनती उसके पेज से स्टॉक दर्ज करके सेट करें';
  }

  @override
  String get addAProduct => 'सामान जोड़ें';

  @override
  String get editProduct => 'सामान बदलें';

  @override
  String get whatTheCounterSearches => 'काउंटर पर जिससे खोजा जाए';

  @override
  String get variantFits => 'वेरिएंट (किस मॉडल के लिए, साइज़)';

  @override
  String get whenToReorder => 'कब रीऑर्डर करें';

  @override
  String get reorderLevelHelp =>
      'इस सामान पर कम स्टॉक अलर्ट नहीं चाहिए तो खाली छोड़ें';

  @override
  String onTheShelfNow(String count) {
    return 'अभी शेल्फ़ पर: $count। स्टॉक सामान के पेज से, कारण के साथ बदलता है — इस फ़ॉर्म से नहीं।';
  }

  @override
  String get newProductStartsAtZero =>
      'नया सामान शून्य से शुरू होता है। पहली डिलीवरी उसके पेज से दर्ज होती है, ताकि इतिहास बताए स्टॉक कहाँ से आया।';

  @override
  String get photo => 'फ़ोटो';

  @override
  String get mainPhoto => 'मुख्य फ़ोटो';

  @override
  String get addAnother => 'एक और जोड़ें';

  @override
  String get productsCouldNotBeLoaded => 'सामान लोड नहीं हो सका';

  @override
  String get searchProducts => 'नाम, ब्रांड या SKU';

  @override
  String costRetail(String cost, String retail) {
    return 'लागत ₹$cost · बिक्री ₹$retail';
  }

  @override
  String get nothingOnTheListYet =>
      'सूची अभी खाली है। नीचे के बटन से सामान जोड़ें।';

  @override
  String reorderAt(String level) {
    return '$level पर रीऑर्डर';
  }

  @override
  String get noReorderLevel => 'रीऑर्डर स्तर सेट नहीं';

  @override
  String get skuHelp => 'दुकान का अपना कोड — दुकान का लेबल नहीं';

  @override
  String noServiceOrder(String id) {
    return 'सर्विस ऑर्डर $id नहीं है।';
  }

  @override
  String get deletedJobCardNote =>
      'हटाए गए ऑर्डर का जॉब कार्ड स्कैन करने पर यही दिखता है — ऑर्डर नंबर नोट कर लेना बेहतर है।';

  @override
  String get customer => 'ग्राहक';

  @override
  String get lock => 'लॉक';

  @override
  String get unlockWith => 'अनलॉक करें';

  @override
  String get leftWithIt => 'साथ में दिया';

  @override
  String get nothingValue => 'कुछ नहीं';

  @override
  String get complaints => 'शिकायतें';

  @override
  String get estimateQuoted => 'दिया गया अनुमान';

  @override
  String get rawMaterial => 'सामान';

  @override
  String get outsideLabour => 'बाहर का काम';

  @override
  String get costs => 'खर्च';

  @override
  String get profitAtEstimate => 'अनुमान पर मुनाफ़ा';

  @override
  String get charged => 'लिया गया';

  @override
  String get notChargedYet => 'अभी नहीं लिया';

  @override
  String get profitMade => 'हुआ मुनाफ़ा';

  @override
  String get schedule => 'समय';

  @override
  String get cameIn => 'आया';

  @override
  String get promised => 'वादा';

  @override
  String get handedBack => 'वापस दिया';

  @override
  String get technician => 'टेक्नीशियन';

  @override
  String get nobodyYet => 'अभी कोई नहीं';

  @override
  String get notSet => 'सेट नहीं';

  @override
  String handedBackOn(String date) {
    return '$date को वापस दिया। इस पर कुछ बाकी नहीं।';
  }

  @override
  String get status => 'स्थिति';

  @override
  String get completedIsNotHere =>
      'पूरा हुआ यहाँ किसी के लिए नहीं है — नीचे की चेकलिस्ट पास करने पर ही फ़ोन वापस जाता है।';

  @override
  String statusNamed(String status) {
    return 'स्थिति: $status';
  }

  @override
  String get preDeliveryChecklist => 'देने से पहले की चेकलिस्ट';

  @override
  String get noChecklistConfigured =>
      'सेटिंग्स में कोई चेकलिस्ट नहीं है, इसलिए फ़ोन देने से पहले जाँचने को कुछ नहीं।';

  @override
  String savedJobCard(String what) {
    return '$what सेव हो गया — जॉब कार्ड प्रिंट के लिए भेजा';
  }

  @override
  String get takeInARepair => 'मरम्मत के लिए लें';

  @override
  String editNamed(String what) {
    return '$what बदलें';
  }

  @override
  String get findsWhoeverBeenHere => 'पहले आ चुके लोगों को ढूँढता है';

  @override
  String get patternAs => 'पैटर्न, जैसे 1-2-3-6-9';

  @override
  String get code => 'कोड';

  @override
  String get leftWithTheDevice => 'डिवाइस के साथ दिया';

  @override
  String get findAnIssue => 'खराबी खोजने के लिए लिखें';

  @override
  String get issuesAndComplaints => 'खराबी और शिकायतें';

  @override
  String get whatTheCustomerSaid => 'ग्राहक ने क्या कहा';

  @override
  String get estimateAndSchedule => 'अनुमान और समय';

  @override
  String costsProfitNamed(String costs, String profit) {
    return 'खर्च ₹$costs · अनुमान पर मुनाफ़ा ₹$profit';
  }

  @override
  String get deviceCameIn => 'डिवाइस आया';

  @override
  String get promisedToCustomer => 'ग्राहक से वादा';

  @override
  String get nobodyOnThatNumber =>
      'उस नंबर पर कोई नहीं — ऑर्डर में यहाँ लिखा नंबर और नाम रहेगा।';

  @override
  String get serviceOrdersCouldNotLoad => 'सर्विस ऑर्डर लोड नहीं हो सके';

  @override
  String get searchServiceOrders => 'जॉब नं., नाम, फ़ोन या IMEI';

  @override
  String get noComplaintRecorded => 'कोई शिकायत दर्ज नहीं';

  @override
  String get notSetTitle => 'सेट नहीं';

  @override
  String stockSummary(String count, String cost, String asking) {
    return '$count मौजूद · लागत ₹$cost · माँग ₹$asking';
  }

  @override
  String get nothingOutstanding => 'कुछ बकाया नहीं';

  @override
  String get financedNotCountedHere =>
      'फ़ाइनेंस वाली बिक्री यहाँ नहीं गिनी जाती — उन ग्राहकों पर दुकान का कुछ बकाया नहीं।';

  @override
  String owedByCustomers(String total, int count) {
    return '$count ग्राहकों पर ₹$total बकाया';
  }

  @override
  String get financedNotHere =>
      'फ़ाइनेंस वाली बिक्री यहाँ नहीं: ग्राहक पर कुछ बकाया नहीं, और फ़ाइनेंसर का हिसाब अलग है।';

  @override
  String oldestDays(int days) {
    return 'सबसे पुराना $days दिन';
  }

  @override
  String billedPaidMethod(String total, String paid, String method) {
    return '₹$total बिल · ₹$paid चुकाया · $method';
  }

  @override
  String get openTheCustomer => 'ग्राहक खोलें';

  @override
  String noSale(String id) {
    return 'बिक्री $id नहीं है';
  }

  @override
  String get draftNothingOffShelf => 'ड्राफ़्ट — शेल्फ़ से कुछ नहीं निकला';

  @override
  String get completedStatus => 'पूरा हुआ';

  @override
  String get cancelledStatus => 'रद्द';

  @override
  String get draftStatus => 'ड्राफ़्ट';

  @override
  String get doneStatus => 'हो गया';

  @override
  String get items => 'आइटम';

  @override
  String get bill => 'बिल';

  @override
  String get gross => 'कुल';

  @override
  String get discount => 'छूट';

  @override
  String get total => 'कुल राशि';

  @override
  String get paid => 'चुकाया';

  @override
  String get fromTheWallet => 'वॉलेट से';

  @override
  String get customerOwes => 'ग्राहक पर बकाया';

  @override
  String get balance => 'बाकी';

  @override
  String nothingFinancedThrough(String method) {
    return 'कुछ नहीं — $method से फ़ाइनेंस';
  }

  @override
  String get finishThisBill => 'यह बिल पूरा करें';

  @override
  String collectAmount(Object amount) {
    return '₹$amount लें';
  }

  @override
  String get cancelThisBill => 'यह बिल रद्द करें';

  @override
  String get printInvoice => 'बिल प्रिंट करें';

  @override
  String invoiceQueued(String number) {
    return 'बिल $number प्रिंट के लिए भेजा';
  }

  @override
  String collectedStillOwed(String amount, String remaining) {
    return '₹$amount लिया — ₹$remaining अभी बाकी';
  }

  @override
  String collectedSettled(String amount) {
    return '₹$amount लिया — पूरा हुआ';
  }

  @override
  String get cancelledHandsetsBack => 'रद्द। मोबाइल और सामान वापस शेल्फ़ पर';

  @override
  String get draftCancelled => 'ड्राफ़्ट रद्द';

  @override
  String get collectFromCustomer => 'ग्राहक से लें';

  @override
  String owedPartPaymentsFine(String owed) {
    return '₹$owed बकाया — आंशिक भुगतान ठीक है';
  }

  @override
  String get collect => 'लें';

  @override
  String get handsetsGoBack =>
      'इस बिल के मोबाइल और सामान वापस शेल्फ़ पर जाएँगे। बिल रद्द चिह्नित करके रखा जाएगा।';

  @override
  String get nothingToPutBack =>
      'शेल्फ़ से कुछ नहीं निकला, इसलिए वापस रखने को कुछ नहीं।';

  @override
  String get why => 'क्यों';

  @override
  String get goesOnTheRecord => 'रिकॉर्ड में जाएगा';

  @override
  String get keepIt => 'रहने दें';

  @override
  String get keptAsDraft => 'ड्राफ़्ट में रखा — शेल्फ़ से कुछ नहीं निकला';

  @override
  String get newSaleTitle => 'नई बिक्री';

  @override
  String get editBill => 'बिल बदलें';

  @override
  String get closeWithoutSaving => 'बिना सेव किए बंद करें';

  @override
  String get addFromStock => 'स्टॉक से जोड़ें';

  @override
  String get addALine => 'लाइन जोड़ें';

  @override
  String get method => 'तरीका';

  @override
  String get paidAtTheCounter => 'काउंटर पर चुकाया';

  @override
  String get ofWhichFromWallet => 'वॉलेट से भी';

  @override
  String walletCovers(String balance, String covers) {
    return 'वॉलेट में ₹$balance — इस बिल का ₹$covers कवर करेगा';
  }

  @override
  String get billSummary => 'बिल सारांश';

  @override
  String get keepAsDraft => 'ड्राफ़्ट रखें';

  @override
  String get completeSale => 'बिक्री पूरी करें';

  @override
  String get nobodyOnThatNumberBill =>
      'उस नंबर पर कोई नहीं — बिल में यहाँ लिखा नंबर रहेगा।';

  @override
  String get inStock => 'स्टॉक में';

  @override
  String get nothingSellable => 'पुराने स्टॉक में बेचने लायक कुछ नहीं।';

  @override
  String get notSellable => 'बेचने लायक नहीं';

  @override
  String get salesCouldNotBeLoaded => 'बिक्री लोड नहीं हो सकी';

  @override
  String get searchSales => 'बिल, ग्राहक या IMEI';

  @override
  String get drafts => 'ड्राफ़्ट';

  @override
  String get all => 'सब';

  @override
  String owedByCustomersShort(String amount) {
    return 'ग्राहकों पर ₹$amount बकाया';
  }

  @override
  String get noBillsHereYet => 'यहाँ अभी कोई बिल नहीं';

  @override
  String financedOwesNothing(String total) {
    return '₹$total · फ़ाइनेंस, ग्राहक पर कुछ नहीं';
  }

  @override
  String keptAsDraftItems(int count) {
    return 'ड्राफ़्ट में रखा — शेल्फ़ से कुछ नहीं निकला ($count आइटम)';
  }

  @override
  String billStillOwed(String balance) {
    return ', ₹$balance बाकी';
  }

  @override
  String get addAProductLine => 'सामान जोड़ें';

  @override
  String get payment => 'भुगतान';

  @override
  String noEnquiry(String id) {
    return 'पूछताछ $id नहीं है';
  }

  @override
  String get whoAsked => 'किसने पूछा';

  @override
  String get takenBy => 'किसने लिया';

  @override
  String get whatTheyAsked => 'क्या पूछा';

  @override
  String get about => 'किस बारे में';

  @override
  String get inTheirWords => 'उन्हीं के शब्दों में';

  @override
  String get theirBudget => 'उनका बजट';

  @override
  String get theyDidNotSay => 'नहीं बताया';

  @override
  String get quoted => 'बताई क़ीमत';

  @override
  String get notQuoted => 'क़ीमत नहीं बताई';

  @override
  String quotedAgainstBudget(String quoted, String budget) {
    return '₹$budget बजट पर ₹$quoted बताया।';
  }

  @override
  String get followUp => 'फ़ॉलो-अप';

  @override
  String get askedOn => 'पूछा गया';

  @override
  String get ringBack => 'वापस कॉल करें';

  @override
  String get dealtWith => 'निपटाया';

  @override
  String get whatItBecame => 'क्या बना';

  @override
  String get setAFollowUp => 'फ़ॉलो-अप सेट करें';

  @override
  String get changeTheFollowUp => 'फ़ॉलो-अप बदलें';

  @override
  String ringBackOn(String date) {
    return '$date को वापस कॉल करें';
  }

  @override
  String savedColon(String what) {
    return 'सेव: $what';
  }

  @override
  String get recordAnEnquiry => 'पूछताछ दर्ज करें';

  @override
  String get editEnquiry => 'पूछताछ बदलें';

  @override
  String get pointIsRingingBack => 'इसे दर्ज करने का मतलब ही वापस कॉल करना है';

  @override
  String get inTheirWordsHelp =>
      'जितना हो सके उन्हीं के शब्दों में — इसी से रिकॉर्ड काम का बनता है';

  @override
  String get brandIfNamed => 'ब्रांड, अगर बताया हो';

  @override
  String get modelIfNamed => 'मॉडल, अगर बताया हो';

  @override
  String get whatTheyWouldSpend => 'उन्होंने कितना खर्च करने को कहा';

  @override
  String get leaveEmptyIfNotSaid => 'न बताया हो तो खाली छोड़ें';

  @override
  String get whatTheyWereQuoted => 'उन्हें क्या क़ीमत बताई';

  @override
  String get ringThemBackOn => 'इन्हें वापस कॉल करें';

  @override
  String get notSetWillNotComeUp => 'सेट नहीं — यह अपने आप फिर नहीं आएगा';

  @override
  String get noFollowUpNeeded => 'फ़ॉलो-अप की ज़रूरत नहीं';

  @override
  String get enquiriesCouldNotLoad => 'पूछताछ लोड नहीं हो सकी';

  @override
  String get searchEnquiries => 'नाम, नंबर या फ़ोन';

  @override
  String get record => 'दर्ज करें';

  @override
  String get noFollowUpSet => 'फ़ॉलो-अप सेट नहीं';

  @override
  String ringBackNamed(String when) {
    return '$when वापस कॉल करें';
  }

  @override
  String get cameraNotWired =>
      'कैमरा स्कैन अभी नहीं जुड़ा है। नंबर टाइप करें — नियम वही रहेंगे।';

  @override
  String get labelNumberOrImei => 'लेबल नंबर या IMEI';

  @override
  String get labelIsFiveDigits =>
      'दुकान का लेबल पाँच अंकों का; IMEI चौदह से सोलह';

  @override
  String get lookItUp => 'ढूँढें';

  @override
  String labelNotInRegistry(String number) {
    return 'लेबल $number रजिस्टर में नहीं है';
  }

  @override
  String get nothingPrintedUnder =>
      'उस नंबर पर कुछ प्रिंट नहीं हुआ। स्टिकर का नंबर जाँचें या रजिस्टर में देखें।';

  @override
  String get openTheRegistry => 'रजिस्टर खोलें';

  @override
  String get notANumberShopUses => 'यह नंबर दुकान का नहीं है';

  @override
  String get nothingWasScanned => 'कुछ स्कैन नहीं हुआ।';

  @override
  String scannedNeither(String raw) {
    return '\"$raw\" स्कैन हुआ। दुकान का लेबल पाँच अंक, IMEI चौदह से सोलह — यह दोनों नहीं, शायद डिब्बे का बारकोड है।';
  }

  @override
  String get noTitleOnLabel => 'लेबल पर कोई नाम नहीं';

  @override
  String get changedSincePrinted =>
      'इस स्टिकर के प्रिंट होने के बाद बदला — ऊपर के मान मौजूदा हैं।';

  @override
  String get printedByNewerBuild =>
      'यह लेबल ऐप के ऐसे वर्शन ने प्रिंट किया जिसे यह नहीं समझता, इसलिए खोलने को कुछ नहीं। ऊपर जो है वही प्रिंट हुआ था।';

  @override
  String get recordBehindLabelGone =>
      'इस लेबल का रिकॉर्ड नहीं है। ऊपर जो है वही उस पर प्रिंट हुआ था।';

  @override
  String get notInDeviceTable =>
      'डिवाइस टेबल में नहीं — ब्रांड और मॉडल टाइप करने होंगे।';

  @override
  String looksLikeDevice(String device) {
    return '$device जैसा लगता है। फ़ॉर्म वही भरकर खुलेगा, बदला भी जा सकता है।';
  }

  @override
  String get factoryImeiNotLabel =>
      'यह फ़ैक्ट्री IMEI है, दुकान का लेबल नहीं — लंबाई से ही पता चल जाता है।';

  @override
  String get registryCouldNotLoad => 'लेबल रजिस्टर लोड नहीं हो सका';

  @override
  String get oneCounterExplainer =>
      'नंबर पूरी दुकान के लिए एक ही काउंटर से आते हैं, इसलिए दो लोग एक साथ देने पर भी एक ही नंबर नहीं मिलेगा। लेबल 26001 से शुरू होते हैं।';

  @override
  String get searchLabels => 'लेबल नंबर या आइटम';

  @override
  String get nothingPrintedYet =>
      'अभी कुछ प्रिंट नहीं हुआ। लेबल किसी रिकॉर्ड से दिया जाता है — मोबाइल या मरम्मत खोलकर प्रिंट करें।';

  @override
  String noLabelMatching(String query) {
    return '\"$query\" से कोई लेबल नहीं';
  }

  @override
  String get unreadableKind => 'अज्ञात प्रकार';

  @override
  String reprintedTimes(String count) {
    return '$count× दोबारा प्रिंट';
  }

  @override
  String stickerOutOfDate(String fields) {
    return 'स्टिकर पुराना: $fields';
  }

  @override
  String get recordGoneShowingPrinted =>
      'रिकॉर्ड नहीं — जो प्रिंट हुआ वही दिख रहा है';

  @override
  String get openTheRecord => 'रिकॉर्ड खोलें';

  @override
  String labelSentToPrinter(String number) {
    return 'लेबल $number प्रिंटर को भेजा';
  }

  @override
  String get nothingRegisteredUnder =>
      'उस नंबर पर कुछ दर्ज नहीं है। अगर यह दुकान का स्टिकर है, तो काउंटर पर नंबर बताएँ।';

  @override
  String get whatThisIs => 'यह क्या है';

  @override
  String get price => 'क़ीमत';

  @override
  String get someDetailsChanged =>
      'इस लेबल के प्रिंट होने के बाद कुछ विवरण बदले हैं। यहाँ जो दिख रहा है वह मौजूदा है।';

  @override
  String get shownAsRecorded => 'दुकान में अभी जैसा दर्ज है वैसा दिख रहा है।';

  @override
  String get askAtTheCounter =>
      'लेबल पर यही प्रिंट हुआ था। और जानकारी के लिए काउंटर पर पूछें।';

  @override
  String openNothingClosed(String open) {
    return '$open खुली · अभी कुछ बंद नहीं';
  }

  @override
  String changedSinceStickerFields(String fields) {
    return 'इस स्टिकर के प्रिंट होने के बाद बदला: $fields। ऊपर के मान मौजूदा हैं।';
  }

  @override
  String get factoryImeiIntake =>
      'यह फ़ैक्ट्री IMEI है, दुकान का लेबल नहीं — लंबाई से ही फ़र्क़ पता चलता है। क्या नया लेना है?';

  @override
  String figuresAreShort(String areas) {
    return 'ये आँकड़े अधूरे हैं: $areas पढ़ा नहीं जा सका। यह रिपोर्ट दर्ज न करें।';
  }

  @override
  String get activity => 'गतिविधि';

  @override
  String get billsCompleted => 'पूरे हुए बिल';

  @override
  String get billsCancelled => 'रद्द बिल';

  @override
  String get jobsTakenIn => 'लिए गए काम';

  @override
  String get jobsCompleted => 'पूरे हुए काम';

  @override
  String get handsetsBought => 'ख़रीदे मोबाइल';

  @override
  String get handsetsSold => 'बेचे मोबाइल';

  @override
  String get customersAdded => 'जोड़े गए ग्राहक';

  @override
  String get howMarginMadeUp => 'मोबाइल का मुनाफ़ा कैसे बना';

  @override
  String soldForAmount(String amount) {
    return '₹$amount में बिका';
  }

  @override
  String costPurchaseRepairs(String amount) {
    return 'लागत ₹$amount — ख़रीद, मरम्मत और बाक़ी खर्च';
  }

  @override
  String get nothingHappened => 'इस अवधि में कुछ नहीं हुआ।';

  @override
  String fromRecords(int count) {
    return '$count रिकॉर्ड से';
  }

  @override
  String get areaSales => 'बिक्री';

  @override
  String get areaServiceOrders => 'सर्विस ऑर्डर';

  @override
  String get areaSecondHandStock => 'पुराना स्टॉक';

  @override
  String get areaCustomers => 'ग्राहक';

  @override
  String get staffOffline =>
      'ऑफ़लाइन में स्टाफ़ नहीं संभाला जा सकता — यह पेज दुकान को ही पढ़ता-लिखता है।';

  @override
  String workingHere(String count) {
    return '$count लोग यहाँ काम करते हैं';
  }

  @override
  String get invited => 'आमंत्रित';

  @override
  String get invite => 'आमंत्रित करें';

  @override
  String get nobodyWaitingToJoin => 'कोई जुड़ने का इंतज़ार नहीं कर रहा';

  @override
  String claimedOnFirstSignIn(String role) {
    return '$role · इस ईमेल से उनके साइन इन करने या खाता बनाने का इंतज़ार';
  }

  @override
  String get withdraw => 'वापस लें';

  @override
  String get inviteSomebody => 'किसी को आमंत्रित करें';

  @override
  String get claimFirstSignIn => 'पहली बार साइन इन करने पर उन्हें मिलेगा';

  @override
  String get send => 'भेजें';

  @override
  String inviteSentTo(String email) {
    return 'सेव हुआ। कोई ईमेल नहीं जाता। उनसे $email से ऐप खोलने को कहें: नए हैं तो \"खाता बनाएँ\", पहले से खाता है तो \"साइन इन\"। जो किसी और दुकान में काम करते हैं, वे उस दुकान को छोड़ने के बाद ही यहाँ जुड़ पाएँगे।';
  }

  @override
  String get roleAdmin => 'एडमिन';

  @override
  String get roleStaff => 'स्टाफ़';

  @override
  String get owner => 'मालिक';

  @override
  String get you => 'आप';

  @override
  String makeRole(String role) {
    return '$role बनाएँ';
  }

  @override
  String get removeFromShop => 'दुकान से हटाएँ';

  @override
  String get roleChanged => 'भूमिका बदली';

  @override
  String removeNamed(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get loseAccessNow =>
      'उनकी पहुँच तुरंत चली जाएगी। उनके बनाए रिकॉर्ड वैसे ही रहेंगे।';

  @override
  String get keep => 'रहने दें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get removed => 'हटा दिया';

  @override
  String get signOut => 'साइन आउट';

  @override
  String signedInAs(String email) {
    return '$email के रूप में साइन इन';
  }

  @override
  String get everythingBelongsToShop =>
      'यह ऐप जो भी दर्ज करता है — स्टॉक, ग्राहक, बिक्री, मरम्मत — वह आपकी दुकान का है और सिर्फ़ आपको और आपके जोड़े स्टाफ़ को दिखता है।';

  @override
  String get goesOnEveryBill => 'हर बिल और जॉब कार्ड पर आएगा';

  @override
  String get gstinOptional => 'हो तो बिल पर छपेगा। ख़ाली छोड़ सकते हैं।';

  @override
  String get createTheShop => 'दुकान बनाएँ';

  @override
  String get changeLaterInSettings =>
      'यह सब बाद में सेटिंग्स में बदल सकते हैं, और स्टाफ़ को ईमेल से जोड़ सकते हैं।';

  @override
  String get settingsCouldNotLoad => 'सेटिंग्स लोड नहीं हो सकीं';

  @override
  String get listsGrowThemselves => 'ये सूचियाँ अपने आप बढ़ती हैं';

  @override
  String get listsGrowExplainer =>
      'फ़ॉर्म में टाइप की गई नई वैल्यू सूची में जुड़ जाती है, ताकि अगले व्यक्ति को ड्रॉपडाउन में मिले। यह पेज सफ़ाई के लिए है — जो अब काम नहीं आता उसे हटाने, या ग़लत चीज़ ठीक करने।';

  @override
  String get emptyWillStartAgain =>
      'खाली। फ़ॉर्म में अगली बार टाइप की गई वैल्यू इसे फिर शुरू कर देगी।';

  @override
  String addToList(String list) {
    return '$list में जोड़ें';
  }

  @override
  String addedValue(String value) {
    return '\"$value\" जोड़ा गया';
  }

  @override
  String removeValue(String value) {
    return '\"$value\" हटाएँ?';
  }

  @override
  String get stopsBeingOffered =>
      'यह फ़ॉर्म में दिखना बंद हो जाएगा। जो रिकॉर्ड इसे पहले से इस्तेमाल करते हैं वे नहीं बदलेंगे।';

  @override
  String removedValue(String value) {
    return '\"$value\" हटा दिया';
  }

  @override
  String get modelsByBrand => 'मॉडल, ब्रांड के अनुसार';

  @override
  String get noBrandsYet => 'अभी कोई ब्रांड नहीं।';

  @override
  String get noModelsUnderBrand =>
      'अभी कोई नहीं। इस ब्रांड में अगली बार टाइप किया मॉडल यहाँ आएगा।';

  @override
  String removedModelFrom(String model, String brand) {
    return '$brand से \"$model\" हटाया';
  }

  @override
  String addModelUnder(String brand) {
    return '$brand में मॉडल जोड़ें';
  }

  @override
  String addedUnderBrand(String value, String brand) {
    return '$brand में \"$value\" जोड़ा';
  }

  @override
  String get checklistHint =>
      'मरम्मत वापस देने से पहले हर आइटम टिक होना चाहिए। क्रम वही है जिस क्रम में फ़ोन जाँचा जाता है।';

  @override
  String get checklistEmpty =>
      'खाली, इसलिए जाँचने को कुछ नहीं और कोई भी मरम्मत वापस दी जा सकती है।';

  @override
  String get signedOut => 'साइन आउट';

  @override
  String get notFound => 'नहीं मिला';

  @override
  String noScreenFor(String uri) {
    return '$uri के लिए कोई स्क्रीन नहीं';
  }

  @override
  String get labelTitle => 'लेबल';

  @override
  String get modelsOfferedHint =>
      'ब्रांड चुनते ही इनटेक में दिखते हैं — सिर्फ़ उसी ब्रांड के मॉडल।';

  @override
  String modelCount(int count) {
    return '$count मॉडल';
  }

  @override
  String get checklistEmptyCharged =>
      'खाली, इसलिए जाँचने को कुछ नहीं; पैसे लेने के बाद कोई भी मरम्मत वापस दी जा सकती है।';

  @override
  String alreadyOnTheList(String value) {
    return '\"$value\" पहले से सूची में है';
  }

  @override
  String alreadyUnderBrand(String value, String brand) {
    return '$brand में \"$value\" पहले से है';
  }

  @override
  String get stateInStock => 'स्टॉक में';

  @override
  String get stateBeingRepaired => 'मरम्मत में';

  @override
  String get stateSold => 'बिक गया';

  @override
  String get tabRepairing => 'मरम्मत में';

  @override
  String get tabToOrder => 'ऑर्डर करना है';

  @override
  String get tabOutOfStock => 'स्टॉक खत्म';

  @override
  String get levelLow => 'कम';

  @override
  String get tabOpen => 'खुले';

  @override
  String get tabDueToday => 'आज देने हैं';

  @override
  String get tabOverdue => 'देरी';

  @override
  String get statusReceived => 'मिल गया';

  @override
  String get statusInProgress => 'काम चल रहा है';

  @override
  String get statusPartsAwaiting => 'पार्ट्स का इंतज़ार';

  @override
  String get statusAwaitingApproval => 'ग्राहक की मंज़ूरी का इंतज़ार';

  @override
  String get statusCompleted => 'पूरा हुआ';

  @override
  String get statusReturned => 'वापस आया';

  @override
  String get tabDueTodayLower => 'आज';

  @override
  String get tabWon => 'मिल गया';

  @override
  String get kindProduct => 'सामान';

  @override
  String get kindSecondHand => 'पुराना मोबाइल';

  @override
  String get kindServiceOrder => 'सर्विस ऑर्डर';

  @override
  String get kindSale => 'बिक्री';

  @override
  String get optionBrands => 'ब्रांड';

  @override
  String get optionSuppliers => 'सप्लायर';

  @override
  String get optionColours => 'रंग';

  @override
  String get optionCategories => 'सामान की श्रेणियाँ';

  @override
  String get optionComplaintTypes => 'शिकायत के प्रकार';

  @override
  String get optionAccessories => 'डिवाइस के साथ दिया सामान';

  @override
  String get optionLockTypes => 'लॉक के प्रकार';

  @override
  String openTheKind(String kind) {
    return '$kind खोलें';
  }

  @override
  String get yourName => 'आपका नाम';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get moveUp => 'ऊपर ले जाएँ';

  @override
  String get moveDown => 'नीचे ले जाएँ';

  @override
  String get labelPrinter => 'लेबल प्रिंटर';

  @override
  String get printServerAddress => 'प्रिंट सर्वर पता';

  @override
  String get saveAddress => 'पता सेव करें';

  @override
  String get howMany => 'कितने';

  @override
  String get requiredGoesInHistory => 'ज़रूरी — यह इतिहास में जाएगा';

  @override
  String recordedCount(String count) {
    return 'दर्ज: $count';
  }

  @override
  String get countedOnShelf => 'शेल्फ़ पर गिना';

  @override
  String get differenceGoesInHistory => 'फ़र्क़ इतिहास में जाएगा';

  @override
  String get correctIt => 'ठीक करें';

  @override
  String get cancelTheBill => 'बिल रद्द करें';

  @override
  String get onTheShelf => 'शेल्फ़ पर';

  @override
  String get nothingInNewGoods => 'नए सामान का स्टॉक खाली है।';

  @override
  String get noneOnTheShelf => 'शेल्फ़ पर नहीं';

  @override
  String get whatIsBeingCharged => 'कितना लिया जा रहा है?';

  @override
  String get finalPrice => 'अंतिम क़ीमत';

  @override
  String get zeroIsAllowed => 'शून्य भी ठीक है — मुफ़्त मरम्मत एक फ़ैसला है';

  @override
  String get returnedWithoutRepair => 'बिना मरम्मत के वापस';

  @override
  String get returnIt => 'वापस करें';

  @override
  String get whatCameOfIt => 'इसका क्या हुआ';

  @override
  String get whatDidThisBecome => 'यह क्या बना?';

  @override
  String get saleRepairOrNote => 'बिक्री, मरम्मत या नोट';

  @override
  String get markWon => 'मिल गया चिह्नित करें';

  @override
  String get startARepair => 'मरम्मत शुरू करें';

  @override
  String get buyThisHandset => 'यह मोबाइल ख़रीदें';

  @override
  String get scanInShop => 'यह मोबाइल आपकी दुकान में है';

  @override
  String get scanOpenPhone => 'यह मोबाइल खोलें';

  @override
  String get scanHadBefore => 'यह मोबाइल पहले आपकी दुकान में था';

  @override
  String get scanRepairsBefore => 'इस मोबाइल की मरम्मत';

  @override
  String get scanNotInShop => 'यह मोबाइल आपकी दुकान में नहीं है।';

  @override
  String get scanProductFound => 'यह सामान आपकी दुकान में है';

  @override
  String get scanOpenProduct => 'यह सामान खोलें';

  @override
  String get printDeclaration => 'घोषणा प्रिंट करें';

  @override
  String get whatDidItGoOutAt => 'कितने में गया?';

  @override
  String get soldPrice => 'बिक्री क़ीमत';

  @override
  String get whatItIsLine => 'यह क्या है';

  @override
  String get priceLabel => 'क़ीमत';

  @override
  String get quantity => 'मात्रा';

  @override
  String get handThePhoneBack => 'फ़ोन वापस दें';

  @override
  String get buyThisPhone => 'यह फ़ोन ख़रीदें';

  @override
  String get buyPhoneCloseFirst =>
      'पहले यह मरम्मत पूरी करें: फ़ोन वापस दें, या बिना मरम्मत वापस चिह्नित करें, ताकि उसका बिल निपट जाए। फिर फ़ोन ख़रीदें।';

  @override
  String get buyPhoneAlreadyInStock => 'यह फ़ोन पहले से आपके स्टॉक में है';

  @override
  String boughtFromRepair(String ref) {
    return 'मरम्मत जॉब $ref से ख़रीदा गया';
  }

  @override
  String boughtFromRepairFor(String ref, String faults) {
    return 'मरम्मत जॉब $ref से ख़रीदा गया। यह आया था: $faults';
  }

  @override
  String get returnedUnrepaired => 'बिना मरम्मत वापस';

  @override
  String chargingAmount(String amount) {
    return '₹$amount लिया जा रहा है';
  }

  @override
  String get returnedToCustomer => 'ग्राहक को वापस दिया';

  @override
  String get helpWhatIsThis => 'यह क्या है?';

  @override
  String get helpGotIt => 'समझ गया';

  @override
  String get fieldVariant => 'स्टोरेज / RAM';

  @override
  String get fieldAskingPrice => 'बेचने का दाम';

  @override
  String get fieldSellerName => 'बेचने वाले का नाम';

  @override
  String get fieldSellerPhone => 'बेचने वाले का फ़ोन नंबर';

  @override
  String get checkWorks => 'चलता है';

  @override
  String get checklistTitle => 'हर हिस्सा जाँचें';

  @override
  String get gradeTitle => 'ग्रेड';

  @override
  String get profitTitle => 'आपका मुनाफ़ा';

  @override
  String get lossTitle => 'आपको नुकसान';

  @override
  String get helpStockTabsTitle => 'रंगों का मतलब';

  @override
  String get helpBrand =>
      'फ़ोन बनाने वाली कंपनी। उदाहरण: Samsung, Vivo, Apple। यह फ़ोन के पीछे लिखा होता है। जल्दी भरने के लिए नीचे दिए नाम को छुएँ।';

  @override
  String get helpModel =>
      'फ़ोन के मॉडल का नाम। उदाहरण: Galaxy A54, Y21। यह Settings > About phone में मिलेगा।';

  @override
  String get helpColour =>
      'फ़ोन के पीछे का रंग। उदाहरण: काला, नीला। शेल्फ़ पर सही फ़ोन ढूँढने में मदद करता है।';

  @override
  String get helpImei =>
      '15 अंकों का नंबर जो सिर्फ़ इसी एक फ़ोन का होता है। फ़ोन पर *#06# डायल करें, दिख जाएगा। नंबर फ़ोन से लें, डिब्बे से नहीं — डिब्बा किसी और फ़ोन का हो सकता है। चोरी के फ़ोन पकड़ने के लिए पुलिस इसी नंबर का इस्तेमाल करती है।';

  @override
  String get helpImei2 =>
      'दो सिम वाले फ़ोन में दूसरा IMEI भी होता है। *#06# दोनों दिखाता है। एक ही हो तो खाली छोड़ दें।';

  @override
  String get helpSerial =>
      'कंपनी का सीरियल नंबर, Settings > About phone में मिलेगा। ज़्यादातर फ़ोन के लिए ज़रूरी नहीं — हो तो भर दें।';

  @override
  String get helpPaid =>
      'इस फ़ोन को बेचने वाले को आपने जो पैसे दिए। उदाहरण: 6000। सिर्फ़ अंक लिखें, ₹ का निशान नहीं।';

  @override
  String get helpOtherCost =>
      'मरम्मत के अलावा इस फ़ोन पर हुआ कोई और ख़र्च। उदाहरण: लाने का ऑटो किराया, सफ़ाई, नया कवर। न हो तो खाली छोड़ दें।';

  @override
  String get helpAsking =>
      'जिस दाम पर आप यह फ़ोन बेचना चाहते हैं। ऊपर का गोला तुरंत आपका मुनाफ़ा दिखाता है; लाल मतलब इस दाम पर नुकसान। इसे ख़ाली छोड़ सकते हैं: तब फ़ोन क़ीमत का इंतज़ार करेगा और क़ीमत लगने तक बिक नहीं सकेगा।';

  @override
  String get helpProfit =>
      'बेचने के दाम में से सारा ख़र्च घटाकर: जो दिया, मरम्मत और बाक़ी ख़र्च। हरा मतलब मुनाफ़ा, लाल मतलब नुकसान।';

  @override
  String get helpRepairs =>
      'इस फ़ोन को बेचने लायक बनाने के लिए किया काम और उसका ख़र्च। उदाहरण: नई बैटरी ₹800। यह ख़र्च में जुड़ता है, ताकि मुनाफ़ा सही रहे।';

  @override
  String get helpBench =>
      'अगर बेचने से पहले फ़ोन की मरम्मत करनी है तो इसे चालू करें। ख़राबी, टेक्नीशियन और दिन आप तुरंत चुनते हैं; फ़ोन सेव होने पर रिपेयर में दिखता है और मरम्मत पूरी होने पर वापस शेल्फ़ पर आ जाता है।';

  @override
  String get helpGrade =>
      'फ़ोन कितना अच्छा है, उसका अक्षर। A: सब कुछ चलता है। B: 1 से 3 चीज़ें नहीं चलतीं। C: 4 या ज़्यादा नहीं चलतीं, या डिस्प्ले बदला गया / सफ़ेद धब्बे। D: टूटा, मुड़ा या iCloud लॉक। ऐप जाँच से ख़ुद तय करता है — ख़ुद चुनने के लिए कोई अक्षर छुएँ।';

  @override
  String get helpChecklist =>
      'सब कुछ \'चलता है\' से शुरू होता है। सिर्फ़ ख़राब चीज़ के लिए \'नहीं चलता\' छुएँ। \'डिस्प्ले बदला गया\' जैसे सवालों के लिए \'हाँ\' तभी छुएँ जब यह सच हो।';

  @override
  String get helpPhotos =>
      'फ़ोन की फ़ोटो लें। सिर्फ़ सामने की फ़ोटो ज़रूरी है। फ़ोन वापस आए तो बाक़ी फ़ोटो काम आती हैं: वे बताती हैं कि ख़रीदते वक़्त फ़ोन किस हालत में था।';

  @override
  String get helpSellerName =>
      'जिसने यह फ़ोन आपको बेचा, उसका पूरा नाम, जैसा उसके पहचान पत्र पर है।';

  @override
  String get helpSellerPhone =>
      'बेचने वाले का 10 अंकों का मोबाइल नंबर। बाद में पुलिस इस फ़ोन के बारे में पूछे तो ज़रूरी होगा।';

  @override
  String get helpIdProof =>
      'बेचने वाले ने कौन-सा पहचान पत्र दिखाया और उसके आख़िरी 4 अंक। उदाहरण: Aadhaar 4412। फ़ोन चोरी का निकले तो यह दुकान को बचाता है।';

  @override
  String get helpSigned =>
      'बेचने वाला जब काग़ज़ पर साइन कर दे कि फ़ोन उसका है, तब इसे चालू करें। घोषणा-पत्र प्रिंट करने के लिए ज़रूरी है।';

  @override
  String get helpNotes =>
      'इस फ़ोन के बारे में याद रखने लायक कोई और बात। उदाहरण: कैमरे पर हल्की खरोंच, चार्जर साथ है।';

  @override
  String get helpSearchStock =>
      'फ़ोन के बारे में जो भी पता हो लिखें — ब्रांड, मॉडल, IMEI नंबर, लेबल नंबर या बेचने वाले का नाम — सूची में सिर्फ़ मिलते-जुलते फ़ोन दिखेंगे।';

  @override
  String get helpStockTabs =>
      'हरा = दुकान में। फ़ोन पर नारंगी लेबल = मरम्मत में है। ज़्यादा दिन = 30 दिन या उससे ज़्यादा से दुकान में। सिर्फ़ वही फ़ोन देखने के लिए किसी बॉक्स को छुएँ।';

  @override
  String get chkFrontCamera => 'आगे का कैमरा (धूल नहीं)';

  @override
  String get chkRearCamera => 'पीछे का कैमरा (धूल नहीं)';

  @override
  String get chkFingerprint => 'फ़िंगरप्रिंट सेंसर';

  @override
  String get chkBatteryHealth => 'बैटरी हेल्थ %';

  @override
  String get newToShopList =>
      'नया — सेव करने पर आपकी दुकान की सूची में जुड़ जाएगा';

  @override
  String get pickBrandFirst => 'मॉडल देखने के लिए पहले ब्रांड चुनें';

  @override
  String exampleHint(String example) {
    return 'जैसे: $example';
  }

  @override
  String wizStepOf(String n, String total) {
    return 'चरण $n / $total';
  }

  @override
  String get wizPhoto => 'फ़ोटो';

  @override
  String get wizPhone => 'फ़ोन';

  @override
  String get wizMoney => 'पैसे';

  @override
  String get wizPhotoTitle => 'फ़ोन की फ़ोटो लें';

  @override
  String get wizPhotoHint =>
      'फ़ोन का सामने का हिस्सा, स्क्रीन चालू — ताकि कोई भी देख सके कि फ़ोन कैसा दिखता है।';

  @override
  String get wizPhoneTitle => 'यह कौन-सा फ़ोन है?';

  @override
  String get wizMoneyTitle => 'कितने पैसे?';

  @override
  String get wizSellerTitle => 'आपको किसने बेचा?';

  @override
  String get wizNext => 'आगे';

  @override
  String get wizBack => 'पीछे';

  @override
  String get wizMoreDetails => 'और जानकारी जोड़ें';

  @override
  String get wizHideDetails => 'अतिरिक्त जानकारी छिपाएँ';

  @override
  String get optionRam => 'RAM मेमोरी';

  @override
  String get optionExpenseKinds => 'खर्च के प्रकार';

  @override
  String get optionRom => 'स्टोरेज (ROM)';

  @override
  String get chkDisplayClarity => 'डिस्प्ले साफ़ दिखता है';

  @override
  String get chkWhiteSpots => 'डिस्प्ले पर सफ़ेद धब्बे';

  @override
  String get chkDisplayReplaced => 'डिस्प्ले बदला गया';

  @override
  String get chkPhysicalDamage => 'बॉडी टूटी / मुड़ी';

  @override
  String get chkFaceTouchId => 'फ़ेस आईडी / टच आईडी';

  @override
  String get chkIcloudLock => 'iCloud लॉक जाँच';

  @override
  String get chkTrueTone => 'True Tone डिस्प्ले';

  @override
  String get chkEarpiece => 'ईयरपीस स्पीकर';

  @override
  String get chkLoudspeaker => 'लाउडस्पीकर';

  @override
  String get chkMicrophone => 'माइक्रोफ़ोन';

  @override
  String get chkMobileData => 'मोबाइल डेटा';

  @override
  String get chkBluetooth => 'ब्लूटूथ';

  @override
  String get chkWifi => 'वाई-फ़ाई';

  @override
  String get chkPowerButton => 'पावर बटन';

  @override
  String get chkVolumeButtons => 'वॉल्यूम बटन';

  @override
  String get chkMuteSwitch => 'म्यूट स्विच';

  @override
  String get chkLightningPort => 'चार्जिंग पोर्ट (Lightning / USB-C)';

  @override
  String get chkSimSlot => 'सिम स्लॉट';

  @override
  String get chkFlashlight => 'टॉर्च';

  @override
  String get chkFaceUnlock => 'फ़ेस अनलॉक';

  @override
  String get chkChargingPort => 'चार्जिंग पोर्ट';

  @override
  String get chkSimSlot1 => 'सिम स्लॉट 1';

  @override
  String get chkSimSlot2 => 'सिम स्लॉट 2';

  @override
  String get chkSdCardSlot => 'मेमोरी कार्ड स्लॉट';

  @override
  String get chkProximitySensor => 'प्रॉक्सिमिटी सेंसर';

  @override
  String get catDisplay => 'डिस्प्ले';

  @override
  String get catPhysical => 'बॉडी';

  @override
  String get catSecurity => 'सुरक्षा';

  @override
  String get catBattery => 'बैटरी';

  @override
  String get catCamera => 'कैमरा';

  @override
  String get catAudio => 'आवाज़';

  @override
  String get catConnectivity => 'कनेक्टिविटी';

  @override
  String get catSim => 'सिम और कार्ड स्लॉट';

  @override
  String get checkNotWorking => 'नहीं चलता';

  @override
  String get answerYes => 'हाँ';

  @override
  String get answerNo => 'नहीं';

  @override
  String get checksCommon => 'हर फ़ोन की जाँच';

  @override
  String get checksIphone => 'iPhone की जाँच';

  @override
  String get checksAndroid => 'Android की जाँच';

  @override
  String get gradeAuto => 'जाँच से तय हुआ';

  @override
  String get gradeManual => 'हाथ से चुना गया';

  @override
  String faultsFound(String list) {
    return 'ख़राबी: $list';
  }

  @override
  String get noFaults => 'कोई ख़राबी नहीं';

  @override
  String get warrantyExpiry => 'वारंटी ख़त्म होने की तारीख़';

  @override
  String get accessoriesIncluded => 'साथ में सामान';

  @override
  String get describeWear => 'कितना घिसा है?';

  @override
  String get describeCondition => 'हालत बताइए';

  @override
  String get describeDamage => 'नुकसान बताइए';

  @override
  String get notesFeatures => 'ख़ास बातें / नोट्स';

  @override
  String get purchaseDate => 'ख़रीद की तारीख़';

  @override
  String get fieldSupplier => 'सप्लायर (अगर सीधे ग्राहक नहीं)';

  @override
  String get sellerSearch => 'नाम या फ़ोन से खोजें';

  @override
  String get sellerCantFind => 'बेचने वाला नहीं मिला?';

  @override
  String get addNewCustomer => 'नया ग्राहक जोड़ें';

  @override
  String get saveAndSelect => 'सेव करके चुनें';

  @override
  String get idTypeLabel => 'पहचान पत्र का प्रकार';

  @override
  String get idTypeShort => 'प्रकार';

  @override
  String get idLicenceShort => 'लाइसेंस';

  @override
  String get idNumberLabel => 'पहचान पत्र नंबर';

  @override
  String get fieldAltPhone => 'दूसरा फ़ोन नंबर';

  @override
  String get changeSeller => 'बदलें';

  @override
  String get photoSlotFront => 'सामने से';

  @override
  String get photoSlotBack => 'पीछे से';

  @override
  String get photoSlotLeft => 'बायाँ हिस्सा';

  @override
  String get photoSlotRight => 'दायाँ हिस्सा';

  @override
  String get photoSlotTopBottom => 'ऊपर / नीचे';

  @override
  String get photoSlotExtra => 'अतिरिक्त';

  @override
  String get idCardFront => 'पहचान पत्र — आगे';

  @override
  String get idCardBack => 'पहचान पत्र — पीछे';

  @override
  String get idCardMore => 'एक और फ़ोटो';

  @override
  String get idCardPhotosTitle => 'पहचान पत्र की फ़ोटो';

  @override
  String get tapToAddPhoto => 'जोड़ने के लिए छुएँ';

  @override
  String get wizCondition => 'हालत';

  @override
  String get wizConditionTitle => 'फ़ोन की हालत कैसी है?';

  @override
  String get wizPhotosTitle => 'फ़ोन की फ़ोटो लें';

  @override
  String get saveAndPrintLabel => 'सेव करके लेबल प्रिंट करें';

  @override
  String get checklistNeedsBrand =>
      'जाँच देखने के लिए \'फ़ोन\' चरण में ब्रांड चुनें।';

  @override
  String labelPrinted(String number) {
    return 'सेव हुआ — लेबल $number प्रिंटर को भेजा गया';
  }

  @override
  String get helpRam =>
      'फ़ोन में कितनी RAM है। Settings > About phone में मिलेगी। उदाहरण: 6GB।';

  @override
  String get helpRom =>
      'फ़ोन में कितनी स्टोरेज है। Settings > Storage में मिलेगी। उदाहरण: 128GB। ज़्यादा स्टोरेज वाला फ़ोन ज़्यादा दाम में बिकता है।';

  @override
  String get helpPurchaseDate =>
      'जिस दिन आपने यह फ़ोन ख़रीदा। आज की तारीख़ पहले से भरी है — दूसरे दिन ख़रीदा हो तभी बदलें।';

  @override
  String get helpSupplier =>
      'सिर्फ़ तब, जब डीलर या दूसरी दुकान से ख़रीदा हो। ग्राहक ने बेचा हो तो खाली छोड़ दें।';

  @override
  String get helpSellerSearch =>
      'बेचने वाले का नाम या फ़ोन नंबर लिखें। अगर वे पहले दुकान आ चुके हैं, तो नीचे दिखेंगे — सब कुछ भरने के लिए छुएँ।';

  @override
  String get helpAltPhone => 'पहला नंबर बंद हो तो बेचने वाले का दूसरा नंबर।';

  @override
  String get helpIdType =>
      'बेचने वाले ने कौन-सा पहचान पत्र दिखाया — आधार, PAN, ड्राइविंग लाइसेंस या वोटर आईडी।';

  @override
  String get helpIdNumber => 'उस पहचान पत्र पर छपा नंबर।';

  @override
  String get helpIdCardPhotos =>
      'बेचने वाले के पहचान पत्र की आगे और पीछे की फ़ोटो। बाद में पुलिस पूछे तो ये साबित करती हैं कि फ़ोन किसने बेचा।';

  @override
  String get helpGradeDetails =>
      'फ़ोन की हालत के बारे में कुछ शब्द, ताकि अगला व्यक्ति दोबारा जाँचे बिना जान ले।';

  @override
  String get helpSerialApple =>
      'Settings > General > About में सीरियल नंबर। हर iPhone के लिए ज़रूरी है।';

  @override
  String get navTasks => 'काम';

  @override
  String get navMyTasks => 'मेरे काम';

  @override
  String get tasksCouldNotLoad => 'काम लोड नहीं हो सके';

  @override
  String get taskTabToDo => 'करना है';

  @override
  String get taskTabDone => 'हो गया';

  @override
  String get taskFreqDaily => 'रोज़';

  @override
  String get taskFreqWeekly => 'हर हफ़्ते';

  @override
  String get taskFreqMonthly => 'हर महीने';

  @override
  String get taskFreqOnce => 'एक बार';

  @override
  String get taskTabUnassigned => 'किसी को नहीं';

  @override
  String get taskPriorityLow => 'कम';

  @override
  String get taskPriorityMedium => 'मध्यम';

  @override
  String get taskPriorityHigh => 'ज़रूरी';

  @override
  String get taskAdd => 'काम जोड़ें';

  @override
  String get taskNew => 'नया काम';

  @override
  String get taskEdit => 'काम बदलें';

  @override
  String get taskTitleLabel => 'क्या करना है';

  @override
  String get taskDescriptionLabel => 'और जानकारी';

  @override
  String get taskAssignLabel => 'कौन करेगा';

  @override
  String get taskFrequencyLabel => 'कितनी बार';

  @override
  String get taskPriorityLabel => 'कितना ज़रूरी';

  @override
  String get taskDueLabel => 'कब तक करना है';

  @override
  String get taskPickDate => 'दिन चुनें';

  @override
  String get taskMarkDone => 'हो गया';

  @override
  String get taskUndo => 'वापस लें';

  @override
  String get taskOverdue => 'देर हो गई';

  @override
  String taskDueOn(String date) {
    return '$date तक करना है';
  }

  @override
  String get taskNobodySees => 'किसी को नहीं दिया — स्टाफ़ को अभी नहीं दिखेगा';

  @override
  String get taskAllStaff => 'सब लोग';

  @override
  String get taskDelete => 'हटाएँ';

  @override
  String get taskDeleteConfirm => 'यह काम हटाएँ?';

  @override
  String get taskSaved => 'काम सेव हो गया';

  @override
  String get taskNoTasks => 'यहाँ कोई काम नहीं';

  @override
  String get taskBlockNoTitle => 'लिखें कि क्या करना है।';

  @override
  String get taskBlockNoDueDate => 'चुनें कि यह किस दिन तक करना है।';

  @override
  String get taskBlockAdminOnly => 'सिर्फ़ दुकान का मालिक काम बदल सकता है।';

  @override
  String get taskBlockNotYours => 'यह काम किसी और का है।';

  @override
  String get helpTaskTitle =>
      'काम कुछ आसान शब्दों में लिखें। उदाहरण: शोकेस साफ़ करें।';

  @override
  String get helpTaskAssign =>
      'वह स्टाफ़ जिसे यह काम करना है। सिर्फ़ उसी के फ़ोन पर दिखेगा। किसी को नहीं चुना तो किसी स्टाफ़ को नहीं दिखेगा।';

  @override
  String get helpTaskFrequency =>
      'काम कितनी बार वापस आता है। रोज़: हर सुबह फिर करना है। हर हफ़्ते: हफ़्ते में एक बार। हर महीने: महीने में एक बार। एक बार: एक बार किया तो ख़त्म।';

  @override
  String get helpTaskPriority =>
      'ज़रूरी काम सबसे ऊपर और लाल रंग में दिखते हैं। ज़रूरी सिर्फ़ उन कामों के लिए रखें जो रुक नहीं सकते।';

  @override
  String get helpTaskDue =>
      'यह काम ख़त्म करने का आख़िरी दिन। इस दिन के बाद देर हो गई दिखेगा।';

  @override
  String stockOnHand(String count) {
    return '$count मौजूद';
  }

  @override
  String stockSellingFor(String amount) {
    return 'बिक्री ₹$amount';
  }

  @override
  String stockPaidFor(String amount) {
    return 'दिए ₹$amount';
  }

  @override
  String addAsNewCustomer(String value) {
    return '\"$value\" को नए ग्राहक के रूप में जोड़ें';
  }

  @override
  String addAsNewBrand(String value) {
    return '\"$value\" को नए ब्रांड के रूप में जोड़ें';
  }

  @override
  String addAsNewModel(String value) {
    return '\"$value\" को नए मॉडल के रूप में जोड़ें';
  }

  @override
  String addAsNewRam(String value) {
    return '\"$value\" को नए RAM साइज़ के रूप में जोड़ें';
  }

  @override
  String addAsNewRom(String value) {
    return '\"$value\" को नए स्टोरेज साइज़ के रूप में जोड़ें';
  }

  @override
  String addAsNewColour(String value) {
    return '\"$value\" को नए रंग के रूप में जोड़ें';
  }

  @override
  String addAsNewSupplier(String value) {
    return '\"$value\" को नए सप्लायर के रूप में जोड़ें';
  }

  @override
  String get sellerSearchLabel => 'बेचने वाला';

  @override
  String get sellerSearchHint => 'नाम या फ़ोन नंबर लिखें';

  @override
  String get noMatchingRecord => 'कुछ नहीं मिला';

  @override
  String couldNotAddToList(String error) {
    return 'दुकान की सूची में नहीं जुड़ सका: $error';
  }

  @override
  String get signatureLabel => 'बेचने वाले के हस्ताक्षर';

  @override
  String get signatureClear => 'फिर से हस्ताक्षर करें';

  @override
  String get signatureHint => 'यहाँ उँगली से हस्ताक्षर करें';

  @override
  String get signatureOnRecord => 'पहले ही हस्ताक्षर हो चुके हैं';

  @override
  String get imeiScanTitle => 'IMEI स्कैन करें';

  @override
  String get imeiScanPoint =>
      'IMEI बारकोड की ओर कैमरा करें: डिब्बे पर, बैटरी के नीचे, या *#06# डायल करने के बाद फ़ोन की स्क्रीन पर।';

  @override
  String get imeiScanPointPhone =>
      'फ़ोन चालू होता है? *#06# डायल करें और स्क्रीन पर दिख रहा बारकोड स्कैन करें। नहीं तो फ़ोन पर लगा IMEI स्टिकर स्कैन करें।';

  @override
  String noModelsYet(String brand) {
    return '$brand के मॉडल अभी सेव नहीं हैं। एक बार टाइप करें, अगली बार यहीं दिखेगा।';
  }

  @override
  String get serialScanTitle => 'सीरियल नंबर स्कैन करें';

  @override
  String get serialScanPoint =>
      'डिब्बे या लेबल पर \"Serial No.\" के पास वाले बारकोड की ओर कैमरा करें।';

  @override
  String get serialScanAgain => 'फिर से स्कैन करें';

  @override
  String get serialScanNoCamera => 'कैमरा नहीं चल रहा। सीरियल नंबर टाइप करें।';

  @override
  String get savingNow => 'सेव हो रहा है…';

  @override
  String get emailNeeded => 'आपका ईमेल चाहिए';

  @override
  String get passwordNeeded => 'आपका पासवर्ड चाहिए';

  @override
  String get printingNow => 'प्रिंट हो रहा है…';

  @override
  String get loadingData => 'आपका डेटा ला रहे हैं…';

  @override
  String get loadingStill => 'अभी भी काम चल रहा है…';

  @override
  String get loadingAlmost => 'बस हो ही गया…';

  @override
  String get loadingSlow => 'इंटरनेट धीमा है? थोड़ा रुकिए…';

  @override
  String get loadingRepairs => 'रिपेयर ला रहे हैं…';

  @override
  String get loadingPhones => 'फ़ोन ला रहे हैं…';

  @override
  String get loadingBills => 'बिल ला रहे हैं…';

  @override
  String get loadingCustomers => 'ग्राहक ला रहे हैं…';

  @override
  String get loadingProducts => 'सामान ला रहे हैं…';

  @override
  String get loadingEnquiries => 'पूछताछ ला रहे हैं…';

  @override
  String get loadingTasks => 'काम ला रहे हैं…';

  @override
  String get loadingRecord => 'खोल रहे हैं…';

  @override
  String get loadingStaff => 'स्टाफ़ ला रहे हैं…';

  @override
  String get loadingRatings => 'रेटिंग ला रहे हैं…';

  @override
  String get loadingSearch => 'खोज रहे हैं…';

  @override
  String get loadingPrinters => 'प्रिंटर ढूँढ रहे हैं…';

  @override
  String get loadingOlder => 'पुराने बिल और काम ला रहे हैं…';

  @override
  String get readNumbersButton => 'नंबर पढ़ें';

  @override
  String get readingNumbers => 'नंबर पढ़ रहे हैं…';

  @override
  String get readNoImei =>
      'फ़ोटो में IMEI नहीं मिला। फ़ोन पास और साफ़ रखकर फिर कोशिश करें, या टाइप करें।';

  @override
  String get readNoSerial =>
      'फ़ोटो में सीरियल नंबर नहीं मिला। पास से फिर कोशिश करें, या टाइप करें।';

  @override
  String readFailed(String reason) {
    return 'कैमरा पढ़ नहीं सका: $reason';
  }

  @override
  String get tourWelcomeTitle => 'आपके दुकान ऐप में स्वागत है';

  @override
  String get tourWelcomeBody =>
      'हर पेज किस काम का है, एक मिनट में देखें। आगे दबाएँ, या कभी भी छोड़ें। सेटिंग्स से इसे फिर देख सकते हैं।';

  @override
  String get tourSearchTitle => 'कुछ भी खोजें';

  @override
  String get tourSearchBody =>
      'नाम, फ़ोन नंबर, IMEI, जॉब नंबर या बिल नंबर लिखें। स्कैन बटन लेबल या IMEI बारकोड पढ़ता है।';

  @override
  String get tourTodayTitle => 'आज की कमाई';

  @override
  String get tourTodayBody =>
      'आज जो पैसा आया, UPI, नकद और कार्ड में बँटा हुआ। आँख वाला बटन रकम छिपाता है। रोज़नामचा आज का पूरा हिसाब खोलता है (सिर्फ़ मालिक के लिए)।';

  @override
  String get tourActionsTitle => 'यहाँ से शुरू करें';

  @override
  String get tourActionsBody =>
      'काउंटर के चार काम: नई बिक्री, नया रिपेयर, फ़ोन ख़रीदना और पूछताछ लिखना।';

  @override
  String get tourQueueTitle => 'आपका इंतज़ार कर रहे रिपेयर';

  @override
  String get tourQueueBody =>
      'देर वाले, आज देने वाले और तैयार काम। दबाकर देखें; कार्ड से ही ग्राहक को कॉल या WhatsApp करें।';

  @override
  String get tourNavTitle => 'पेज बदलें';

  @override
  String get tourNavBody =>
      'होम, मोबाइल, रिपेयर, बिक्री और \"और\" हर पेज पर यहीं रहते हैं। सेटिंग्स \"और\" के अंदर है।';

  @override
  String get tourStockTitle => 'स्टॉक में फ़ोन';

  @override
  String get tourStockBody =>
      'कितने फ़ोन हैं, कितने में बिकेंगे और उनमें कितना मुनाफ़ा है।';

  @override
  String get tourStockTabsTitle => 'स्टॉक में, बिक चुके';

  @override
  String get tourStockTabsBody =>
      'बदलने के लिए दबाएँ। हर फ़ोन अपनी क़ीमत, मुनाफ़ा और कितने दिन से रखा है, दिखाता है।';

  @override
  String get tourBuyTitle => 'फ़ोन ख़रीदना';

  @override
  String get tourBuyBody =>
      'पाँच छोटे क़दम: बेचने वाला, फ़ोन, हालत, पैसा, फ़ोटो। आख़िर में क़ीमत का लेबल छपता है।';

  @override
  String get tourRepairsTitle => 'हर रिपेयर, उसकी स्थिति के हिसाब से';

  @override
  String get tourRepairsBody =>
      'खुले, आज के, देर वाले, तैयार। काम खोलकर स्थिति बदलें, पैसा लगाएँ और फ़ोन लौटाएँ।';

  @override
  String get tourNewRepairTitle => 'रिपेयर लेना';

  @override
  String get tourNewRepairBody =>
      'फ़ोन नंबर, ब्रांड, मॉडल और क्या ख़राबी है। सेव और प्रिंट से ग्राहक को जॉब कार्ड मिलता है।';

  @override
  String get tourBillsTitle => 'बिल';

  @override
  String get tourBillsBody =>
      'पूरे हुए बिल, ड्राफ़्ट और रद्द बिल। बिना इंटरनेट भी बिल पूरा कर सकते हैं; इंटरनेट आते ही अपने आप पूरा होगा।';

  @override
  String get tourNewBillTitle => 'नया बिल';

  @override
  String get tourNewBillBody =>
      'स्टॉक से फ़ोन, एक्सेसरी या लिखी हुई लाइन जोड़ें, पैसा लें और बिल भेजें।';

  @override
  String get tourSettingsTitle => 'सेटिंग्स';

  @override
  String get tourSettingsBody =>
      'दुकान की सूचियाँ, लेबल प्रिंटर और भाषा। यह टूर भी यहीं \'मदद\' में है।';

  @override
  String get tourDoneTitle => 'टूर पूरा हुआ';

  @override
  String get tourDoneBody =>
      'बॉक्स के अंदर वाले (i) बटन हर चीज़ समझाते हैं। जो बटन सबसे ज़्यादा चाहिए, वहीं से शुरू करें।';

  @override
  String get tourSkip => 'छोड़ें';

  @override
  String get tourBack => 'पीछे';

  @override
  String get tourNext => 'आगे';

  @override
  String get tourDone => 'हो गया';

  @override
  String get tourOfferTitle => 'नए हैं?';

  @override
  String get tourOfferBody =>
      'एक मिनट का टूर: हर पेज किस काम का है और कहाँ दबाना है।';

  @override
  String get tourOfferStart => 'दिखाइए';

  @override
  String get tourOfferLater => 'अभी नहीं';

  @override
  String get setGroupHelp => 'मदद';

  @override
  String get settingsTour => 'ऐप टूर';

  @override
  String get settingsTourSub => 'हर पेज कैसे काम करता है, क़दम-दर-क़दम देखें';

  @override
  String tourStepOf(int n, int total) {
    return '$total में से $n';
  }

  @override
  String get tourChRepairTitle => 'रिपेयर लेना';

  @override
  String get tourChRepairBlurb => 'जॉब कार्ड भरें, फिर फ़ोन लौटने तक काम देखें';

  @override
  String get tourRepair1T => 'स्थिति के हिसाब से रिपेयर';

  @override
  String get tourRepair1B =>
      'खुले, आज के, देर वाले, तैयार। टैब दबाकर वे काम देखें। किसी काम को दाएँ खींचें तो ग्राहक को कॉल, बाएँ खींचें तो WhatsApp।';

  @override
  String get tourRepair2T => 'नया रिपेयर';

  @override
  String get tourRepair2B =>
      'यह नया रिपेयर शुरू करता है। देखिए: टूर अभ्यास डेटा से एक भरेगा।';

  @override
  String get tourRepair3T => 'ग्राहक खोजें';

  @override
  String get tourRepair3B =>
      'नाम या नंबर लिखें। पहले आए ग्राहक दिखेंगे, उन्हें दबाएँ। नया हो तो जोड़ें दबाएँ।';

  @override
  String get tourRepair4T => 'नया ग्राहक';

  @override
  String get tourRepair4B =>
      'सिर्फ़ नाम और 10 अंकों का नंबर चाहिए। पता ज़रूरी नहीं।';

  @override
  String get tourRepair5T => 'ब्रांड';

  @override
  String get tourRepair5B =>
      'बॉक्स के नीचे की पंक्ति में दबाएँ, या नया लिखें; वह सूची में जुड़ जाएगा।';

  @override
  String get tourRepair6T => 'मॉडल';

  @override
  String get tourRepair6B =>
      'ब्रांड चुनते ही उसके मॉडल पंक्ति में आते हैं। एक दबाएँ।';

  @override
  String get tourRepair7T => 'IMEI नंबर';

  @override
  String get tourRepair7B =>
      'डिब्बे से नहीं, फ़ोन से (*#06#)। कैमरा बटन स्कैन करता है।';

  @override
  String get tourRepair8T => 'लॉक';

  @override
  String get tourRepair8B =>
      'कैसे लॉक है और कोड क्या है, ताकि फ़ोन जाँचा जा सके।';

  @override
  String get tourRepair9T => 'क्या ख़राबी है';

  @override
  String get tourRepair9B =>
      'एक या ज़्यादा दबाएँ; लिखने से बाक़ी मिलते हैं। जॉब कार्ड और बिल इन्हीं से बनते हैं।';

  @override
  String get tourRepair10T => 'अनुमान';

  @override
  String get tourRepair10B =>
      'जो क़ीमत बताई। एडवांस और पुर्ज़ों का ख़र्च नीचे।';

  @override
  String get tourRepair11T => 'वादे की तारीख़';

  @override
  String get tourRepair11B => 'कब वापस मिलेगा। देर वाले काम होम पर दिखते हैं।';

  @override
  String get tourRepair12T => 'सेव';

  @override
  String get tourRepair12B =>
      'सेव करें, या जॉब कार्ड के लिए सेव और प्रिंट। खाली बॉक्स लाल होकर वहीं कर्सर जाता है।';

  @override
  String get tourRepair13T => 'एक काम का पेज';

  @override
  String get tourRepair13B =>
      'काम आगे बढ़े तो स्थिति दबाएँ। तैयार करने पर ग्राहक को WhatsApp भेज सकते हैं।';

  @override
  String get tourRepair15T => 'सौंपने से पहले';

  @override
  String get tourRepair15B =>
      'कितनी जाँच हो गईं। इसे दबाएँ, या फ़ोन वापस दें, तो सौंपने का पेज खुलेगा।';

  @override
  String get tourRepair16T => 'सौंपना';

  @override
  String get tourRepair16B =>
      'हर जाँच पर टिक करें, क़ीमत और भुगतान का तरीक़ा पक्का करें, फिर एक बटन से सौंप दें। कुछ छूटा तो वहीं ले जाएगा।';

  @override
  String get tourRepair14T => 'पैसा, पुर्ज़े, वापसी';

  @override
  String get tourRepair14B =>
      'पैसा तय करें, स्टॉक से पुर्ज़े लें, प्रिंट करें, और चेकलिस्ट के बाद फ़ोन लौटाएँ।';

  @override
  String get tourChBuyTitle => 'फ़ोन ख़रीदना';

  @override
  String get tourChBuyBlurb => 'बेचने वाले से क़ीमत लेबल तक पाँच क़दम';

  @override
  String get tourBuy1T => 'फ़ोन ख़रीदना';

  @override
  String get tourBuy1B => 'छह छोटे क़दम। देखिए: टूर अभ्यास डेटा से एक भरेगा।';

  @override
  String get tourBuy2T => '1 · बेचने वाला';

  @override
  String get tourBuy2B =>
      'नाम या नंबर से खोजकर दबाएँ, या नया जोड़ें। उनकी ID \'और जानकारी\' में।';

  @override
  String get tourBuy3T => '2 · फ़ोन';

  @override
  String get tourBuy3B =>
      'ब्रांड, मॉडल, RAM और स्टोरेज — पंक्ति में एक-एक टैप।';

  @override
  String get tourBuy4T => 'चुने गए';

  @override
  String get tourBuy4B => 'गहरा नीला = चुना हुआ। ग़लत टैप एक और टैप से ठीक।';

  @override
  String get tourBuy5T => 'IMEI और सीरियल';

  @override
  String get tourBuy5B =>
      'डिब्बा स्कैन करें, या कैमरे से स्क्रीन के नंबर पढ़ें। iPhone का सीरियल भी चाहिए।';

  @override
  String get tourBuy6T => '3 · हालत';

  @override
  String get tourBuy6B =>
      'जो काम नहीं करता उसे चिह्नित करें। A–D ग्रेड अपने आप बनता है; बैटरी हेल्थ भी यहीं।';

  @override
  String get tourBuy7T => '4 · पैसा';

  @override
  String get tourBuy7B =>
      'कितना दिया और कितने में बिकेगा। लिखते ही मुनाफ़ा दिखता है।';

  @override
  String get tourBuy8T => '5 · फ़ोटो';

  @override
  String get tourBuy8B =>
      'आगे-पीछे की फ़ोटो, बेचने वाले की ID और साइन। सेव करने पर क़ीमत लेबल छपता है।';

  @override
  String get tourBuy9T => 'एक फ़ोन का पेज';

  @override
  String get tourBuy9B => 'बिल पर बेचें, रिपेयर में भेजें, या लेबल फिर छापें।';

  @override
  String get tourChBillTitle => 'बिल बनाना';

  @override
  String get tourChBillBlurb => 'कौन, क्या, कैसे पैसा दिया, फिर बिल';

  @override
  String get tourBill1T => 'बिल';

  @override
  String get tourBill1B => 'पूरे हुए बिल, ड्राफ़्ट और रद्द बिल।';

  @override
  String get tourBill2T => 'कौन ख़रीद रहा है';

  @override
  String get tourBill2B =>
      'नाम या नंबर लिखकर खोजें। नया ग्राहक आपके ग्राहकों में जुड़ जाएगा।';

  @override
  String get tourBill3T => 'क्या ख़रीद रहे हैं';

  @override
  String get tourBill3B => 'स्टॉक से फ़ोन, एक्सेसरी, या लिखी लाइन जोड़ें।';

  @override
  String get tourBill4T => 'कैसे पैसा दिया';

  @override
  String get tourBill4B => 'नकद, UPI या कार्ड: एक टैप।';

  @override
  String get tourBill5T => 'अभी दिया';

  @override
  String get tourBill5B =>
      'पूरी रक़म के लिए खाली छोड़ें। कम हो तो बाक़ी उधार में रहेगा।';

  @override
  String get tourBill6T => 'बिक्री पूरी करें';

  @override
  String get tourBill6B =>
      'बिल नंबर मिलता है और फ़ोन स्टॉक से निकलता है। बाद में पूरा करना हो तो तीन बिंदु दबाएँ और ड्राफ़्ट रखें।';

  @override
  String get tourBill7T => 'एक बिल का पेज';

  @override
  String get tourBill7B => 'बिल भेजें या छापें, बाक़ी पैसा लें, या रद्द करें।';

  @override
  String get tourChCustomersTitle => 'ग्राहक';

  @override
  String get tourChCustomersBlurb => 'जिसने ख़रीदा, बेचा या फ़ोन छोड़ा — सब';

  @override
  String get tourCustomers1T => 'ग्राहक';

  @override
  String get tourCustomers1B =>
      'नाम या नंबर से खोजें। दबाने पर उनका पेज खुलता है।';

  @override
  String get tourCustomers2T => 'किसी को जोड़ना';

  @override
  String get tourCustomers2B =>
      'सिर्फ़ नंबर ज़रूरी है। ID और पता तब, जब वे फ़ोन बेचें।';

  @override
  String get tourCustomers3T => 'एक ग्राहक का पेज';

  @override
  String get tourCustomers3B =>
      'कॉल या WhatsApp करें, उनका स्टोर क्रेडिट, और उनके सारे रिपेयर, बिल, पूछताछ।';

  @override
  String get tourChProductsTitle => 'सामान और स्टॉक';

  @override
  String get tourChProductsBlurb =>
      'एक्सेसरी और पुर्ज़े: शेल्फ़ पर क्या है, क्या मँगाना है';

  @override
  String get tourProducts1T => 'सामान';

  @override
  String get tourProducts1B => 'आपकी एक्सेसरी और पुर्ज़े। नाम या कोड से खोजें।';

  @override
  String get tourProducts2T => 'कम हो रहा है';

  @override
  String get tourProducts2B => 'मँगाने की सूची सप्लायर को WhatsApp पर भेजें।';

  @override
  String get tourProducts3T => 'सामान जोड़ना';

  @override
  String get tourProducts3B =>
      'नाम, बिक्री क़ीमत और श्रेणी। शेल्फ़ की गिनती शून्य से।';

  @override
  String get tourProducts4T => 'एक सामान का पेज';

  @override
  String get tourProducts4B => 'स्टॉक आया, ख़राब, गिनती, और उसका लेबल।';

  @override
  String get tourChEnquiriesTitle => 'पूछताछ';

  @override
  String get tourChEnquiriesBlurb =>
      'लोगों ने क्या माँगा लिखें और वापस कॉल करें';

  @override
  String get tourEnquiries1T => 'पूछताछ';

  @override
  String get tourEnquiries1B =>
      'जिन्होंने ऐसी चीज़ माँगी जो अभी नहीं थी। आते ही कॉल करें।';

  @override
  String get tourEnquiries2T => 'एक लिखना';

  @override
  String get tourEnquiries2B =>
      'नंबर, किस बारे में, और क्या पूछा। फ़ॉलो-अप तारीख़ याद दिलाएगी।';

  @override
  String get tourEnquiries3T => 'नतीजा क्या रहा';

  @override
  String get tourEnquiries3B =>
      'जीता, हारा या खुला चिह्नित करें; यहीं से रिपेयर शुरू करें।';

  @override
  String get tourChMoneyTitle => 'पैसा और रिपोर्ट';

  @override
  String get tourChMoneyBlurb => 'क्या आया, कैसे, और किसका बाक़ी है';

  @override
  String get tourMoney1T => 'रिपोर्ट';

  @override
  String get tourMoney1B =>
      'समय चुनें: आज, यह हफ़्ता, यह महीना, या अपनी तारीख़ें।';

  @override
  String get tourMoney2T => 'कैसे आया';

  @override
  String get tourMoney2B =>
      'नकद, UPI और कार्ड — गल्ले और बैंक से मिलाने के लिए।';

  @override
  String get tourMoney3T => 'भेजें';

  @override
  String get tourMoney3B => 'रिपोर्ट WhatsApp पर भेजें, या सेव करें।';

  @override
  String get tourMoney5T => 'बाहर गया पैसा';

  @override
  String get tourMoney5B =>
      'दुकान किस चीज़ के पैसे देती है, लिखें: पार्ट्स, चाय, किराया। आज और इस महीने का खर्च ऊपर दिखता है।';

  @override
  String get tourMoney6T => 'एक जोड़ना';

  @override
  String get tourMoney6B =>
      'रक़म, फिर किसके लिए। नकद और आज पहले से चुने हैं — चाय के लिए रक़म और दो टैप काफ़ी।';

  @override
  String get tourMoney7T => 'कितना बचा';

  @override
  String get tourMoney7B =>
      'रिपोर्ट खर्च घटा देती है। गल्ले में बची नकदी वही है जो बंद करते समय गिननी है।';

  @override
  String get tourMoney4T => 'बाक़ी पैसा';

  @override
  String get tourMoney4B =>
      'जिनके बिल पर पैसा बाक़ी है। याद दिलाएँ — विनम्र WhatsApp भेजता है।';

  @override
  String get tourMoneyOutsideT => 'बाहर का काम';

  @override
  String get tourMoneyOutsideB =>
      'जिन्होंने दुकान के बाहर मरम्मत का काम किया: क्या तय हुआ, कितना दिया और कितना बाकी है। एक काम का दें, या किसी व्यक्ति का सब एक साथ।';

  @override
  String get tourChLabelsTitle => 'लेबल, स्कैनर और खोज';

  @override
  String get tourChLabelsBlurb => 'स्टिकर, IMEI या किसी शब्द से कुछ भी ढूँढें';

  @override
  String get tourLabels1T => 'सब कुछ खोजें';

  @override
  String get tourLabels1B =>
      'नाम, नंबर, IMEI, जॉब या बिल — रिपेयर, फ़ोन, बिल और ग्राहकों में।';

  @override
  String get tourLabels2T => 'स्कैनर';

  @override
  String get tourLabels2B =>
      'लेबल या IMEI स्कैन करें — जिसका है वह खुलेगा, या रिपेयर/ख़रीद शुरू होगी।';

  @override
  String get tourLabels3T => 'लेबल';

  @override
  String get tourLabels3B =>
      'छपा हर नंबर और वह किस पर है। यहीं से दोबारा छापें।';

  @override
  String get tourChTeamTitle => 'स्टाफ़, काम और रेटिंग';

  @override
  String get tourChTeamBlurb => 'आपकी टीम, उनके काम, और ग्राहकों की राय';

  @override
  String get tourTeam1T => 'स्टाफ़';

  @override
  String get tourTeam1B =>
      'ईमेल से स्टाफ़ या एडमिन बुलाएँ। अनुमति बिना स्टाफ़ लागत नहीं देखता।';

  @override
  String get tourTeam2T => 'काम';

  @override
  String get tourTeam2B =>
      'टीम के काम, एक बार या बार-बार। हर कोई अपने देखता है।';

  @override
  String get tourTeam3T => 'रेटिंग';

  @override
  String get tourTeam3B =>
      'रिपेयर के बाद ग्राहकों ने क्या कहा — तैयार होने पर भेजे लिंक से।';

  @override
  String get tourChSettingsTitle => 'सेटिंग्स';

  @override
  String get tourChSettingsBlurb => 'आपकी सूचियाँ, लेबल प्रिंटर, भाषा और भी';

  @override
  String get tourSettings1T => 'मदद';

  @override
  String get tourSettings1B => 'सारे टूर यहीं, कभी भी।';

  @override
  String get tourSettings2T => 'आपकी सूचियाँ';

  @override
  String get tourSettings2B =>
      'ब्रांड, मॉडल, RAM, रंग, शिकायतें: फ़ॉर्म की पंक्तियाँ इन्हीं से।';

  @override
  String get tourSettings3T => 'लेबल प्रिंटर';

  @override
  String get tourSettings3B =>
      'ब्लूटूथ लेबल प्रिंटर जोड़ें और टेस्ट लेबल छापें।';

  @override
  String get tourSettings4T => 'सार्वजनिक वेब पता';

  @override
  String get tourSettings4B =>
      'वैकल्पिक। इसके बिना भी रेटिंग लिंक चलते हैं। अपनी वेबसाइट हो तभी यहाँ डालें।';

  @override
  String get tourChAroundTitle => 'ऐप में घूमना';

  @override
  String get tourChAroundBlurb => 'हर पेज किस काम का है और कहाँ दबाना है';

  @override
  String get tourThisPage => 'इस पेज का टूर';

  @override
  String get tourMenuTitle => 'ऐप टूर';

  @override
  String get tourPractice => 'अभ्यास डेटा: यहाँ कुछ भी सेव नहीं होता';

  @override
  String get tourFilling => 'टूर इसे भर रहा है…';

  @override
  String get shortcutNewBill => 'नया बिल';

  @override
  String get reminderMorningTitle => 'आज दुकान पर';

  @override
  String get setGroupReminders => 'रिमाइंडर';

  @override
  String get settingsReminders => 'सुबह का रिमाइंडर';

  @override
  String get remindersHelp =>
      'दुकान खुलते समय यह फ़ोन दिन का हाल बताएगा: आज देने वाले, देर वाले और तैयार रिपेयर, और वापस कॉल करने वाली पूछताछ। फ़ोन ने आख़िरी बार जो देखा उसी से — रोज़ ऐप खोलें।';

  @override
  String get remindersOff => 'इस फ़ोन पर बंद';

  @override
  String reminderDue(int n) {
    return 'आज $n';
  }

  @override
  String reminderLate(int n) {
    return 'देर $n';
  }

  @override
  String reminderReady(int n) {
    return 'लौटाने को तैयार $n';
  }

  @override
  String reminderRingBack(int n) {
    return 'वापस कॉल $n';
  }

  @override
  String reminderRingBackTitle(String name) {
    return 'वापस कॉल करें: $name';
  }

  @override
  String get exportCsv => 'एक्सपोर्ट';

  @override
  String get exportBills => 'बिल, स्प्रेडशीट में (CSV)';

  @override
  String get exportRepairs => 'रिपेयर, स्प्रेडशीट में (CSV)';

  @override
  String exportFailed(String reason) {
    return 'एक्सपोर्ट नहीं हो सका: $reason';
  }

  @override
  String get exportStock => 'आज स्टॉक में फ़ोन (CSV)';

  @override
  String reminderReorder(int n) {
    return 'दोबारा मँगाने $n';
  }

  @override
  String get imeiScanSecond =>
      'एक फ़ोन में दो IMEI हो सकते हैं। दूसरा भी स्कैन करें, या हो गया दबाएँ।';

  @override
  String get imeiScanBoth => 'दोनों IMEI स्कैन हो गए।';

  @override
  String get imeiScanNoCamera => 'कैमरा नहीं चल रहा। IMEI टाइप करें।';

  @override
  String get imeiScanDone => 'हो गया';

  @override
  String get declarationTitle => 'बेचने वाले की घोषणा';

  @override
  String get declarationAgreed => 'बेचने वाले ने यह सब सुना और माना';

  @override
  String get idCheckedTitle => 'सरकारी फ़ोटो पहचान पत्र देखा गया';

  @override
  String get idCheckedHint =>
      'आपने बेचने वाले का आधार, पैन, वोटर आईडी या लाइसेंस देखा।';

  @override
  String get helpDeclaration =>
      'अगर फ़ोन चोरी का निकले तो यह दुकान को बचाता है। हर पंक्ति बेचने वाले को ज़ोर से पढ़ें। जब वे मान जाएँ, तो बॉक्स पर टिक करें और उँगली से हस्ताक्षर करवाएँ।';

  @override
  String get purchaseTerm1 =>
      'मैं इस फ़ोन का कानूनी मालिक हूँ और मुझे इसे बेचने का अधिकार है।';

  @override
  String get purchaseTerm2 =>
      'यह फ़ोन चोरी का या खोया हुआ नहीं है, गैरकानूनी तरीके से नहीं लिया गया, और किसी पुलिस शिकायत, FIR या अदालती मामले में नहीं है।';

  @override
  String get purchaseTerm3 =>
      'इस फ़ोन पर कोई लोन, EMI, बीमा दावा या किसी और का दावा नहीं है।';

  @override
  String get purchaseTerm4 =>
      'मैंने अपना निजी डेटा हटा दिया है, हर अकाउंट (Google, iCloud, Mi, Samsung और अन्य) से साइन आउट कर लिया है और हर स्क्रीन लॉक हटा दिया है।';

  @override
  String get purchaseTerm5 =>
      'मैं यह फ़ोन अपनी मर्ज़ी से, ऊपर लिखी रकम पर बेच रहा/रही हूँ, और मुझे वह पूरी रकम मिल गई है।';

  @override
  String get purchaseTerm6 =>
      'पैसे मिलते ही फ़ोन दुकान का हो जाता है। यह आख़िरी बिक्री है: यह मुझे वापस नहीं मिलेगा, और वापस ख़रीदने का कोई विकल्प नहीं है।';

  @override
  String get purchaseTerm7 =>
      'दुकान मुझसे पूछे बिना फ़ोन को तुरंत ठीक, नया या दोबारा बेच सकती है, और उस पर मेरा कोई दावा नहीं रहेगा।';

  @override
  String get purchaseTerm8 =>
      'इस बिक्री से पहले फ़ोन के मालिकाना हक़ या इस्तेमाल से दुकान पर आने वाले किसी भी नुकसान, दावे या कानूनी कार्रवाई की भरपाई मैं करूँगा/करूँगी।';

  @override
  String get purchaseTerm9 =>
      'मैंने वैध सरकारी फ़ोटो पहचान पत्र दिखाया है, और उसकी कॉपी इस फ़ॉर्म के साथ रखी गई है।';

  @override
  String get printNow => 'प्रिंट करें';

  @override
  String get printShare => 'भेजें (WhatsApp और अन्य)';

  @override
  String printFailed(String error) {
    return 'प्रिंट नहीं हो सका: $error';
  }

  @override
  String get printEnglishNote =>
      'कागज़ पर अंग्रेज़ी अक्षर ही छपते हैं: यहाँ तमिल या हिंदी लिखने पर वह कागज़ पर नहीं दिखेगा।';

  @override
  String get printLockCode => 'PIN या पैटर्न प्रिंट करें';

  @override
  String get printLockCodeHint =>
      'सिर्फ़ ग्राहक की सहमति हो तो। कार्ड काउंटर पर पड़ा रह सकता है।';

  @override
  String get printJobCardTitle => 'जॉब कार्ड';

  @override
  String get printFinalBillTitle => 'फ़ाइनल बिल';

  @override
  String get printBillTitle => 'बिल';

  @override
  String get printDeclarationTitle => 'ख़रीद घोषणा';

  @override
  String get printLabelTitle => 'लेबल';

  @override
  String get printLabelPdf => 'लेबल स्टिकर प्रिंट करें';

  @override
  String get scanWithCamera => 'कैमरे से स्कैन करें';

  @override
  String get scanPoint => 'कोड की ओर दिखाएँ';

  @override
  String get scanTypeNumber => 'नंबर टाइप करें';

  @override
  String get scanPhotoNoCode =>
      'इस फ़ोटो में कोड नहीं मिला। दूसरी फ़ोटो चुनें।';

  @override
  String get scanNoCamera => 'कैमरा नहीं चल रहा। नीचे नंबर टाइप करें।';

  @override
  String get scanTorch => 'टॉर्च';

  @override
  String get scanPointAtLabel =>
      'स्टिकर के बारकोड या IMEI बारकोड की ओर कैमरा करें।';

  @override
  String get scanOrType => 'या नंबर टाइप करें';

  @override
  String get patternDraw => 'उँगली से पैटर्न बनाएँ';

  @override
  String get patternClear => 'फिर से बनाएँ';

  @override
  String get patternTitle => 'ग्राहक का अनलॉक पैटर्न';

  @override
  String get contactCall => 'कॉल करें';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get contactNoNumber =>
      'इस रिकॉर्ड पर भेजने के लिए मोबाइल नंबर नहीं है।';

  @override
  String get contactCouldNotOpen => 'इस फ़ोन पर नहीं खुल सका।';

  @override
  String get contactRemind => 'WhatsApp पर याद दिलाएँ';

  @override
  String waHello(String name, String shop) {
    return 'नमस्ते $name, हम $shop से बोल रहे हैं।';
  }

  @override
  String waServiceReceived(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'नमस्ते $name, आपका $device (ऑर्डर $order) हमें मिल गया है। हम आपको बताते रहेंगे। - $shop';
  }

  @override
  String waServiceInProgress(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'नमस्ते $name, आपका $device (ऑर्डर $order) अभी ठीक किया जा रहा है। तैयार होते ही बताएँगे। - $shop';
  }

  @override
  String waServiceParts(String name, String device, String order, String shop) {
    return 'नमस्ते $name, आपके $device (ऑर्डर $order) के पार्ट्स का इंतज़ार है। आते ही बताएँगे। - $shop';
  }

  @override
  String waServiceApproval(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'नमस्ते $name, आपके $device (ऑर्डर $order) पर अतिरिक्त काम के लिए आपकी मंज़ूरी चाहिए। कृपया कॉल करें या आएँ। - $shop';
  }

  @override
  String waServiceReady(String name, String device, String order, String shop) {
    return 'नमस्ते $name, आपका $device (ऑर्डर $order) तैयार है। कृपया आकर ले जाएँ। - $shop';
  }

  @override
  String waServiceReturned(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'नमस्ते $name, आपका $device (ऑर्डर $order) वापस दे दिया गया है। $shop चुनने के लिए धन्यवाद।';
  }

  @override
  String owedByCount(int count) {
    return '$count ग्राहकों पर बकाया';
  }

  @override
  String waAllDueReminder(
    String name,
    String amount,
    String bills,
    String jobs,
    String shop,
  ) {
    return 'नमस्ते $name, विनम्र याद दिलाना है कि बिल $bills और मरम्मत $jobs पर कुल $amount अभी बाकी है। - $shop';
  }

  @override
  String waDueReminder(String name, String amount, String bill, String shop) {
    return 'नमस्ते $name, विनम्र याद दिलाना है कि बिल $bill पर $amount अभी बाकी है। - $shop';
  }

  @override
  String waEnquiry(String name, String shop, String about) {
    return 'नमस्ते $name, आपकी पूछताछ के बारे में $shop से: $about';
  }

  @override
  String get reportDayByDay => 'दिन-ब-दिन कमाई';

  @override
  String get reportDayByDayHint =>
      'पूरे हुए बिल। ख़ाली दिन जगह छोड़कर दिखता है।';

  @override
  String get reportWhatSold => 'सबसे ज़्यादा क्या बिका';

  @override
  String reportSoldCount(String count) {
    return '$count बिके';
  }

  @override
  String get reportNoSales => 'इस समय में कोई पूरा बिल नहीं।';

  @override
  String get shopDetailsTitle => 'आपकी दुकान';

  @override
  String get shopDetailsHint => 'हर बिल, जॉब कार्ड और घोषणा के ऊपर छपता है।';

  @override
  String get shopDetailsSaved => 'दुकान की जानकारी सेव हो गई';

  @override
  String get shopDetailsSave => 'दुकान की जानकारी सेव करें';

  @override
  String get navImportContacts => 'संपर्क जोड़ें';

  @override
  String get importHint =>
      'फ़ोन बुक या सूची चिपकाएँ। मोबाइल नंबर वाली हर पंक्ति एक ग्राहक बनेगी।';

  @override
  String get helpImport =>
      'अपने संपर्क या Excel, WhatsApp की सूची कॉपी करें, फिर चिपकाएँ दबाएँ। जोड़ें दबाने तक कुछ सेव नहीं होता। जो पहले से ग्राहक हैं, वे छोड़ दिए जाते हैं।';

  @override
  String get importPaste => 'चिपकाएँ';

  @override
  String get importRead => 'पढ़ें';

  @override
  String get importNoneFound => 'चिपकाए गए में कोई मोबाइल नंबर नहीं मिला।';

  @override
  String importSummary(String fresh, String skipped) {
    return '$fresh नए · $skipped पहले से ग्राहक';
  }

  @override
  String importAddAll(int count) {
    return '$count ग्राहक जोड़ें';
  }

  @override
  String importAdded(int count) {
    return '$count ग्राहक जोड़े गए';
  }

  @override
  String get photoTake => 'फ़ोटो लें';

  @override
  String get photoChoose => 'गैलरी से चुनें';

  @override
  String get navRatings => 'रेटिंग';

  @override
  String get rateTitle => 'अपनी मरम्मत को रेट करें';

  @override
  String get rateHowDidWeDo => 'हमारा काम कैसा रहा?';

  @override
  String get rateCommentHint => 'कुछ और कहना है?';

  @override
  String get rateSend => 'रेटिंग भेजें';

  @override
  String get rateThanks => 'धन्यवाद। आपकी रेटिंग भेज दी गई है।';

  @override
  String get rateAlreadyAnswered =>
      'इस काम की रेटिंग पहले ही दी जा चुकी है। धन्यवाद।';

  @override
  String get rateNotFound =>
      'यह रेटिंग लिंक मान्य नहीं है। दुकान द्वारा भेजा गया लिंक जांचें।';

  @override
  String get ratePickStars => 'रेटिंग चुनने के लिए सितारों पर टैप करें।';

  @override
  String get rateCommentTooLong => 'टिप्पणी 500 अक्षरों से कम रखें।';

  @override
  String get rateCouldNotSend =>
      'भेजा नहीं जा सका। कनेक्शन जांचें और फिर कोशिश करें।';

  @override
  String get askForRating => 'रेटिंग माँगें';

  @override
  String get sendRatingAgain => 'रेटिंग लिंक फिर से भेजें';

  @override
  String ratingReceived(int stars) {
    return 'ग्राहक ने 5 में से $stars दिए';
  }

  @override
  String get ratingNeedsWebAddress =>
      'रेटिंग लिंक भेजने के लिए सेटिंग्स में सार्वजनिक वेब पता सेट करें।';

  @override
  String get ratingLinkCopied =>
      'इस ऑर्डर पर व्हाट्सऐप नंबर नहीं है, इसलिए रेटिंग लिंक कॉपी किया गया।';

  @override
  String ratingsSummary(int answered, int sent) {
    return '$sent में से $answered ने जवाब दिया';
  }

  @override
  String get ratingsAverage => 'औसत';

  @override
  String get ratingsEmpty =>
      'अभी कोई रेटिंग नहीं। पूरी हुई रिपेयर से रेटिंग माँगें।';

  @override
  String get ratingWaiting => 'ग्राहक का इंतज़ार है';

  @override
  String get publicWebAddress => 'सार्वजनिक वेब पता';

  @override
  String get publicWebAddressTitle => 'ग्राहक लिंक';

  @override
  String get publicWebAddressHint =>
      'वैकल्पिक। इसके बिना भी रेटिंग लिंक इस ऐप के अपने मुफ़्त वेब पते पर चलते हैं। अपनी वेबसाइट हो तभी यहाँ डालें।';

  @override
  String get publicWebAddressSaved => 'वेब पता सहेजा गया';

  @override
  String get ratingsNoAnswerYet => 'अभी कोई जवाब नहीं';

  @override
  String ratingJob(String number) {
    return 'काम $number';
  }

  @override
  String get setButton => 'सेट करें';

  @override
  String get setWhatIsCharged => 'लिया जाने वाला शुल्क सेट करें';

  @override
  String chargedAmount(String amount) {
    return 'लिया गया ₹$amount';
  }

  @override
  String get printFinalBill => 'अंतिम बिल प्रिंट करें';

  @override
  String get printJobCard => 'जॉब कार्ड प्रिंट करें';

  @override
  String get handedBackPrintBill =>
      'वापस दे दिया — अंतिम बिल प्रिंट किया जा सकता है';

  @override
  String stillToCheck(String items) {
    return 'अभी जाँचना बाकी: $items';
  }

  @override
  String stillToCheckMore(String items, int count) {
    return 'अभी जाँचना बाकी: $items और $count अन्य';
  }

  @override
  String get cannotHandBackYet => 'इसे अभी वापस नहीं दिया जा सकता';

  @override
  String get markedSold => 'बिका हुआ चिह्नित किया';

  @override
  String get alreadySold => 'पहले ही बिक चुका';

  @override
  String get onBenchNotReady => 'मरम्मत में — बेचने के लिए तैयार नहीं';

  @override
  String get atLeastSixChars => 'कम से कम छह अक्षर';

  @override
  String get addACheck => 'एक जाँच जोड़ें';

  @override
  String get printServerSaved => 'प्रिंट सर्वर सहेजा गया';

  @override
  String get printServerHint =>
      'काउंटर पीसी पर छोटा सर्वर जो लेबल प्रिंटर से बात करता है। प्रिंट करना कभी सेव को नहीं रोकता — बंद प्रिंटर की सूचना दी जाती है, यह गलती नहीं है।';

  @override
  String get stockCountMatched =>
      'गिनती पहले से मेल खाती थी — कुछ दर्ज नहीं हुआ';

  @override
  String stockCorrectedTo(int count) {
    return '$count पर ठीक किया गया, अंतर इतिहास में दर्ज है';
  }

  @override
  String historyDisagrees(String ledger, String balance) {
    return 'इतिहास का जोड़ ₹$ledger है, ₹$balance नहीं। इस रिकॉर्ड को जाँचना होगा।';
  }

  @override
  String get offlineModeNote =>
      'ऑफ़लाइन मोड — कोई खाता नहीं, और इस सत्र के बाद कुछ भी सहेजा नहीं जाता। ऐप देखने के लिए एक भूमिका चुनें।';

  @override
  String checklistCollisions(String items) {
    return 'विराम चिह्न और अक्षरों का आकार हटाने पर ये एक जैसे पढ़े जाते हैं: $items। इन्हें अलग रखा गया है, पर चेकलिस्ट पर ये दोहराव जैसे दिखेंगे।';
  }

  @override
  String get enquiryNobodyOnNumber =>
      'उस नंबर पर रजिस्टर में कोई नहीं — पूछताछ में यहाँ लिखा नंबर रहेगा।';

  @override
  String get wonAsksWhich =>
      'इसे जीता हुआ चिह्नित करने पर पूछा जाएगा कि यह कौन सी बिक्री या मरम्मत बनी।';

  @override
  String get wonOutcomeHelp =>
      'एक बिल नंबर, सर्विस ऑर्डर नंबर, या एक नोट। जिस जीती हुई पूछताछ के पीछे कुछ न हो, उसे गिना नहीं जा सकता।';

  @override
  String get deleteMyAccount => 'मेरा खाता हटाएँ';

  @override
  String get deleteAccountExplain =>
      'इससे आपका लॉगिन हट जाएगा और आप इस दुकान से बाहर हो जाएँगे। दुकान के रिकॉर्ड — स्टॉक, बिल, ग्राहक — दुकान के पास ही रहेंगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get passwordToConfirm => 'पुष्टि के लिए आपका पासवर्ड';

  @override
  String get deleteForever => 'हमेशा के लिए हटाएँ';

  @override
  String get advancePaid => 'अग्रिम भुगतान';

  @override
  String get toCollect => 'लेते समय लेना है';

  @override
  String get statusReady => 'लेने के लिए तैयार';

  @override
  String get tileReadyForPickup => 'लेने के लिए तैयार';

  @override
  String waServiceReadyPay(
    String name,
    String device,
    String order,
    String amount,
    String shop,
  ) {
    return 'नमस्ते $name, आपका $device (ऑर्डर $order) तैयार है। देय राशि: ₹$amount। कृपया आकर ले जाएँ। - $shop';
  }

  @override
  String get staffSeeCostsTitle => 'स्टाफ़ लागत और मुनाफ़ा देख सकता है';

  @override
  String get staffSeeCostsHint =>
      'बंद: स्टाफ़ के फ़ोन पर दुकान की लागत और मुनाफ़ा छिपा रहता है। एडमिन हमेशा देखते हैं।';

  @override
  String soldFor(String price) {
    return '₹$price में बिका';
  }

  @override
  String get reportHowPaid => 'भुगतान कैसे हुआ';

  @override
  String get reportWalletUsed => 'ग्राहक वॉलेट से';

  @override
  String get reportStillOwed => 'ग्राहकों पर अभी बकाया';

  @override
  String get reportFinanceNote =>
      'फ़ाइनेंस की रकम फ़ाइनेंस कंपनी देती है, गल्ले में नहीं आती।';

  @override
  String reportBillsCount(int count) {
    return '$count भुगतान';
  }

  @override
  String get lifeOverdue => 'देर से';

  @override
  String get lifeInShop => 'दुकान में';

  @override
  String get lifeFinished => 'पूरा हुआ';

  @override
  String get moveReceived => 'प्राप्त';

  @override
  String get moveSold => 'बिका';

  @override
  String get moveReturned => 'वापस आया';

  @override
  String get moveAdjustedUp => 'स्टॉक गिनती: दर्ज से ज़्यादा';

  @override
  String get moveAdjustedDown => 'स्टॉक गिनती: दर्ज से कम';

  @override
  String get moveDamaged => 'खराब या बट्टे खाते';

  @override
  String get scanModeLabel => 'दुकान का लेबल';

  @override
  String get scanModeRepair => 'नई मरम्मत';

  @override
  String get scanModePurchase => 'फ़ोन खरीदें';

  @override
  String get scanHintLabel =>
      'स्टिकर स्कैन करें, जिस रिकॉर्ड के लिए छपा था वह खुलेगा।';

  @override
  String get scanHintRepair =>
      'ब्रांड और मॉडल भरी मरम्मत शुरू करने के लिए फ़ोन का बारकोड स्कैन करें।';

  @override
  String get scanHintPurchase =>
      'ब्रांड और मॉडल भरी खरीद शुरू करने के लिए फ़ोन का बारकोड स्कैन करें।';

  @override
  String get enqFollowUpOverdue => 'देर';

  @override
  String get enqOpen => 'खुली';

  @override
  String get enqDealtWith => 'निपटाया गया';

  @override
  String get periodToday => 'आज';

  @override
  String get period7 => 'पिछले 7 दिन';

  @override
  String get period30 => 'पिछले 30 दिन';

  @override
  String get periodMonth => 'इस महीने';

  @override
  String get periodCustom => 'अपनी तारीखें';

  @override
  String get figTakings => 'कमाई';

  @override
  String get figTakingsNote =>
      'पूरे हुए बिल, पूरे होने के दिन — चुकाए हों या बाक़ी';

  @override
  String get figService => 'सर्विस की कमाई';

  @override
  String get figServiceNote => 'ग्राहक को लौटाए गए काम, लिए गए दाम पर';

  @override
  String get figMargin => 'पुराने फ़ोन का मुनाफ़ा';

  @override
  String get figMarginNote =>
      'बिक्री दाम में से खरीद, मरम्मत और दूसरे खर्च घटाकर। कमाई का हिस्सा है, उसके ऊपर नहीं';

  @override
  String get figOutstanding => 'बकाया';

  @override
  String get figOutstandingNote =>
      'सभी बिना भुगतान वाले बिलों पर अभी का बकाया — सिर्फ़ इस अवधि का नहीं। फ़ाइनेंस बिक्री नहीं गिनी जाती';

  @override
  String get repairWarranty => 'मरम्मत वारंटी';

  @override
  String get repairWarrantyHint =>
      'अंतिम बिल पर छपता है और फ़ोन वापस आने पर जाँचा जाता है।';

  @override
  String get warrantyNone => 'कोई नहीं';

  @override
  String warrantyDaysN(int days) {
    return '$days दिन';
  }

  @override
  String warrantyUntil(String date) {
    return '$date तक वारंटी';
  }

  @override
  String warrantyEnded(String date) {
    return 'वारंटी $date को खत्म';
  }

  @override
  String warrantyReturning(String date, String order, String until) {
    return 'यहाँ $date को ठीक किया गया ($order) — $until तक अभी वारंटी है।';
  }

  @override
  String get shareReport => 'रिपोर्ट भेजें';

  @override
  String checksTicked(int done, int total) {
    return '$total में से $done पर टिक';
  }

  @override
  String get beforeItGoesBack => 'लौटाने से पहले जाँचें';

  @override
  String get searchEverythingHint => 'कुछ भी खोजें';

  @override
  String get recentlyOpened => 'हाल में खोले गए';

  @override
  String get moreSearchHint => 'पेज खोजें';

  @override
  String get searchPages => 'पेज';

  @override
  String get searchEverythingTitle => 'कुछ भी खोजें';

  @override
  String get searchEverythingDetail =>
      'मरम्मत, फ़ोन, बिल, ग्राहक, उत्पाद और पूछताछ — सब एक साथ।';

  @override
  String searchMore(int count) {
    return 'इस सूची में $count और';
  }

  @override
  String get clear => 'साफ़ करें';

  @override
  String get collectedLaterTitle => 'बाद में लिया गया';

  @override
  String get paidAtPickup => 'लेते समय दिया';

  @override
  String howPaidAmount(String amount) {
    return '₹$amount लेना है — भुगतान कैसे हुआ?';
  }

  @override
  String get sendOrderList => 'ऑर्डर सूची व्हाट्सऐप पर भेजें';

  @override
  String get sellMakeBill => 'बेचें — बिल बनाएँ';

  @override
  String get soldWithoutBill => 'बिना बिल के बिका (डीलर को, कहीं और)';

  @override
  String get moveUsedOnRepair => 'मरम्मत में लगाया';

  @override
  String get usePartFromStock => 'स्टॉक से पार्ट लगाएँ';

  @override
  String get partsUsed => 'लगाए गए पार्ट';

  @override
  String partUsedSaved(String part) {
    return '$part स्टॉक से निकालकर इस काम में जोड़ा गया';
  }

  @override
  String get noPartsInStock =>
      'लगाने के लिए स्टॉक में कुछ नहीं। उत्पाद पेज पर पार्ट जोड़ें।';

  @override
  String get gstRateTitle => 'बिल पर GST';

  @override
  String get gstRateHint =>
      'आपकी कीमतों में शामिल GST दर। GSTIN होने पर बिल पर CGST और SGST दिखते हैं। पुराने फ़ोन शामिल नहीं (मार्जिन स्कीम)। दर अपने अकाउंटेंट से पक्की करें।';

  @override
  String get gstOff => 'बंद';

  @override
  String get hintBrands => 'हर इनटेक और खरीद फ़ॉर्म में दिखता है।';

  @override
  String get hintSuppliers => 'उत्पाद जोड़ते समय दिखता है।';

  @override
  String get hintColours => 'खरीद और उत्पाद फ़ॉर्म में दिखता है।';

  @override
  String get hintCategories => 'उत्पाद सूची को समूहों में बाँटता है।';

  @override
  String get hintComplaintTypes =>
      'जॉब कार्ड और अंतिम बिल दोनों इन्हीं से बनते हैं।';

  @override
  String get hintAccessories => 'इनटेक पर टिक होता है, जॉब कार्ड पर छपता है।';

  @override
  String get hintLockTypes => 'डिवाइस आते समय कैसे लॉक था।';

  @override
  String get hintRam => 'खरीद फ़ॉर्म में दिखता है।';

  @override
  String get hintExpenseKinds => 'खर्च जोड़ते समय दिखते हैं।';

  @override
  String get hintRom => 'खरीद फ़ॉर्म में दिखता है।';

  @override
  String get offlineBanner =>
      'ऑफ़लाइन — काम इस फ़ोन पर सेव है, इंटरनेट आने पर अपलोड होगा।';

  @override
  String photosWaitingUpload(String count) {
    return 'अपलोड के इंतज़ार में फ़ोटो: $count';
  }

  @override
  String plusFromRepairs(String amount) {
    return '+ मरम्मत से $amount';
  }

  @override
  String enquiryWonAs(String ref) {
    return 'मरम्मत ली गई — पूछताछ जीती हुई चिह्नित ($ref)';
  }

  @override
  String get tellTheCustomer => 'ग्राहक को बताएँ';

  @override
  String pricePaidBefore(int count, String paid) {
    return 'पहले $count बार $paid में खरीदा';
  }

  @override
  String priceSoldBefore(int count, String avg) {
    return '$count बिके, औसतन $avg में';
  }

  @override
  String get homeBuyPhone => 'फ़ोन खरीदें';

  @override
  String get homeEnquiry => 'पूछताछ';

  @override
  String get tabRepairs => 'रिपेयर';

  @override
  String get homeTodaysSales => 'आज की बिक्री';

  @override
  String homeBillsCount(int count) {
    return '$count बिल';
  }

  @override
  String get homeNewRepair => 'नया रिपेयर';

  @override
  String get homeNeedsAction => 'ध्यान देने वाले रिपेयर';

  @override
  String homeAllCount(int count) {
    return 'सभी $count';
  }

  @override
  String get homeLate => 'देरी';

  @override
  String get homeDueToday => 'आज देना है';

  @override
  String get homeReady => 'तैयार';

  @override
  String get homeJob => 'जॉब';

  @override
  String homeDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन देरी',
      one: '1 दिन देरी',
      zero: 'आज देरी',
    );
    return '$_temp0';
  }

  @override
  String homeDueAt(String time) {
    return '$time तक';
  }

  @override
  String homeAmountDue(String amount) {
    return '$amount बाकी';
  }

  @override
  String get homeNothingNeedsAction => 'अभी कुछ नहीं';

  @override
  String get homeAlsoToday => 'और भी';

  @override
  String get homeOpenJob => 'खोलें';

  @override
  String stockDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '1 दिन',
      zero: 'आज',
    );
    return '$_temp0';
  }

  @override
  String get saveFailedTitle => 'सेव नहीं हुआ';

  @override
  String get saveNoInternet =>
      'इंटरनेट नहीं है। आपने जो भरा है वह सुरक्षित है — इंटरनेट आने पर फिर से कोशिश करें।';

  @override
  String get saveNotAllowed =>
      'इस खाते को यह सेव करने की अनुमति नहीं है। दुकान के मालिक से पूछें।';

  @override
  String get saveTimedOut =>
      '20 सेकंड में पुष्टि नहीं हुई। इंटरनेट देखें, फिर से सेव करें।';

  @override
  String saveFailedReason(String reason) {
    return 'सेव नहीं हो सका: $reason';
  }

  @override
  String get okButton => 'ठीक है';

  @override
  String get markReady => 'तैयार मार्क करें';

  @override
  String get lpHint =>
      'इसी फ़ोन पर सेव: दुकान का हर फ़ोन अपना ब्लूटूथ प्रिंटर चुनता है। स्टिकर सबके लिए एक जैसा है।';

  @override
  String get lpBluetooth => 'ब्लूटूथ प्रिंटर';

  @override
  String get lpPhoneMenu => 'फ़ोन का प्रिंट मेनू';

  @override
  String get lpChoose => 'प्रिंटर चुनें';

  @override
  String get lpNone => 'कोई प्रिंटर नहीं चुना';

  @override
  String get lpPairFirst =>
      'कोई जुड़ा प्रिंटर नहीं। प्रिंटर चालू करें, फ़ोन की ब्लूटूथ सेटिंग में जोड़ें, फिर वापस आएँ।';

  @override
  String get lpSize => 'स्टिकर का आकार';

  @override
  String get lpDarkness => 'गहराई';

  @override
  String get lpTest => 'टेस्ट लेबल प्रिंट करें';

  @override
  String get lpTestSent => 'टेस्ट लेबल प्रिंटर को भेजा गया';

  @override
  String get lpRefresh => 'रीफ़्रेश';

  @override
  String get btNoPrinter => 'कोई लेबल प्रिंटर नहीं चुना। सेटिंग में चुनें।';

  @override
  String get btOff => 'ब्लूटूथ बंद है। चालू करके फिर प्रिंट करें।';

  @override
  String get btPermission => 'इस ऐप को ब्लूटूथ की अनुमति दें, फिर प्रिंट करें।';

  @override
  String get btConnect =>
      'प्रिंटर से जुड़ नहीं सका। हो सकता है कोई दूसरा फ़ोन उसे इस्तेमाल कर रहा हो: थोड़ी देर में फिर कोशिश करें। या वह बंद है, या फ़ोन से बहुत दूर है?';

  @override
  String get btWrite =>
      'प्रिंटर ने लेबल नहीं लिया। स्टिकर रोल देखें और फिर कोशिश करें।';

  @override
  String get btNiimbotChip =>
      'यह प्रिंटर सिर्फ़ चिप वाले NIIMBOT रोल पर प्रिंट करता है। NIIMBOT या NIIMBOT के लायक रोल लगाएँ और फिर कोशिश करें।';

  @override
  String get setGroupShop => 'दुकान';

  @override
  String get setGroupLists => 'फ़ोन और स्टॉक की सूचियाँ';

  @override
  String get setGroupRepairs => 'रिपेयर';

  @override
  String get setGroupPrinting => 'प्रिंटिंग';

  @override
  String get setGroupStaff => 'स्टाफ़ और पैसा';

  @override
  String get setGroupOnline => 'ऑनलाइन';

  @override
  String get setBrandsModels => 'ब्रांड और मॉडल';

  @override
  String get setMemory => 'RAM और स्टोरेज';

  @override
  String setBrandsModelsCount(int brands, int models) {
    return '$brands ब्रांड · $models मॉडल';
  }

  @override
  String setItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
      zero: 'खाली',
    );
    return '$_temp0';
  }

  @override
  String get setSearchList => 'इस सूची में खोजें';

  @override
  String get setRename => 'नाम बदलें';

  @override
  String setMemoryCount(int ram, int rom) {
    return '$ram RAM साइज़ · $rom स्टोरेज साइज़';
  }

  @override
  String get setAddNew => 'नया लिखें';

  @override
  String get whereIsItNow => 'अभी कहाँ है?';

  @override
  String get trackReceived => 'मिला';

  @override
  String get trackWorking => 'काम चल रहा';

  @override
  String get trackHandedBack => 'वापस दिया';

  @override
  String sellerSoldBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पहले $count फ़ोन बेच चुके हैं',
      one: 'पहले 1 फ़ोन बेच चुके हैं',
    );
    return '$_temp0';
  }

  @override
  String get igstTitle => 'दूसरे राज्य का ग्राहक (IGST)';

  @override
  String get igstHint => 'बिल पर CGST + SGST की जगह IGST दिखेगा।';

  @override
  String get batteryHealthLabel => 'बैटरी हेल्थ %';

  @override
  String get batteryHealthHelp =>
      'जैसा फ़ोन दिखाता है: iPhone में Settings > Battery > Battery Health. Android में बैटरी या diagnostics ऐप। देख न सकें तो खाली छोड़ें।';

  @override
  String get batteryHealthHint => 'जैसे 91';

  @override
  String batteryHealthValue(int percent) {
    return 'बैटरी $percent%';
  }

  @override
  String get billQueuedOffline =>
      'इंटरनेट नहीं है: बिल इस फ़ोन पर रखा गया है, इंटरनेट आते ही अपने आप पूरा हो जाएगा।';

  @override
  String get pendingInternet => 'इंटरनेट का इंतज़ार';

  @override
  String get tourRepairAnotherT => 'दो फ़ोन, एक विज़िट';

  @override
  String get tourRepairAnotherB =>
      'ग्राहक एक से ज़्यादा फ़ोन लाए? तीन बिंदु दबाएँ, फिर \"सेव करें और एक और फ़ोन जोड़ें\": अगला काम उनकी जानकारी के साथ शुरू होगा, दोनों काम जुड़े रहेंगे, और एक ही फ़ाइनल बिल में सब आएगा।';

  @override
  String get tourBuyAnotherT => 'उसी विक्रेता से और फ़ोन';

  @override
  String get tourBuyAnotherB =>
      'एक ही व्यक्ति से कई फ़ोन ख़रीद रहे हैं? तीन बिंदु दबाएँ, फिर \"सेव करें और एक और ख़रीदें\": विक्रेता, ID और हस्ताक्षर साथ चलते हैं, और एक ही घोषणा-पत्र में हर फ़ोन कुल रक़म के साथ आता है।';

  @override
  String get tourBillStockT => 'स्टॉक से फ़ोन चुनें';

  @override
  String get tourBillStockB =>
      '\"स्टॉक से जोड़ें\" बिकने को तैयार फ़ोन दिखाता है। मॉडल या IMEI टाइप करें, या ब्रांड पर टैप करें, फिर + जोड़ें। मरम्मत में या बिके हुए फ़ोन वजह के साथ धूसर दिखते हैं।';

  @override
  String get tourImportT => 'अपने संपर्क लाएँ';

  @override
  String get tourImportB =>
      'नाम और नंबरों की सूची पेस्ट करें (या क्लिपबोर्ड से पढ़ें)। जो नंबर पहले से हैं वे छोड़ दिए जाते हैं, कोई दो बार नहीं जुड़ता।';

  @override
  String get importContactsDenied =>
      'फ़ोन से लाने के लिए इस ऐप को Contacts की अनुमति दें।';

  @override
  String get importOpenSettings => 'सेटिंग्स';

  @override
  String get importFileUnreadable =>
      'वह फ़ाइल पढ़ी नहीं जा सकी। .csv या .vcf फ़ाइल चुनें।';

  @override
  String get importTickAll => 'सभी चुनें';

  @override
  String get importUntickAll => 'सभी हटाएँ';

  @override
  String get homeSaleSub => 'फ़ोन, एक्सेसरी';

  @override
  String get homeDaybook => 'रोज़नामचा';

  @override
  String get homeHideAmounts => 'रक़म छुपाएँ';

  @override
  String get homeShowAmounts => 'रक़म दिखाएँ';

  @override
  String get homeBenchClear => 'बेंच ख़ाली है';

  @override
  String get homeNoCredit => 'कोई उधार बाक़ी नहीं';

  @override
  String get homeLogLeads => 'आए ग्राहकों की पूछताछ लिखें';

  @override
  String homeDueCustomers(int count) {
    return '$count ग्राहक बाक़ी';
  }

  @override
  String widgetOwed(String amount) {
    return 'ग्राहकों पर बाक़ी $amount';
  }

  @override
  String get expenseTooMuch => 'यह ₹9,99,99,999 से ज़्यादा है — रक़म जाँचें';

  @override
  String get expenseFutureDay => 'ऐसा दिन नहीं हो सकता जो अभी आया ही नहीं';

  @override
  String get tourWidgetTitle => 'फ़ोन की होम स्क्रीन पर भी';

  @override
  String get tourWidgetBody =>
      'फ़ोन की होम स्क्रीन पर ख़ाली जगह दबाकर रखें, Widgets पर टैप करें, Shop Manager में \"Shop today\" खींचकर रखें। इसमें आज की बिक्री और रुकी मरम्मतें दिखती हैं; हरा बटन इसे ताज़ा करता है।';

  @override
  String get taskBlockPastDue => 'आज या बाद का कोई दिन चुनें';

  @override
  String get photoTapToView => 'देखने के लिए टैप करें';

  @override
  String get photoAdd => 'फ़ोटो जोड़ें';

  @override
  String get photoNoneYet => 'अभी कोई फ़ोटो नहीं';

  @override
  String get lockShow => 'दिखाएँ';

  @override
  String get lockHide => 'छुपाएँ';

  @override
  String get lockNone => 'कोई लॉक नहीं';

  @override
  String get lockNotGiven => 'नहीं दिया गया';

  @override
  String get tourTeamInviteT => 'किसी को जोड़ना';

  @override
  String get tourTeamInviteB =>
      'Invite पर टैप करें, वह ईमेल लिखें जिससे वे साइन इन करेंगे, और Staff या Admin चुनें। उसी ईमेल से साइन अप करते ही वे अपने-आप आपकी दुकान में जुड़ जाएँगे — कोई कोड नहीं।';

  @override
  String get signatureTapToSign => 'हस्ताक्षर के लिए टैप करें';

  @override
  String get signatureFullScreen => 'पूरी स्क्रीन पर हस्ताक्षर';

  @override
  String get signaturePageTitle => 'हस्ताक्षर';

  @override
  String get signatureUndo => 'पिछला हटाएँ';

  @override
  String get signatureDone => 'हो गया';

  @override
  String get wizDeclaration => 'घोषणा';

  @override
  String get tourBuySignT => '6 · घोषणा और हस्ताक्षर';

  @override
  String get tourBuySignB =>
      'हर पंक्ति विक्रेता को पढ़कर सुनाएँ, उनकी सहमति और उनका फ़ोटो पहचान-पत्र देखने पर टिक करें, फिर बॉक्स पर टैप करें — वे पूरी स्क्रीन पर हस्ताक्षर करेंगे। हस्ताक्षर के बिना नई ख़रीद सेव नहीं होती।';

  @override
  String widgetRepairs(String amount, int back, int taken) {
    return 'मरम्मत $amount · $back लौटाए · $taken आए';
  }

  @override
  String widgetNet(String spent, String net) {
    return 'ख़र्च $spent · शुद्ध $net';
  }

  @override
  String widgetLateJob(String device, String customer, String late) {
    return 'सबसे देर: $device · $customer · $late';
  }

  @override
  String widgetStock(int phones, int low, int calls) {
    return 'स्टॉक में $phones फ़ोन · $low प्रोडक्ट कम · आज $calls कॉल';
  }

  @override
  String get idPhotosFirst =>
      'पहले पहचान-पत्र के दोनों तरफ़ की फ़ोटो जोड़ें, फिर टिक करें';

  @override
  String idFromEarlier(String date) {
    return '$date की ख़रीद से पहचान-पत्र की फ़ोटो';
  }

  @override
  String widgetNetOnly(String amount) {
    return 'शुद्ध $amount';
  }

  @override
  String widgetSpentOnly(String amount) {
    return 'ख़र्च $amount';
  }

  @override
  String get widgetRepairsLabel => 'मरम्मत';

  @override
  String widgetJobsTitle(int taken, int back) {
    return 'मरम्मत · $taken आए · $back लौटाए';
  }

  @override
  String get widgetNoJobs => 'कोई मरम्मत बाकी नहीं';

  @override
  String widgetLeft(String time) {
    return '$time बाकी';
  }

  @override
  String widgetLateBy(String time) {
    return '$time देर';
  }

  @override
  String widgetUnitMin(int n) {
    return '$n मि';
  }

  @override
  String widgetUnitHour(int n) {
    return '$n घं';
  }

  @override
  String widgetUnitDay(int n) {
    return '$n दिन';
  }

  @override
  String widgetChipLate(int n) {
    return '$n देर';
  }

  @override
  String widgetChipDue(int n) {
    return 'आज $n';
  }

  @override
  String widgetChipReady(int n) {
    return '$n तैयार';
  }

  @override
  String widgetStockShort(int phones, int low, int calls) {
    return 'स्टॉक $phones · कम $low · कॉल $calls';
  }

  @override
  String widgetOwedShort(String amount) {
    return 'बकाया $amount';
  }

  @override
  String get moreGroupMoney => 'पैसा';

  @override
  String get moreGroupStock => 'स्टॉक';

  @override
  String get moreGroupPeople => 'लोग';

  @override
  String get moreGroupWork => 'काम';

  @override
  String get moreGroupOther => 'अन्य';

  @override
  String appBuild(String number, String version) {
    return 'बिल्ड $number · वर्ज़न $version';
  }

  @override
  String appBuildLocal(String version) {
    return 'टेस्ट बिल्ड (GitHub से नहीं) · वर्ज़न $version';
  }

  @override
  String get updGroup => 'ऐप अपडेट';

  @override
  String get updRow => 'अपडेट देखें';

  @override
  String updYouHave(String build) {
    return 'आपके पास बिल्ड $build है';
  }

  @override
  String get updRowChecking => 'नया बिल्ड देख रहे हैं';

  @override
  String updRowGetting(String build, String pct) {
    return 'बिल्ड $build डाउनलोड: $pct%';
  }

  @override
  String updRowReady(String build) {
    return 'बिल्ड $build इंस्टॉल के लिए तैयार';
  }

  @override
  String get updRowProblem => 'अपडेट नहीं हुआ। फिर से कोशिश के लिए दबाएँ';

  @override
  String get updRowOff => 'सिर्फ़ GitHub बिल्ड यहाँ अपडेट होते हैं';

  @override
  String get updTitle => 'ऐप अपडेट';

  @override
  String updNewTitle(String build) {
    return 'नया बिल्ड $build';
  }

  @override
  String get updChecking => 'नया बिल्ड देख रहे हैं...';

  @override
  String updUpToDate(String build) {
    return 'आपके पास सबसे नया बिल्ड $build है।';
  }

  @override
  String updGettingMb(String done, String total) {
    return '$done / $total MB डाउनलोड हुआ';
  }

  @override
  String get updGettingNote =>
      'इसे बंद कर सकते हैं। ऐप खुला रहने तक डाउनलोड चलता रहेगा।';

  @override
  String get updReadyBody =>
      'डाउनलोड और जाँच हो गई। पहले अपना काम सेव करें: इंस्टॉल के समय ऐप बंद होगा। फिर फ़ोन की स्क्रीन पर Update दबाएँ।';

  @override
  String get updAllowBody =>
      'फ़ोन एक बार पूछेगा। Shop Manager के लिए \"Allow from this source\" चालू करें, फिर यहाँ वापस आएँ।';

  @override
  String get updInstall => 'इंस्टॉल';

  @override
  String get updLater => 'बाद में';

  @override
  String get updClose => 'बंद करें';

  @override
  String get updTryAgain => 'फिर से कोशिश';

  @override
  String get updOpenSetting => 'सेटिंग खोलें';

  @override
  String get updNoInternet =>
      'इंटरनेट नहीं है। इंटरनेट आने पर ऐप फिर से कोशिश करेगा।';

  @override
  String get updCheckFailed =>
      'नया बिल्ड नहीं देख सके। थोड़ी देर बाद कोशिश करें।';

  @override
  String get updDownloadFailed =>
      'डाउनलोड रुक गया। फिर से कोशिश दबाएँ। जहाँ रुका वहीं से चलेगा।';

  @override
  String get updBadFile =>
      'डाउनलोड हुई फ़ाइल ख़राब थी, इसलिए हटा दी गई। फिर से कोशिश दबाएँ।';

  @override
  String updNoSpace(String mb) {
    return 'फ़ोन में $mb MB और जगह चाहिए। जगह खाली करें, फिर फिर से कोशिश दबाएँ।';
  }

  @override
  String get updInstallFailed =>
      'फ़ोन की इंस्टॉल स्क्रीन नहीं खुली। फिर से कोशिश दबाएँ।';

  @override
  String get updOff =>
      'यह टेस्ट बिल्ड है, GitHub से नहीं, इसलिए यहाँ अपडेट नहीं होता।';

  @override
  String get openSaved => 'खोलें';

  @override
  String get promiseToday => 'आज';

  @override
  String get promiseTomorrow => 'कल';

  @override
  String promiseInDays(int n) {
    return '$n दिन';
  }

  @override
  String get promiseWeek => '1 हफ़्ता';

  @override
  String technicianNotLinked(String name) {
    return '$name (जुड़ा नहीं)';
  }

  @override
  String get technicianChange => 'बदलें';

  @override
  String technicianChanged(String name) {
    return 'टेक्नीशियन: $name';
  }

  @override
  String get technicianPickHint =>
      'इस काम के रिमाइंडर और अलार्म उनके फ़ोन पर आएँगे।';

  @override
  String get reminderMorningMineTitle => 'आज की आपकी मरम्मत';

  @override
  String alarmHourTitle(String device) {
    return '1 घंटे में देना है: $device';
  }

  @override
  String alarmDueTitle(String device) {
    return 'अभी देना है, तैयार नहीं: $device';
  }

  @override
  String assignedTitle(String device) {
    return 'आपके लिए नई मरम्मत: $device';
  }

  @override
  String assignedBody(String customer, String when) {
    return '$customer · देना है $when';
  }

  @override
  String get settingsRepairAlarms => 'मरम्मत अलार्म';

  @override
  String get settingsRepairAlarmsHelp =>
      'हर टेक्नीशियन के फ़ोन पर: उन्हें दी गई मरम्मत, वादे के समय से 1 घंटा पहले एक अलार्म, और समय होने पर तैयार न हो तो दूसरा। बिना टेक्नीशियन वाली मरम्मत एडमिन के फ़ोन पर बजेगी।';

  @override
  String get notSigned => 'हस्ताक्षर नहीं';

  @override
  String agreedOn(String date) {
    return '$date को सहमति दी';
  }

  @override
  String get notAgreed => 'सहमति नहीं';

  @override
  String get idNotChecked => 'ID जाँचा नहीं गया';

  @override
  String technicianMe(String name) {
    return '$name (मैं)';
  }

  @override
  String get showPassword => 'पासवर्ड दिखाएँ';

  @override
  String get hidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get pickTimeTitle => 'समय चुनें';

  @override
  String get pickTimeDone => 'हो गया';

  @override
  String get pickTimeButton => 'समय';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String get historyReceived => 'लिया गया';

  @override
  String historyTechnician(String name) {
    return '$name को दिया';
  }

  @override
  String get historyTechnicianNone => 'टेक्नीशियन हटाया';

  @override
  String historyStatus(String status) {
    return 'स्थिति: $status';
  }

  @override
  String historyPrice(String amount) {
    return 'अंतिम कीमत $amount';
  }

  @override
  String get historyHandedBack => 'वापस दिया';

  @override
  String historyHandedBackPaid(String amount) {
    return 'वापस दिया · $amount लिए';
  }

  @override
  String get historyReturned => 'बिना मरम्मत लौटाया';

  @override
  String historyBy(String name) {
    return '$name द्वारा';
  }

  @override
  String get tabMyJobs => 'मेरे काम';

  @override
  String readyTitle(String device) {
    return 'तैयार: $device';
  }

  @override
  String readyBody(String customer, String by) {
    return '$customer · $by ने तैयार किया';
  }

  @override
  String reportBestDay(String day, String amount) {
    return 'सबसे अच्छा दिन $day · $amount';
  }

  @override
  String get reportTapDay => 'किसी दिन पर टैप करें';

  @override
  String reportDayLine(String day, String amount, String bills) {
    return '$day · $amount · $bills';
  }

  @override
  String get reportWhatTheyMean => 'इन आंकड़ों का मतलब';

  @override
  String reportWeekOf(String day) {
    return '$day का हफ़्ता';
  }

  @override
  String reportPhonesSoldFor(String sold, String cost) {
    return 'फ़ोन बिके $sold · लागत $cost';
  }

  @override
  String get tileFromStock => 'फ़ोन';

  @override
  String get tileProduct => 'प्रोडक्ट';

  @override
  String get tileOtherItem => 'अन्य आइटम';

  @override
  String get tileRepair => 'मरम्मत';

  @override
  String get tileRepairDone => 'मरम्मत पूरी';

  @override
  String get tileLabel => 'लेबल';

  @override
  String tileLabelNumber(String number) {
    return 'लेबल $number';
  }

  @override
  String get tileDeclaration => 'घोषणा';

  @override
  String get soldElsewhere => 'कहीं और बिका (बिल नहीं)';

  @override
  String get repairDoneTitle => 'मरम्मत पूरी: फिर बिक्री के लिए';

  @override
  String get repairDoneCost => 'मरम्मत की लागत';

  @override
  String get repairDoneWhat => 'क्या किया गया';

  @override
  String repairDoneCostNow(String amount) {
    return 'इस फ़ोन की लागत अब $amount';
  }

  @override
  String repairDoneFromJob(String amount) {
    return 'मरम्मत के काम के पुर्ज़े और काम: $amount, इसकी लागत में जुड़ेगा';
  }

  @override
  String get repairDoneOtherCost => 'कोई और लागत';

  @override
  String get repairDonePrice => 'बिक्री कीमत';

  @override
  String get repairDonePriceHint =>
      'पुरानी कीमत + मरम्मत, ताकि मुनाफ़ा वही रहे';

  @override
  String repairDoneProfit(String amount) {
    return 'इस कीमत पर मुनाफ़ा: $amount';
  }

  @override
  String get repairDoneSave => 'सेव करें और बिक्री में रखें';

  @override
  String get repairDoneWhatNeeded => 'बताएँ क्या किया गया';

  @override
  String get repairDonePriceNeeded => 'बिक्री कीमत ज़रूरी है';

  @override
  String alarmLateTitle(String device) {
    return 'देर हो गई, तैयार नहीं: $device';
  }

  @override
  String get photoShrinking => 'छोटा किया जा रहा है…';

  @override
  String get photoUploadingStart => 'अपलोड हो रहा है…';

  @override
  String photoUploading(int percent) {
    return 'अपलोड हो रहा है $percent%';
  }

  @override
  String get photoSaved => 'फ़ोटो सेव हो गई';

  @override
  String get photoTitle => 'फ़ोटो';

  @override
  String get photoZoomHint =>
      'ज़ूम के लिए दो उंगलियों से फैलाएँ या दो बार टैप करें';

  @override
  String get photoDetails => 'विवरण';

  @override
  String get photoFileSize => 'फ़ाइल का आकार';

  @override
  String get photoPixels => 'तस्वीर का आकार';

  @override
  String get photoTakenAt => 'ली गई';

  @override
  String get photoTakenBy => 'किसने ली';

  @override
  String get photoFrom => 'कहाँ से';

  @override
  String get photoFromCamera => 'कैमरा';

  @override
  String get photoFromGallery => 'गैलरी';

  @override
  String get photoOriginalSize => 'छोटा करने से पहले';

  @override
  String get photoPrivate => 'सिर्फ़ इस दुकान का स्टाफ़ इसे देख सकता है';

  @override
  String get photoRemove => 'फ़ोटो हटाएँ';

  @override
  String get photoLoadFailed =>
      'यह फ़ोटो नहीं खुल सकी। इंटरनेट देखें और फिर से कोशिश करें।';

  @override
  String get sendToRepairTitle => 'रिपेयर में भेजें';

  @override
  String get sendToRepairWhat => 'क्या खराबी है';

  @override
  String get sendToRepairBy => 'कब तक तैयार';

  @override
  String get sendToRepairNeedWhat => 'कम से कम एक खराबी चुनें';

  @override
  String get sendToRepairSave => 'रिपेयर में भेजें';

  @override
  String get shopStockCustomer => 'दुकान का स्टॉक';

  @override
  String get sentToRepair => 'रिपेयर में भेजा गया';

  @override
  String get stockRepairNeedsChecks => 'पहले उसकी रिपेयर पर चेकलिस्ट पूरी करें';

  @override
  String get stockChecksDone => 'जांच पूरी';

  @override
  String get stockRepairChecked =>
      'जांच पूरी। लागत और कीमत डालने के लिए \'रिपेयर पूरा\' दबाएं।';

  @override
  String get stockDoChecks => 'जांच करें';

  @override
  String get stockOpenPhone => 'फ़ोन खोलें';

  @override
  String get reasonReturned => 'ग्राहक ने लौटाया';

  @override
  String get reasonWrongItem => 'गलत सामान';

  @override
  String get reasonBillMistake => 'बिल में गलती';

  @override
  String get refundGivenBack => 'वापस दिया';

  @override
  String get refundNeedAmount => 'कितना वापस दिया, बताएं (कुछ नहीं तो 0)';

  @override
  String refundShopKeeps(String amount) {
    return 'दुकान रखेगी $amount';
  }

  @override
  String refundTooMuch(String amount) {
    return 'जितना दिया उससे ज़्यादा नहीं: $amount';
  }

  @override
  String get figKept => 'वापसी में रखा';

  @override
  String get figKeptNote => 'लौटाए बिल जिनमें दिए से कम वापस किया';

  @override
  String get paidNowLabel => 'अभी दिया';

  @override
  String get paidNowHelp =>
      'पूरा दिया हो तो खाली छोड़ें। कम हो तो एडवांस; बाकी फ़ोन के पेज से दें।';

  @override
  String get paySeller => 'विक्रेता को दें';

  @override
  String get paySellerTitle => 'विक्रेता को भुगतान';

  @override
  String get paidSeller => 'विक्रेता को दिया गया';

  @override
  String get reportPhonesBought => 'खरीदे फ़ोन (विक्रेताओं को दिया)';

  @override
  String get reportOwedToSellers => 'विक्रेताओं को अभी देना बाकी';

  @override
  String balanceToSeller(String amount) {
    return 'विक्रेता को बाद में देना: $amount';
  }

  @override
  String owedToSellerLine(String amount) {
    return 'विक्रेता को देना है: $amount';
  }

  @override
  String paySellerTooMuch(String amount) {
    return 'बकाया से ज़्यादा नहीं: $amount';
  }

  @override
  String get amountNeeded => 'रकम लिखें';

  @override
  String get setGroupMoney => 'पैसा';

  @override
  String get setDiscounts => 'छूट';

  @override
  String get setDiscountsNone => 'कोई नहीं';

  @override
  String get setDiscountsHint =>
      'बिल पर एक टैप में चुनें: हर लाइन से यह प्रतिशत कम होगा।';

  @override
  String get setDiscountAdd => 'छूट जोड़ें';

  @override
  String get setDiscountName => 'नाम (परिवार, दोस्त…)';

  @override
  String get setDiscountPercent => 'कितने प्रतिशत छूट';

  @override
  String get setDiscountNeedName => 'नाम ज़रूरी है';

  @override
  String get setDiscountNeedPercent => '1 से 90% तक';

  @override
  String get setRewards => 'वॉलेट पॉइंट';

  @override
  String get setRewardsOff => 'बंद';

  @override
  String get setRewardsHint =>
      'रिकॉर्ड वाले ग्राहक को भुगतान पर पॉइंट मिलते हैं; ये अगले बिल पर छूट के रूप में वॉलेट में जुड़ते हैं। पॉइंट बंद करने के लिए \'हर\' खाली छोड़ें।';

  @override
  String get setRewardEvery => 'हर (₹ भुगतान)';

  @override
  String get setRewardPoints => 'मिलने वाले पॉइंट';

  @override
  String get setRewardValue => '1 पॉइंट = ₹';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get discountFor => 'किसके लिए छूट';

  @override
  String get discountNone => 'कोई नहीं';

  @override
  String setRewardsExample(String amount) {
    return '₹1,000 के बिल पर वॉलेट में $amount मिलेगा';
  }

  @override
  String walletEarned(String amount) {
    return 'वॉलेट में $amount जोड़ा गया';
  }

  @override
  String setRewardsRule(String every, String points, String value) {
    return '₹$every = $points पॉइंट, 1 पॉइंट = ₹$value';
  }

  @override
  String get readTapTheRight =>
      'एक से ज़्यादा नंबर पढ़े गए। सही वाले पर टैप करें।';

  @override
  String get changePrice => 'कीमत या छूट बदलें';

  @override
  String get removeLine => 'बिल से हटाएँ';

  @override
  String get priceEach => 'एक की कीमत';

  @override
  String get priceNeeded => 'कीमत ज़रूरी है';

  @override
  String lineTotalIs(String amount) {
    return 'यह लाइन: $amount';
  }

  @override
  String get walletCreditIsFree =>
      'यहाँ पैसा नहीं लिया जाता: यह दुकान का दिया क्रेडिट है। दिया गया पैसा बिल से जाता है।';

  @override
  String get walletNothingBack => 'कुछ वापस नहीं दिया';

  @override
  String get walletCashBack => 'नकद वापस';

  @override
  String get walletUpiBack => 'UPI से वापस';

  @override
  String get discardBillTitle => 'यह बिल हटा दें?';

  @override
  String get discardBillBody => 'इस पर ग्राहक और सामान हट जाएँगे।';

  @override
  String get givenBackLabel => 'वापस दिया';

  @override
  String get wholeNumbersOnly => 'केवल पूरी संख्या';

  @override
  String get changeGivenBack => 'वापस दिया छुट्टा';

  @override
  String financePays(String company) {
    return '$company देगा';
  }

  @override
  String get refundSameWays => 'जैसे आया वैसे वापस';

  @override
  String get notThisCustomer => 'यह ग्राहक नहीं';

  @override
  String get pointsOffHint =>
      'वॉलेट पॉइंट बंद हैं। मालिक सेटिंग्स > पैसा में चालू कर सकते हैं।';

  @override
  String get pointsNeedCustomer =>
      'पॉइंट रिकॉर्ड वाले ग्राहक को मिलते हैं: नंबर से चुनें।';

  @override
  String pointsThisBill(String amount) {
    return 'यह बिल उनके वॉलेट में $amount जोड़ेगा';
  }

  @override
  String get addAnotherModel => 'एक और मॉडल जोड़ें';

  @override
  String get maximumBudget => 'अधिकतम बजट';

  @override
  String get thankYouTitle => 'WhatsApp पर धन्यवाद भेजें?';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get sendOnWhatsApp => 'WhatsApp पर भेजें';

  @override
  String thankYouSale(String shop, String invoice, String amount) {
    return '$shop से खरीदारी के लिए धन्यवाद! बिल $invoice: $amount। कभी भी मदद के लिए हाज़िर।';
  }

  @override
  String thankYouPurchase(String shop, String phone, String amount) {
    return 'अपना $phone $shop को बेचने के लिए धन्यवाद। आपको दिया: $amount।';
  }

  @override
  String get navAttendance => 'हाज़िरी';

  @override
  String get attAbsent => 'ग़ैरहाज़िर';

  @override
  String get attAddPunch => 'हाथ से पंच जोड़ें';

  @override
  String get attApprove => 'मंज़ूर';

  @override
  String get attApproved => 'मंज़ूर';

  @override
  String get attAskOwnerTitle => 'मालिक को भेजें';

  @override
  String get attByOwner => 'मालिक ने';

  @override
  String get attClearHours => 'समय हटाएं';

  @override
  String get attCloses => 'बंद';

  @override
  String get attDaysWorked => 'काम के दिन';

  @override
  String get attForgot => 'पंच भूल गए? मालिक से कहें';

  @override
  String get attFri => 'शुक्र';

  @override
  String get attGrace => 'खुलने के बाद देर न मानी जाने वाली मिनट';

  @override
  String get attHalfDay => 'आधा दिन';

  @override
  String get attHalfDayTitle => 'आधा दिन';

  @override
  String get attHalfDays => 'आधे दिन';

  @override
  String get attHours => 'घंटे';

  @override
  String get attHoursHint =>
      'देर दर्ज करने के लिए खुलने का समय, ओवरटाइम के लिए बंद होने का समय। न रखें तो कुछ दर्ज नहीं होगा।';

  @override
  String get attHoursTitle => 'दुकान का समय';

  @override
  String get attIn => 'अंदर';

  @override
  String get attLateAmount => 'तय रकम';

  @override
  String get attLateAmountBox => 'हर देरी पर कटौती';

  @override
  String get attLateHalfDay => 'कुछ बार के बाद आधा दिन';

  @override
  String get attLateMarks => 'देरी';

  @override
  String get attLateNone => 'सिर्फ़ दर्ज';

  @override
  String get attLateTitle => 'देरी पर क्या';

  @override
  String get attLocationCheck => 'सिर्फ़ दुकान पर पंच';

  @override
  String get attLocationHint =>
      'लोकेशन सिर्फ़ पंच के समय पढ़ी जाती है, बैकग्राउंड में कभी नहीं।';

  @override
  String get attLocationTitle => 'लोकेशन';

  @override
  String get attMocked => 'नकली लोकेशन मिली। पंच सेव नहीं हुआ।';

  @override
  String get attMon => 'सोम';

  @override
  String get attNextMonth => 'अगला महीना';

  @override
  String get attNoFix =>
      'लोकेशन नहीं पढ़ी जा सकी। लोकेशन चालू करके फिर कोशिश करें।';

  @override
  String get attNoPunches => 'इस महीने कोई पंच नहीं';

  @override
  String get attNoRequests => 'कुछ बाकी नहीं';

  @override
  String get attNotInYet => 'अभी नहीं आए';

  @override
  String get attNotSet => 'नहीं रखा';

  @override
  String get attOff => 'इस दुकान के लिए हाज़िरी चालू नहीं है।';

  @override
  String get attOff2 => 'बंद';

  @override
  String get attOpenDay => 'खुला: आउट पंच नहीं';

  @override
  String get attOpenDays => 'आउट पंच के बिना दिन';

  @override
  String get attOpens => 'खुलता';

  @override
  String get attOtherTime => 'दूसरा समय';

  @override
  String get attOut => 'बाहर';

  @override
  String get attOvertime => 'ओवरटाइम घंटे';

  @override
  String get attOvertimeBox => 'बंद होने के बाद प्रति घंटा';

  @override
  String get attOvertimeHint => 'खाली: ओवरटाइम नहीं।';

  @override
  String get attOvertimeTitle => 'ओवरटाइम';

  @override
  String get attPayDays26 => '26 से भाग';

  @override
  String get attPayDays30 => '30 से भाग';

  @override
  String get attPayDaysHint =>
      'मासिक वेतन से एक दिन का वेतन। 26 में साप्ताहिक छुट्टी वेतन वाला दिन नहीं।';

  @override
  String get attPayDaysMonth => 'महीने के दिन';

  @override
  String get attPayDaysTitle => 'मासिक वेतन प्रति दिन';

  @override
  String get attPrevMonth => 'पिछला महीना';

  @override
  String get attPunchIn => 'इन पंच';

  @override
  String get attPunchOut => 'आउट पंच';

  @override
  String get attPunchedIn => 'इन पंच हुआ';

  @override
  String get attPunchedOut => 'आउट पंच हुआ';

  @override
  String get attRadius => 'दुकान से अनुमत दूरी';

  @override
  String get attReasonForgot => 'पंच भूल गए';

  @override
  String get attReasonNoLocation => 'लोकेशन नहीं पढ़ी जा सकी';

  @override
  String get attReasonOffline => 'इंटरनेट नहीं: समय जाँचा नहीं जा सका';

  @override
  String get attReasonOutside => 'दुकान पर नहीं';

  @override
  String get attRefuse => 'मना';

  @override
  String get attRequests => 'आपके लिए बाकी';

  @override
  String get attSat => 'शनि';

  @override
  String get attSendToOwner => 'भेजें';

  @override
  String get attSentToOwner => 'मालिक को भेजा गया';

  @override
  String get attSettingsHint =>
      'यहाँ सब कुछ तब तक बंद है जब तक आप न रखें। स्टाफ़ बिना सेटअप पंच कर सकते हैं।';

  @override
  String get attSpotNeeded => 'दुकान की जगह रखें, वरना जाँच काम नहीं करेगी।';

  @override
  String get attSpotSaved => 'दुकान की जगह सेव हुई';

  @override
  String get attSpotSet => 'दुकान की जगह रखें (दुकान में खड़े होकर)';

  @override
  String get attSpotSetAgain => 'दुकान की जगह फिर रखें';

  @override
  String get attStrayOut => 'इन के बिना आउट';

  @override
  String get attSummary => 'इस महीने';

  @override
  String get attSun => 'रवि';

  @override
  String get attThu => 'गुरु';

  @override
  String get attTue => 'मंगल';

  @override
  String get attVoid => 'काटें';

  @override
  String get attVoidTitle => 'यह पंच काटें?';

  @override
  String get attWed => 'बुध';

  @override
  String get attWeeklyOff => 'साप्ताहिक छुट्टी';

  @override
  String get attWeeklyOffTitle => 'साप्ताहिक छुट्टी के दिन';

  @override
  String get attWhen => 'कब';

  @override
  String get attWhoIsIn => 'आज';

  @override
  String get attTapForCalendar =>
      'किसी का महीने का कैलेंडर और वेतन देखने के लिए उसका नाम दबाएँ।';

  @override
  String attEveryNLate(int n) {
    return 'हर $n देरी पर';
  }

  @override
  String attInSince(String time) {
    return '$time से अंदर';
  }

  @override
  String attLateBy(int min) {
    return '$min मिनट देर';
  }

  @override
  String attMinutes(int n) {
    return '$n मिनट';
  }

  @override
  String attOutAt(String time) {
    return '$time पर बाहर';
  }

  @override
  String attUnderHours(num h) {
    return '$h घंटे से कम';
  }

  @override
  String attVoided(String why) {
    return 'काटा गया: $why';
  }

  @override
  String attWaitingOwner(int n) {
    return '$n मालिक के पास बाकी';
  }

  @override
  String get change => 'बदलें';

  @override
  String get salAddLine => 'बोनस या कटौती';

  @override
  String get salAdvance => 'एडवांस';

  @override
  String get salAdvances => 'इस महीने के एडवांस';

  @override
  String get salBonus => 'बोनस (+)';

  @override
  String get salDaily => 'रोज़ाना';

  @override
  String get salDeduction => 'कटौती (−)';

  @override
  String get salGiveAdvance => 'एडवांस दें';

  @override
  String get salGross => 'काम के दिनों का वेतन';

  @override
  String get salHourly => 'घंटे के';

  @override
  String get salLineWhat => 'किसलिए';

  @override
  String get salMarkPaid => 'भुगतान हुआ';

  @override
  String get salMonthly => 'मासिक';

  @override
  String get salNegative => 'वेतन से जो कटना था वह वेतन से ज़्यादा था।';

  @override
  String get salNet => 'देना है';

  @override
  String get salNoRate => 'अभी वेतन तय नहीं';

  @override
  String get salNotYet => 'अभी हिसाब नहीं हुआ';

  @override
  String get salOvertime => 'ओवरटाइम';

  @override
  String get salRate => 'दर';

  @override
  String get salSave => 'महीना सेव करें';

  @override
  String get salSetRate => 'वेतन तय करें';

  @override
  String get salTitle => 'वेतन';

  @override
  String salLate(int n) {
    return 'देरी ($n)';
  }

  @override
  String salOpenDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन बिना आउट पंच: पहले ठीक करें',
      one: '1 दिन बिना आउट पंच: पहले ठीक करें',
    );
    return '$_temp0';
  }

  @override
  String salPaidOn(String day, String method) {
    return '$day को दिया · $method';
  }

  @override
  String salPayTitle(String amount) {
    return '$amount दें';
  }

  @override
  String salRateIs(String basis, String amount) {
    return '$basis: $amount';
  }

  @override
  String get patternDrawButton => 'पैटर्न बनाएँ';

  @override
  String get patternRedraw => 'फिर बनाएँ';

  @override
  String get patternFourDots => 'पैटर्न में कम से कम 4 बिंदु जुड़ते हैं';

  @override
  String get done => 'हो गया';

  @override
  String get imeiOffPhoneHint => 'डिब्बे से नहीं, फ़ोन से (*#06#)';

  @override
  String get reasonNoParts => 'पार्ट्स नहीं मिले';

  @override
  String get reasonCustomerDeclined => 'ग्राहक ने मना किया';

  @override
  String get reasonCannotRepair => 'ठीक नहीं हो सकता';

  @override
  String get reasonTooCostly => 'बहुत महँगा';

  @override
  String get reasonNewStock => 'नया स्टॉक';

  @override
  String get reasonDamaged => 'खराब';

  @override
  String get reasonLost => 'खो गया';

  @override
  String get reasonCountedAgain => 'फिर से गिना';

  @override
  String get reasonBackToSupplier => 'सप्लायर को लौटाया';

  @override
  String get reasonGoodwill => 'सद्भावना';

  @override
  String get reasonGift => 'उपहार';

  @override
  String get reasonRefund => 'रिफ़ंड';

  @override
  String get reasonCorrection => 'सुधार';

  @override
  String get reasonWrongPerson => 'गलत व्यक्ति';

  @override
  String get reasonWrongTime => 'गलत समय';

  @override
  String get reasonTappedTwice => 'दो बार दबाया';

  @override
  String get changeHowGiven => 'छुट्टा कैसे दिया?';

  @override
  String makeRoleQuestion(String name, String role) {
    return '$name को $role बनाएँ?';
  }

  @override
  String get makeAdminBody =>
      'वे लागत, मुनाफ़ा और रिपोर्ट देखेंगे, और सेटिंग व स्टाफ़ बदल सकेंगे।';

  @override
  String get makeStaffBody =>
      'वे अब रिपोर्ट नहीं देख पाएँगे, न सेटिंग और स्टाफ़ बदल पाएँगे।';

  @override
  String get changeRole => 'बदलें';

  @override
  String memberActionsFor(String name) {
    return '$name के विकल्प';
  }

  @override
  String get discardChangesTitle => 'बदलाव छोड़ दें?';

  @override
  String get discardChangesBody => 'यहाँ किए बदलाव सेव नहीं होंगे।';

  @override
  String get discardChangesYes => 'छोड़ दें';

  @override
  String get keepEditing => 'बदलते रहें';

  @override
  String get reasonReturnedByCustomer => 'ग्राहक ने लौटाया';

  @override
  String rowDue(String date) {
    return 'देना है $date';
  }

  @override
  String rowHandedBack(String date) {
    return 'लौटाया $date';
  }

  @override
  String reportRefundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वापसी',
      one: '1 वापसी',
    );
    return '$_temp0';
  }

  @override
  String historyPart(String part) {
    return 'लगाया पुर्ज़ा: $part';
  }

  @override
  String historyPartRemoved(String part) {
    return 'हटाया पुर्ज़ा: $part';
  }

  @override
  String get removePart => 'पुर्ज़ा हटाएँ';

  @override
  String get removePartTitle => 'कौन सा पुर्ज़ा हटाना है?';

  @override
  String removePartBody(String part) {
    return '$part वापस स्टॉक में जाएगा और इस काम से हटेगा।';
  }

  @override
  String partRemovedSaved(String part) {
    return '$part वापस स्टॉक में रखा गया';
  }

  @override
  String belowCost(String amount) {
    return 'लागत से $amount कम';
  }

  @override
  String get saveInvite => 'न्योता सेव करें';

  @override
  String get logoutQuestion => 'इस फ़ोन से लॉग आउट करें?';

  @override
  String get logoutBody => 'वापस आने के लिए ईमेल और पासवर्ड चाहिए होगा।';

  @override
  String get stayLoggedIn => 'रहने दें';

  @override
  String get advanceHowBack => 'अग्रिम कैसे लौटाया?';

  @override
  String labelSentAgain(String number) {
    return 'लेबल $number फिर से प्रिंटर को भेजा गया';
  }

  @override
  String labelAssignedSent(String number) {
    return 'लेबल $number दिया गया और प्रिंटर को भेजा गया';
  }

  @override
  String labelStillIs(String problem, String number) {
    return '$problem — लेबल अब भी $number है';
  }

  @override
  String withdrawInviteQuestion(String email) {
    return '$email का न्योता वापस लें?';
  }

  @override
  String get reasonAddedByMistake => 'ग़लती से जोड़ा गया';

  @override
  String get reasonPaidOut => 'ग्राहक को लौटाया';

  @override
  String get deleteAloneWarning =>
      'इस दुकान में सिर्फ़ आप हैं। इसके बाद इसे कोई नहीं खोल पाएगा। दुकान रखनी है तो पहले किसी को बुलाकर एडमिन बनाएँ।';

  @override
  String deleteOwnerHandover(String name) {
    return 'अब से यह दुकान $name की होगी।';
  }

  @override
  String get passwordNeededToDelete => 'पुष्टि के लिए अपना पासवर्ड लिखें';

  @override
  String taskGivenToLeaver(String name) {
    return '$name दुकान छोड़ चुके हैं — यह काम अब कोई नहीं देखता';
  }

  @override
  String removeOpenTasks(int count) {
    return '$count काम इन्हें दिए गए हैं। जब तक आप किसी और को नहीं देते, वे \"छोड़ चुके व्यक्ति के\" दिखेंगे।';
  }

  @override
  String personLeft(String name) {
    return '$name (छोड़ चुके)';
  }

  @override
  String get staffSeeCostsOnHint =>
      'चालू: स्टाफ़ के फ़ोन पर दुकान ने क्या दिया और कितना कमाया, दिखता है।';

  @override
  String countWithCancelled(int count, int cancelled) {
    return '$count · $cancelled रद्द';
  }

  @override
  String get recDelete => 'मिटाएँ';

  @override
  String get recHide => 'छिपाएँ';

  @override
  String get recUnhide => 'फिर से सूची में दिखाएँ';

  @override
  String get recHiddenPill => 'सूची से छिपा';

  @override
  String recDeleteTitle(String name) {
    return '$name मिटाएँ?';
  }

  @override
  String get recDeleteBody =>
      'दुकान में इसका कहीं इस्तेमाल नहीं है, इसलिए यह हर सूची से हट जाएगा। यह वापस नहीं होगा।';

  @override
  String recHideTitle(String name) {
    return '$name छिपाएँ?';
  }

  @override
  String get recHideBody =>
      'यह बिलों या मरम्मतों में है, इसलिए मिटाया नहीं जा सकता। इसे सूचियों से हटा दिया जाएगा; पुराने बिल इसे अब भी खोलते हैं। इसके पेज से फिर दिखा सकते हैं।';

  @override
  String recDeleted(String name) {
    return '$name मिटाया गया';
  }

  @override
  String recHidden(String name) {
    return '$name सूची से छिपाया गया';
  }

  @override
  String get recChecking => 'कहाँ इस्तेमाल है, देख रहे हैं…';

  @override
  String get attUseTitle => 'इस दुकान में हाज़िरी चालू रखें';

  @override
  String get attUseHint =>
      'बंद: पंच कार्ड, हाज़िरी पेज और वेतन सबके लिए छिप जाते हैं। दर्ज कुछ भी नहीं खोता।';

  @override
  String get askNameTitle => 'आपका नाम क्या है?';

  @override
  String get askNameBody =>
      'आपके ईमेल की जगह यह दुकान को बिल, मरम्मत और हाज़िरी में दिखेगा।';

  @override
  String get askNameNeeded => 'अपना नाम लिखें';

  @override
  String salTitleFor(String month) {
    return 'वेतन · $month';
  }

  @override
  String salCloses(String month, String name) {
    return 'इससे $name का $month बंद होगा: दोबारा खोलने तक कोई अग्रिम, बोनस या बदलाव नहीं।';
  }

  @override
  String salNotOver(String month) {
    return '$month अभी खत्म नहीं हुआ: आने वाले दिन नहीं गिने गए।';
  }

  @override
  String salOwesTitle(String name, String amount) {
    return '$name पर $amount बाकी';
  }

  @override
  String salOwesBody(String amount) {
    return 'वेतन से जो कटना था वह वेतन से ज़्यादा था। कुछ नहीं दिया जाता: $amount अगले महीने के वेतन से कटेगा।';
  }

  @override
  String get salCarry => 'अगले महीने में ले जाएँ';

  @override
  String salCarriedOn(String date, String amount) {
    return '$date बंद: $amount अगले महीने में';
  }

  @override
  String get salReopen => 'महीना फिर खोलें';

  @override
  String salReopenTitle(String month) {
    return '$month फिर खोलें?';
  }

  @override
  String get salReopenBody =>
      'बंद करते समय जो लिखा गया वह हटेगा: वेतन खर्च या अगले महीने ले जाई गई रकम। आप महीना बदलकर फिर बंद कर सकते हैं।';

  @override
  String get salRemoveAdvance => 'यह अग्रिम हटाएँ?';

  @override
  String salRemoveAdvanceBody(String amount, String date) {
    return '$date को $amount। खर्च से भी हटेगा।';
  }

  @override
  String get salCarriedLine => 'पिछले महीने से';

  @override
  String get salSaved => 'महीना सेव हुआ';

  @override
  String get expenseLinked =>
      'यह वेतन का हिस्सा है। इसे वेतन कार्ड पर बदलें या हटाएँ: और > हाज़िरी > वह व्यक्ति।';

  @override
  String timeNotYet(String time) {
    return 'वह समय अभी आया नहीं। $time या उससे पहले चुनें।';
  }

  @override
  String get punchFuture =>
      'वह समय अभी आया नहीं: सिर्फ़ जो हो चुका वही दर्ज होता है।';

  @override
  String get punchRequestWaiting => 'यही अनुरोध पहले से मालिक के पास है।';

  @override
  String get punchSameAsPunch => 'उसी समय यही पंच पहले से है।';

  @override
  String get punchSameKindTwice =>
      'आज पहले से वैसा पंच है: पहले दूसरा पंच करें।';

  @override
  String get btTimeout =>
      'प्रिंटर ने 30 सेकंड में जवाब नहीं दिया। क्या वह चालू है, उसमें कागज़ है और फ़ोन के पास है?';

  @override
  String get printStopped => 'छपाई रोकी गई। इसके पेज से फिर छापें।';

  @override
  String get busyCancel => 'रद्द करें';

  @override
  String thankYouRepairBack(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'नमस्ते $name, आपका $device (ऑर्डर: $order) आपको लौटा दिया गया है। $shop चुनने के लिए धन्यवाद। - $shop';
  }

  @override
  String thankYouRepairReturned(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'नमस्ते $name, आपका $device (ऑर्डर: $order) बिना मरम्मत के आपको लौटा दिया गया है। $shop चुनने के लिए धन्यवाद। - $shop';
  }

  @override
  String soldBeforeOn(String date) {
    return 'पहले $date को बिका था: वह रिकॉर्ड खोलें';
  }

  @override
  String get attUseOnHint =>
      'चालू: स्टाफ़ होम पर पंच करते हैं; हर व्यक्ति का महीना और वेतन और > हाज़िरी में दिखता है।';

  @override
  String attMonthOf(String name) {
    return 'हाज़िरी · $name';
  }

  @override
  String get attOwnerForgot => 'पंच भूल गए? हाथ से जोड़ें';

  @override
  String get deleteAccountExplainNoShop =>
      'इससे आपका लॉगिन मिट जाएगा। यह वापस नहीं होगा।';

  @override
  String get pickNew => 'नया';

  @override
  String get pickNewTitle => 'नया जोड़ें';

  @override
  String get pickNewHint =>
      'सेटिंग में दुकान की सूची में सेव होकर यहाँ चुना जाएगा।';

  @override
  String get newCategory => 'नई श्रेणी';

  @override
  String get financeRefLabel => 'लोन / ऐप नंबर';

  @override
  String get billDiscountButton => 'पूरे बिल पर छूट';

  @override
  String billDiscountLine(String amount, String reason) {
    return 'बिल छूट − $amount · $reason';
  }

  @override
  String get billDiscountAmount => 'छूट (रुपये)';

  @override
  String get billDiscountWhy => 'क्यों';

  @override
  String billDiscountTooMuch(String amount) {
    return 'यह बिल ($amount) से ज़्यादा नहीं हो सकती';
  }

  @override
  String get billDiscountNeedWhy =>
      'क्यों, बताएँ — यह बिल के रिकॉर्ड में रहेगा';

  @override
  String get billDiscountRemove => 'बिल छूट हटाएँ';

  @override
  String get reasonRegularCustomer => 'नियमित ग्राहक';

  @override
  String get reasonBargained => 'मोलभाव';

  @override
  String get reasonRoundOff => 'राउंड ऑफ़';

  @override
  String get billDiscountBy => 'बिल छूट';

  @override
  String get sellerIdAndPhoto => 'बेचने वाले का पहचान पत्र और फ़ोटो';

  @override
  String get sellerLivePhoto => 'बेचने वाला (कैमरा)';

  @override
  String extraIdTitle(int n) {
    return 'पहचान प्रमाण $n';
  }

  @override
  String get extraIdPhoto => 'इस पहचान की फ़ोटो';

  @override
  String get addAnotherId => 'एक और पहचान प्रमाण जोड़ें';

  @override
  String get attVoidedNoReason => 'हटाया गया';

  @override
  String get salGrossMonthly => 'मासिक वेतन';

  @override
  String get salGrossMonthlyLess => 'मासिक वेतन, छूटे दिन घटाकर';

  @override
  String get salGrossDaily => 'काम किए दिन × दैनिक वेतन';

  @override
  String get salGrossHourly => 'काम के घंटे × प्रति घंटा वेतन';

  @override
  String get formerStaff => 'पूर्व कर्मचारी';

  @override
  String get formerStaffHint =>
      'जो लोग जा चुके हैं। किसी को खोलकर उनका महीना देखें और बकाया दें।';

  @override
  String get formerUnnamed => 'पूर्व कर्मचारी';

  @override
  String formerLeftOn(String date) {
    return '$date को गए';
  }

  @override
  String get formerLeftUnknown => 'यह दर्ज होने से पहले गए';

  @override
  String get homeOwedToSellers => 'बेचने वालों को देना है';

  @override
  String homeOwedSellersCount(int n) {
    return '$n को देना है';
  }

  @override
  String get owedToSellersNone => 'आप पर किसी बेचने वाले का कुछ बकाया नहीं है।';

  @override
  String get owedSellerUnnamed => 'बेचने वाला';

  @override
  String owedPhoneOfPrice(String owed, String price) {
    return '$price में से $owed बाकी';
  }

  @override
  String salJoinedOn(String date) {
    return '$date को जुड़े। उससे पहले के महीने का वेतन नहीं बनता।';
  }

  @override
  String salLeftOn(String date) {
    return '$date को गए। उसके बाद के महीने का वेतन नहीं बनता।';
  }

  @override
  String get salNoServiceMonth =>
      'यह व्यक्ति इस महीने दुकान में नहीं था। वेतन नहीं बनता।';

  @override
  String salBeforeJoining(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'जुड़ने से पहले: $n दिन',
      one: 'जुड़ने से पहले: 1 दिन',
    );
    return '$_temp0';
  }

  @override
  String salAfterLeaving(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'जाने के बाद: $n दिन',
      one: 'जाने के बाद: 1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get attPresent => 'हाज़िर';

  @override
  String get attLeave => 'छुट्टी';

  @override
  String get attLeaveDays => 'छुट्टी के दिन';

  @override
  String get attMarkLeave => 'छुट्टी लगाएँ';

  @override
  String get attUnmarkLeave => 'छुट्टी नहीं';

  @override
  String get attLeaveNeedsPay =>
      'पहले इनका वेतन सेट करें, फिर छुट्टी लगा सकते हैं।';

  @override
  String get attNoPunchDay => 'इस दिन कोई पंच नहीं';

  @override
  String get attTapDay => 'पंच देखने के लिए किसी दिन पर टैप करें।';

  @override
  String salAbsentCut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ग़ैरहाज़िर दिन काटे गए',
      one: '1 ग़ैरहाज़िर दिन काटा गया',
    );
    return '$_temp0';
  }

  @override
  String salLeaveNotCut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n छुट्टी के दिन, काटे नहीं गए',
      one: '1 छुट्टी का दिन, काटा नहीं गया',
    );
    return '$_temp0';
  }

  @override
  String salLeaveUnpaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n छुट्टी के दिन, वेतन नहीं',
      one: '1 छुट्टी का दिन, वेतन नहीं',
    );
    return '$_temp0';
  }

  @override
  String get cannotReachTitle => 'सर्वर तक नहीं पहुँच पा रहे';

  @override
  String cannotReachBody(String email) {
    return '$email के रूप में साइन इन हैं। आपकी दुकान सुरक्षित है। कनेक्शन लौटते ही ऐप अपने आप फिर कोशिश करेगा।';
  }

  @override
  String get cannotReachTrying => 'कोशिश हो रही है…';

  @override
  String attRequestLeftOn(String date) {
    return '$date को दुकान छोड़ी';
  }

  @override
  String get attRequestLeft => 'दुकान छोड़ चुके हैं';

  @override
  String attApprovedOn(String who) {
    return 'मंज़ूर। पंच $who के पेज पर है।';
  }

  @override
  String attApprovedLeft(String who) {
    return 'मंज़ूर। $who जा चुके हैं, इसलिए पंच कर्मचारी > पूर्व कर्मचारी में उनके पेज पर है।';
  }

  @override
  String attSummaryFor(String month) {
    return 'सारांश · $month';
  }

  @override
  String attNoPunchesIn(String month) {
    return '$month में कोई पंच नहीं';
  }

  @override
  String salRemoveAdvanceOf(String amount) {
    return '$amount का एडवांस हटाएँ';
  }

  @override
  String salCarriedFromLast(String amount) {
    return 'पिछले महीने से लाया गया $amount इस महीने कटेगा।';
  }

  @override
  String get tellCustomerTitle => 'ग्राहक को WhatsApp पर बताएँ?';

  @override
  String get attCouldNotLoad => 'उपस्थिति लोड नहीं हो सकी';

  @override
  String get payCouldNotLoad => 'वेतन की जानकारी लोड नहीं हो सकी';

  @override
  String get locOffTitle => 'लोकेशन बंद है';

  @override
  String get locOffBody =>
      'फ़ोन की सेटिंग्स में लोकेशन चालू करें, ताकि पंच दिखा सके कि आप दुकान पर हैं। बटन दबाएँ: हम आपको वहाँ ले जाएँगे और लौटने पर पंच कर देंगे।';

  @override
  String get locDeniedTitle => 'इस ऐप को लोकेशन की अनुमति नहीं है';

  @override
  String get locDeniedBody =>
      'फ़ोन की सेटिंग्स (अनुमतियाँ, लोकेशन) में इस ऐप को लोकेशन की अनुमति दें। बटन दबाएँ: हम आपको वहाँ ले जाएँगे और लौटने पर पंच कर देंगे।';

  @override
  String get locFailedTitle => 'लोकेशन पढ़ी नहीं जा सकी';

  @override
  String get locFailedBody =>
      'खिड़की के पास या बाहर जाएँ, लोकेशन चालू है यह देखें, फिर दोबारा कोशिश करें।';

  @override
  String get locOpenSettings => 'लोकेशन चालू करें';

  @override
  String get locSendOwner => 'इसके बजाय मालिक को भेजें';

  @override
  String get homeFlipTooltip => 'कार्ड पलटें';

  @override
  String get homeBackMonth => 'इस महीने';

  @override
  String get homeBackWork => 'आज का काम';

  @override
  String get homeBackSales => 'बिल';

  @override
  String get homeBackRepairs => 'दी गई मरम्मतें';

  @override
  String get homeBackMoneyOut => 'खर्च';

  @override
  String get homeBackOwed => 'ग्राहकों से लेना है';

  @override
  String get homeBackReports => 'रिपोर्ट खोलें';

  @override
  String get stepStart => 'मरम्मत शुरू करें';

  @override
  String get stepResumeParts => 'पार्ट्स आ गए: काम पर लौटें';

  @override
  String get stepResumeApproval => 'ग्राहक ने हाँ कहा: काम पर लौटें';

  @override
  String get moreButton => 'और';

  @override
  String get moreRepairTitle => 'इस मरम्मत के लिए और';

  @override
  String get moreBillTitle => 'इस बिल के लिए और';

  @override
  String get morePhoneTitle => 'इस फ़ोन के लिए और';

  @override
  String get moreCustomerTitle => 'इस ग्राहक के लिए और';

  @override
  String get moreProductTitle => 'इस प्रोडक्ट के लिए और';

  @override
  String get moreEnquiryTitle => 'इस पूछताछ के लिए और';

  @override
  String get busyFindingLocation => 'आपकी लोकेशन ढूँढ रहे हैं…';

  @override
  String get busySavingPunch => 'आपका पंच सेव हो रहा है…';

  @override
  String get busyCreatingShop => 'आपकी दुकान बन रही है…';

  @override
  String get busySigningIn => 'साइन इन हो रहा है…';

  @override
  String get busyCreatingAccount => 'आपका खाता बन रहा है…';

  @override
  String get busyDeleting => 'हटा रहे हैं…';

  @override
  String get attLoadingDay => 'आपका दिन देख रहे हैं…';

  @override
  String get photoSavingToRecord => 'रिकॉर्ड में जोड़ रहे हैं…';

  @override
  String photoStep(int n, int total) {
    return 'चरण $n / $total';
  }

  @override
  String get productStockSection => 'आपके पास कितने हैं';

  @override
  String get openingStockLabel => 'शुरुआती स्टॉक: अभी कितने हैं';

  @override
  String get openingStockHelp =>
      'पहली डिलीवरी के रूप में दर्ज होगा, ताकि इतिहास बताए कि स्टॉक कहाँ से शुरू हुआ।';

  @override
  String get reasonOpeningStock => 'शुरुआती स्टॉक';

  @override
  String get reorderQuantityLabel => 'इतने ऑर्डर करें';

  @override
  String get reorderQuantityHelp =>
      'कम होने पर सप्लायर से कितने माँगने हैं। खाली: रीऑर्डर लेवल से ऊपर आने जितने।';

  @override
  String get supplierPhoneLabel => 'सप्लायर का व्हाट्सऐप नंबर';

  @override
  String get supplierPhoneHelp =>
      'सप्लायर के साथ सेव होगा, ताकि कम स्टॉक का संदेश एक टैप में जाए।';

  @override
  String get enterValidNumber => 'सही मोबाइल नंबर डालें';

  @override
  String get contactAddSupplier => 'सप्लायर जोड़ें';

  @override
  String get contactEditSupplier => 'सप्लायर बदलें';

  @override
  String get contactAddOutside => 'बाहरी व्यक्ति जोड़ें';

  @override
  String get contactEditOutside => 'बाहरी व्यक्ति बदलें';

  @override
  String get contactPhoneOptional => 'मोबाइल नंबर';

  @override
  String get contactNote => 'नोट';

  @override
  String get contactNameNeeded => 'नाम लिखें';

  @override
  String contactNameTaken(String name) {
    return '$name पहले से आपकी सूची में हैं। बदलने के लिए उनका कार्ड खोलें।';
  }

  @override
  String get contactNameFixed =>
      'नाम वही रहता है, ताकि उनके पुराने बिल और रिपेयर मिलते रहें।';

  @override
  String contactSaved(String name) {
    return '$name सेव हो गए।';
  }

  @override
  String get usualPricesTitle => 'सामान्य दाम';

  @override
  String get usualPricesNone =>
      'अभी कोई सामान्य दाम नहीं। यहाँ जोड़ें, या ऐप किसी रिपेयर से याद रख लेगा।';

  @override
  String get usualPriceHelp => 'बदलने या हटाने के लिए दाम पर टैप करें।';

  @override
  String get usualPriceAdd => 'सामान्य दाम जोड़ें';

  @override
  String get usualPriceChange => 'सामान्य दाम बदलें';

  @override
  String get usualPriceProblem => 'समस्या';

  @override
  String get usualPriceProblemHint => 'जैसे डिस्प्ले बदलना। दो को + से जोड़ें';

  @override
  String get usualPricePrice => 'दाम';

  @override
  String get usualPriceNeedsProblem => 'समस्या लिखें';

  @override
  String get usualPriceNeedsPrice => 'दाम लिखें';

  @override
  String usualPriceFor(String person, String price, String problem) {
    return '$problem के लिए $person के पास आमतौर पर $price।';
  }

  @override
  String usualPriceUse(String price) {
    return '$price लगाएँ';
  }

  @override
  String usualPriceKeep(String price, String person, String problem) {
    return 'अगली बार के लिए $problem पर $person का दाम $price याद रखें';
  }

  @override
  String messageSupplierName(Object supplier) {
    return '$supplier को संदेश';
  }

  @override
  String lowStockAskLine(int have, String supplier, int qty) {
    return 'सिर्फ $have बचे हैं। $supplier से $qty माँगें?';
  }

  @override
  String outOfStockAskLine(String supplier, int qty) {
    return 'स्टॉक खत्म। $supplier से $qty माँगें?';
  }

  @override
  String get messageYourSuppliers => 'अपने सप्लायरों को संदेश';

  @override
  String supplierItemsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n आइटम',
      one: '1 आइटम',
    );
    return '$_temp0';
  }

  @override
  String get supplierAddNumber => 'नंबर जोड़ें';

  @override
  String get noSupplierOnProduct =>
      'इस प्रोडक्ट पर अभी सप्लायर नहीं है। एडिट में जोड़ें।';

  @override
  String receivedFromSupplier(String supplier) {
    return '$supplier से मिला';
  }

  @override
  String get fromWhichSupplier => 'किस सप्लायर से?';

  @override
  String get noSupplierGroup => 'सप्लायर सेव नहीं';

  @override
  String get locAllow => 'लोकेशन की अनुमति दें';

  @override
  String get notSentToRepair =>
      'मरम्मत में नहीं भेजा (उसके पेज पर मरम्मत दबाएँ)';

  @override
  String get benchTitle => 'रिपेयर में, बेंच पर';

  @override
  String get benchNoJob =>
      'मरम्मत में दर्ज है, लेकिन इसका कोई रिपेयर जॉब नहीं है।';

  @override
  String get benchOpenJob => 'रिपेयर जॉब खोलें';

  @override
  String get benchMakeJob => 'रिपेयर जॉब बनाएँ';

  @override
  String get benchNoTechnician => 'अभी टेक्नीशियन नहीं';

  @override
  String get stockPhoneCardTitle => 'दुकान का अपना फ़ोन';

  @override
  String get stockPhoneCardHint =>
      'मरम्मत पूरी होने पर यह वापस शेल्फ़ पर जाएगा।';

  @override
  String get continueWithGoogle => 'Google से जारी रखें';

  @override
  String get busyGoogle => 'Google खुल रहा है…';

  @override
  String get orDivider => 'या';

  @override
  String get photoTaken => 'फ़ोटो ली गई';

  @override
  String get photoRetake => 'फिर से लें';

  @override
  String get idProofOnFile => 'फ़ाइल में पहचान प्रमाण';

  @override
  String idProofFrom(String date) {
    return '$date को ख़रीदे फ़ोन से';
  }

  @override
  String get handOverCostsHint =>
      'इस काम में दुकान का ख़र्च (सिर्फ़ आपको दिखता है)';

  @override
  String get editCosts => 'ख़र्च जोड़ें या बदलें';

  @override
  String get someone => 'कोई';

  @override
  String newsRepairTitle(String device) {
    return 'नई मरम्मत: $device';
  }

  @override
  String newsRepairBody(String customer, String by) {
    return '$customer · $by ने लिया';
  }

  @override
  String newsHandsetTitle(String device) {
    return 'फ़ोन ख़रीदा: $device';
  }

  @override
  String newsHandsetBody(String seller, String by) {
    return '$seller · $by ने ख़रीदा';
  }

  @override
  String newsHandsetBodyNoSeller(String by) {
    return '$by ने ख़रीदा';
  }

  @override
  String newsMatchTitle(String customer) {
    return '$customer के लिए एक फ़ोन आया है';
  }

  @override
  String newsMatchBody(String phone, String asked) {
    return '$phone · उन्होंने $asked पूछा था। उन्हें फ़ोन करें।';
  }

  @override
  String newsMaybeTitle(String customer) {
    return '$customer के लिए एक फ़ोन शायद ठीक हो';
  }

  @override
  String newsMaybeBody(String phone, String asked) {
    return '$phone · उन्होंने $asked पूछा था। पहले देख लें।';
  }

  @override
  String newsBillTitle(String invoice) {
    return 'नया बिल $invoice';
  }

  @override
  String newsBillBody(String customer, String by) {
    return '$customer · $by ने बिल बनाया';
  }

  @override
  String newsRequestTitle(String name) {
    return '$name ने पंच अनुरोध भेजा';
  }

  @override
  String get newsRequestBody => 'मंज़ूर या मना करने के लिए हाज़िरी खोलें';

  @override
  String get newsRequestApproved => 'आपका पंच अनुरोध मंज़ूर हुआ';

  @override
  String get newsRequestRefused => 'आपका पंच अनुरोध नामंज़ूर हुआ';

  @override
  String get newsRequestAnswerBody => 'देखने के लिए हाज़िरी खोलें';

  @override
  String get notifCheckTitle => 'इस फ़ोन पर सूचनाएँ जाँचें';

  @override
  String get notifAllowed => 'सूचनाएँ चालू हैं';

  @override
  String get notifBlocked => 'सूचनाएँ बंद हैं — अलार्म नहीं बजेगा';

  @override
  String get notifAllowButton => 'सूचनाएँ चालू करें';

  @override
  String get notifOpenSettings => 'फ़ोन सेटिंग खोलें';

  @override
  String get notifExactOn => 'अलार्म ठीक समय पर बजेगा';

  @override
  String get notifExactOff => 'अलार्म कुछ मिनट देर से आ सकता है';

  @override
  String get notifExactButton => 'सटीक अलार्म चालू करें';

  @override
  String get notifBatteryNote =>
      'कुछ फ़ोन (Realme, Oppo, Xiaomi, Vivo, Samsung) बैटरी बचाने के लिए अलार्म रोक देते हैं। इस ऐप की बैटरी सेटिंग में \"Unrestricted\" / \"No restrictions\" चुनें और ऑटो-स्टार्ट की अनुमति दें।';

  @override
  String get notifTestNow => 'टेस्ट सूचना भेजें';

  @override
  String get notifTestAlarm => 'अलार्म जाँचें (1 मिनट में बजेगा)';

  @override
  String get notifTestTitle => 'टेस्ट सूचना';

  @override
  String get notifTestBody =>
      'यह दिखे और सुनाई दे तो इस फ़ोन पर सूचनाएँ काम करती हैं।';

  @override
  String get notifTestAlarmTitle => 'टेस्ट अलार्म';

  @override
  String get notifTestAlarmBody => 'मरम्मत का अलार्म ऐसे बजता है।';

  @override
  String get notifTestAlarmSet => 'अलार्म लग गया। फ़ोन लॉक करके एक मिनट रुकें।';

  @override
  String get notifTestAlarmFail => 'इस फ़ोन पर अलार्म नहीं लग सका';

  @override
  String get notifUnavailable => 'सूचनाएँ सिर्फ़ फ़ोन ऐप में हैं';

  @override
  String get navSuppliers => 'सप्लायर';

  @override
  String get suppliersNothingOwed => 'सप्लायरों का कुछ बकाया नहीं';

  @override
  String get suppliersNone =>
      'अभी कोई सप्लायर ख़रीद नहीं। यहाँ जोड़ें, या प्रोडक्ट पर माल लेकर लागत बताएँ।';

  @override
  String get supplierBought => 'ख़रीदा';

  @override
  String get supplierPaid => 'चुकाया';

  @override
  String get supplierOwed => 'बाक़ी';

  @override
  String supplierOwedSince(String date) {
    return '$date से बाक़ी';
  }

  @override
  String get supplierPurchaseWord => 'ख़रीद';

  @override
  String get supplierSettled => 'चुकता';

  @override
  String get supplierPaymentsTitle => 'भुगतान';

  @override
  String get supplierNoPayments => 'अभी कुछ नहीं चुकाया';

  @override
  String get paySupplier => 'सप्लायर को भुगतान';

  @override
  String supplierStillOwed(String supplier, String amount) {
    return '$supplier: $amount बाक़ी';
  }

  @override
  String get supplierPayAmount => 'चुकाई रक़म';

  @override
  String get supplierPaymentSaved => 'भुगतान सहेजा गया';

  @override
  String get supplierPurchaseSaved => 'ख़रीद सहेजी गई';

  @override
  String get purchaseSupplier => 'सप्लायर';

  @override
  String get purchaseAmount => 'कुल रक़म';

  @override
  String get purchasePaidNow => 'अभी चुकाया';

  @override
  String get purchasePaidNowHelp =>
      'अभी कुछ नहीं चुकाया तो ख़ाली छोड़ें — बाक़ी तब तक बकाया रहेगा';

  @override
  String get purchaseInvoice => 'बिल / इनवॉइस नंबर';

  @override
  String get purchaseNeedSupplier => 'सप्लायर चुनें';

  @override
  String get purchasePaidTooMuch => 'ख़रीद से ज़्यादा';

  @override
  String get purchaseSave => 'ख़रीद सहेजें';

  @override
  String get homeOwedSuppliers => 'सप्लायरों का बकाया';

  @override
  String get receiveCostTitle => 'इस माल की लागत';

  @override
  String get receiveCostHelp => 'सप्लायर के बकाया में जुड़ेगा';

  @override
  String get reportCashBookTitle => 'आया और गया पैसा';

  @override
  String get cashBookIn => 'आया पैसा';

  @override
  String get cashBookOut => 'गया पैसा';

  @override
  String get cashBookNet => 'बचा';

  @override
  String get cashBookByMethod => 'कैसे आया-गया';

  @override
  String get cashBookColIn => 'आया';

  @override
  String get cashBookColOut => 'गया';

  @override
  String get cashBookColNet => 'बचा';

  @override
  String cashBookCheck(String moneyIn, String moneyOut, String net, int count) {
    return '$moneyIn आया − $moneyOut गया = $net · $count एंट्री';
  }

  @override
  String get cashBookByDay => 'दिन के हिसाब से';

  @override
  String cashBookAllDays(int count) {
    return 'सभी $count दिन दिखाएं';
  }

  @override
  String get cashBookEveryEntry => 'हर एंट्री देखें';

  @override
  String get cashBookFilterAll => 'सभी';

  @override
  String get cashBookNone => 'इस अवधि में कोई पैसा नहीं आया-गया।';

  @override
  String get cashBookFinanceHint =>
      'फाइनेंस कंपनी का हिस्सा आय में गिना गया है, पर जब तक वे आपको नहीं देते यह गल्ले या बैंक में नहीं है।';

  @override
  String get cashSourceBillPaid => 'बिल भुगतान';

  @override
  String get cashSourceBillBalance => 'बकाया वसूली';

  @override
  String get cashSourceFinanced => 'फाइनेंस कंपनी का हिस्सा';

  @override
  String get cashSourceRepair => 'रिपेयर भुगतान';

  @override
  String get cashSourceRepairBack => 'वापस दिया बचा पैसा';

  @override
  String get cashSourceBillRefund => 'बिल रिफंड';

  @override
  String get cashSourceExpense => 'खर्च';

  @override
  String get cashSourcePhone => 'खरीदा फोन';

  @override
  String get cashSourceSupplier => 'सप्लायर भुगतान';

  @override
  String get notSettledTitle => 'अभी बाकी';

  @override
  String get notSettledOwedToYou => 'ग्राहकों से लेना है';

  @override
  String get notSettledFinance => 'फाइनेंस कंपनियों से लेना (इस अवधि)';

  @override
  String get notSettledSellers => 'फोन बेचने वालों को देना है';

  @override
  String get notSettledSuppliers => 'सप्लायर को देना है';

  @override
  String get notSettledAdvances => 'दुकान में पड़े रिपेयर के एडवांस';

  @override
  String get notSettledWallet => 'ग्राहकों का वॉलेट क्रेडिट';

  @override
  String get notSettledNothing => 'सब कुछ चुकता है।';

  @override
  String notSettledRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get costsNoPaymentTitle => 'बिना भुगतान रिकॉर्ड वाली लागतें';

  @override
  String get costsNoPaymentHelp =>
      'ये रिपेयर और फोन पर लिखी लागतें हैं। कब और कैसे चुकाई गईं इसका रिकॉर्ड नहीं है, इसलिए ये गया पैसा में नहीं हैं। अगर इनके लिए नकद गया है तो उसे खर्च के रूप में लिखें।';

  @override
  String get costRepairRaw => 'रिपेयर कच्चा माल';

  @override
  String get costRepairOutside => 'रिपेयर बाहरी मजदूरी';

  @override
  String get costPhoneRepairs => 'फोन रिपेयर और अन्य लागत';

  @override
  String get exportLedger => 'आया-गया पैसा, स्प्रेडशीट (CSV)';

  @override
  String get handOverPaidFull => 'पूरा चुकाया';

  @override
  String get handOverPartDue => 'कुछ अभी, बाकी उधार';

  @override
  String get handOverPayingNow => 'अभी देंगे';

  @override
  String handOverLeftDue(String amount) {
    return 'बाकी उधार: $amount';
  }

  @override
  String get handOverLeftDueHint =>
      'बाकी उनके खाते में रहेगा। बाद में मरम्मत पेज या बकाया भुगतान से वसूल करें।';

  @override
  String handOverLeaveDue(String amount) {
    return 'सौंपें · $amount बाकी';
  }

  @override
  String get handOverPaidTooMuch => 'यह बकाया से ज़्यादा है';

  @override
  String collectDueButton(String amount) {
    return '$amount बकाया वसूलें';
  }

  @override
  String get collectDueTitle => 'बकाया भुगतान वसूलें';

  @override
  String get collectDueAmount => 'वसूली गई रकम';

  @override
  String get collectDueSaved => 'भुगतान दर्ज हुआ';

  @override
  String get ledgerDueCollected => 'बकाया वसूल';

  @override
  String get ledgerStillDue => 'अभी बाकी';

  @override
  String get dueRepairsHeading => 'मरम्मत का बकाया';

  @override
  String dueOnRepair(String amount, String job) {
    return '$job पर $amount बकाया';
  }

  @override
  String waRepairDueReminder(
    String name,
    String amount,
    String job,
    String shop,
  ) {
    return 'नमस्ते $name, आपकी मरम्मत $job पर $amount अभी बाकी है, यह एक विनम्र याद दिलाना है। - $shop';
  }

  @override
  String get customerSearchLabel => 'ग्राहक खोजें';

  @override
  String get customerSearchHint => 'नाम या नंबर लिखें';

  @override
  String get customerSearchNobody =>
      'कोई नहीं मिला। जोड़ने के लिए नीचे नंबर लिखें।';

  @override
  String get notifAskedAtOpen =>
      'ये ऐप खुलते समय पूछी जाती हैं। अगर कोई छूट गई, या फ़ोन ने सवाल नहीं दिखाया, तो उसे यहाँ से अनुमति दें।';

  @override
  String get notifWhereNotif =>
      'अगर बटन से कुछ नहीं होता: फ़ोन Settings > Apps > यह ऐप > Notifications > \"Allow notifications\" चालू करें।';

  @override
  String get notifWhereExact =>
      'अगर बटन से कुछ नहीं होता (Oppo, Realme और कुछ फ़ोन यह पेज छिपाते हैं): फ़ोन Settings > Apps > यह ऐप > \"Alarms & reminders\" ढूँढकर चालू करें। या Settings > Apps > Special app access > Alarms & reminders > यह ऐप। इसके बिना अलार्म कुछ मिनट देर से आएँगे।';

  @override
  String get notifWhereBattery =>
      'बैटरी (फ़ोन यह ऐप को नहीं बताता, इसलिए खुद जाँचें): फ़ोन Settings > Battery > यह ऐप > \"Unrestricted\" / \"Allow background activity\"। Oppo/Realme पर Settings > Apps > यह ऐप > \"Auto-start\" भी चालू करें।';

  @override
  String get setPrintDetails => 'बिल और प्रिंट की जानकारी';

  @override
  String get printDetailsSub => 'लोगो, समय, शर्तें, वारंटी का शब्द';

  @override
  String get printDetailsHint =>
      'आपके छपे बिल, जॉब शीट और खरीद फॉर्म पर दुकान के नाम और पते के अलावा क्या छपे (वे दुकान की जानकारी में हैं)। खाली छोड़ने पर मानक शब्द छपेंगे।';

  @override
  String get printLogoTitle => 'दुकान का लोगो';

  @override
  String get printLogoHint =>
      'हर बिल और शीट के ऊपर बाईं ओर छपता है। चौकोर तस्वीर सबसे अच्छी रहती है।';

  @override
  String get printLogoNone => 'अभी लोगो नहीं है';

  @override
  String get printLogoGallery => 'तस्वीर चुनें';

  @override
  String get printLogoCamera => 'फ़ोटो लें';

  @override
  String get printLogoRemove => 'लोगो हटाएं';

  @override
  String get printLogoSaved => 'लोगो सेव हुआ';

  @override
  String get printLogoRemoved => 'लोगो हटाया गया';

  @override
  String printLogoFailed(String error) {
    return 'लोगो सेव नहीं हो सका। $error';
  }

  @override
  String get printHours => 'दुकान का समय';

  @override
  String get printHoursHint => 'जैसे 10:00 AM - 9:00 PM। खाली: नहीं छपेगा।';

  @override
  String get printWatermarkOn => 'पेज के पीछे हल्का वॉटरमार्क';

  @override
  String get printWatermark => 'वॉटरमार्क का शब्द';

  @override
  String get printWatermarkHint => 'खाली: दुकान का नाम';

  @override
  String get printFooter => 'बिल के नीचे संदेश';

  @override
  String get printFooterHint => 'खाली: Thank you for your business!';

  @override
  String get printTechLabel => 'जॉब शीट पर टेक्नीशियन का पद';

  @override
  String get printTechLabelHint => 'खाली: Repair Engineer';

  @override
  String get printWarrantyText => 'रिपेयर बिल पर वारंटी का शब्द';

  @override
  String get printInvoiceTerms => 'बिक्री बिल के नीचे शर्तें';

  @override
  String get printServiceTerms => 'रिपेयर जॉब शीट पर शर्तें';

  @override
  String get printPurchaseTerms => 'फ़ोन खरीदते समय विक्रेता की घोषणा';

  @override
  String get printTermsHint => 'हर लाइन में एक बात। खाली: कुछ नहीं छपेगा।';

  @override
  String get printUseStandard => 'मानक शब्द इस्तेमाल करें';

  @override
  String get printSave => 'प्रिंट की जानकारी सेव करें';

  @override
  String get printSaved => 'प्रिंट की जानकारी सेव हुई';

  @override
  String get printPreview => 'नमूना बिल देखें';

  @override
  String get purchaseForWhat => 'किस चीज़ के लिए (स्टॉक में जुड़ेगा)';

  @override
  String get purchaseForWhatHint =>
      'अपना मौजूदा सामान चुनें या नया जोड़ें। जो ख़रीदा वह उसके स्टॉक में जुड़ेगा।';

  @override
  String purchaseProductNew(String name) {
    return 'नया सामान: $name';
  }

  @override
  String get purchaseQuantity => 'कितने ख़रीदे';

  @override
  String get purchaseNeedQuantity => 'कितने ख़रीदे यह भरें (1 या ज़्यादा)';

  @override
  String get purchaseSellingPrice => 'एक का बिक्री भाव';

  @override
  String get purchaseNeedSelling => 'नए सामान का बिक्री भाव ज़रूरी है';

  @override
  String purchaseStockAdded(int quantity, String name) {
    return 'ख़रीद सेव हुई। $name में $quantity जुड़े';
  }

  @override
  String get purchaseStockFailed =>
      'ख़रीद सेव हुई, पर स्टॉक नहीं जुड़ा। सामान के पेज पर \'मिला\' दर्ज करें।';

  @override
  String get optionOutsideLabour => 'बाहर काम करने वाले';

  @override
  String get hintOutsideLabour =>
      'रिपेयर के बाहरी काम का भुगतान करते समय दिखेगा।';

  @override
  String get cashSourceOutsideLabour => 'बाहरी काम का भुगतान';

  @override
  String get outsideLabourPerson => 'बाहरी काम किसने किया';

  @override
  String get outsideLabourPaidSoFar => 'उन्हें दिया';

  @override
  String get outsideLabourStillOwed => 'उन्हें अभी देना है';

  @override
  String get outsideLabourPayButton => 'बाहरी काम का भुगतान';

  @override
  String get outsideLabourPayTitle => 'बाहरी काम का भुगतान';

  @override
  String get outsideLabourPayAmount => 'अभी दी गई रकम';

  @override
  String get outsideLabourNeedPerson => 'चुनें कि बाहरी काम किसने किया';

  @override
  String outsideLabourOwedHint(String amount) {
    return 'उन्हें अभी देना है: $amount';
  }

  @override
  String outsideLabourPaidSaved(String name) {
    return '$name को भुगतान सेव हुआ';
  }

  @override
  String get outsideLabourPickOrAdd => 'पंक्ति से चुनें या नया नाम जोड़ें';

  @override
  String get idProofPhotosOnly => 'कार्ड की फ़ोटो जुड़ी है (नंबर नहीं)';

  @override
  String get addressLineLabel => 'पता (मकान, गली, इलाका)';

  @override
  String get addressCityLabel => 'शहर या कस्बा';

  @override
  String get addressPincodeLabel => 'पिनकोड';

  @override
  String get addressPincodeBad => 'पिनकोड 6 अंकों का होता है';

  @override
  String get idScanPhoneOnly => 'कार्ड पढ़ना सिर्फ़ फ़ोन पर काम करता है';

  @override
  String get idScanButton => 'कैमरे से कार्ड पढ़ें';

  @override
  String get idScanFront => 'आधार कार्ड के आगे का फ़ोटो लें';

  @override
  String get idScanBack => 'अब कार्ड के पीछे का फ़ोटो लें';

  @override
  String get idScanSkipBack => 'पीछे का छोड़ें';

  @override
  String get idScanTitle => 'जो पढ़ा गया उसे जाँचें';

  @override
  String get idScanHint => 'कैमरा गलती कर सकता है। गलत लाइन ठीक करें।';

  @override
  String get idScanNothing =>
      'कुछ पढ़ा नहीं गया। अच्छी रोशनी में फिर कोशिश करें, या खुद लिखें।';

  @override
  String get idScanUse => 'ये जानकारी इस्तेमाल करें';

  @override
  String get idScanDob => 'जन्म तिथि';

  @override
  String get idScanGender => 'लिंग';

  @override
  String get idScanRelative => 'पिता / माता / पति';

  @override
  String get idScanAddress => 'कार्ड पर पता';

  @override
  String get idDetailsTitle => 'पहचान पत्र की जानकारी';

  @override
  String get idDetailsRemove => 'ये जानकारी हटाएँ';

  @override
  String get idScanSavesPurchase =>
      'खरीद सेव करने पर, पहचान नंबर उसमें रखा जाएगा और ये जानकारी बेचने वाले के ग्राहक रिकॉर्ड में जाएगी।';

  @override
  String get idScanSavesCustomer =>
      'सेव करने पर, ये जानकारी इस ग्राहक के रिकॉर्ड में जाएगी।';

  @override
  String get idAddressUseTitle => 'आईडी कार्ड वाला पता इस्तेमाल करें?';

  @override
  String idAddressUseBody(String current, String fromCard) {
    return 'आईडी कार्ड पर $fromCard लिखा है। सेव किया गया पता $current है।';
  }

  @override
  String get idAddressUseYes => 'कार्ड वाला पता';

  @override
  String get idAddressUseNo => 'सेव वाला रखें';

  @override
  String get idScanPincode => 'पिनकोड';

  @override
  String get idScanDiscardTitle => 'स्कैन की गई जानकारी हटाएँ?';

  @override
  String get idScanDiscardBody =>
      'कैमरे ने जो पढ़ा और आपने यहाँ जो ठीक किया, वह सब चला जाएगा।';

  @override
  String get idScanDiscardYes => 'हटाएँ';

  @override
  String get leaveFormTitle => 'यह फ़ॉर्म छोड़ें?';

  @override
  String get leaveFormBody =>
      'आपने जो भरा है वह ड्राफ़्ट के रूप में रखा जाएगा। आगे भरने के लिए फ़ॉर्म फिर से खोलें।';

  @override
  String get leaveFormYes => 'छोड़ें';

  @override
  String shotsNext(String number, String total, String name) {
    return '$total में से फ़ोटो $number: $name';
  }

  @override
  String get shotsTake => 'फ़ोटो लें';

  @override
  String get shotsSkip => 'छोड़ें';

  @override
  String shotsSkipped(String name) {
    return 'छोड़ा गया: $name';
  }

  @override
  String get outsideLabourPageEmpty =>
      'किसी मरम्मत में अभी तक बाहर का काम नहीं है। जब काम बाहर जाए, तो बाहर के काम की रकम के पास चुनें कि किसने किया।';

  @override
  String get outsideLabourNothingOwed => 'बाहर के काम का कुछ बाकी नहीं';

  @override
  String get outsideLabourNoPerson => 'कोई व्यक्ति नहीं चुना';

  @override
  String get outsideLabourAgreed => 'तय';

  @override
  String get outsideLabourPaidLabel => 'दिया';

  @override
  String get outsideLabourOwedLabel => 'बाकी';

  @override
  String outsideLabourPayAll(String amount) {
    return 'सब दें ₹$amount';
  }

  @override
  String get outsideLabourJobPaid => 'पूरा दिया गया';

  @override
  String get outsideLabourOlderNotLoaded =>
      'पुराने काम लोड नहीं हुए। सिर्फ़ हाल के काम दिख रहे हैं।';

  @override
  String outsideLabourPayOne(String amount) {
    return '$amount दें';
  }

  @override
  String get shotsClose => 'हो गया';

  @override
  String shotsTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो ली गईं',
      one: '1 फ़ोटो ली गई',
    );
    return '$_temp0';
  }

  @override
  String get shotsNoCamera =>
      'कैमरा नहीं खुला। फ़ोन का अपना कैमरा इस्तेमाल करने के लिए इसे बंद करें।';

  @override
  String get shotGuideFront => 'फ़ोन का आगे का हिस्सा दिखाएँ';

  @override
  String get shotGuideTurnOver => 'फ़ोन को पलटें';

  @override
  String get shotGuideLeft => 'फ़ोन घुमाकर उसका बायाँ किनारा दिखाएँ';

  @override
  String get shotGuideRight => 'फ़ोन घुमाकर उसका दायाँ किनारा दिखाएँ';

  @override
  String get shotGuideEdges => 'फ़ोन झुकाकर उसका ऊपर और नीचे का किनारा दिखाएँ';

  @override
  String get shotGuideCardFront => 'पहचान पत्र का आगे का हिस्सा दिखाएँ';

  @override
  String get shotGuideCardTurnOver => 'पहचान पत्र को पलटें';

  @override
  String get shotGuideFace => 'कैमरा बेचने वाले के चेहरे की ओर करें';

  @override
  String get shotGuideAny => 'अगली फ़ोटो के लिए तैयार हो जाएँ';

  @override
  String get punchNotReadyTitle => 'पंच अभी तैयार नहीं है';

  @override
  String get punchGapLocation => 'दुकान की जगह तय नहीं है';

  @override
  String get punchGapHours => 'खुलने और बंद होने का समय तय नहीं है';

  @override
  String get punchGapPay => 'आपका वेतन तय नहीं है';

  @override
  String get punchAskOwner =>
      'मालिक से कहें कि सेटिंग्स में इसे पूरा करें। फिर आप पंच कर सकेंगे।';

  @override
  String get punchOpenSetup => 'हाज़िरी सेट करें';

  @override
  String get punchOwnerSetPay =>
      'हर स्टाफ़ का वेतन उनके हाज़िरी पेज पर तय करें।';

  @override
  String get salOvertimeRate => 'ओवरटाइम का प्रति घंटा वेतन';

  @override
  String get salOvertimeHelp =>
      'दुकान की ओवरटाइम दर के लिए खाली छोड़ें। इस व्यक्ति को ओवरटाइम नहीं देना हो तो 0 लिखें।';

  @override
  String get salBasisHint =>
      'मासिक पूरे समय के स्टाफ़ के लिए है। दैनिक या प्रति घंटा पार्ट-टाइम स्टाफ़ के लिए ठीक है।';

  @override
  String get salPrintSlip => 'पे-स्लिप प्रिंट करें';

  @override
  String get salPrintAllSlips => 'सभी पे-स्लिप प्रिंट करें';

  @override
  String get salSlipNothing => 'इस महीने किसी का वेतन तय नहीं है।';

  @override
  String get setPapers => 'कागज़ के डिज़ाइन';

  @override
  String get setPapersSub => 'बिल और फ़ॉर्म कैसे दिखें, चुनें';

  @override
  String get setLabelDesign => 'स्टिकर लेबल का डिज़ाइन';

  @override
  String get setLabelDesignSub => 'स्टिकर पर क्या और कहाँ दिखे, चुनें';

  @override
  String get paperBill => 'बिल';

  @override
  String get paperJobCard => 'रिपेयर जॉब कार्ड';

  @override
  String get paperFinalBill => 'रिपेयर का अंतिम बिल';

  @override
  String get paperDeclaration => 'फ़ोन ख़रीद फ़ॉर्म';

  @override
  String get paperPayslip => 'वेतन पर्ची';

  @override
  String get designClassic => 'क्लासिक';

  @override
  String get designModern => 'मॉडर्न';

  @override
  String get designCompact => 'कॉम्पैक्ट';

  @override
  String get designPlain => 'सादा काला-सफ़ेद';

  @override
  String get designPick => 'डिज़ाइन चुनें';

  @override
  String get designInUse => 'उपयोग में';

  @override
  String get designChanged => 'आपने बदला';

  @override
  String get designChange => 'इस डिज़ाइन को बदलें';

  @override
  String get designColour => 'मुख्य रंग';

  @override
  String get designTop => 'पन्ने का ऊपरी हिस्सा';

  @override
  String get designTopClassic => 'सामान्य';

  @override
  String get designTopBand => 'रंगीन पट्टी';

  @override
  String get designTopCentered => 'बीच में';

  @override
  String get designTopSimple => 'छोटा';

  @override
  String get designMargin => 'किनारे की जगह';

  @override
  String get marginTight => 'कम';

  @override
  String get marginNormal => 'सामान्य';

  @override
  String get marginWide => 'ज़्यादा';

  @override
  String get designShowLogo => 'मेरा लोगो दिखाएँ';

  @override
  String get designShowTerms => 'शर्तें और वारंटी दिखाएँ';

  @override
  String get designShowWatermark => 'पीछे हल्का दुकान का नाम दिखाएँ';

  @override
  String get designShaded => 'डिब्बों के पीछे हल्का रंग';

  @override
  String get designReset => 'मूल डिज़ाइन पर लौटें';

  @override
  String get designSample => 'नमूना देखें';

  @override
  String get designThisPhone =>
      'यहाँ आप जो चुनेंगे, दुकान में सभी उसी से प्रिंट करेंगे।';

  @override
  String get designNoPreview => 'पूर्वावलोकन नहीं';

  @override
  String get labelPartShop => 'दुकान का नाम';

  @override
  String get labelPartTitle => 'फ़ोन का नाम';

  @override
  String get labelPartSubtitle => 'विवरण';

  @override
  String get labelPartBarcode => 'बारकोड';

  @override
  String get labelPartNumber => 'नंबर (हमेशा दिखेगा)';

  @override
  String get labelPartPrice => 'क़ीमत';

  @override
  String get labelDesignStandard => 'सामान्य';

  @override
  String get labelDesignBigPrice => 'बड़ी क़ीमत';

  @override
  String get labelDesignBarcode => 'सिर्फ़ बारकोड';

  @override
  String get labelDesignNamePrice => 'नाम और क़ीमत';

  @override
  String get labelParts => 'क्या दिखे, ऊपर से नीचे';

  @override
  String get labelSizeTitle => 'स्टिकर का आकार';

  @override
  String get labelBigText => 'बड़े अक्षर';

  @override
  String get labelMoveUp => 'ऊपर करें';

  @override
  String get labelMoveDown => 'नीचे करें';

  @override
  String get labelSizeNote =>
      'यह आकार फ़ोन के प्रिंट मेन्यू से छापने पर लगेगा। ब्लूटूथ प्रिंटर वही आकार लेगा जो लेबल प्रिंटर में रखा है।';

  @override
  String get previewButton => 'पूर्वावलोकन';

  @override
  String get previewZoomIn => 'ज़ूम इन';

  @override
  String get previewZoomOut => 'ज़ूम आउट';

  @override
  String get previewFit => 'स्क्रीन में फिट करें';

  @override
  String get previewHint =>
      'ज़ूम करने के लिए दो उँगलियों से दबाएँ या दो बार टैप करें। हिलाने के लिए खींचें।';

  @override
  String get previewUnavailable =>
      'इस फ़ोन पर पूर्वावलोकन नहीं दिख सका। फिर भी आप छाप या भेज सकते हैं।';

  @override
  String get previewLoading => 'पन्ना तैयार हो रहा है';

  @override
  String previewPage(int n, int total) {
    return 'पन्ना $n / $total';
  }

  @override
  String get pushCheckTitle => 'ऐप बंद होने पर संदेश';

  @override
  String get pushPhoneYes =>
      'यह फ़ोन ऐप बंद होने पर संदेश पाने के लिए जुड़ा है।';

  @override
  String get pushPhoneNo =>
      'यह फ़ोन अभी नहीं जुड़ा है। इंटरनेट चालू करके ऐप खोलें, नोटिफ़िकेशन की अनुमति दें, फिर यहाँ दोबारा देखें।';

  @override
  String get pushServerNever =>
      'दुकान के सर्वर ने अभी तक कोई संदेश नहीं भेजा। अगर टीम ने काम किया है, तो सर्वर वाला हिस्सा सेट नहीं है या डिप्लॉय नहीं हुआ है।';

  @override
  String pushServerLast(String date) {
    return 'दुकान के सर्वर ने आख़िरी संदेश $date को भेजा।';
  }

  @override
  String get pushNotYours =>
      'आपके अपने किए काम की ख़बर आपको नहीं आती। जाँचने के लिए दूसरे फ़ोन पर किसी स्टाफ़ से रिपेयर लेने या बिल बनाने को कहें। ऐप बंद होने पर भी मालिक का फ़ोन बजना चाहिए।';

  @override
  String get moreChangeStatus => 'स्थिति बदलें';

  @override
  String get similarTitle => 'पहले से मौजूद जैसा लगता है';

  @override
  String similarBody(String value) {
    return '“$value” सूची में मौजूद के करीब है। वही इस्तेमाल करें, या इसे नया जोड़ें?';
  }

  @override
  String similarUse(String value) {
    return '“$value” इस्तेमाल करें';
  }

  @override
  String similarAddNew(String value) {
    return '“$value” को नया जोड़ें';
  }

  @override
  String addOptionNamed(String value) {
    return '“$value” जोड़ें';
  }

  @override
  String get ledgerNothingYet => 'अभी कुछ नहीं चुकाया';

  @override
  String get ledgerPaid => 'चुकाया';

  @override
  String get ledgerPaidTotal => 'कुल चुकाया';

  @override
  String get ledgerAdvance => 'एडवांस';

  @override
  String get ledgerAtPickup => 'लेते समय चुकाया';

  @override
  String get ledgerGivenBack => 'लौटाया';

  @override
  String get ledgerStillToCollect => 'अभी लेना बाकी';

  @override
  String get ledgerAtCounter => 'काउंटर पर चुकाया';

  @override
  String get ledgerCollectedLater => 'बाद में लिया';

  @override
  String get ledgerRefund => 'वापस किया';

  @override
  String get ledgerToSeller => 'बेचने वाले को चुकाया';

  @override
  String get ledgerPurchase => 'फ़ोन के लिए चुकाया';

  @override
  String get ledgerStillToPay => 'बेचने वाले को अभी देना बाकी';

  @override
  String get ledgerCosts => 'लागत';

  @override
  String get ledgerResult => 'नतीजा';

  @override
  String get imeiTopTitle => 'पहले IMEI स्कैन करें';

  @override
  String get imeiTopBody => 'ब्रांड, मॉडल और IMEI अपने आप भर जाते हैं';

  @override
  String get imeiTopButton => 'IMEI स्कैन';

  @override
  String get imeiTopAgain => 'फिर से स्कैन';

  @override
  String get imeiTopLooking => 'मॉडल ढूँढ रहे हैं...';

  @override
  String imeiTopFound(String device) {
    return 'मॉडल मिला: $device';
  }

  @override
  String get imeiTopNotFound =>
      'यह मॉडल अभी सूची में नहीं है। ब्रांड और मॉडल नीचे टाइप करें।';

  @override
  String get imeiTopCouldNot =>
      'अभी मॉडल की सूची नहीं देख पाए। ब्रांड और मॉडल नीचे टाइप करें।';

  @override
  String imeiTopDiffers(String device) {
    return 'सूची में $device है। नीचे जो टाइप है वह अलग है।';
  }

  @override
  String get imeiTopUse => 'सूची वाला लें';

  @override
  String get imeiTopCheckDigit =>
      'इस IMEI का आख़िरी अंक मेल नहीं खाता। फिर से स्कैन करें या नंबर जाँचें।';

  @override
  String idScanFrontOf(String card) {
    return '$card के आगे वाले हिस्से की फ़ोटो लें';
  }

  @override
  String get idScanCardAadhaar => 'आधार कार्ड';

  @override
  String get idScanCardPan => 'पैन कार्ड';

  @override
  String get idScanCardVoter => 'वोटर आईडी कार्ड';

  @override
  String get idScanCardLicence => 'ड्राइविंग लाइसेंस';

  @override
  String dateMonthsCount(int count) {
    return '$count महीना';
  }

  @override
  String get dateOneYear => '1 साल';

  @override
  String get reportRangeFrom => 'किस दिन से?';

  @override
  String get reportRangeTo => 'किस दिन तक?';

  @override
  String get settingsSounds => 'क्लिक और कंपन';

  @override
  String get settingsSoundsHelp =>
      'तारीख़ के पहियों पर टिक, स्कैन पढ़ने या सेव होने पर क्लिक और कंपन, सेव न होने पर दो कंपन। इस फ़ोन की टच साउंड और वाइब्रेशन सेटिंग के अनुसार।';

  @override
  String get attHowTitle => 'हाज़िरी और वेतन कैसे काम करते हैं';

  @override
  String get attHow1 =>
      'स्टाफ आते समय ‘पंच इन’ और जाते समय ‘पंच आउट’ दबाता है। यह बटन होम स्क्रीन पर है।';

  @override
  String get attHow2 =>
      'महीने के अंत में और > हाज़िरी खोलें और किसी एक पर टैप करें। काम के दिन, देर के दिन और ओवरटाइम दिखेंगे।';

  @override
  String get attHow3 =>
      'उसी पेज पर वेतन तय करें, एडवांस, बोनस या कटौती जोड़ें, फिर ‘भुगतान हुआ’ दबाएँ। वह रकम खर्च में जुड़ जाती है।';

  @override
  String get attSetupTitle => 'सेटअप की प्रगति';

  @override
  String get attCheckSpot => 'दुकान की जगह सेव है (या दूरी की जाँच बंद है)';

  @override
  String get attCheckHours => 'खुलने का समय तय है';

  @override
  String get attCheckOff => 'हफ्ते की छुट्टी चुनी है';

  @override
  String get attCheckOffStatus => 'दूरी की जाँच बंद है';

  @override
  String get attCardWhere => 'आपकी दुकान कहाँ है?';

  @override
  String get attCardWhereHelp =>
      'यह चालू हो तो स्टाफ तभी पंच कर सकता है जब वह दुकान पर हो। दुकान के अंदर काउंटर के पास खड़े होकर हरा बटन एक बार दबाएँ।';

  @override
  String get attSpotIsSet => 'दुकान की जगह सेव है';

  @override
  String get attSpotIsMissing => 'दुकान की जगह अभी सेव नहीं है';

  @override
  String get attSpotHow =>
      'टिप: फोन में लोकेशन चालू करें और कुछ सेकंड रुकें। यह दुकान के अंदर करें, बाहर नहीं।';

  @override
  String get attRadiusSmall =>
      '50 मी: छोटी दुकान। स्टाफ को अंदर या दरवाज़े पर होना होगा।';

  @override
  String get attRadiusMedium =>
      '100 मी: दुकान और उसके सामने की सड़क। ज़्यादातर दुकानों के लिए अच्छा।';

  @override
  String get attRadiusLarge =>
      '200 मी: बड़ी दुकान, या बाज़ार/मॉल के अंदर की दुकान।';

  @override
  String get attRadiusHuge =>
      '500 मी: बहुत बड़ा इलाका। स्टाफ काफी दूर से भी पंच कर सकता है।';

  @override
  String get attLateHelp =>
      'खुलने के समय और छूट के समय के बाद पंच करे तो वह देर से माना जाता है।';

  @override
  String get attHalfDayHelp =>
      'कोई एक दिन में इससे कम घंटे काम करे तो वह दिन आधा गिना जाता है। बंद रखने पर पंच वाला हर दिन पूरा दिन गिना जाता है।';

  @override
  String get attWeeklyOffHelp =>
      'वह दिन या दिन चुनें जब स्टाफ के लिए दुकान बंद रहती है। ये दिन गैर-हाज़िर नहीं गिने जाते।';

  @override
  String get attPayCardTitle => 'वेतन कैसे निकाला जाता है';

  @override
  String get attPayCardHelp =>
      'किसी का महीना खोलकर वेतन देते समय ये दो सेटिंग काम आती हैं।';

  @override
  String get attPayExampleMonth =>
      'उदाहरण: 31 दिन के महीने में एक दिन का वेतन = वेतन ÷ 31।';

  @override
  String attPayExample(String salary, String days, String perDay) {
    return 'उदाहरण: ₹$salary वेतन ÷ $days = एक दिन के ₹$perDay।';
  }

  @override
  String get staffRolesTitle => 'कौन क्या कर सकता है';

  @override
  String get staffRoleAdminLong =>
      'मालिक और वे लोग जिन पर आप भरोसा करते हैं। वे खर्च, मुनाफा, रिपोर्ट और वेतन देख सकते हैं, और सेटिंग व स्टाफ बदल सकते हैं।';

  @override
  String get staffRoleStaffLong =>
      'आपकी टीम। वे पंच करते हैं, बिल बनाते हैं, रिपेयर लेते हैं और बेचते हैं। वे खर्च, मुनाफा, रिपोर्ट या वेतन नहीं देख सकते और सेटिंग नहीं बदल सकते।';

  @override
  String get staffRolesHowTo =>
      'किसी को जोड़ने के लिए ‘आमंत्रित करें’ दबाकर उसका ईमेल लिखें। उसी ईमेल से साइन इन करते ही वह जुड़ जाएगा। भूमिका बदलने या हटाने के लिए नाम के पास तीन-बिंदु वाला बटन दबाएँ।';

  @override
  String get staffRoleAdminShort =>
      'एडमिन: खर्च, मुनाफा, रिपोर्ट और वेतन देख सकता है, सेटिंग व स्टाफ बदल सकता है।';

  @override
  String get staffRoleStaffShort =>
      'स्टाफ: बिल, बिक्री और रिपेयर ले सकता है। खर्च, मुनाफा, रिपोर्ट या वेतन नहीं देख सकता और सेटिंग नहीं बदल सकता।';

  @override
  String get salStepsTitle => 'वेतन कैसे दें';

  @override
  String get salSteps =>
      '1. ऊपर के दिन और रकम जाँचें।\n2. पहले दिया गया एडवांस, बोनस या कटौती हो तो जोड़ें।\n3. रखने के लिए ‘महीना सेव करें’ दबाएँ।\n4. पैसे देते समय ‘भुगतान हुआ’ दबाएँ। यह रकम खर्च में जुड़ जाती है।';

  @override
  String get salBasisMonthlyHelp =>
      'मासिक: हर महीने एक ही वेतन। गैर-हाज़िर और आधे दिन के पैसे कटते हैं।';

  @override
  String get salBasisDailyHelp => 'दैनिक: काम किए हर दिन के लिए एक रकम।';

  @override
  String get salBasisHourlyHelp =>
      'घंटे के हिसाब से: काम किए हर घंटे के लिए एक रकम।';

  @override
  String get setWhatIsThis => 'यह किसलिए है?';

  @override
  String get setDiscountsExample =>
      'उदाहरण: ₹1,000 के बिल पर परिवार (10%) पर ग्राहक ₹900 देगा।';

  @override
  String get repairWarrantyExample =>
      'उदाहरण: 30 दिन। 1 मार्च को लौटाए गए फोन की वारंटी 31 मार्च तक।';

  @override
  String get checklistExample =>
      'उदाहरण: डिस्प्ले, टच, चार्जिंग, स्पीकर। फोन लौटाने से पहले रिपेयर पेज पर हर एक पर टिक करना होगा।';

  @override
  String get shopDetailsExtra =>
      'इन्हें एक बार भरें। स्टाफ के सभी फोन यही जानकारी इस्तेमाल करते हैं।';

  @override
  String get setPapersSubLong =>
      'हर कागज़ कैसा दिखे, चुनें: बिल, जॉब शीट, खरीद फ़ॉर्म और वेतन पर्ची। नमूना देखने के लिए किसी डिज़ाइन पर टैप करें।';

  @override
  String get setLabelDesignSubLong =>
      'फोन और सामान के छोटे स्टिकर पर क्या छपे (नाम, कीमत, IMEI, बारकोड) और कहाँ, यह चुनें।';

  @override
  String get helpStartTour => 'टूर शुरू करें';

  @override
  String get lineCustomers => 'यहाँ खरीदने, बेचने या मरम्मत कराने वाले सभी';

  @override
  String get lineDuePayments => 'ग्राहकों से मिलने वाला बाकी पैसा';

  @override
  String get lineEnquiries => 'ग्राहकों ने क्या माँगा';

  @override
  String get lineScanner => 'कोड से फ़ोन, सामान या मरम्मत खोजें';

  @override
  String get lineLabels => 'फ़ोन और सामान के दाम वाले स्टिकर';

  @override
  String get lineExpenses => 'दुकान से जाने वाला पैसा';

  @override
  String get lineSuppliers => 'जिन दुकानों से आप माल खरीदते हैं';

  @override
  String get lineReports => 'दुकान कैसी चल रही है';

  @override
  String get lineRatings => 'ग्राहकों के दिए सितारे';

  @override
  String get lineTasksAdmin => 'स्टाफ़ को दिए गए काम';

  @override
  String get lineTasksStaff => 'मालिक के दिए हुए काम';

  @override
  String get lineImportContacts => 'इस फ़ोन के संपर्कों से ग्राहक जोड़ें';

  @override
  String get lineProducts => 'जो सामान आप बेचते हैं, और कितना बचा है';

  @override
  String get lineOutsideLabour => 'बाहर के लोग जो आपके लिए मरम्मत करते हैं';

  @override
  String get lineOwedToSellers =>
      'खरीदे हुए फ़ोनों का बाकी पैसा जो आपको देना है';

  @override
  String get lineStaff => 'दुकान में काम करने वाले लोग';

  @override
  String get lineAttendance => 'कौन कब काम पर आया';

  @override
  String get introProducts =>
      'कवर, चार्जर और ग्लास जैसा सामान जो आप बेचते हैं। देखें कितना बचा है और क्या मँगाना है। बिक्री होने पर स्टॉक अपने आप घटता है।';

  @override
  String get introOutsideLabour =>
      'बाहर के लोग जो आपके लिए मरम्मत करते हैं। देखें किसने क्या किया, आपने कितना दिया और कितना बाकी है।';

  @override
  String get introOwedToSellers =>
      'जिन्होंने दुकान को फ़ोन बेचा और जिन्हें पूरा पैसा नहीं मिला है। पैसा देते समय भुगतान बटन दबाएँ।';

  @override
  String get introStaff =>
      'दुकान में काम करने वाले लोग। नया व्यक्ति जोड़ें और चुनें कि कौन क्या देख और कर सकता है।';

  @override
  String get introAttendance =>
      'कौन कब काम पर आया। स्टाफ़ आते समय और जाते समय पंच करते हैं।';

  @override
  String get rateSayFriendly => 'अच्छा व्यवहार';

  @override
  String get rateSayExplained => 'ठीक से समझाया';

  @override
  String get rateSayQuick => 'तुरंत मदद की';

  @override
  String get rateSayRude => 'ठीक से बात नहीं की';

  @override
  String get rateSayUnexplained => 'समझाया नहीं';

  @override
  String get rateSayWaited => 'इंतज़ार कराया';

  @override
  String get rateSayWorks => 'बढ़िया चल रहा है';

  @override
  String get rateSayNeat => 'साफ़ काम';

  @override
  String get rateSaySafe => 'डेटा सुरक्षित रहा';

  @override
  String get rateSayNotfixed => 'खराबी ठीक नहीं हुई';

  @override
  String get rateSayNewproblem => 'नई खराबी आ गई';

  @override
  String get rateSayUntidy => 'काम साफ़ नहीं';

  @override
  String get rateSayQuality => 'अच्छी क्वालिटी';

  @override
  String get rateSayWanted => 'जो चाहिए था वही मिला';

  @override
  String get rateSayChoice => 'बहुत विकल्प';

  @override
  String get rateSayNotastold => 'जैसा बताया वैसा नहीं';

  @override
  String get rateSayFault => 'खराबी है';

  @override
  String get rateSayFewchoices => 'कम विकल्प';

  @override
  String get rateSayOntime => 'समय पर मिला';

  @override
  String get rateSayGoodprice => 'अच्छी कीमत';

  @override
  String get rateSaySlow => 'बहुत समय लगा';

  @override
  String get rateSayCostly => 'कीमत ज़्यादा';

  @override
  String get rateSaySurprise => 'खर्च पहले नहीं बताया';

  @override
  String get ratePartWho => 'जिसने आपकी मदद की';

  @override
  String get ratePartRepair => 'मरम्मत';

  @override
  String get ratePartSale => 'जो आपने खरीदा';

  @override
  String get ratePartTime => 'समय और कीमत';

  @override
  String get rateStepPick => 'सितारों पर टैप करें';

  @override
  String get rateLike => 'क्या अच्छा लगा?';

  @override
  String get rateBetter => 'क्या बेहतर हो सकता है?';

  @override
  String get rateWrong => 'क्या गलत हुआ?';

  @override
  String get rateMany => 'जितने चाहें उतने चुनें';

  @override
  String get rateNext => 'आगे';

  @override
  String get rateSkip => 'छोड़ें';

  @override
  String get rateTitleAny => 'हमें रेट करें';

  @override
  String get ratingsWeakTitle => 'कौन सा हिस्सा कमज़ोर है';

  @override
  String get ratingsNobody => 'किसी का नाम नहीं';

  @override
  String get ratingsByPerson => 'व्यक्ति के अनुसार';

  @override
  String get ratingsSells => 'बिक्री';

  @override
  String get ratingsPartWho => 'मदद करने वाला';

  @override
  String get ratingsPartSale => 'खरीदा हुआ सामान';

  @override
  String get setRatingAnswers => 'तैयार जवाब';

  @override
  String get setRatingAnswersSub => 'रेटिंग देते समय ग्राहक जो चुन सकते हैं';

  @override
  String get setRatingAnswersHelp =>
      'सितारे देने के बाद ग्राहक इनमें से चुन सकता है। ज़्यादा और कम सितारों की अपनी सूची है। बदलाव अगली रेटिंग से लागू होगा।';

  @override
  String get setRatingHigh => '4 या 5 सितारे';

  @override
  String get setRatingLow => '1 से 3 सितारे';

  @override
  String get setRatingAdd => 'जवाब जोड़ें';

  @override
  String get setRatingReset => 'सामान्य जवाब वापस लाएँ';

  @override
  String get setRatingLong => '40 अक्षरों से कम रखें।';

  @override
  String get setRatingFull => 'एक सूची में 8 जवाब तक। पहले एक हटाएँ।';

  @override
  String get setRatingHave => 'यह जवाब पहले से सूची में है।';

  @override
  String get setRatingNone =>
      'यहाँ कोई जवाब नहीं। ग्राहक को सिर्फ़ सितारे दिखेंगे।';

  @override
  String ratingBill(String number) {
    return 'बिल $number';
  }

  @override
  String rateStepOf(int step, int total) {
    return 'चरण $step / $total';
  }

  @override
  String get introCustomers =>
      'हर वह व्यक्ति जिसने आपसे फोन खरीदा, बेचा या रिपेयर कराया। किसी पर टैप करें तो उसके बिल, रिपेयर, वॉलेट और बकाया दिखेंगे। आप यहाँ जोड़ सकते हैं, या बिल बनाते या रिपेयर लेते समय ‘नया जोड़ें’ से।';

  @override
  String get introDuePayments =>
      'बिल और रिपेयर का वह पैसा जो ग्राहकों को अभी दुकान को देना है, हर ग्राहक की एक लाइन। वसूलने के लिए ग्राहक पर टैप करें। फाइनेंस वाले बिल यहाँ नहीं हैं, क्योंकि फाइनेंस कंपनी आपको भुगतान करती है।';

  @override
  String get introEnquiries =>
      'वे ग्राहक जिन्होंने ऐसा फोन या पार्ट माँगा जो आपके पास नहीं था। उनकी माँग और नंबर सेव करें, वापस कॉल का दिन तय करें, और समय आने पर कॉल करें।';

  @override
  String get introScanner =>
      'कैमरा किसी IMEI या बारकोड पर रखें और पता करें कि वह किस फोन, सामान या रिपेयर का है।';

  @override
  String get introLabels =>
      'फोन और सामान के दाम वाले स्टिकर लेबल प्रिंटर पर छापें। स्टिकर पर क्या दिखे, यह सेटिंग > लेबल डिज़ाइन में तय होता है।';

  @override
  String get introExpenses =>
      'दुकान से बाहर जाने वाला पैसा: किराया, चाय, पार्ट्स, वेतन आदि। हर एंट्री रिपोर्ट में गिनी जाती है।';

  @override
  String get introSuppliers =>
      'वे दुकानें जिनसे आप माल खरीदते हैं। क्या खरीदा, कितना दिया और कितना बाकी है, यह दर्ज करें और बाकी बाद में चुकाएँ।';

  @override
  String get introReports =>
      'दुकान कैसी चल रही है: किसी दिन, हफ्ते, महीने या चुनी हुई तारीखों की आमदनी, खर्च और मुनाफा। यह पेज सिर्फ एडमिन देखते हैं।';

  @override
  String get introRatings =>
      'रिपेयर के बाद ग्राहकों ने जो स्टार दिए, और कितने लोगों ने रेटिंग लिंक का जवाब दिया।';

  @override
  String get introTasksAdmin =>
      'वे काम जो आप स्टाफ को देते हैं, एक बार या रोज़। स्टाफ इन्हें ‘मेरे काम’ में देखता है और पूरा होने पर टिक करता है।';

  @override
  String get introTasksStaff =>
      'मालिक ने आपको जो काम दिए हैं। हर काम पूरा होने पर टिक करें।';

  @override
  String get introImportContacts =>
      'इस फोन के कॉन्टैक्ट्स से ग्राहक लाएँ, ताकि किसी को दोबारा टाइप न करना पड़े।';

  @override
  String get homeAttendance => 'हाज़िरी';

  @override
  String homeLateCount(int count) {
    return 'देर · $count';
  }

  @override
  String homeDueTodayCount(int count) {
    return 'आज देना है · $count';
  }

  @override
  String homeReadyCount(int count) {
    return 'ले जाने को तैयार · $count';
  }

  @override
  String homeCallBacksCount(int count) {
    return 'आज वापस कॉल · $count';
  }

  @override
  String homeReadySince(String when) {
    return '$when से तैयार';
  }

  @override
  String homeReadyMessage(String device) {
    return 'नमस्ते, आपका $device तैयार है। कृपया आकर ले जाएँ।';
  }

  @override
  String homeWants(String model) {
    return '$model चाहिए';
  }

  @override
  String homeCallAt(String time) {
    return '$time बजे कॉल करें';
  }

  @override
  String homeCallSince(String when) {
    return '$when से कॉल बाकी';
  }

  @override
  String get homeYesterday => 'कल';

  @override
  String get homeCall => 'कॉल';

  @override
  String get homeWhatsApp => 'WhatsApp';

  @override
  String get homeSwipeHint => 'कॉल के लिए दाएँ, WhatsApp के लिए बाएँ खिसकाएँ';

  @override
  String get homeNoNumber => 'इस ग्राहक का नंबर सेव नहीं है';

  @override
  String get homeCouldNotOpen => 'डायलर या WhatsApp नहीं खुला';

  @override
  String homeMostAsked(String models) {
    return 'सबसे ज़्यादा पूछा: $models';
  }

  @override
  String get homeOwnerOnly => 'सिर्फ़ मालिक';

  @override
  String get homeBillsNotPaid => 'बिल जिनका भुगतान बाकी है';

  @override
  String get homeStartNew => 'नई बिक्री, मरम्मत, फ़ोन ख़रीद या पूछताछ';

  @override
  String get homeCloseMenu => 'बंद करें';

  @override
  String homeWorkedToday(String time) {
    return 'आज $time';
  }

  @override
  String homeClock(String h, String m, String s) {
    return '$h घं $m मि $s से';
  }

  @override
  String tabHeaderOpen(int count) {
    return '$count खुले';
  }

  @override
  String tabHeaderLate(int count) {
    return '$count देरी से';
  }

  @override
  String tabHeaderDueToday(int count) {
    return 'आज $count';
  }

  @override
  String tabHeaderToday(String amount) {
    return 'आज ₹$amount';
  }

  @override
  String tabHeaderOwed(String amount) {
    return '₹$amount बाकी';
  }

  @override
  String tabHeaderOnHand(int count) {
    return '$count हाथ में';
  }

  @override
  String tabHeaderPaid(String amount) {
    return 'दिए ₹$amount';
  }

  @override
  String get chipLate => 'देरी';

  @override
  String get chipReady => 'तैयार';

  @override
  String get chipWaitingOk => 'मंज़ूरी बाकी';

  @override
  String get chipPartsAwaiting => 'पार्ट्स बाकी';

  @override
  String get helpRepairTabsTitle => 'टैब का मतलब';

  @override
  String get helpRepairTabs =>
      'खुले = दुकान में अभी पड़े सभी काम। मेरे काम = जो आपको दिए गए। आज = जिनका आज देने का वादा है। देरी = वादे का दिन निकल गया। तैयार = ठीक हो गया, ग्राहक का इंतज़ार। मंज़ूरी बाकी = ग्राहक को कीमत माननी है। बाकी टैब काम का चरण बताते हैं। खोज हर काम में देखती है, पूरे हुए कामों में भी।';

  @override
  String get helpSaleTabsTitle => 'टैब का मतलब';

  @override
  String get helpSaleTabs =>
      'पूरे = जो बिल बन चुके; सामान जा चुका। ड्राफ़्ट = शुरू किए पर पूरे नहीं हुए बिल: अभी कुछ नहीं हिला, इन्हें पूरा करें या हटा दें। रद्द = जो बिल वापस लिए गए। सभी = हर बिल।';

  @override
  String get swipeToContactHint =>
      'कॉल के लिए दाएँ, WhatsApp के लिए बाएँ खिसकाएँ';

  @override
  String get pickDateTitle => 'दिन चुनें';

  @override
  String timeNowAt(String time) {
    return 'अभी · $time';
  }

  @override
  String get patternSheetSub => 'वैसे ही बनाएँ जैसे ग्राहक फ़ोन खोलता है';

  @override
  String get patternOrder => 'क्रम';

  @override
  String get patternSheetHint =>
      'घेरे वाला बिंदु वह है जहाँ से ग्राहक शुरू करता है। उनके सामने बनाएँ, फिर उनसे जाँचने को कहें।';

  @override
  String get imeiScanWaiting => 'बारकोड की ओर करें';

  @override
  String get formDraftSaved => 'ड्राफ़्ट सहेजा गया';

  @override
  String get repStepCustomer => 'ग्राहक और फ़ोन';

  @override
  String get repStepLock => 'लॉक और खराबी';

  @override
  String get repStepMoney => 'पैसे और तारीख़ें';

  @override
  String get repStepCustomerQ => 'किसका फ़ोन है?';

  @override
  String get repStepLockQ => 'लॉक कैसा है, और खराबी क्या है?';

  @override
  String wizNextTo(String step) {
    return 'आगे: $step';
  }

  @override
  String get ownerOnly => 'सिर्फ़ मालिक';

  @override
  String get saleStepBill => 'बिल';

  @override
  String get saleStepPayment => 'भुगतान';

  @override
  String get saleStepBillQ => 'कौन खरीद रहा है, और क्या?';

  @override
  String get saleStepPaymentQ => 'भुगतान कैसे कर रहे हैं?';

  @override
  String get saleScanTitle => 'फ़ोन या सामान स्कैन करें';

  @override
  String get saleScanBody => 'सीधे बिल में जुड़ जाएगा';

  @override
  String saleScanAlready(String name) {
    return '$name पहले से इस बिल में है';
  }

  @override
  String saleScanNothing(String code) {
    return 'दुकान में $code कोड वाला कुछ नहीं है';
  }

  @override
  String saleScanAdded(String name) {
    return '$name बिल में जुड़ गया';
  }

  @override
  String get saleScanNext => 'अगला स्कैन करें, या हो गया दबाएँ';

  @override
  String saleScanCount(int count) {
    return '$count जोड़े गए';
  }

  @override
  String saleScanNoneLeft(String name) {
    return 'शेल्फ़ पर और $name नहीं है';
  }

  @override
  String saleLinesPieces(int lines, int pieces) {
    return '$lines लाइन · $pieces नग';
  }

  @override
  String get billDiscountRupees => '₹ रकम';

  @override
  String get billDiscountPercent => 'बिल का %';

  @override
  String billDiscountNewTotal(String off, String total) {
    return '$off छूट · नया कुल $total';
  }

  @override
  String get pickSearchBrand => 'ब्रांड खोजें या लिखें';

  @override
  String pickSearchModels(String brand) {
    return '$brand के मॉडल खोजें';
  }

  @override
  String get salePaidBy => 'भुगतान का तरीका';

  @override
  String get homeRowEnquiries => 'खुली पूछताछ';

  @override
  String get homeRowLowStock => 'कम स्टॉक';

  @override
  String get homeRowPendingBills => 'अधूरे बिल';

  @override
  String get homeRowCreditDue => 'बकाया भुगतान';

  @override
  String homeSpentShort(String amount) {
    return '$amount खर्च';
  }

  @override
  String rowTodayAt(String time) {
    return 'आज $time';
  }

  @override
  String get stkAcross => 'आड़ी';

  @override
  String get stkAdd => 'स्टिकर पर जोड़ें';

  @override
  String get stkAddTitle => 'स्टिकर पर जोड़ें';

  @override
  String get stkAlignLeft => 'बाएँ';

  @override
  String get stkAlignMiddle => 'बीच में';

  @override
  String get stkAlignRight => 'दाएँ';

  @override
  String get stkBarcode => 'बारकोड';

  @override
  String get stkBigger => 'बड़ा लिखें';

  @override
  String get stkBold => 'मोटा';

  @override
  String get stkBox => 'डिब्बा';

  @override
  String get stkCanvasHint =>
      'किसी हिस्से को चुनने के लिए छुएँ। उसे कहीं भी खींचें; कोना खींचकर बड़ा या छोटा करें।';

  @override
  String get stkChangeWords => 'शब्द बदलें';

  @override
  String get stkCodeType => 'कोड का प्रकार';

  @override
  String get stkCodesShapes => 'कोड और आकार';

  @override
  String get stkCopy => 'कॉपी';

  @override
  String get stkDashed => 'टूटी लाइन';

  @override
  String get stkDate => 'तारीख';

  @override
  String get stkDelete => 'हटाएँ';

  @override
  String get stkDetails => 'विवरण';

  @override
  String get stkFilledIn => 'प्रिंट के समय भरा जाता है';

  @override
  String get stkForEveryone => 'दुकान का हर फ़ोन यही स्टिकर छापता है';

  @override
  String get stkGrade => 'ग्रेड';

  @override
  String get stkHolds => 'कोड में क्या है';

  @override
  String get stkImei => 'IMEI';

  @override
  String get stkImeiNote =>
      'स्कैन करने पर फ़ोन लेबल नंबर से मिलता है। IMEI वाला कोड ग्राहक या खरीदार के पढ़ने के लिए है।';

  @override
  String get stkKeepEditing => 'बदलाव जारी रखें';

  @override
  String get stkLabelNumber => 'लेबल नंबर';

  @override
  String get stkLarge => 'बड़ा';

  @override
  String get stkLeaveBody =>
      'स्टिकर के बदलाव सेव नहीं हुए। दूसरे फ़ोन अभी पुराना स्टिकर छापते हैं।';

  @override
  String get stkLeaveTitle => 'बिना सेव किए जाएँ?';

  @override
  String get stkLine => 'लाइन';

  @override
  String get stkMedium => 'मध्यम';

  @override
  String get stkNotSaved => 'सेव नहीं हुआ';

  @override
  String get stkOnSticker => 'स्टिकर पर';

  @override
  String get stkOther => 'दूसरा';

  @override
  String get stkOtherSize => 'स्टिकर का आकार (mm)';

  @override
  String get stkOwnWords => 'अपने शब्द';

  @override
  String get stkOwnWordsHint => 'जैसे: 7 दिन बाद वापसी नहीं';

  @override
  String get stkPhoneName => 'फ़ोन का नाम';

  @override
  String get stkPrice => 'दाम';

  @override
  String get stkPrintTest => 'यह स्टिकर मेरे प्रिंटर पर छापें';

  @override
  String get stkQr => 'QR कोड';

  @override
  String get stkRedo => 'फिर से करें';

  @override
  String get stkSave => 'सबके लिए सेव करें';

  @override
  String get stkSaved => 'सेव हो गया। अब हर फ़ोन यही स्टिकर छापता है।';

  @override
  String get stkShopName => 'दुकान का नाम';

  @override
  String get stkShopPhone => 'दुकान का फ़ोन';

  @override
  String get stkSize => 'स्टिकर का आकार';

  @override
  String get stkSizeRange => 'चौड़ाई 15 से 72 mm, ऊँचाई 10 से 150 mm।';

  @override
  String get stkSmall => 'छोटा';

  @override
  String get stkSmaller => 'छोटा लिखें';

  @override
  String get stkSolid => 'पूरी लाइन';

  @override
  String get stkStyle => 'तरीका';

  @override
  String get stkTall => 'ऊँचाई (mm)';

  @override
  String get stkThick => 'मोटी';

  @override
  String get stkThickness => 'मोटाई';

  @override
  String get stkThin => 'पतली';

  @override
  String get stkThrowAway => 'बदलाव छोड़ें';

  @override
  String get stkTopFirst => 'ऊपर वाला पहले';

  @override
  String get stkUndo => 'वापस';

  @override
  String get stkUndoAll => 'सब वापस';

  @override
  String get stkUpDown => 'खड़ी';

  @override
  String get stkWide => 'चौड़ाई (mm)';

  @override
  String stkQrSize(String mm) {
    return 'आकार · $mm mm';
  }

  @override
  String stkShowOnSticker(String part) {
    return '$part स्टिकर पर दिखाएँ';
  }

  @override
  String get lpLanguage => 'प्रिंटर की भाषा';

  @override
  String get lpLangEscpos => 'ज़्यादातर प्रिंटर';

  @override
  String get lpLangTspl => 'TSPL लेबल प्रिंटर';

  @override
  String get lpLanguageHint =>
      'अगर स्टिकर पर अक्षरों और नंबरों की लाइनें छपें, तो दूसरा चुनें।';

  @override
  String lpGap(String mm) {
    return 'स्टिकरों के बीच जगह: $mm mm';
  }

  @override
  String get lpGapAuto => 'स्टिकरों के बीच की जगह: प्रिंटर खुद ढूँढता है';

  @override
  String get payHoursTitle => 'वेतन और काम के घंटे';

  @override
  String get payHoursOptional =>
      'वेतन ख़ाली छोड़ें तो बाद में उनके हाज़िरी पेज से भर सकते हैं।';

  @override
  String get payType => 'वेतन का प्रकार';

  @override
  String get payAmountMonthly => 'महीने का वेतन';

  @override
  String get payAmountDaily => 'एक दिन का वेतन';

  @override
  String get payAmountHourly => 'एक घंटे का वेतन';

  @override
  String get payWorkHoursTitle => 'काम के घंटे';

  @override
  String get payTimesHelp =>
      'पंच-इन के समय के बाद आने पर देरी गिनी जाती है। पंच-आउट के समय के बाद का काम ओवरटाइम है।';

  @override
  String get payPunchIn => 'पंच-इन का समय';

  @override
  String get payPunchOut => 'पंच-आउट का समय';

  @override
  String payShopTime(String time) {
    return '$time, दुकान का समय';
  }

  @override
  String get payUseShopTime => 'दुकान का समय रखें';

  @override
  String get payHalfDay => 'आधा दिन';

  @override
  String get payHalfDayHelp => 'इससे कम काम वाला दिन आधा दिन गिना जाता है।';

  @override
  String get payHalfDayShop => 'दुकान का नियम (बंद)';

  @override
  String payHalfDayShopIs(String rule) {
    return 'दुकान का नियम: $rule';
  }

  @override
  String get payNeedAmount =>
      'ये घंटे रखने के लिए वेतन भरें, या इन्हें हटा दें।';

  @override
  String get payEndsBeforeStart =>
      'पंच-आउट का समय पंच-इन के समय के बाद होना चाहिए।';

  @override
  String get payHalfDayTooLong => 'आधा दिन पूरे काम के दिन से छोटा होना चाहिए।';

  @override
  String payHoursFromTo(String from, String to) {
    return '$from से $to तक';
  }

  @override
  String payInviteKept(String pay) {
    return 'पहले दिन से वेतन: $pay';
  }

  @override
  String get attHoursOrder => 'बंद होने का समय खुलने के समय के बाद होना चाहिए।';

  @override
  String get salLineNeeded => 'यह किसलिए है और रकम, दोनों लिखें।';

  @override
  String get paySaved => 'वेतन और काम के घंटे सेव हो गए';

  @override
  String photoChooseMany(int count) {
    return 'गैलरी से फ़ोटो चुनें ($count तक)';
  }

  @override
  String photoBatch(int number, int count) {
    return '$count में से $number';
  }

  @override
  String photosSaved(int count) {
    return '$count फ़ोटो सेव हो गईं';
  }

  @override
  String photosSavedSome(int saved, int count, String reason) {
    return '$count में से $saved फ़ोटो सेव हुईं। $reason';
  }

  @override
  String get compatibleModels => 'किन मॉडलों में लगता है';

  @override
  String get compatibleModelsHelp =>
      'हर मॉडल के बाद स्पेस दबाएँ: T12, T67. सर्च में इन्हीं से सामान मिलेगा।';

  @override
  String get rateAskHow => 'ग्राहक रेटिंग कैसे देगा?';

  @override
  String get rateHereTitle => 'ग्राहक इसी फ़ोन पर रेटिंग दे';

  @override
  String get rateHereHelp =>
      'अपना फ़ोन ग्राहक को दें। कुछ सेट करने की ज़रूरत नहीं।';

  @override
  String get rateLinkTitle => 'WhatsApp पर लिंक भेजें';

  @override
  String get rateLinkHelp => 'ग्राहक बाद में अपने फ़ोन से रेटिंग देगा।';

  @override
  String get ratePageNotUp =>
      'रेटिंग लिंक अभी सेट नहीं है, इसलिए कुछ नहीं भेजा गया। इसके बजाय ग्राहक को इसी फ़ोन पर रेटिंग देने दें।';

  @override
  String get ratePageOffline =>
      'इंटरनेट नहीं है, इसलिए लिंक नहीं भेजा गया। फिर कोशिश करें, या ग्राहक को इसी फ़ोन पर रेटिंग देने दें।';

  @override
  String get ratingsByTechnician => 'टेक्नीशियन के अनुसार';

  @override
  String get ratingsNoTechnician => 'टेक्नीशियन का नाम नहीं';

  @override
  String ratingsShowingFor(String name) {
    return '$name की रेटिंग';
  }

  @override
  String get ratingsTapToFilter =>
      'सिर्फ़ किसी एक की रेटिंग देखने के लिए उसके नाम पर टैप करें।';

  @override
  String get importFileIsExcel =>
      'यह Excel फ़ाइल है। Excel या Google Sheets में इसे CSV के रूप में सेव करें, फिर वह फ़ाइल चुनें।';

  @override
  String get importNoneInFile => 'उस फ़ाइल में कोई मोबाइल नंबर नहीं मिला।';

  @override
  String get importNoneOnPhone =>
      'इस फ़ोन के कॉन्टैक्ट में कोई मोबाइल नंबर नहीं मिला।';

  @override
  String get exportHow => 'सेव करें या भेजें?';

  @override
  String get exportSaveToPhone => 'इस फ़ोन में सेव करें';

  @override
  String get exportSaveToPhoneHelp => 'कोई फ़ोल्डर चुनें, जैसे Downloads।';

  @override
  String get exportSendHelp => 'WhatsApp, Gmail, Drive और भी।';

  @override
  String exportSaved(String name) {
    return 'सेव हो गया: $name';
  }

  @override
  String get notifPushOn =>
      'टीम की खबरें (नई रिपेयर, आपको दिए गए काम) ऐप बंद होने पर भी आती हैं।';

  @override
  String get notifPushWaiting =>
      'यह फ़ोन टीम की खबरों के लिए तैयार है, पर दुकान के सर्वर से अभी तक कोई खबर नहीं भेजी गई। तब तक खबरें सिर्फ़ ऐप खुला होने पर दिखेंगी।';

  @override
  String get notifPushOff =>
      'यह फ़ोन अभी टीम की खबरों के लिए जुड़ा नहीं है, इसलिए खबरें सिर्फ़ ऐप खुला होने पर दिखती हैं। नोटिफ़िकेशन की अनुमति दें, फिर ऐप बंद करके दोबारा खोलें।';

  @override
  String get forgotNeedsEmail =>
      'ऊपर अपना ईमेल लिखें, फिर \"पासवर्ड भूल गए\" पर टैप करें।';

  @override
  String get cashSourcePhoneSold => 'बिना बिल बेचा फोन';

  @override
  String get soldHowPaid => 'पैसे कैसे मिले?';

  @override
  String get setupTitle => 'अपनी दुकान तैयार करें';

  @override
  String setupProgress(int done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get setupHide => 'छिपाएं';

  @override
  String setupSeeAll(int count) {
    return 'सभी $count देखें';
  }

  @override
  String get setupShowLess => 'कम दिखाएं';

  @override
  String get setupHiddenNote => 'छिपा दिया। सेटिंग्स से वापस ला सकते हैं।';

  @override
  String get setupSettingsSub => 'सेटअप सूची होम पर फिर दिखाएं';

  @override
  String get setupShopDetails => 'दुकान का फोन और पता जोड़ें';

  @override
  String get setupShopDetailsWhy => 'ये हर बिल पर छपते हैं';

  @override
  String get setupLogo => 'दुकान का लोगो जोड़ें';

  @override
  String get setupLogoWhy => 'यह बिल के ऊपर छपता है';

  @override
  String get setupRewards => 'वॉलेट पॉइंट चालू करें';

  @override
  String get setupRewardsWhy =>
      'ग्राहक हर बिल पर पॉइंट कमाते हैं और अगली बार खर्च करते हैं';

  @override
  String get setupDiscounts => 'अपनी छूट जांचें';

  @override
  String setupDiscountsWhy(String list) {
    return 'बिल में अभी $list है। अपने हिसाब से बदलें।';
  }

  @override
  String get setupWarranty => 'रिपेयर वारंटी के दिन सेट करें';

  @override
  String get setupWarrantyWhy =>
      'हर पूरी हुई रिपेयर पर दिखेगा कि वारंटी कब तक है';

  @override
  String get setupStaff => 'अपने स्टाफ को बुलाएं';

  @override
  String get setupStaffWhy => 'हर व्यक्ति का अपना लॉगिन, हाज़िरी और वेतन पर्ची';

  @override
  String get setupCustomers => 'अपने ग्राहक जोड़ें';

  @override
  String get setupCustomersWhy => 'फोन के कॉन्टैक्ट या किसी फाइल से';

  @override
  String get setupProducts => 'अपने प्रोडक्ट जोड़ें';

  @override
  String get setupProductsWhy => 'स्टॉक से बेचें और देखें क्या कम हो रहा है';

  @override
  String get deleteConfirmWithGoogle =>
      'हमेशा के लिए हटाएँ दबाएं, फिर पुष्टि के लिए अपना Google खाता चुनें।';

  @override
  String get wizIdDetails => 'बेचने वाले का पहचान पत्र';

  @override
  String get wizMoreMoney => 'और: मरम्मत खर्च, अन्य खर्च';

  @override
  String get photoIdFront => 'पहचान आगे';

  @override
  String get photoIdBack => 'पहचान पीछे';

  @override
  String get photoSeller => 'बेचने वाला';

  @override
  String get wizSign => 'हस्ताक्षर';

  @override
  String get wizPhotosHeading => 'फ़ोन की फ़ोटो';

  @override
  String get wizHow => 'कैसे';

  @override
  String get wizSaveBuyAnother => 'सेव, प्रिंट और एक और खरीदें';

  @override
  String get wizBuyAnother => 'एक और खरीदें';

  @override
  String get stkNoLogoTitle => 'दुकान का लोगो अभी नहीं है';

  @override
  String get stkNoLogoBody =>
      'सेटिंग्स › बिल और प्रिंट विवरण में अपना लोगो एक बार जोड़ें। यह बिलों पर छपता है और हर स्टिकर पर लग सकता है।';

  @override
  String get stkAddLogo => 'लोगो जोड़ें';

  @override
  String get stkNotNow => 'अभी नहीं';

  @override
  String get stkFromShopDetails =>
      'स्टिकर छपते समय दुकान के विवरण से भरा जाता है।';

  @override
  String get stkShowAs => 'ऐसे दिखाएँ';

  @override
  String get stkShopLogo => 'दुकान का लोगो';

  @override
  String get stkLogoFrom =>
      'सेटिंग्स › बिल और प्रिंट विवरण वाला लोगो, काले-सफ़ेद में छपता है।';

  @override
  String get stkHowDark => 'कितना गहरा';

  @override
  String get stkLighter => 'हल्का';

  @override
  String get stkDarker => 'गहरा';

  @override
  String get stkNormal => 'सामान्य';

  @override
  String get stkColours => 'रंग';

  @override
  String get stkWhiteOnBlack => 'काले पर सफ़ेद';

  @override
  String get stkBlackOnWhite => 'सफ़ेद पर काला';

  @override
  String get stkDragCorner => 'या स्टिकर पर एक कोना खींचें।';

  @override
  String get stkProductName => 'सामान का नाम';

  @override
  String get stkJobNumber => 'जॉब नंबर';

  @override
  String get stkCustomer => 'ग्राहक का नाम';

  @override
  String get stkCustomerPhone => 'ग्राहक का फ़ोन';

  @override
  String get stkPhoneModel => 'फ़ोन मॉडल';

  @override
  String get stkProblem => 'समस्या';

  @override
  String get stkDueDate => 'देने की तारीख़';

  @override
  String get stkKindsHint =>
      'हर स्टिकर का अपना डिज़ाइन है। बदलने के लिए एक पर टैप करें।';

  @override
  String get stkUseProduct => 'सामान का स्टिकर';

  @override
  String get stkUseProductSub => 'एक्सेसरी और सामान';

  @override
  String get stkUseSecondHand => 'सेकंड-हैंड फ़ोन का स्टिकर';

  @override
  String get stkUseSecondHandSub => 'जो फ़ोन आप ख़रीदते और बेचते हैं';

  @override
  String get stkUseRepair => 'रिपेयर स्टिकर';

  @override
  String get stkUseRepairSub => 'रिपेयर के लिए छोड़े फ़ोन पर लगता है';

  @override
  String stkSavedOn(String date) {
    return '$date को सेव किया';
  }

  @override
  String get stkReadyDesign => 'तैयार डिज़ाइन, अभी बदला नहीं';

  @override
  String get stkMoreDetails => 'और विवरण';

  @override
  String get stkFromRecord =>
      'स्टिकर प्रिंट होते समय फ़ोन या रिपेयर से भरा जाता है। दर्ज न हो तो कुछ नहीं छपता।';

  @override
  String get stkPrivateNote => 'स्टिकर देखने वाला कोई भी इसे पढ़ सकता है।';

  @override
  String get stkStorage => 'स्टोरेज';

  @override
  String get stkMemory => 'RAM + स्टोरेज';

  @override
  String get stkBattery => 'बैटरी हेल्थ';

  @override
  String get stkFaults => 'मिली कमियाँ';

  @override
  String get stkRepairsDone => 'हुई रिपेयर';

  @override
  String get stkWarranty => 'वारंटी कब तक';

  @override
  String get stkAccessories => 'एक्सेसरी';

  @override
  String get stkFeatures => 'खास बातें';

  @override
  String get stkSeller => 'विक्रेता का नाम';

  @override
  String get stkSellerPhone => 'विक्रेता का फ़ोन';

  @override
  String get stkSellerAltPhone => 'विक्रेता का फ़ोन 2';

  @override
  String get stkSellerAddress => 'विक्रेता का पता';

  @override
  String get stkSupplier => 'सप्लायर';

  @override
  String get stkBoughtOn => 'खरीद की तारीख़';

  @override
  String get stkCustomerAddress => 'ग्राहक का पता';

  @override
  String get stkLock => 'लॉक कोड';

  @override
  String get stkProblemNotes => 'समस्या के नोट';

  @override
  String get stkEstimate => 'अनुमान';

  @override
  String get stkBalance => 'बाकी रकम';

  @override
  String get stkTurnLine => 'यह लाइन घुमाएँ';

  @override
  String get stkAnotherLine => 'एक और लाइन जोड़ें';

  @override
  String get stkRows => 'लिखाई की पंक्तियाँ';

  @override
  String get stkRowsNote =>
      'लंबी लिखाई अगली पंक्ति में जाती है। एक ही पंक्ति हो तो जगह के हिसाब से छोटी हो जाती है।';

  @override
  String get printRepairSticker => 'स्टिकर प्रिंट करें';

  @override
  String get tourChOwedTitle => 'विक्रेताओं का बकाया';

  @override
  String get tourChOwedBlurb => 'आंशिक भुगतान पर खरीदे फ़ोन, और बाकी चुकाना';

  @override
  String get tourOwed1T => 'दुकान पर अभी बाकी';

  @override
  String get tourOwed1B =>
      'जब आप फ़ोन खरीदकर अभी सिर्फ़ कुछ पैसे देते हैं, तो बाकी विक्रेता का बकाया है। हर विक्रेता अपने फ़ोनों के साथ यहाँ दिखता है, और कुल रकम ऊपर।';

  @override
  String get tourOwed2T => 'विक्रेता को भुगतान';

  @override
  String tourOwed2B(String more, String pay) {
    return 'फ़ोन पर टैप करके खोलें, फिर $more › $pay। कुछ या पूरा चुकाएँ; जिस दिन चुकाएँ, उस दिन का खर्च गिना जाता है।';
  }

  @override
  String get tourChAttTitle => 'हाज़िरी';

  @override
  String get tourChAttBlurb => 'कौन आया है, आना-जाना दर्ज करना, और अनुरोध';

  @override
  String get tourAtt1T => 'आज कौन आया है';

  @override
  String get tourAtt1B =>
      'हर व्यक्ति कब आया या गया, और देर से आया या नहीं, यहाँ दिखता है। किसी पर टैप करें तो उसका महीना और वेतन।';

  @override
  String get tourAtt2T => 'आना-जाना दर्ज करना';

  @override
  String get tourAtt2B =>
      'स्टाफ़ होम पर पंच कार्ड से आना-जाना दर्ज करते हैं। फ़ोन पहले देखता है कि वे दुकान पर हैं।';

  @override
  String get tourAtt3T => 'दर्ज करना भूल गए?';

  @override
  String tourAtt3B(String waiting) {
    return 'स्टाफ़ छूटी हुई एंट्री माँग सकते हैं। आप मंज़ूर या मना करें, तब तक वह “$waiting” में रहती है।';
  }

  @override
  String get tourChPrinterTitle => 'लेबल प्रिंटर';

  @override
  String get tourChPrinterBlurb => 'इस फ़ोन का ब्लूटूथ प्रिंटर चुनें';

  @override
  String get tourPrinter1T => 'हर फ़ोन का अपना प्रिंटर';

  @override
  String get tourPrinter1B =>
      'इस फ़ोन का ब्लूटूथ प्रिंटर यहाँ चुनें। दुकान के बाकी फ़ोन अपना चुनते हैं; स्टिकर का डिज़ाइन सबके लिए एक ही है।';

  @override
  String get settingsSearchHint => 'सेटिंग में खोजें';

  @override
  String settingsSearchNone(String query) {
    return '“$query” वाली कोई सेटिंग नहीं';
  }

  @override
  String get settingsSearchFound => 'मिली सेटिंग';

  @override
  String get supplierPurchasesTitle => 'खरीदारी';

  @override
  String get lockBackupCode => 'बैकअप PIN या पासवर्ड';

  @override
  String get fillExactAmount => 'पूरी रकम भरें';

  @override
  String staysOwed(String amount) {
    return 'ग्राहक को $amount और देने हैं';
  }

  @override
  String get nothingPaidTitle => 'अभी कुछ नहीं चुकाया';

  @override
  String nothingPaidBody(String amount) {
    return '$amount ग्राहक के बकाया में सेव करें?';
  }

  @override
  String get nothingPaidYes => 'बकाया में सेव करें';

  @override
  String get nothingPaidNo => 'वापस जाएँ';

  @override
  String get addACost => 'ख़र्च जोड़ें';

  @override
  String get costWhatFor => 'किस चीज़ का ख़र्च';

  @override
  String get costWhatExample => 'जैसे ऑटो किराया, सफ़ाई';

  @override
  String get costWhatNeeded => 'बताएँ कि ख़र्च किस चीज़ का था';

  @override
  String get phoneCostTitle => 'इस फ़ोन की लागत';

  @override
  String repairNamed(String name) {
    return 'मरम्मत: $name';
  }

  @override
  String seeMoreDetails(int count) {
    return 'और देखें ($count और)';
  }

  @override
  String get showLess => 'कम दिखाएँ';

  @override
  String get repWorksQ => 'फ़ोन काम करता है?';

  @override
  String get repWorks => 'चलता है';

  @override
  String get repWorksHint => 'चालू होता है और डिस्प्ले दिखता है';

  @override
  String get repNoDisplay => 'डिस्प्ले नहीं';

  @override
  String get repNoDisplayHint => 'चालू होता है, पर कुछ दिखता नहीं';

  @override
  String get repDead => 'बंद';

  @override
  String get repDeadHint => 'चालू नहीं होता';

  @override
  String get repAfterPick => 'एक चुनने के बाद ब्रांड और मॉडल खुलेंगे।';

  @override
  String get repNotSure => 'पता नहीं';

  @override
  String get repModelNotSure => 'मॉडल पता नहीं';

  @override
  String get repSee => 'देखें';

  @override
  String get repEarlierTitle => 'पिछली मरम्मत';

  @override
  String get repDeadReceived => 'लेते समय बंद था';

  @override
  String get repNoDisplayReceived => 'लेते समय डिस्प्ले नहीं था';

  @override
  String get repNotTestedNote =>
      'जॉब कार्ड पर लिखा होगा कि बाकी पार्ट जाँचे नहीं गए';

  @override
  String get repWhatWrong => 'क्या खराबी है?';

  @override
  String get repHowLocked => 'लॉक कैसा है?';

  @override
  String get buyLockCodeHelp =>
      'बेचने वाला जो PIN या पासवर्ड देता है। फ़ोन खोलकर जाँचने के लिए यह चाहिए।';

  @override
  String get repCodeIfTold => 'कोड, अगर ग्राहक बताए';

  @override
  String get repPhotosNeeded =>
      'फ़ोन जाँचा नहीं जा सकता, इसलिए आगे और पीछे की फ़ोटो काम आती है। एक फ़ोटो ज़रूरी है।';

  @override
  String get repPhotoFront => 'आगे';

  @override
  String get repPhotoBack => 'पीछे';

  @override
  String get repToldQ => 'ग्राहक को क्या बताया?';

  @override
  String get repAdvanceHow => 'एडवांस कैसे दिया';

  @override
  String get repLeftToPay => 'बाकी देना है';

  @override
  String get repForShop => 'दुकान के लिए';

  @override
  String get repCostsProfit => 'खर्च और मुनाफ़ा';

  @override
  String get repCosts => 'खर्च';

  @override
  String get repCameInDead => 'बंद आया था';

  @override
  String get repCameInNoDisplay => 'बिना डिस्प्ले आया था';

  @override
  String get repAdd => 'जोड़ें';

  @override
  String get repFillTitle => 'जानकारी भरें';

  @override
  String get repBeforeReady => 'तैयार मार्क करने से पहले';

  @override
  String get repTypeIn => 'टाइप करें';

  @override
  String get repReadyAnyway => 'फिर भी तैयार मार्क करें';

  @override
  String get repFoundAfter => 'चालू होने के बाद मिला';

  @override
  String get repFoundAfterNote =>
      'और खराबी? यहाँ जोड़ें और कीमत बढ़ने से पहले ग्राहक से पूछें।';

  @override
  String get repAddFault => 'खराबी जोड़ें';

  @override
  String get repNewPrice => 'नई कीमत, अगर बदले';

  @override
  String get repPriceWaits =>
      'नई कीमत पर ग्राहक की हाँ चाहिए: काम \"ग्राहक की मंज़ूरी\" में चला जाएगा।';

  @override
  String get repPickFault => 'और क्या खराब है, चुनें';

  @override
  String get repFaultAdded => 'काम में जोड़ा गया';

  @override
  String get repAskCustomer => 'ग्राहक से पूछें';

  @override
  String get repCameInAs => 'आते समय';

  @override
  String repLastRepair(String what) {
    return 'पिछली मरम्मत: $what';
  }

  @override
  String repEarlierOnName(int count) {
    return 'इस नाम पर पिछली मरम्मत: $count';
  }

  @override
  String get repRepairAgain => 'इसी फ़ोन की फिर से मरम्मत करें';

  @override
  String repEarlierParts(String parts) {
    return 'लगे पार्ट: $parts';
  }

  @override
  String repEarlierCharged(String amount) {
    return 'लिया गया ₹$amount';
  }

  @override
  String repEarlierNotes(String notes) {
    return 'नोट: $notes';
  }

  @override
  String repAgainBanner(String number) {
    return '$number वाला वही फ़ोन। पुरानी दिक्कतें चुनी हुई हैं: जो ठीक है उसे हटाएँ, नई जोड़ें और कीमत तय करें।';
  }

  @override
  String repOldPhotos(String number) {
    return 'ये फ़ोटो $number की हैं। नई लें, या छोड़ें तो यही रहेंगी।';
  }

  @override
  String get repReplaceOldPhotos => 'पुरानी फ़ोटो बदलें';

  @override
  String get repKeepOldPhotos => 'छोड़ें, यही रखें';

  @override
  String get calcTitle => 'कैलकुलेटर';

  @override
  String calcAddUp(String what) {
    return 'जोड़ें: $what';
  }

  @override
  String costRemoved(String what) {
    return '$what हटाया गया';
  }

  @override
  String get calcOpen => 'कैलकुलेटर से जोड़ें';

  @override
  String get calcBack => 'आखिरी अंक हटाएँ';

  @override
  String get calcClear => 'साफ़ करें';

  @override
  String calcTotal(String amount) {
    return 'कुल ₹$amount';
  }

  @override
  String calcUse(String amount) {
    return '₹$amount लगाएँ';
  }

  @override
  String get handOverDiscount => 'छूट दें';

  @override
  String get handOverDiscountTitle => 'मरम्मत के चार्ज पर छूट';

  @override
  String handOverDiscountLine(String amount, String reason) {
    return 'छूट − $amount · $reason';
  }

  @override
  String get handOverDiscountRemove => 'छूट हटाएँ';

  @override
  String get handOverDiscountTooMuch =>
      'छूट चार्ज से ज़्यादा है। इसे हटाएँ या चार्ज बदलें।';

  @override
  String get repairDiscount => 'छूट';

  @override
  String get chargeBeforeDiscount => 'छूट से पहले चार्ज';

  @override
  String handOverWalletTooMuch(String amount) {
    return 'यह बाकी रकम ($amount) से ज़्यादा है';
  }

  @override
  String get paidFromWallet => 'वॉलेट से दिया';

  @override
  String repStillMissing(String list) {
    return 'अभी बाकी: $list';
  }

  @override
  String repCostsOnly(String amount) {
    return 'खर्च $amount';
  }

  @override
  String repCostsAndProfit(String costs, String profit) {
    return 'खर्च $costs · मुनाफ़ा $profit';
  }

  @override
  String get tourRepairWorksT => 'फ़ोन काम करता है?';

  @override
  String get tourRepairWorksB =>
      'चलता है, डिस्प्ले नहीं, या बंद। बंद फ़ोन के लिए कम पूछा जाता है, और जॉब कार्ड बताता है कि क्या जाँचा नहीं जा सका। चलता है चुनने पर एक कोड भी मिलता है: उसे लैपटॉप पर टाइप करें और फ़ोन की जानकारी अपने आप भर जाएगी।';

  @override
  String get repDraftsOnly => 'सिर्फ़ इस फ़ोन पर';

  @override
  String get repDraftFinish => 'पूरा करें';

  @override
  String get repDraftNoPhone => 'फ़ोन अभी नहीं भरा';

  @override
  String get repDraftReady => 'सब भरा है। खोलकर सेव करें।';

  @override
  String get repDraftKept => 'ड्राफ़्ट में रखा। रिपेयर पेज पर मिलेगा।';

  @override
  String get repNoDrafts => 'कोई ड्राफ़्ट नहीं';

  @override
  String get tourRepairDraftT => 'बाद में पूरा करें';

  @override
  String get tourRepairDraftB =>
      'व्यस्त हैं? यहाँ बंद करें और छोड़ें दबाएँ। यह ड्राफ़्ट में रहेगा। जितने चाहें ड्राफ़्ट, रिपेयर पेज पर एक लाइन में रहते हैं।';

  @override
  String repDraftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ड्राफ़्ट',
      one: '1 ड्राफ़्ट',
    );
    return '$_temp0';
  }

  @override
  String get lapTitle => 'लैपटॉप से जाँचें';

  @override
  String lapCodeEnds(String time) {
    return 'कोड $time में खत्म होगा';
  }

  @override
  String get lapStep1 => '1. यह कोड लैपटॉप पर टाइप करें';

  @override
  String get lapStep2 => '2. फ़ोन का लॉक खोलें';

  @override
  String get lapStep3 => '3. उसे केबल से जोड़ें';

  @override
  String get lapSkip => 'छोड़ें';

  @override
  String get lapCarryOn => 'फ़ॉर्म आगे भरें';

  @override
  String get lapClose => 'बंद करें';

  @override
  String get lapAsking => 'कोड ला रहे हैं…';

  @override
  String get lapChecking => 'लैपटॉप जाँच रहा है…';

  @override
  String get lapCheckingNote => 'आगे भरें, या ड्राफ़्ट रखकर दूसरा काम करें';

  @override
  String get lapCarryOnNote => 'फ़ॉर्म आगे भरते रहें';

  @override
  String lapCode(String code) {
    return 'कोड $code';
  }

  @override
  String lapTypeIt(String time) {
    return 'इसे लैपटॉप पर टाइप करें · $time';
  }

  @override
  String get lapOpen => 'खोलें';

  @override
  String get lapRead => 'फ़ोन पढ़ लिया';

  @override
  String lapFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खाने भर गए',
      one: '1 खाना भर गया',
    );
    return '$_temp0';
  }

  @override
  String get lapNotRead => 'फ़ोन पढ़ा नहीं गया';

  @override
  String get lapFillBelow => 'नीचे के खाने भरें';

  @override
  String get lapFillFirst => 'पहले चरण पर ब्रांड और मॉडल लिखें';

  @override
  String get lapExpired => 'कोड का समय खत्म';

  @override
  String get lapExpiredNote => 'आपका फ़ॉर्म सुरक्षित है';

  @override
  String get lapNewCode => 'नया कोड';

  @override
  String get lapNoInternet =>
      'जवाब नहीं मिला। इंटरनेट देखें और फिर कोशिश करें।';

  @override
  String get lapNoCode =>
      'लैपटॉप की जाँच नहीं हो पाई। फिर कोशिश करें या छोड़ें।';

  @override
  String get lapMeasured => 'मापा गया';

  @override
  String lapSays(String value) {
    return 'लैपटॉप ने पढ़ा: $value';
  }

  @override
  String get lapUse => 'यही रखें';

  @override
  String get lapStillT => 'लैपटॉप अभी जाँच रहा है';

  @override
  String get lapStillB =>
      'ब्रांड और मॉडल अभी नहीं आए, इसलिए काम सेव नहीं हो सकता। आपका लिखा सब सुरक्षित है।';

  @override
  String get lapTypeMyself => 'ब्रांड और मॉडल खुद लिखें';

  @override
  String get lapWait => 'यहीं रुकें';

  @override
  String get lapPhoneWorks => 'फ़ोन चलता है';

  @override
  String get lapDraftChecking => 'लैपटॉप जाँच रहा है';

  @override
  String get lapNotYet => 'फ़ोन अभी पढ़ा नहीं गया';

  @override
  String lapIsRead(String name) {
    return '$name का फ़ोन पढ़ लिया';
  }

  @override
  String get lapIsReadNoName => 'फ़ोन पढ़ लिया';

  @override
  String get buyCameIn => 'खरीदते समय';

  @override
  String get buyWorksNote =>
      'काम करता है: आप बाकी भरें, तब तक लैपटॉप फ़ोन और उसके लॉक पढ़ता है।';

  @override
  String get buyReadsNote =>
      'ब्रांड, मॉडल, RAM, स्टोरेज, IMEI और सीरियल अपने आप भर जाएँगे।';

  @override
  String get buyFillPhone => 'फ़ोन वाले चरण में भरें';

  @override
  String get buyStillB =>
      'फ़ोन की जानकारी अभी नहीं आई, इसलिए खरीद सेव नहीं हो सकती। आपका लिखा सब रखा है।';

  @override
  String get buyNoLocks => 'कोई लॉक नहीं';

  @override
  String get buyLocksUnread => 'लॉक नहीं पढ़े गए';

  @override
  String get buyLocksUnreadB => 'पैसे देने से पहले फ़ोन की सेटिंग्स में देखें';

  @override
  String get buyLockedT => 'लॉक है। अभी पैसे न दें';

  @override
  String get buyLockedWord => 'लॉक है';

  @override
  String get lockGoogle => 'Google खाता';

  @override
  String get lockFindMy => 'Find My iPhone';

  @override
  String get lockCompany => 'कंपनी या EMI ऐप';

  @override
  String get lockOther => 'दूसरा लॉक';

  @override
  String get lockSignedIn => 'साइन इन है';

  @override
  String get lockOn => 'चालू है';

  @override
  String get lockAfterReset => 'रीसेट के बाद फ़ोन इसे माँगता है';

  @override
  String get lockFromFar => 'यह दूर से फ़ोन लॉक कर सकता है';

  @override
  String get lockTipAccounts =>
      'बेचने वाले से Settings, Accounts खोलकर उन्हें हटाने को कहें। फिर दोबारा जाँचें।';

  @override
  String get lockTipFindMy =>
      'बेचने वाले से Settings खोलकर, अपने नाम पर टैप करके, Find My बंद करने को कहें। फिर दोबारा जाँचें।';

  @override
  String get lockTipCompany =>
      'पहले कंपनी या फ़ाइनेंस दुकान को यह फ़ोन छोड़ना होगा। बेचने वाले से यह करवाएँ, फिर दोबारा जाँचें।';

  @override
  String get lockTipOther =>
      'बेचने वाले से इसे हटाने को कहें। फिर दोबारा जाँचें।';

  @override
  String get buySeeHow => 'कैसे, देखें';

  @override
  String get buyCheckAgain => 'दोबारा जाँचें';

  @override
  String get buyDontBuy => 'यह फ़ोन न खरीदें';

  @override
  String get buyCarryOnAnyway => 'फिर भी आगे बढ़ें';

  @override
  String get buyDraftKept => 'ड्राफ़्ट में रखा गया। मोबाइल पेज पर मिलेगा।';

  @override
  String get tourBuyWorksT => 'क्या फ़ोन काम करता है?';

  @override
  String get tourBuyWorksB =>
      'काम करता है चुनने पर एक कोड आता है: उसे लैपटॉप पर लिखें, और आप आगे बढ़ें तब तक फ़ोन की जानकारी और लॉक पढ़ लिए जाते हैं। फ़ोन लॉक हो तो पैसे देने से पहले लाल चेतावनी दिखती है। डिस्प्ले नहीं या डेड में कम पूछा जाता है: IMEI नहीं चाहिए, और मॉडल पक्का नहीं चल सकता है।';

  @override
  String get draftThrowTitle => 'यह ड्राफ़्ट हटा दें?';

  @override
  String get draftThrowBody => 'यह इस फ़ोन से मिट जाएगा। वापस नहीं मिलेगा।';

  @override
  String get draftThrowNo => 'रखें';

  @override
  String get tourBuyDraftT => 'बाद में पूरा करें';

  @override
  String get tourBuyDraftB =>
      'व्यस्त हैं? यहाँ बंद करें और छोड़ें पर टैप करें। यह ड्राफ़्ट में रहेगा। ड्राफ़्ट मोबाइल पेज पर एक लाइन में रहते हैं, जितने चाहें।';

  @override
  String lockTwo(String first, String second) {
    return '$first और $second';
  }

  @override
  String buyLockedAccounts(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names साइन इन हैं। बेचने वाले से इन्हें हटाने को कहें।',
      one: '$names साइन इन है। बेचने वाले से इसे हटाने को कहें।',
    );
    return '$_temp0';
  }

  @override
  String buyLockedFound(String names) {
    return 'मिला: $names। पैसे देने से पहले कैसे, देखें।';
  }

  @override
  String get shdOpenBill => 'बिल खोलें';

  @override
  String get shdOpenSupplier => 'सप्लायर खोलें';

  @override
  String get shdBoughtInBy => 'खरीदने वाले (दुकान)';

  @override
  String shdLockedWhenBought(String names) {
    return 'खरीदते समय लॉक था: $names';
  }

  @override
  String get customerIdPhotosTitle => 'पहचान-पत्र की फ़ोटो';

  @override
  String get customerIdPhotosNote =>
      'उनके आधार या दूसरे पहचान-पत्रों की फ़ोटो। गैलरी से एक साथ कई चुनें, या कैमरा इस्तेमाल करें।';

  @override
  String customerOwesTotal(String amount) {
    return 'दुकान का $amount बाकी है';
  }

  @override
  String customerRowDue(String amount) {
    return '$amount बाकी';
  }

  @override
  String get supplierAddPhone => 'उनका नंबर जोड़ें';

  @override
  String get supplierChangePhone => 'उनका नंबर बदलें';

  @override
  String get supplierProductsTitle => 'इस सप्लायर के सामान';

  @override
  String taskDoneBy(String name) {
    return '$name ने किया';
  }

  @override
  String get areaExpenses => 'खर्चे';

  @override
  String get areaSupplierPurchases => 'सप्लायर से खरीद';

  @override
  String get idDetailsAddLine => 'कार्ड की जानकारी लिखें (हर लाइन में एक)';

  @override
  String technicianOutside(String name) {
    return 'बाहरी: $name';
  }

  @override
  String get outsideLabourAddPerson => 'बाहरी व्यक्ति जोड़ें';

  @override
  String outsideLabourPhoneOf(String name) {
    return '$name का नंबर';
  }

  @override
  String outsideLabourNotCosted(String count) {
    return 'जिन कामों की रकम अभी नहीं लिखी: $count';
  }

  @override
  String get outsideLabourNoAmount => 'रकम अभी नहीं';

  @override
  String get reportProfitToday => 'आज का मुनाफ़ा';

  @override
  String get reportProfitTitle => 'इस अवधि का मुनाफ़ा';

  @override
  String reportProfitRepairs(String count) {
    return 'लौटाई गई रिपेयर ($count)';
  }

  @override
  String reportProfitPhones(String count) {
    return 'बिके पुराने फ़ोन ($count)';
  }

  @override
  String get reportProfitProducts => 'बिके सामान';

  @override
  String get reportProfitExpenses => 'घटाए गए खर्च';

  @override
  String get reportProfitNote =>
      'जो लिया उसमें से उसकी लागत घटाकर, फिर खर्च घटाए गए। खरीदे फ़ोन और सप्लायर के बिल तब गिने जाते हैं जब वह फ़ोन या सामान बिकता है।';

  @override
  String get reportProfitEstimate =>
      'कुछ पुराने बिलों में लागत मूल्य नहीं था, इसलिए उनके लिए आज का लागत मूल्य लिया गया।';

  @override
  String get billsWalkIn => 'वॉक-इन ग्राहक';

  @override
  String get billsWalkInLeaveEmpty => 'वॉक-इन के लिए खाली छोड़ें';

  @override
  String get billsWalkInOwed =>
      'अभी कुछ बाकी है। पूरी रकम लें, या कोई ग्राहक चुनें।';

  @override
  String get billsWalkInPhone => 'फ़ोन या IMEI वाले बिल के लिए ग्राहक चाहिए।';

  @override
  String get billsWalkInWallet => 'वॉलेट से पैसे लेने के लिए ग्राहक चाहिए।';

  @override
  String get billsWalkInFinanced => 'फ़ाइनेंस वाले बिल के लिए ग्राहक चाहिए।';

  @override
  String get billsDoneTitle => 'बिल हो गया';

  @override
  String get billsDoneShare => 'बिल भेजें';

  @override
  String get billsDoneThanks => 'WhatsApp पर धन्यवाद भेजें';

  @override
  String get billsCollectOldestFirst =>
      'सबसे पुराने बिल और रिपेयर पहले चुकाए जाते हैं';

  @override
  String get billsCollectTooMuch =>
      'यह उनके बकाया से ज़्यादा है। बाकी पैसे उनके वॉलेट में डालें।';

  @override
  String get billsDueBills => 'बिल';

  @override
  String get billsNewEnquiry => 'नई पूछताछ';

  @override
  String get billsKeysLetters => 'अक्षर';

  @override
  String get billsKeysNumbers => 'अंक';

  @override
  String get navDialExpense => 'खर्च';

  @override
  String get navStartNew => 'नई बिक्री, मरम्मत, फ़ोन ख़रीद, पूछताछ या खर्च';

  @override
  String get navTourActionsBody =>
      'काउंटर के काम: नई बिक्री, नया रिपेयर, फ़ोन ख़रीदना, पूछताछ लिखना और खर्च लिखना। हर एक का नाम उसके पास दिखता है।';

  @override
  String get navNewEnquiry => 'नई पूछताछ';

  @override
  String get navNewProduct => 'नया सामान';

  @override
  String get navNewCustomer => 'नया ग्राहक';

  @override
  String get phonesIdFromCustomer =>
      'पहचान पत्र की फ़ोटो उनके ग्राहक रिकॉर्ड से';

  @override
  String get repairsAfterSaveWhatsApp => 'ग्राहक को WhatsApp करें';

  @override
  String get repairsAfterSaveOpen => 'काम खोलें';

  @override
  String get repairsTakeAdvance => 'अग्रिम लें';

  @override
  String get repairsAdvanceAmount => 'अभी ली गई रकम';

  @override
  String repairsAdvanceTaken(String amount) {
    return '$amount अग्रिम लिया गया';
  }

  @override
  String get repairsHandOverOffline =>
      'इंटरनेट नहीं है। पूरी रकम लेने के लिए इंटरनेट चाहिए। अभी कुछ हिस्सा लेकर बाकी उधार छोड़ सकते हैं; फ़ोन के फिर ऑनलाइन होने पर वह भेज दिया जाएगा।';

  @override
  String get repairsSearchOlder => 'पुराने काम में खोजें';

  @override
  String get repairsOlderJobs => 'पुराने काम';

  @override
  String get repairsNoOlderJobs => 'इसके लिए कोई पुराना काम नहीं मिला।';

  @override
  String get phonesCostCheckTitle => 'क्या यह सही है?';

  @override
  String phonesCostCheckBody(String cost, String price) {
    return '$cost इस फ़ोन के लिए दिए गए $price के बराबर या उससे ज़्यादा है। क्या ख़र्च सही लिखा है?';
  }

  @override
  String get phonesCostCheckYes => 'हाँ, सही है';

  @override
  String get phonesCostCheckNo => 'बदलें';

  @override
  String phonesAddToPrice(String amount) {
    return 'बेचने की क़ीमत में $amount जोड़ें';
  }

  @override
  String get faultsFindInList => 'खोजने के लिए लिखें';

  @override
  String get checkThePhone => 'फ़ोन जाँचें';

  @override
  String get allFine => 'सब ठीक है';

  @override
  String toCheckCount(int n) {
    return '$n जाँचना बाकी';
  }

  @override
  String notWorkingCount(int n) {
    return '$n काम नहीं कर रहे';
  }

  @override
  String get buyWhatPaid => 'आपने कितना दिया?';

  @override
  String get buyWhatSell => 'इसे कितने में बेचेंगे?';

  @override
  String get walkInSeller => 'कोई नहीं, सीधे आया विक्रेता';

  @override
  String photoNOfM(int n, int total) {
    return 'फ़ोटो $n / $total';
  }

  @override
  String get askingPriceLater => 'ख़ाली छोड़ें: यह क़ीमत का इंतज़ार करेगा';

  @override
  String get noPriceYet => 'अभी क़ीमत नहीं';

  @override
  String get needsPrice => 'क़ीमत चाहिए';

  @override
  String get showWord => 'दिखाएँ';

  @override
  String get showAllPhones => 'सब दिखाएँ';

  @override
  String get waitsForPrice => 'बिक्री क़ीमत का इंतज़ार';

  @override
  String phonesWaitForPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोन क़ीमत का इंतज़ार कर रहे हैं',
      one: '1 फ़ोन क़ीमत का इंतज़ार कर रहा है',
    );
    return '$_temp0';
  }

  @override
  String get setThePrice => 'कीमत तय करें';

  @override
  String get waitsForOwnersPrice => 'मालिक की कीमत का इंतज़ार';

  @override
  String get waitsForOwnersPriceHelp =>
      'इस फ़ोन की अभी बिक्री कीमत नहीं है। मालिक या एडमिन इसे तय करेंगे, फिर यह बिक सकता है।';

  @override
  String get stockRepairCheckedStaff =>
      'जाँच पूरी हुई। खर्च जोड़ने के लिए \"मरम्मत पूरी\" पर टैप करें।';

  @override
  String get repHelpEstimate =>
      'इस मरम्मत के लिए ग्राहक को बताई गई कीमत। बिल और मुनाफ़ा इसी से बनते हैं।';

  @override
  String get repHelpAdvance =>
      'ग्राहक ने आज जो पैसे दिए। फ़ोन वापस देते समय यह बिल से घट जाता है।';

  @override
  String get repHelpRawMaterial =>
      'इस मरम्मत के पुर्ज़ों पर दुकान का खर्च। उदाहरण: नई स्क्रीन ₹800।';

  @override
  String get repHelpOutsideLabour =>
      'इस काम के लिए दुकान के बाहर किसी को दिए जाने वाले पैसे। किसने किया, नीचे चुनें।';

  @override
  String get repHelpProfit =>
      'अनुमान में से पुर्ज़ों और बाहर के काम का खर्च घटाकर। हरा मुनाफ़ा है, लाल घाटा। केवल मुनाफ़ा देखने की अनुमति वाले ही इसे देखते हैं।';

  @override
  String get setCardCharge => 'कार्ड शुल्क';

  @override
  String setCardChargeRule(String debit, String credit) {
    return 'डेबिट $debit%, क्रेडिट $credit%';
  }

  @override
  String get setCardChargeOff => 'कोई कार्ड शुल्क नहीं';

  @override
  String get setCardChargeHint =>
      'ग्राहक कार्ड से भुगतान करे तो जुड़ता है। केवल कार्ड वाले हिस्से पर शुल्क लगता है: बिल, मरम्मत, एडवांस, डाउन पेमेंट या बाद में दिया गया बकाया।';

  @override
  String get setCardChargeExample =>
      '2.5% डेबिट कार्ड पर ₹10,000 का बिल ₹10,250 होगा। ₹250 बिल में अलग लाइन में दिखेगा।';

  @override
  String get cardDebit => 'डेबिट कार्ड';

  @override
  String get cardCredit => 'क्रेडिट कार्ड';

  @override
  String setCardChargeSample(String debit, String credit) {
    return 'कार्ड से ₹10,000: डेबिट $debit, क्रेडिट $credit';
  }

  @override
  String get setCardChargeRefund => 'रद्द या वापसी पर कार्ड शुल्क लौटाएँ';

  @override
  String get setCardChargeRefundOn => 'ग्राहक ने जो भी दिया, सब लौटेगा।';

  @override
  String get setCardChargeRefundOff => 'वापसी में कार्ड शुल्क शामिल नहीं होगा।';

  @override
  String get setCardChargeTooHigh => 'अधिकतम 20%।';

  @override
  String get whichCard => 'कौन सा कार्ड?';

  @override
  String cardChip(String card, String pct) {
    return '$card · $pct%';
  }

  @override
  String cardChargeLine(String card, String pct) {
    return 'कार्ड शुल्क ($card $pct%)';
  }

  @override
  String get onCardMachine => 'कार्ड मशीन पर';

  @override
  String advanceBackWithCharge(String amount) {
    return '$amount वापस जाएगा, कार्ड शुल्क सहित';
  }

  @override
  String get attLatePerMinute => 'मिनट के हिसाब से कटौती';

  @override
  String get attLateMinuteHelp =>
      'देर से आने और जल्दी जाने का हर मिनट उस दिन के वेतन से कटता है। 10 से 6, ₹200 रोज़ पर, 10 मिनट देर से लगभग ₹4 कटते हैं। छूट के समय के अंदर कुछ नहीं कटता। घंटे वाले वेतन से नहीं कटता: उसमें सिर्फ़ काम के घंटों का पैसा मिलता है।';

  @override
  String get attMinuteAmountBox => 'प्रति मिनट अपनी रकम (खाली: वेतन से)';

  @override
  String attLeftEarlyBy(int min) {
    return '$min मिनट पहले गए';
  }

  @override
  String get attEarlyMarks => 'जल्दी गए';

  @override
  String salMinuteCutLine(int min) {
    return 'देरी और जल्दी जाना ($min मिनट)';
  }

  @override
  String salMinuteRate(String amount) {
    return '$amount प्रति मिनट';
  }

  @override
  String salCutLate(int min) {
    return '$min मिनट देर';
  }

  @override
  String salCutEarly(int min) {
    return '$min मिनट पहले';
  }

  @override
  String get summaryTitle => 'आपकी दुकान एक नज़र में';

  @override
  String get summaryTapHint => 'कोई भी रकम छूकर देखें कि वह कहाँ से आई।';

  @override
  String get summaryHelp =>
      'ये ऊपर चुनी तारीखों की मुख्य रकमें हैं। आया पैसा और गया पैसा उसी दिन गिने जाते हैं जिस दिन पैसा दिया गया। मुनाफ़ा वह है जो आपने बेचे या ठीक किए सामान पर उसकी लागत और आपके खर्च घटाकर कमाया। इसलिए मुनाफ़ा, आया पैसा घटा गया पैसा नहीं है। उदाहरण: आज ₹15,000 में खरीदा फ़ोन अगले हफ़्ते ₹18,000 में बिके, तो आज ₹15,000 गया पैसा, और अगले हफ़्ते ₹3,000 मुनाफ़ा।';

  @override
  String get helpTooltip => 'इसका मतलब क्या है?';

  @override
  String get summaryHowWorked => 'यह कैसे निकाला जाता है';

  @override
  String get summaryMoneyIn => 'ग्राहकों से मिला पैसा';

  @override
  String get summaryMoneyInNote =>
      'बिल, रिपेयर और बिके फ़ोन, जिस दिन पैसा मिला';

  @override
  String get summaryMoneyOut => 'आपने जो पैसा दिया';

  @override
  String get summaryMoneyOutNote => 'खरीदे फ़ोन, सप्लायर, खर्च और वापसी';

  @override
  String get summaryProfit => 'आपका मुनाफ़ा';

  @override
  String get summaryProfitNote => 'बिक्री और रिपेयर, उनकी लागत और खर्च घटाकर';

  @override
  String get summaryLeft => 'बचा पैसा';

  @override
  String get summaryLeftNote => 'आया पैसा घटा गया पैसा';

  @override
  String get summaryCustomersOweNote =>
      'बिल और रिपेयर जिनका पैसा अभी बाकी है, किसी भी तारीख के';

  @override
  String get summarySellersNote => 'खरीदे फ़ोन जिनका पूरा पैसा अभी नहीं दिया';

  @override
  String get summarySuppliersNote =>
      'खरीदा सामान जिसका पूरा पैसा अभी नहीं दिया';

  @override
  String get summaryByHowPaid => 'किस तरह दिया गया';

  @override
  String get summaryByWhat => 'किस लिए';

  @override
  String get summaryInMinusOut => 'आया पैसा घटा गया पैसा';

  @override
  String get summaryMoneyInHow =>
      'इन तारीखों में ग्राहकों का हर भुगतान, उसी दिन गिना जाता है जिस दिन दिया गया: काउंटर पर, बाद में दिया बकाया, रिपेयर का एडवांस या लेते समय, बिना बिल बिका फ़ोन, और फ़ाइनेंस कंपनी का हिस्सा। उदाहरण: ₹10,000 के बिल पर आज ₹6,000 और अगले हफ़्ते ₹4,000 मिले, तो आज ₹6,000 और अगले हफ़्ते ₹4,000 गिने जाएँगे।';

  @override
  String get summaryMoneyOutHow =>
      'इन तारीखों में दुकान का हर भुगतान: खरीदे फ़ोन बेचने वालों को, सप्लायर को, बाहर के कारीगरों को, किराया, तनख़्वाह और चाय जैसे खर्च, वापसी और लौटाए छुट्टे। उदाहरण: किराया ₹8,000 और चाय ₹200 हुए तो ₹8,200 गया पैसा।';

  @override
  String get summaryProfitHow =>
      'लौटाए हर रिपेयर पर: लिया गया दाम घटा पार्ट्स, कच्चा माल और बाहर का काम। बिके हर फ़ोन पर: बेचने का दाम घटा उसकी पूरी लागत (खरीद दाम, रिपेयर, दूसरे खर्च)। बिके हर सामान पर: दाम घटा लागत। फिर खर्च घटाए जाते हैं। उदाहरण: ₹15,000 में खरीदा, ₹500 का रिपेयर, ₹18,000 में बिका फ़ोन ₹2,500 मुनाफ़ा देता है।';

  @override
  String get summaryProfitWhy =>
      'इस महीने खरीदा और अगले महीने बिका फ़ोन इस महीने गया पैसा है, पर उसका मुनाफ़ा बिकने वाले महीने में ही गिना जाता है।';

  @override
  String get summaryEachPhone => 'बिका हर फ़ोन';

  @override
  String summaryPhoneLine(String sold, String cost) {
    return '$sold में बिका, लागत $cost';
  }

  @override
  String get summaryNoPhones => 'इन तारीखों में कोई पुराना फ़ोन नहीं बिका।';

  @override
  String get summaryCustomersOweHow =>
      'बिल और रिपेयर जिनका पूरा पैसा ग्राहक ने अभी नहीं दिया। यह आज तक का पूरा बकाया है, किसी भी तारीख का, सिर्फ़ चुनी तारीखों का नहीं। उदाहरण: ₹5,000 के रिपेयर पर ग्राहक ने ₹3,000 दिए, तो ₹2,000 यहाँ दिखेगा।';

  @override
  String get summarySellersHow =>
      'खरीदे फ़ोन जिनके बेचने वाले को पूरा पैसा अभी नहीं दिया। यह आज तक का पूरा देना है, किसी भी तारीख का। उदाहरण: ₹25,000 का फ़ोन खरीदा और ₹15,000 दिए, तो ₹10,000 यहाँ दिखेगा।';

  @override
  String get summarySuppliersHow =>
      'सप्लायर से खरीदा सामान जिसका पूरा पैसा अभी नहीं दिया। यह आज तक का पूरा देना है, किसी भी तारीख का।';

  @override
  String get summaryOpenList => 'सूची खोलें';

  @override
  String get helpProfitCard =>
      'इन तारीखों का मुनाफ़ा, हिस्सा-हिस्सा। हर हिस्सा: जो लिया घटा उसकी लागत। आख़िर में खर्च घटाए जाते हैं। उदाहरण: रिपेयर ₹4,000 + फ़ोन ₹2,500 + सामान ₹1,000 − खर्च ₹1,500 = ₹6,000।';

  @override
  String get helpDayByDay =>
      'हर दिन (लंबी तारीखों में हर हफ़्ते) बिलों से कितना आया। किसी खंभे को छूकर वह दिन देखें। सबसे ऊँचा खंभा आपका सबसे अच्छा दिन है।';

  @override
  String get helpCashBook =>
      'आया और गया हर पैसा, किस तरह और किस दिन। बचा = आया पैसा घटा गया पैसा। Cash वाली पंक्ति आपका गल्ला है। उदाहरण: ₹20,000 आए और ₹8,200 गए तो ₹11,800 बचे।';

  @override
  String get helpHowPaid =>
      'ग्राहकों ने बिल और रिपेयर का पैसा कैसे दिया: नकद, UPI, कार्ड या फ़ाइनेंस। इस्तेमाल हुआ वॉलेट और बाकी पैसा नीचे दिखता है।';

  @override
  String get helpActivity =>
      'इन तारीखों में कितने बिल, रिपेयर, फ़ोन और नए ग्राहक हुए। ये गिनती है, पैसा नहीं।';

  @override
  String get helpWhatSold =>
      'इन तारीखों में बिलों पर सबसे ज़्यादा पैसा लाने वाला सामान, और हर एक कितना बिका।';

  @override
  String get helpMoneyOut =>
      'पैसा कहाँ गया: खरीदे फ़ोन, सप्लायर, बाहर का काम, हर तरह का खर्च और वापसी। गल्ले में बची नकदी = आई नकदी घटा गई नकदी, दुकान बंद करते समय यही मिलाएँ।';

  @override
  String get helpNotSettled =>
      'अभी बाकी पैसा, किसी भी तारीख का: ग्राहकों से लेना, बेचने वालों और सप्लायर को देना, आपके पास रखे एडवांस और वॉलेट क्रेडिट। जिन खर्चों के भुगतान का रिकॉर्ड नहीं है, वे जाँचने के लिए दिखाए गए हैं।';

  @override
  String get rateWhatYouLiked => 'क्या अच्छा लगा? जो सही हो उस पर टैप करें।';

  @override
  String get rateWhatWentWrong => 'क्या गलत हुआ? जो सही हो उस पर टैप करें।';

  @override
  String get rateReasonLate => 'समय पर तैयार नहीं हुआ';

  @override
  String get rateReasonNotFixed => 'समस्या ठीक नहीं हुई';

  @override
  String get rateReasonRude => 'स्टाफ़ का बर्ताव अच्छा नहीं था';

  @override
  String get rateReasonTooCostly => 'दाम बहुत ज़्यादा';

  @override
  String get rateReasonFast => 'जल्दी सेवा';

  @override
  String get rateReasonFriendly => 'अच्छा स्टाफ़';

  @override
  String get rateReasonGoodWork => 'अच्छी मरम्मत';

  @override
  String get rateReasonFairPrice => 'सही दाम';

  @override
  String rewardPayTitle(String name) {
    return '$name का रेटिंग इनाम';
  }

  @override
  String rewardSums(String earned, String paid, String due) {
    return 'रेटिंग से $earned कमाए। $paid दिए जा चुके हैं, इसलिए $due अभी देने हैं।';
  }

  @override
  String rewardSumsAllPaid(String earned) {
    return 'रेटिंग से $earned कमाए। पूरा दे दिया गया है।';
  }

  @override
  String get rewardNothingDue => 'अभी कुछ बाकी नहीं है।';

  @override
  String get rewardPaidBefore => 'पहले दिया गया';

  @override
  String get rewardUndo => 'वापस लें';

  @override
  String rewardMoreThanDue(String amount) {
    return 'यह बाकी रकम ($amount) से ज़्यादा है।';
  }

  @override
  String get rewardPay => 'दें';

  @override
  String rewardUndoQuestion(String amount) {
    return '$amount का यह भुगतान वापस लें?';
  }

  @override
  String get rewardUndoBody =>
      'यह भुगतान और खर्च में उसकी एंट्री, दोनों हट जाएँगे।';

  @override
  String get rewardUndone => 'भुगतान वापस ले लिया गया।';

  @override
  String rewardPaidSaved(String amount, String name) {
    return '$name को $amount दिए गए। यह खर्च में स्टाफ़ इनाम के रूप में दर्ज है।';
  }

  @override
  String get rewardNotPaid => 'भुगतान नहीं हो सका। फिर कोशिश करें।';

  @override
  String get ratingRewardsTitle => 'रेटिंग इनाम';

  @override
  String get ratingRewardsOffHint =>
      'अच्छी रेटिंग पर स्टाफ़ को पैसे दें: हर स्टार के लिए रकम तय करें।';

  @override
  String get ratingRewardsSetUp => 'सेट करें';

  @override
  String get ratingRewardsCardHint =>
      'हर रेटिंग अपने स्टार की रकम उस व्यक्ति को जोड़ती है जिसने रिपेयर की या बिल बनाया। वॉलेट खोलने के लिए नाम पर टैप करें।';

  @override
  String get ratingRewardsNoneYet => 'अभी तक कोई इनाम नहीं कमाया गया।';

  @override
  String ratingRewardOne(String amount) {
    return 'इस रेटिंग से $amount मिले।';
  }

  @override
  String get setRatingRewardsOff => 'बंद: किसी रेटिंग पर इनाम नहीं';

  @override
  String get setRatingRewardsHint =>
      'अच्छी रेटिंग पर स्टाफ को पैसे दें। हर रेटिंग अपने स्टार की रकम उस व्यक्ति को जोड़ती है जिसने रिपेयर की या बिल बनाया। कुछ न देना हो तो खाना खाली या 0 रखें।';

  @override
  String get setRatingRewardsExtra =>
      'बदलाव, सेव करने के बाद मिली रेटिंग पर लागू होता है। पुरानी रेटिंग का कमाया वैसा ही रहता है। रेटिंग पेज या स्टाफ़ पेज पर भुगतान करें: हर भुगतान खर्च में स्टाफ़ इनाम के रूप में जाता है।';

  @override
  String get setRatingRewardsExample =>
      '5 स्टार = ₹50, 4 स्टार = ₹20, 1 से 3 स्टार = कुछ नहीं। कुमार की मरम्मत पर 5 स्टार मिले तो दुकान को कुमार को ₹50 और देने हैं।';

  @override
  String get ratingOneStar => '1 स्टार';

  @override
  String ratingStars(String stars) {
    return '$stars स्टार';
  }

  @override
  String get expenseKindStaffReward => 'स्टाफ़ इनाम';

  @override
  String get expenseLinkedReward =>
      'यह स्टाफ़ का रेटिंग इनाम है। इसे रेटिंग पेज या स्टाफ़ पेज पर वापस लें।';

  @override
  String get staffPayReward => 'रेटिंग इनाम दें';

  @override
  String get attRowDue => 'देय';

  @override
  String get attRowPaid => 'दे दिया';

  @override
  String get attLegendOpen => 'आउट पंच नहीं';

  @override
  String get attLegendLate => 'देर या जल्दी गए';

  @override
  String get attLateEarlyMin => 'देरी और जल्दी जाना';

  @override
  String attLateCutToday(int min, String amount) {
    return 'आज $min मिनट देर, $amount कटे';
  }

  @override
  String attDayLateCut(int min, String amount) {
    return '$min मिनट देर से आए, इसलिए $amount कटेगा।';
  }

  @override
  String attDayEarlyCut(int min, String amount) {
    return '$min मिनट पहले गए, इसलिए $amount कटेगा।';
  }

  @override
  String attDayBothCut(int late, int early, String amount) {
    return '$late मिनट देर से आए और $early मिनट पहले गए, इसलिए $amount कटेगा।';
  }

  @override
  String get attDayOpenHint =>
      'अभी आउट पंच नहीं है, इसलिए इस दिन का वेतन नहीं गिना जाता। गिनने के लिए आउट पंच जोड़ें।';

  @override
  String attMonthCutLine(int min, String amount) {
    return 'इस महीने $min मिनट देर या जल्दी, इसलिए वेतन से $amount कटेगा।';
  }

  @override
  String get attMonthOnTime => 'इस महीने कोई देरी या जल्दी जाना नहीं।';

  @override
  String get pprShared => 'हर पेपर पर एक जैसा';

  @override
  String get pprSharedSub => 'लोगो, समय, वॉटरमार्क';

  @override
  String get pprBillSub => 'खरीदने पर';

  @override
  String get pprJobCardSub => 'फ़ोन आने पर';

  @override
  String get pprFinalBillSub => 'फ़ोन लौटाते समय';

  @override
  String get pprDeclarationSub => 'बेचने वाले का साइन';

  @override
  String get pprPayslipSub => 'स्टाफ़ को';

  @override
  String get pprSharedOnly => 'सिर्फ़ साझा हिस्से बदले जा सकते हैं';

  @override
  String get pprListHint =>
      'हर पेपर के अपने शब्द हैं। देखने और बदलने के लिए एक पर टैप करें।';

  @override
  String get pprTapHint =>
      'शब्द बदलने के लिए हरे बॉक्स पर टैप करें। सेव दबाने तक कुछ नहीं रखा जाता।';

  @override
  String get pprFilledIn => 'प्रिंट करते समय भरा जाता है';

  @override
  String get pprEveryPaper => 'यह हर पेपर पर बदलेगा।';

  @override
  String get pprLogoAtOnce => 'लोगो चुनते ही सेव हो जाता है।';

  @override
  String get pprSeeRealPrint => 'असली प्रिंट देखें';

  @override
  String get pprLeaveBody =>
      'इस पेपर के बदलाव सेव नहीं हुए। पुराने शब्द ही प्रिंट होंगे।';

  @override
  String get pprNoWatermark => 'कोई वॉटरमार्क नहीं (जोड़ने के लिए टैप करें)';

  @override
  String get pprAddHours => 'दुकान का समय जोड़ने के लिए टैप करें';

  @override
  String get pprNothingPrinted =>
      'यहाँ कुछ प्रिंट नहीं होगा (जोड़ने के लिए टैप करें)';

  @override
  String get pprSaysShared => 'हर पेपर पर आपका लोगो';

  @override
  String get pprSaysNoLogo => 'अभी लोगो नहीं है';

  @override
  String get pprSaysBillOwn => 'आपके अपने शब्द';

  @override
  String get pprSaysBillStd => 'मानक शब्द';

  @override
  String get pprSaysJobOwn => 'आपकी अपनी शर्तें';

  @override
  String get pprSaysJobStd => 'मानक शर्तें';

  @override
  String get pprSaysFinalOwn => 'आपके वारंटी शब्द';

  @override
  String get pprSaysFinalStd => 'मानक वारंटी शब्द';

  @override
  String get pprSaysDeclOwn => 'आपकी अपनी घोषणा';

  @override
  String get pprSaysDeclStd => 'मानक घोषणा';

  @override
  String get pprSaysPayslip => 'लोगो, समय, वॉटरमार्क';

  @override
  String get pprSavedNote =>
      'सेव हो गया। अब से छपने वाले हर पेपर पर यही शब्द होंगे।';

  @override
  String talkProfitToday(String amount) {
    return 'आज आपने $amount मुनाफ़ा कमाया।';
  }

  @override
  String talkProfitRange(String amount) {
    return 'इन तारीखों में आपने $amount मुनाफ़ा कमाया।';
  }

  @override
  String talkLossToday(String amount) {
    return 'आज आपको $amount का घाटा है।';
  }

  @override
  String talkLossRange(String amount) {
    return 'इन तारीखों में आपको $amount का घाटा है।';
  }

  @override
  String get talkNothingToday => 'आज अभी तक कुछ बिका नहीं, न कोई रिपेयर लौटा।';

  @override
  String get talkNothingRange =>
      'इन तारीखों में कुछ बिका नहीं, न कोई रिपेयर लौटा।';

  @override
  String talkMostlyFrom(String thing) {
    return 'इसका ज़्यादातर हिस्सा $thing से आया।';
  }

  @override
  String get talkThingRepairs => 'रिपेयर';

  @override
  String get talkThingPhones => 'पुराने फ़ोन';

  @override
  String get talkThingProducts => 'बिलों पर बिका सामान';

  @override
  String talkMoney(String moneyIn, String moneyOut) {
    return 'ग्राहकों ने आपको $moneyIn दिए, और आपने $moneyOut दिए।';
  }

  @override
  String talkCustomersOwe(String amount) {
    return 'ग्राहकों से अभी $amount लेना बाकी है।';
  }

  @override
  String talkSellersOwed(String amount) {
    return 'फ़ोन बेचने वालों को अभी $amount देना बाकी है।';
  }

  @override
  String get myDayRepairsDone => 'पूरी हुई रिपेयर';

  @override
  String get myDayPhonesSold => 'बिके फ़ोन';

  @override
  String get myDayRating => 'रेटिंग';

  @override
  String myDayInCount(int inNow, int total) {
    return '$total में से $inNow अभी अंदर हैं';
  }

  @override
  String myDayAllIn(int total) {
    return 'सभी $total अभी अंदर हैं';
  }

  @override
  String get myDayNobodyIn => 'अभी कोई अंदर नहीं है';

  @override
  String myDayYouAreIn(String time) {
    return 'आप $time से अंदर हैं';
  }

  @override
  String myDayYouLeft(String time) {
    return 'आप $time पर निकले';
  }

  @override
  String get myDayNotInYet => 'आप अभी अंदर नहीं आए';

  @override
  String myDayLateBy(int min) {
    return 'आप $min मिनट देर से आए';
  }

  @override
  String get myDayNoStaff => 'अभी कोई स्टाफ़ नहीं जोड़ा गया';

  @override
  String get myDayOpenProfile => 'मेरी प्रोफ़ाइल खोलें';

  @override
  String get profileTitle => 'मेरी प्रोफ़ाइल';

  @override
  String get profileShop => 'दुकान';

  @override
  String get profileRole => 'भूमिका';

  @override
  String get profileAccount => 'खाता';

  @override
  String get profilePayslips => 'पे-स्लिप';

  @override
  String get profilePayslipsStaff => 'आपका महीना, वेतन और पे-स्लिप';

  @override
  String get profilePayslipsOwner => 'सबका महीना और पे-स्लिप';

  @override
  String get profileLanguageShop => 'पूरी दुकान के लिए मालिक ने चुनी';

  @override
  String get tourMyDayTitle => 'आपका दिन';

  @override
  String get tourMyDayBody =>
      'स्टाफ़ यहाँ पंच करता है और आज की रिपेयर, बिके फ़ोन और रेटिंग देखता है। मालिक देखता है कि कौन अंदर है। अपनी प्रोफ़ाइल खोलने के लिए नाम पर टैप करें।';

  @override
  String repairsSplitCashError(String amount) {
    return 'नकद कितना आया? ₹0 से ज़्यादा और $amount से कम लिखें, बाकी UPI से।';
  }

  @override
  String get repairsSplitUpiRest => 'बाकी UPI से';

  @override
  String repairsSplitSays(String cash, String upi) {
    return '$cash नकद और $upi UPI से।';
  }

  @override
  String get asstButton => 'सहायक';

  @override
  String get asstTitle => 'आज';

  @override
  String get asstNeedsNone => 'अभी आपके लिए कोई काम नहीं है।';

  @override
  String get asstNeedsOne => '1 काम आपका इंतज़ार कर रहा है।';

  @override
  String asstNeedsMany(String count) {
    return '$count काम आपका इंतज़ार कर रहे हैं।';
  }

  @override
  String asstBadgeLabel(String count) {
    return 'सहायक, $count काम बाकी हैं';
  }

  @override
  String asstCouldNotRead(String area) {
    return '$area पढ़ा नहीं जा सका, इसलिए यहाँ गिना नहीं गया।';
  }

  @override
  String asstLateToday(String who, String what) {
    return '$who का $what आज पहले ही देने का वादा था।';
  }

  @override
  String asstLateYesterday(String who, String what) {
    return '$who का $what कल देने का वादा था।';
  }

  @override
  String asstLateDays(String who, String what, String days) {
    return '$who का $what $days दिन पहले देने का वादा था।';
  }

  @override
  String asstLateMany(String count) {
    return '$count रिपेयर वादे के दिन से आगे निकल गए हैं।';
  }

  @override
  String asstReady(String who, String what) {
    return '$who का $what देने के लिए तैयार है।';
  }

  @override
  String asstReadyMany(String count) {
    return '$count रिपेयर देने के लिए तैयार हैं।';
  }

  @override
  String asstApprove(String who, String what, String amount) {
    return '$who ने $what के $amount के लिए अभी हाँ नहीं कहा है।';
  }

  @override
  String asstApproveNoPrice(String who, String what) {
    return '$who ने $what की रिपेयर कीमत के लिए अभी हाँ नहीं कहा है।';
  }

  @override
  String asstApproveMany(String count) {
    return '$count ग्राहकों ने अभी रिपेयर कीमत के लिए हाँ नहीं कहा है।';
  }

  @override
  String asstPartsOne(String who, String what) {
    return '$who का $what पार्ट्स का इंतज़ार कर रहा है।';
  }

  @override
  String asstPartsMany(String count) {
    return '$count रिपेयर पार्ट्स का इंतज़ार कर रहे हैं।';
  }

  @override
  String asstOutsideOne(String who, String what) {
    return '$what बाहर के काम के लिए $who के पास है।';
  }

  @override
  String asstOutsideMany(String who, String count) {
    return 'बाहर के काम के लिए $count रिपेयर $who के पास हैं।';
  }

  @override
  String get asstDueTodayOne => '1 रिपेयर आज देने का वादा है।';

  @override
  String asstDueTodayMany(String count) {
    return '$count रिपेयर आज देने का वादा है।';
  }

  @override
  String asstCallBack(String who, String what) {
    return '$what के बारे में आज $who को वापस फ़ोन करें।';
  }

  @override
  String asstCallBackPlain(String who) {
    return 'आज $who को वापस फ़ोन करें।';
  }

  @override
  String asstCallBackMany(String count) {
    return 'आज $count लोग वापस फ़ोन का इंतज़ार कर रहे हैं।';
  }

  @override
  String asstMatchSame(String who, String what) {
    return '$who ने $what माँगा था, और अभी एक आया है। उन्हें फ़ोन करें।';
  }

  @override
  String asstMatchNear(String phone, String what, String who) {
    return 'अभी $phone आया है। यह $who के माँगे $what जैसा है और उनके बजट में है। उन्हें फ़ोन करें।';
  }

  @override
  String asstMatchMaybe(String phone, String who, String what) {
    return 'अभी $phone आया है। $who ने $what माँगा था, शायद यह उन्हें पसंद आए।';
  }

  @override
  String asstMatchMany(String count) {
    return 'ग्राहकों के माँगे $count फ़ोन आए हैं।';
  }

  @override
  String asstMetaMatchPrice(String amount) {
    return 'दाम $amount';
  }

  @override
  String get asstMetaMatchNoPrice => 'अभी दाम नहीं';

  @override
  String asstMetaMatchBudget(String amount) {
    return 'उन्होंने कहा $amount';
  }

  @override
  String asstMetaMatchLastSold(String amount) {
    return 'पिछली बार $amount में बिका';
  }

  @override
  String get asstMetaMatchNoCheck => 'दाम नहीं जाँचा';

  @override
  String asstOwes(String who, String amount) {
    return '$who को अभी $amount देने हैं।';
  }

  @override
  String asstOwesDays(String who, String amount, String days) {
    return '$who को अभी $amount देने हैं, $days दिन से।';
  }

  @override
  String asstOwesMore(String count, String amount) {
    return '$count और ग्राहकों को कुल $amount देने हैं।';
  }

  @override
  String asstOwesMoreOne(String amount) {
    return '1 और ग्राहक को $amount देने हैं।';
  }

  @override
  String asstSellerOne(String who, String amount, String what) {
    return '$what के लिए आपको अभी $who को $amount देने हैं।';
  }

  @override
  String asstSellerMany(String who, String amount, String count) {
    return '$count फ़ोन के लिए आपको अभी $who को $amount देने हैं।';
  }

  @override
  String asstSellersMore(String count, String amount) {
    return '$count और बेचने वालों को कुल $amount देने हैं।';
  }

  @override
  String asstSellersMoreOne(String amount) {
    return '1 और बेचने वाले को $amount देने हैं।';
  }

  @override
  String asstLabour(String who, String amount) {
    return 'बाहर के काम के लिए आपको $who को $amount देने हैं।';
  }

  @override
  String asstSupplier(String who, String amount) {
    return 'माल के लिए आपको $who को $amount देने हैं।';
  }

  @override
  String asstPay(String who, String month, String amount) {
    return '$who की $month की $amount तनख्वाह अभी दी गई नहीं दिखाई गई है।';
  }

  @override
  String asstPayNoAmount(String who, String month) {
    return '$who की $month की तनख्वाह अभी दी गई नहीं दिखाई गई है।';
  }

  @override
  String asstStaffLate(String who, String minutes) {
    return '$who आज $minutes मिनट देर से आए।';
  }

  @override
  String asstStaffLateCut(String who, String minutes, String amount) {
    return '$who आज $minutes मिनट देर से आए, इसलिए $amount कटेंगे।';
  }

  @override
  String asstPriceOne(String what) {
    return '$what बेचने की कीमत का इंतज़ार कर रहा है।';
  }

  @override
  String asstPriceMany(String count) {
    return '$count फ़ोन बेचने की कीमत का इंतज़ार कर रहे हैं।';
  }

  @override
  String get asstLowOne => '1 सामान कम बचा है।';

  @override
  String asstLowMany(String count) {
    return '$count सामान कम बचे हैं।';
  }

  @override
  String get asstDraftOne => '1 बिल शुरू हुआ पर पूरा नहीं हुआ।';

  @override
  String asstDraftMany(String count) {
    return '$count बिल शुरू हुए पर पूरे नहीं हुए।';
  }

  @override
  String asstProfit(String amount) {
    return 'आज आपको $amount का मुनाफ़ा हुआ।';
  }

  @override
  String asstProfitFrom(String amount, String what) {
    return 'आज आपको $amount का मुनाफ़ा हुआ, ज़्यादातर $what से।';
  }

  @override
  String asstProfitRepairs(String amount) {
    return 'आज आपको $amount का मुनाफ़ा हुआ, ज़्यादातर रिपेयर से।';
  }

  @override
  String asstProfitPhones(String amount) {
    return 'आज आपको $amount का मुनाफ़ा हुआ, ज़्यादातर पुराने फ़ोन से।';
  }

  @override
  String asstProfitProducts(String amount) {
    return 'आज आपको $amount का मुनाफ़ा हुआ, ज़्यादातर सामान से।';
  }

  @override
  String asstLoss(String amount) {
    return 'आज अब तक $amount का घाटा है।';
  }

  @override
  String get asstHandOver => 'सौंपें';

  @override
  String get asstPayButton => 'भुगतान करें';

  @override
  String get asstSetPrice => 'कीमत रखें';

  @override
  String get asstOpen => 'खोलें';

  @override
  String get asstOpenPage => 'उनका पेज खोलें';

  @override
  String asstOwesYou(String amount) {
    return 'आपको $amount देने हैं';
  }

  @override
  String asstYouOwe(String amount) {
    return 'आपको उन्हें $amount देने हैं';
  }

  @override
  String get asstNothingOwed => 'दोनों तरफ़ कुछ बाकी नहीं है।';

  @override
  String get asstMoveHint => 'जगह बदलने के लिए गोल बटन को खींचें।';

  @override
  String asstRewards(String who, String amount) {
    return '$who को रेटिंग इनाम के $amount अभी देने हैं।';
  }

  @override
  String get attAutoOutTag => 'बंद होने पर अपने आप आउट';

  @override
  String get attAutomatic => 'अपने आप';

  @override
  String attDayAutoOut(String time) {
    return 'आउट पंच नहीं था, इसलिए ऐप ने बंद होने के समय $time पर अपने आप आउट किया। अगर वे किसी और समय गए थे, तो हाथ से आउट पंच जोड़ें।';
  }

  @override
  String get myDayToCollect => 'लेना बाकी';

  @override
  String get reportCollected => 'वसूल हुआ';

  @override
  String get reportStepRepairs => 'रिपेयर';

  @override
  String get reportStepPhones => 'फ़ोन';

  @override
  String get reportStepProducts => 'सामान';

  @override
  String get reportStepExpenses => 'खर्च';

  @override
  String get reportStepProfit => 'मुनाफ़ा';

  @override
  String settleToYou(String amount) {
    return 'आपको मिलने हैं $amount';
  }

  @override
  String settleYouOwe(String amount) {
    return 'आपको देने हैं $amount';
  }

  @override
  String suppliersOweLabel(int count) {
    return 'सप्लायरों को देना है · $count';
  }

  @override
  String outsideOweLabel(int count) {
    return 'बाहर के काम का देना है · $count';
  }

  @override
  String sellersOweLabel(int n) {
    return '$n बेचने वालों को देना बाकी है';
  }

  @override
  String get nextLabelTitle => 'अगला लेबल';

  @override
  String productsAndUnits(int lines, int units) {
    return '$lines सामान · $units नग';
  }

  @override
  String get retailWord => 'बिक्री';

  @override
  String enquiriesWonOfClosed(int won, int closed) {
    return 'बंद $closed में से $won बिज़नेस बनी';
  }

  @override
  String enquiriesStillOpen(int count) {
    return '$count खुली';
  }

  @override
  String get labelPrintAgain => 'फिर प्रिंट करें';

  @override
  String get labelOpenRecord => 'रिकॉर्ड खोलें';

  @override
  String get walletToPay => 'देना है';

  @override
  String get walletPaid => 'दिया';

  @override
  String get walletPayments => 'भुगतान';

  @override
  String get walletNoPayments => 'अभी कोई भुगतान नहीं।';

  @override
  String get navMyWallet => 'मेरा वॉलेट';

  @override
  String get lineMyWallet => 'रेटिंग से आपकी कमाई';

  @override
  String get introMyWallet =>
      'जब ग्राहक आपकी रिपेयर या आपके बिल को अच्छे स्टार देता है, तो मालिक की तय की हुई रकम आपको मिलती है। यहाँ दिखता है कि कितना कमाया, कितना मिला और कितना लेना बाकी है।';

  @override
  String get rewardNotUndone => 'वापस नहीं लिया जा सका। फिर कोशिश करें।';

  @override
  String get rewardWalletEarned => 'कमाया';

  @override
  String get financeCompany => 'फ़ाइनेंस कंपनी';

  @override
  String get financeCompanySearch => 'कंपनी खोजें';

  @override
  String get financeCompanyNone => 'कोई कंपनी नहीं मिली';

  @override
  String financeRest(String company, String amount) {
    return 'बाकी $amount $company देगी। ग्राहक पर कुछ बाकी नहीं।';
  }

  @override
  String financeNothing(String company) {
    return '$company ₹0 देगी। क्या ग्राहक ने पूरा पैसा दे दिया? भुगतान का तरीका नकद, UPI या कार्ड करें।';
  }

  @override
  String get discountAdd => 'छूट जोड़ें';

  @override
  String get discountOwnAmount => 'अपनी रकम लिखें';

  @override
  String get discountRemove => 'छूट हटाएँ';

  @override
  String finalPriceBelow(String amount) {
    return '$amount से कम कीमत लिखें';
  }

  @override
  String profitLeft(String amount) {
    return '$amount मुनाफ़ा बचेगा';
  }

  @override
  String get lineSetLanguage => 'यह दुकान जिस भाषा में काम करती है';

  @override
  String get lineSetChecklist =>
      'मरम्मत वापस देने से पहले हर चीज़ पर टिक लगता है';

  @override
  String get lineSetRewards => 'सेव किया ग्राहक अपने भुगतान पर पॉइंट पाता है';

  @override
  String get lineSetCardCharge =>
      'ग्राहक कार्ड से भुगतान करे तो बिल में जुड़ता है';

  @override
  String get lineSetRatingRewards => 'अच्छी रेटिंग पर स्टाफ़ को पैसे दें';

  @override
  String get lineSetReminders => 'यह फ़ोन आपको क्या और कब बताए';

  @override
  String get lineSetPrinter => 'दुकान का हर फ़ोन अपना प्रिंटर चुनता है';

  @override
  String get lineSetWeb => 'ज़रूरी नहीं। रेटिंग लिंक इसके बिना भी चलते हैं';

  @override
  String get lineSetAnswers =>
      'सितारों के बाद ग्राहक इनमें से एक पर टैप कर सकता है';

  @override
  String setBillBecomes(String bill) {
    return '$bill का बिल हो जाता है';
  }

  @override
  String setDiscountBecomes(String bill, String amount) {
    return '$bill का बिल $amount हो जाता है';
  }

  @override
  String setPointsEarn(String bill) {
    return '$bill के बिल पर मिलता है';
  }

  @override
  String get setPointsWhere => 'ग्राहक के वॉलेट में';

  @override
  String get setFiveStarGives => 'एक 5 सितारा रेटिंग पर';

  @override
  String get notifBatteryTitle => 'अलार्म और बैटरी बचत';

  @override
  String onShelfNowCount(String count) {
    return 'अभी स्टॉक में: $count';
  }

  @override
  String get onShelfHelp =>
      'स्टॉक प्रोडक्ट के पेज से, वजह के साथ बदलता है, इस फ़ॉर्म से नहीं।';

  @override
  String get asstGroupNow => 'अभी आपका काम';

  @override
  String get asstGroupMoney => 'पैसा';

  @override
  String get asstGroupStaff => 'स्टाफ़';

  @override
  String get asstGroupShop => 'माल और बिल';

  @override
  String get asstGroupToday => 'आज अब तक';

  @override
  String asstChipLate(String count) {
    return '$count देर से';
  }

  @override
  String asstChipReady(String count) {
    return '$count तैयार';
  }

  @override
  String asstChipCollect(String amount) {
    return '$amount लेने हैं';
  }

  @override
  String asstChipPay(String amount) {
    return '$amount देने हैं';
  }

  @override
  String asstMetaReadySince(String time) {
    return '$time से तैयार';
  }

  @override
  String asstMetaPromised(String date) {
    return 'वादा $date का था';
  }

  @override
  String asstMetaSince(String date) {
    return '$date से';
  }

  @override
  String asstMetaDue(String date) {
    return '$date तक';
  }

  @override
  String get asstMetaOwedOnOne => '1 बिल या रिपेयर पर';

  @override
  String asstMetaOwedOn(String count) {
    return '$count बिल और रिपेयर पर';
  }

  @override
  String get asstProfitLabel => 'आज का मुनाफ़ा';

  @override
  String get asstLossLabel => 'आज अब तक घाटा';

  @override
  String asstMostlyFrom(String what) {
    return 'ज़्यादातर $what से।';
  }

  @override
  String get asstMostlyRepairs => 'ज़्यादातर रिपेयर से।';

  @override
  String get asstMostlyPhones => 'ज़्यादातर पुराने फ़ोन से।';

  @override
  String get asstMostlyProducts => 'ज़्यादातर सामान से।';

  @override
  String get asstKindCustomer => 'ग्राहक';

  @override
  String get asstKindSeller => 'आपको फ़ोन बेचा';

  @override
  String get asstKindLabour => 'बाहर का काम';

  @override
  String get asstKindSupplier => 'सप्लायर';

  @override
  String get asstKindStaff => 'स्टाफ़';

  @override
  String get asstOwesYouLabel => 'आपको देने हैं';

  @override
  String get asstYouOweLabel => 'आपको उन्हें देने हैं';

  @override
  String asstForDays(String days) {
    return '$days दिन से';
  }

  @override
  String get asstTheirPage => 'उनका पेज';

  @override
  String get asstOpenThings => 'बाकी काम';

  @override
  String get asstHideHint => 'कल तक छिपाने के लिए संदेश को बाईं ओर खिसकाएँ।';

  @override
  String get asstHidden => 'कल तक छिपाया गया';

  @override
  String get asstUndo => 'वापस लें';

  @override
  String get ckScan => 'चेकअप स्कैन करें';

  @override
  String get ckScanHint =>
      'French Mobiles ऐप में चेकअप चलाएँ, फिर उसका कोड स्कैन करें।';

  @override
  String get ckPoint => 'दूसरे फ़ोन पर दिख रहे कोड की ओर दिखाएँ';

  @override
  String get ckNoCamera => 'यहाँ कैमरा नहीं चल रहा।';

  @override
  String get ckNotOne => 'यह चेकअप का कोड नहीं है';

  @override
  String get ckNewer => 'यह कोड नए ऐप का है। Shop Manager अपडेट करें।';

  @override
  String get ckAgain => 'फिर स्कैन करें';

  @override
  String ckChecked(String when) {
    return '$when जाँचा गया';
  }

  @override
  String ckTodayAt(String time) {
    return 'आज, $time';
  }

  @override
  String ckPassed(int n) {
    return '$n ठीक';
  }

  @override
  String ckByHandCount(int n) {
    return '$n हाथ से जाँचें';
  }

  @override
  String get ckFrom => 'चेकअप से';

  @override
  String get ckByHand => 'हाथ से जाँचें';

  @override
  String get ckRightPhone => 'क्या यह सही फ़ोन है?';

  @override
  String get ckOtherKind => 'एक iPhone है और दूसरा नहीं।';

  @override
  String get ckOtherName =>
      'नाम एक जैसे नहीं हैं। कुछ फ़ोन सिर्फ़ कोड नंबर बताते हैं।';

  @override
  String get ckOld => 'यह चेकअप एक दिन से ज़्यादा पुराना है।';

  @override
  String get ckThisForm => 'यहाँ';

  @override
  String get ckTheCheckup => 'चेकअप';

  @override
  String get ckUseIt => 'हाँ, इसे लें';

  @override
  String ckLeftTitle(int n) {
    return '$n जाँच बाकी हैं';
  }

  @override
  String get ckLeftTitleOne => '1 जाँच बाकी है';

  @override
  String get ckLeftBody => 'चेकअप इन्हें नहीं जाँच सका। कृपया खुद देखें।';

  @override
  String get ckLook => 'जाँच लें';

  @override
  String get ckAllGood => 'सब ठीक हैं';

  @override
  String ckBroken(String parts) {
    return 'चेकअप में काम नहीं किया: $parts';
  }

  @override
  String ckNotTested(String parts) {
    return 'जाँचा नहीं गया, हाथ से जाँचें: $parts';
  }

  @override
  String ckTicks(String test) {
    return 'चेकअप: $test';
  }

  @override
  String ckPickTitle(String line) {
    return '“$line” को क्या टिक करेगा?';
  }

  @override
  String get ckSetHint =>
      'किसी लाइन को स्कैन किए चेकअप की कौन सी जाँच टिक करे, यह चुनने के लिए लाइन पर टैप करें। हाथ से का मतलब है कि उसे हमेशा कोई व्यक्ति टिक करेगा।';

  @override
  String get ckTestSims => 'दोनों SIM स्लॉट';

  @override
  String get ckTestCameras => 'दोनों कैमरे';

  @override
  String get ckTestSound => 'स्पीकर और ईयरपीस';

  @override
  String get ckTestWifiBt => 'वाई-फ़ाई और ब्लूटूथ';

  @override
  String get ckTestButtons => 'वॉल्यूम और पावर बटन';

  @override
  String get ckPartTouch => 'टच';

  @override
  String get ckPartFrontCamera => 'आगे का कैमरा';

  @override
  String get ckPartBackCamera => 'पीछे का कैमरा';

  @override
  String get ckPartFlashlight => 'टॉर्च';

  @override
  String get ckPartSpeaker => 'स्पीकर';

  @override
  String get ckPartEarpiece => 'ईयरपीस';

  @override
  String get ckPartMic => 'माइक';

  @override
  String get ckPartWifi => 'वाई-फ़ाई';

  @override
  String get ckPartBluetooth => 'ब्लूटूथ';

  @override
  String get ckPartData => 'मोबाइल डेटा';

  @override
  String get ckPartSim1 => 'SIM स्लॉट 1';

  @override
  String get ckPartSim2 => 'SIM स्लॉट 2';

  @override
  String get ckPartPort => 'चार्जिंग';

  @override
  String get ckPartUnlock => 'फ़िंगरप्रिंट या चेहरा';

  @override
  String get ckPartVolume => 'वॉल्यूम बटन';

  @override
  String get ckPartPower => 'पावर बटन';

  @override
  String get ckPartMute => 'म्यूट स्विच';

  @override
  String get ckPartProximity => 'प्रॉक्सिमिटी सेंसर';

  @override
  String saleGroupGone(String name) {
    return 'छूट ग्रुप $name अब सेटिंग्स में नहीं है, इसलिए इसे इस बिल से हटा दिया गया।';
  }

  @override
  String get zeroBillTitle => 'यह बिल ₹0 का है';

  @override
  String get zeroBillBody =>
      'इस पर रखे सामान के लिए कुछ नहीं चुकाया गया। फिर भी पूरा करें?';

  @override
  String get zeroBillYes => '₹0 पर पूरा करें';

  @override
  String get saleKeptAfterTry =>
      'ड्राफ़्ट में रखा: एक बार पूरा करने की कोशिश हुई थी, इसलिए कुछ हिस्सा हो चुका हो सकता है। बिक्री में खोलकर इसे पूरा करें या रद्द करें।';

  @override
  String saleDiscountUnderPrice(String price) {
    return 'बिल अब तय कीमत ($price) से कम है, इसलिए इसकी छूट हटा दी गई।';
  }

  @override
  String saleDiscountCapped(String amount) {
    return 'छूट अब के बिल से ज़्यादा थी, इसलिए अब यह $amount है।';
  }

  @override
  String saleScanCannotSell(String name, String why) {
    return '$name बिल में नहीं जुड़ सकता: $why';
  }

  @override
  String get billNotFinishedPill => 'पूरा नहीं हुआ';

  @override
  String billNotFinishedWhy(String reason) {
    return 'यह बिल इंटरनेट का इंतज़ार कर रहा था, पर अपने आप पूरा नहीं हो सका: $reason इसे खोलें, ठीक करें और पूरा करें दबाएँ।';
  }

  @override
  String buyPriceBelowPaid(String amount) {
    return 'बेचने वाले को पहले ही $amount दिए जा चुके हैं, इसलिए कीमत इससे कम नहीं हो सकती।';
  }

  @override
  String thankYouPurchaseOwed(String shop, String phone, String amount) {
    return 'अपना $phone $shop को बेचने के लिए धन्यवाद। हम आपको $amount देंगे।';
  }

  @override
  String thankYouPurchasePart(
    String shop,
    String phone,
    String paid,
    String owed,
  ) {
    return 'अपना $phone $shop को बेचने के लिए धन्यवाद। आपको दिया: $paid। अभी देना बाकी: $owed।';
  }

  @override
  String repAdvanceBackHow(String amount) {
    return '$amount ग्राहक को वापस दिए जा रहे हैं। कैसे?';
  }

  @override
  String get repEditDraftBack =>
      'पिछली बार के आपके बदलाव वापस आ गए हैं। उन्हें रखने के लिए सेव करें, या हटाने के लिए X से बंद करें।';

  @override
  String outsideLabourPayOnlyJobs(String name) {
    return 'इस काम का बाहरी काम $name का है। किसी और को देने के लिए, पहले खर्च में व्यक्ति बदलें।';
  }

  @override
  String openingStockNotAdded(String what) {
    return '$what सेव हो गया, पर शुरुआती स्टॉक नहीं जुड़ा। उसके पेज पर स्टॉक दर्ज करके जोड़ें।';
  }

  @override
  String pickKnownCustomer(String name) {
    return 'इसके बदले $name चुनें';
  }

  @override
  String importSomeFailed(int added, int failed) {
    return '$added जोड़े गए। $failed सेव नहीं हो सके। फिर से कोशिश करने के लिए जोड़ें दबाएँ।';
  }

  @override
  String setDiscountNameTaken(String name) {
    return '$name नाम की छूट पहले से है। कोई दूसरा नाम चुनें।';
  }

  @override
  String get handOverMakeBill => 'बिल बनाएँ';

  @override
  String get handOverTicksFirst => 'बिल बनाने के लिए हर जाँच पर टिक करें';

  @override
  String get handOverBillHint =>
      'कीमत, छूट, वॉलेट और भुगतान बिल पर तय होते हैं। फ़ोन और सामान उसी बिल पर जोड़ सकते हैं।';

  @override
  String get handOverBillWaiting =>
      'बिल इंटरनेट का इंतज़ार कर रहा है। पूरा होते ही फ़ोन वापस दिया गया दिखेगा।';

  @override
  String get repairAdvancePaid => 'मरम्मत पर दिया गया अग्रिम';

  @override
  String repairOnBill(String number) {
    return 'बिल $number पर वापस दिया गया';
  }

  @override
  String get handOverNextCosts => 'आगे: ख़र्च';

  @override
  String get handOverCostsAll =>
      'इस काम में दुकान का कितना ख़र्च हुआ। ख़र्च न हो तो कोई ख़र्च नहीं दबाएँ।';

  @override
  String get handOverNoCost => 'कोई ख़र्च नहीं';

  @override
  String get handOverCostNeeded => 'ख़र्च लिखें, या कोई ख़र्च नहीं दबाएँ';

  @override
  String get pickHowPaid => 'भुगतान कैसे हुआ, यह चुनें';

  @override
  String get pickWhichCard => 'कौन सा कार्ड, यह चुनें';

  @override
  String fillAllAmount(String amount) {
    return 'पूरा $amount';
  }

  @override
  String get paidNowQuestion => 'अभी कितना दिया?';

  @override
  String get paidNowNothing => 'कुछ नहीं';

  @override
  String get paidNowAll => 'पूरा';

  @override
  String get paidNowPart => 'कुछ हिस्सा';

  @override
  String get pickPaidNow => 'अभी कितना दिया, यह चुनें';

  @override
  String get paidNowPartLabel => 'अभी दी गई रकम';

  @override
  String useEstimateAmount(String amount) {
    return 'अनुमान $amount';
  }

  @override
  String get pickAdvanceBackOrKept => 'अग्रिम वापस दिया या रखा, यह चुनें';

  @override
  String get costNoneTap => 'कोई खर्च नहीं';

  @override
  String get costNeededOrNone => 'खर्च लिखें, या कोई खर्च नहीं दबाएँ';

  @override
  String get soldPriceNeeded => 'किस दाम पर बिका, यह लिखें';

  @override
  String get sellerHasNoId => 'बेचने वाले के पास आईडी नहीं';

  @override
  String get paidNowPartHelp =>
      'अभी जो दिया गया। बाक़ी बकाया रहेगा और फ़ोन के पेज से चुकाया जाएगा।';

  @override
  String get sellerNoIdBadge => 'आईडी नहीं';

  @override
  String get sellerNoIdLine => 'बेचने वाले के पास आईडी नहीं थी';

  @override
  String buyExtraPaidTitle(String amount) {
    return 'कीमत $amount बढ़ी। क्या यह बेचने वाले को दिया गया?';
  }

  @override
  String get buyExtraPaidYes => 'अभी दिया';

  @override
  String get buyExtraStillOwed => 'अभी बाक़ी है';

  @override
  String partOwedTitle(String amount) {
    return '$amount बकाया रहेगा';
  }

  @override
  String partOwedBody(String amount) {
    return 'ग्राहक ने बिल से कम दिया। $amount ग्राहक पर बकाया के रूप में सहेजें?';
  }

  @override
  String financeToReceiveTitle(String amount) {
    return 'फ़ाइनेंस से आना बाक़ी: $amount';
  }

  @override
  String get financeToReceiveHint =>
      'फ़ाइनेंस वाले बिलों पर कंपनियों को दुकान को अभी जो देना है। इन पर ग्राहकों पर कुछ बकाया नहीं।';

  @override
  String financeLoanNumber(String number) {
    return 'लोन $number';
  }

  @override
  String get financeNoLoanNumber => 'लोन नंबर नहीं';

  @override
  String get financeReceived => 'मिल गया';

  @override
  String financeReceivedQuestion(String amount, String company) {
    return 'क्या $company से $amount दुकान को मिला?';
  }

  @override
  String get financeRefNeeded => 'लोन नंबर लिखें, या अभी नंबर नहीं पर टिक करें';

  @override
  String get financeNoRefYet => 'अभी नंबर नहीं';

  @override
  String financeWaitingSince(String date) {
    return '$date से';
  }

  @override
  String productCostQuestion(String product) {
    return 'एक $product दुकान को कितने का पड़ा?';
  }

  @override
  String get productCostWhy =>
      'इसकी लागत कीमत नहीं है, इसलिए मुनाफ़ा पता नहीं।';

  @override
  String get productCostLabel => 'एक की लागत';

  @override
  String get productCostUnknown => 'पता नहीं';

  @override
  String get productCostSet => 'लागत डालें';

  @override
  String productsMissingCost(int count) {
    return 'बिना लागत कीमत वाले सामान: $count';
  }

  @override
  String get productsMissingCostHint =>
      'लागत डालने तक इनकी पूरी बिक्री कीमत मुनाफ़ा गिनी जाती है।';

  @override
  String get outsideCostNotKnownYet => 'अभी पता नहीं';

  @override
  String get imeiCannotRead => 'IMEI पढ़ा नहीं जा सकता';

  @override
  String get lockCustomerWontSay => 'कोड नहीं, या ग्राहक नहीं बताएगा';

  @override
  String get pickRepairTitle => 'मरम्मत चुनें';

  @override
  String get pickRepairNone => 'यहाँ कोई मरम्मत नहीं';

  @override
  String get pickRepairHandOver => 'सौंपें';

  @override
  String get pickRepairMakeReady => 'तैयार करें';

  @override
  String get pickRepairCannot => 'इस बिल पर नहीं जुड़ सकती';

  @override
  String repairScanNothing(String code) {
    return 'कोड $code वाली कोई मरम्मत नहीं';
  }

  @override
  String repairScanClosed(String number) {
    return '$number पहले ही वापस दी जा चुकी है';
  }

  @override
  String repairScanOnBill(String number) {
    return '$number पहले से दूसरे बिल पर है';
  }

  @override
  String get repairOnWaitingBill => 'इंटरनेट का इंतज़ार कर रहे बिल पर है';

  @override
  String get repairShopPhoneNoBill => 'दुकान के अपने फ़ोन का बिल नहीं बनता';

  @override
  String repairAddedToBill(String number) {
    return '$number बिल पर जुड़ गई';
  }

  @override
  String get handOverAddToBill => 'बिल में जोड़ें';

  @override
  String get handOverAddHint =>
      'यह आपकी चल रही बिक्री में जुड़ेगी। कीमत, छूट और भुगतान वहीं तय होंगे।';

  @override
  String get repairForBillTitle => 'बिल के लिए तैयार करें';

  @override
  String get repairForBillNote =>
      'आपकी बिक्री वैसी ही रखी है। इस मरम्मत को तैयार करें, फिर फ़ोन वापस दें पर टैप करें। जाँच और खर्च के बाद यह बिक्री में जुड़ जाएगी।';

  @override
  String get backToSale => 'बिक्री पर वापस';

  @override
  String stkDesignN(String n) {
    return 'डिज़ाइन $n';
  }

  @override
  String get stkPrimary => 'मुख्य';

  @override
  String get stkDesigns => 'डिज़ाइन';

  @override
  String get stkMakePrimary => 'इसे मुख्य बनाएँ';

  @override
  String get stkPrimaryNote =>
      'प्रिंट करते समय दूसरा न चुनें तो हर स्टिकर इसी डिज़ाइन में छपता है।';

  @override
  String stkNotPrimaryNote(String n) {
    return 'यह सिर्फ़ चुनने पर छपता है। डिज़ाइन $n मुख्य है।';
  }

  @override
  String stkMadePrimary(String n) {
    return 'डिज़ाइन $n अब मुख्य है। हर फ़ोन इसे छापेगा।';
  }

  @override
  String stkPrintsWith(String n) {
    return '4 में से डिज़ाइन $n छपता है';
  }

  @override
  String get stkPrintSheetTitle => 'स्टिकर प्रिंट करें';

  @override
  String get stkCopies => 'कॉपी';

  @override
  String get stkOneCopy => '1 स्टिकर';

  @override
  String stkManyCopies(String n) {
    return '$n स्टिकर, सब पर एक ही नंबर';
  }

  @override
  String get stkPrintButton => 'प्रिंट करें';

  @override
  String get stkOneLess => 'एक कम';

  @override
  String get stkOneMore => 'एक और';

  @override
  String get stkNotPrinted => 'स्टिकर प्रिंट नहीं हुआ';

  @override
  String get stkForEveryoneToPick => 'दुकान का हर फ़ोन यह डिज़ाइन चुन सकता है';

  @override
  String get stkSavedPick => 'सेव हो गया। हर फ़ोन अब यह डिज़ाइन चुन सकता है।';

  @override
  String get stkSwitchTitle => 'बिना सेव किए दूसरा डिज़ाइन खोलें?';

  @override
  String get lpSheetNoPrinter => 'इस फ़ोन पर अभी कोई प्रिंटर नहीं';

  @override
  String get lpSheetPick => 'चुनें';

  @override
  String get lpSheetBtOff => 'ब्लूटूथ बंद है';

  @override
  String get lpSheetTurnOn => 'चालू करें';

  @override
  String get stkNudgeLeft => 'बाएँ ले जाएँ';

  @override
  String get stkNudgeRight => 'दाएँ ले जाएँ';

  @override
  String get stkNudgeUp => 'ऊपर ले जाएँ';

  @override
  String get stkNudgeDown => 'नीचे ले जाएँ';

  @override
  String get roleTechnician => 'टेक्नीशियन';

  @override
  String get staffRoleTechnicianShort =>
      'टेक्नीशियन: रिपेयर ले और बदल सकता है, खर्च जोड़ सकता है, स्टिकर दोबारा छाप सकता है।';

  @override
  String get makeTechnicianBody =>
      'वह सिर्फ़ रिपेयर का काम करेगा। और क्या कर सकता है, यह आप ‘कौन क्या कर सकता है’ में चुनें।';

  @override
  String get rolesOwnerLine => 'सब कुछ कर सकते हैं। इसे बदला नहीं जा सकता।';

  @override
  String rolesCountOn(String count, String total) {
    return '$total में से $count चालू';
  }

  @override
  String rolesPageTitle(String role) {
    return '$role क्या कर सकता है';
  }

  @override
  String get rolesOnlyOwner => 'इन्हें सिर्फ़ मालिक बदल सकते हैं।';

  @override
  String get rolesReset => 'शुरुआत जैसा करें';

  @override
  String rolesResetAsk(String role) {
    return '$role के सभी स्विच शुरुआत जैसे कर दें?';
  }

  @override
  String get permNotForYou => 'आपकी भूमिका यह नहीं कर सकती। मालिक से पूछें।';

  @override
  String get permGroupSales => 'बिक्री और बिल';

  @override
  String get permGroupRepairs => 'रिपेयर';

  @override
  String get permGroupMobiles => 'मोबाइल';

  @override
  String get permGroupStock => 'स्टॉक';

  @override
  String get permGroupMoney => 'पैसा';

  @override
  String get permGroupStaff => 'स्टाफ़';

  @override
  String get permGroupSettings => 'सेटिंग्स';

  @override
  String get permBillMake => 'बिल बना सकते हैं';

  @override
  String get permBillMakeHelp => 'नया बिल बनाकर पूरा कर सकते हैं।';

  @override
  String get permBillDiscount => 'छूट दे सकते हैं';

  @override
  String get permBillDiscountHelp => 'बिल या किसी लाइन से पैसे कम कर सकते हैं।';

  @override
  String get permBillCancel => 'पूरा बिल रद्द कर सकते हैं';

  @override
  String get permBillCancelHelp =>
      'पैसे वापस होते हैं, फ़ोन स्टॉक में लौट जाते हैं।';

  @override
  String get permCollectDue => 'बकाया पैसा ले सकते हैं';

  @override
  String get permCollectDueHelp => 'बिल या रिपेयर पर बाकी पैसा ले सकते हैं।';

  @override
  String get permFinanceReceived => 'फ़ाइनेंस का पैसा आया दर्ज कर सकते हैं';

  @override
  String get permFinanceReceivedHelp =>
      'फ़ाइनेंस कंपनी ने अपना हिस्सा दे दिया, यह दर्ज करें।';

  @override
  String get permWallet => 'वॉलेट में पैसा जोड़ें और खर्च करें';

  @override
  String get permWalletHelp =>
      'ग्राहक के पेज पर उसके वॉलेट में पैसा जोड़ें या खर्च करें।';

  @override
  String get permRepairTake => 'रिपेयर ले और बदल सकते हैं';

  @override
  String get permRepairTakeHelp =>
      'रिपेयर का काम बनाएँ, उसकी स्थिति बदलें और वापस दें।';

  @override
  String get permRepairTechnician => 'काम कौन करेगा, बदल सकते हैं';

  @override
  String get permRepairTechnicianHelp =>
      'रिपेयर के लिए दूसरा व्यक्ति या बाहर का कारीगर चुनें।';

  @override
  String get permRepairBack => 'काम को वापस पिछली स्थिति में कर सकते हैं';

  @override
  String get permRepairBackHelp => 'रिपेयर को पहले कदम पर वापस रखें।';

  @override
  String get permRepairCosts => 'वापस देने के बाद खर्च बदल सकते हैं';

  @override
  String get permRepairCostsHelp =>
      'रिपेयर के पार्ट और मज़दूरी का खर्च कभी भी ठीक करें।';

  @override
  String get permPhoneBuy => 'फ़ोन ख़रीद सकते हैं';

  @override
  String get permPhoneBuyHelp => 'ग्राहक से पुराना फ़ोन ख़रीदें।';

  @override
  String get permPhonePrice => 'फ़ोन का बेचने का दाम तय कर सकते हैं';

  @override
  String get permPhonePriceHelp => 'पुराना फ़ोन किस दाम पर बिकेगा, यह तय करें।';

  @override
  String get permSellersPay => 'बेचने वालों का बकाया देखें और दें';

  @override
  String get permSellersPayHelp =>
      'बेचने वालों का बकाया, और फ़ोन के पेज से उन्हें पैसे देना।';

  @override
  String get permProductEdit => 'सामान जोड़ें और बदलें';

  @override
  String get permProductEditHelp => 'सामान जोड़ें और उसकी जानकारी बदलें।';

  @override
  String get permStockInCost => 'लागत के साथ स्टॉक जोड़ें';

  @override
  String get permStockInCostHelp =>
      'लागत और सप्लायर को दिए पैसे के साथ स्टॉक जोड़ें।';

  @override
  String get permSuppliersHelp =>
      'सप्लायर खोलें: क्या ख़रीदा और उनका कितना बाकी है।';

  @override
  String get permDeleteRecords => 'सामान और ग्राहक हटाएँ या छिपाएँ';

  @override
  String get permDeleteRecordsHelp => 'सामान या ग्राहक को सूची से हटाएँ।';

  @override
  String get permImportContactsHelp => 'फ़ोन के कॉन्टैक्ट से ग्राहक लाएँ।';

  @override
  String get permSeeCosts => 'लागत और मुनाफ़ा देख सकते हैं';

  @override
  String get permSeeCostsHelp => 'दुकान ने क्या दिया और क्या कमाती है, दिखाएँ।';

  @override
  String get permExpenseAdd => 'खर्च जोड़ सकते हैं';

  @override
  String get permExpenseAddHelp => 'ख़र्च हुआ पैसा लिखें।';

  @override
  String get permExpenseEdit => 'खर्च बदलें या हटाएँ';

  @override
  String get permExpenseEditHelp => 'सेव होने के बाद खर्च बदलें या हटाएँ।';

  @override
  String get permOutsideLabourHelp =>
      'बाहर के कारीगर खोलें और उन्हें पैसे दें।';

  @override
  String get permReportsHelp => 'रिपोर्ट खोलें: कमाई, मुनाफ़ा और एक्सपोर्ट।';

  @override
  String get permHomeMoney => 'होम पर पैसा';

  @override
  String get permHomeMoneyHelp =>
      'होम और सहायक में बकाया, रुके बिल और दुकान का देना।';

  @override
  String get permAttendanceAll => 'सबकी हाज़िरी';

  @override
  String get permAttendanceAllHelp =>
      'सबकी हाज़िरी देखें, छुट्टी लगाएँ और पंच जोड़ें।';

  @override
  String get permSalary => 'तनख़्वाह दे सकते हैं';

  @override
  String get permSalaryHelp =>
      'तनख़्वाह तय करें, एडवांस दें और महीने का भुगतान करें।';

  @override
  String get permRatings => 'रेटिंग और इनाम';

  @override
  String get permRatingsHelp => 'रेटिंग खोलें और रेटिंग इनाम दें।';

  @override
  String get permTasksGive => 'काम दे सकते हैं';

  @override
  String get permTasksGiveHelp => 'काम लिखें और लोगों को दें।';

  @override
  String get permStaffManage => 'लोग जोड़ें या हटाएँ';

  @override
  String get permStaffManageHelp =>
      'स्टाफ़ खोलें: लोगों को बुलाएँ, हटाएँ और भूमिका बदलें। किसी को एडमिन सिर्फ़ मालिक या एडमिन बना सकता है।';

  @override
  String get permSettingsHelp =>
      'सेटिंग्स खोलें: दुकान की जानकारी, भाषा, छूट, पॉइंट, कार्ड चार्ज, प्रिंटर।';

  @override
  String get permLabelsHelp => 'लेबल खोलें और स्टिकर दोबारा छापें।';

  @override
  String repairReopenLater(String numbers) {
    return 'मरम्मत $numbers अभी फिर से नहीं खुली। ऐप खुद फिर से कोशिश करेगा।';
  }

  @override
  String repairNotHandedBack(String numbers) {
    return 'बिल सेव हो गया, पर मरम्मत $numbers को लौटाया हुआ नहीं लिखा गया। मरम्मत खोलकर देखें।';
  }

  @override
  String get changeBackPickWay => 'बाकी पैसे के लिए नकद या UPI दबाएँ';

  @override
  String get enquiryCameIn => 'आया फ़ोन';

  @override
  String enquiryCameInSticker(String number) {
    return 'स्टिकर $number · खोलने के लिए दबाएँ';
  }

  @override
  String get enquiryCameInOpen => 'खोलने के लिए दबाएँ';

  @override
  String repairImeiIsShopPhone(String phone) {
    return 'यह IMEI दुकान का अपना फ़ोन है ($phone)। इसे ग्राहक का काम न बनाएँ: मोबाइल में इसे खोलें और वहीं से रिपेयर में भेजें।';
  }

  @override
  String saleScanRepairFound(String number) {
    return 'रिपेयर $number मिला। अब इसकी जाँच होगी।';
  }

  @override
  String get supplierPhonesTitle => 'इनसे लिए फ़ोन, अभी पैसे देने हैं';

  @override
  String supplierPhonesPart(String amount) {
    return 'इसमें से $amount फ़ोन के लिए है';
  }

  @override
  String get customersInBook => 'सूची में ग्राहक';

  @override
  String removeOpenRepairs(String count) {
    return 'इनके नाम पर अभी खुली रिपेयर: $count. हर एक को रिपेयर पेज से किसी और को दें।';
  }

  @override
  String rewardSumsUnknown(String earned) {
    return 'रेटिंग से $earned कमाए। दिए गए और अभी देने हैं: –';
  }

  @override
  String salRewardPaidMonth(String amount) {
    return 'इस महीने दिया गया रेटिंग इनाम: $amount. यह ऊपर की सैलरी से अलग दिया गया है।';
  }

  @override
  String get saleResumed => 'अधूरे बिल से आगे जारी';

  @override
  String get homeSalesCounts => 'आज बने सारे बिल, पैसा आया हो या नहीं';

  @override
  String get reportTakingsCounts =>
      'बने बिल, पैसा आया हो या नहीं. रिपेयर सर्विस की कमाई में हैं.';

  @override
  String get cashBookCounts =>
      'सिर्फ़ असल में आया और गया पैसा, जिस दिन आया-गया';

  @override
  String get pickFinanceCompany => 'फ़ाइनेंस कंपनी चुनें';

  @override
  String shopStillOwes(String name, String amount) {
    return '$name को अभी $amount देना बाकी है';
  }

  @override
  String shopStillOwesThem(String amount) {
    return 'उन्हें अभी $amount देना बाकी है';
  }

  @override
  String splitStaysDue(String amount) {
    return '$amount बाकी रहेगा।';
  }

  @override
  String splitStillToPay(String amount) {
    return '$amount अभी देना बाकी है।';
  }

  @override
  String get handOverVisitReadyOne => 'इस विज़िट का 1 और फ़ोन तैयार है।';

  @override
  String handOverVisitReady(String count) {
    return 'इस विज़िट के $count और फ़ोन तैयार हैं।';
  }

  @override
  String get handOverVisitAddIt => 'इसे भी बिल में जोड़ें';

  @override
  String get handOverVisitAddThem => 'इन्हें भी बिल में जोड़ें';

  @override
  String get walletCreditHowCame => 'कैसे आया?';

  @override
  String get walletCreditFree => 'मुफ़्त, पैसा नहीं';

  @override
  String get cashSourceWalletIn => 'वॉलेट में जमा';

  @override
  String repairOtherCustomer(String owner, String bill) {
    return 'यह मरम्मत $owner की है। $bill के बिल पर डालें?';
  }

  @override
  String get repairOtherCustomerYes => 'हाँ, जोड़ें';

  @override
  String get handOverReadyFirst => 'पहले कीमत के साथ तैयार करें';

  @override
  String get othersFine => 'बाकी सब ठीक है';

  @override
  String splitAllPaid(String amount) {
    return 'कुल $amount। बेचने वाले को कुछ देना बाकी नहीं।';
  }

  @override
  String get sellerMoreHint => 'दूसरा नंबर, पता';

  @override
  String get lockMayStayEmpty => 'बेचने वाला न बताए तो खाली छोड़ सकते हैं';

  @override
  String get codeNotTyped => 'अभी नहीं लिखा';

  @override
  String get idDetailsFix => 'गलत अक्षर यहाँ ठीक करें';

  @override
  String get usualPayTitle => 'भुगतान का आम तरीका';

  @override
  String get usualPayEachTime => 'हर बार चुनें';

  @override
  String get lineSetUsualPay => 'हर भुगतान बॉक्स इसी से शुरू होगा';

  @override
  String get usualPayNote =>
      'कोई भी दूसरा तरीका टैप कर सकता है। बँटा हुआ और फ़ाइनेंस कभी अपने आप नहीं चुने जाते।';

  @override
  String get usualPayMore =>
      'रकम वाले बॉक्स अब भी खाली शुरू होते हैं। क्रेडिट कार्ड का मतलब क्रेडिट कार्ड से भुगतान। जो पैसा नहीं दिया गया वह पहले की तरह बकाया रहता है।';

  @override
  String get priceTooLowAskOwner => 'यह दाम बहुत कम है। मालिक से पूछें।';

  @override
  String get imeiScanOneRead => 'IMEI 1 मिल गया। अब IMEI 2';

  @override
  String get photoNext => 'अगली फ़ोटो';

  @override
  String readAllPoints(int count) {
    return 'सभी $count बातें पढ़ें';
  }

  @override
  String get extraIdWhich => 'कौन सी ID?';

  @override
  String get photoAdded => 'फ़ोटो जोड़ी गई';

  @override
  String get photoMissing => 'अभी फ़ोटो नहीं';

  @override
  String faultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ख़राबियाँ मिलीं',
      one: '$count ख़राबी मिली',
    );
    return '$_temp0';
  }

  @override
  String get gradeMeansA => 'सब कुछ चलता है';

  @override
  String get gradeMeansB => '1 से 3 चीज़ें नहीं चलतीं';

  @override
  String get gradeMeansC => '4 या ज़्यादा नहीं चलतीं, या डिस्प्ले बदला गया';

  @override
  String get gradeMeansD => 'टूटा, मुड़ा या iCloud लॉक';

  @override
  String get customerIdLine => 'पहचान पत्र';

  @override
  String get lossWord => 'नुकसान';

  @override
  String get profitWord => 'मुनाफ़ा';

  @override
  String get lastFewThings => 'आख़िरी कुछ बातें';

  @override
  String get findOrAddSupplier => 'सप्लायर खोजें या जोड़ें';

  @override
  String get imeiCheckDigit => 'आख़िरी अंक मेल नहीं खाता। नंबर जाँच लें।';

  @override
  String get exchangeAdd => 'फ़ोन एक्सचेंज करें';

  @override
  String exchangeNamed(String phone) {
    return 'एक्सचेंज: $phone';
  }

  @override
  String get exchangeRemove => 'पुराना फ़ोन हटाएँ';

  @override
  String get exchangeCustomerPays => 'ग्राहक देगा';

  @override
  String exchangeExtraHow(String amount) {
    return '$amount ग्राहक को देना है। कैसे?';
  }

  @override
  String exchangeTakenOff(String phone) {
    return '$phone इस बिल से हट गया। यह मोबाइल में रहेगा, पैसे अभी नहीं दिए।';
  }

  @override
  String get exchangeOffBill => 'उनके बिल से घटेगा';

  @override
  String get exchangeWhich => 'कौन सा फ़ोन दे रहे हैं?';

  @override
  String get exchangeAnother => 'दूसरा फ़ोन जोड़ें';

  @override
  String exchangeOldPhone(String phone) {
    return 'उनका पुराना फ़ोन: $phone';
  }

  @override
  String get exchangeGiveBack => 'वापस दें';

  @override
  String get exchangeKeep => 'दुकान रखेगी';

  @override
  String exchangeKeepOwes(String amount) {
    return 'तब दुकान को इसके $amount देने होंगे।';
  }

  @override
  String exchangeBackTakes(String amount) {
    return 'वे $amount वापस देंगे।';
  }

  @override
  String get exchangePickCancel => 'पुराने फ़ोन का क्या होगा, चुनें';

  @override
  String exchangeWalletShort(String amount) {
    return '$amount उनके वॉलेट से वापस नहीं लिया जा सका: वे खर्च कर चुके हैं।';
  }

  @override
  String get exchangePaidPart => 'एक्सचेंज में दिया पुराना फ़ोन';

  @override
  String get exchangeOpenPhone => 'पुराना फ़ोन खोलें';

  @override
  String get exchangeStateBack => 'वापस दिया';

  @override
  String get exchangeReport => 'पुराने फ़ोन से चुकाया';

  @override
  String get payNote => 'भुगतान का नोट';

  @override
  String get settingsBuzz => 'हर टैप पर कंपन';

  @override
  String get settingsBuzzHelp =>
      'बटन दबाने पर हल्का कंपन और अगला पेज खुलने पर थोड़ा तेज़ कंपन। कुछ महसूस न हो तो इस फ़ोन की सेटिंग में टच वाइब्रेशन चालू करें।';

  @override
  String get formMoreSaves => 'सेव करने के और तरीके';

  @override
  String get formSaveNoPrint => 'बिना प्रिंट किए सेव करें';

  @override
  String get rawBoughtFrom => 'किस सप्लायर से खरीदा?';

  @override
  String get rawAddAnother => 'एक और सप्लायर जोड़ें';

  @override
  String get rawDoneAnother => 'हो गया, एक और जोड़ें';

  @override
  String get rawPickSupplier => 'सप्लायर चुनें';

  @override
  String get rawFromHelp =>
      'यह केवल याद रखता है कि कच्चा माल कहाँ से आया और कितने का था। दुकान पर उनका बकाया इससे नहीं बढ़ता।';

  @override
  String get supplierRawTitle => 'रिपेयर का कच्चा माल';

  @override
  String supplierRawTotal(String amount) {
    return 'कुल: $amount';
  }

  @override
  String get supplierRawFailed =>
      'पुरानी रिपेयर नहीं पढ़ी जा सकीं। केवल इस फ़ोन पर मौजूद दिखाई गई हैं।';

  @override
  String waStatusLink(String link) {
    return 'कभी भी स्थिति देखें: $link';
  }

  @override
  String get afterSaveWhatsAppLink => 'स्थिति लिंक के साथ WhatsApp';

  @override
  String get sendStatusLink => 'स्थिति लिंक भेजें';

  @override
  String get statusPageNotUp =>
      'स्थिति पेज अभी तैयार नहीं है, इसलिए कुछ नहीं भेजा गया।';

  @override
  String get statusPageOffline =>
      'इंटरनेट नहीं है, इसलिए लिंक नहीं भेजा गया। फिर कोशिश करें।';

  @override
  String get statusNoWhatsApp =>
      'इस रिपेयर पर WhatsApp नंबर नहीं है, इसलिए संदेश कॉपी कर दिया गया।';

  @override
  String get callNumbers => 'कॉल नंबर';

  @override
  String get lineSetCallNumbers => 'स्थिति पेज से ग्राहक किसे कॉल करे';

  @override
  String get callNumbersHelp =>
      'ग्राहक के स्थिति पेज पर कॉल बटन है। यह रिपेयर वाले टेक्नीशियन को कॉल करता है। बाहर का काम हो, कोई न चुना हो, या टेक्नीशियन का नंबर यहाँ न हो, तो मालिक को कॉल जाती है।';

  @override
  String get callOwner => 'मालिक';

  @override
  String get callOwnerNone => 'नंबर नहीं: दुकान के नंबर पर कॉल जाएगी';

  @override
  String get callStaffNone => 'नंबर नहीं: मालिक को कॉल जाएगी';

  @override
  String get callStaffTitle => 'टेक्नीशियन';

  @override
  String callNumberOf(String name) {
    return '$name का नंबर';
  }

  @override
  String get callNumberSaved => 'नंबर सेव हो गया';

  @override
  String get scanLookingUp => 'खोज रहे हैं…';

  @override
  String payMoreThanBill(String amount) {
    return 'बिल से $amount ज़्यादा। क्या रकम सही है?';
  }

  @override
  String thankYouSaleOwed(
    String shop,
    String invoice,
    String amount,
    String owed,
  ) {
    return '$shop पर खरीदारी के लिए धन्यवाद! बिल $invoice: $amount। अभी बाकी: $owed। हम हमेशा मदद के लिए तैयार हैं।';
  }

  @override
  String get goToHome => 'होम पर जाएँ';

  @override
  String get partUndoFailed => 'वापस नहीं हो सका। और > पुर्ज़ा हटाएँ से हटाएँ।';

  @override
  String get repairOnKeptBill => 'रखे हुए बिल पर है, अभी पूरा नहीं';

  @override
  String get searchTitle => 'खोज';

  @override
  String get pickHowBack => 'पैसा कैसे वापस दिया गया, यह चुनें';

  @override
  String get priceWhy => 'कीमत क्यों बदली';

  @override
  String get priceWhyHelp =>
      'यह कीमत आपके बताए अनुमान से अलग है। यहाँ लिखी बात ग्राहक को जाएगी: व्हाट्सऐप संदेश में और उनके रिपेयर पेज पर। खाली छोड़ें तो कुछ नहीं कहा जाएगा।';

  @override
  String waPriceChanged(String was, String now, String why) {
    return 'कीमत ₹$was से ₹$now हो गई है: $why';
  }

  @override
  String waPhoneCameIn(
    String name,
    String shop,
    String asked,
    String phone,
    String price,
  ) {
    return 'नमस्ते $name, $shop से। आपने $asked के लिए पूछा था। $phone आ गया है, कीमत $price। क्या आप देखना चाहेंगे?';
  }

  @override
  String waPhoneCameInNoPrice(
    String name,
    String shop,
    String asked,
    String phone,
  ) {
    return 'नमस्ते $name, $shop से। आपने $asked के लिए पूछा था। $phone आ गया है। क्या आप देखना चाहेंगे?';
  }

  @override
  String get moreForJob => 'यह काम';

  @override
  String get moreForMoney => 'पैसा और पार्ट';

  @override
  String get moreForPrint => 'प्रिंट';

  @override
  String get moreTilePart => 'पार्ट लगाएँ';

  @override
  String get moreTileSticker => 'स्टिकर';

  @override
  String get periodMonthShort => 'महीना';

  @override
  String get periodDatesShort => 'तारीखें';

  @override
  String get reportShareShort => 'भेजें';

  @override
  String get reportTabSummary => 'सारांश';

  @override
  String get reportTabOwed => 'बकाया';

  @override
  String get reportOwedToYou => 'आपको मिलने हैं';

  @override
  String get reportYouOwe => 'आपको देने हैं';

  @override
  String get reportOpenExpenses => 'खर्च खोलें';

  @override
  String get reportPhonesSoldTitle => 'बिके पुराने फ़ोन';

  @override
  String get reportCostLabel => 'लागत';

  @override
  String get attPlaceTitle => 'कर्मचारी पंच कर सकते हैं';

  @override
  String attPlaceBoth(String m) {
    return 'दुकान के Wi-Fi पर, या $m मी के अंदर';
  }

  @override
  String get attPlaceWifi => 'दुकान के Wi-Fi पर';

  @override
  String attPlaceSpot(String m) {
    return 'दुकान से $m मी के अंदर';
  }

  @override
  String get attPlaceNone => 'अभी नहीं। दुकान का Wi-Fi या लोकेशन सेव करें।';

  @override
  String get attWifiTitle => 'दुकान का Wi-Fi';

  @override
  String get attWifiHelp =>
      'दुकान के Wi-Fi पर जुड़ा व्यक्ति पंच कर सकता है, दुकान के अंदर लोकेशन कमज़ोर हो तब भी। ऐप सिर्फ़ नाम नहीं, आपका राउटर पहचानता है, इसलिए उसी नाम का हॉटस्पॉट काम नहीं करेगा।\n\nदो राउटर हों तो हर एक के पास खड़े होकर दोनों सेव करें।\n\nAndroid ऐप को Wi-Fi तभी बताता है जब Location चालू हो, इसलिए उसे चालू रखें।';

  @override
  String get attWifiUse => 'अभी वाला Wi-Fi इस्तेमाल करें';

  @override
  String get attWifiMissing => 'अभी कोई Wi-Fi सेव नहीं है';

  @override
  String attWifiSaved(String name) {
    return 'सेव हो गया: $name';
  }

  @override
  String attWifiHave(String name) {
    return '$name पहले से सेव है';
  }

  @override
  String attWifiRemove(String name) {
    return '$name हटाएं';
  }

  @override
  String get attWifiNotRead => 'Wi-Fi का नाम नहीं पढ़ा जा सका। फिर कोशिश करें।';

  @override
  String get attSpotHere => 'मैं अभी दुकान पर हूं';

  @override
  String get attReasonWifi => 'दुकान के Wi-Fi पर नहीं';

  @override
  String get wifiHelpTitle => 'दुकान के Wi-Fi पर नहीं';

  @override
  String wifiHelpBody(String name) {
    return 'इस फ़ोन को $name से जोड़ें, फिर वापस आकर पंच करें।';
  }

  @override
  String get wifiOpenSettings => 'Wi-Fi सेटिंग खोलें';

  @override
  String get punchGapPlace => 'दुकान का Wi-Fi या लोकेशन सेट नहीं है';

  @override
  String get attRowLate => 'देरी';

  @override
  String get attRowOff => 'छुट्टी के दिन';

  @override
  String get attRowPay => 'वेतन';

  @override
  String get attWifiNotOn => 'यह फ़ोन Wi-Fi पर नहीं है';

  @override
  String get attOpenSettings => 'सेटिंग खोलें';

  @override
  String get setTileLists => 'सूचियाँ';

  @override
  String get setTileCustomers => 'ग्राहक';

  @override
  String get setTileApp => 'ऐप';

  @override
  String setTileListsN(String n) {
    return '$n सूचियाँ';
  }

  @override
  String setTileWarranty(String days) {
    return 'वारंटी: $days';
  }

  @override
  String get setTileCustomersSub => 'लिंक, कॉल, जवाब';

  @override
  String setTileBuild(String n) {
    return 'बिल्ड $n';
  }

  @override
  String get setTileWifi => 'दुकान का Wi-Fi';

  @override
  String searchTry(String a, String b) {
    return '\"$a\" या \"$b\" खोजें';
  }

  @override
  String get searchTrySet1 => 'वारंटी';

  @override
  String get searchTrySet2 => 'प्रिंटर';

  @override
  String get searchTryMore1 => 'खर्च';

  @override
  String get searchTryMore2 => 'रिपोर्ट';

  @override
  String get moreGroupMoneyStock => 'पैसा और स्टॉक';

  @override
  String get moreGroupPeopleWork => 'लोग और काम';

  @override
  String moreTileDue(String amount) {
    return '$amount आना बाकी';
  }

  @override
  String get moreTileDueNone => 'कुछ बाकी नहीं';

  @override
  String moreTileToday(String amount) {
    return 'आज $amount';
  }

  @override
  String get moreTileSettings => 'दुकान, पैसा, प्रिंट';

  @override
  String get voiceTitle => 'आवाज़ में सूचना';

  @override
  String get voiceHear => 'आप सुनेंगे';

  @override
  String get voicePlay => 'सुनें';

  @override
  String get voiceNewJobs => 'नए काम';

  @override
  String get voiceDueReminders => 'डिलीवरी की याद';

  @override
  String get voiceBefore => 'कितनी देर पहले';

  @override
  String voiceMinutes(String n) {
    return '$n मिनट';
  }

  @override
  String get voiceSpeed => 'गति';

  @override
  String get voiceSlow => 'धीमी';

  @override
  String get voiceNormal => 'सामान्य';

  @override
  String get voiceFast => 'तेज़';

  @override
  String voiceJob(String number) {
    return 'काम $number';
  }

  @override
  String voiceNewJob(String number) {
    return 'नया काम $number';
  }

  @override
  String voiceDueIn(String n) {
    return '$n मिनट में डिलीवरी';
  }

  @override
  String get voiceDueInOne => '1 मिनट में डिलीवरी';

  @override
  String voiceMissing(String language) {
    return 'इस फ़ोन में अभी $language आवाज़ नहीं है. उसे लें, फिर सुनें.';
  }

  @override
  String get voiceFailed => 'यह फ़ोन बोल नहीं सका. उसकी आवाज़ जाँचें.';

  @override
  String get voiceGet => 'आवाज़ लें';

  @override
  String get voiceLine =>
      'यह फ़ोन नए काम और जल्द देने वाले काम बोलकर बताता है.';

  @override
  String get voiceHelp =>
      'सिर्फ़ इस फ़ोन पर, और जब ऐप खुला हो. फ़ोन की आवाज़ बढ़ाएँ. नए काम वे मरम्मत हैं जो किसी और ने लीं या आपको दीं. डिलीवरी की याद आपके कामों की है; मालिक के लिए, बिना किसी को दिए कामों की भी. यह फ़ोन की अपनी आवाज़ है, इसलिए तमिल या हिंदी के लिए वह आवाज़ फ़ोन में चाहिए.';

  @override
  String get alarmTitle => 'मरम्मत अलार्म';

  @override
  String get alarmMinutesLeft => 'मिनट बाकी';

  @override
  String get alarmHoursLeft => 'घंटे बाकी';

  @override
  String get alarmNow => 'अभी';

  @override
  String get alarmNowDue => 'देने का समय';

  @override
  String get alarmMinutesLate => 'मिनट देर';

  @override
  String get alarmHoursLate => 'घंटे देर';

  @override
  String get alarmDaysLate => 'दिन देर';

  @override
  String get alarmJobsLate => 'काम देर से';

  @override
  String alarmLateCount(String n) {
    return '$n काम देर से हैं';
  }

  @override
  String alarmJobDue(String number, String when) {
    return '$number · $when तक';
  }

  @override
  String alarmDueAt(String device, String time) {
    return '$device: $time तक देना है';
  }

  @override
  String get alarmItIsReady => 'तैयार है';

  @override
  String get alarmTenMinutes => '10 मिनट';

  @override
  String get alarmCallCustomer => 'कॉल';

  @override
  String get alarmStop => 'आवाज़ बंद करें';

  @override
  String get alarmSeeThem => 'उन्हें देखें';

  @override
  String get alarmAgainSet => '10 मिनट में फिर बजेगा';

  @override
  String get alarmAgainFail => 'फ़ोन सेट नहीं कर सका. फिर कोशिश करें.';

  @override
  String get alarmDone => 'इस अलार्म के लिए अब कुछ बाकी नहीं.';

  @override
  String get notifFullOn => 'लॉक फ़ोन पर अलार्म पूरी स्क्रीन पर खुलता है';

  @override
  String get notifFullOff => 'फ़ोन अलार्म को पूरी स्क्रीन पर नहीं खुलने देता';

  @override
  String get notifFullButton => 'पूरी स्क्रीन की अनुमति दें';

  @override
  String dtlPhotoCount(String n) {
    return '$n फ़ोटो';
  }

  @override
  String get dtlImeiCopied => 'IMEI कॉपी हुआ';

  @override
  String get dtlCopyImei => 'IMEI कॉपी करें';

  @override
  String get stockKeptLong => 'ज़्यादा दिन';

  @override
  String get afterTitle => 'सेव करने के बाद';

  @override
  String get afterTabRepair => 'रिपेयर';

  @override
  String get afterTabBill => 'बिल';

  @override
  String get afterTabBought => 'खरीदा फ़ोन';

  @override
  String get afterTabBack => 'वापस दिया';

  @override
  String get afterAsk => 'मुझसे पूछें';

  @override
  String get afterAuto => 'अपने आप';

  @override
  String get afterOn => 'चालू';

  @override
  String get afterLink => 'मैसेज में स्टेटस लिंक';

  @override
  String get afterTerms => 'मैसेज में रिपेयर की शर्तें';

  @override
  String get afterLabel => 'लेबल प्रिंट करें';

  @override
  String get afterSeller => 'बेचने वाले को WhatsApp';

  @override
  String get afterLine => 'सेव करते ही ऐप क्या करे';

  @override
  String get afterHelp =>
      'बंद: सेव करने के बाद उसका बटन नहीं आएगा। उस रिपेयर, बिल या फ़ोन के पेज से आप फिर भी कर सकते हैं।\n\nमुझसे पूछें: सेव करने के बाद उसका बटन आएगा।\n\nअपने आप: बिना टैप के शुरू होगा। काग़ज़ के लिए फ़ोन का प्रिंट पेज खुलेगा। WhatsApp तैयार मैसेज के साथ खुलेगा, भेजें आपको दबाना है: WhatsApp किसी ऐप को अपने आप भेजने नहीं देता।\n\nवापस दिए रिपेयर का बिल \"वापस दिया\" के हिसाब से प्रिंट होगा। बाकी बिल \"बिल\" के हिसाब से।\n\nयह दुकान के हर फ़ोन के लिए है।';

  @override
  String get afterPrintPaper => 'घोषणा-पत्र प्रिंट करें?';

  @override
  String get voiceGettingReady => 'आवाज़ तैयार हो रही है…';

  @override
  String get voicePlaying => 'बज रहा है';

  @override
  String get dtlCopyNumber => 'नंबर कॉपी करें';

  @override
  String get dtlNumberCopied => 'नंबर कॉपी हो गया';

  @override
  String get stkTestPrint => 'टेस्ट प्रिंट';

  @override
  String get stkSizeTab => 'साइज़';

  @override
  String get taskThisWeek => 'इस हफ़्ते';

  @override
  String get taskAllDone => 'सब हो गया';

  @override
  String supplierBuys(String n) {
    return 'खरीदारी: $n';
  }

  @override
  String customersCountLine(String n) {
    return 'सूची में $n';
  }

  @override
  String get dueOver30 => '30 दिन से ज़्यादा';

  @override
  String get due8to30 => '8 से 30 दिन';

  @override
  String get dueUpTo7 => '7 दिन तक';

  @override
  String get customersNoName => 'बिना नाम';

  @override
  String outsidePeopleCount(int n) {
    return '$n लोग';
  }

  @override
  String enquiriesNotWon(String count) {
    return 'नहीं मिला $count';
  }

  @override
  String get enquiryNoDate => 'तारीख नहीं';

  @override
  String get staffJobsWord => 'खुली रिपेयर';

  @override
  String get staffRewardWord => 'देना बाकी इनाम';

  @override
  String get ratingsSaidTitle => 'उन्होंने क्या कहा';

  @override
  String labelsPrintedCount(String count) {
    return '$count छपे';
  }

  @override
  String get labelsPrintedTitle => 'छपे हुए';

  @override
  String get attInShopNow => 'अभी दुकान में';

  @override
  String attCountOf(String some, String all) {
    return '$all में से $some';
  }

  @override
  String get attPayDueTitle => 'इस महीने का बाकी वेतन';

  @override
  String get attAllPayslips => 'सभी वेतन पर्चियाँ';

  @override
  String get attStillIn => 'अभी अंदर';

  @override
  String get importPhoneTile => 'फ़ोन के संपर्क';

  @override
  String get importPhoneTileLine => 'इसी फ़ोन से चुनें';

  @override
  String get importFileTile => 'फ़ाइल से';

  @override
  String get importFileTileLine => 'CSV या VCF';

  @override
  String get importOrPasteList => 'या सूची पेस्ट करें';

  @override
  String get setWarEvery => 'हर रिपेयर पर';

  @override
  String get setWebOpens => 'आपके ग्राहक यह खोलते हैं';

  @override
  String get setRulesHead => 'नियम';

  @override
  String get setEveryMorning => 'हर सुबह';

  @override
  String get setTestHead => 'जाँच कर देखें';

  @override
  String setCallHave(String n, String all) {
    return '$all में से $n का नंबर है';
  }

  @override
  String setMemoryLine(String ram, String rom) {
    return '$ram RAM · $rom स्टोरेज';
  }

  @override
  String get newsTitle => 'नया क्या है';

  @override
  String newsUpdated(String day) {
    return 'अपडेट · $day';
  }

  @override
  String get newsRow => 'पिछले अपडेट में क्या आया';

  @override
  String get newsSizeT => 'एक ही अक्षर आकार';

  @override
  String get newsSizeS => 'हर पेज पर एक जैसा';

  @override
  String get newsPayT => 'कैश, UPI, कार्ड पर आइकन';

  @override
  String get newsPayS => 'और नीचे के नोट पर भी';

  @override
  String get newsPhotoT => 'Google फ़ोटो';

  @override
  String get newsPhotoS => 'अक्षर की जगह आपकी टीम';

  @override
  String get newsSetT => 'नए सेटिंग्स पेज';

  @override
  String get newsSetS => 'पढ़ने में आसान';

  @override
  String fitsModels(String models) {
    return '$models में लगता है';
  }

  @override
  String get newsFitsT => 'प्रोडक्ट किन फ़ोन में लगता है';

  @override
  String get newsFitsS => 'अब हर प्रोडक्ट कार्ड पर दिखता है.';

  @override
  String get newsFindT => 'प्रोडक्ट ढूँढना आसान';

  @override
  String get newsFindS => '\"sam a12\", \"rlm 5\" या ग़लत स्पेलिंग भी चलेगी.';

  @override
  String get chatOpen => 'कुछ भी पूछें या बताएँ';

  @override
  String get chatHello => 'बताएँ क्या आया, या दुकान के बारे में कुछ भी पूछें.';

  @override
  String get chatBuy => 'फ़ोन ख़रीदें';

  @override
  String get chatPhonesToday => 'आज आए मोबाइल';

  @override
  String get chatRepairsToday => 'आज की रिपेयर';

  @override
  String get chatFind => 'मोबाइल ढूँढें';

  @override
  String get chatHelp =>
      'जैसे किसी से कहते हैं वैसे कहें: \"Samsung A12 आ रहा है, 4GB 64GB, black\", \"Redmi Note 12 display broken, 1500\", \"tea 60 cash\"। जो कमी है मैं पूछूँगा, फॉर्म के ही नियमों से, और यहीं सेव करूँगा। बदलने के लिए \"change the IMEI\" कहें। आखिरी जवाब हटाने को \"undo\", रोकने को \"cancel\"।\n\n\"how much did we sell today?\", \"who owes money?\", \"how many mobiles in stock?\" पूछें। खोजने को \"find iPhone 13\", पेज खोलने को \"open customers\"।\n\nकुछ भी बाहर की सेवा को नहीं भेजा जाता।';

  @override
  String get chatNotClear => 'यह समझ नहीं आया.';

  @override
  String get chatNotKnown => 'यह समझ नहीं आया. मैं ये कर सकता हूँ:';

  @override
  String get chatGotIt => 'ठीक है.';

  @override
  String chatWas(String old) {
    return 'पहले $old';
  }

  @override
  String chatChange(String what) {
    return '$what बदलें';
  }

  @override
  String chatQAny(String what) {
    return '$what क्या है?';
  }

  @override
  String get chatQBrand => 'कौन सा ब्रांड है?';

  @override
  String get chatQModel => 'कौन सा मॉडल?';

  @override
  String get chatQRam => 'RAM कितनी है?';

  @override
  String get chatQRom => 'स्टोरेज कितना है?';

  @override
  String get chatQWorks => 'क्या यह चालू होकर काम करता है?';

  @override
  String get chatQColour => 'कौन सा रंग?';

  @override
  String get chatQImei => 'IMEI स्कैन करें या टाइप करें.';

  @override
  String get chatQSerial => 'सीरियल नंबर स्कैन करें या टाइप करें.';

  @override
  String get chatQBattery => 'बैटरी हेल्थ कितने % है?';

  @override
  String get chatQWarranty => 'वारंटी के कितने महीने बचे हैं?';

  @override
  String get chatQPhotos => 'अब मोबाइल की फ़ोटो. सामने की ज़रूरी है.';

  @override
  String get chatQPrice => 'कितने में ख़रीद रहे हैं?';

  @override
  String get chatQPaid => 'अभी कितना दिया?';

  @override
  String get chatQMethod => 'कैसे दिया?';

  @override
  String get chatQSell => 'कितने में बेचेंगे?';

  @override
  String get chatQSellerPhone => 'कौन बेच रहा है? उनका मोबाइल नंबर.';

  @override
  String get chatQSellerName => 'उनका नाम?';

  @override
  String get chatQId => 'उनका ID नंबर?';

  @override
  String get chatQSellerPhoto => 'बेचने वाले की फ़ोटो लें.';

  @override
  String get chatQIdPhotos => 'अब उनका ID कार्ड, दोनों तरफ़.';

  @override
  String get chatQBench => 'क्या इसे रिपेयर में भी भेजूँ?';

  @override
  String chatSoldFor(String amount) {
    return 'ऐसा ही $amount में बिका था.';
  }

  @override
  String get chatPaidAll => 'पूरा';

  @override
  String get chatPaidNone => 'अभी कुछ नहीं';

  @override
  String chatMean(String value) {
    return 'क्या आपका मतलब $value है?';
  }

  @override
  String chatMeanAs(String value, String what) {
    return '$value: क्या यह $what है?';
  }

  @override
  String chatOdd(String value) {
    return 'इस फ़ोन के लिए $value आम नहीं है. सही है?';
  }

  @override
  String chatLoss(String value) {
    return '$value आपकी ख़रीद से ज़्यादा नहीं है. सही है?';
  }

  @override
  String chatSamePerson(String name) {
    return 'क्या ये $name हैं? ये आपके ग्राहकों में हैं.';
  }

  @override
  String get chatSamePhone => 'यह फ़ोन पहले आया था. तब लिखा हुआ इस्तेमाल करूँ?';

  @override
  String get chatBadSize => 'किसी फ़ोन में यह साइज़ नहीं होता. कौन सा है?';

  @override
  String get chatBadPrice => 'क़ीमत 0 से ज़्यादा होनी चाहिए.';

  @override
  String get chatPaidOver => 'यह क़ीमत से ज़्यादा है.';

  @override
  String get chatBadImei => 'यह IMEI सही नहीं है. स्कैन करें या फिर टाइप करें.';

  @override
  String get chatStillHere => 'यह फ़ोन अभी आपके स्टॉक में है. IMEI जाँचें.';

  @override
  String get chatSameNumber => 'यह नंबर पहले से है. दूसरा बताएँ.';

  @override
  String get chatReady => 'सब हो गया. जाँचें, फिर साइन करके सेव करें.';

  @override
  String get chatOpenForm => 'साइन करके सेव करें';

  @override
  String chatSaved(String phone) {
    return 'सेव हो गया: $phone.';
  }

  @override
  String get chatPhotosDone => 'हो गया';

  @override
  String chatMonths(String n) {
    return '$n महीने';
  }

  @override
  String chatPhotosN(String n) {
    return '$n ली गईं';
  }

  @override
  String chatPhonesIn(String n) {
    return 'आज $n मोबाइल आए.';
  }

  @override
  String chatPhonesInY(String n) {
    return 'कल $n मोबाइल आए.';
  }

  @override
  String chatPhonesSold(String n) {
    return 'आज $n मोबाइल बिके.';
  }

  @override
  String chatPhonesSoldY(String n) {
    return 'कल $n मोबाइल बिके.';
  }

  @override
  String chatPaidSum(String amount) {
    return 'इनकी क़ीमत $amount.';
  }

  @override
  String get chatRepairsY => 'कल की रिपेयर';

  @override
  String get chatCameIn => 'आए';

  @override
  String get chatReadyNow => 'अभी तैयार';

  @override
  String get chatHandedOver => 'दिए गए';

  @override
  String chatFrom(String name) {
    return '$name से';
  }

  @override
  String get chatOpenMobiles => 'मोबाइल खोलें';

  @override
  String get chatOpenRepairs => 'रिपेयर खोलें';

  @override
  String get chatOpenSearch => 'सर्च में सब देखें';

  @override
  String get chatFindWhat => 'क्या ढूँढूँ?';

  @override
  String chatFound(String n, String what) {
    return '\"$what\" के $n मिले.';
  }

  @override
  String chatFoundNone(String what) {
    return '\"$what\" के लिए कुछ नहीं.';
  }

  @override
  String chatBuyThis(String what) {
    return 'यह ख़रीदें: $what';
  }

  @override
  String get chatIdCard => 'ID कार्ड';

  @override
  String get chatTitle => 'सहायक';

  @override
  String get chatWarranty => 'वारंटी';

  @override
  String get newsChatT => 'चैट से खरीद, रिपेयर और खर्च';

  @override
  String get newsChatS =>
      'फॉर्म में जो चाहिए वह असिस्टेंट पूछता है और खुद सेव करता है। गोल हरे बटन से खोलें।';

  @override
  String get tourChatT => 'सहायक से बात करें';

  @override
  String get tourChatB =>
      'क्या आया बताइए, यह फ़ॉर्म भर देगा; कुछ खोजने को भी कह सकते हैं।';

  @override
  String get chatRepair => 'रिपेयर लें';

  @override
  String get chatExpense => 'खर्च लिखें';

  @override
  String get chatMoneyToday => 'आज की बिक्री';

  @override
  String get chatWhoOwes => 'किसका बाकी है';

  @override
  String get chatStockNow => 'स्टॉक में मोबाइल';

  @override
  String get chatReadyList => 'देने को तैयार';

  @override
  String get chatWorkLeft => 'अधूरे रिपेयर';

  @override
  String get chatQIssues => 'इसमें क्या खराबी है?';

  @override
  String get chatQLock => 'क्या PIN या पासवर्ड है? टाइप करें।';

  @override
  String get chatQOnePhoto => 'अब मोबाइल की फोटो। एक ज़रूरी है।';

  @override
  String get chatQEstimate => 'ग्राहक को क्या कीमत बताई?';

  @override
  String chatUsual(String amount) {
    return 'पिछली बार $amount था।';
  }

  @override
  String get chatQAdvance => 'क्या एडवांस दिया? कितना?';

  @override
  String get chatQAdvanceHow => 'कैसे दिया?';

  @override
  String get chatQCard => 'डेबिट कार्ड या क्रेडिट कार्ड?';

  @override
  String get chatQReady => 'कब तैयार होगा?';

  @override
  String get chatQCustomer => 'ग्राहक का मोबाइल नंबर क्या है?';

  @override
  String get chatQCustomerName => 'ग्राहक का नाम क्या है?';

  @override
  String get chatQAmount => 'कितना खर्च हुआ?';

  @override
  String get chatQWhatFor => 'किस लिए?';

  @override
  String get chatQNote => 'कोई नोट लिखना है?';

  @override
  String get chatQIdNow =>
      'अब बेचने वाले की ID: नंबर टाइप करें, या दोनों तरफ की फोटो लें।';

  @override
  String get chatIdPhotosPick => 'ID की फोटो';

  @override
  String get chatNoId => 'बेचने वाले के पास ID नहीं';

  @override
  String get chatUnread => 'पढ़ा नहीं जा सकता';

  @override
  String get chatNoLock => 'लॉक नहीं है';

  @override
  String get chatNoAdvance => 'एडवांस नहीं';

  @override
  String get chatQSign => 'आखिर में, यह बेचने वाले को पढ़कर साइन लें।';

  @override
  String get chatNeedFront => 'सामने की फोटो ज़रूरी है। लेकर आगे बढ़ें।';

  @override
  String get chatNeedBoth => 'ID की दोनों तरफ चाहिए।';

  @override
  String get chatNeedPhoto => 'एक फोटो ज़रूरी है। लेकर आगे बढ़ें।';

  @override
  String get chatMust => 'यह ज़रूरी है।';

  @override
  String get chatCheckSave => 'सब आ गया। देखकर सेव करें।';

  @override
  String get chatSoFar => 'अब तक मेरे पास यह है।';

  @override
  String get chatSeeForm => 'फॉर्म खोलें';

  @override
  String get chatStopped => 'रोक दिया। ड्राफ्ट में रखा है।';

  @override
  String get chatThanks => 'खुशी हुई। आगे क्या?';

  @override
  String get chatWhich => 'इसे खरीद रहे हैं या रिपेयर के लिए है?';

  @override
  String chatOpening(String page) {
    return '$page खोल रहा हूँ।';
  }

  @override
  String chatLearned(String short, String full) {
    return 'सीख लिया: $short मतलब $full।';
  }

  @override
  String chatPhonesInR(String when, String n) {
    return 'आए मोबाइल, $when: $n।';
  }

  @override
  String chatPhonesSoldR(String when, String n) {
    return 'बिके मोबाइल, $when: $n।';
  }

  @override
  String chatRepairsR(String when) {
    return 'रिपेयर, $when';
  }

  @override
  String get chatWhenToday => 'आज';

  @override
  String get chatWhenYesterday => 'कल';

  @override
  String get chatWhenWeek => 'पिछले 7 दिन';

  @override
  String get chatWhenMonth => 'इस महीने';

  @override
  String chatSalesR(String when, String amount) {
    return 'बिक्री, $when: $amount।';
  }

  @override
  String chatProfitR(String when, String amount) {
    return 'मुनाफा, $when: $amount।';
  }

  @override
  String get chatMoneyCame => 'आया हुआ पैसा';

  @override
  String get chatMoneyWent => 'गया हुआ पैसा';

  @override
  String get chatOpenReports => 'रिपोर्ट खोलें';

  @override
  String get chatOpenDues => 'बाकी भुगतान खोलें';

  @override
  String chatOwing(String n, String amount) {
    return '$n लोगों पर कुल $amount बाकी है।';
  }

  @override
  String get chatOwesNone => 'किसी पर बाकी नहीं है।';

  @override
  String chatOwesThey(String name, String amount) {
    return '$name पर $amount बाकी है।';
  }

  @override
  String chatOwesNot(String name) {
    return '\"$name\" पर कुछ बाकी नहीं है।';
  }

  @override
  String chatStockN(String n) {
    return 'स्टॉक में मोबाइल: $n।';
  }

  @override
  String chatReadyN(String n) {
    return 'देने को तैयार: $n।';
  }

  @override
  String chatWorkN(String n) {
    return 'अधूरे रिपेयर: $n।';
  }

  @override
  String get chatSetTitle => 'सहायक';

  @override
  String get chatSetLine => 'इसके बटन, आपके छोटे शब्द और इसकी आवाज़।';

  @override
  String get chatSetHelp =>
      'बटन और आवाज़ सिर्फ इस फोन के लिए हैं। छोटे शब्द पूरी दुकान के लिए: Samsung के लिए \"sam\" लिखें और सहायक वैसे ही समझेगा। चैट में भी सिखा सकते हैं: \"sam means Samsung\" कहें। यह फोन की अपनी आवाज़ में बोलता है।';

  @override
  String get chatSetButtons => 'क्विक बटन';

  @override
  String get chatSetWords => 'आपके छोटे शब्द';

  @override
  String get chatSetAddWord => 'छोटा शब्द जोड़ें';

  @override
  String get chatSetShort => 'छोटा शब्द';

  @override
  String get chatSetFull => 'इसका मतलब';

  @override
  String get chatSetSpeak => 'जवाब बोलकर बताए';

  @override
  String get chatSpentSaved => 'खर्च सेव हो गया।';

  @override
  String get chatReadyBy => 'तैयार होने का दिन';

  @override
  String get chatCustomerPhone => 'ग्राहक का नंबर';

  @override
  String get chatCustomerName => 'ग्राहक का नाम';

  @override
  String get chatWhichOne => 'क्या इनमें से कोई है? या नंबर टाइप करें।';

  @override
  String get chatSaveNow => 'सेव करें';

  @override
  String get chatRememberWord => 'सिर्फ मैनेजर शब्द सिखा सकते हैं।';

  @override
  String get earSpeak => 'बोलें';

  @override
  String get earListening => 'सुन रहा हूँ…';

  @override
  String get earThinking => 'लिख रहा हूँ…';

  @override
  String get earFinish => 'मैंने बोल लिया';

  @override
  String get earNothing => 'कुछ सुनाई नहीं दिया। माइक दबाकर फोन के पास बोलें।';

  @override
  String get earNoMic =>
      'इस ऐप को माइक की अनुमति नहीं है। फोन की सेटिंग में अनुमति दें।';

  @override
  String get earFailed => 'सुनना नहीं हो पाया। फिर कोशिश करें, या टाइप करें।';

  @override
  String get earLanguages => 'जिन भाषाओं में मैं सुन सकता हूँ';

  @override
  String get earHelp =>
      'हर भाषा एक बार डाउनलोड होती है, फिर इंटरनेट नहीं चाहिए। आपकी बात इस फोन से बाहर नहीं जाती।';

  @override
  String earSize(String mb) {
    return '$mb एमबी';
  }

  @override
  String earUsed(String mb) {
    return '$mb एमबी, इसी में सुन रहा हूँ';
  }

  @override
  String earHave(String mb) {
    return '$mb एमबी, इसमें सुनने के लिए दबाएँ';
  }

  @override
  String earAsk(String language) {
    return '$language डाउनलोड करें?';
  }

  @override
  String earAskBody(String mb) {
    return 'यह बड़ी फाइल है: $mb एमबी। हो सके तो Wi-Fi इस्तेमाल करें। पहली बार बोलने पर शुरू होने में कुछ सेकंड लगते हैं।';
  }

  @override
  String get earDownload => 'डाउनलोड';

  @override
  String earGoing(String percent, String mb) {
    return '$mb एमबी का $percent%';
  }

  @override
  String earRemove(String language) {
    return '$language इस फोन से हटाएँ?';
  }

  @override
  String earRemoveBody(String mb) {
    return '$mb एमबी जगह खाली होगी। फिर से डाउनलोड कर सकते हैं।';
  }

  @override
  String get earNoNet =>
      'डाउनलोड रुक गया। इंटरनेट देखें और डाउनलोड दबाएँ: वहीं से आगे चलेगा।';

  @override
  String get earNoSpace => 'इस फोन में जगह कम है।';

  @override
  String get earBroken => 'फाइल पूरी नहीं आई। फिर से डाउनलोड दबाएँ।';
}
