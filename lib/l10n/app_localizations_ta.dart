// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'கடை மேலாளர்';

  @override
  String get navDashboard => 'முகப்பு';

  @override
  String get navCustomers => 'வாடிக்கையாளர்கள்';

  @override
  String get navSecondHand => 'பழைய மொபைல்கள்';

  @override
  String get navProducts => 'பொருட்கள்';

  @override
  String get navService => 'சர்வீஸ்';

  @override
  String get navSales => 'விற்பனை';

  @override
  String get navDuePayments => 'நிலுவைத் தொகை';

  @override
  String get navEnquiries => 'விசாரணைகள்';

  @override
  String get navScanner => 'ஸ்கேனர்';

  @override
  String get navLabels => 'லேபிள்கள்';

  @override
  String get navSettings => 'அமைப்புகள்';

  @override
  String get navReports => 'அறிக்கைகள்';

  @override
  String get navStaff => 'பணியாளர்கள்';

  @override
  String get navLogout => 'வெளியேறு';

  @override
  String get tabHome => 'முகப்பு';

  @override
  String get tabMobiles => 'மொபைல்';

  @override
  String get tabScan => 'ஸ்கேன்';

  @override
  String get tabMore => 'மேலும்';

  @override
  String get signInSubtitle => 'உங்கள் கடைக்குள் நுழையுங்கள்.';

  @override
  String get email => 'மின்னஞ்சல்';

  @override
  String get password => 'கடவுச்சொல்';

  @override
  String get signIn => 'உள்நுழை';

  @override
  String get signUp => 'பதிவு செய்';

  @override
  String get setUpNewShop =>
      'கணக்கை உருவாக்கு (புதிய கடை அல்லது அழைக்கப்பட்ட ஊழியர்)';

  @override
  String get forgottenPassword => 'கடவுச்சொல் மறந்துவிட்டதா';

  @override
  String get createShopTitle => 'உங்கள் கடையை அமைக்கவும்';

  @override
  String get shopName => 'கடையின் பெயர்';

  @override
  String get shopPhone => 'தொலைபேசி';

  @override
  String get shopAddress => 'முகவரி';

  @override
  String get shopGstin => 'GSTIN';

  @override
  String get createShop => 'கடையை உருவாக்கு';

  @override
  String get language => 'மொழி';

  @override
  String get languageHint =>
      'இந்தக் கடை பயன்படுத்தும் மொழி. இங்குள்ள அனைவரும் ஒரே மொழியைப் பார்ப்பார்கள்; பிறகு அமைப்புகளில் மாற்றலாம்.';

  @override
  String get languageSaved => 'மொழி சேமிக்கப்பட்டது';

  @override
  String get goodMorning => 'காலை வணக்கம்';

  @override
  String get goodAfternoon => 'மதிய வணக்கம்';

  @override
  String get goodEvening => 'மாலை வணக்கம்';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get overdueServiceOrders => 'தாமதமான சர்வீஸ் ஆர்டர்கள்';

  @override
  String get dateTomorrow => 'நாளை';

  @override
  String get dateYesterday => 'நேற்று';

  @override
  String get dateNextWeek => 'அடுத்த வாரம்';

  @override
  String dateInDays(int count) {
    return '$count நாளில்';
  }

  @override
  String dateDaysAgo(int count) {
    return '$count நாள் முன்';
  }

  @override
  String get navExpenses => 'செலவுகள்';

  @override
  String get expenseAgain => 'மீண்டும்? ஒரு தட்டில் நிரம்பும்';

  @override
  String get expenseNew => 'செலவு சேர்';

  @override
  String get expenseEdit => 'செலவு';

  @override
  String get expenseSaved => 'செலவு சேமிக்கப்பட்டது';

  @override
  String get expenseDeleteConfirm => 'இந்த செலவை நீக்கவா?';

  @override
  String get expenseOwnerOnly =>
      'சேமித்த செலவை உரிமையாளர் மட்டுமே மாற்றலாம் அல்லது நீக்கலாம்.';

  @override
  String get expenseNeedAmount =>
      'எவ்வளவு செலுத்தினீர்கள் என்று தட்டச்சு செய்யவும்';

  @override
  String get expenseNeedKind => 'எதற்காக என்று தேர்ந்தெடுக்கவும்';

  @override
  String get expenseWhatFor => 'எதற்காக';

  @override
  String get expensePaidHow => 'செலுத்திய முறை';

  @override
  String get expenseDay => 'நாள்';

  @override
  String get expenseNote => 'குறிப்பு';

  @override
  String get expenseNoteHint => 'எ.கா. சப்ளையரிடம் A54 டிஸ்ப்ளே';

  @override
  String get expenseCash => 'ரொக்கம்';

  @override
  String get expenseKindParts => 'உதிரி பாகங்கள்';

  @override
  String get expenseKindTea => 'டீ & சாப்பாடு';

  @override
  String get expenseKindRent => 'வாடகை';

  @override
  String get expenseKindPower => 'மின்சாரம்';

  @override
  String get expenseKindSalary => 'சம்பளம்';

  @override
  String get expenseKindTransport => 'போக்குவரத்து';

  @override
  String get expenseKindSupplies => 'கடை பொருட்கள்';

  @override
  String get expenseKindOther => 'மற்றவை';

  @override
  String get expensesCouldNotLoad => 'செலவுகளை ஏற்ற முடியவில்லை';

  @override
  String get loadingExpenses => 'செலவுகளை எடுக்கிறது…';

  @override
  String get expensesEmpty => 'இன்னும் செலவுகள் இல்லை';

  @override
  String get expensesEmptyDetail =>
      'கடை எதற்கு பணம் செலுத்துகிறது என்று எழுதுங்கள் — பாகங்கள், டீ, வாடகை — மீதி எவ்வளவு என்று அறிக்கைகள் காட்டும்.';

  @override
  String get expenseThisMonth => 'இந்த மாதம்';

  @override
  String expenseCashPart(String amount) {
    return '$amount ரொக்கமாக';
  }

  @override
  String get reportMoneyOut => 'வெளியே சென்ற பணம்';

  @override
  String get reportMoneyOutNone => 'இந்த காலத்தில் செலவுகள் இல்லை.';

  @override
  String get reportCashLeft => 'டிராயரில் மீதமுள்ள பணம்';

  @override
  String get reportCashLeftHint =>
      'வந்த பணம் முழுவதும், போன பணம் முழுவதும் கழித்தது.';

  @override
  String get reportAfterExpenses => 'போன பணத்திற்குப் பின் மீதம்';

  @override
  String get exportExpenses => 'செலவுகள், விரிதாளாக (CSV)';

  @override
  String homeSpentToday(String amount) {
    return 'இன்று செலவு $amount';
  }

  @override
  String get loadingShopDetails => 'கடை விவரங்களை எடுக்கிறது…';

  @override
  String get shopDetailsCouldNotLoad => 'கடை விவரங்களைத் திறக்க முடியவில்லை';

  @override
  String get shopDetailsNoAccount =>
      'இந்த போன் கடையின் கணக்குடன் இணைக்கப்படவில்லை. இணையத்துடன் வெளியேறி மீண்டும் உள்நுழையவும்.';

  @override
  String get shopDetailsNotFound => 'கடையின் பதிவு கிடைக்கவில்லை.';

  @override
  String get handOverCheck => 'போனைச் சோதிக்கவும்';

  @override
  String get handOverPay => 'அவர்கள் செலுத்துவது';

  @override
  String get handOverHowPaid => 'எப்படி செலுத்தினார்கள்';

  @override
  String get handOverToCollect => 'இப்போது வசூலிக்க வேண்டியது';

  @override
  String get handOverNeedPrice => 'கட்டணத்தை டைப் செய்யவும் (இலவசம் என்றால் 0)';

  @override
  String handOverChecksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்னும் $count சோதனைகள்',
      one: 'இன்னும் 1 சோதனை',
    );
    return '$_temp0';
  }

  @override
  String handOverAndCollect(String amount) {
    return 'ஒப்படை · $amount வசூல்';
  }

  @override
  String get handOverButton => 'போனை ஒப்படைக்கவும்';

  @override
  String get handOverCard => 'ஒப்படைப்பதற்கு முன்';

  @override
  String get saveAddAnotherPhone => 'சேமித்து இன்னொரு போன் சேர்';

  @override
  String savedAddAnother(String number) {
    return '$number சேமிக்கப்பட்டது — இப்போது அடுத்த போன்';
  }

  @override
  String visitAnotherPhoneFor(String name) {
    return '$name அவர்களின் இன்னொரு போன்';
  }

  @override
  String visitSameAs(String number) {
    return '$number உடன் ஒரே வருகை: அனைத்துக்கும் ஒரே வேலை அட்டை, ஒரே பில்';
  }

  @override
  String get visitPhones => 'இந்த வருகையின் போன்கள்';

  @override
  String get visitAddPhone => 'இன்னொரு போன் சேர்';

  @override
  String visitPhoneCount(int count) {
    return '$count போன்கள், ஒரே வேலை அட்டை, ஒரே பில்';
  }

  @override
  String get saveBuyAnotherFromSeller =>
      'சேமி, லேபிள் அச்சிடு & இவரிடம் இன்னொன்று வாங்கு';

  @override
  String get buyNextFromSeller => 'இப்போது இவரிடமிருந்து அடுத்த போன்';

  @override
  String buyAnotherFrom(String name) {
    return '$name அவர்களிடம் இன்னொரு போன்';
  }

  @override
  String get buyAnotherSameSeller =>
      'விற்பவர், அடையாளம், கையொப்பம் அப்படியே: அனைத்துக்கும் ஒரே உறுதிமொழி';

  @override
  String get boughtTogether => 'ஒன்றாக வாங்கியவை';

  @override
  String boughtTogetherCount(int count) {
    return 'இவரிடம் $count போன்கள், ஒரே உறுதிமொழி';
  }

  @override
  String get buyAnotherFromSeller => 'இவரிடம் இன்னொன்று வாங்கு';

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்கள்',
      one: '1 பில்',
    );
    return '$_temp0';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பொருட்கள்',
      one: '1 பொருள்',
    );
    return '$_temp0';
  }

  @override
  String get alreadyOnBill => 'ஏற்கனவே இந்த பில்லில் உள்ளது';

  @override
  String get allOnThisBill => 'அனைத்தும் ஏற்கனவே இந்த பில்லில் உள்ளன';

  @override
  String leftCount(int count) {
    return '$count மீதம்';
  }

  @override
  String onShelfCount(int count) {
    return 'அலமாரியில் $count';
  }

  @override
  String onlyLeftCount(int count) {
    return '$count மட்டுமே மீதம் — அவ்வளவுதான் உள்ளது';
  }

  @override
  String get quantityAtLeastOne => 'குறைந்தது 1';

  @override
  String walletHoldsOnly(String amount) {
    return 'அவர்களின் வாலட்டில் ₹$amount மட்டுமே';
  }

  @override
  String get splitSayHowMuch =>
      'ஒவ்வொரு வழியிலும் எவ்வளவு வந்தது என்று சொல்லவும்';

  @override
  String get downPaymentAtCounter => 'கவுண்டரில் முன்பணம்';

  @override
  String get downPaymentEmptyMeansNone =>
      'காலியாக இருந்தால் முன்பணம் இல்லை — நிதியாளர் முழுதும் செலுத்துவார்';

  @override
  String get downPaymentPaidBy => 'முன்பணம் செலுத்திய முறை';

  @override
  String get changeToGiveBack => 'திருப்பித் தர வேண்டிய சில்லறை';

  @override
  String draftTotal(String total) {
    return '₹$total · வரைவு, இன்னும் பணம் இல்லை';
  }

  @override
  String cancelledTotal(String total) {
    return '₹$total · ரத்து';
  }

  @override
  String otherMethods(int count) {
    return 'மற்ற $count';
  }

  @override
  String get billCancelledDone => 'பில் ரத்து செய்யப்பட்டது';

  @override
  String get billCancelKept => 'பில் ரத்து எனப் பதிவில் இருக்கும்.';

  @override
  String refundHow(String amount) {
    return '$amount செலுத்தப்பட்டது — எப்படித் திருப்பிக் கொடுத்தீர்கள்?';
  }

  @override
  String get refundToWallet => 'அவர்களின் வாலட்டில் வைக்கவும்';

  @override
  String get cancelNeedReason => 'காரணம் சொல்லவும் — அது பதிவில் இருக்கும்';

  @override
  String advanceWhatHappened(String amount) {
    return '$amount முன்பணம்';
  }

  @override
  String get advanceGivenBack => 'திருப்பிக் கொடுத்தது';

  @override
  String get advanceKeptAsFee => 'கட்டணமாக வைத்தது';

  @override
  String get returnNeedReason => 'காரணம் சொல்லவும் — அது பதிவில் இருக்கும்';

  @override
  String get changeGiveBack => 'திருப்பித் தர வேண்டியது';

  @override
  String enquiryMarkAs(String status) {
    return '$status எனக் குறிக்கவும்';
  }

  @override
  String get enquiryMarkAsBody =>
      'விசாரணை முடிந்து திறந்த பட்டியலிலிருந்து நீங்கும். மீண்டும் திறக்கலாம்.';

  @override
  String get makeABill => 'பில் போடவும்';

  @override
  String get stocktakeTypeCount =>
      'அலமாரியில் உள்ளதைத் தட்டச்சு செய்யவும் — காலியானால் 0';

  @override
  String get purchaseResumed => 'முடிக்காத வாங்குதலில் இருந்து தொடர்கிறது';

  @override
  String get startFresh => 'புதிதாகத் தொடங்கு';

  @override
  String get discardPurchaseTitle => 'இந்த வாங்குதலை நீக்கவா?';

  @override
  String get discardPurchaseBody =>
      'ஆறு படிகளிலும் தட்டச்சு செய்த அனைத்தும் போய்விடும்.';

  @override
  String get discardPurchaseYes => 'நீக்கு';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள்',
      one: '1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String get today => 'இன்று';

  @override
  String get completedBillsOnly => 'முடிந்த பில்கள் மட்டும்';

  @override
  String get quickActions => 'விரைவு செயல்கள்';

  @override
  String get newServiceOrder => 'புதிய சர்வீஸ் ஆர்டர்';

  @override
  String get newPurchase => 'புதிய கொள்முதல்';

  @override
  String get newSale => 'புதிய விற்பனை';

  @override
  String get tilePendingOrders => 'நிலுவை ஆர்டர்கள்';

  @override
  String get tileOverdue => 'தாமதம்';

  @override
  String get tileDueToday => 'இன்று ஒப்படைக்க';

  @override
  String get tileLowStock => 'குறைந்த இருப்பு';

  @override
  String get tileDuePayments => 'நிலுவைத் தொகை';

  @override
  String get tilePendingBills => 'முடிக்காத பில்கள்';

  @override
  String get tileOpenEnquiries => 'திறந்த விசாரணைகள்';

  @override
  String get tileCustomers => 'வாடிக்கையாளர்கள்';

  @override
  String get tileNewToday => 'இன்று புதிதாக';

  @override
  String get recentOrders => 'சமீபத்திய ஆர்டர்கள்';

  @override
  String get nothingTakenInYet => 'இன்னும் எதுவும் வரவில்லை';

  @override
  String get couldNotBeRead => 'படிக்க முடியவில்லை';

  @override
  String get cancel => 'ரத்து';

  @override
  String get save => 'சேமி';

  @override
  String get signUpSubtitle =>
      'ஒரு கடை உங்களை அழைத்ததா? அழைத்த மின்னஞ்சலைப் பயன்படுத்துங்கள், உடனே சேர்வீர்கள். இல்லையெனில் அடுத்து உங்கள் கடையை அமைப்பீர்கள்.';

  @override
  String get createAccount => 'கணக்கை உருவாக்கு';

  @override
  String get haveAccount => 'என்னிடம் ஏற்கனவே கணக்கு உள்ளது';

  @override
  String resetLinkSent(String email) {
    return '$email க்கு மீட்டமைப்பு இணைப்பு அனுப்பப்பட்டது';
  }

  @override
  String get customerBookFailed => 'வாடிக்கையாளர் பட்டியலை ஏற்ற முடியவில்லை';

  @override
  String get tryAgain => 'மீண்டும் முயற்சி';

  @override
  String get searchNameOrNumber => 'பெயர் அல்லது எண்';

  @override
  String get add => 'சேர்';

  @override
  String addNamed(String what) {
    return '$what சேர்';
  }

  @override
  String get noNameGiven => 'பெயர் இல்லை';

  @override
  String get nobodyInBookYet => 'இன்னும் யாரும் இல்லை';

  @override
  String noMatchFor(String query) {
    return '\"$query\" க்கு பொருத்தம் இல்லை';
  }

  @override
  String noCustomer(String id) {
    return 'வாடிக்கையாளர் $id இல்லை';
  }

  @override
  String get edit => 'திருத்து';

  @override
  String get details => 'விவரங்கள்';

  @override
  String get phoneNumber => 'தொலைபேசி எண்';

  @override
  String get secondNumber => 'இரண்டாவது எண்';

  @override
  String get name => 'பெயர்';

  @override
  String get address => 'முகவரி';

  @override
  String get notes => 'குறிப்புகள்';

  @override
  String get soldToTheShop => 'கடைக்கு விற்றவை';

  @override
  String get nothingYet => 'இன்னும் எதுவும் இல்லை.';

  @override
  String wallet(String amount) {
    return 'வாலட் ₹$amount';
  }

  @override
  String get addCredit => 'பணம் சேர்';

  @override
  String get spend => 'செலவு';

  @override
  String get noWalletMoves => 'வாலட் பரிவர்த்தனைகள் இல்லை.';

  @override
  String get addCreditToWallet => 'வாலட்டில் பணம் சேர்';

  @override
  String get spendFromWallet => 'வாலட்டிலிருந்து செலவு';

  @override
  String get amount => 'தொகை';

  @override
  String get whatItIsFor => 'எதற்காக';

  @override
  String get required => 'கட்டாயம்';

  @override
  String get apply => 'சரி';

  @override
  String walletIsNow(String amount) {
    return 'வாலட் இப்போது ₹$amount';
  }

  @override
  String get addACustomer => 'வாடிக்கையாளரைச் சேர்';

  @override
  String get discardThisDraft => 'இந்த வரைவை நீக்கு';

  @override
  String get howTheShopFindsThem => 'கடை அவர்களை மீண்டும் கண்டுபிடிக்கும் வழி';

  @override
  String get nameOptionalHelp =>
      'காலியாக விடலாம்: எண் மட்டுமே இருந்தாலும் வாடிக்கையாளர் தான்.';

  @override
  String savedNamed(String what) {
    return '$what சேமிக்கப்பட்டது';
  }

  @override
  String noSecondHandRecord(String id) {
    return 'பழைய மொபைல் பதிவு $id இல்லை.';
  }

  @override
  String get deletedLabelNote =>
      'நீக்கப்பட்ட பதிவின் லேபிளை ஸ்கேன் செய்தால் இங்கு வரும் — லேபிள் எண்ணைக் குறித்து வைப்பது நல்லது.';

  @override
  String gradeNamed(String grade) {
    return 'தரம் $grade';
  }

  @override
  String labelNamed(String number) {
    return 'லேபிள் $number';
  }

  @override
  String get device => 'சாதனம்';

  @override
  String get money => 'பணம்';

  @override
  String get repairs => 'பழுதுபார்ப்பு';

  @override
  String get condition => 'நிலை';

  @override
  String get seller => 'விற்றவர்';

  @override
  String get brand => 'பிராண்ட்';

  @override
  String get model => 'மாடல்';

  @override
  String get variant => 'வகை';

  @override
  String get colour => 'நிறம்';

  @override
  String get imei2 => 'IMEI 2';

  @override
  String get serial => 'சீரியல்';

  @override
  String get paidToSeller => 'விற்றவருக்குக் கொடுத்தது';

  @override
  String get otherCosts => 'பிற செலவுகள்';

  @override
  String get totalCost => 'மொத்தச் செலவு';

  @override
  String get asking => 'கேட்கும் விலை';

  @override
  String get expectedProfit => 'எதிர்பார்க்கும் லாபம்';

  @override
  String get realisedProfit => 'கிடைத்த லாபம்';

  @override
  String get notSoldYet => 'இன்னும் விற்கவில்லை';

  @override
  String get storedGrade => 'பதிவு செய்த தரம்';

  @override
  String get fromTheChecklist => 'சரிபார்ப்புப் பட்டியலின்படி';

  @override
  String get answered => 'பதிலளித்தவை';

  @override
  String outOf(String done, String total) {
    return '$total இல் $done';
  }

  @override
  String get setByHand => 'கையால் அமைக்கப்பட்டது';

  @override
  String get criticalFaultsOpen => 'முக்கியக் கோளாறுகள் உள்ளன';

  @override
  String get notGraded => 'தரம் இல்லை';

  @override
  String get idProof => 'அடையாளச் சான்று';

  @override
  String get notRecorded => 'பதிவு செய்யவில்லை';

  @override
  String get signed => 'கையொப்பம்';

  @override
  String get yes => 'ஆம்';

  @override
  String get no => 'இல்லை';

  @override
  String get backOnTheShelf => 'மீண்டும் விற்பனைக்கு';

  @override
  String get movedToTheBench => 'பழுதுபார்க்க அனுப்பப்பட்டது';

  @override
  String get repairFinished => 'பழுது முடிந்தது';

  @override
  String get sendToTheBench => 'பழுதுபார்க்க அனுப்பு';

  @override
  String get markSold => 'விற்றதாகக் குறி';

  @override
  String get assignAndPrintLabel => 'லேபிள் ஒதுக்கி அச்சிடு';

  @override
  String get takeInAHandset => 'மொபைலை வாங்கு';

  @override
  String get editPurchase => 'கொள்முதலைத் திருத்து';

  @override
  String get imeiAndSerial => 'IMEI & சீரியல்';

  @override
  String get pricing => 'விலை';

  @override
  String get repairAndRefurb => 'பழுது & புதுப்பித்தல்';

  @override
  String get addARepair => 'பழுதைச் சேர்';

  @override
  String get stillOnTheBench => 'பழுதுக்கு அனுப்பு';

  @override
  String get stillOnTheBenchHint =>
      'போனைச் சேமித்து, என்ன பழுது, யார் சரி செய்வார் எனக் கேட்கும். பழுதுகளில் ஒரு வேலையாகும்; பழுது முடிந்ததும் இருப்புக்குத் திரும்பும்.';

  @override
  String get conditionAndGrade => 'நிலை & தரம்';

  @override
  String get photos => 'புகைப்படங்கள்';

  @override
  String get frontView => 'முன் பக்கம்';

  @override
  String photoNumbered(String number) {
    return 'புகைப்படம் $number';
  }

  @override
  String get addTheFrontView => 'முன் பக்கப் படத்தைச் சேர்';

  @override
  String get addAPhoto => 'படத்தைச் சேர்';

  @override
  String get sellerSigned => 'விற்றவர் உறுதிமொழியில் கையொப்பமிட்டார்';

  @override
  String get sellerSignedHint =>
      'அச்சிட மட்டுமே தேவை — யாரும் கையொப்பமிடாத உறுதிமொழி ஆதாரம் போல் தோன்றும்.';

  @override
  String get saveAndPrint => 'சேமித்து அச்சிடு';

  @override
  String get repairDoneBeforeResale => 'விற்பனைக்கு முன் செய்த பழுது';

  @override
  String get whatWasDone => 'என்ன செய்யப்பட்டது';

  @override
  String get cost => 'செலவு';

  @override
  String get notGradedNothingAnswered =>
      'தரம் இல்லை — இன்னும் எதற்கும் பதில் இல்லை';

  @override
  String criticalNamed(String faults) {
    return 'முக்கியம்: $faults';
  }

  @override
  String get overrideLabel => 'கையால் மாற்று: ';

  @override
  String get criticalCapsGrade => 'முக்கியம் — தரத்தை வரம்பிடும்';

  @override
  String expectedProfitNamed(String amount) {
    return 'எதிர்பார்க்கும் லாபம் ₹$amount';
  }

  @override
  String get stockCouldNotBeLoaded => 'இருப்பை ஏற்ற முடியவில்லை';

  @override
  String get searchStock => 'மாடல், IMEI, லேபிள்';

  @override
  String askingTotal(String amount) {
    return 'கேட்கும் விலை ₹$amount';
  }

  @override
  String nothingInTab(String tab) {
    return '$tab இல் எதுவும் இல்லை';
  }

  @override
  String get takeAHandsetIn => 'கீழே உள்ள + மூலம் மொபைலை வாங்குங்கள்.';

  @override
  String get stockSearchCovers =>
      'தேடல் பிராண்ட், மாடல், IMEI, லேபிள் எண், விற்றவர் அனைத்தையும் பார்க்கும்.';

  @override
  String get takeIn => 'வாங்கு';

  @override
  String soldMade(String price, String profit) {
    return 'விற்றது ₹$price · லாபம் ₹$profit';
  }

  @override
  String askingCost(String asking, String cost) {
    return 'கேட்கும் ₹$asking · செலவு ₹$cost';
  }

  @override
  String declarationQueued(String what) {
    return '$what சேமிக்கப்பட்டது — உறுதிமொழி அச்சிட வரிசையில்';
  }

  @override
  String addedToShopLists(int count) {
    return 'கடைப் பட்டியல்களில் சேர்க்கப்பட்டது: $count புதிய மதிப்பு';
  }

  @override
  String noProduct(String id) {
    return 'பொருள் $id இல்லை.';
  }

  @override
  String get deletedShelfLabelNote =>
      'நீக்கப்பட்ட பொருளின் அலமாரி லேபிளை ஸ்கேன் செய்தால் இங்கு வரும் — லேபிள் எண்ணைக் குறித்து வைப்பது நல்லது.';

  @override
  String get outOfStockCannotSell =>
      'இருப்பு இல்லை — புதிதாக வரும் வரை விற்க முடியாது.';

  @override
  String atOrBelowReorder(String level) {
    return 'மறு ஆர்டர் அளவு $level ஐ எட்டிவிட்டது';
  }

  @override
  String historyDisagreesStock(String ledger, String count) {
    return 'வரலாறு $ledger ஆகக் கூடுகிறது, $count அல்ல. இந்தப் பதிவைப் பார்க்க வேண்டும்.';
  }

  @override
  String get whatItIs => 'இது என்ன';

  @override
  String get category => 'வகை';

  @override
  String get notCategorised => 'வகை இல்லை';

  @override
  String get supplier => 'சப்ளையர்';

  @override
  String get costPrice => 'வாங்கிய விலை';

  @override
  String get sellingPrice => 'விற்கும் விலை';

  @override
  String get printedMaximum => 'அச்சிட்ட அதிகபட்ச விலை';

  @override
  String get printedMaximumMrp => 'அச்சிட்ட அதிகபட்ச விலை (MRP)';

  @override
  String get profitPerUnit => 'ஒன்றுக்கு லாபம்';

  @override
  String profitPerUnitNamed(String amount) {
    return 'ஒன்றுக்கு லாபம் ₹$amount';
  }

  @override
  String get stockAtCost => 'இருப்பு வாங்கிய விலையில்';

  @override
  String get stockAtRetail => 'இருப்பு விற்கும் விலையில்';

  @override
  String get reordering => 'மறு ஆர்டர்';

  @override
  String get reorderLevel => 'மறு ஆர்டர் அளவு';

  @override
  String get noReorderLevelSet =>
      'அமைக்கவில்லை — இருப்பு தீர்ந்தால் மட்டுமே காட்டும்';

  @override
  String get suggestedOrder => 'பரிந்துரைக்கும் ஆர்டர்';

  @override
  String get stockHistory => 'இருப்பு வரலாறு';

  @override
  String get noStockHistory =>
      'இன்னும் எதுவும் இல்லை. முதல் டெலிவரியைப் பதிவு செய்தால் இருப்பு எங்கிருந்து வந்தது என வரலாறு சொல்லும்.';

  @override
  String get receive => 'வரவு';

  @override
  String get stockTake => 'இருப்பு எண்ணிக்கை';

  @override
  String get damaged => 'சேதம்';

  @override
  String reprintLabel(String number) {
    return 'லேபிள் $number மீண்டும் அச்சிடு';
  }

  @override
  String nowOnTheShelf(String count) {
    return 'இப்போது $count இருப்பு';
  }

  @override
  String savedReceiveStock(String what) {
    return '$what சேமிக்கப்பட்டது — எண்ணிக்கையை அதன் பக்கத்தில் வரவு வைத்து அமைக்கவும்';
  }

  @override
  String get addAProduct => 'பொருளைச் சேர்';

  @override
  String get editProduct => 'பொருளைத் திருத்து';

  @override
  String get whatTheCounterSearches => 'கவுண்டரில் தேடப்படும் பெயர்';

  @override
  String get variantFits => 'வகை (எந்த மாடலுக்கு, அளவு)';

  @override
  String get whenToReorder => 'எப்போது மறு ஆர்டர்';

  @override
  String get reorderLevelHelp =>
      'குறைந்த இருப்பு எச்சரிக்கை வேண்டாமெனில் காலியாக விடுங்கள்';

  @override
  String onTheShelfNow(String count) {
    return 'இப்போது இருப்பு: $count. இருப்பு பொருளின் பக்கத்தில், காரணத்துடன் மாற்றப்படும் — இந்தப் படிவத்தில் அல்ல.';
  }

  @override
  String get newProductStartsAtZero =>
      'புதிய பொருள் பூஜ்ஜியத்தில் தொடங்கும். முதல் டெலிவரி அதன் பக்கத்தில் பதிவாகும், அதனால் இருப்பு எங்கிருந்து வந்தது என்று வரலாறு சொல்லும்.';

  @override
  String get photo => 'புகைப்படம்';

  @override
  String get mainPhoto => 'முதன்மைப் படம்';

  @override
  String get addAnother => 'இன்னொன்றைச் சேர்';

  @override
  String get productsCouldNotBeLoaded => 'பொருட்களை ஏற்ற முடியவில்லை';

  @override
  String get searchProducts => 'பெயர், பிராண்ட், SKU';

  @override
  String costRetail(String cost, String retail) {
    return 'வாங்கியது ₹$cost · விற்பனை ₹$retail';
  }

  @override
  String get nothingOnTheListYet =>
      'இன்னும் பட்டியலில் எதுவும் இல்லை. கீழே உள்ள பொத்தானால் சேர்க்கவும்.';

  @override
  String reorderAt(String level) {
    return '$level இல் மறு ஆர்டர்';
  }

  @override
  String get noReorderLevel => 'மறு ஆர்டர் அளவு இல்லை';

  @override
  String get skuHelp => 'கடையின் சொந்தக் குறியீடு — கடை லேபிள் அல்ல';

  @override
  String noServiceOrder(String id) {
    return 'சர்வீஸ் ஆர்டர் $id இல்லை.';
  }

  @override
  String get deletedJobCardNote =>
      'நீக்கப்பட்ட ஆர்டரின் ஜாப் கார்டை ஸ்கேன் செய்தால் இங்கு வரும் — ஆர்டர் எண்ணைக் குறித்து வைப்பது நல்லது.';

  @override
  String get customer => 'வாடிக்கையாளர்';

  @override
  String get lock => 'பூட்டு';

  @override
  String get unlockWith => 'பூட்டைத் திறக்க';

  @override
  String get leftWithIt => 'உடன் கொடுத்தவை';

  @override
  String get nothingValue => 'எதுவும் இல்லை';

  @override
  String get complaints => 'புகார்கள்';

  @override
  String get estimateQuoted => 'சொன்ன மதிப்பீடு';

  @override
  String get rawMaterial => 'பொருட்கள்';

  @override
  String get outsideLabour => 'வெளி வேலை';

  @override
  String get costs => 'செலவுகள்';

  @override
  String get profitAtEstimate => 'மதிப்பீட்டின்படி லாபம்';

  @override
  String get charged => 'வசூலித்தது';

  @override
  String get notChargedYet => 'இன்னும் வசூலிக்கவில்லை';

  @override
  String get profitMade => 'கிடைத்த லாபம்';

  @override
  String get schedule => 'அட்டவணை';

  @override
  String get cameIn => 'வந்த நாள்';

  @override
  String get promised => 'சொன்ன நாள்';

  @override
  String get handedBack => 'திருப்பிக் கொடுத்தது';

  @override
  String get technician => 'டெக்னீஷியன்';

  @override
  String get nobodyYet => 'இன்னும் யாரும் இல்லை';

  @override
  String get notSet => 'அமைக்கவில்லை';

  @override
  String handedBackOn(String date) {
    return '$date அன்று திருப்பிக் கொடுக்கப்பட்டது. இதில் நிலுவை இல்லை.';
  }

  @override
  String get status => 'நிலை';

  @override
  String get completedIsNotHere =>
      'முடிந்தது என்பது யாருக்கும் இங்கு இல்லை — கீழே உள்ள சரிபார்ப்புப் பட்டியலை முடித்தால் மட்டுமே மொபைல் திரும்பும்.';

  @override
  String statusNamed(String status) {
    return 'நிலை: $status';
  }

  @override
  String get preDeliveryChecklist => 'ஒப்படைக்கும் முன் சரிபார்ப்பு';

  @override
  String get noChecklistConfigured =>
      'அமைப்புகளில் சரிபார்ப்புப் பட்டியல் இல்லை, எனவே ஒப்படைக்கும் முன் சரிபார்க்க எதுவும் இல்லை.';

  @override
  String savedJobCard(String what) {
    return '$what சேமிக்கப்பட்டது — ஜாப் கார்டு அச்சிட வரிசையில்';
  }

  @override
  String get takeInARepair => 'பழுதுக்கு வாங்கு';

  @override
  String editNamed(String what) {
    return '$what திருத்து';
  }

  @override
  String get findsWhoeverBeenHere => 'முன்பு வந்தவர்களைக் கண்டுபிடிக்கும்';

  @override
  String get patternAs => 'பேட்டர்ன், 1-2-3-6-9 போல';

  @override
  String get code => 'குறியீடு';

  @override
  String get leftWithTheDevice => 'மொபைலுடன் கொடுத்தவை';

  @override
  String get findAnIssue => 'கோளாறைத் தேட தட்டச்சு செய்யவும்';

  @override
  String get issuesAndComplaints => 'கோளாறுகள் & புகார்கள்';

  @override
  String get whatTheCustomerSaid => 'வாடிக்கையாளர் சொன்னது';

  @override
  String get estimateAndSchedule => 'மதிப்பீடு & அட்டவணை';

  @override
  String costsProfitNamed(String costs, String profit) {
    return 'செலவுகள் ₹$costs · மதிப்பீட்டின்படி லாபம் ₹$profit';
  }

  @override
  String get deviceCameIn => 'மொபைல் வந்த நாள்';

  @override
  String get promisedToCustomer => 'வாடிக்கையாளருக்குச் சொன்ன நாள்';

  @override
  String get nobodyOnThatNumber =>
      'அந்த எண்ணில் யாரும் இல்லை — ஆர்டரில் இங்கு எழுதிய எண்ணும் பெயரும் இருக்கும்.';

  @override
  String get serviceOrdersCouldNotLoad => 'சர்வீஸ் ஆர்டர்களை ஏற்ற முடியவில்லை';

  @override
  String get searchServiceOrders => 'வேலை எண், பெயர், போன் அல்லது IMEI';

  @override
  String get noComplaintRecorded => 'புகார் எதுவும் பதிவாகவில்லை';

  @override
  String get notSetTitle => 'அமைக்கவில்லை';

  @override
  String stockSummary(String count, String cost, String asking) {
    return '$count இருப்பு · செலவு ₹$cost · கேட்கும் ₹$asking';
  }

  @override
  String get nothingOutstanding => 'நிலுவை எதுவும் இல்லை';

  @override
  String get financedNotCountedHere =>
      'தவணை விற்பனைகள் இங்கு சேர்க்கப்படவில்லை — அந்த வாடிக்கையாளர்கள் கடைக்கு எதுவும் தர வேண்டியதில்லை.';

  @override
  String owedByCustomers(String total, int count) {
    return '$count வாடிக்கையாளரிடம் ₹$total நிலுவை';
  }

  @override
  String get financedNotHere =>
      'தவணை விற்பனைகள் இங்கு இல்லை: வாடிக்கையாளர் எதுவும் தர வேண்டியதில்லை, நிதி நிறுவனத்தின் தொகை வேறு கணக்கு.';

  @override
  String oldestDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'பழையது $days நாட்கள்',
      one: 'பழையது 1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String billedPaidMethod(String total, String paid, String method) {
    return '₹$total பில் · ₹$paid செலுத்தியது · $method';
  }

  @override
  String get openTheCustomer => 'வாடிக்கையாளரைத் திற';

  @override
  String noSale(String id) {
    return 'விற்பனை $id இல்லை';
  }

  @override
  String get draftNothingOffShelf =>
      'வரைவு — இருப்பிலிருந்து எதுவும் எடுக்கப்படவில்லை';

  @override
  String get completedStatus => 'முடிந்தது';

  @override
  String get cancelledStatus => 'ரத்து';

  @override
  String get draftStatus => 'வரைவு';

  @override
  String get doneStatus => 'முடிந்தது';

  @override
  String get items => 'பொருட்கள்';

  @override
  String get bill => 'பில்';

  @override
  String get gross => 'மொத்தம்';

  @override
  String get discount => 'தள்ளுபடி';

  @override
  String get total => 'மொத்தத் தொகை';

  @override
  String get paid => 'செலுத்தியது';

  @override
  String get fromTheWallet => 'வாலட்டிலிருந்து';

  @override
  String get customerOwes => 'வாடிக்கையாளர் தர வேண்டியது';

  @override
  String get balance => 'மீதி';

  @override
  String nothingFinancedThrough(String method) {
    return 'எதுவும் இல்லை — $method மூலம் தவணை';
  }

  @override
  String get finishThisBill => 'இந்தப் பில்லை முடி';

  @override
  String collectAmount(Object amount) {
    return '₹$amount வசூலி';
  }

  @override
  String get cancelThisBill => 'இந்தப் பில்லை ரத்து செய்';

  @override
  String get printInvoice => 'பில்லை அச்சிடு';

  @override
  String invoiceQueued(String number) {
    return 'பில் $number அச்சிட வரிசையில்';
  }

  @override
  String collectedStillOwed(String amount, String remaining) {
    return '₹$amount வசூலிக்கப்பட்டது — ₹$remaining நிலுவை';
  }

  @override
  String collectedSettled(String amount) {
    return '₹$amount வசூலிக்கப்பட்டது — முடிந்தது';
  }

  @override
  String get cancelledHandsetsBack =>
      'ரத்து செய்யப்பட்டது. மொபைல்களும் பொருட்களும் மீண்டும் இருப்பில்';

  @override
  String get draftCancelled => 'வரைவு ரத்து செய்யப்பட்டது';

  @override
  String get collectFromCustomer => 'வாடிக்கையாளரிடம் வசூலி';

  @override
  String owedPartPaymentsFine(String owed) {
    return '₹$owed நிலுவை — பகுதியாகச் செலுத்தலாம்';
  }

  @override
  String get collect => 'வசூலி';

  @override
  String get handsetsGoBack =>
      'இந்தப் பில்லில் உள்ள மொபைல்களும் பொருட்களும் மீண்டும் இருப்புக்குச் செல்லும். பில் ரத்து எனக் குறிக்கப்பட்டு வைக்கப்படும்.';

  @override
  String get nothingToPutBack =>
      'இருப்பிலிருந்து எதுவும் எடுக்கப்படவில்லை, எனவே திருப்பி வைக்க எதுவும் இல்லை.';

  @override
  String get why => 'ஏன்';

  @override
  String get goesOnTheRecord => 'பதிவில் சேரும்';

  @override
  String get keepIt => 'வேண்டாம்';

  @override
  String get keptAsDraft =>
      'வரைவாகச் சேமிக்கப்பட்டது — இருப்பிலிருந்து எதுவும் எடுக்கப்படவில்லை';

  @override
  String get newSaleTitle => 'புதிய விற்பனை';

  @override
  String get editBill => 'பில்லைத் திருத்து';

  @override
  String get closeWithoutSaving => 'சேமிக்காமல் மூடு';

  @override
  String get addFromStock => 'இருப்பிலிருந்து சேர்';

  @override
  String get addALine => 'வரியைச் சேர்';

  @override
  String get method => 'முறை';

  @override
  String get paidAtTheCounter => 'கவுண்டரில் செலுத்தியது';

  @override
  String get ofWhichFromWallet => 'வாலட்டிலிருந்தும்';

  @override
  String walletCovers(String balance, String covers) {
    return 'வாலட்டில் ₹$balance — இந்தப் பில்லில் ₹$covers ஈடுசெய்யும்';
  }

  @override
  String get billSummary => 'பில் சுருக்கம்';

  @override
  String get keepAsDraft => 'வரைவாக வை';

  @override
  String get completeSale => 'விற்பனையை முடி';

  @override
  String get nobodyOnThatNumberBill =>
      'அந்த எண்ணில் யாரும் இல்லை — பில்லில் இங்கு எழுதிய எண் இருக்கும்.';

  @override
  String get inStock => 'இருப்பில்';

  @override
  String get nothingSellable =>
      'பழைய மொபைல் இருப்பில் விற்கக்கூடியது எதுவும் இல்லை.';

  @override
  String get notSellable => 'விற்க முடியாதவை';

  @override
  String get salesCouldNotBeLoaded => 'விற்பனைகளை ஏற்ற முடியவில்லை';

  @override
  String get searchSales => 'பில், பெயர், IMEI';

  @override
  String get drafts => 'வரைவுகள்';

  @override
  String get all => 'அனைத்தும்';

  @override
  String owedByCustomersShort(String amount) {
    return 'வாடிக்கையாளர்களிடம் ₹$amount நிலுவை';
  }

  @override
  String get noBillsHereYet => 'இங்கு இன்னும் பில்கள் இல்லை';

  @override
  String financedOwesNothing(String total) {
    return '₹$total · தவணை, வாடிக்கையாளர் நிலுவை இல்லை';
  }

  @override
  String keptAsDraftItems(int count) {
    return 'வரைவாகச் சேமிக்கப்பட்டது — இருப்பிலிருந்து எதுவும் எடுக்கப்படவில்லை ($count பொருட்கள்)';
  }

  @override
  String billStillOwed(String balance) {
    return ', ₹$balance நிலுவை';
  }

  @override
  String get addAProductLine => 'பொருளைச் சேர்';

  @override
  String get payment => 'பணம் செலுத்துதல்';

  @override
  String noEnquiry(String id) {
    return 'விசாரணை $id இல்லை';
  }

  @override
  String get whoAsked => 'யார் கேட்டார்';

  @override
  String get takenBy => 'பதிவு செய்தவர்';

  @override
  String get whatTheyAsked => 'என்ன கேட்டார்கள்';

  @override
  String get about => 'எதைப் பற்றி';

  @override
  String get inTheirWords => 'அவர்கள் சொன்னபடி';

  @override
  String get theirBudget => 'அவர்கள் சொன்ன தொகை';

  @override
  String get theyDidNotSay => 'சொல்லவில்லை';

  @override
  String get quoted => 'சொன்ன விலை';

  @override
  String get notQuoted => 'விலை சொல்லவில்லை';

  @override
  String quotedAgainstBudget(String quoted, String budget) {
    return '₹$budget பட்ஜெட்டுக்கு ₹$quoted சொல்லப்பட்டது.';
  }

  @override
  String get followUp => 'பின்தொடர்தல்';

  @override
  String get askedOn => 'கேட்ட நாள்';

  @override
  String get ringBack => 'திரும்ப அழைக்க';

  @override
  String get dealtWith => 'முடிக்கப்பட்டது';

  @override
  String get whatItBecame => 'என்னவாக மாறியது';

  @override
  String get setAFollowUp => 'பின்தொடர தேதி வை';

  @override
  String get changeTheFollowUp => 'பின்தொடர் தேதியை மாற்று';

  @override
  String ringBackOn(String date) {
    return '$date அன்று திரும்ப அழைக்க';
  }

  @override
  String savedColon(String what) {
    return 'சேமிக்கப்பட்டது: $what';
  }

  @override
  String get recordAnEnquiry => 'விசாரணையைப் பதிவு செய்';

  @override
  String get editEnquiry => 'விசாரணையைத் திருத்து';

  @override
  String get pointIsRingingBack =>
      'இதைப் பதிவு செய்வதன் நோக்கமே திரும்ப அழைப்பதுதான்';

  @override
  String get inTheirWordsHelp =>
      'முடிந்தவரை அவர்கள் சொன்னபடியே — அதுதான் இந்தப் பதிவை பயனுள்ளதாக்கும்';

  @override
  String get brandIfNamed => 'பிராண்ட், சொல்லியிருந்தால்';

  @override
  String get modelIfNamed => 'மாடல், சொல்லியிருந்தால்';

  @override
  String get whatTheyWouldSpend => 'எவ்வளவு செலவிடுவதாகச் சொன்னார்கள்';

  @override
  String get leaveEmptyIfNotSaid => 'சொல்லவில்லை என்றால் காலியாக விடுங்கள்';

  @override
  String get whatTheyWereQuoted => 'அவர்களுக்குச் சொன்ன விலை';

  @override
  String get ringThemBackOn => 'திரும்ப அழைக்க வேண்டிய நாள்';

  @override
  String get notSetWillNotComeUp => 'அமைக்கவில்லை — இது தானாக மீண்டும் வராது';

  @override
  String get noFollowUpNeeded => 'பின்தொடர தேவையில்லை';

  @override
  String get enquiriesCouldNotLoad => 'விசாரணைகளை ஏற்ற முடியவில்லை';

  @override
  String get searchEnquiries => 'பெயர், எண், மொபைல்';

  @override
  String get record => 'பதிவு செய்';

  @override
  String get noFollowUpSet => 'பின்தொடர் தேதி இல்லை';

  @override
  String ringBackNamed(String when) {
    return '$when திரும்ப அழைக்க';
  }

  @override
  String get cameraNotWired =>
      'கேமரா ஸ்கேன் இன்னும் இணைக்கப்படவில்லை. எண்ணைத் தட்டச்சு செய்யுங்கள் — விதிகள் ஒன்றுதான்.';

  @override
  String get labelNumberOrImei => 'லேபிள் எண் அல்லது IMEI';

  @override
  String get labelIsFiveDigits =>
      'கடை லேபிள் ஐந்து இலக்கம்; IMEI பதினான்கு முதல் பதினாறு வரை';

  @override
  String get lookItUp => 'தேடு';

  @override
  String labelNotInRegistry(String number) {
    return 'லேபிள் $number பதிவேட்டில் இல்லை';
  }

  @override
  String get nothingPrintedUnder =>
      'அந்த எண்ணில் எதுவும் அச்சிடப்படவில்லை. ஸ்டிக்கரில் உள்ள எண்ணைச் சரிபார்க்கவும்.';

  @override
  String get openTheRegistry => 'பதிவேட்டைத் திற';

  @override
  String get notANumberShopUses => 'இந்தக் கடை பயன்படுத்தும் எண் அல்ல';

  @override
  String get nothingWasScanned => 'எதுவும் ஸ்கேன் செய்யப்படவில்லை.';

  @override
  String scannedNeither(String raw) {
    return '\"$raw\" ஸ்கேன் செய்யப்பட்டது. கடை லேபிள் ஐந்து இலக்கம், IMEI பதினான்கு முதல் பதினாறு — இது இரண்டும் அல்ல, பெட்டியின் பார்கோடாக இருக்கலாம்.';
  }

  @override
  String get noTitleOnLabel => 'லேபிளில் தலைப்பு இல்லை';

  @override
  String get changedSincePrinted =>
      'இந்த ஸ்டிக்கர் அச்சிட்டபின் மாறியவை — மேலே உள்ளவை தற்போதையவை.';

  @override
  String get printedByNewerBuild =>
      'இந்த லேபிளை இந்தப் பதிப்பு புரியாத வேறொரு பதிப்பு அச்சிட்டது, எனவே திறக்க இடம் இல்லை. மேலே உள்ளது அச்சிட்டதுதான்.';

  @override
  String get recordBehindLabelGone =>
      'இந்த லேபிளின் பதிவு இல்லை. மேலே உள்ளது அதில் அச்சிட்டதுதான்.';

  @override
  String get notInDeviceTable =>
      'சாதனப் பட்டியலில் இல்லை — பிராண்ட், மாடலைத் தட்டச்சு செய்ய வேண்டும்.';

  @override
  String looksLikeDevice(String device) {
    return '$device போல் தெரிகிறது. படிவம் அதனுடன் திறக்கும், மாற்றவும் முடியும்.';
  }

  @override
  String get factoryImeiNotLabel =>
      'அது தொழிற்சாலை IMEI, கடை லேபிள் அல்ல — நீளமே வித்தியாசத்தைச் சொல்லும்.';

  @override
  String get registryCouldNotLoad => 'லேபிள் பதிவேட்டை ஏற்ற முடியவில்லை';

  @override
  String get oneCounterExplainer =>
      'எண்கள் கடை முழுவதற்கும் ஒரே கவுண்டரிலிருந்து வரும், எனவே ஒரே நேரத்தில் இருவர் ஒதுக்கினாலும் ஒரே எண் கிடைக்காது. லேபிள்கள் 26001 இல் தொடங்கும்.';

  @override
  String get searchLabels => 'லேபிள் எண், பொருள்';

  @override
  String get nothingPrintedYet =>
      'இன்னும் எதுவும் அச்சிடப்படவில்லை. லேபிள் ஒரு பதிவிலிருந்து ஒதுக்கப்படும் — மொபைல் அல்லது பழுதைத் திறந்து அச்சிடுங்கள்.';

  @override
  String noLabelMatching(String query) {
    return '\"$query\" க்கு லேபிள் இல்லை';
  }

  @override
  String get unreadableKind => 'புரியாத வகை';

  @override
  String reprintedTimes(String count) {
    return '$count× மீண்டும் அச்சிடப்பட்டது';
  }

  @override
  String stickerOutOfDate(String fields) {
    return 'ஸ்டிக்கர் பழையது: $fields';
  }

  @override
  String get recordGoneShowingPrinted =>
      'பதிவு இல்லை — அச்சிட்டதைக் காட்டுகிறது';

  @override
  String get openTheRecord => 'பதிவைத் திற';

  @override
  String labelSentToPrinter(String number) {
    return 'லேபிள் $number அச்சுப்பொறிக்கு அனுப்பப்பட்டது';
  }

  @override
  String get nothingRegisteredUnder =>
      'அந்த எண்ணில் எதுவும் பதிவாகவில்லை. இது கடையின் ஸ்டிக்கர் எனில், கவுண்டரில் எண்ணைச் சொல்லுங்கள்.';

  @override
  String get whatThisIs => 'இது என்ன';

  @override
  String get price => 'விலை';

  @override
  String get someDetailsChanged =>
      'இந்த லேபிள் அச்சிட்டபின் சில விவரங்கள் மாறியுள்ளன. இங்கு காட்டுவது தற்போதையது.';

  @override
  String get shownAsRecorded =>
      'கடையில் தற்போது பதிவாகியுள்ளபடி காட்டப்படுகிறது.';

  @override
  String get askAtTheCounter =>
      'லேபிளில் அச்சிட்டது இதுதான். மேலும் விவரங்களுக்கு கவுண்டரில் கேளுங்கள்.';

  @override
  String openNothingClosed(String open) {
    return '$open திறந்துள்ளது · இன்னும் எதுவும் முடியவில்லை';
  }

  @override
  String changedSinceStickerFields(String fields) {
    return 'இந்த ஸ்டிக்கர் அச்சிட்டபின் மாறியவை: $fields. மேலே உள்ளவை தற்போதையவை.';
  }

  @override
  String get factoryImeiIntake =>
      'அது தொழிற்சாலை IMEI, கடை லேபிள் அல்ல — நீளமே வித்தியாசத்தைச் சொல்லும். புதிதாக வாங்கப் போகிறீர்களா?';

  @override
  String figuresAreShort(String areas) {
    return 'இந்த எண்கள் முழுமையல்ல: $areas படிக்க முடியவில்லை. இந்த அறிக்கையைப் பயன்படுத்த வேண்டாம்.';
  }

  @override
  String get activity => 'செயல்பாடு';

  @override
  String get billsCompleted => 'முடிந்த பில்கள்';

  @override
  String get billsCancelled => 'ரத்து செய்த பில்கள்';

  @override
  String get jobsTakenIn => 'வாங்கிய வேலைகள்';

  @override
  String get jobsCompleted => 'முடிந்த வேலைகள்';

  @override
  String get handsetsBought => 'வாங்கிய மொபைல்கள்';

  @override
  String get handsetsSold => 'விற்ற மொபைல்கள்';

  @override
  String get customersAdded => 'சேர்த்த வாடிக்கையாளர்கள்';

  @override
  String get howMarginMadeUp => 'மொபைல் லாபம் எப்படி வருகிறது';

  @override
  String soldForAmount(String amount) {
    return '₹$amount க்கு விற்றது';
  }

  @override
  String costPurchaseRepairs(String amount) {
    return 'செலவு ₹$amount — கொள்முதல், பழுது, பிற செலவுகள்';
  }

  @override
  String get nothingHappened => 'இந்தக் காலத்தில் எதுவும் நடக்கவில்லை.';

  @override
  String fromRecords(int count) {
    return '$count பதிவுகளிலிருந்து';
  }

  @override
  String get areaSales => 'விற்பனை';

  @override
  String get areaServiceOrders => 'சர்வீஸ் ஆர்டர்கள்';

  @override
  String get areaSecondHandStock => 'பழைய மொபைல் இருப்பு';

  @override
  String get areaCustomers => 'வாடிக்கையாளர்கள்';

  @override
  String get staffOffline =>
      'ஆஃப்லைனில் பணியாளர்களை நிர்வகிக்க முடியாது — இந்தப் பக்கம் கடையையே படித்து எழுதுகிறது.';

  @override
  String workingHere(String count) {
    return '$count பேர் வேலை செய்கிறார்கள்';
  }

  @override
  String get invited => 'அழைக்கப்பட்டவர்கள்';

  @override
  String get invite => 'அழை';

  @override
  String get nobodyWaitingToJoin => 'யாரும் சேரக் காத்திருக்கவில்லை';

  @override
  String claimedOnFirstSignIn(String role) {
    return '$role · இந்த மின்னஞ்சலுடன் அவர்கள் உள்நுழையும் வரை அல்லது கணக்கு உருவாக்கும் வரை காத்திருக்கிறது';
  }

  @override
  String get withdraw => 'திரும்பப் பெறு';

  @override
  String get inviteSomebody => 'ஒருவரை அழை';

  @override
  String get claimFirstSignIn =>
      'முதல் முறை உள்நுழையும்போது இது அவர்களுக்குக் கிடைக்கும்';

  @override
  String get send => 'அனுப்பு';

  @override
  String inviteSentTo(String email) {
    return 'சேமிக்கப்பட்டது. மின்னஞ்சல் அனுப்பப்படாது. $email உடன் ஆப்பைத் திறக்கச் சொல்லுங்கள்: புதியவர் என்றால் \"கணக்கை உருவாக்கு\", ஏற்கனவே கணக்கு இருந்தால் \"உள்நுழை\". வேறு கடையில் வேலை செய்பவர் அந்தக் கடையை விட்ட பிறகே இதில் சேர முடியும்.';
  }

  @override
  String get roleAdmin => 'நிர்வாகி';

  @override
  String get roleStaff => 'பணியாளர்';

  @override
  String get owner => 'உரிமையாளர்';

  @override
  String get you => 'நீங்கள்';

  @override
  String makeRole(String role) {
    return '$role ஆக்கு';
  }

  @override
  String get removeFromShop => 'கடையிலிருந்து நீக்கு';

  @override
  String get roleChanged => 'பங்கு மாற்றப்பட்டது';

  @override
  String removeNamed(String name) {
    return '$name ஐ நீக்கவா?';
  }

  @override
  String get loseAccessNow =>
      'அவர்களுக்கு உடனடியாக அணுகல் போய்விடும். அவர்கள் செய்த பதிவுகள் அப்படியே இருக்கும்.';

  @override
  String get keep => 'வைத்திரு';

  @override
  String get remove => 'நீக்கு';

  @override
  String get removed => 'நீக்கப்பட்டது';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String signedInAs(String email) {
    return '$email ஆக உள்நுழைந்துள்ளீர்கள்';
  }

  @override
  String get everythingBelongsToShop =>
      'இந்த ஆப் பதிவு செய்யும் அனைத்தும் — இருப்பு, வாடிக்கையாளர்கள், விற்பனை, பழுது — உங்கள் கடைக்கே சொந்தம், நீங்களும் நீங்கள் சேர்க்கும் பணியாளர்களும் மட்டுமே பார்க்க முடியும்.';

  @override
  String get goesOnEveryBill => 'ஒவ்வொரு பில்லிலும் ஜாப் கார்டிலும் வரும்';

  @override
  String get gstinOptional =>
      'இருந்தால் பில்லில் அச்சிடப்படும். காலியாக விடலாம்.';

  @override
  String get createTheShop => 'கடையை உருவாக்கு';

  @override
  String get changeLaterInSettings =>
      'இதையெல்லாம் பிறகு அமைப்புகளில் மாற்றலாம், பணியாளர்களை மின்னஞ்சல் மூலம் சேர்க்கலாம்.';

  @override
  String get settingsCouldNotLoad => 'அமைப்புகளை ஏற்ற முடியவில்லை';

  @override
  String get listsGrowThemselves => 'இந்தப் பட்டியல்கள் தாமாக வளரும்';

  @override
  String get listsGrowExplainer =>
      'படிவத்தில் தட்டச்சு செய்த புதிய மதிப்பு பட்டியலில் சேரும், அடுத்தவர் அதைப் பட்டியலில் காண்பார். இந்தப் பக்கம் ஒழுங்குபடுத்தத்தான் — தேவையில்லாததை நீக்கவோ, தவறாகச் சேர்ந்ததைச் சரிசெய்யவோ.';

  @override
  String get emptyWillStartAgain =>
      'காலி. படிவத்தில் அடுத்து தட்டச்சு செய்யும் மதிப்பு மீண்டும் தொடங்கும்.';

  @override
  String addToList(String list) {
    return '$list இல் சேர்';
  }

  @override
  String addedValue(String value) {
    return '\"$value\" சேர்க்கப்பட்டது';
  }

  @override
  String removeValue(String value) {
    return '\"$value\" ஐ நீக்கவா?';
  }

  @override
  String get stopsBeingOffered =>
      'இது படிவங்களில் காட்டப்படாது. ஏற்கனவே அதைப் பயன்படுத்தும் பதிவுகள் மாறாது.';

  @override
  String removedValue(String value) {
    return '\"$value\" நீக்கப்பட்டது';
  }

  @override
  String get modelsByBrand => 'மாடல்கள், பிராண்ட் வாரியாக';

  @override
  String get noBrandsYet => 'இன்னும் பிராண்டுகள் இல்லை.';

  @override
  String get noModelsUnderBrand =>
      'இன்னும் இல்லை. இந்தப் பிராண்டில் அடுத்து தட்டச்சு செய்யும் மாடல் இங்கு வரும்.';

  @override
  String removedModelFrom(String model, String brand) {
    return '$brand இலிருந்து \"$model\" நீக்கப்பட்டது';
  }

  @override
  String addModelUnder(String brand) {
    return '$brand இல் மாடலைச் சேர்';
  }

  @override
  String addedUnderBrand(String value, String brand) {
    return '$brand இல் \"$value\" சேர்க்கப்பட்டது';
  }

  @override
  String get checklistHint =>
      'பழுது திரும்பக் கொடுக்கும் முன் ஒவ்வொன்றையும் சரிபார்க்க வேண்டும். வரிசை என்பது மொபைலைச் சரிபார்க்கும் வரிசை.';

  @override
  String get checklistEmpty =>
      'காலி, எனவே சரிபார்க்க எதுவும் இல்லை, எந்தப் பழுதையும் திருப்பிக் கொடுக்கலாம்.';

  @override
  String get signedOut => 'வெளியேறிவிட்டீர்கள்';

  @override
  String get notFound => 'கிடைக்கவில்லை';

  @override
  String noScreenFor(String uri) {
    return '$uri க்கு திரை இல்லை';
  }

  @override
  String get labelTitle => 'லேபிள்';

  @override
  String get modelsOfferedHint =>
      'பிராண்ட் தேர்ந்தெடுத்ததும் வாங்கும் படிவத்தில் காட்டப்படும் — அந்தப் பிராண்டின் மாடல்கள் மட்டும்.';

  @override
  String modelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாடல்கள்',
      one: '1 மாடல்',
    );
    return '$_temp0';
  }

  @override
  String get checklistEmptyCharged =>
      'காலி, எனவே சரிபார்க்க எதுவும் இல்லை; கட்டணம் வசூலித்ததும் எந்தப் பழுதையும் திருப்பிக் கொடுக்கலாம்.';

  @override
  String alreadyOnTheList(String value) {
    return '\"$value\" ஏற்கனவே பட்டியலில் உள்ளது';
  }

  @override
  String alreadyUnderBrand(String value, String brand) {
    return '$brand இல் \"$value\" ஏற்கனவே உள்ளது';
  }

  @override
  String get stateInStock => 'இருப்பில்';

  @override
  String get stateBeingRepaired => 'பழுதுபார்ப்பில்';

  @override
  String get stateSold => 'விற்கப்பட்டது';

  @override
  String get tabRepairing => 'பழுதுபார்ப்பில்';

  @override
  String get tabToOrder => 'ஆர்டர் செய்ய';

  @override
  String get tabOutOfStock => 'இருப்பு இல்லை';

  @override
  String get levelLow => 'குறைவு';

  @override
  String get tabOpen => 'திறந்துள்ளது';

  @override
  String get tabDueToday => 'இன்று ஒப்படைக்க';

  @override
  String get tabOverdue => 'தாமதம்';

  @override
  String get statusReceived => 'வாங்கப்பட்டது';

  @override
  String get statusInProgress => 'வேலையில்';

  @override
  String get statusPartsAwaiting => 'பாகங்களுக்குக் காத்திருப்பு';

  @override
  String get statusAwaitingApproval => 'வாடிக்கையாளர் ஒப்புதலுக்காக';

  @override
  String get statusCompleted => 'முடிந்தது';

  @override
  String get statusReturned => 'திரும்ப வந்தது';

  @override
  String get tabDueTodayLower => 'இன்று';

  @override
  String get tabWon => 'வெற்றி';

  @override
  String get kindProduct => 'பொருள்';

  @override
  String get kindSecondHand => 'பழைய மொபைல்';

  @override
  String get kindServiceOrder => 'சர்வீஸ் ஆர்டர்';

  @override
  String get kindSale => 'விற்பனை';

  @override
  String get optionBrands => 'பிராண்டுகள்';

  @override
  String get optionSuppliers => 'சப்ளையர்கள்';

  @override
  String get optionColours => 'நிறங்கள்';

  @override
  String get optionCategories => 'பொருள் வகைகள்';

  @override
  String get optionComplaintTypes => 'புகார் வகைகள்';

  @override
  String get optionAccessories => 'மொபைலுடன் கொடுக்கப்படுபவை';

  @override
  String get optionLockTypes => 'பூட்டு வகைகள்';

  @override
  String openTheKind(String kind) {
    return '$kind ஐத் திற';
  }

  @override
  String get yourName => 'உங்கள் பெயர்';

  @override
  String get continueLabel => 'தொடர்';

  @override
  String get moveUp => 'மேலே நகர்த்து';

  @override
  String get moveDown => 'கீழே நகர்த்து';

  @override
  String get labelPrinter => 'லேபிள் அச்சுப்பொறி';

  @override
  String get printServerAddress => 'அச்சு சர்வர் முகவரி';

  @override
  String get saveAddress => 'முகவரியைச் சேமி';

  @override
  String get howMany => 'எத்தனை';

  @override
  String get requiredGoesInHistory => 'அவசியம் — வரலாற்றில் சேரும்';

  @override
  String recordedCount(String count) {
    return 'பதிவில்: $count';
  }

  @override
  String get countedOnShelf => 'அலமாரியில் எண்ணியது';

  @override
  String get differenceGoesInHistory => 'வித்தியாசம் வரலாற்றில் சேரும்';

  @override
  String get correctIt => 'சரிசெய்';

  @override
  String get cancelTheBill => 'பில்லை ரத்து செய்';

  @override
  String get onTheShelf => 'அலமாரியில்';

  @override
  String get nothingInNewGoods => 'புதிய பொருட்கள் இருப்பில் எதுவும் இல்லை.';

  @override
  String get noneOnTheShelf => 'அலமாரியில் இல்லை';

  @override
  String get whatIsBeingCharged => 'எவ்வளவு வசூலிக்கப்படுகிறது?';

  @override
  String get finalPrice => 'இறுதி விலை';

  @override
  String get zeroIsAllowed => 'பூஜ்ஜியமும் சரி — இலவசப் பழுது ஒரு முடிவு';

  @override
  String get returnedWithoutRepair =>
      'பழுதுபார்க்காமல் திருப்பிக் கொடுக்கப்பட்டது';

  @override
  String get returnIt => 'திருப்பிக் கொடு';

  @override
  String get whatCameOfIt => 'என்ன ஆனது';

  @override
  String get whatDidThisBecome => 'இது என்னவாக மாறியது?';

  @override
  String get saleRepairOrNote => 'விற்பனை, பழுது அல்லது குறிப்பு';

  @override
  String get markWon => 'வெற்றி எனக் குறி';

  @override
  String get startARepair => 'பழுதைத் தொடங்கு';

  @override
  String get buyThisHandset => 'இந்த மொபைலை வாங்கு';

  @override
  String get scanInShop => 'இந்த மொபைல் உங்கள் கடையில் உள்ளது';

  @override
  String get scanOpenPhone => 'இந்த மொபைலைத் திற';

  @override
  String get scanHadBefore => 'இந்த மொபைல் முன்பு உங்கள் கடையில் இருந்தது';

  @override
  String get scanRepairsBefore => 'இந்த மொபைலின் பழுதுபார்ப்புகள்';

  @override
  String get scanNotInShop => 'இந்த மொபைல் உங்கள் கடையில் இல்லை.';

  @override
  String get scanProductFound => 'இந்தப் பொருள் உங்கள் கடையில் உள்ளது';

  @override
  String get scanOpenProduct => 'இந்தப் பொருளைத் திற';

  @override
  String get printDeclaration => 'உறுதிமொழியை அச்சிடு';

  @override
  String get whatDidItGoOutAt => 'எவ்வளவுக்கு விற்றது?';

  @override
  String get soldPrice => 'விற்ற விலை';

  @override
  String get whatItIsLine => 'இது என்ன';

  @override
  String get priceLabel => 'விலை';

  @override
  String get quantity => 'எண்ணிக்கை';

  @override
  String get handThePhoneBack => 'மொபைலைத் திருப்பிக் கொடு';

  @override
  String get buyThisPhone => 'இந்த போனை வாங்கு';

  @override
  String get buyPhoneCloseFirst =>
      'முதலில் இந்தப் பழுதை முடிக்கவும்: போனைத் திருப்பிக் கொடுக்கவும், அல்லது பழுதுபார்க்காமல் திருப்பியதாகக் குறிக்கவும், அதன் பில் முடியட்டும். பிறகு போனை வாங்கவும்.';

  @override
  String get buyPhoneAlreadyInStock =>
      'இந்த போன் ஏற்கனவே உங்கள் ஸ்டாக்கில் உள்ளது';

  @override
  String boughtFromRepair(String ref) {
    return 'பழுது வேலை $ref இலிருந்து வாங்கப்பட்டது';
  }

  @override
  String boughtFromRepairFor(String ref, String faults) {
    return 'பழுது வேலை $ref இலிருந்து வாங்கப்பட்டது. வந்த காரணம்: $faults';
  }

  @override
  String get returnedUnrepaired => 'பழுதுபார்க்காமல் திருப்பியது';

  @override
  String chargingAmount(String amount) {
    return '₹$amount வசூலிக்கப்படுகிறது';
  }

  @override
  String get returnedToCustomer =>
      'வாடிக்கையாளரிடம் திருப்பிக் கொடுக்கப்பட்டது';

  @override
  String get helpWhatIsThis => 'இது என்ன?';

  @override
  String get helpGotIt => 'சரி, புரிந்தது';

  @override
  String get fieldVariant => 'சேமிப்பு / RAM';

  @override
  String get fieldAskingPrice => 'விற்கும் விலை';

  @override
  String get fieldSellerName => 'விற்றவர் பெயர்';

  @override
  String get fieldSellerPhone => 'விற்றவர் தொலைபேசி எண்';

  @override
  String get checkWorks => 'வேலை செய்கிறது';

  @override
  String get checklistTitle => 'ஒவ்வொரு பகுதியையும் சோதியுங்கள்';

  @override
  String get gradeTitle => 'தரம்';

  @override
  String get profitTitle => 'உங்கள் லாபம்';

  @override
  String get lossTitle => 'உங்களுக்கு நஷ்டம்';

  @override
  String get helpStockTabsTitle => 'நிறங்களின் பொருள்';

  @override
  String get helpBrand =>
      'போனைத் தயாரித்த நிறுவனம். உதாரணம்: Samsung, Vivo, Apple. போனின் பின்புறத்தில் எழுதியிருக்கும். விரைவாக நிரப்ப கீழே உள்ள பெயரைத் தொடுங்கள்.';

  @override
  String get helpModel =>
      'போனின் மாடல் பெயர். உதாரணம்: Galaxy A54, Y21. Settings > About phone-இல் பார்க்கலாம்.';

  @override
  String get helpColour =>
      'போனின் பின்பக்க நிறம். உதாரணம்: கருப்பு, நீலம். அலமாரியில் சரியான போனைக் கண்டுபிடிக்க உதவும்.';

  @override
  String get helpImei =>
      'இந்த ஒரு போனுக்கு மட்டுமே உரிய 15 இலக்க எண். போனில் *#06# டயல் செய்தால் தெரியும். பெட்டியிலிருந்து அல்ல, போனிலிருந்தே எடுங்கள் — பெட்டி வேறு போனுடையதாக இருக்கலாம். திருட்டு போன்களைக் கண்டுபிடிக்க காவல்துறை இந்த எண்ணைப் பயன்படுத்தும்.';

  @override
  String get helpImei2 =>
      'இரண்டு SIM உள்ள போன்களுக்கு இரண்டாவது IMEI இருக்கும். *#06# இரண்டையும் காட்டும். ஒன்று மட்டும் இருந்தால் காலியாக விடுங்கள்.';

  @override
  String get helpSerial =>
      'தயாரிப்பாளரின் சீரியல் எண், Settings > About phone-இல் இருக்கும். பெரும்பாலான போன்களுக்குத் தேவையில்லை — இருந்தால் நிரப்புங்கள்.';

  @override
  String get helpPaid =>
      'இந்த போனை விற்றவருக்கு நீங்கள் கொடுத்த பணம். உதாரணம்: 6000. எண்கள் மட்டும், ₹ குறி வேண்டாம்.';

  @override
  String get helpOtherCost =>
      'பழுது அல்லாத, இந்த போனுக்கு செலவான பிற பணம். உதாரணம்: எடுத்து வர ஆட்டோ கட்டணம், சுத்தம் செய்தல், புதிய கவர். இல்லையென்றால் காலியாக விடுங்கள்.';

  @override
  String get helpAsking =>
      'இந்த போனை நீங்கள் விற்க விரும்பும் விலை. மேலே உள்ள வளையம் உங்கள் லாபத்தை உடனே காட்டும்; சிவப்பு என்றால் இந்த விலையில் நஷ்டம். காலியாக விடலாம்: விலை வைக்கும் வரை போன் காத்திருக்கும், விற்க முடியாது.';

  @override
  String get helpProfit =>
      'விற்கும் விலையிலிருந்து எல்லா செலவையும் கழித்தது: கொடுத்த பணம், பழுது, பிற செலவுகள். பச்சை என்றால் லாபம், சிவப்பு என்றால் நஷ்டம்.';

  @override
  String get helpRepairs =>
      'இந்த போனை விற்கத் தயாராக்கச் செய்த வேலையும் அதன் செலவும். உதாரணம்: புதிய பேட்டரி ₹800. இது செலவில் சேர்க்கப்படும், அதனால் லாபம் சரியாக இருக்கும்.';

  @override
  String get helpBench =>
      'விற்கும் முன் போனுக்குப் பழுது தேவைப்பட்டால் இதை இயக்குங்கள். பழுது, தொழில்நுட்பர், நாளை உடனே தேர்வு செய்வீர்கள்; போனைச் சேமித்ததும் பழுதுகளில் தெரியும், பழுது முடிந்ததும் மீண்டும் கடையில் வரும்.';

  @override
  String get helpGrade =>
      'போன் எவ்வளவு நன்றாக உள்ளது என்பதற்கான எழுத்து. A: எல்லாம் வேலை செய்கிறது. B: 1 முதல் 3 வேலை செய்யவில்லை. C: 4 அல்லது அதற்கு மேல் வேலை செய்யவில்லை, அல்லது திரை மாற்றப்பட்டது / வெள்ளைப் புள்ளிகள். D: சேதம், வளைவு அல்லது iCloud பூட்டு. சோதனைகளிலிருந்து ஆப் கணக்கிடும் — நீங்களே தேர்ந்தெடுக்க ஒரு எழுத்தைத் தொடுங்கள்.';

  @override
  String get helpChecklist =>
      'எல்லாம் \'வேலை செய்கிறது\' என்றே தொடங்கும். பழுதானதற்கு மட்டும் \'வேலை செய்யவில்லை\' தொடுங்கள். \'திரை மாற்றப்பட்டது\' போன்ற கேள்விகளுக்கு உண்மையாக இருந்தால் மட்டும் \'ஆம்\' தொடுங்கள்.';

  @override
  String get helpPhotos =>
      'போனைப் புகைப்படம் எடுங்கள். முன்பக்கம் மட்டும் கட்டாயம். போன் திரும்பி வந்தால் மற்றவை உதவும்: வாங்கும்போது அது எந்த நிலையில் இருந்தது என்பதற்கு அவையே சான்று.';

  @override
  String get helpSellerName =>
      'இந்த போனை உங்களுக்கு விற்றவரின் முழுப் பெயர், அவரது அடையாள அட்டையில் உள்ளபடி.';

  @override
  String get helpSellerPhone =>
      'விற்றவரின் 10 இலக்க மொபைல் எண். பின்னர் இந்த போன் பற்றி காவல்துறை கேட்டால் தேவைப்படும்.';

  @override
  String get helpIdProof =>
      'விற்றவர் காட்டிய அடையாள அட்டை, அதன் கடைசி 4 இலக்கங்கள். உதாரணம்: Aadhaar 4412. போன் திருட்டுப் போனாக இருந்தால் இது கடையைப் பாதுகாக்கும்.';

  @override
  String get helpSigned =>
      'போன் தன்னுடையது, விற்க உரிமை உண்டு என்ற படிவத்தில் விற்றவர் கையெழுத்திட்ட பிறகு இயக்குங்கள். உறுதிமொழியை அச்சிட இது தேவை.';

  @override
  String get helpNotes =>
      'இந்த போன் பற்றி நினைவில் வைக்க வேண்டிய வேறு ஏதேனும். உதாரணம்: கேமராவில் சிறு கீறல், சார்ஜருடன் வருகிறது.';

  @override
  String get helpSearchStock =>
      'போன் பற்றி உங்களுக்குத் தெரிந்த எதையும் தட்டச்சு செய்யுங்கள் — பிராண்ட், மாடல், IMEI எண், லேபிள் எண் அல்லது விற்றவர் பெயர் — பொருந்தும் போன்கள் மட்டும் காட்டப்படும்.';

  @override
  String get helpStockTabs =>
      'பச்சை = கடையில் உள்ளது. போனில் ஆரஞ்சு லேபிள் = பழுதுபார்ப்பில் உள்ளது. நீண்ட நாள் = 30 நாள் அல்லது அதற்கு மேல் கடையில் உள்ளது. அந்த போன்களை மட்டும் பார்க்க ஒரு பெட்டியைத் தொடுங்கள்.';

  @override
  String get chkFrontCamera => 'முன் கேமரா (தூசி இல்லை)';

  @override
  String get chkRearCamera => 'பின் கேமரா (தூசி இல்லை)';

  @override
  String get chkFingerprint => 'கைரேகை சென்சார்';

  @override
  String get chkBatteryHealth => 'பேட்டரி ஆரோக்கியம் %';

  @override
  String get newToShopList =>
      'புதியது — சேமிக்கும்போது உங்கள் கடைப் பட்டியலில் சேர்க்கப்படும்';

  @override
  String get pickBrandFirst =>
      'மாடல்களைப் பார்க்க முதலில் பிராண்டைத் தேர்ந்தெடுங்கள்';

  @override
  String exampleHint(String example) {
    return 'உதா: $example';
  }

  @override
  String wizStepOf(String n, String total) {
    return 'படி $n / $total';
  }

  @override
  String get wizPhoto => 'படம்';

  @override
  String get wizPhone => 'போன்';

  @override
  String get wizMoney => 'பணம்';

  @override
  String get wizPhotoTitle => 'போனைப் புகைப்படம் எடுங்கள்';

  @override
  String get wizPhotoHint =>
      'போனின் முன்பக்கம், திரை ஒளிர்ந்த நிலையில் — எப்படி இருக்கிறது என்று யாரும் பார்க்கலாம்.';

  @override
  String get wizPhoneTitle => 'இது எந்த போன்?';

  @override
  String get wizMoneyTitle => 'எவ்வளவு பணம்?';

  @override
  String get wizSellerTitle => 'உங்களுக்கு யார் விற்றார்?';

  @override
  String get wizNext => 'அடுத்து';

  @override
  String get wizBack => 'பின்';

  @override
  String get wizMoreDetails => 'மேலும் விவரங்கள் சேர்க்க';

  @override
  String get wizHideDetails => 'கூடுதல் விவரங்களை மறை';

  @override
  String get optionRam => 'RAM நினைவகம்';

  @override
  String get optionExpenseKinds => 'செலவு வகைகள்';

  @override
  String get optionRom => 'சேமிப்பகம் (ROM)';

  @override
  String get chkDisplayClarity => 'திரை தெளிவு';

  @override
  String get chkWhiteSpots => 'திரையில் வெள்ளைப் புள்ளிகள்';

  @override
  String get chkDisplayReplaced => 'திரை மாற்றப்பட்டது';

  @override
  String get chkPhysicalDamage => 'உடல் சேதம் / வளைவு';

  @override
  String get chkFaceTouchId => 'முக அடையாளம் / கைரேகை (Face ID / Touch ID)';

  @override
  String get chkIcloudLock => 'iCloud பூட்டு சோதனை';

  @override
  String get chkTrueTone => 'True Tone திரை';

  @override
  String get chkEarpiece => 'இயர்பீஸ் ஸ்பீக்கர்';

  @override
  String get chkLoudspeaker => 'ஒலிபெருக்கி';

  @override
  String get chkMicrophone => 'மைக்ரோஃபோன்';

  @override
  String get chkMobileData => 'மொபைல் டேட்டா';

  @override
  String get chkBluetooth => 'ப்ளூடூத்';

  @override
  String get chkWifi => 'வைஃபை';

  @override
  String get chkPowerButton => 'பவர் பட்டன்';

  @override
  String get chkVolumeButtons => 'வால்யூம் பட்டன்கள்';

  @override
  String get chkMuteSwitch => 'மியூட் சுவிட்ச்';

  @override
  String get chkLightningPort => 'சார்ஜிங் போர்ட் (Lightning / USB-C)';

  @override
  String get chkSimSlot => 'சிம் ஸ்லாட்';

  @override
  String get chkFlashlight => 'டார்ச் லைட்';

  @override
  String get chkFaceUnlock => 'முக அன்லாக்';

  @override
  String get chkChargingPort => 'சார்ஜிங் போர்ட்';

  @override
  String get chkSimSlot1 => 'சிம் ஸ்லாட் 1';

  @override
  String get chkSimSlot2 => 'சிம் ஸ்லாட் 2';

  @override
  String get chkSdCardSlot => 'மெமரி கார்டு ஸ்லாட்';

  @override
  String get chkProximitySensor => 'அருகாமை சென்சார்';

  @override
  String get catDisplay => 'திரை';

  @override
  String get catPhysical => 'உடல்';

  @override
  String get catSecurity => 'பாதுகாப்பு';

  @override
  String get catBattery => 'பேட்டரி';

  @override
  String get catCamera => 'கேமரா';

  @override
  String get catAudio => 'ஒலி';

  @override
  String get catConnectivity => 'இணைப்பு';

  @override
  String get catSim => 'சிம் & கார்டு ஸ்லாட்கள்';

  @override
  String get checkNotWorking => 'வேலை செய்யவில்லை';

  @override
  String get answerYes => 'ஆம்';

  @override
  String get answerNo => 'இல்லை';

  @override
  String get checksCommon => 'எல்லா போன்களுக்குமான சோதனைகள்';

  @override
  String get checksIphone => 'iPhone சோதனைகள்';

  @override
  String get checksAndroid => 'Android சோதனைகள்';

  @override
  String get gradeAuto => 'சோதனைகளிலிருந்து கணக்கிடப்பட்டது';

  @override
  String get gradeManual => 'கையால் தேர்ந்தெடுக்கப்பட்டது';

  @override
  String faultsFound(String list) {
    return 'பழுதுகள்: $list';
  }

  @override
  String get noFaults => 'பழுது எதுவும் இல்லை';

  @override
  String get warrantyExpiry => 'உத்தரவாதம் முடியும் தேதி';

  @override
  String get accessoriesIncluded => 'உடன் வரும் பொருட்கள்';

  @override
  String get describeWear => 'என்ன தேய்மானம் உள்ளது?';

  @override
  String get describeCondition => 'அதன் நிலையை விவரியுங்கள்';

  @override
  String get describeDamage => 'சேதத்தை விவரியுங்கள்';

  @override
  String get notesFeatures => 'சிறப்பு அம்சங்கள் / குறிப்புகள்';

  @override
  String get purchaseDate => 'வாங்கிய தேதி';

  @override
  String get fieldSupplier => 'சப்ளையர் (நேரடி விற்பனை இல்லையெனில்)';

  @override
  String get sellerSearch => 'பெயர் அல்லது எண்';

  @override
  String get sellerCantFind => 'விற்றவரைக் காணவில்லையா?';

  @override
  String get addNewCustomer => 'புதிய வாடிக்கையாளரைச் சேர்';

  @override
  String get saveAndSelect => 'சேமித்து தேர்ந்தெடு';

  @override
  String get idTypeLabel => 'அடையாள வகை';

  @override
  String get idTypeShort => 'அட்டை வகை';

  @override
  String get idLicenceShort => 'உரிமம்';

  @override
  String get idNumberLabel => 'அடையாள எண்';

  @override
  String get fieldAltPhone => 'மற்றொரு தொலைபேசி எண்';

  @override
  String get changeSeller => 'மாற்று';

  @override
  String get photoSlotFront => 'முன்பக்கம்';

  @override
  String get photoSlotBack => 'பின்பக்கம்';

  @override
  String get photoSlotLeft => 'இடது பக்கம்';

  @override
  String get photoSlotRight => 'வலது பக்கம்';

  @override
  String get photoSlotTopBottom => 'மேல் / கீழ்';

  @override
  String get photoSlotExtra => 'கூடுதல்';

  @override
  String get idCardFront => 'அடையாள அட்டை — முன்';

  @override
  String get idCardBack => 'அடையாள அட்டை — பின்';

  @override
  String get idCardMore => 'இன்னொரு படம்';

  @override
  String get idCardPhotosTitle => 'அடையாள அட்டைப் படங்கள்';

  @override
  String get tapToAddPhoto => 'சேர்க்கத் தொடுங்கள்';

  @override
  String get wizCondition => 'நிலை';

  @override
  String get wizConditionTitle => 'அது எந்த நிலையில் உள்ளது?';

  @override
  String get wizPhotosTitle => 'போனைப் புகைப்படங்கள் எடுங்கள்';

  @override
  String get saveAndPrintLabel => 'சேமித்து லேபிள் அச்சிடு';

  @override
  String get checklistNeedsBrand =>
      'சோதனைகளைப் பார்க்க \'போன்\' படியில் பிராண்டைத் தேர்ந்தெடுங்கள்.';

  @override
  String labelPrinted(String number) {
    return 'சேமிக்கப்பட்டது — லேபிள் $number அச்சுக்கு அனுப்பப்பட்டது';
  }

  @override
  String get helpRam =>
      'போனில் எவ்வளவு RAM உள்ளது. Settings > About phone-இல் பார்க்கலாம். உதாரணம்: 6GB.';

  @override
  String get helpRom =>
      'போனில் எவ்வளவு சேமிப்பகம் உள்ளது. Settings > Storage-இல் பார்க்கலாம். உதாரணம்: 128GB. அதிக சேமிப்பகம் அதிக விலைக்கு விற்கும்.';

  @override
  String get helpPurchaseDate =>
      'இந்த போனை வாங்கிய நாள். இன்றைய தேதி ஏற்கனவே உள்ளது — வேறு நாளில் வாங்கியிருந்தால் மட்டும் மாற்றுங்கள்.';

  @override
  String get helpSupplier =>
      'டீலர் அல்லது வேறு கடையிடமிருந்து வாங்கியிருந்தால் மட்டும். வாடிக்கையாளர் விற்றிருந்தால் காலியாக விடுங்கள்.';

  @override
  String get helpSellerSearch =>
      'விற்றவரின் பெயர் அல்லது தொலைபேசி எண்ணைத் தட்டச்சு செய்யுங்கள். முன்பு கடைக்கு வந்திருந்தால் கீழே தோன்றுவார் — எல்லாவற்றையும் நிரப்பத் தொடுங்கள்.';

  @override
  String get helpAltPhone =>
      'முதல் எண் அணைக்கப்பட்டிருந்தால், விற்றவரின் இரண்டாவது எண்.';

  @override
  String get helpIdType =>
      'விற்றவர் காட்டிய அடையாள அட்டை — ஆதார், PAN, ஓட்டுநர் உரிமம் அல்லது வாக்காளர் அட்டை.';

  @override
  String get helpIdNumber => 'அந்த அடையாள அட்டையில் உள்ள எண்.';

  @override
  String get helpIdCardPhotos =>
      'விற்றவரின் அடையாள அட்டையின் முன், பின் படங்கள். பின்னர் காவல்துறை கேட்டால் யார் விற்றார் என்பதற்கு இவை சான்று.';

  @override
  String get helpGradeDetails =>
      'அடுத்தவர் மீண்டும் சோதிக்காமல் தெரிந்துகொள்ள, போனின் நிலை பற்றி சில வார்த்தைகள்.';

  @override
  String get helpSerialApple =>
      'Settings > General > About-இல் உள்ள சீரியல் எண். ஒவ்வொரு iPhone-க்கும் தேவை.';

  @override
  String get navTasks => 'பணிகள்';

  @override
  String get navMyTasks => 'என் பணிகள்';

  @override
  String get tasksCouldNotLoad => 'பணிகளை ஏற்ற முடியவில்லை';

  @override
  String get taskTabToDo => 'செய்ய வேண்டியவை';

  @override
  String get taskTabDone => 'முடிந்தவை';

  @override
  String get taskFreqDaily => 'தினமும்';

  @override
  String get taskFreqWeekly => 'வாரம் ஒருமுறை';

  @override
  String get taskFreqMonthly => 'மாதம் ஒருமுறை';

  @override
  String get taskFreqOnce => 'ஒரு முறை';

  @override
  String get taskTabUnassigned => 'யாருக்கும் இல்லை';

  @override
  String get taskPriorityLow => 'குறைவு';

  @override
  String get taskPriorityMedium => 'நடுத்தரம்';

  @override
  String get taskPriorityHigh => 'அவசரம்';

  @override
  String get taskAdd => 'பணி சேர்';

  @override
  String get taskNew => 'புதிய பணி';

  @override
  String get taskEdit => 'பணியைத் திருத்து';

  @override
  String get taskTitleLabel => 'என்ன செய்ய வேண்டும்';

  @override
  String get taskDescriptionLabel => 'கூடுதல் விவரம்';

  @override
  String get taskAssignLabel => 'யார் செய்வார்';

  @override
  String get taskFrequencyLabel => 'எத்தனை முறை';

  @override
  String get taskPriorityLabel => 'எவ்வளவு முக்கியம்';

  @override
  String get taskDueLabel => 'எந்த நாளுக்குள்';

  @override
  String get taskPickDate => 'நாளைத் தேர்ந்தெடு';

  @override
  String get taskMarkDone => 'முடிந்தது';

  @override
  String get taskUndo => 'திரும்பப் பெறு';

  @override
  String get taskOverdue => 'தாமதம்';

  @override
  String taskDueOn(String date) {
    return '$date-க்குள் செய்யவும்';
  }

  @override
  String get taskNobodySees =>
      'யாருக்கும் கொடுக்கவில்லை — பணியாளர்களுக்கு இன்னும் தெரியாது';

  @override
  String get taskAllStaff => 'எல்லோரும்';

  @override
  String get taskDelete => 'நீக்கு';

  @override
  String get taskDeleteConfirm => 'இந்தப் பணியை நீக்கவா?';

  @override
  String get taskSaved => 'பணி சேமிக்கப்பட்டது';

  @override
  String get taskNoTasks => 'இங்கே பணிகள் இல்லை';

  @override
  String get taskBlockNoTitle => 'என்ன செய்ய வேண்டும் என்று எழுதவும்.';

  @override
  String get taskBlockNoDueDate =>
      'எந்த நாளுக்குள் செய்ய வேண்டும் என்று தேர்ந்தெடுக்கவும்.';

  @override
  String get taskBlockAdminOnly =>
      'கடை உரிமையாளர் மட்டுமே பணிகளை மாற்ற முடியும்.';

  @override
  String get taskBlockNotYours => 'இந்தப் பணி வேறொருவருடையது.';

  @override
  String get helpTaskTitle =>
      'வேலையைச் சில எளிய வார்த்தைகளில் எழுதவும். உதாரணம்: கண்ணாடி அலமாரியைத் துடைக்கவும்.';

  @override
  String get helpTaskAssign =>
      'இந்த வேலையைச் செய்ய வேண்டிய பணியாளர். அவர் போனில் மட்டுமே இது தெரியும். யாரையும் தேர்ந்தெடுக்காவிட்டால், எந்தப் பணியாளருக்கும் தெரியாது.';

  @override
  String get helpTaskFrequency =>
      'வேலை எத்தனை முறை திரும்ப வரும். தினமும்: ஒவ்வொரு காலையும் மீண்டும் செய்ய வேண்டும். வாரம் ஒருமுறை: ஒவ்வொரு வாரமும் ஒரு முறை. மாதம் ஒருமுறை: ஒவ்வொரு மாதமும் ஒரு முறை. ஒரு முறை: ஒரு தடவை செய்தால் முடிந்தது.';

  @override
  String get helpTaskPriority =>
      'அவசர வேலைகள் முதலில், சிவப்பு நிறத்தில் காட்டப்படும். காத்திருக்க முடியாத வேலைகளுக்கு மட்டும் அவசரம் என்று வைக்கவும்.';

  @override
  String get helpTaskDue =>
      'இந்த வேலையை முடிக்க வேண்டிய கடைசி நாள். இந்த நாளுக்குப் பிறகு தாமதம் என்று காட்டும்.';

  @override
  String stockOnHand(String count) {
    return '$count இருப்பு';
  }

  @override
  String stockSellingFor(String amount) {
    return 'விற்பனை விலை ₹$amount';
  }

  @override
  String stockPaidFor(String amount) {
    return 'செலுத்தியது ₹$amount';
  }

  @override
  String addAsNewCustomer(String value) {
    return '\"$value\"-ஐ புதிய வாடிக்கையாளராகச் சேர்';
  }

  @override
  String addAsNewBrand(String value) {
    return '\"$value\"-ஐ புதிய பிராண்டாகச் சேர்';
  }

  @override
  String addAsNewModel(String value) {
    return '\"$value\"-ஐ புதிய மாடலாகச் சேர்';
  }

  @override
  String addAsNewRam(String value) {
    return '\"$value\"-ஐ புதிய RAM அளவாகச் சேர்';
  }

  @override
  String addAsNewRom(String value) {
    return '\"$value\"-ஐ புதிய சேமிப்பக அளவாகச் சேர்';
  }

  @override
  String addAsNewColour(String value) {
    return '\"$value\"-ஐ புதிய நிறமாகச் சேர்';
  }

  @override
  String addAsNewSupplier(String value) {
    return '\"$value\"-ஐ புதிய சப்ளையராகச் சேர்';
  }

  @override
  String get sellerSearchLabel => 'விற்றவர்';

  @override
  String get sellerSearchHint => 'பெயர் அல்லது போன் எண்';

  @override
  String get noMatchingRecord => 'எதுவும் பொருந்தவில்லை';

  @override
  String couldNotAddToList(String error) {
    return 'கடையின் பட்டியலில் சேர்க்க முடியவில்லை: $error';
  }

  @override
  String get signatureLabel => 'விற்றவரின் கையொப்பம்';

  @override
  String get signatureClear => 'மீண்டும் கையொப்பமிடு';

  @override
  String get signatureHint => 'இங்கே விரலால் கையொப்பமிடவும்';

  @override
  String get signatureOnRecord => 'ஏற்கனவே கையொப்பமிட்டார்';

  @override
  String get imeiScanTitle => 'IMEI-ஐ ஸ்கேன் செய்';

  @override
  String get imeiScanPoint =>
      'IMEI பார்கோடை நோக்கி கேமராவைக் காட்டவும்: பெட்டியில், பேட்டரியின் கீழ், அல்லது *#06# டயல் செய்த பின் போன் திரையில்.';

  @override
  String get imeiScanPointPhone =>
      'போன் ஆன் ஆகிறதா? *#06# டயல் செய்து திரையில் உள்ள பார்கோடை ஸ்கேன் செய்யவும். இல்லையெனில் போனில் உள்ள IMEI ஸ்டிக்கரை ஸ்கேன் செய்யவும்.';

  @override
  String noModelsYet(String brand) {
    return '$brand மாடல்கள் இன்னும் சேமிக்கப்படவில்லை. ஒருமுறை டைப் செய்தால் அடுத்த முறை இங்கே காட்டப்படும்.';
  }

  @override
  String get serialScanTitle => 'சீரியல் எண்ணை ஸ்கேன் செய்';

  @override
  String get serialScanPoint =>
      'பெட்டி அல்லது லேபிளில் \"Serial No.\" அருகில் உள்ள பார்கோடை நோக்கி கேமராவைக் காட்டவும்.';

  @override
  String get serialScanAgain => 'மீண்டும் ஸ்கேன் செய்';

  @override
  String get serialScanNoCamera =>
      'கேமராவைப் பயன்படுத்த முடியவில்லை. சீரியல் எண்ணை டைப் செய்யவும்.';

  @override
  String get savingNow => 'சேமிக்கிறது…';

  @override
  String get emailNeeded => 'உங்கள் மின்னஞ்சல் தேவை';

  @override
  String get passwordNeeded => 'உங்கள் கடவுச்சொல் தேவை';

  @override
  String get printingNow => 'அச்சிடுகிறது…';

  @override
  String get loadingData => 'உங்கள் தகவல்களைப் பெறுகிறது…';

  @override
  String get loadingStill => 'இன்னும் வேலை நடக்கிறது…';

  @override
  String get loadingAlmost => 'கிட்டத்தட்ட முடிந்தது…';

  @override
  String get loadingSlow => 'இணையம் மெதுவாக உள்ளதா? சற்று காத்திருக்கவும்…';

  @override
  String get loadingRepairs => 'பழுதுபார்ப்புகளைப் பெறுகிறது…';

  @override
  String get loadingPhones => 'போன்களைப் பெறுகிறது…';

  @override
  String get loadingBills => 'பில்களைப் பெறுகிறது…';

  @override
  String get loadingCustomers => 'வாடிக்கையாளர்களைப் பெறுகிறது…';

  @override
  String get loadingProducts => 'பொருட்களைப் பெறுகிறது…';

  @override
  String get loadingEnquiries => 'விசாரணைகளைப் பெறுகிறது…';

  @override
  String get loadingTasks => 'பணிகளைப் பெறுகிறது…';

  @override
  String get loadingRecord => 'திறக்கிறது…';

  @override
  String get loadingStaff => 'பணியாளர்களைப் பெறுகிறது…';

  @override
  String get loadingRatings => 'மதிப்பீடுகளைப் பெறுகிறது…';

  @override
  String get loadingSearch => 'தேடுகிறது…';

  @override
  String get loadingPrinters => 'பிரிண்டர்களைத் தேடுகிறது…';

  @override
  String get loadingOlder => 'பழைய பில்கள், வேலைகளைப் பெறுகிறது…';

  @override
  String get readNumbersButton => 'எண்களைப் படி';

  @override
  String get readingNumbers => 'எண்களைப் படிக்கிறது…';

  @override
  String get readNoImei =>
      'புகைப்படத்தில் IMEI கிடைக்கவில்லை. போனை அருகில், தெளிவாகப் பிடித்து மீண்டும் முயற்சிக்கவும், அல்லது டைப் செய்யவும்.';

  @override
  String get readNoSerial =>
      'புகைப்படத்தில் சீரியல் எண் கிடைக்கவில்லை. அருகில் வைத்து மீண்டும் முயற்சிக்கவும், அல்லது டைப் செய்யவும்.';

  @override
  String readFailed(String reason) {
    return 'கேமராவால் படிக்க முடியவில்லை: $reason';
  }

  @override
  String get tourWelcomeTitle => 'உங்கள் கடை ஆப்பிற்கு வரவேற்கிறோம்';

  @override
  String get tourWelcomeBody =>
      'ஒவ்வொரு பக்கமும் எதற்கு என்று ஒரு நிமிடத்தில் பார்க்கலாம். அடுத்து அழுத்தவும், எப்போது வேண்டுமானாலும் தவிர்க்கலாம். அமைப்புகளில் மீண்டும் பார்க்கலாம்.';

  @override
  String get tourSearchTitle => 'எதையும் தேடுங்கள்';

  @override
  String get tourSearchBody =>
      'பெயர், போன் எண், IMEI, வேலை எண் அல்லது பில் எண்ணை டைப் செய்யவும். ஸ்கேன் பொத்தான் லேபிள் அல்லது IMEI பார்கோடைப் படிக்கும்.';

  @override
  String get tourTodayTitle => 'இன்றைய வருமானம்';

  @override
  String get tourTodayBody =>
      'இன்று வந்த பணம், UPI, ரொக்கம், கார்டு எனப் பிரித்து. கண் பொத்தான் தொகைகளை மறைக்கும். தினசரி கணக்கு இன்றைய முழு கணக்கைத் திறக்கும் (உரிமையாளருக்கு மட்டும்).';

  @override
  String get tourActionsTitle => 'இங்கே தொடங்குங்கள்';

  @override
  String get tourActionsBody =>
      'கவுண்டரின் நான்கு வேலைகள்: புதிய விற்பனை, புதிய பழுதுபார்ப்பு, போன் வாங்குதல், விசாரணையைக் குறித்தல்.';

  @override
  String get tourQueueTitle => 'உங்களை எதிர்பார்க்கும் பழுதுகள்';

  @override
  String get tourQueueBody =>
      'தாமதமானவை, இன்று தர வேண்டியவை, தயாரானவை. தட்டினால் பார்க்கலாம்; கார்டிலிருந்தே வாடிக்கையாளரை அழைக்கலாம் அல்லது WhatsApp செய்யலாம்.';

  @override
  String get tourNavTitle => 'பக்கங்களுக்கு இடையே செல்ல';

  @override
  String get tourNavBody =>
      'முகப்பு, மொபைல்கள், பழுதுகள், விற்பனை, மேலும் எல்லாப் பக்கத்திலும் இங்கே இருக்கும். அமைப்புகள் \"மேலும்\" உள்ளே உள்ளது.';

  @override
  String get tourStockTitle => 'கையிருப்பில் உள்ள போன்கள்';

  @override
  String get tourStockBody =>
      'எத்தனை போன்கள் உள்ளன, எவ்வளவுக்கு விற்கும், அவற்றில் உள்ள லாபம்.';

  @override
  String get tourStockTabsTitle => 'கையிருப்பு, விற்றவை';

  @override
  String get tourStockTabsBody =>
      'மாற்ற தட்டவும். ஒவ்வொரு போனும் அதன் விலை, லாபம், எத்தனை நாள் காத்திருக்கிறது என்று காட்டும்.';

  @override
  String get tourBuyTitle => 'போன் வாங்குதல்';

  @override
  String get tourBuyBody =>
      'ஐந்து சிறிய படிகள்: விற்பவர், போன், நிலை, பணம், புகைப்படங்கள். கடைசியில் விலை லேபிள் அச்சாகும்.';

  @override
  String get tourRepairsTitle => 'ஒவ்வொரு பழுதும், அது இருக்கும் நிலைப்படி';

  @override
  String get tourRepairsBody =>
      'திறந்தவை, இன்று, தாமதம், தயார். ஒரு வேலையைத் திறந்து நிலையை மாற்றலாம், கட்டணம் வைக்கலாம், திருப்பிக் கொடுக்கலாம்.';

  @override
  String get tourNewRepairTitle => 'பழுதுக்கு போனை வாங்குதல்';

  @override
  String get tourNewRepairBody =>
      'போன் எண், பிராண்ட், மாடல், என்ன பிரச்சனை. சேமி & அச்சிடு — வாடிக்கையாளருக்கு வேலை அட்டை கிடைக்கும்.';

  @override
  String get tourBillsTitle => 'பில்கள்';

  @override
  String get tourBillsBody =>
      'முடிந்த பில்கள், வரைவுகள், ரத்தானவை. இணையம் இல்லாமலும் பில் முடிக்கலாம்; இணைப்பு வந்ததும் தானாக முடியும்.';

  @override
  String get tourNewBillTitle => 'புதிய பில்';

  @override
  String get tourNewBillBody =>
      'கையிருப்பிலிருந்து போன்கள், உபகரணங்கள் அல்லது டைப் செய்த வரியைச் சேர்த்து, பணம் பெற்று, பில்லைப் பகிரவும்.';

  @override
  String get tourSettingsTitle => 'அமைப்புகள்';

  @override
  String get tourSettingsBody =>
      'உங்கள் கடையின் பட்டியல்கள், லேபிள் பிரிண்டர், மொழி. இந்த சுற்றுப்பயணமும் \'உதவி\' கீழ் இங்கே உள்ளது.';

  @override
  String get tourDoneTitle => 'சுற்றுப்பயணம் முடிந்தது';

  @override
  String get tourDoneBody =>
      'பெட்டிகளுக்குள் உள்ள (i) பொத்தான்கள் ஒவ்வொன்றையும் விளக்கும். உங்களுக்கு அதிகம் தேவையான பொத்தானிலிருந்து தொடங்குங்கள்.';

  @override
  String get tourSkip => 'தவிர்';

  @override
  String get tourBack => 'பின்';

  @override
  String get tourNext => 'அடுத்து';

  @override
  String get tourDone => 'முடிந்தது';

  @override
  String get tourOfferTitle => 'புதியவரா?';

  @override
  String get tourOfferBody =>
      'ஒரு நிமிட சுற்றுப்பயணம்: ஒவ்வொரு பக்கமும் எதற்கு, எங்கே தட்ட வேண்டும்.';

  @override
  String get tourOfferStart => 'காட்டுங்கள்';

  @override
  String get tourOfferLater => 'இப்போது வேண்டாம்';

  @override
  String get setGroupHelp => 'உதவி';

  @override
  String get settingsTour => 'ஆப் சுற்றுப்பயணம்';

  @override
  String get settingsTourSub =>
      'ஒவ்வொரு பக்கமும் எப்படி வேலை செய்கிறது என்று படிப்படியாகப் பாருங்கள்';

  @override
  String tourStepOf(int n, int total) {
    return '$total-இல் $n';
  }

  @override
  String get tourChRepairTitle => 'பழுதுக்கு போனை வாங்குதல்';

  @override
  String get tourChRepairBlurb =>
      'வேலை அட்டையை நிரப்பி, போன் திரும்பும் வரை பின்தொடருங்கள்';

  @override
  String get tourRepair1T => 'நிலைப்படி பழுதுகள்';

  @override
  String get tourRepair1B =>
      'திறந்தவை, இன்று, தாமதம், தயார். தாவலைத் தட்டினால் அந்த வேலைகள் தெரியும். ஒரு வேலையை வலப்புறம் இழுத்தால் வாடிக்கையாளரை அழைக்கும், இடப்புறம் இழுத்தால் WhatsApp.';

  @override
  String get tourRepair2T => 'புதிய பழுது';

  @override
  String get tourRepair2B =>
      'இது புதிய பழுதைத் தொடங்கும். பாருங்கள்: பயிற்சித் தகவலுடன் ஒன்று நிரப்பப்படும்.';

  @override
  String get tourRepair3T => 'வாடிக்கையாளரைத் தேடுங்கள்';

  @override
  String get tourRepair3B =>
      'பெயர் அல்லது எண்ணை டைப் செய்யுங்கள். முன்பு வந்தவர் தெரிவார், அவரைத் தட்டுங்கள். புதியவர் என்றால் சேர் என்பதைத் தட்டுங்கள்.';

  @override
  String get tourRepair4T => 'புதிய வாடிக்கையாளர்';

  @override
  String get tourRepair4B =>
      'பெயரும் 10 இலக்க எண்ணும் மட்டும் போதும். முகவரி விருப்பம்.';

  @override
  String get tourRepair5T => 'பிராண்ட்';

  @override
  String get tourRepair5B =>
      'பெட்டியின் கீழ் உள்ள வரிசையில் தட்டவும், அல்லது புதியதை டைப் செய்யவும்; அது பட்டியலில் சேரும்.';

  @override
  String get tourRepair6T => 'மாடல்';

  @override
  String get tourRepair6B =>
      'பிராண்ட் தேர்ந்ததும் அதன் மாடல்கள் வரிசையில் வரும். ஒன்றைத் தட்டவும்.';

  @override
  String get tourRepair7T => 'IMEI எண்';

  @override
  String get tourRepair7B =>
      'பெட்டியிலிருந்து அல்ல, போனிலிருந்து (*#06#). கேமரா பொத்தான் ஸ்கேன் செய்யும்.';

  @override
  String get tourRepair8T => 'பூட்டு';

  @override
  String get tourRepair8B =>
      'எப்படி பூட்டப்பட்டுள்ளது, குறியீடு என்ன — சோதிக்க வேண்டும்.';

  @override
  String get tourRepair9T => 'என்ன பிரச்சனை';

  @override
  String get tourRepair9B =>
      'ஒன்று அல்லது அதிகம் தட்டவும்; டைப் செய்தால் மற்றவை கிடைக்கும். வேலை அட்டையும் பில்லும் இவற்றிலிருந்து.';

  @override
  String get tourRepair10T => 'மதிப்பீடு';

  @override
  String get tourRepair10B =>
      'நீங்கள் சொன்ன விலை. முன்பணமும் பாகச் செலவும் கீழே.';

  @override
  String get tourRepair11T => 'வாக்களித்த தேதி';

  @override
  String get tourRepair11B =>
      'எப்போது திருப்பித் தருவது. தாமதமானவை முகப்பில் தெரியும்.';

  @override
  String get tourRepair12T => 'சேமி';

  @override
  String get tourRepair12B =>
      'சேமி, அல்லது வேலை அட்டைக்கு சேமி & அச்சிடு. விடுபட்ட பெட்டி சிவப்பாகி, கர்சர் அங்கே போகும்.';

  @override
  String get tourRepair13T => 'ஒரு வேலையின் பக்கம்';

  @override
  String get tourRepair13B =>
      'வேலை நகரும்போது நிலையைத் தட்டவும். தயார் எனக் குறித்தால் வாடிக்கையாளருக்கு WhatsApp அனுப்பலாம்.';

  @override
  String get tourRepair15T => 'ஒப்படைப்பதற்கு முன்';

  @override
  String get tourRepair15B =>
      'எத்தனை சோதனைகள் முடிந்தன. இதைத் தட்டினால், அல்லது போனைத் திருப்பிக் கொடு, ஒப்படைப்புப் பக்கம் திறக்கும்.';

  @override
  String get tourRepair16T => 'ஒப்படைப்பு';

  @override
  String get tourRepair16B =>
      'ஒவ்வொரு சோதனையையும் டிக் செய்து, விலையும் செலுத்திய முறையும் உறுதி செய்து, ஒரே பொத்தானில் ஒப்படைக்கவும். ஏதாவது விட்டால் அங்கே கொண்டு செல்லும்.';

  @override
  String get tourRepair14T => 'கட்டணம், பாகங்கள், திருப்பித் தருதல்';

  @override
  String get tourRepair14B =>
      'கட்டணம் வைக்கவும், கையிருப்பு பாகங்களைப் பயன்படுத்தவும், அச்சிடவும், சரிபார்ப்புக்குப் பின் திருப்பித் தரவும்.';

  @override
  String get tourChBuyTitle => 'போன் வாங்குதல்';

  @override
  String get tourChBuyBlurb => 'விற்பவரிலிருந்து விலை லேபிள் வரை ஐந்து படிகள்';

  @override
  String get tourBuy1T => 'போன் வாங்குதல்';

  @override
  String get tourBuy1B =>
      'ஆறு சிறிய படிகள். பாருங்கள்: பயிற்சித் தகவலுடன் ஒன்று நிரப்பப்படும்.';

  @override
  String get tourBuy2T => '1 · விற்பவர்';

  @override
  String get tourBuy2B =>
      'பெயர் அல்லது எண்ணால் தேடி தட்டவும், அல்லது புதியவரைச் சேர்க்கவும். அடையாள அட்டை \'மேலும் விவரங்கள்\' கீழ்.';

  @override
  String get tourBuy3T => '2 · போன்';

  @override
  String get tourBuy3B =>
      'பிராண்ட், மாடல், RAM, சேமிப்பு — ஒவ்வொன்றும் வரிசையில் ஒரு தட்டு.';

  @override
  String get tourBuy4T => 'தேர்ந்தவை';

  @override
  String get tourBuy4B =>
      'நீல நிறம் = தேர்ந்தது. தவறான தட்டை இன்னொரு தட்டில் திருத்தலாம்.';

  @override
  String get tourBuy5T => 'IMEI மற்றும் சீரியல்';

  @override
  String get tourBuy5B =>
      'பெட்டியை ஸ்கேன் செய்யவும், அல்லது கேமராவால் திரையில் உள்ள எண்களைப் படிக்கவும். ஐபோனுக்கு சீரியலும் தேவை.';

  @override
  String get tourBuy6T => '3 · நிலை';

  @override
  String get tourBuy6B =>
      'வேலை செய்யாததைக் குறிக்கவும். A–D தரம் தானாக வரும்; பேட்டரி நிலையும் இங்கே.';

  @override
  String get tourBuy7T => '4 · பணம்';

  @override
  String get tourBuy7B =>
      'கொடுத்தது, விற்கும் விலை. டைப் செய்யும்போதே லாபம் தெரியும்.';

  @override
  String get tourBuy8T => '5 · புகைப்படங்கள்';

  @override
  String get tourBuy8B =>
      'முன், பின் புகைப்படங்கள், விற்பவரின் அடையாளம், கையொப்பம். சேமித்தால் விலை லேபிள் அச்சாகும்.';

  @override
  String get tourBuy9T => 'ஒரு போனின் பக்கம்';

  @override
  String get tourBuy9B =>
      'பில்லில் விற்கவும், பழுதுக்கு அனுப்பவும், அல்லது லேபிளை மீண்டும் அச்சிடவும்.';

  @override
  String get tourChBillTitle => 'பில் போடுதல்';

  @override
  String get tourChBillBlurb => 'யார், என்ன, எப்படி செலுத்தினார், பிறகு பில்';

  @override
  String get tourBill1T => 'பில்கள்';

  @override
  String get tourBill1B => 'முடிந்த பில்கள், வரைவுகள், ரத்தானவை.';

  @override
  String get tourBill2T => 'யார் வாங்குகிறார்';

  @override
  String get tourBill2B =>
      'பெயர் அல்லது எண்ணை டைப் செய்து தேடுங்கள். புதியவர் உங்கள் வாடிக்கையாளர்களில் சேர்க்கப்படுவார்.';

  @override
  String get tourBill3T => 'என்ன வாங்குகிறார்';

  @override
  String get tourBill3B =>
      'கையிருப்பிலிருந்து போன், உபகரணம், அல்லது டைப் செய்த வரி சேர்க்கவும்.';

  @override
  String get tourBill4T => 'எப்படி செலுத்தினார்';

  @override
  String get tourBill4B => 'ரொக்கம், UPI அல்லது கார்டு: ஒரு தட்டு.';

  @override
  String get tourBill5T => 'இப்போது செலுத்தியது';

  @override
  String get tourBill5B =>
      'முழுத் தொகைக்கு காலியாக விடவும். குறைவானது நிலுவையாக இருக்கும்.';

  @override
  String get tourBill6T => 'விற்பனையை முடி';

  @override
  String get tourBill6B =>
      'பில் எண் கிடைக்கும், போன் கையிருப்பிலிருந்து நீங்கும். பிறகு முடிக்க, மூன்று புள்ளிகளைத் தட்டி வரைவாக வைக்கலாம்.';

  @override
  String get tourBill7T => 'ஒரு பில்லின் பக்கம்';

  @override
  String get tourBill7B =>
      'பில்லைப் பகிரவும் அல்லது அச்சிடவும், பகுதிப் பணம் பெறவும், அல்லது ரத்து செய்யவும்.';

  @override
  String get tourChCustomersTitle => 'வாடிக்கையாளர்கள்';

  @override
  String get tourChCustomersBlurb =>
      'வாங்கியவர், விற்றவர், போன் கொடுத்தவர் — அனைவரும்';

  @override
  String get tourCustomers1T => 'வாடிக்கையாளர்கள்';

  @override
  String get tourCustomers1B =>
      'பெயர் அல்லது எண்ணால் தேடவும். தட்டினால் அவர் பக்கம் திறக்கும்.';

  @override
  String get tourCustomers2T => 'புதியவரைச் சேர்த்தல்';

  @override
  String get tourCustomers2B =>
      'எண் மட்டுமே தேவை. அடையாளமும் முகவரியும் போன் விற்கும்போது.';

  @override
  String get tourCustomers3T => 'ஒரு வாடிக்கையாளரின் பக்கம்';

  @override
  String get tourCustomers3B =>
      'அழைக்கவும் அல்லது WhatsApp செய்யவும், அவரின் கடை வரவு, ஒவ்வொரு பழுது, பில், விசாரணை.';

  @override
  String get tourChProductsTitle => 'பொருட்கள், கையிருப்பு';

  @override
  String get tourChProductsBlurb =>
      'உபகரணங்கள், பாகங்கள்: அலமாரியில் உள்ளவை, ஆர்டர் செய்ய வேண்டியவை';

  @override
  String get tourProducts1T => 'பொருட்கள்';

  @override
  String get tourProducts1B =>
      'நீங்கள் வைத்திருக்கும் உபகரணங்கள், பாகங்கள். பெயர் அல்லது குறியீட்டால் தேடவும்.';

  @override
  String get tourProducts2T => 'குறைந்து வருகிறது';

  @override
  String get tourProducts2B =>
      'ஆர்டர் பட்டியலை சப்ளையருக்கு WhatsApp-இல் அனுப்பவும்.';

  @override
  String get tourProducts3T => 'பொருளைச் சேர்த்தல்';

  @override
  String get tourProducts3B =>
      'பெயர், விற்பனை விலை, வகை. அலமாரி எண்ணிக்கை பூஜ்ஜியத்திலிருந்து.';

  @override
  String get tourProducts4T => 'ஒரு பொருளின் பக்கம்';

  @override
  String get tourProducts4B =>
      'கையிருப்பு வரவு, சேதம், எண்ணிக்கை சரிபார்ப்பு, லேபிள்.';

  @override
  String get tourChEnquiriesTitle => 'விசாரணைகள்';

  @override
  String get tourChEnquiriesBlurb =>
      'மக்கள் கேட்டதைக் குறித்து, திரும்ப அழைக்கவும்';

  @override
  String get tourEnquiries1T => 'விசாரணைகள்';

  @override
  String get tourEnquiries1B =>
      'உங்களிடம் இல்லாததைக் கேட்டவர்கள். வந்தவுடன் அழைக்கவும்.';

  @override
  String get tourEnquiries2T => 'ஒன்றைக் குறித்தல்';

  @override
  String get tourEnquiries2B =>
      'எண், எதைப் பற்றி, என்ன கேட்டார். பின்தொடர் தேதி நினைவூட்டும்.';

  @override
  String get tourEnquiries3T => 'என்ன ஆனது';

  @override
  String get tourEnquiries3B =>
      'வென்றது, இழந்தது, திறந்தது எனக் குறிக்கவும்; இதிலிருந்தே பழுதைத் தொடங்கலாம்.';

  @override
  String get tourChMoneyTitle => 'பணமும் அறிக்கைகளும்';

  @override
  String get tourChMoneyBlurb =>
      'என்ன வந்தது, எப்படி, யார் இன்னும் தர வேண்டும்';

  @override
  String get tourMoney1T => 'அறிக்கைகள்';

  @override
  String get tourMoney1B =>
      'காலத்தைத் தேர்வு செய்யவும்: இன்று, இந்த வாரம், இந்த மாதம், அல்லது உங்கள் தேதிகள்.';

  @override
  String get tourMoney2T => 'எப்படி வந்தது';

  @override
  String get tourMoney2B =>
      'ரொக்கம், UPI, கார்டு — கல்லாப்பெட்டி, வங்கியுடன் ஒப்பிட.';

  @override
  String get tourMoney3T => 'பகிருங்கள்';

  @override
  String get tourMoney3B =>
      'அறிக்கையை WhatsApp-இல் அனுப்பவும், அல்லது சேமிக்கவும்.';

  @override
  String get tourMoney5T => 'வெளியே சென்ற பணம்';

  @override
  String get tourMoney5B =>
      'கடை எதற்கு பணம் செலுத்துகிறது என்று எழுதுங்கள்: பாகங்கள், டீ, வாடகை. இன்றைய, இந்த மாத செலவு மேலே.';

  @override
  String get tourMoney6T => 'ஒன்றைச் சேர்த்தல்';

  @override
  String get tourMoney6B =>
      'தொகை, பிறகு எதற்காக. பணமும் இன்றும் ஏற்கனவே தேர்வு — டீ என்றால் தொகையும் இரண்டு தட்டும் போதும்.';

  @override
  String get tourMoney7T => 'மீதி எவ்வளவு';

  @override
  String get tourMoney7B =>
      'அறிக்கைகள் செலவுகளைக் கழிக்கும். டிராயரில் மீதமுள்ள பணமே மூடும்போது எண்ண வேண்டியது.';

  @override
  String get tourMoney4T => 'நிலுவைப் பணம்';

  @override
  String get tourMoney4B =>
      'பில்லில் பணம் பாக்கி உள்ள அனைவரும். நினைவூட்டு — மரியாதையான WhatsApp அனுப்பும்.';

  @override
  String get tourMoneyOutsideT => 'வெளி வேலை';

  @override
  String get tourMoneyOutsideB =>
      'கடைக்கு வெளியே பழுது வேலை செய்த அனைவரும்: ஒப்புக்கொண்டது, கொடுத்தது, இன்னும் தர வேண்டியது. ஒரு வேலைக்கோ, ஒருவரின் அனைத்துக்கும் ஒரே முறையிலோ கொடுக்கலாம்.';

  @override
  String get tourChLabelsTitle => 'லேபிள்கள், ஸ்கேனர், தேடல்';

  @override
  String get tourChLabelsBlurb =>
      'ஸ்டிக்கர், IMEI அல்லது ஒரு சொல்லால் எதையும் கண்டுபிடி';

  @override
  String get tourLabels1T => 'எல்லாவற்றையும் தேடு';

  @override
  String get tourLabels1B =>
      'பெயர், எண், IMEI, வேலை அல்லது பில் — பழுது, போன், பில், வாடிக்கையாளர் அனைத்திலும்.';

  @override
  String get tourLabels2T => 'ஸ்கேனர்';

  @override
  String get tourLabels2B =>
      'லேபிள் அல்லது IMEI ஸ்கேன் செய்தால் அது யாருடையது எனத் திறக்கும், அல்லது பழுது/வாங்குதல் தொடங்கும்.';

  @override
  String get tourLabels3T => 'லேபிள்கள்';

  @override
  String get tourLabels3B =>
      'அச்சான ஒவ்வொரு எண்ணும், அது எதில் உள்ளது. இங்கிருந்து மீண்டும் அச்சிடலாம்.';

  @override
  String get tourChTeamTitle => 'பணியாளர், பணிகள், மதிப்பீடுகள்';

  @override
  String get tourChTeamBlurb =>
      'உங்கள் குழு, அவர்களின் வேலைகள், வாடிக்கையாளர் கருத்து';

  @override
  String get tourTeam1T => 'பணியாளர்கள்';

  @override
  String get tourTeam1B =>
      'மின்னஞ்சல் மூலம் பணியாளர் அல்லது நிர்வாகியாக அழைக்கவும். அனுமதிக்காவிட்டால் பணியாளர் செலவுகளைப் பார்க்க முடியாது.';

  @override
  String get tourTeam2T => 'பணிகள்';

  @override
  String get tourTeam2B =>
      'குழுவுக்கான வேலைகள், ஒருமுறை அல்லது திரும்பத் திரும்ப. ஒவ்வொருவரும் தங்களுடையதைப் பார்ப்பார்.';

  @override
  String get tourTeam3T => 'மதிப்பீடுகள்';

  @override
  String get tourTeam3B =>
      'தயாரானதும் அனுப்பிய இணைப்பிலிருந்து, பழுதுக்குப் பின் வாடிக்கையாளர் சொன்னது.';

  @override
  String get tourChSettingsTitle => 'அமைப்புகள்';

  @override
  String get tourChSettingsBlurb =>
      'உங்கள் பட்டியல்கள், லேபிள் பிரிண்டர், மொழி மற்றும் பல';

  @override
  String get tourSettings1T => 'உதவி';

  @override
  String get tourSettings1B => 'எல்லா சுற்றுப்பயணங்களும் இங்கே, எப்போதும்.';

  @override
  String get tourSettings2T => 'உங்கள் பட்டியல்கள்';

  @override
  String get tourSettings2B =>
      'பிராண்ட், மாடல், RAM, நிறம், புகார்கள்: படிவங்களின் வரிசைகள் இவற்றிலிருந்து.';

  @override
  String get tourSettings3T => 'லேபிள் பிரிண்டர்';

  @override
  String get tourSettings3B =>
      'புளூடூத் லேபிள் பிரிண்டரை இணைத்து சோதனை லேபிள் அச்சிடவும்.';

  @override
  String get tourSettings4T => 'பொது இணைய முகவரி';

  @override
  String get tourSettings4B =>
      'விருப்பம். இது இல்லாமலும் மதிப்பீட்டு இணைப்புகள் வேலை செய்யும். உங்களுக்கென்று இணையதளம் இருந்தால் மட்டும் இங்கே அமைக்கவும்.';

  @override
  String get tourChAroundTitle => 'பக்கங்களைச் சுற்றி';

  @override
  String get tourChAroundBlurb => 'ஒவ்வொரு பக்கமும் எதற்கு, எங்கே தட்டுவது';

  @override
  String get tourThisPage => 'இந்தப் பக்கத்தின் சுற்றுப்பயணம்';

  @override
  String get tourMenuTitle => 'ஆப் சுற்றுப்பயணங்கள்';

  @override
  String get tourPractice => 'பயிற்சித் தகவல்: இங்கே எதுவும் சேமிக்கப்படாது';

  @override
  String get tourFilling => 'சுற்றுப்பயணம் இதை நிரப்புகிறது…';

  @override
  String get shortcutNewBill => 'புதிய பில்';

  @override
  String get reminderMorningTitle => 'இன்று கடையில்';

  @override
  String get setGroupReminders => 'நினைவூட்டல்கள்';

  @override
  String get settingsReminders => 'காலை நினைவூட்டல்';

  @override
  String get remindersHelp =>
      'கடை திறக்கும் நேரத்தில் இந்த போன் அன்றைய வேலைகளைச் சொல்லும்: இன்று தர வேண்டியவை, தாமதமானவை, தயாரானவை, திரும்ப அழைக்க வேண்டிய விசாரணைகள். இந்த போன் கடைசியாகப் பார்த்ததிலிருந்து கணக்கிடப்படும் — தினமும் ஆப்பைத் திறக்கவும்.';

  @override
  String get remindersOff => 'இந்த போனில் அணைக்கப்பட்டது';

  @override
  String reminderDue(int n) {
    return 'இன்று $n';
  }

  @override
  String reminderLate(int n) {
    return 'தாமதம் $n';
  }

  @override
  String reminderReady(int n) {
    return 'தர தயார் $n';
  }

  @override
  String reminderRingBack(int n) {
    return 'திரும்ப அழைக்க $n';
  }

  @override
  String reminderRingBackTitle(String name) {
    return 'திரும்ப அழைக்கவும்: $name';
  }

  @override
  String get exportCsv => 'ஏற்றுமதி';

  @override
  String get exportBills => 'பில்கள், விரிதாளாக (CSV)';

  @override
  String get exportRepairs => 'பழுதுகள், விரிதாளாக (CSV)';

  @override
  String exportFailed(String reason) {
    return 'ஏற்றுமதி செய்ய முடியவில்லை: $reason';
  }

  @override
  String get exportStock => 'இன்றைய கையிருப்பு போன்கள் (CSV)';

  @override
  String reminderReorder(int n) {
    return 'மீண்டும் ஆர்டர் $n';
  }

  @override
  String get imeiScanSecond =>
      'ஒரு ஃபோனில் இரண்டு IMEI இருக்கலாம். இரண்டாவதையும் ஸ்கேன் செய்யுங்கள், அல்லது முடிந்தது அழுத்துங்கள்.';

  @override
  String get imeiScanBoth => 'இரண்டு IMEI-களும் ஸ்கேன் ஆனது.';

  @override
  String get imeiScanNoCamera =>
      'கேமராவைப் பயன்படுத்த முடியவில்லை. IMEI-ஐ டைப் செய்யவும்.';

  @override
  String get imeiScanDone => 'முடிந்தது';

  @override
  String get declarationTitle => 'விற்றவரின் உறுதிமொழி';

  @override
  String get declarationAgreed =>
      'விற்றவர் இவை அனைத்தையும் கேட்டு ஒப்புக்கொண்டார்';

  @override
  String get idCheckedTitle => 'அரசு புகைப்பட அடையாள அட்டை சரிபார்க்கப்பட்டது';

  @override
  String get idCheckedHint =>
      'விற்றவரின் ஆதார், பான், வாக்காளர் அட்டை அல்லது உரிமத்தைப் பார்த்தீர்கள்.';

  @override
  String get helpDeclaration =>
      'போன் திருடப்பட்டது எனத் தெரிந்தால் இது கடையைப் பாதுகாக்கும். ஒவ்வொரு வரியையும் விற்றவருக்கு உரக்கப் படிக்கவும். அவர் ஒப்புக்கொண்டதும், பெட்டியில் டிக் செய்து விரலால் கையொப்பமிடச் சொல்லவும்.';

  @override
  String get purchaseTerm1 =>
      'நான் இந்த போனின் சட்டப்படியான உரிமையாளர், இதை விற்க எனக்கு உரிமை உண்டு.';

  @override
  String get purchaseTerm2 =>
      'இந்த போன் திருடப்பட்டதோ தொலைந்ததோ அல்ல, சட்டவிரோதமாகப் பெறப்பட்டதல்ல, எந்த காவல் புகார், FIR அல்லது நீதிமன்ற வழக்கிலும் இல்லை.';

  @override
  String get purchaseTerm3 =>
      'இந்த போன் மீது கடன், EMI, காப்பீட்டு கோரிக்கை அல்லது வேறு யாருடைய உரிமைகோரலும் இல்லை.';

  @override
  String get purchaseTerm4 =>
      'என் தனிப்பட்ட தகவல்களை நீக்கிவிட்டேன், எல்லா கணக்குகளிலிருந்தும் (Google, iCloud, Mi, Samsung மற்றும் பிற) வெளியேறிவிட்டேன், எல்லா திரைப் பூட்டுகளையும் நீக்கிவிட்டேன்.';

  @override
  String get purchaseTerm5 =>
      'மேலே எழுதப்பட்ட தொகைக்கு, என் சொந்த விருப்பத்தின் பேரில் இந்த போனை விற்கிறேன், அந்தத் தொகையை முழுமையாகப் பெற்றுக்கொண்டேன்.';

  @override
  String get purchaseTerm6 =>
      'எனக்குப் பணம் கிடைத்ததும் போன் கடைக்குச் சொந்தமாகும். இது இறுதி விற்பனை: இது எனக்குத் திருப்பித் தரப்படாது, திரும்ப வாங்கும் வசதியும் இல்லை.';

  @override
  String get purchaseTerm7 =>
      'கடை என்னிடம் கேட்காமலேயே போனை உடனே பழுதுபார்க்கலாம், புதுப்பிக்கலாம் அல்லது மறுவிற்பனை செய்யலாம், அதன் மீது எனக்கு எந்த உரிமையும் இருக்காது.';

  @override
  String get purchaseTerm8 =>
      'இந்த விற்பனைக்கு முன் போனின் முந்தைய உரிமை அல்லது பயன்பாட்டால் கடைக்கு ஏற்படும் எந்த இழப்பு, கோரிக்கை அல்லது சட்ட நடவடிக்கைக்கும் நான் பொறுப்பேற்பேன்.';

  @override
  String get purchaseTerm9 =>
      'நான் செல்லுபடியாகும் அரசு புகைப்பட அடையாள அட்டையைக் காட்டியுள்ளேன், அதன் நகல் இந்தப் படிவத்துடன் வைக்கப்பட்டுள்ளது.';

  @override
  String get printNow => 'அச்சிடு';

  @override
  String get printShare => 'அனுப்பு (WhatsApp மற்றும் பிற)';

  @override
  String printFailed(String error) {
    return 'அச்சிட முடியவில்லை: $error';
  }

  @override
  String get printEnglishNote =>
      'காகிதத்தில் ஆங்கில எழுத்துகள் மட்டுமே அச்சாகும்: இங்கே தமிழ் அல்லது இந்தி தட்டச்சு செய்தால் காகிதத்தில் தெரியாது.';

  @override
  String get printLockCode => 'PIN அல்லது பேட்டர்னை அச்சிடு';

  @override
  String get printLockCodeHint =>
      'வாடிக்கையாளர் ஒப்புக்கொண்டால் மட்டும். அட்டை கவுண்டரில் கிடக்கலாம்.';

  @override
  String get printJobCardTitle => 'வேலை அட்டை';

  @override
  String get printFinalBillTitle => 'இறுதி பில்';

  @override
  String get printBillTitle => 'பில்';

  @override
  String get printDeclarationTitle => 'வாங்குதல் உறுதிமொழி';

  @override
  String get printLabelTitle => 'லேபிள்';

  @override
  String get printLabelPdf => 'லேபிள் ஸ்டிக்கரை அச்சிடு';

  @override
  String get scanWithCamera => 'கேமராவால் ஸ்கேன் செய்';

  @override
  String get scanPoint => 'குறியீட்டை நோக்கி காட்டவும்';

  @override
  String get scanTypeNumber => 'எண்ணை டைப் செய்யவும்';

  @override
  String get scanPhotoNoCode =>
      'இந்தப் படத்தில் குறியீடு இல்லை. வேறு படத்தை முயலவும்.';

  @override
  String get scanNoCamera =>
      'கேமராவைப் பயன்படுத்த முடியவில்லை. கீழே எண்ணை டைப் செய்யவும்.';

  @override
  String get scanTorch => 'டார்ச்';

  @override
  String get scanPointAtLabel =>
      'ஸ்டிக்கரின் பார்கோடு அல்லது IMEI பார்கோடை நோக்கி கேமராவைக் காட்டவும்.';

  @override
  String get scanOrType => 'அல்லது எண்ணை டைப் செய்யவும்';

  @override
  String get patternDraw => 'பேட்டர்னை விரலால் வரையவும்';

  @override
  String get patternClear => 'மீண்டும் வரை';

  @override
  String get patternTitle => 'வாடிக்கையாளரின் திறப்பு பேட்டர்ன்';

  @override
  String get contactCall => 'அழை';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get contactNoNumber => 'இந்தப் பதிவில் அனுப்ப மொபைல் எண் இல்லை.';

  @override
  String get contactCouldNotOpen => 'இந்த போனில் திறக்க முடியவில்லை.';

  @override
  String get contactRemind => 'WhatsApp-இல் நினைவூட்டு';

  @override
  String waHello(String name, String shop) {
    return 'வணக்கம் $name, நாங்கள் $shop.';
  }

  @override
  String waServiceReceived(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order) எங்களிடம் வந்துவிட்டது. தகவல் தெரிவிப்போம். - $shop';
  }

  @override
  String waServiceInProgress(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order) இப்போது பழுது பார்க்கப்படுகிறது. தயாரானதும் சொல்வோம். - $shop';
  }

  @override
  String waServiceParts(String name, String device, String order, String shop) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order)-க்கான உதிரிபாகங்களுக்காகக் காத்திருக்கிறோம். வந்ததும் சொல்வோம். - $shop';
  }

  @override
  String waServiceApproval(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order)-க்குக் கூடுதல் வேலைக்கு உங்கள் ஒப்புதல் தேவை. அழைக்கவும் அல்லது கடைக்கு வரவும். - $shop';
  }

  @override
  String waServiceReady(String name, String device, String order, String shop) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order) தயார். வந்து பெற்றுக்கொள்ளவும். - $shop';
  }

  @override
  String waServiceReturned(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order) திருப்பித் தரப்பட்டது. $shop-ஐத் தேர்ந்தெடுத்ததற்கு நன்றி.';
  }

  @override
  String owedByCount(int count) {
    return '$count வாடிக்கையாளர் தர வேண்டியது';
  }

  @override
  String waAllDueReminder(
    String name,
    String amount,
    String bills,
    String jobs,
    String shop,
  ) {
    return 'வணக்கம் $name, பில் $bills மற்றும் பழுது $jobs இல் மொத்தம் $amount இன்னும் நிலுவையில் உள்ளது என்பதை அன்புடன் நினைவூட்டுகிறோம். - $shop';
  }

  @override
  String waDueReminder(String name, String amount, String bill, String shop) {
    return 'வணக்கம் $name, பில் $bill-இல் $amount இன்னும் நிலுவையில் உள்ளது என்பதை அன்புடன் நினைவூட்டுகிறோம். - $shop';
  }

  @override
  String waEnquiry(String name, String shop, String about) {
    return 'வணக்கம் $name, உங்கள் விசாரணை பற்றி $shop: $about';
  }

  @override
  String get reportDayByDay => 'நாள் வாரியான வருவாய்';

  @override
  String get reportDayByDayHint =>
      'முடிந்த பில்கள். அமைதியான நாள் இடைவெளியாகத் தெரியும்.';

  @override
  String get reportWhatSold => 'அதிகம் விற்றவை';

  @override
  String reportSoldCount(String count) {
    return '$count விற்றது';
  }

  @override
  String get reportNoSales => 'இந்தக் காலத்தில் முடிந்த பில்கள் இல்லை.';

  @override
  String get shopDetailsTitle => 'உங்கள் கடை';

  @override
  String get shopDetailsHint =>
      'ஒவ்வொரு பில், வேலை அட்டை, உறுதிமொழியின் மேலே அச்சிடப்படும்.';

  @override
  String get shopDetailsSaved => 'கடை விவரங்கள் சேமிக்கப்பட்டன';

  @override
  String get shopDetailsSave => 'கடை விவரங்களைச் சேமி';

  @override
  String get navImportContacts => 'தொடர்புகளை இறக்கு';

  @override
  String get importHint =>
      'போன் புத்தகம் அல்லது பட்டியலை ஒட்டவும். மொபைல் எண் உள்ள ஒவ்வொரு வரியும் வாடிக்கையாளர் ஆகும்.';

  @override
  String get helpImport =>
      'உங்கள் தொடர்புகளை அல்லது Excel, WhatsApp பட்டியலை நகலெடுத்து, ஒட்டு அழுத்தவும். சேர் அழுத்தும் வரை எதுவும் சேமிக்கப்படாது. ஏற்கனவே உள்ள வாடிக்கையாளர்கள் தவிர்க்கப்படுவர்.';

  @override
  String get importPaste => 'ஒட்டு';

  @override
  String get importRead => 'படி';

  @override
  String get importNoneFound => 'ஒட்டியதில் மொபைல் எண்கள் இல்லை.';

  @override
  String importSummary(String fresh, String skipped) {
    return '$fresh புதியவர் · $skipped ஏற்கனவே உள்ளனர்';
  }

  @override
  String importAddAll(int count) {
    return '$count வாடிக்கையாளர்களைச் சேர்';
  }

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வாடிக்கையாளர்கள் சேர்க்கப்பட்டனர்',
      one: '1 வாடிக்கையாளர் சேர்க்கப்பட்டார்',
    );
    return '$_temp0';
  }

  @override
  String get photoTake => 'புகைப்படம் எடு';

  @override
  String get photoChoose => 'கேலரியிலிருந்து தேர்ந்தெடு';

  @override
  String get navRatings => 'மதிப்பீடுகள்';

  @override
  String get rateTitle => 'உங்கள் பழுதுபார்ப்பை மதிப்பிடுங்கள்';

  @override
  String get rateHowDidWeDo => 'நாங்கள் எப்படிச் செய்தோம்?';

  @override
  String get rateCommentHint => 'ஏதாவது சொல்ல வேண்டுமா?';

  @override
  String get rateSend => 'மதிப்பீட்டை அனுப்பு';

  @override
  String get rateThanks => 'நன்றி. உங்கள் மதிப்பீடு அனுப்பப்பட்டது.';

  @override
  String get rateAlreadyAnswered =>
      'இந்த வேலை ஏற்கனவே மதிப்பிடப்பட்டது. நன்றி.';

  @override
  String get rateNotFound =>
      'இந்த மதிப்பீட்டு இணைப்பு செல்லாது. கடை அனுப்பிய இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get ratePickStars =>
      'மதிப்பீட்டைத் தேர்வுசெய்ய நட்சத்திரங்களைத் தட்டவும்.';

  @override
  String get rateCommentTooLong => 'கருத்தை 500 எழுத்துகளுக்குள் வைக்கவும்.';

  @override
  String get rateCouldNotSend =>
      'அனுப்ப முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get askForRating => 'மதிப்பீடு கேள்';

  @override
  String get sendRatingAgain => 'மதிப்பீட்டு இணைப்பை மீண்டும் அனுப்பு';

  @override
  String ratingReceived(int stars) {
    return 'வாடிக்கையாளர் 5-க்கு $stars மதிப்பிட்டார்';
  }

  @override
  String get ratingNeedsWebAddress =>
      'மதிப்பீட்டு இணைப்புகளைப் பகிர, அமைப்புகளில் பொது இணைய முகவரியை அமைக்கவும்.';

  @override
  String get ratingLinkCopied =>
      'இந்த ஆர்டரில் வாட்ஸ்அப் எண் இல்லை, எனவே மதிப்பீட்டு இணைப்பு நகலெடுக்கப்பட்டது.';

  @override
  String ratingsSummary(int answered, int sent) {
    return '$sent-இல் $answered பதிலளிக்கப்பட்டது';
  }

  @override
  String get ratingsAverage => 'சராசரி';

  @override
  String get ratingsEmpty =>
      'இன்னும் மதிப்பீடுகள் இல்லை. முடிந்த ரிப்பேரிலிருந்து ஒன்றைக் கேளுங்கள்.';

  @override
  String get ratingWaiting => 'வாடிக்கையாளருக்காகக் காத்திருக்கிறது';

  @override
  String get publicWebAddress => 'பொது இணைய முகவரி';

  @override
  String get publicWebAddressTitle => 'வாடிக்கையாளர் இணைப்புகள்';

  @override
  String get publicWebAddressHint =>
      'விருப்பம். இது இல்லாமலும் மதிப்பீட்டு இணைப்புகள் இந்த ஆப்பின் இலவச இணைய முகவரியில் வேலை செய்யும். உங்களுக்கென்று இணையதளம் இருந்தால் மட்டும் இங்கே அமைக்கவும்.';

  @override
  String get publicWebAddressSaved => 'இணைய முகவரி சேமிக்கப்பட்டது';

  @override
  String get ratingsNoAnswerYet => 'இன்னும் பதில்கள் இல்லை';

  @override
  String ratingJob(String number) {
    return 'வேலை $number';
  }

  @override
  String get setButton => 'அமை';

  @override
  String get setWhatIsCharged => 'வசூலிக்கும் தொகையை அமை';

  @override
  String chargedAmount(String amount) {
    return 'வசூலித்தது ₹$amount';
  }

  @override
  String get printFinalBill => 'இறுதி பில் அச்சிடு';

  @override
  String get printJobCard => 'ஜாப் கார்டு அச்சிடு';

  @override
  String get handedBackPrintBill =>
      'திருப்பிக் கொடுக்கப்பட்டது — இறுதி பில்லை அச்சிடலாம்';

  @override
  String stillToCheck(String items) {
    return 'இன்னும் சரிபார்க்க வேண்டியவை: $items';
  }

  @override
  String stillToCheckMore(String items, int count) {
    return 'இன்னும் சரிபார்க்க வேண்டியவை: $items மற்றும் இன்னும் $count';
  }

  @override
  String get cannotHandBackYet => 'இதை இன்னும் திருப்பிக் கொடுக்க முடியாது';

  @override
  String get markedSold => 'விற்றதாகக் குறிக்கப்பட்டது';

  @override
  String get alreadySold => 'ஏற்கனவே விற்கப்பட்டது';

  @override
  String get onBenchNotReady => 'பழுதுபார்ப்பில் — விற்கத் தயாராக இல்லை';

  @override
  String get atLeastSixChars => 'குறைந்தது ஆறு எழுத்துகள்';

  @override
  String get addACheck => 'ஒரு சரிபார்ப்பைச் சேர்';

  @override
  String get printServerSaved => 'பிரிண்ட் சர்வர் சேமிக்கப்பட்டது';

  @override
  String get printServerHint =>
      'லேபிள் பிரிண்டருடன் பேசும் கவுண்டர் கணினியில் உள்ள சிறிய சர்வர். அச்சிடுவது சேமிப்பைத் தடுக்காது — அணைந்திருக்கும் பிரிண்டர் தெரிவிக்கப்படும், அது பிழையல்ல.';

  @override
  String get stockCountMatched =>
      'எண்ணிக்கை ஏற்கனவே பொருந்தியது — எதுவும் பதிவு செய்யப்படவில்லை';

  @override
  String stockCorrectedTo(int count) {
    return '$count ஆகத் திருத்தப்பட்டது, வித்தியாசம் வரலாற்றில் உள்ளது';
  }

  @override
  String historyDisagrees(String ledger, String balance) {
    return 'வரலாற்றின் கூட்டுத்தொகை ₹$ledger, ₹$balance அல்ல. இந்தப் பதிவைச் சரிபார்க்க வேண்டும்.';
  }

  @override
  String get offlineModeNote =>
      'ஆஃப்லைன் பயன்முறை — கணக்கு இல்லை, இந்த அமர்வுக்குப் பிறகு எதுவும் சேமிக்கப்படாது. ஆப்பைப் பார்க்க ஒரு பங்கைத் தேர்வுசெய்யவும்.';

  @override
  String checklistCollisions(String items) {
    return 'நிறுத்தக்குறிகளும் எழுத்து அளவும் நீக்கப்பட்டால் இவை ஒரே உருப்படியாகப் படிக்கப்படும்: $items. இவை தனித்தனியாக வைக்கப்படும், ஆனால் சரிபார்ப்புப் பட்டியலில் இரட்டிப்பாகத் தோன்றும்.';
  }

  @override
  String get enquiryNobodyOnNumber =>
      'அந்த எண்ணில் யாரும் பதிவேட்டில் இல்லை — இங்கே தட்டச்சு செய்த எண் விசாரணையில் இருக்கும்.';

  @override
  String get wonAsksWhich =>
      'இதை வென்றதாகக் குறித்தால், அது எந்த விற்பனை அல்லது பழுதுபார்ப்பாக மாறியது என்று கேட்கும்.';

  @override
  String get wonOutcomeHelp =>
      'ஒரு பில் எண், சர்வீஸ் ஆர்டர் எண் அல்லது ஒரு குறிப்பு. சுட்டிக்காட்ட எதுவும் இல்லாத வென்ற விசாரணையைக் கணக்கிட முடியாது.';

  @override
  String get deleteMyAccount => 'என் கணக்கை நீக்கு';

  @override
  String get deleteAccountExplain =>
      'இது உங்கள் உள்நுழைவை நீக்கி, இந்தக் கடையிலிருந்து உங்களை வெளியேற்றும். கடையின் பதிவுகள் — ஸ்டாக், பில்கள், வாடிக்கையாளர்கள் — கடையிடமே இருக்கும். இதைத் திரும்பப் பெற முடியாது.';

  @override
  String get passwordToConfirm => 'உறுதிப்படுத்த உங்கள் கடவுச்சொல்';

  @override
  String get deleteForever => 'நிரந்தரமாக நீக்கு';

  @override
  String get advancePaid => 'முன்பணம் செலுத்தியது';

  @override
  String get toCollect => 'எடுக்கும்போது வசூலிக்க வேண்டியது';

  @override
  String get statusReady => 'எடுக்கத் தயார்';

  @override
  String get tileReadyForPickup => 'எடுக்கத் தயார்';

  @override
  String waServiceReadyPay(
    String name,
    String device,
    String order,
    String amount,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர் $order) தயாராக உள்ளது. செலுத்த வேண்டிய தொகை: ₹$amount. வந்து பெற்றுக்கொள்ளுங்கள். - $shop';
  }

  @override
  String get staffSeeCostsTitle =>
      'பணியாளர்கள் அடக்க விலையையும் லாபத்தையும் பார்க்கலாம்';

  @override
  String get staffSeeCostsHint =>
      'அணைத்தால்: கடை செலுத்தியதும் ஈட்டுவதும் பணியாளர் போன்களில் மறைக்கப்படும். நிர்வாகிகள் எப்போதும் பார்ப்பார்கள்.';

  @override
  String soldFor(String price) {
    return '₹$price-க்கு விற்கப்பட்டது';
  }

  @override
  String get reportHowPaid => 'எப்படிச் செலுத்தப்பட்டது';

  @override
  String get reportWalletUsed => 'வாடிக்கையாளர் வாலட் பயன்பாடு';

  @override
  String get reportStillOwed => 'வாடிக்கையாளர்கள் இன்னும் தர வேண்டியது';

  @override
  String get reportFinanceNote =>
      'நிதி நிறுவனத் தொகைகள் நிதி நிறுவனத்தால் செலுத்தப்படும், கல்லாப்பெட்டிக்கு வராது.';

  @override
  String reportBillsCount(int count) {
    return '$count வரவுகள்';
  }

  @override
  String get lifeOverdue => 'தாமதம்';

  @override
  String get lifeInShop => 'கடையில் உள்ளது';

  @override
  String get lifeFinished => 'முடிந்தது';

  @override
  String get moveReceived => 'பெறப்பட்டது';

  @override
  String get moveSold => 'விற்கப்பட்டது';

  @override
  String get moveReturned => 'திருப்பி வந்தது';

  @override
  String get moveAdjustedUp => 'ஸ்டாக் சரிபார்ப்பு: பதிவை விட அதிகம்';

  @override
  String get moveAdjustedDown => 'ஸ்டாக் சரிபார்ப்பு: பதிவை விட குறைவு';

  @override
  String get moveDamaged => 'சேதமடைந்தது அல்லது கழிக்கப்பட்டது';

  @override
  String get scanModeLabel => 'கடை லேபிள்';

  @override
  String get scanModeRepair => 'புதிய பழுதுபார்ப்பு';

  @override
  String get scanModePurchase => 'போன் வாங்கு';

  @override
  String get scanHintLabel =>
      'ஸ்டிக்கரை ஸ்கேன் செய்து அது அச்சிடப்பட்ட பதிவைத் திறக்கவும்.';

  @override
  String get scanHintRepair =>
      'பிராண்டும் மாடலும் நிரப்பப்பட்ட பழுதுபார்ப்பைத் தொடங்க போனின் பார்கோடை ஸ்கேன் செய்யவும்.';

  @override
  String get scanHintPurchase =>
      'பிராண்டும் மாடலும் நிரப்பப்பட்ட கொள்முதலைத் தொடங்க போனின் பார்கோடை ஸ்கேன் செய்யவும்.';

  @override
  String get enqFollowUpOverdue => 'தாமதம்';

  @override
  String get enqOpen => 'திறந்தது';

  @override
  String get enqDealtWith => 'முடிக்கப்பட்டது';

  @override
  String get periodToday => 'இன்று';

  @override
  String get period7 => 'கடந்த 7 நாட்கள்';

  @override
  String get period30 => 'கடந்த 30 நாட்கள்';

  @override
  String get periodMonth => 'இந்த மாதம்';

  @override
  String get periodCustom => 'தனிப்பயன்';

  @override
  String get figTakings => 'வசூல்';

  @override
  String get figTakingsNote =>
      'முடிந்த பில்கள், முடிந்த நாளில் — செலுத்தியதோ நிலுவையோ';

  @override
  String get figService => 'சர்வீஸ் வருமானம்';

  @override
  String get figServiceNote =>
      'வாடிக்கையாளரிடம் திரும்பிய வேலைகள், வசூலித்த விலையில்';

  @override
  String get figMargin => 'பழைய போன் லாபம்';

  @override
  String get figMarginNote =>
      'விற்பனை விலை கழித்தல் கொள்முதல், பழுது மற்றும் பிற செலவுகள். வசூலின் ஒரு பகுதி, கூடுதல் அல்ல';

  @override
  String get figOutstanding => 'நிலுவை';

  @override
  String get figOutstandingNote =>
      'செலுத்தப்படாத எல்லா பில்களிலும் இப்போது நிலுவையில் உள்ளது — இந்தக் காலத்துக்கு மட்டுமல்ல. நிதி விற்பனைகள் கணக்கில் இல்லை';

  @override
  String get repairWarranty => 'பழுதுபார்ப்பு உத்தரவாதம்';

  @override
  String get repairWarrantyHint =>
      'இறுதி பில்லில் அச்சிடப்படும்; போன் திரும்ப வரும்போது சரிபார்க்கப்படும்.';

  @override
  String get warrantyNone => 'இல்லை';

  @override
  String warrantyDaysN(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்கள்',
      one: '1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String warrantyUntil(String date) {
    return '$date வரை உத்தரவாதம்';
  }

  @override
  String warrantyEnded(String date) {
    return 'உத்தரவாதம் $date அன்று முடிந்தது';
  }

  @override
  String warrantyReturning(String date, String order, String until) {
    return 'இங்கே $date அன்று பழுதுபார்க்கப்பட்டது ($order) — $until வரை இன்னும் உத்தரவாதம் உள்ளது.';
  }

  @override
  String get shareReport => 'அறிக்கையைப் பகிர்';

  @override
  String checksTicked(int done, int total) {
    return '$total-இல் $done சரிபார்க்கப்பட்டது';
  }

  @override
  String get beforeItGoesBack => 'திருப்பிக் கொடுக்கும் முன் சரிபார்க்கவும்';

  @override
  String get searchEverythingHint => 'எதையும் தேடு';

  @override
  String get recentlyOpened => 'சமீபத்தில் திறந்தவை';

  @override
  String get moreSearchHint => 'பக்கத்தைத் தேடுங்கள்';

  @override
  String get searchPages => 'பக்கங்கள்';

  @override
  String get searchEverythingTitle => 'எதையும் தேடுங்கள்';

  @override
  String get searchEverythingDetail =>
      'பழுதுபார்ப்புகள், போன்கள், பில்கள், வாடிக்கையாளர்கள், பொருட்கள், விசாரணைகள் — எல்லாம் ஒரே இடத்தில்.';

  @override
  String searchMore(int count) {
    return 'இந்தப் பட்டியலில் இன்னும் $count';
  }

  @override
  String get clear => 'அழி';

  @override
  String get collectedLaterTitle => 'பின்னர் வசூலித்தது';

  @override
  String get paidAtPickup => 'எடுக்கும்போது செலுத்தியது';

  @override
  String howPaidAmount(String amount) {
    return '₹$amount வசூலிக்க வேண்டும் — எப்படிச் செலுத்தப்பட்டது?';
  }

  @override
  String get sendOrderList => 'ஆர்டர் பட்டியலை வாட்ஸ்அப்பில் அனுப்பு';

  @override
  String get sellMakeBill => 'விற்பனை — பில் போடு';

  @override
  String get soldWithoutBill =>
      'பில் இல்லாமல் விற்கப்பட்டது (டீலருக்கு, வேறு இடத்தில்)';

  @override
  String get moveUsedOnRepair => 'பழுதுபார்ப்பில் பயன்படுத்தப்பட்டது';

  @override
  String get usePartFromStock => 'ஸ்டாக்கிலிருந்து பாகம் எடு';

  @override
  String get partsUsed => 'பயன்படுத்திய பாகங்கள்';

  @override
  String partUsedSaved(String part) {
    return '$part ஸ்டாக்கிலிருந்து எடுக்கப்பட்டு இந்த வேலையில் சேர்க்கப்பட்டது';
  }

  @override
  String get noPartsInStock =>
      'பயன்படுத்த ஸ்டாக்கில் எதுவும் இல்லை. பொருட்கள் பக்கத்தில் பாகங்களைச் சேர்க்கவும்.';

  @override
  String get gstRateTitle => 'பில்களில் GST';

  @override
  String get gstRateHint =>
      'உங்கள் விலைகளில் உள்ள GST விகிதம். GSTIN இருந்தால் பில்களில் CGST, SGST காட்டப்படும். பழைய போன்கள் சேர்க்கப்படாது (மார்ஜின் திட்டம்). விகிதத்தை உங்கள் கணக்காளரிடம் உறுதிப்படுத்தவும்.';

  @override
  String get gstOff => 'இல்லை';

  @override
  String get hintBrands =>
      'ஒவ்வொரு உள்வரவு மற்றும் கொள்முதல் படிவத்திலும் காட்டப்படும்.';

  @override
  String get hintSuppliers => 'பொருள் சேர்க்கும்போது காட்டப்படும்.';

  @override
  String get hintColours =>
      'கொள்முதல் மற்றும் பொருள் படிவங்களில் காட்டப்படும்.';

  @override
  String get hintCategories => 'பொருட்கள் பட்டியலைக் குழுவாக்கும்.';

  @override
  String get hintComplaintTypes =>
      'ஜாப் கார்டும் இறுதி பில்லும் இவற்றிலிருந்தே உருவாகும்.';

  @override
  String get hintAccessories =>
      'உள்வரவில் டிக் செய்யப்பட்டு, ஜாப் கார்டில் அச்சிடப்படும்.';

  @override
  String get hintLockTypes => 'சாதனம் வந்தபோது எப்படிப் பூட்டப்பட்டிருந்தது.';

  @override
  String get hintRam => 'கொள்முதல் படிவத்தில் காட்டப்படும்.';

  @override
  String get hintExpenseKinds => 'செலவு சேர்க்கும்போது காட்டப்படும்.';

  @override
  String get hintRom => 'கொள்முதல் படிவத்தில் காட்டப்படும்.';

  @override
  String get offlineBanner =>
      'ஆஃப்லைன் — வேலை இந்த போனில் சேமிக்கப்படுகிறது, இணையம் வந்ததும் பதிவேற்றப்படும்.';

  @override
  String photosWaitingUpload(String count) {
    return 'பதிவேற்றக் காத்திருக்கும் புகைப்படங்கள்: $count';
  }

  @override
  String plusFromRepairs(String amount) {
    return '+ பழுதுபார்ப்புகளிலிருந்து $amount';
  }

  @override
  String enquiryWonAs(String ref) {
    return 'பழுதுபார்ப்பு பெறப்பட்டது — விசாரணை வென்றதாகக் குறிக்கப்பட்டது ($ref)';
  }

  @override
  String get tellTheCustomer => 'வாடிக்கையாளரிடம் சொல்';

  @override
  String pricePaidBefore(int count, String paid) {
    return 'இதை முன்பு $count முறை $paid-க்கு வாங்கினோம்';
  }

  @override
  String priceSoldBefore(int count, String avg) {
    return '$count விற்கப்பட்டது, சராசரி $avg';
  }

  @override
  String get homeBuyPhone => 'போன் வாங்க';

  @override
  String get homeEnquiry => 'விசாரணை';

  @override
  String get tabRepairs => 'பழுதுகள்';

  @override
  String get homeTodaysSales => 'இன்றைய விற்பனை';

  @override
  String homeBillsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்கள்',
      one: '1 பில்',
    );
    return '$_temp0';
  }

  @override
  String get homeNewRepair => 'புதிய பழுது';

  @override
  String get homeNeedsAction => 'கவனிக்க வேண்டிய பழுதுகள்';

  @override
  String homeAllCount(int count) {
    return 'எல்லாம் $count';
  }

  @override
  String get homeLate => 'தாமதம்';

  @override
  String get homeDueToday => 'இன்று';

  @override
  String get homeReady => 'தயார்';

  @override
  String get homeJob => 'வேலை';

  @override
  String homeDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாள் தாமதம்',
      zero: 'இன்று தாமதம்',
    );
    return '$_temp0';
  }

  @override
  String homeDueAt(String time) {
    return '$timeக்குள்';
  }

  @override
  String homeAmountDue(String amount) {
    return '$amount பாக்கி';
  }

  @override
  String get homeNothingNeedsAction => 'இப்போது எதுவும் இல்லை';

  @override
  String get homeAlsoToday => 'மற்றவை';

  @override
  String get homeOpenJob => 'திற';

  @override
  String stockDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாள்',
      zero: 'இன்று',
    );
    return '$_temp0';
  }

  @override
  String get saveFailedTitle => 'சேமிக்கப்படவில்லை';

  @override
  String get saveNoInternet =>
      'இணையம் இல்லை. நீங்கள் தட்டச்சு செய்தது அப்படியே உள்ளது — இணையம் வந்ததும் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get saveNotAllowed =>
      'இந்தக் கணக்குக்கு இதைச் சேமிக்க அனுமதி இல்லை. கடை உரிமையாளரிடம் கேளுங்கள்.';

  @override
  String get saveTimedOut =>
      '20 வினாடிகளில் உறுதியாகவில்லை. இணையத்தைச் சரிபார்த்து மீண்டும் சேமிக்கவும்.';

  @override
  String saveFailedReason(String reason) {
    return 'சேமிக்க முடியவில்லை: $reason';
  }

  @override
  String get okButton => 'சரி';

  @override
  String get markReady => 'தயார் எனக் குறி';

  @override
  String get lpHint =>
      'இந்த போனில் மட்டும்: ஒவ்வொரு போனும் தன் ப்ளூடூத் பிரிண்டரைத் தேர்ந்தெடுக்கும். ஸ்டிக்கர் எல்லோருக்கும் ஒன்றே.';

  @override
  String get lpBluetooth => 'ப்ளூடூத் பிரிண்டர்';

  @override
  String get lpPhoneMenu => 'போனின் அச்சு மெனு';

  @override
  String get lpChoose => 'பிரிண்டரைத் தேர்ந்தெடு';

  @override
  String get lpNone => 'பிரிண்டர் தேர்வு செய்யவில்லை';

  @override
  String get lpPairFirst =>
      'இணைக்கப்பட்ட பிரிண்டர் இல்லை. பிரிண்டரை ஆன் செய்து, போனின் ப்ளூடூத் அமைப்பில் இணைத்து, பிறகு திரும்பி வாருங்கள்.';

  @override
  String get lpSize => 'ஸ்டிக்கர் அளவு';

  @override
  String get lpDarkness => 'கருமை';

  @override
  String get lpTest => 'சோதனை லேபிள் அச்சிடு';

  @override
  String get lpTestSent => 'சோதனை லேபிள் பிரிண்டருக்கு அனுப்பப்பட்டது';

  @override
  String get lpRefresh => 'புதுப்பி';

  @override
  String get btNoPrinter =>
      'லேபிள் பிரிண்டர் தேர்வு செய்யவில்லை. அமைப்புகளில் தேர்ந்தெடுங்கள்.';

  @override
  String get btOff =>
      'ப்ளூடூத் அணைந்துள்ளது. ஆன் செய்து மீண்டும் அச்சிடுங்கள்.';

  @override
  String get btPermission =>
      'இந்த ஆப்புக்கு ப்ளூடூத் அனுமதி கொடுத்து மீண்டும் அச்சிடுங்கள்.';

  @override
  String get btConnect =>
      'பிரிண்டரை அடைய முடியவில்லை. வேறு போன் அதைப் பயன்படுத்தலாம்: சிறிது நேரத்தில் மீண்டும் முயலுங்கள். அல்லது அது ஆஃப் ஆக உள்ளதா, போனிலிருந்து தொலைவில் உள்ளதா?';

  @override
  String get btWrite =>
      'பிரிண்டர் லேபிளை ஏற்கவில்லை. ஸ்டிக்கர் ரோலைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get btNiimbotChip =>
      'இந்த பிரிண்டர் சிப் உள்ள NIIMBOT ரோலில் மட்டுமே அச்சிடும். NIIMBOT அல்லது NIIMBOT-க்கு ஏற்ற ரோலைப் போட்டு மீண்டும் முயற்சிக்கவும்.';

  @override
  String get setGroupShop => 'கடை';

  @override
  String get setGroupLists => 'போன் & இருப்பு பட்டியல்கள்';

  @override
  String get setGroupRepairs => 'பழுதுகள்';

  @override
  String get setGroupPrinting => 'அச்சிடுதல்';

  @override
  String get setGroupStaff => 'பணியாளர் & பணம்';

  @override
  String get setGroupOnline => 'ஆன்லைன்';

  @override
  String get setBrandsModels => 'பிராண்டுகள் & மாடல்கள்';

  @override
  String get setMemory => 'RAM & சேமிப்பு';

  @override
  String setBrandsModelsCount(int brands, int models) {
    return '$brands பிராண்டுகள் · $models மாடல்கள்';
  }

  @override
  String setItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count உருப்படிகள்',
      zero: 'காலி',
    );
    return '$_temp0';
  }

  @override
  String get setSearchList => 'இந்தப் பட்டியலில் தேடு';

  @override
  String get setRename => 'பெயர் மாற்று';

  @override
  String setMemoryCount(int ram, int rom) {
    return '$ram RAM அளவுகள் · $rom சேமிப்பு அளவுகள்';
  }

  @override
  String get setAddNew => 'புதியதை தட்டச்சு செய்யவும்';

  @override
  String get whereIsItNow => 'இப்போது எங்கே உள்ளது?';

  @override
  String get trackReceived => 'பெறப்பட்டது';

  @override
  String get trackWorking => 'வேலையில்';

  @override
  String get trackHandedBack => 'திருப்பித் தரப்பட்டது';

  @override
  String sellerSoldBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இதற்கு முன் $count போன் விற்றுள்ளார்',
    );
    return '$_temp0';
  }

  @override
  String get igstTitle => 'வேறு மாநில வாடிக்கையாளர் (IGST)';

  @override
  String get igstHint => 'பில்லில் CGST + SGST-க்கு பதில் IGST காட்டப்படும்.';

  @override
  String get batteryHealthLabel => 'பேட்டரி ஆரோக்கியம் %';

  @override
  String get batteryHealthHelp =>
      'போன் காட்டுவது போல்: iPhone-இல் Settings > Battery > Battery Health. Android-இல் பேட்டரி அல்லது diagnostics ஆப். பார்க்க முடியவில்லை என்றால் காலியாக விடுங்கள்.';

  @override
  String get batteryHealthHint => 'எ.கா. 91';

  @override
  String batteryHealthValue(int percent) {
    return 'பேட்டரி $percent%';
  }

  @override
  String get billQueuedOffline =>
      'இணையம் இல்லை: பில் இந்த போனில் வைக்கப்பட்டுள்ளது; இணையம் வந்ததும் தானாகவே முடிக்கப்படும்.';

  @override
  String get pendingInternet => 'இணையத்திற்காக காத்திருக்கிறது';

  @override
  String get tourRepairAnotherT => 'இரண்டு போன், ஒரே வருகை';

  @override
  String get tourRepairAnotherB =>
      'வாடிக்கையாளர் ஒன்றுக்கு மேற்பட்ட போன் கொண்டு வந்தாரா? மூன்று புள்ளிகளைத் தட்டி, \"சேமித்து இன்னொரு போன் சேர்\": அடுத்த வேலை அவர் விவரங்களுடன் தொடங்கும், இரண்டும் இணைக்கப்படும், ஒரே இறுதி பில்லில் எல்லாம் வரும்.';

  @override
  String get tourBuyAnotherT => 'அதே விற்பவரிடம் இன்னும் போன்கள்';

  @override
  String get tourBuyAnotherB =>
      'ஒருவரிடம் பல போன்கள் வாங்குகிறீர்களா? மூன்று புள்ளிகளைத் தட்டி, \"சேமித்து இன்னொன்று வாங்கு\": விற்பவர், ID, கையொப்பம் தொடரும்; ஒரே உறுதிமொழியில் எல்லா போன்களும் மொத்தத் தொகையுடன் வரும்.';

  @override
  String get tourBillStockT => 'ஸ்டாக்கிலிருந்து போன் தேர்வு';

  @override
  String get tourBillStockB =>
      '\"ஸ்டாக்கிலிருந்து சேர்\" விற்கத் தயாரான போன்களைக் காட்டும். மாடல் அல்லது IMEI டைப் செய்யுங்கள், அல்லது பிராண்டைத் தட்டுங்கள், பிறகு + சேர். பழுதில் உள்ளவை, விற்றவை காரணத்துடன் சாம்பல் நிறத்தில்.';

  @override
  String get tourImportT => 'உங்கள் தொடர்புகளைக் கொண்டு வாருங்கள்';

  @override
  String get tourImportB =>
      'பெயர்கள், எண்களின் பட்டியலை ஒட்டுங்கள் (அல்லது கிளிப்போர்டிலிருந்து படியுங்கள்). ஏற்கனவே உள்ள எண்கள் தவிர்க்கப்படும், யாரும் இருமுறை சேர்க்கப்பட மாட்டார்கள்.';

  @override
  String get importContactsDenied =>
      'போனிலிருந்து இறக்க இந்த ஆப்புக்கு Contacts அனுமதி கொடுங்கள்.';

  @override
  String get importOpenSettings => 'அமைப்புகள்';

  @override
  String get importFileUnreadable =>
      'அந்தக் கோப்பைப் படிக்க முடியவில்லை. .csv அல்லது .vcf கோப்பைப் பயன்படுத்துங்கள்.';

  @override
  String get importTickAll => 'அனைத்தையும் தேர்வு';

  @override
  String get importUntickAll => 'அனைத்தையும் நீக்கு';

  @override
  String get homeSaleSub => 'போன், உபகரணம்';

  @override
  String get homeDaybook => 'தினசரி கணக்கு';

  @override
  String get homeHideAmounts => 'தொகைகளை மறை';

  @override
  String get homeShowAmounts => 'தொகைகளைக் காட்டு';

  @override
  String get homeBenchClear => 'பணிமேசை காலி';

  @override
  String get homeNoCredit => 'நிலுவைக் கடன் இல்லை';

  @override
  String get homeLogLeads => 'வந்தவர்களின் கேள்விகளைப் பதிவு செய்யுங்கள்';

  @override
  String homeDueCustomers(int count) {
    return '$count வாடிக்கையாளர்கள் நிலுவை';
  }

  @override
  String widgetOwed(String amount) {
    return 'வாடிக்கையாளர்கள் தர வேண்டியது $amount';
  }

  @override
  String get expenseTooMuch =>
      'அது ₹9,99,99,999-க்கு மேல் — தொகையைச் சரிபாருங்கள்';

  @override
  String get expenseFutureDay => 'இன்னும் வராத நாளாக இருக்க முடியாது';

  @override
  String get tourWidgetTitle => 'உங்கள் போனின் முகப்புத் திரையிலும்';

  @override
  String get tourWidgetBody =>
      'போனின் முகப்புத் திரையில் காலி இடத்தை அழுத்திப் பிடியுங்கள், Widgets-ஐத் தட்டி, Shop Manager-இல் \"Shop today\"-ஐ இழுத்து வையுங்கள். இன்றைய விற்பனையும் காத்திருக்கும் பழுதுகளும் தெரியும்; பச்சை பொத்தான் புதுப்பிக்கும்.';

  @override
  String get taskBlockPastDue =>
      'இன்றோ அதற்குப் பிறகோ ஒரு நாளைத் தேர்வுசெய்யவும்';

  @override
  String get photoTapToView => 'பார்க்கத் தட்டவும்';

  @override
  String get photoAdd => 'படம் சேர்';

  @override
  String get photoNoneYet => 'இன்னும் படம் இல்லை';

  @override
  String get lockShow => 'காட்டு';

  @override
  String get lockHide => 'மறை';

  @override
  String get lockNone => 'பூட்டு இல்லை';

  @override
  String get lockNotGiven => 'கொடுக்கப்படவில்லை';

  @override
  String get tourTeamInviteT => 'ஒருவரைச் சேர்க்க';

  @override
  String get tourTeamInviteB =>
      'அழை என்பதைத் தட்டி, அவர் உள்நுழையப் போகும் மின்னஞ்சலை டைப் செய்து, பணியாளர் அல்லது நிர்வாகி என்பதைத் தேர்வுசெய்யுங்கள். அந்த மின்னஞ்சலில் அவர் பதிவு செய்ததும் தானாகவே உங்கள் கடையில் சேர்வார் — குறியீடு எதுவும் தேவையில்லை.';

  @override
  String get signatureTapToSign => 'கையொப்பமிட தட்டவும்';

  @override
  String get signatureFullScreen => 'முழுத் திரையில் கையொப்பமிடு';

  @override
  String get signaturePageTitle => 'கையொப்பம்';

  @override
  String get signatureUndo => 'கடைசியை நீக்கு';

  @override
  String get signatureDone => 'முடிந்தது';

  @override
  String get wizDeclaration => 'உறுதிமொழி';

  @override
  String get tourBuySignT => '6 · உறுதிமொழி மற்றும் கையொப்பம்';

  @override
  String get tourBuySignB =>
      'ஒவ்வொரு வரியையும் விற்பவரிடம் படித்துக் காட்டி, அவர் ஒப்புக்கொண்டதையும் அவரது புகைப்பட அடையாள அட்டையைப் பார்த்ததையும் டிக் செய்யுங்கள், பிறகு பெட்டியைத் தட்டுங்கள் — முழுத் திரையில் கையொப்பமிடுவார். கையொப்பம் இல்லாமல் புதிய வாங்குதலைச் சேமிக்க முடியாது.';

  @override
  String widgetRepairs(String amount, int back, int taken) {
    return 'பழுது $amount · $back திருப்பித் தரப்பட்டது · $taken புதிதாக';
  }

  @override
  String widgetNet(String spent, String net) {
    return 'செலவு $spent · நிகரம் $net';
  }

  @override
  String widgetLateJob(String device, String customer, String late) {
    return 'அதிக தாமதம்: $device · $customer · $late';
  }

  @override
  String widgetStock(int phones, int low, int calls) {
    return 'ஸ்டாக்கில் $phones போன் · $low பொருட்கள் குறைவு · இன்று $calls அழைப்பு';
  }

  @override
  String get idPhotosFirst =>
      'முதலில் அடையாள அட்டையின் இரு பக்கங்களையும் சேர்த்து, பிறகு டிக் செய்யுங்கள்';

  @override
  String idFromEarlier(String date) {
    return '$date வாங்குதலின் அடையாள அட்டைப் படங்கள்';
  }

  @override
  String widgetNetOnly(String amount) {
    return 'நிகரம் $amount';
  }

  @override
  String widgetSpentOnly(String amount) {
    return 'செலவு $amount';
  }

  @override
  String get widgetRepairsLabel => 'பழுது';

  @override
  String widgetJobsTitle(int taken, int back) {
    return 'பழுது · $taken வந்தது · $back திருப்பி';
  }

  @override
  String get widgetNoJobs => 'காத்திருக்கும் பழுது இல்லை';

  @override
  String widgetLeft(String time) {
    return '$time உள்ளது';
  }

  @override
  String widgetLateBy(String time) {
    return '$time தாமதம்';
  }

  @override
  String widgetUnitMin(int n) {
    return '$n நிமி';
  }

  @override
  String widgetUnitHour(int n) {
    return '$n மணி';
  }

  @override
  String widgetUnitDay(int n) {
    return '$n நாள்';
  }

  @override
  String widgetChipLate(int n) {
    return '$n தாமதம்';
  }

  @override
  String widgetChipDue(int n) {
    return 'இன்று $n';
  }

  @override
  String widgetChipReady(int n) {
    return '$n தயார்';
  }

  @override
  String widgetStockShort(int phones, int low, int calls) {
    return 'ஸ்டாக் $phones · குறைவு $low · அழைப்பு $calls';
  }

  @override
  String widgetOwedShort(String amount) {
    return 'நிலுவை $amount';
  }

  @override
  String get moreGroupMoney => 'பணம்';

  @override
  String get moreGroupStock => 'ஸ்டாக்';

  @override
  String get moreGroupPeople => 'நபர்கள்';

  @override
  String get moreGroupWork => 'வேலை';

  @override
  String get moreGroupOther => 'மற்றவை';

  @override
  String appBuild(String number, String version) {
    return 'பில்ட் $number · பதிப்பு $version';
  }

  @override
  String appBuildLocal(String version) {
    return 'சோதனை பில்ட் (GitHub இல் இருந்து அல்ல) · பதிப்பு $version';
  }

  @override
  String get updGroup => 'ஆப் அப்டேட்';

  @override
  String get updRow => 'அப்டேட் உள்ளதா பார்';

  @override
  String updYouHave(String build) {
    return 'உங்களிடம் பில்ட் $build உள்ளது';
  }

  @override
  String get updRowChecking => 'புதிய பில்ட் தேடுகிறது';

  @override
  String updRowGetting(String build, String pct) {
    return 'பில்ட் $build டவுன்லோட்: $pct%';
  }

  @override
  String updRowReady(String build) {
    return 'பில்ட் $build இன்ஸ்டால் செய்ய தயார்';
  }

  @override
  String get updRowProblem => 'அப்டேட் ஆகவில்லை. மீண்டும் முயல தட்டவும்';

  @override
  String get updRowOff => 'GitHub பில்ட் மட்டுமே இங்கே அப்டேட் ஆகும்';

  @override
  String get updTitle => 'ஆப் அப்டேட்';

  @override
  String updNewTitle(String build) {
    return 'புதிய பில்ட் $build';
  }

  @override
  String get updChecking => 'புதிய பில்ட் தேடுகிறது...';

  @override
  String updUpToDate(String build) {
    return 'உங்களிடம் புதிய பில்ட் $build உள்ளது.';
  }

  @override
  String updGettingMb(String done, String total) {
    return '$done / $total MB டவுன்லோட் ஆனது';
  }

  @override
  String get updGettingNote =>
      'இதை மூடலாம். ஆப் திறந்திருக்கும் வரை டவுன்லோட் தொடரும்.';

  @override
  String get updReadyBody =>
      'டவுன்லோட் ஆகி சரிபார்க்கப்பட்டது. முதலில் உங்கள் வேலையை சேமிக்கவும்: இன்ஸ்டால் ஆகும்போது ஆப் மூடும். பிறகு போனின் திரையில் Update தட்டவும்.';

  @override
  String get updAllowBody =>
      'போன் ஒருமுறை கேட்கும். Shop Manager க்கு \"Allow from this source\" ஐ ஆன் செய்து, இங்கே திரும்பி வாருங்கள்.';

  @override
  String get updInstall => 'இன்ஸ்டால்';

  @override
  String get updLater => 'பிறகு';

  @override
  String get updClose => 'மூடு';

  @override
  String get updTryAgain => 'மீண்டும் முயல்';

  @override
  String get updOpenSetting => 'செட்டிங் திற';

  @override
  String get updNoInternet =>
      'இன்டர்நெட் இல்லை. இன்டர்நெட் வந்ததும் ஆப் மீண்டும் முயலும்.';

  @override
  String get updCheckFailed =>
      'புதிய பில்ட் பார்க்க முடியவில்லை. சிறிது நேரம் கழித்து முயலவும்.';

  @override
  String get updDownloadFailed =>
      'டவுன்லோட் நின்றது. மீண்டும் முயல் தட்டவும். நின்ற இடத்திலிருந்து தொடரும்.';

  @override
  String get updBadFile =>
      'டவுன்லோட் ஆன ஃபைல் சரியில்லை, அதனால் நீக்கப்பட்டது. மீண்டும் முயல் தட்டவும்.';

  @override
  String updNoSpace(String mb) {
    return 'போனில் இன்னும் $mb MB இடம் தேவை. இடத்தை காலி செய்து, மீண்டும் முயல் தட்டவும்.';
  }

  @override
  String get updInstallFailed =>
      'போனின் இன்ஸ்டால் திரை திறக்கவில்லை. மீண்டும் முயல் தட்டவும்.';

  @override
  String get updOff =>
      'இது சோதனை பில்ட், GitHub இல் இருந்து அல்ல, அதனால் இங்கே அப்டேட் ஆகாது.';

  @override
  String get openSaved => 'திற';

  @override
  String get promiseToday => 'இன்று';

  @override
  String get promiseTomorrow => 'நாளை';

  @override
  String promiseInDays(int n) {
    return '$n நாட்கள்';
  }

  @override
  String get promiseWeek => '1 வாரம்';

  @override
  String technicianNotLinked(String name) {
    return '$name (இணைக்கப்படவில்லை)';
  }

  @override
  String get technicianChange => 'மாற்று';

  @override
  String technicianChanged(String name) {
    return 'டெக்னீஷியன்: $name';
  }

  @override
  String get technicianPickHint =>
      'இந்த வேலையின் நினைவூட்டல்களும் அலாரங்களும் அவர்களின் போனுக்கு வரும்.';

  @override
  String get reminderMorningMineTitle => 'இன்றைய உங்கள் பழுதுகள்';

  @override
  String alarmHourTitle(String device) {
    return '1 மணி நேரத்தில் கொடுக்க வேண்டும்: $device';
  }

  @override
  String alarmDueTitle(String device) {
    return 'இப்போது கொடுக்க வேண்டும், இன்னும் தயாரில்லை: $device';
  }

  @override
  String assignedTitle(String device) {
    return 'உங்களுக்கு புதிய பழுது: $device';
  }

  @override
  String assignedBody(String customer, String when) {
    return '$customer · கொடுக்கும் நேரம் $when';
  }

  @override
  String get settingsRepairAlarms => 'பழுது அலாரங்கள்';

  @override
  String get settingsRepairAlarmsHelp =>
      'ஒவ்வொரு டெக்னீஷியனின் போனிலும்: அவருக்குக் கொடுக்கப்பட்ட பழுது, வாக்களித்த நேரத்திற்கு 1 மணி நேரம் முன் ஒரு அலாரம், நேரம் வந்தும் தயாராகவில்லை என்றால் இன்னொன்று. டெக்னீஷியன் இல்லாத பழுது அட்மின்களின் போனில் ஒலிக்கும்.';

  @override
  String get notSigned => 'கையொப்பம் இல்லை';

  @override
  String agreedOn(String date) {
    return '$date அன்று ஒப்புக்கொண்டார்';
  }

  @override
  String get notAgreed => 'ஒப்புக்கொள்ளவில்லை';

  @override
  String get idNotChecked => 'அடையாள அட்டை சரிபார்க்கப்படவில்லை';

  @override
  String technicianMe(String name) {
    return '$name (நான்)';
  }

  @override
  String get showPassword => 'கடவுச்சொல்லைக் காட்டு';

  @override
  String get hidePassword => 'கடவுச்சொல்லை மறை';

  @override
  String get pickTimeTitle => 'நேரத்தைத் தேர்வுசெய்யவும்';

  @override
  String get pickTimeDone => 'முடிந்தது';

  @override
  String get pickTimeButton => 'நேரம்';

  @override
  String get historyTitle => 'வரலாறு';

  @override
  String get historyReceived => 'பெறப்பட்டது';

  @override
  String historyTechnician(String name) {
    return '$name க்கு கொடுக்கப்பட்டது';
  }

  @override
  String get historyTechnicianNone => 'டெக்னீஷியன் நீக்கப்பட்டார்';

  @override
  String historyStatus(String status) {
    return 'நிலை: $status';
  }

  @override
  String historyPrice(String amount) {
    return 'இறுதி விலை $amount';
  }

  @override
  String get historyHandedBack => 'திருப்பிக் கொடுக்கப்பட்டது';

  @override
  String historyHandedBackPaid(String amount) {
    return 'திருப்பிக் கொடுக்கப்பட்டது · $amount வசூல்';
  }

  @override
  String get historyReturned => 'பழுது பார்க்காமல் திருப்பப்பட்டது';

  @override
  String historyBy(String name) {
    return '$name';
  }

  @override
  String get tabMyJobs => 'என் வேலைகள்';

  @override
  String readyTitle(String device) {
    return 'தயார்: $device';
  }

  @override
  String readyBody(String customer, String by) {
    return '$customer · $by தயார் செய்தார்';
  }

  @override
  String reportBestDay(String day, String amount) {
    return 'சிறந்த நாள் $day · $amount';
  }

  @override
  String get reportTapDay => 'ஒரு நாளைத் தட்டிப் பாருங்கள்';

  @override
  String reportDayLine(String day, String amount, String bills) {
    return '$day · $amount · $bills';
  }

  @override
  String get reportWhatTheyMean => 'இந்த எண்கள் என்ன சொல்கின்றன';

  @override
  String reportWeekOf(String day) {
    return '$day வாரம்';
  }

  @override
  String reportPhonesSoldFor(String sold, String cost) {
    return 'போன்கள் விற்றது $sold · செலவு $cost';
  }

  @override
  String get tileFromStock => 'போன்';

  @override
  String get tileProduct => 'பொருள்';

  @override
  String get tileOtherItem => 'மற்ற பொருள்';

  @override
  String get tileRepair => 'பழுது';

  @override
  String get tileRepairDone => 'பழுது முடிந்தது';

  @override
  String get tileLabel => 'லேபிள்';

  @override
  String tileLabelNumber(String number) {
    return 'லேபிள் $number';
  }

  @override
  String get tileDeclaration => 'உறுதிமொழி';

  @override
  String get soldElsewhere => 'வேறு இடத்தில் விற்றது (பில் இல்லை)';

  @override
  String get repairDoneTitle => 'பழுது முடிந்தது: மீண்டும் விற்பனைக்கு';

  @override
  String get repairDoneCost => 'பழுதுக்கான செலவு';

  @override
  String get repairDoneWhat => 'என்ன செய்யப்பட்டது';

  @override
  String repairDoneCostNow(String amount) {
    return 'இந்த போன் இப்போது உங்களுக்கு $amount ஆனது';
  }

  @override
  String repairDoneFromJob(String amount) {
    return 'பழுது வேலையின் பாகங்களும் வேலையும்: $amount, அதன் செலவில் சேர்க்கப்படும்';
  }

  @override
  String get repairDoneOtherCost => 'வேறு ஏதேனும் செலவு';

  @override
  String get repairDonePrice => 'விற்கும் விலை';

  @override
  String get repairDonePriceHint =>
      'பழைய விலையுடன் பழுதுச் செலவு, லாபம் மாறாமல் இருக்க';

  @override
  String repairDoneProfit(String amount) {
    return 'இந்த விலையில் லாபம்: $amount';
  }

  @override
  String get repairDoneSave => 'சேமித்து விற்பனைக்கு வை';

  @override
  String get repairDoneWhatNeeded => 'என்ன செய்யப்பட்டது என்று சொல்லுங்கள்';

  @override
  String get repairDonePriceNeeded => 'விற்கும் விலை தேவை';

  @override
  String alarmLateTitle(String device) {
    return 'தாமதம், தயாரில்லை: $device';
  }

  @override
  String get photoShrinking => 'சிறிதாக்குகிறது…';

  @override
  String get photoUploadingStart => 'பதிவேற்றுகிறது…';

  @override
  String photoUploading(int percent) {
    return 'பதிவேற்றுகிறது $percent%';
  }

  @override
  String get photoSaved => 'படம் சேமிக்கப்பட்டது';

  @override
  String get photoTitle => 'படம்';

  @override
  String get photoZoomHint =>
      'பெரிதாக்க இரு விரல்களால் விரிக்கவும் அல்லது இருமுறை தட்டவும்';

  @override
  String get photoDetails => 'விவரங்கள்';

  @override
  String get photoFileSize => 'கோப்பு அளவு';

  @override
  String get photoPixels => 'பட அளவு';

  @override
  String get photoTakenAt => 'எடுத்தது';

  @override
  String get photoTakenBy => 'எடுத்தவர்';

  @override
  String get photoFrom => 'எங்கிருந்து';

  @override
  String get photoFromCamera => 'கேமரா';

  @override
  String get photoFromGallery => 'கேலரி';

  @override
  String get photoOriginalSize => 'சிறிதாக்கும் முன்';

  @override
  String get photoPrivate =>
      'இந்தக் கடையின் ஊழியர்கள் மட்டுமே பார்க்க முடியும்';

  @override
  String get photoRemove => 'படத்தை நீக்கு';

  @override
  String get photoLoadFailed =>
      'இந்தப் படத்தைத் திறக்க முடியவில்லை. இணையத்தைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get sendToRepairTitle => 'பழுதுக்கு அனுப்பு';

  @override
  String get sendToRepairWhat => 'என்ன கோளாறு';

  @override
  String get sendToRepairBy => 'தயாராக வேண்டியது';

  @override
  String get sendToRepairNeedWhat => 'குறைந்தது ஒரு கோளாறைத் தேர்ந்தெடுக்கவும்';

  @override
  String get sendToRepairSave => 'பழுதுகளுக்கு அனுப்பு';

  @override
  String get shopStockCustomer => 'கடை சரக்கு';

  @override
  String get sentToRepair => 'பழுதுகளுக்கு அனுப்பப்பட்டது';

  @override
  String get stockRepairNeedsChecks =>
      'முதலில் அதன் பழுது பக்கத்தில் சரிபார்ப்புப் பட்டியலை டிக் செய்யவும்';

  @override
  String get stockChecksDone => 'சரிபார்ப்பு முடிந்தது';

  @override
  String get stockRepairChecked =>
      'சரிபார்ப்பு முடிந்தது. செலவும் விலையும் சேர்க்க \'பழுது முடிந்தது\' தட்டவும்.';

  @override
  String get stockDoChecks => 'சரிபார்ப்பு செய்';

  @override
  String get stockOpenPhone => 'போனைத் திற';

  @override
  String get reasonReturned => 'வாடிக்கையாளர் திருப்பித் தந்தார்';

  @override
  String get reasonWrongItem => 'தவறான பொருள்';

  @override
  String get reasonBillMistake => 'பில்லில் தவறு';

  @override
  String get refundGivenBack => 'திருப்பித் தந்தது';

  @override
  String get refundNeedAmount =>
      'எவ்வளவு திருப்பித் தரப்படுகிறது என்று சொல்லுங்கள் (இல்லையெனில் 0)';

  @override
  String refundShopKeeps(String amount) {
    return 'கடை வைத்துக்கொள்வது $amount';
  }

  @override
  String refundTooMuch(String amount) {
    return 'செலுத்தியதை விட அதிகம் கூடாது: $amount';
  }

  @override
  String get figKept => 'திருப்பியதில் வைத்தது';

  @override
  String get figKeptNote =>
      'செலுத்தியதை விடக் குறைவாகத் திருப்பித் தந்த பில்கள்';

  @override
  String get paidNowLabel => 'இப்போது கொடுத்தது';

  @override
  String get paidNowHelp =>
      'முழுதும் கொடுத்தால் காலியாக விடவும். குறைவு என்றால் முன்பணம்; மீதியை போன் பக்கத்திலிருந்து கொடுக்கலாம்.';

  @override
  String get paySeller => 'விற்றவருக்குக் கொடு';

  @override
  String get paySellerTitle => 'விற்றவருக்குப் பணம் கொடு';

  @override
  String get paidSeller => 'விற்றவருக்குக் கொடுக்கப்பட்டது';

  @override
  String get reportPhonesBought => 'வாங்கிய போன்கள் (விற்றவருக்குக் கொடுத்தது)';

  @override
  String get reportOwedToSellers => 'விற்றவர்களுக்கு இன்னும் தர வேண்டியது';

  @override
  String balanceToSeller(String amount) {
    return 'விற்றவருக்குப் பின்னர் தர வேண்டியது: $amount';
  }

  @override
  String owedToSellerLine(String amount) {
    return 'விற்றவருக்குத் தர வேண்டியது: $amount';
  }

  @override
  String paySellerTooMuch(String amount) {
    return 'தர வேண்டியதை விட அதிகம் கூடாது: $amount';
  }

  @override
  String get amountNeeded => 'தொகையை உள்ளிடவும்';

  @override
  String get setGroupMoney => 'பணம்';

  @override
  String get setDiscounts => 'தள்ளுபடிகள்';

  @override
  String get setDiscountsNone => 'இல்லை';

  @override
  String get setDiscountsHint =>
      'பில்லில் ஒரே தட்டலில் தேர்ந்தெடுக்கலாம்: ஒவ்வொரு வரியிலும் அந்த சதவீதம் குறையும்.';

  @override
  String get setDiscountAdd => 'தள்ளுபடி சேர்';

  @override
  String get setDiscountName => 'பெயர் (குடும்பம், நண்பர்கள்…)';

  @override
  String get setDiscountPercent => 'தள்ளுபடி சதவீதம்';

  @override
  String get setDiscountNeedName => 'பெயர் தேவை';

  @override
  String get setDiscountNeedPercent => '1 முதல் 90% வரை';

  @override
  String get setRewards => 'வாலட் புள்ளிகள்';

  @override
  String get setRewardsOff => 'அணைக்கப்பட்டது';

  @override
  String get setRewardsHint =>
      'பதிவுள்ள வாடிக்கையாளர் செலுத்தும் தொகைக்கு புள்ளிகள் பெறுவார்; அவை அடுத்த பில்லில் தள்ளுபடியாக வாலட்டில் சேரும். புள்ளிகளை அணைக்க \'ஒவ்வொரு\' காலியாக விடவும்.';

  @override
  String get setRewardEvery => 'ஒவ்வொரு (₹ செலுத்தியது)';

  @override
  String get setRewardPoints => 'கிடைக்கும் புள்ளிகள்';

  @override
  String get setRewardValue => '1 புள்ளி = ₹';

  @override
  String get saved => 'சேமிக்கப்பட்டது';

  @override
  String get discountFor => 'யாருக்கான தள்ளுபடி';

  @override
  String get discountNone => 'இல்லை';

  @override
  String setRewardsExample(String amount) {
    return '₹1,000 பில்லுக்கு வாலட்டில் $amount கிடைக்கும்';
  }

  @override
  String walletEarned(String amount) {
    return 'வாலட்டில் $amount சேர்க்கப்பட்டது';
  }

  @override
  String setRewardsRule(String every, String points, String value) {
    return '₹$every = $points புள்ளி, 1 புள்ளி = ₹$value';
  }

  @override
  String get readTapTheRight =>
      'ஒன்றுக்கு மேற்பட்ட எண்கள் படிக்கப்பட்டன. சரியானதைத் தட்டவும்.';

  @override
  String get changePrice => 'விலை அல்லது தள்ளுபடியை மாற்று';

  @override
  String get removeLine => 'பில்லில் இருந்து நீக்கு';

  @override
  String get priceEach => 'ஒன்றின் விலை';

  @override
  String get priceNeeded => 'விலை தேவை';

  @override
  String lineTotalIs(String amount) {
    return 'இந்த வரி: $amount';
  }

  @override
  String get walletCreditIsFree =>
      'இங்கே பணம் வாங்கப்படுவதில்லை: இது கடை தரும் கிரெடிட். செலுத்தும் பணம் பில் மூலம் செல்லும்.';

  @override
  String get walletNothingBack => 'எதுவும் திருப்பித் தரவில்லை';

  @override
  String get walletCashBack => 'பணமாகத் திருப்பி';

  @override
  String get walletUpiBack => 'UPI-யில் திருப்பி';

  @override
  String get discardBillTitle => 'இந்த பில்லை நீக்கவா?';

  @override
  String get discardBillBody =>
      'இதிலுள்ள வாடிக்கையாளரும் பொருட்களும் நீங்கும்.';

  @override
  String get givenBackLabel => 'திருப்பித் தந்தது';

  @override
  String get wholeNumbersOnly => 'முழு எண்கள் மட்டும்';

  @override
  String get changeGivenBack => 'திருப்பிக் கொடுத்த மீதி';

  @override
  String financePays(String company) {
    return '$company செலுத்துவது';
  }

  @override
  String get refundSameWays => 'வந்த வழியே திருப்பி';

  @override
  String get notThisCustomer => 'இந்த வாடிக்கையாளர் இல்லை';

  @override
  String get pointsOffHint =>
      'வாலட் புள்ளிகள் அணைக்கப்பட்டுள்ளன. உரிமையாளர் அமைப்புகள் > பணம் இல் இயக்கலாம்.';

  @override
  String get pointsNeedCustomer =>
      'புள்ளிகள் பதிவுள்ள வாடிக்கையாளருக்கே: எண்ணால் தேர்ந்தெடுக்கவும்.';

  @override
  String pointsThisBill(String amount) {
    return 'இந்த பில் அவர்கள் வாலட்டில் $amount சேர்க்கும்';
  }

  @override
  String get addAnotherModel => 'இன்னொரு மாடல் சேர்';

  @override
  String get maximumBudget => 'அதிகபட்ச பட்ஜெட்';

  @override
  String get thankYouTitle => 'WhatsApp-ல் நன்றி சொல்லவா?';

  @override
  String get notNow => 'இப்போது வேண்டாம்';

  @override
  String get sendOnWhatsApp => 'WhatsApp-ல் அனுப்பு';

  @override
  String thankYouSale(String shop, String invoice, String amount) {
    return '$shop-ல் வாங்கியதற்கு நன்றி! பில் $invoice: $amount. எப்போதும் உதவ மகிழ்ச்சி.';
  }

  @override
  String thankYouPurchase(String shop, String phone, String amount) {
    return 'உங்கள் $phone-ஐ $shop-க்கு விற்றதற்கு நன்றி. உங்களுக்குக் கொடுத்தது: $amount.';
  }

  @override
  String get navAttendance => 'வருகைப் பதிவு';

  @override
  String get attAbsent => 'வரவில்லை';

  @override
  String get attAddPunch => 'கையால் பதிவு சேர்';

  @override
  String get attApprove => 'ஒப்புக்கொள்';

  @override
  String get attApproved => 'ஒப்புக்கொண்டது';

  @override
  String get attAskOwnerTitle => 'உரிமையாளருக்கு அனுப்பு';

  @override
  String get attByOwner => 'உரிமையாளர் பதிவு';

  @override
  String get attClearHours => 'நேரத்தை அழி';

  @override
  String get attCloses => 'மூடும் நேரம்';

  @override
  String get attDaysWorked => 'வேலை நாட்கள்';

  @override
  String get attForgot => 'பதிய மறந்தீர்களா? உரிமையாளரிடம் கேளுங்கள்';

  @override
  String get attFri => 'வெள்ளி';

  @override
  String get attGrace => 'தாமதமாகக் கணக்கிடாத நிமிடங்கள்';

  @override
  String get attHalfDay => 'அரை நாள்';

  @override
  String get attHalfDayTitle => 'அரை நாள்';

  @override
  String get attHalfDays => 'அரை நாட்கள்';

  @override
  String get attHours => 'மணி நேரம்';

  @override
  String get attHoursHint =>
      'தாமதம் குறிக்க திறக்கும் நேரம், கூடுதல் நேரத்துக்கு மூடும் நேரம். அமைக்கவில்லை என்றால் எதுவும் குறிக்கப்படாது.';

  @override
  String get attHoursTitle => 'கடை நேரம்';

  @override
  String get attIn => 'உள்ளே';

  @override
  String get attLateAmount => 'நிலையான தொகை';

  @override
  String get attLateAmountBox => 'ஒவ்வொரு தாமதத்துக்கும் கழிப்பது';

  @override
  String get attLateHalfDay => 'சில முறைக்குப் பின் அரை நாள்';

  @override
  String get attLateMarks => 'தாமதங்கள்';

  @override
  String get attLateNone => 'குறித்தால் மட்டும்';

  @override
  String get attLateTitle => 'தாமதத்துக்கு என்ன';

  @override
  String get attLocationCheck => 'கடையில் மட்டும் பதிவு';

  @override
  String get attLocationHint =>
      'இடம் பதிவு செய்யும் நேரத்தில் மட்டுமே படிக்கப்படும், பின்னணியில் இல்லை.';

  @override
  String get attLocationTitle => 'இடம்';

  @override
  String get attMocked => 'போலி இடம் கண்டறியப்பட்டது. பதிவு சேமிக்கப்படவில்லை.';

  @override
  String get attMon => 'திங்கள்';

  @override
  String get attNextMonth => 'அடுத்த மாதம்';

  @override
  String get attNoFix =>
      'இடத்தைப் படிக்க முடியவில்லை. இருப்பிடத்தை இயக்கி மீண்டும் முயலவும்.';

  @override
  String get attNoPunches => 'இந்த மாதம் பதிவுகள் இல்லை';

  @override
  String get attNoRequests => 'காத்திருப்பது எதுவும் இல்லை';

  @override
  String get attNotInYet => 'இன்னும் வரவில்லை';

  @override
  String get attNotSet => 'அமைக்கவில்லை';

  @override
  String get attOff => 'இந்தக் கடைக்கு வருகைப் பதிவு இயக்கப்படவில்லை.';

  @override
  String get attOff2 => 'அணை';

  @override
  String get attOpenDay => 'திறந்தது: வெளியேறும் பதிவு இல்லை';

  @override
  String get attOpenDays => 'வெளியேறும் பதிவு இல்லாத நாட்கள்';

  @override
  String get attOpens => 'திறக்கும்';

  @override
  String get attOtherTime => 'வேறு நேரம்';

  @override
  String get attOut => 'வெளியே';

  @override
  String get attOvertime => 'கூடுதல் நேரம்';

  @override
  String get attOvertimeBox => 'மூடிய பின் ஒரு மணிக்கு';

  @override
  String get attOvertimeHint => 'காலியாக இருந்தால் கூடுதல் நேரம் இல்லை.';

  @override
  String get attOvertimeTitle => 'கூடுதல் நேரம்';

  @override
  String get attPayDays26 => '26-ஆல் வகு';

  @override
  String get attPayDays30 => '30-ஆல் வகு';

  @override
  String get attPayDaysHint =>
      'மாதச் சம்பளம் ஒரு நாள் சம்பளமாக. 26 என்றால் வார விடுமுறை சம்பள நாள் அல்ல.';

  @override
  String get attPayDaysMonth => 'மாதத்தின் நாட்கள்';

  @override
  String get attPayDaysTitle => 'மாதச் சம்பளம் ஒரு நாளுக்கு';

  @override
  String get attPrevMonth => 'முந்தைய மாதம்';

  @override
  String get attPunchIn => 'உள்ளே பதி';

  @override
  String get attPunchOut => 'வெளியே பதி';

  @override
  String get attPunchedIn => 'உள்ளே பதிந்தது';

  @override
  String get attPunchedOut => 'வெளியே பதிந்தது';

  @override
  String get attRadius => 'கடையிலிருந்து அனுமதித்த தூரம்';

  @override
  String get attReasonForgot => 'பதிய மறந்தது';

  @override
  String get attReasonNoLocation => 'இடத்தைப் படிக்க முடியவில்லை';

  @override
  String get attReasonOffline =>
      'இணையம் இல்லை: நேரத்தைச் சரிபார்க்க முடியவில்லை';

  @override
  String get attReasonOutside => 'கடையில் இல்லை';

  @override
  String get attRefuse => 'மறு';

  @override
  String get attRequests => 'உங்களுக்காகக் காத்திருப்பவை';

  @override
  String get attSat => 'சனி';

  @override
  String get attSendToOwner => 'அனுப்பு';

  @override
  String get attSentToOwner => 'உரிமையாளருக்கு அனுப்பப்பட்டது';

  @override
  String get attSettingsHint =>
      'இங்குள்ள அனைத்தும் நீங்கள் அமைக்கும் வரை அணைந்திருக்கும். ஊழியர்கள் எந்த அமைப்பும் இல்லாமல் பதியலாம்.';

  @override
  String get attSpotNeeded =>
      'கடையின் இடத்தை அமைக்கவும், இல்லையெனில் சரிபார்ப்பு வேலை செய்யாது.';

  @override
  String get attSpotSaved => 'கடையின் இடம் சேமிக்கப்பட்டது';

  @override
  String get attSpotSet => 'கடையின் இடத்தை அமை (கடையில் நின்று)';

  @override
  String get attSpotSetAgain => 'கடையின் இடத்தை மீண்டும் அமை';

  @override
  String get attStrayOut => 'உள்ளே இல்லாமல் வெளியே';

  @override
  String get attSummary => 'இந்த மாதம்';

  @override
  String get attSun => 'ஞாயிறு';

  @override
  String get attThu => 'வியாழன்';

  @override
  String get attTue => 'செவ்வாய்';

  @override
  String get attVoid => 'கோடிடு';

  @override
  String get attVoidTitle => 'இந்தப் பதிவைக் கோடிடவா?';

  @override
  String get attWed => 'புதன்';

  @override
  String get attWeeklyOff => 'வார விடுமுறை';

  @override
  String get attWeeklyOffTitle => 'வார விடுமுறை நாட்கள்';

  @override
  String get attWhen => 'எப்போது';

  @override
  String get attWhoIsIn => 'இன்று';

  @override
  String get attTapForCalendar =>
      'ஒருவரின் மாத நாட்காட்டியையும் சம்பளத்தையும் பார்க்க, அவர் பெயரைத் தொடவும்.';

  @override
  String attEveryNLate(int n) {
    return 'ஒவ்வொரு $n தாமதத்துக்கும்';
  }

  @override
  String attInSince(String time) {
    return '$time முதல் உள்ளே';
  }

  @override
  String attLateBy(int min) {
    return '$min நிமி தாமதம்';
  }

  @override
  String attMinutes(int n) {
    return '$n நிமி';
  }

  @override
  String attOutAt(String time) {
    return '$time-க்கு வெளியே';
  }

  @override
  String attUnderHours(num h) {
    return '$h மணிக்குக் கீழ்';
  }

  @override
  String attVoided(String why) {
    return 'கோடிட்டது: $why';
  }

  @override
  String attWaitingOwner(int n) {
    return '$n உரிமையாளருக்காகக் காத்திருக்கிறது';
  }

  @override
  String get change => 'மாற்று';

  @override
  String get salAddLine => 'போனஸ் அல்லது பிடித்தம்';

  @override
  String get salAdvance => 'முன்பணம்';

  @override
  String get salAdvances => 'இந்த மாத முன்பணம்';

  @override
  String get salBonus => 'போனஸ் (+)';

  @override
  String get salDaily => 'தினசரி';

  @override
  String get salDeduction => 'பிடித்தம் (−)';

  @override
  String get salGiveAdvance => 'முன்பணம் கொடு';

  @override
  String get salGross => 'வேலை நாட்களுக்கான சம்பளம்';

  @override
  String get salHourly => 'மணி நேர';

  @override
  String get salLineWhat => 'எதற்காக';

  @override
  String get salMarkPaid => 'கொடுத்ததாகக் குறி';

  @override
  String get salMonthly => 'மாதாந்திர';

  @override
  String get salNegative =>
      'சம்பளத்திலிருந்து கழிக்க வேண்டியது சம்பளத்தை விட அதிகம்.';

  @override
  String get salNet => 'கொடுக்க வேண்டியது';

  @override
  String get salNoRate => 'சம்பளம் இன்னும் அமைக்கவில்லை';

  @override
  String get salNotYet => 'இன்னும் கணக்கிடவில்லை';

  @override
  String get salOvertime => 'கூடுதல் நேரம்';

  @override
  String get salRate => 'விகிதம்';

  @override
  String get salSave => 'மாதத்தைச் சேமி';

  @override
  String get salSetRate => 'சம்பளம் அமை';

  @override
  String get salTitle => 'சம்பளம்';

  @override
  String salLate(int n) {
    return 'தாமதங்கள் ($n)';
  }

  @override
  String salOpenDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'வெளியேறும் பதிவு இல்லாத $n நாட்கள்: முதலில் சரிசெய்யவும்',
      one: 'வெளியேறும் பதிவு இல்லாத 1 நாள்: முதலில் சரிசெய்யவும்',
    );
    return '$_temp0';
  }

  @override
  String salPaidOn(String day, String method) {
    return '$day அன்று கொடுக்கப்பட்டது · $method';
  }

  @override
  String salPayTitle(String amount) {
    return '$amount கொடு';
  }

  @override
  String salRateIs(String basis, String amount) {
    return '$basis: $amount';
  }

  @override
  String get patternDrawButton => 'பேட்டர்னை வரை';

  @override
  String get patternRedraw => 'மீண்டும் வரை';

  @override
  String get patternFourDots => 'பேட்டர்ன் குறைந்தது 4 புள்ளிகளை இணைக்கும்';

  @override
  String get done => 'முடிந்தது';

  @override
  String get imeiOffPhoneHint => 'பெட்டியில் அல்ல, போனில் (*#06#)';

  @override
  String get reasonNoParts => 'பாகங்கள் கிடைக்கவில்லை';

  @override
  String get reasonCustomerDeclined => 'வாடிக்கையாளர் வேண்டாம் என்றார்';

  @override
  String get reasonCannotRepair => 'பழுது பார்க்க முடியாது';

  @override
  String get reasonTooCostly => 'அதிக செலவு';

  @override
  String get reasonNewStock => 'புதிய சரக்கு';

  @override
  String get reasonDamaged => 'சேதம்';

  @override
  String get reasonLost => 'தொலைந்தது';

  @override
  String get reasonCountedAgain => 'மீண்டும் எண்ணியது';

  @override
  String get reasonBackToSupplier => 'சப்ளையருக்குத் திருப்பியது';

  @override
  String get reasonGoodwill => 'நல்லெண்ணம்';

  @override
  String get reasonGift => 'பரிசு';

  @override
  String get reasonRefund => 'திருப்பிக் கொடுத்தது';

  @override
  String get reasonCorrection => 'திருத்தம்';

  @override
  String get reasonWrongPerson => 'தவறான நபர்';

  @override
  String get reasonWrongTime => 'தவறான நேரம்';

  @override
  String get reasonTappedTwice => 'இருமுறை தட்டியது';

  @override
  String get changeHowGiven => 'மீதி எப்படிக் கொடுக்கப்பட்டது?';

  @override
  String makeRoleQuestion(String name, String role) {
    return '$name-ஐ $role ஆக்கவா?';
  }

  @override
  String get makeAdminBody =>
      'அவர்கள் அடக்க விலை, லாபம், அறிக்கைகளைப் பார்ப்பார்கள்; அமைப்புகளையும் பணியாளர்களையும் மாற்றலாம்.';

  @override
  String get makeStaffBody =>
      'இனி அவர்கள் அறிக்கைகளைப் பார்க்கவோ அமைப்புகள், பணியாளர்களை மாற்றவோ முடியாது.';

  @override
  String get changeRole => 'மாற்று';

  @override
  String memberActionsFor(String name) {
    return '$name-க்கான விருப்பங்கள்';
  }

  @override
  String get discardChangesTitle => 'மாற்றங்களைக் கைவிடவா?';

  @override
  String get discardChangesBody => 'இங்கே மாற்றியவை சேமிக்கப்படாது.';

  @override
  String get discardChangesYes => 'கைவிடு';

  @override
  String get keepEditing => 'தொடர்ந்து திருத்து';

  @override
  String get reasonReturnedByCustomer => 'வாடிக்கையாளர் திருப்பியது';

  @override
  String rowDue(String date) {
    return 'தர வேண்டியது $date';
  }

  @override
  String rowHandedBack(String date) {
    return 'கொடுத்தது $date';
  }

  @override
  String reportRefundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count திருப்பங்கள்',
      one: '1 திருப்பம்',
    );
    return '$_temp0';
  }

  @override
  String historyPart(String part) {
    return 'பயன்படுத்திய பாகம்: $part';
  }

  @override
  String historyPartRemoved(String part) {
    return 'நீக்கிய பாகம்: $part';
  }

  @override
  String get removePart => 'பாகத்தை நீக்கு';

  @override
  String get removePartTitle => 'எந்தப் பாகம் நீக்க வேண்டும்?';

  @override
  String removePartBody(String part) {
    return '$part மீண்டும் ஸ்டாக்கில் சேரும், இந்த வேலையிலிருந்து நீங்கும்.';
  }

  @override
  String partRemovedSaved(String part) {
    return '$part மீண்டும் ஸ்டாக்கில் சேர்க்கப்பட்டது';
  }

  @override
  String belowCost(String amount) {
    return 'அடக்க விலையை விட $amount குறைவு';
  }

  @override
  String get saveInvite => 'அழைப்பைச் சேமி';

  @override
  String get logoutQuestion => 'இந்த போனிலிருந்து வெளியேறவா?';

  @override
  String get logoutBody =>
      'மீண்டும் உள்ளே வர மின்னஞ்சலும் கடவுச்சொல்லும் வேண்டும்.';

  @override
  String get stayLoggedIn => 'இருக்கட்டும்';

  @override
  String get advanceHowBack => 'முன்பணம் எப்படித் திருப்பித் தரப்பட்டது?';

  @override
  String labelSentAgain(String number) {
    return 'லேபிள் $number மீண்டும் பிரிண்டருக்கு அனுப்பப்பட்டது';
  }

  @override
  String labelAssignedSent(String number) {
    return 'லேபிள் $number ஒதுக்கப்பட்டு பிரிண்டருக்கு அனுப்பப்பட்டது';
  }

  @override
  String labelStillIs(String problem, String number) {
    return '$problem — லேபிள் இன்னும் $number';
  }

  @override
  String withdrawInviteQuestion(String email) {
    return '$email-க்கான அழைப்பைத் திரும்பப் பெறவா?';
  }

  @override
  String get reasonAddedByMistake => 'தவறாகச் சேர்க்கப்பட்டது';

  @override
  String get reasonPaidOut => 'வாடிக்கையாளருக்குத் திருப்பித் தரப்பட்டது';

  @override
  String get deleteAloneWarning =>
      'இந்தக் கடையில் நீங்கள் மட்டுமே இருக்கிறீர்கள். இனி யாராலும் இதைத் திறக்க முடியாது. கடையை வைத்திருக்க, முதலில் ஒருவரை அழைத்து அட்மின் ஆக்குங்கள்.';

  @override
  String deleteOwnerHandover(String name) {
    return 'இனி இந்தக் கடை $name-க்குச் சொந்தமாகும்.';
  }

  @override
  String get passwordNeededToDelete =>
      'உறுதிப்படுத்த உங்கள் கடவுச்சொல்லை டைப் செய்யவும்';

  @override
  String taskGivenToLeaver(String name) {
    return '$name கடையை விட்டுவிட்டார் — இந்தப் பணியை இப்போது யாரும் பார்க்க முடியாது';
  }

  @override
  String removeOpenTasks(int count) {
    return '$count பணிகள் இவருக்குக் கொடுக்கப்பட்டுள்ளன. வேறு யாருக்காவது கொடுக்கும் வரை அவை \"விட்டுச் சென்றவருக்கு\" என்று காட்டும்.';
  }

  @override
  String personLeft(String name) {
    return '$name (விட்டுச் சென்றவர்)';
  }

  @override
  String get staffSeeCostsOnHint =>
      'இயக்கத்தில்: பணியாளர் போன்களில் கடை செலுத்தியதும் லாபமும் தெரியும்.';

  @override
  String countWithCancelled(int count, int cancelled) {
    return '$count · $cancelled ரத்து';
  }

  @override
  String get recDelete => 'நீக்கு';

  @override
  String get recHide => 'மறை';

  @override
  String get recUnhide => 'மீண்டும் பட்டியலில் காட்டு';

  @override
  String get recHiddenPill => 'பட்டியலில் மறைக்கப்பட்டது';

  @override
  String recDeleteTitle(String name) {
    return '$name-ஐ நீக்கவா?';
  }

  @override
  String get recDeleteBody =>
      'கடையில் எதுவும் இதைப் பயன்படுத்தவில்லை, அதனால் எல்லாப் பட்டியலிலிருந்தும் நீங்கும். இதைத் திரும்பப் பெற முடியாது.';

  @override
  String recHideTitle(String name) {
    return '$name-ஐ மறைக்கவா?';
  }

  @override
  String get recHideBody =>
      'இது பில்கள் அல்லது பழுதுபார்ப்புகளில் உள்ளது, அதனால் நீக்க முடியாது. பட்டியல்களில் இருந்து மறைக்கப்படும்; பழைய பில்களில் இருந்து இன்னும் திறக்கலாம். இதன் பக்கத்தில் இருந்து மீண்டும் காட்டலாம்.';

  @override
  String recDeleted(String name) {
    return '$name நீக்கப்பட்டது';
  }

  @override
  String recHidden(String name) {
    return '$name பட்டியலில் மறைக்கப்பட்டது';
  }

  @override
  String get recChecking => 'எங்கு பயன்படுகிறது எனச் சரிபார்க்கிறது…';

  @override
  String get attUseTitle => 'இந்தக் கடையில் வருகைப் பதிவைப் பயன்படுத்து';

  @override
  String get attUseHint =>
      'அணைத்தால்: பதிவு அட்டை, வருகைப் பக்கம், சம்பளம் எல்லோருக்கும் மறையும். பதிவானவை எதுவும் இழக்கப்படாது.';

  @override
  String get askNameTitle => 'உங்கள் பெயர் என்ன?';

  @override
  String get askNameBody =>
      'உங்கள் மின்னஞ்சலுக்குப் பதிலாக, பில்கள், பழுதுபார்ப்புகள், வருகைப் பதிவில் இது கடைக்குத் தெரியும்.';

  @override
  String get askNameNeeded => 'உங்கள் பெயரை டைப் செய்யவும்';

  @override
  String salTitleFor(String month) {
    return 'சம்பளம் · $month';
  }

  @override
  String salCloses(String month, String name) {
    return 'இது $name-க்கான $month-ஐ மூடும்: மீண்டும் திறக்கும் வரை முன்பணம், போனஸ், மாற்றம் எதுவும் இல்லை.';
  }

  @override
  String salNotOver(String month) {
    return '$month இன்னும் முடியவில்லை: வரவிருக்கும் நாட்கள் கணக்கில் இல்லை.';
  }

  @override
  String salOwesTitle(String name, String amount) {
    return '$name $amount தர வேண்டும்';
  }

  @override
  String salOwesBody(String amount) {
    return 'சம்பளத்திலிருந்து கழிக்க வேண்டியது சம்பளத்தை விட அதிகம். எதுவும் செலுத்தப்படாது: $amount அடுத்த மாத சம்பளத்தில் கழிக்கப்படும்.';
  }

  @override
  String get salCarry => 'அடுத்த மாதத்துக்குக் கொண்டு செல்';

  @override
  String salCarriedOn(String date, String amount) {
    return '$date மூடப்பட்டது: $amount அடுத்த மாதத்துக்கு';
  }

  @override
  String get salReopen => 'மாதத்தை மீண்டும் திற';

  @override
  String salReopenTitle(String month) {
    return '$month-ஐ மீண்டும் திறக்கவா?';
  }

  @override
  String get salReopenBody =>
      'மூடியபோது எழுதியது திரும்பப் பெறப்படும்: சம்பளச் செலவு அல்லது அடுத்த மாதத்துக்குக் கொண்டு சென்ற தொகை. மாதத்தை மாற்றி மீண்டும் மூடலாம்.';

  @override
  String get salRemoveAdvance => 'இந்த முன்பணத்தை நீக்கவா?';

  @override
  String salRemoveAdvanceBody(String amount, String date) {
    return '$date அன்று $amount. செலவுகளிலிருந்தும் நீங்கும்.';
  }

  @override
  String get salCarriedLine => 'கடந்த மாதத்திலிருந்து';

  @override
  String get salSaved => 'மாதம் சேமிக்கப்பட்டது';

  @override
  String get expenseLinked =>
      'இது சம்பளத்தின் பகுதி. சம்பள அட்டையில் மாற்றவும் அல்லது நீக்கவும்: மேலும் > வருகைப் பதிவு > அந்த நபர்.';

  @override
  String timeNotYet(String time) {
    return 'அந்த நேரம் இன்னும் வரவில்லை. $time அல்லது அதற்கு முன் தேர்ந்தெடுக்கவும்.';
  }

  @override
  String get punchFuture =>
      'அந்த நேரம் இன்னும் வரவில்லை: நடந்தது மட்டுமே பதிவாகும்.';

  @override
  String get punchRequestWaiting =>
      'இதே கோரிக்கை ஏற்கனவே உரிமையாளரிடம் காத்திருக்கிறது.';

  @override
  String get punchSameAsPunch =>
      'அதே நேரத்தில் அதே வகைப் பதிவு ஏற்கனவே உள்ளது.';

  @override
  String get punchSameKindTwice =>
      'இன்று ஏற்கனவே அப்படிப் பதிவாகியுள்ளது: முதலில் மற்றதைப் பதிவு செய்யவும்.';

  @override
  String get btTimeout =>
      '30 விநாடிகளில் பிரிண்டர் பதில் தரவில்லை. அது இயக்கத்தில், காகிதத்துடன், போனுக்கு அருகில் உள்ளதா?';

  @override
  String get printStopped =>
      'அச்சிடுதல் நிறுத்தப்பட்டது. அதன் பக்கத்திலிருந்து மீண்டும் அச்சிடுங்கள்.';

  @override
  String get busyCancel => 'ரத்து செய்';

  @override
  String thankYouRepairBack(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர்: $order) உங்களிடம் ஒப்படைக்கப்பட்டது. $shop-ஐத் தேர்ந்தெடுத்ததற்கு நன்றி. - $shop';
  }

  @override
  String thankYouRepairReturned(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் $device (ஆர்டர்: $order) பழுது பார்க்காமல் உங்களிடம் திருப்பித் தரப்பட்டது. $shop-ஐத் தேர்ந்தெடுத்ததற்கு நன்றி. - $shop';
  }

  @override
  String soldBeforeOn(String date) {
    return 'இதற்கு முன் $date அன்று விற்கப்பட்டது: அந்தப் பதிவைத் திற';
  }

  @override
  String get attUseOnHint =>
      'இயக்கத்தில்: பணியாளர்கள் முகப்பில் பதிவு செய்வார்கள்; ஒவ்வொருவரின் மாதமும் சம்பளமும் மேலும் > வருகைப் பதிவில் தெரியும்.';

  @override
  String attMonthOf(String name) {
    return 'வருகைப் பதிவு · $name';
  }

  @override
  String get attOwnerForgot => 'பதிய மறந்தீர்களா? கையால் சேர்க்கவும்';

  @override
  String get deleteAccountExplainNoShop =>
      'இது உங்கள் உள்நுழைவை நீக்கும். இதைத் திரும்பப் பெற முடியாது.';

  @override
  String get pickNew => 'புதியது';

  @override
  String get pickNewTitle => 'புதியதைச் சேர்';

  @override
  String get pickNewHint =>
      'அமைப்புகளில் கடையின் பட்டியலில் சேமித்து இங்கே தேர்ந்தெடுக்கப்படும்.';

  @override
  String get newCategory => 'புதிய வகை';

  @override
  String get financeRefLabel => 'கடன் / விண்ணப்ப எண்';

  @override
  String get billDiscountButton => 'முழு பில்லுக்கும் தள்ளுபடி';

  @override
  String billDiscountLine(String amount, String reason) {
    return 'பில் தள்ளுபடி − $amount · $reason';
  }

  @override
  String get billDiscountAmount => 'தள்ளுபடி (ரூபாய்)';

  @override
  String get billDiscountWhy => 'ஏன்';

  @override
  String billDiscountTooMuch(String amount) {
    return 'இது பில்லை ($amount) விட அதிகமாக இருக்க முடியாது';
  }

  @override
  String get billDiscountNeedWhy =>
      'ஏன் என்று சொல்லுங்கள் — இது பில் பதிவில் இருக்கும்';

  @override
  String get billDiscountRemove => 'பில் தள்ளுபடியை நீக்கு';

  @override
  String get reasonRegularCustomer => 'வழக்கமான வாடிக்கையாளர்';

  @override
  String get reasonBargained => 'பேரம் பேசியது';

  @override
  String get reasonRoundOff => 'முழுமையாக்கல்';

  @override
  String get billDiscountBy => 'பில் தள்ளுபடி';

  @override
  String get sellerIdAndPhoto => 'விற்பவரின் அடையாள அட்டை மற்றும் படம்';

  @override
  String get sellerLivePhoto => 'விற்பவர் (கேமரா)';

  @override
  String extraIdTitle(int n) {
    return 'அடையாளச் சான்று $n';
  }

  @override
  String get extraIdPhoto => 'இந்த அடையாளத்தின் படம்';

  @override
  String get addAnotherId => 'இன்னொரு அடையாளச் சான்றைச் சேர்';

  @override
  String get attVoidedNoReason => 'நீக்கப்பட்டது';

  @override
  String get salGrossMonthly => 'மாத சம்பளம்';

  @override
  String get salGrossMonthlyLess => 'மாத சம்பளம், வராத நாட்கள் கழித்து';

  @override
  String get salGrossDaily => 'வேலை செய்த நாட்கள் × நாள் சம்பளம்';

  @override
  String get salGrossHourly => 'வேலை செய்த மணி × மணி சம்பளம்';

  @override
  String get formerStaff => 'முன்னாள் பணியாளர்கள்';

  @override
  String get formerStaffHint =>
      'விலகியவர்கள். ஒருவரைத் திறந்து அவர் மாதத்தைப் பார்த்து, தர வேண்டியதைக் கொடுக்கலாம்.';

  @override
  String get formerUnnamed => 'முன்னாள் பணியாளர்';

  @override
  String formerLeftOn(String date) {
    return '$date அன்று விலகினார்';
  }

  @override
  String get formerLeftUnknown => 'இது பதிவாகும் முன் விலகினார்';

  @override
  String get homeOwedToSellers => 'விற்பவர்களுக்குத் தர வேண்டியது';

  @override
  String homeOwedSellersCount(int n) {
    return '$n பேருக்குத் தர வேண்டும்';
  }

  @override
  String get owedToSellersNone =>
      'எந்த விற்பவருக்கும் நீங்கள் எதுவும் தர வேண்டியதில்லை.';

  @override
  String get owedSellerUnnamed => 'விற்பவர்';

  @override
  String owedPhoneOfPrice(String owed, String price) {
    return '$price-ல் $owed மீதம்';
  }

  @override
  String salJoinedOn(String date) {
    return '$date அன்று சேர்ந்தார். அதற்கு முந்தைய மாதத்துக்குச் சம்பளம் இல்லை.';
  }

  @override
  String salLeftOn(String date) {
    return '$date அன்று விலகினார். அதற்குப் பிந்தைய மாதத்துக்குச் சம்பளம் இல்லை.';
  }

  @override
  String get salNoServiceMonth =>
      'இந்த மாதம் இவர் கடையில் இல்லை. சம்பளம் இல்லை.';

  @override
  String salBeforeJoining(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'சேரும் முன்: $n நாட்கள்',
      one: 'சேரும் முன்: 1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String salAfterLeaving(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'விலகிய பின்: $n நாட்கள்',
      one: 'விலகிய பின்: 1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String get attPresent => 'வந்தார்';

  @override
  String get attLeave => 'விடுப்பு';

  @override
  String get attLeaveDays => 'விடுப்பு நாட்கள்';

  @override
  String get attMarkLeave => 'விடுப்பாகக் குறி';

  @override
  String get attUnmarkLeave => 'விடுப்பு இல்லை';

  @override
  String get attLeaveNeedsPay =>
      'முதலில் இவரின் சம்பளத்தை அமைக்கவும், பிறகு விடுப்பைக் குறிக்கலாம்.';

  @override
  String get attNoPunchDay => 'இந்த நாளில் பதிவு இல்லை';

  @override
  String get attTapDay => 'ஒரு நாளைத் தட்டி அதன் பதிவுகளைப் பாருங்கள்.';

  @override
  String salAbsentCut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n வராத நாட்கள் கழிக்கப்பட்டன',
      one: '1 வராத நாள் கழிக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String salLeaveNotCut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n விடுப்பு நாட்கள், கழிக்கப்படவில்லை',
      one: '1 விடுப்பு நாள், கழிக்கப்படவில்லை',
    );
    return '$_temp0';
  }

  @override
  String salLeaveUnpaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n விடுப்பு நாட்கள், சம்பளம் இல்லை',
      one: '1 விடுப்பு நாள், சம்பளம் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get cannotReachTitle => 'சேவையகத்தை அடைய முடியவில்லை';

  @override
  String cannotReachBody(String email) {
    return '$email ஆக உள்நுழைந்துள்ளீர்கள். உங்கள் கடை பாதுகாப்பாக உள்ளது. இணைப்பு வந்ததும் செயலி தானாக மீண்டும் முயலும்.';
  }

  @override
  String get cannotReachTrying => 'முயல்கிறது…';

  @override
  String attRequestLeftOn(String date) {
    return '$date அன்று கடையை விட்டு விலகினார்';
  }

  @override
  String get attRequestLeft => 'கடையை விட்டு விலகிவிட்டார்';

  @override
  String attApprovedOn(String who) {
    return 'அனுமதிக்கப்பட்டது. பதிவு $who பக்கத்தில் உள்ளது.';
  }

  @override
  String attApprovedLeft(String who) {
    return 'அனுமதிக்கப்பட்டது. $who விலகிவிட்டதால், பதிவு பணியாளர்கள் > முன்னாள் பணியாளர்கள் என்பதில் அவர் பக்கத்தில் உள்ளது.';
  }

  @override
  String attSummaryFor(String month) {
    return 'சுருக்கம் · $month';
  }

  @override
  String attNoPunchesIn(String month) {
    return '$month மாதத்தில் பதிவுகள் இல்லை';
  }

  @override
  String salRemoveAdvanceOf(String amount) {
    return '$amount முன்பணத்தை நீக்கு';
  }

  @override
  String salCarriedFromLast(String amount) {
    return 'கடந்த மாதத்திலிருந்து கொண்டுவந்த $amount இந்த மாதம் கழிக்கப்படும்.';
  }

  @override
  String get tellCustomerTitle => 'வாடிக்கையாளருக்கு WhatsApp-ல் தெரிவிக்கவா?';

  @override
  String get attCouldNotLoad => 'வருகைப் பதிவை ஏற்ற முடியவில்லை';

  @override
  String get payCouldNotLoad => 'சம்பள விவரங்களை ஏற்ற முடியவில்லை';

  @override
  String get locOffTitle => 'இருப்பிடம் அணைக்கப்பட்டுள்ளது';

  @override
  String get locOffBody =>
      'நீங்கள் கடையில் இருப்பதைப் பதிவு காட்ட, போன் அமைப்புகளில் இருப்பிடத்தை இயக்கவும். பொத்தானைத் தொடவும்: அங்கே அழைத்துச் செல்வோம், திரும்பி வந்ததும் பதிவு செய்வோம்.';

  @override
  String get locDeniedTitle => 'இந்தச் செயலிக்கு இருப்பிட அனுமதி இல்லை';

  @override
  String get locDeniedBody =>
      'போன் அமைப்புகளில் (அனுமதிகள், இருப்பிடம்) இந்தச் செயலிக்கு இருப்பிடத்தை அனுமதிக்கவும். பொத்தானைத் தொடவும்: அங்கே அழைத்துச் செல்வோம், திரும்பி வந்ததும் பதிவு செய்வோம்.';

  @override
  String get locFailedTitle => 'இருப்பிடத்தைப் படிக்க முடியவில்லை';

  @override
  String get locFailedBody =>
      'ஜன்னல் அருகே அல்லது வெளியே சென்று, இருப்பிடம் இயக்கத்தில் உள்ளதா எனப் பார்த்து, மீண்டும் முயலவும்.';

  @override
  String get locOpenSettings => 'இருப்பிடத்தை இயக்கு';

  @override
  String get locSendOwner => 'அதற்குப் பதிலாக உரிமையாளருக்கு அனுப்பு';

  @override
  String get homeFlipTooltip => 'அட்டையைத் திருப்பு';

  @override
  String get homeBackMonth => 'இந்த மாதம்';

  @override
  String get homeBackWork => 'இன்றைய வேலை';

  @override
  String get homeBackSales => 'பில்கள்';

  @override
  String get homeBackRepairs => 'ஒப்படைத்த பழுதுகள்';

  @override
  String get homeBackMoneyOut => 'செலவு';

  @override
  String get homeBackOwed => 'வாடிக்கையாளர் தர வேண்டியது';

  @override
  String get homeBackReports => 'அறிக்கைகளைத் திற';

  @override
  String get stepStart => 'பழுதுபார்ப்பைத் தொடங்கு';

  @override
  String get stepResumeParts => 'பாகங்கள் வந்தன: வேலைக்குத் திரும்பு';

  @override
  String get stepResumeApproval =>
      'வாடிக்கையாளர் சம்மதித்தார்: வேலைக்குத் திரும்பு';

  @override
  String get moreButton => 'மேலும்';

  @override
  String get moreRepairTitle => 'இந்தப் பழுதுக்கு மேலும்';

  @override
  String get moreBillTitle => 'இந்த பில்லுக்கு மேலும்';

  @override
  String get morePhoneTitle => 'இந்த போனுக்கு மேலும்';

  @override
  String get moreCustomerTitle => 'இந்த வாடிக்கையாளருக்கு மேலும்';

  @override
  String get moreProductTitle => 'இந்தப் பொருளுக்கு மேலும்';

  @override
  String get moreEnquiryTitle => 'இந்த விசாரணைக்கு மேலும்';

  @override
  String get busyFindingLocation => 'உங்கள் இடத்தைத் தேடுகிறது…';

  @override
  String get busySavingPunch => 'உங்கள் பஞ்சைச் சேமிக்கிறது…';

  @override
  String get busyCreatingShop => 'உங்கள் கடையை உருவாக்குகிறது…';

  @override
  String get busySigningIn => 'உள்நுழைகிறது…';

  @override
  String get busyCreatingAccount => 'உங்கள் கணக்கை உருவாக்குகிறது…';

  @override
  String get busyDeleting => 'நீக்குகிறது…';

  @override
  String get attLoadingDay => 'உங்கள் நாளைச் சரிபார்க்கிறது…';

  @override
  String get photoSavingToRecord => 'பதிவில் சேர்க்கிறது…';

  @override
  String photoStep(int n, int total) {
    return 'படி $n / $total';
  }

  @override
  String get productStockSection => 'உங்களிடம் எத்தனை உள்ளன';

  @override
  String get openingStockLabel => 'தொடக்க இருப்பு: இப்போது எத்தனை உள்ளன';

  @override
  String get openingStockHelp =>
      'முதல் வரவாகப் பதிவாகும்; வரலாறு தொடக்கத்தைச் சொல்லும்.';

  @override
  String get reasonOpeningStock => 'தொடக்க இருப்பு';

  @override
  String get reorderQuantityLabel => 'இத்தனை ஆர்டர் செய்';

  @override
  String get reorderQuantityHelp =>
      'குறையும் போது சப்ளையரிடம் கேட்கும் எண்ணிக்கை. காலி: மறுஆர்டர் அளவுக்கு மேல் வர போதுமானது.';

  @override
  String get supplierPhoneLabel => 'சப்ளையரின் வாட்ஸ்அப் எண்';

  @override
  String get supplierPhoneHelp =>
      'சப்ளையருடன் சேமிக்கப்படும்; குறைவு செய்தி ஒரே தட்டலில் செல்லும்.';

  @override
  String get enterValidNumber => 'சரியான மொபைல் எண்ணை உள்ளிடவும்';

  @override
  String get contactAddSupplier => 'சப்ளையரைச் சேர்';

  @override
  String get contactEditSupplier => 'சப்ளையரைத் திருத்து';

  @override
  String get contactAddOutside => 'வெளி ஆளைச் சேர்';

  @override
  String get contactEditOutside => 'வெளி ஆளைத் திருத்து';

  @override
  String get contactPhoneOptional => 'மொபைல் எண்';

  @override
  String get contactNote => 'குறிப்பு';

  @override
  String get contactNameNeeded => 'பெயரை உள்ளிடவும்';

  @override
  String contactNameTaken(String name) {
    return '$name ஏற்கனவே உங்கள் பட்டியலில் உள்ளார். மாற்ற அவர்களின் அட்டையைத் திறக்கவும்.';
  }

  @override
  String get contactNameFixed =>
      'அவர்களின் பழைய பில்களும் பழுதுகளும் பொருந்த, பெயர் மாறாது.';

  @override
  String contactSaved(String name) {
    return '$name சேமிக்கப்பட்டார்.';
  }

  @override
  String get usualPricesTitle => 'வழக்கமான விலைகள்';

  @override
  String get usualPricesNone =>
      'இன்னும் வழக்கமான விலை இல்லை. இங்கே சேர்க்கவும், அல்லது ஒரு பழுதிலிருந்து ஆப் நினைவில் வைக்கும்.';

  @override
  String get usualPriceHelp => 'மாற்ற அல்லது நீக்க விலையைத் தட்டவும்.';

  @override
  String get usualPriceAdd => 'வழக்கமான விலையைச் சேர்';

  @override
  String get usualPriceChange => 'வழக்கமான விலையை மாற்று';

  @override
  String get usualPriceProblem => 'பிரச்சனை';

  @override
  String get usualPriceProblemHint =>
      'எ.கா. டிஸ்ப்ளே மாற்றம். இரண்டை + கொண்டு சேர்க்கவும்';

  @override
  String get usualPricePrice => 'விலை';

  @override
  String get usualPriceNeedsProblem => 'பிரச்சனையை உள்ளிடவும்';

  @override
  String get usualPriceNeedsPrice => 'விலையை உள்ளிடவும்';

  @override
  String usualPriceFor(String person, String price, String problem) {
    return '$problemக்கு $person இடம் வழக்கமாக $price.';
  }

  @override
  String usualPriceUse(String price) {
    return '$price போடு';
  }

  @override
  String usualPriceKeep(String price, String person, String problem) {
    return 'அடுத்த முறைக்கு $problemக்கு $person இன் விலையாக $price ஐ நினைவில் வை';
  }

  @override
  String messageSupplierName(Object supplier) {
    return '$supplierக்கு செய்தி';
  }

  @override
  String lowStockAskLine(int have, String supplier, int qty) {
    return '$have மட்டுமே உள்ளது. $supplierயிடம் $qty கேட்கலாமா?';
  }

  @override
  String outOfStockAskLine(String supplier, int qty) {
    return 'இருப்பு இல்லை. $supplierயிடம் $qty கேட்கலாமா?';
  }

  @override
  String get messageYourSuppliers => 'உங்கள் சப்ளையர்களுக்கு செய்தி';

  @override
  String supplierItemsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n பொருட்கள்',
      one: '1 பொருள்',
    );
    return '$_temp0';
  }

  @override
  String get supplierAddNumber => 'எண்ணைச் சேர்';

  @override
  String get noSupplierOnProduct =>
      'இந்தப் பொருளுக்கு சப்ளையர் இல்லை. திருத்தும் போது சேர்க்கவும்.';

  @override
  String receivedFromSupplier(String supplier) {
    return '$supplierயிடமிருந்து பெற்றது';
  }

  @override
  String get fromWhichSupplier => 'எந்த சப்ளையரிடமிருந்து?';

  @override
  String get noSupplierGroup => 'சப்ளையர் சேமிக்கப்படவில்லை';

  @override
  String get locAllow => 'இருப்பிடத்தை அனுமதி';

  @override
  String get notSentToRepair =>
      'பழுதுக்கு அனுப்பப்படவில்லை (அதன் பக்கத்தில் பழுது)';

  @override
  String get benchTitle => 'பழுதுகளில், பணிமேசையில்';

  @override
  String get benchNoJob =>
      'பழுதுபார்ப்பில் எனக் குறிக்கப்பட்டுள்ளது, ஆனால் அதற்குப் பழுது வேலை இல்லை.';

  @override
  String get benchOpenJob => 'பழுது வேலையைத் திற';

  @override
  String get benchMakeJob => 'பழுது வேலையை உருவாக்கு';

  @override
  String get benchNoTechnician => 'இன்னும் தொழில்நுட்பர் இல்லை';

  @override
  String get stockPhoneCardTitle => 'கடையின் சொந்த போன்';

  @override
  String get stockPhoneCardHint => 'பழுது முடிந்ததும் மீண்டும் கடையில் வரும்.';

  @override
  String get continueWithGoogle => 'Google மூலம் தொடரவும்';

  @override
  String get busyGoogle => 'Google திறக்கிறது…';

  @override
  String get orDivider => 'அல்லது';

  @override
  String get photoTaken => 'புகைப்படம் எடுக்கப்பட்டது';

  @override
  String get photoRetake => 'மீண்டும் எடு';

  @override
  String get idProofOnFile => 'கோப்பில் உள்ள அடையாளச் சான்று';

  @override
  String idProofFrom(String date) {
    return '$date அன்று வாங்கிய போனிலிருந்து';
  }

  @override
  String get handOverCostsHint =>
      'இந்த வேலைக்கு கடைக்கு ஆன செலவு (உங்களுக்கு மட்டுமே தெரியும்)';

  @override
  String get editCosts => 'செலவுகளைச் சேர் / மாற்று';

  @override
  String get someone => 'ஒருவர்';

  @override
  String newsRepairTitle(String device) {
    return 'புதிய பழுது: $device';
  }

  @override
  String newsRepairBody(String customer, String by) {
    return '$customer · $by எடுத்துக்கொண்டார்';
  }

  @override
  String newsHandsetTitle(String device) {
    return 'போன் வாங்கப்பட்டது: $device';
  }

  @override
  String newsHandsetBody(String seller, String by) {
    return '$seller · $by வாங்கினார்';
  }

  @override
  String newsHandsetBodyNoSeller(String by) {
    return '$by வாங்கினார்';
  }

  @override
  String newsMatchTitle(String customer) {
    return '$customer அவர்களுக்கு ஒரு போன் வந்துள்ளது';
  }

  @override
  String newsMatchBody(String phone, String asked) {
    return '$phone · அவர்கள் $asked கேட்டார்கள். அவர்களை அழைக்கவும்.';
  }

  @override
  String newsMaybeTitle(String customer) {
    return '$customer அவர்களுக்கு ஒரு போன் பொருந்தலாம்';
  }

  @override
  String newsMaybeBody(String phone, String asked) {
    return '$phone · அவர்கள் $asked கேட்டார்கள். முதலில் பார்க்கவும்.';
  }

  @override
  String newsBillTitle(String invoice) {
    return 'புதிய பில் $invoice';
  }

  @override
  String newsBillBody(String customer, String by) {
    return '$customer · $by பில் போட்டார்';
  }

  @override
  String newsRequestTitle(String name) {
    return '$name வருகைக் கோரிக்கை அனுப்பினார்';
  }

  @override
  String get newsRequestBody => 'ஏற்க அல்லது மறுக்க வருகையைத் திறக்கவும்';

  @override
  String get newsRequestApproved => 'உங்கள் வருகைக் கோரிக்கை ஏற்கப்பட்டது';

  @override
  String get newsRequestRefused => 'உங்கள் வருகைக் கோரிக்கை மறுக்கப்பட்டது';

  @override
  String get newsRequestAnswerBody => 'பார்க்க வருகையைத் திறக்கவும்';

  @override
  String get notifCheckTitle => 'இந்த போனில் அறிவிப்புகளைச் சரிபார்';

  @override
  String get notifAllowed => 'அறிவிப்புகள் அனுமதிக்கப்பட்டுள்ளன';

  @override
  String get notifBlocked =>
      'அறிவிப்புகள் தடுக்கப்பட்டுள்ளன — அலாரம் ஒலிக்காது';

  @override
  String get notifAllowButton => 'அறிவிப்புகளை அனுமதி';

  @override
  String get notifOpenSettings => 'போன் அமைப்புகளைத் திற';

  @override
  String get notifExactOn => 'அலாரம் சரியான நிமிடத்தில் ஒலிக்கும்';

  @override
  String get notifExactOff => 'அலாரம் சில நிமிடம் தாமதமாகலாம்';

  @override
  String get notifExactButton => 'சரியான அலாரத்தை அனுமதி';

  @override
  String get notifBatteryNote =>
      'சில போன்களில் (ரியல்மி, ஓப்போ, சியோமி, விவோ, சாம்சங்) பேட்டரியைச் சேமிக்க அலாரங்கள் நிறுத்தப்படும். இந்த ஆப்பின் பேட்டரி அமைப்பில் \"கட்டுப்பாடு இல்லை\" என்பதைத் தேர்ந்தெடுத்து, தானியங்கி தொடக்கத்தை அனுமதிக்கவும்.';

  @override
  String get notifTestNow => 'சோதனை அறிவிப்பை அனுப்பு';

  @override
  String get notifTestAlarm => 'அலாரத்தைச் சோதி (1 நிமிடத்தில் ஒலிக்கும்)';

  @override
  String get notifTestTitle => 'சோதனை அறிவிப்பு';

  @override
  String get notifTestBody =>
      'இதைப் பார்த்து கேட்டால், இந்த போனில் அறிவிப்புகள் வேலை செய்கின்றன.';

  @override
  String get notifTestAlarmTitle => 'சோதனை அலாரம்';

  @override
  String get notifTestAlarmBody => 'பழுது அலாரம் இப்படித்தான் ஒலிக்கும்.';

  @override
  String get notifTestAlarmSet =>
      'அலாரம் வைக்கப்பட்டது. போனை லாக் செய்து ஒரு நிமிடம் காத்திருக்கவும்.';

  @override
  String get notifTestAlarmFail => 'இந்த போனில் அலாரம் வைக்க முடியவில்லை';

  @override
  String get notifUnavailable => 'அறிவிப்புகள் போன் ஆப்பில் மட்டுமே';

  @override
  String get navSuppliers => 'சப்ளையர்கள்';

  @override
  String get suppliersNothingOwed => 'சப்ளையர்களுக்கு எதுவும் தர வேண்டியதில்லை';

  @override
  String get suppliersNone =>
      'சப்ளையர் கொள்முதல் இன்னும் இல்லை. இங்கே சேர்க்கவும், அல்லது பொருளில் சரக்கு பெற்று விலையைச் சொல்லவும்.';

  @override
  String get supplierBought => 'வாங்கியது';

  @override
  String get supplierPaid => 'செலுத்தியது';

  @override
  String get supplierOwed => 'தர வேண்டியது';

  @override
  String supplierOwedSince(String date) {
    return '$date முதல் தர வேண்டியது';
  }

  @override
  String get supplierPurchaseWord => 'கொள்முதல்';

  @override
  String get supplierSettled => 'தீர்ந்தது';

  @override
  String get supplierPaymentsTitle => 'செலுத்தல்கள்';

  @override
  String get supplierNoPayments => 'இன்னும் எதுவும் செலுத்தவில்லை';

  @override
  String get paySupplier => 'சப்ளையருக்குச் செலுத்து';

  @override
  String supplierStillOwed(String supplier, String amount) {
    return '$supplier: $amount தர வேண்டும்';
  }

  @override
  String get supplierPayAmount => 'செலுத்திய தொகை';

  @override
  String get supplierPaymentSaved => 'செலுத்தல் சேமிக்கப்பட்டது';

  @override
  String get supplierPurchaseSaved => 'கொள்முதல் சேமிக்கப்பட்டது';

  @override
  String get purchaseSupplier => 'சப்ளையர்';

  @override
  String get purchaseAmount => 'மொத்தத் தொகை';

  @override
  String get purchasePaidNow => 'இப்போது செலுத்தியது';

  @override
  String get purchasePaidNowHelp =>
      'இன்னும் செலுத்தவில்லை என்றால் காலியாக விடவும் — மீதம் செலுத்தும் வரை நிலுவையில் இருக்கும்';

  @override
  String get purchaseInvoice => 'பில் / இன்வாய்ஸ் எண்';

  @override
  String get purchaseNeedSupplier => 'சப்ளையரைத் தேர்ந்தெடுக்கவும்';

  @override
  String get purchasePaidTooMuch => 'கொள்முதலை விட அதிகம்';

  @override
  String get purchaseSave => 'கொள்முதலைச் சேமி';

  @override
  String get homeOwedSuppliers => 'சப்ளையர்களுக்கு தர வேண்டியது';

  @override
  String get receiveCostTitle => 'இந்த சரக்கின் விலை';

  @override
  String get receiveCostHelp => 'சப்ளையருக்குத் தர வேண்டியதில் சேர்க்கப்படும்';

  @override
  String get reportCashBookTitle => 'வரவு & செலவு';

  @override
  String get cashBookIn => 'வந்த பணம்';

  @override
  String get cashBookOut => 'போன பணம்';

  @override
  String get cashBookNet => 'மீதம்';

  @override
  String get cashBookByMethod => 'எப்படி நகர்ந்தது';

  @override
  String get cashBookColIn => 'வரவு';

  @override
  String get cashBookColOut => 'செலவு';

  @override
  String get cashBookColNet => 'மீதம்';

  @override
  String cashBookCheck(String moneyIn, String moneyOut, String net, int count) {
    return '$moneyIn வரவு − $moneyOut செலவு = $net · $count பதிவுகள்';
  }

  @override
  String get cashBookByDay => 'நாள் வாரியாக';

  @override
  String cashBookAllDays(int count) {
    return 'எல்லா $count நாட்களையும் காட்டு';
  }

  @override
  String get cashBookEveryEntry => 'ஒவ்வொரு பதிவையும் பார்';

  @override
  String get cashBookFilterAll => 'எல்லாம்';

  @override
  String get cashBookNone => 'இந்தக் காலத்தில் பணம் நகரவில்லை.';

  @override
  String get cashBookFinanceHint =>
      'நிதி நிறுவனத்தின் பங்கு வரவாகக் கணக்கில் உள்ளது; அவர்கள் உங்களுக்குக் கொடுக்கும் வரை அது கல்லாவிலோ வங்கியிலோ இல்லை.';

  @override
  String get cashSourceBillPaid => 'பில் செலுத்தல்';

  @override
  String get cashSourceBillBalance => 'பாக்கி வசூல்';

  @override
  String get cashSourceFinanced => 'நிதி நிறுவனப் பங்கு';

  @override
  String get cashSourceRepair => 'ரிப்பேர் கட்டணம்';

  @override
  String get cashSourceRepairBack => 'திருப்பிக் கொடுத்த மீதி';

  @override
  String get cashSourceBillRefund => 'பில் பணத் திருப்பம்';

  @override
  String get cashSourceExpense => 'செலவு';

  @override
  String get cashSourcePhone => 'வாங்கிய போன்';

  @override
  String get cashSourceSupplier => 'சப்ளையர் பணம்';

  @override
  String get notSettledTitle => 'இன்னும் தீராதவை';

  @override
  String get notSettledOwedToYou => 'வாடிக்கையாளர்கள் தர வேண்டியது';

  @override
  String get notSettledFinance => 'நிதி நிறுவனங்கள் தர வேண்டியது (இக்காலம்)';

  @override
  String get notSettledSellers => 'போன் விற்றவர்களுக்கு தர வேண்டியது';

  @override
  String get notSettledSuppliers => 'சப்ளையர்களுக்கு தர வேண்டியது';

  @override
  String get notSettledAdvances => 'கடையில் உள்ள ரிப்பேர்களின் முன்பணம்';

  @override
  String get notSettledWallet => 'வாடிக்கையாளர் வாலட் தொகை';

  @override
  String get notSettledNothing => 'எல்லாம் தீர்ந்தது.';

  @override
  String notSettledRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவுகள்',
    );
    return '$_temp0';
  }

  @override
  String get costsNoPaymentTitle => 'பணம் செலுத்திய பதிவு இல்லாத செலவுகள்';

  @override
  String get costsNoPaymentHelp =>
      'இவை ரிப்பேர், போன்களில் எழுதிய செலவுகள். எப்போது, எப்படி கொடுத்தீர்கள் என்ற பதிவு இல்லை; அதனால் இவை போன பணத்தில் சேரவில்லை. இதற்குப் பணம் கொடுத்திருந்தால் செலவாக எழுதுங்கள்.';

  @override
  String get costRepairRaw => 'ரிப்பேர் மூலப்பொருள்';

  @override
  String get costRepairOutside => 'ரிப்பேர் வெளி வேலை';

  @override
  String get costPhoneRepairs => 'போன் ரிப்பேர் & பிற செலவுகள்';

  @override
  String get exportLedger => 'வரவு-செலவு, ஸ்ப்ரெட்ஷீட்டாக (CSV)';

  @override
  String get handOverPaidFull => 'முழுவதும் செலுத்தினார்';

  @override
  String get handOverPartDue => 'சிறிது இப்போது, மீதி நிலுவை';

  @override
  String get handOverPayingNow => 'இப்போது செலுத்துவது';

  @override
  String handOverLeftDue(String amount) {
    return 'நிலுவை: $amount';
  }

  @override
  String get handOverLeftDueHint =>
      'மீதி அவர்களின் கணக்கில் இருக்கும். பின்னர் பழுதுப் பக்கம் அல்லது நிலுவைத் தொகைகளில் வசூலிக்கலாம்.';

  @override
  String handOverLeaveDue(String amount) {
    return 'ஒப்படை · $amount நிலுவை';
  }

  @override
  String get handOverPaidTooMuch => 'இது செலுத்த வேண்டியதை விட அதிகம்';

  @override
  String collectDueButton(String amount) {
    return '$amount நிலுவை வசூலி';
  }

  @override
  String get collectDueTitle => 'நிலுவைத் தொகை வசூல்';

  @override
  String get collectDueAmount => 'வசூலித்த தொகை';

  @override
  String get collectDueSaved => 'தொகை பதிவு செய்யப்பட்டது';

  @override
  String get ledgerDueCollected => 'நிலுவை வசூல்';

  @override
  String get ledgerStillDue => 'இன்னும் நிலுவை';

  @override
  String get dueRepairsHeading => 'பழுது நிலுவைகள்';

  @override
  String dueOnRepair(String amount, String job) {
    return '$job இல் $amount நிலுவை';
  }

  @override
  String waRepairDueReminder(
    String name,
    String amount,
    String job,
    String shop,
  ) {
    return 'வணக்கம் $name, உங்கள் பழுது $job இல் $amount இன்னும் நிலுவையில் உள்ளது என்பதை நினைவூட்டுகிறோம். - $shop';
  }

  @override
  String get customerSearchLabel => 'வாடிக்கையாளரைத் தேடுக';

  @override
  String get customerSearchHint => 'பெயர் அல்லது எண்ணை உள்ளிடுக';

  @override
  String get customerSearchNobody =>
      'யாரும் கிடைக்கவில்லை. சேர்க்க கீழே எண்ணை உள்ளிடுக.';

  @override
  String get notifAskedAtOpen =>
      'இவை செயலியைத் திறக்கும்போது கேட்கப்படும். ஒன்றைத் தவறவிட்டால், அல்லது போன் கேள்வியைக் காட்டாவிட்டால், இங்கே அனுமதியுங்கள்.';

  @override
  String get notifWhereNotif =>
      'பொத்தான் வேலை செய்யவில்லை என்றால்: போன் Settings > Apps > இந்தச் செயலி > Notifications > \"Allow notifications\" ஐ ஆன் செய்யுங்கள்.';

  @override
  String get notifWhereExact =>
      'பொத்தான் வேலை செய்யவில்லை என்றால் (Oppo, Realme மற்றும் சில போன்கள் இந்தப் பக்கத்தை மறைக்கும்): போன் Settings > Apps > இந்தச் செயலி > \"Alarms & reminders\" ஐத் தேடி ஆன் செய்யுங்கள். அல்லது Settings > Apps > Special app access > Alarms & reminders > இந்தச் செயலி. இது இல்லையென்றால் அலாரம் சில நிமிடம் தாமதமாக வரும்.';

  @override
  String get notifWhereBattery =>
      'பேட்டரி (இதை போன் செயலிக்குச் சொல்லாது, நீங்களே பாருங்கள்): போன் Settings > Battery > இந்தச் செயலி > \"Unrestricted\" / \"Allow background activity\". Oppo/Realme இல் Settings > Apps > இந்தச் செயலி > \"Auto-start\" ஐயும் ஆன் செய்யுங்கள்.';

  @override
  String get setPrintDetails => 'பில் மற்றும் அச்சு விவரங்கள்';

  @override
  String get printDetailsSub => 'லோகோ, நேரம், விதிமுறைகள், உத்தரவாத வாசகம்';

  @override
  String get printDetailsHint =>
      'அச்சிடப்படும் பில், ஜாப் ஷீட், வாங்கும் படிவத்தில் கடை பெயர், முகவரி தவிர என்ன இருக்க வேண்டும் (அவை கடை விவரங்களில் உள்ளன). காலியாக விட்டால் நிலையான வாசகம் அச்சாகும்.';

  @override
  String get printLogoTitle => 'கடை லோகோ';

  @override
  String get printLogoHint =>
      'ஒவ்வொரு பில், ஷீட்டின் மேல் இடது மூலையில் அச்சாகும். சதுரப் படம் சிறந்தது.';

  @override
  String get printLogoNone => 'இன்னும் லோகோ இல்லை';

  @override
  String get printLogoGallery => 'படத்தைத் தேர்ந்தெடு';

  @override
  String get printLogoCamera => 'புகைப்படம் எடு';

  @override
  String get printLogoRemove => 'லோகோவை நீக்கு';

  @override
  String get printLogoSaved => 'லோகோ சேமிக்கப்பட்டது';

  @override
  String get printLogoRemoved => 'லோகோ நீக்கப்பட்டது';

  @override
  String printLogoFailed(String error) {
    return 'லோகோவைச் சேமிக்க முடியவில்லை. $error';
  }

  @override
  String get printHours => 'வணிக நேரம்';

  @override
  String get printHoursHint =>
      'எ.கா. 10:00 AM - 9:00 PM. காலியாக இருந்தால் அச்சாகாது.';

  @override
  String get printWatermarkOn => 'பக்கத்தின் பின்னால் மங்கலான வாட்டர்மார்க்';

  @override
  String get printWatermark => 'வாட்டர்மார்க் வாசகம்';

  @override
  String get printWatermarkHint => 'காலியாக இருந்தால்: கடை பெயர்';

  @override
  String get printFooter => 'பில்லின் கீழே செய்தி';

  @override
  String get printFooterHint =>
      'காலியாக இருந்தால்: Thank you for your business!';

  @override
  String get printTechLabel => 'ஜாப் ஷீட்டில் டெக்னீஷியன் பட்டம்';

  @override
  String get printTechLabelHint => 'காலியாக இருந்தால்: Repair Engineer';

  @override
  String get printWarrantyText => 'ரிப்பேர் பில்லில் உத்தரவாத வாசகம்';

  @override
  String get printInvoiceTerms => 'விற்பனை பில்லின் கீழ் விதிமுறைகள்';

  @override
  String get printServiceTerms => 'ரிப்பேர் ஜாப் ஷீட்டில் விதிமுறைகள்';

  @override
  String get printPurchaseTerms => 'போன் வாங்கும்போது விற்பவரின் உறுதிமொழி';

  @override
  String get printTermsHint =>
      'ஒவ்வொரு வரியிலும் ஒரு குறிப்பு. காலியாக இருந்தால் எதுவும் அச்சாகாது.';

  @override
  String get printUseStandard => 'நிலையான வாசகத்தைப் பயன்படுத்து';

  @override
  String get printSave => 'அச்சு விவரங்களைச் சேமி';

  @override
  String get printSaved => 'அச்சு விவரங்கள் சேமிக்கப்பட்டன';

  @override
  String get printPreview => 'மாதிரி பில் பார்';

  @override
  String get purchaseForWhat => 'எதற்காகக் கொடுத்தது (கையிருப்பில் சேரும்)';

  @override
  String get purchaseForWhatHint =>
      'உங்களிடம் உள்ள பொருளைத் தேர்ந்தெடுக்கவும் அல்லது புதியதைச் சேர்க்கவும். வாங்கியது அதன் கையிருப்பில் சேரும்.';

  @override
  String purchaseProductNew(String name) {
    return 'புதிய பொருள்: $name';
  }

  @override
  String get purchaseQuantity => 'எத்தனை வாங்கியது';

  @override
  String get purchaseNeedQuantity =>
      'எத்தனை வாங்கினீர்கள் என்று உள்ளிடவும் (1 அல்லது அதற்கு மேல்)';

  @override
  String get purchaseSellingPrice => 'ஒன்றின் விற்பனை விலை';

  @override
  String get purchaseNeedSelling => 'புதிய பொருளுக்கு விற்பனை விலை தேவை';

  @override
  String purchaseStockAdded(int quantity, String name) {
    return 'கொள்முதல் சேமிக்கப்பட்டது. $name இல் $quantity சேர்ந்தது';
  }

  @override
  String get purchaseStockFailed =>
      'கொள்முதல் சேமிக்கப்பட்டது, ஆனால் கையிருப்பு சேரவில்லை. பொருளின் பக்கத்தில் பெறவும்.';

  @override
  String get optionOutsideLabour => 'வெளி வேலை செய்பவர்கள்';

  @override
  String get hintOutsideLabour =>
      'ரிப்பேருக்கு வெளியே வேலை செய்தவருக்குப் பணம் கொடுக்கும்போது காட்டப்படும்.';

  @override
  String get cashSourceOutsideLabour => 'வெளி வேலைக்குக் கொடுத்தது';

  @override
  String get outsideLabourPerson => 'வெளி வேலை செய்தவர்';

  @override
  String get outsideLabourPaidSoFar => 'அவருக்குக் கொடுத்தது';

  @override
  String get outsideLabourStillOwed => 'இன்னும் கொடுக்க வேண்டியது';

  @override
  String get outsideLabourPayButton => 'வெளி வேலைக்குக் கொடு';

  @override
  String get outsideLabourPayTitle => 'வெளி வேலைக்குப் பணம்';

  @override
  String get outsideLabourPayAmount => 'இப்போது கொடுத்த தொகை';

  @override
  String get outsideLabourNeedPerson =>
      'வெளி வேலை செய்தவரைத் தேர்ந்தெடுக்கவும்';

  @override
  String outsideLabourOwedHint(String amount) {
    return 'அவருக்கு இன்னும் தர வேண்டியது: $amount';
  }

  @override
  String outsideLabourPaidSaved(String name) {
    return '$name க்கான பணம் சேமிக்கப்பட்டது';
  }

  @override
  String get outsideLabourPickOrAdd =>
      'வரிசையிலிருந்து தேர்ந்தெடுக்கவும் அல்லது புதிய பெயரைச் சேர்க்கவும்';

  @override
  String get idProofPhotosOnly => 'அட்டைப் படங்கள் சேர்க்கப்பட்டன (எண் இல்லை)';

  @override
  String get addressLineLabel => 'முகவரி (வீடு, தெரு, பகுதி)';

  @override
  String get addressCityLabel => 'நகரம் அல்லது ஊர்';

  @override
  String get addressPincodeLabel => 'அஞ்சல் குறியீடு';

  @override
  String get addressPincodeBad => 'அஞ்சல் குறியீடு 6 இலக்கம்';

  @override
  String get idScanPhoneOnly =>
      'அட்டையைப் படிப்பது ஃபோனில் மட்டுமே வேலை செய்யும்';

  @override
  String get idScanButton => 'கேமராவால் கார்டைப் படிக்கவும்';

  @override
  String get idScanFront => 'ஆதார் அட்டையின் முன்பக்கத்தைப் படம் எடுக்கவும்';

  @override
  String get idScanBack => 'இப்போது அட்டையின் பின்பக்கம்';

  @override
  String get idScanSkipBack => 'பின்பக்கம் வேண்டாம்';

  @override
  String get idScanTitle => 'படித்ததைச் சரிபார்க்கவும்';

  @override
  String get idScanHint => 'கேமரா தவறு செய்யலாம். தவறான வரியைத் திருத்துங்கள்.';

  @override
  String get idScanNothing =>
      'எதுவும் படிக்க முடியவில்லை. நல்ல வெளிச்சத்தில் மீண்டும் முயலுங்கள், அல்லது டைப் செய்யுங்கள்.';

  @override
  String get idScanUse => 'இந்த விவரங்களைப் பயன்படுத்து';

  @override
  String get idScanDob => 'பிறந்த தேதி';

  @override
  String get idScanGender => 'பாலினம்';

  @override
  String get idScanRelative => 'தந்தை / தாய் / கணவர்';

  @override
  String get idScanAddress => 'அட்டையில் உள்ள முகவரி';

  @override
  String get idDetailsTitle => 'அடையாள அட்டை விவரங்கள்';

  @override
  String get idDetailsRemove => 'இந்த விவரங்களை நீக்கு';

  @override
  String get idScanSavesPurchase =>
      'வாங்குதலைச் சேமிக்கும்போது, அடையாள எண் அதில் வைக்கப்படும், இந்த விவரங்கள் விற்பவரின் வாடிக்கையாளர் பதிவில் சேமிக்கப்படும்.';

  @override
  String get idScanSavesCustomer =>
      'சேமிக்கும்போது, இந்த விவரங்கள் இந்த வாடிக்கையாளரின் பதிவில் சேமிக்கப்படும்.';

  @override
  String get idAddressUseTitle => 'ஐடி கார்டில் உள்ள முகவரியைப் பயன்படுத்தவா?';

  @override
  String idAddressUseBody(String current, String fromCard) {
    return 'ஐடி கார்டில் $fromCard என்று உள்ளது. சேமித்த முகவரி $current.';
  }

  @override
  String get idAddressUseYes => 'கார்டின் முகவரி';

  @override
  String get idAddressUseNo => 'சேமித்ததை வைத்திரு';

  @override
  String get idScanPincode => 'அஞ்சல் குறியீடு';

  @override
  String get idScanDiscardTitle => 'ஸ்கேன் செய்த விவரங்களை நீக்கவா?';

  @override
  String get idScanDiscardBody =>
      'கேமரா படித்தவையும், இங்கே நீங்கள் திருத்தியவையும் இழக்கப்படும்.';

  @override
  String get idScanDiscardYes => 'நீக்கு';

  @override
  String get leaveFormTitle => 'இந்தப் படிவத்திலிருந்து வெளியேறவா?';

  @override
  String get leaveFormBody =>
      'நீங்கள் உள்ளிட்டவை வரைவாக வைக்கப்படும். தொடர, படிவத்தை மீண்டும் திறக்கவும்.';

  @override
  String get leaveFormYes => 'வெளியேறு';

  @override
  String shotsNext(String number, String total, String name) {
    return '$total படங்களில் $numberவது: $name';
  }

  @override
  String get shotsTake => 'படம் எடு';

  @override
  String get shotsSkip => 'தவிர்';

  @override
  String shotsSkipped(String name) {
    return 'தவிர்க்கப்பட்டது: $name';
  }

  @override
  String get outsideLabourPageEmpty =>
      'எந்த பழுதுபார்ப்பிலும் வெளி வேலை இன்னும் இல்லை. வேலை வெளியே போகும்போது, வெளி வேலை தொகையின் அருகே யார் செய்தார் என்று தேர்வு செய்யவும்.';

  @override
  String get outsideLabourNothingOwed =>
      'வெளி வேலைக்கு எதுவும் தர வேண்டியதில்லை';

  @override
  String get outsideLabourNoPerson => 'நபர் தேர்வு செய்யப்படவில்லை';

  @override
  String get outsideLabourAgreed => 'ஒப்புக்கொண்டது';

  @override
  String get outsideLabourPaidLabel => 'கொடுத்தது';

  @override
  String get outsideLabourOwedLabel => 'தர வேண்டியது';

  @override
  String outsideLabourPayAll(String amount) {
    return 'முழுவதும் கொடு ₹$amount';
  }

  @override
  String get outsideLabourJobPaid => 'முழுதும் கொடுக்கப்பட்டது';

  @override
  String get outsideLabourOlderNotLoaded =>
      'பழைய வேலைகள் ஏறவில்லை. சமீபத்தியவை மட்டும் காட்டப்படுகின்றன.';

  @override
  String outsideLabourPayOne(String amount) {
    return '$amount கொடு';
  }

  @override
  String get shotsClose => 'முடிந்தது';

  @override
  String shotsTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count படங்கள் எடுக்கப்பட்டன',
      one: '1 படம் எடுக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get shotsNoCamera =>
      'கேமரா திறக்கவில்லை. போனின் சொந்த கேமராவைப் பயன்படுத்த இதை மூடவும்.';

  @override
  String get shotGuideFront => 'போனின் முன் பக்கத்தைக் காட்டவும்';

  @override
  String get shotGuideTurnOver => 'போனைத் திருப்பவும்';

  @override
  String get shotGuideLeft => 'இடது பக்கம் தெரியும்படி போனைத் திருப்பவும்';

  @override
  String get shotGuideRight => 'வலது பக்கம் தெரியும்படி போனைத் திருப்பவும்';

  @override
  String get shotGuideEdges =>
      'மேல், கீழ் விளிம்புகள் தெரியும்படி போனைச் சாய்க்கவும்';

  @override
  String get shotGuideCardFront => 'அடையாள அட்டையின் முன் பக்கத்தைக் காட்டவும்';

  @override
  String get shotGuideCardTurnOver => 'அடையாள அட்டையைத் திருப்பவும்';

  @override
  String get shotGuideFace => 'விற்பவரின் முகத்தை நோக்கி கேமராவைப் பிடிக்கவும்';

  @override
  String get shotGuideAny => 'அடுத்த படத்துக்குத் தயாராகவும்';

  @override
  String get punchNotReadyTitle => 'பஞ்ச் இன்னும் தயாராகவில்லை';

  @override
  String get punchGapLocation => 'கடையின் இடம் அமைக்கப்படவில்லை';

  @override
  String get punchGapHours => 'திறக்கும், மூடும் நேரம் அமைக்கப்படவில்லை';

  @override
  String get punchGapPay => 'உங்கள் சம்பளம் அமைக்கப்படவில்லை';

  @override
  String get punchAskOwner =>
      'இதை அமைப்புகளில் முடிக்க உரிமையாளரிடம் கேளுங்கள். பிறகு பஞ்ச் செய்யலாம்.';

  @override
  String get punchOpenSetup => 'வருகைப் பதிவை அமை';

  @override
  String get punchOwnerSetPay =>
      'ஒவ்வொரு ஊழியரின் சம்பளத்தையும் அவர்களின் வருகைப் பக்கத்தில் அமையுங்கள்.';

  @override
  String get salOvertimeRate => 'கூடுதல் நேரத்திற்கு ஒரு மணிக்கான சம்பளம்';

  @override
  String get salOvertimeHelp =>
      'கடையின் ஓவர்டைம் தொகையைப் பயன்படுத்த காலியாக விடுங்கள். இவருக்கு ஓவர்டைம் சம்பளம் இல்லை என்றால் 0 என டைப் செய்யுங்கள்.';

  @override
  String get salBasisHint =>
      'மாதம் என்பது முழு நேர ஊழியர்களுக்கு. நாள் அல்லது மணி என்பது பகுதி நேர ஊழியர்களுக்கு.';

  @override
  String get salPrintSlip => 'சம்பளச் சீட்டை அச்சிடு';

  @override
  String get salPrintAllSlips => 'எல்லா சம்பளச் சீட்டுகளையும் அச்சிடு';

  @override
  String get salSlipNothing =>
      'இந்த மாதத்திற்கு யாருக்கும் சம்பளம் அமைக்கப்படவில்லை.';

  @override
  String get setPapers => 'காகித வடிவமைப்புகள்';

  @override
  String get setPapersSub =>
      'பில்களும் படிவங்களும் எப்படி இருக்க வேண்டும் என்று தேர்வு செய்யுங்கள்';

  @override
  String get setLabelDesign => 'ஸ்டிக்கர் லேபிள் வடிவமைப்பு';

  @override
  String get setLabelDesignSub =>
      'ஸ்டிக்கரில் என்ன, எங்கே வர வேண்டும் என்று தேர்வு செய்யுங்கள்';

  @override
  String get paperBill => 'பில்';

  @override
  String get paperJobCard => 'பழுது அட்டை';

  @override
  String get paperFinalBill => 'பழுது இறுதி பில்';

  @override
  String get paperDeclaration => 'போன் வாங்கும் படிவம்';

  @override
  String get paperPayslip => 'சம்பள சீட்டு';

  @override
  String get designClassic => 'பாரம்பரியம்';

  @override
  String get designModern => 'நவீனம்';

  @override
  String get designCompact => 'சிறியது';

  @override
  String get designPlain => 'கருப்பு வெள்ளை';

  @override
  String get designPick => 'ஒரு வடிவமைப்பைத் தேர்வு செய்யுங்கள்';

  @override
  String get designInUse => 'பயன்பாட்டில்';

  @override
  String get designChanged => 'நீங்கள் மாற்றியது';

  @override
  String get designChange => 'இந்த வடிவமைப்பை மாற்று';

  @override
  String get designColour => 'முக்கிய நிறம்';

  @override
  String get designTop => 'பக்கத்தின் மேல் பகுதி';

  @override
  String get designTopClassic => 'வழக்கமானது';

  @override
  String get designTopBand => 'நிறப் பட்டை';

  @override
  String get designTopCentered => 'நடுவில்';

  @override
  String get designTopSimple => 'சிறியது';

  @override
  String get designMargin => 'ஓரத்தில் இடைவெளி';

  @override
  String get marginTight => 'சிறியது';

  @override
  String get marginNormal => 'சாதாரணம்';

  @override
  String get marginWide => 'பெரியது';

  @override
  String get designShowLogo => 'என் லோகோவைக் காட்டு';

  @override
  String get designShowTerms => 'விதிகளையும் உத்தரவாதத்தையும் காட்டு';

  @override
  String get designShowWatermark => 'பின்னணியில் மங்கலான கடை பெயரைக் காட்டு';

  @override
  String get designShaded => 'பெட்டிகளின் பின்னால் இலகு நிறம்';

  @override
  String get designReset => 'முதல் வடிவத்துக்குத் திரும்பு';

  @override
  String get designSample => 'மாதிரியைப் பார்';

  @override
  String get designThisPhone =>
      'இங்கே நீங்கள் தேர்ந்தெடுப்பதையே இந்தக் கடையில் எல்லோரும் அச்சிடுவார்கள்.';

  @override
  String get designNoPreview => 'முன்னோட்டம் இல்லை';

  @override
  String get labelPartShop => 'கடை பெயர்';

  @override
  String get labelPartTitle => 'போன் பெயர்';

  @override
  String get labelPartSubtitle => 'விவரங்கள்';

  @override
  String get labelPartBarcode => 'பார்கோடு';

  @override
  String get labelPartNumber => 'எண் (எப்போதும் வரும்)';

  @override
  String get labelPartPrice => 'விலை';

  @override
  String get labelDesignStandard => 'வழக்கமானது';

  @override
  String get labelDesignBigPrice => 'பெரிய விலை';

  @override
  String get labelDesignBarcode => 'பார்கோடு மட்டும்';

  @override
  String get labelDesignNamePrice => 'பெயரும் விலையும்';

  @override
  String get labelParts => 'என்ன வர வேண்டும், மேலிருந்து கீழ்';

  @override
  String get labelSizeTitle => 'ஸ்டிக்கர் அளவு';

  @override
  String get labelBigText => 'பெரிய எழுத்து';

  @override
  String get labelMoveUp => 'மேலே நகர்த்து';

  @override
  String get labelMoveDown => 'கீழே நகர்த்து';

  @override
  String get labelSizeNote =>
      'இந்த அளவு போனின் பிரிண்ட் மெனுவில் அச்சிடும்போது பயன்படும். புளூடூத் பிரிண்டர் லேபிள் பிரிண்டரில் வைத்த அளவைப் பயன்படுத்தும்.';

  @override
  String get previewButton => 'முன்னோட்டம்';

  @override
  String get previewZoomIn => 'பெரிதாக்கு';

  @override
  String get previewZoomOut => 'சிறிதாக்கு';

  @override
  String get previewFit => 'திரைக்கு பொருத்து';

  @override
  String get previewHint =>
      'பெரிதாக்க இரு விரலால் அழுத்துங்கள் அல்லது இருமுறை தட்டுங்கள். நகர்த்த இழுக்கவும்.';

  @override
  String get previewUnavailable =>
      'இந்த போனில் முன்னோட்டம் காட்ட முடியவில்லை. அச்சிடலாம் அல்லது அனுப்பலாம்.';

  @override
  String get previewLoading => 'பக்கம் தயாராகிறது';

  @override
  String previewPage(int n, int total) {
    return 'பக்கம் $n / $total';
  }

  @override
  String get pushCheckTitle => 'ஆப் மூடியிருக்கும்போது செய்திகள்';

  @override
  String get pushPhoneYes =>
      'ஆப் மூடியிருக்கும்போது செய்தி பெற இந்த போன் பதிவு செய்யப்பட்டுள்ளது.';

  @override
  String get pushPhoneNo =>
      'இந்த போன் இன்னும் பதிவாகவில்லை. இணையத்துடன் ஆப்பைத் திறந்து, அறிவிப்புகளை அனுமதித்து, மீண்டும் இங்கே பாருங்கள்.';

  @override
  String get pushServerNever =>
      'கடையின் சர்வர் இன்னும் எந்தச் செய்தியும் அனுப்பவில்லை. குழு வேலை செய்திருந்தால், சர்வர் பகுதி அமைக்கப்படவில்லை அல்லது வெளியிடப்படவில்லை.';

  @override
  String pushServerLast(String date) {
    return 'கடையின் சர்வர் கடைசியாக $date அன்று செய்தி அனுப்பியது.';
  }

  @override
  String get pushNotYours =>
      'நீங்கள் செய்தவற்றைப் பற்றிய செய்தி உங்களுக்கு வராது. சோதிக்க, வேறு போனில் ஒரு ஊழியர் பழுது எடுக்கவோ பில் போடவோ சொல்லுங்கள். ஆப் மூடியிருந்தாலும் உரிமையாளர் போன் ஒலிக்க வேண்டும்.';

  @override
  String get moreChangeStatus => 'நிலையை மாற்று';

  @override
  String get similarTitle => 'ஏற்கெனவே உள்ளதைப் போல் தெரிகிறது';

  @override
  String similarBody(String value) {
    return '“$value” பட்டியலில் உள்ளதற்கு நெருக்கமாக உள்ளது. அதையே பயன்படுத்தவா, அல்லது புதியதாகச் சேர்க்கவா?';
  }

  @override
  String similarUse(String value) {
    return '“$value” ஐப் பயன்படுத்து';
  }

  @override
  String similarAddNew(String value) {
    return '“$value” ஐ புதியதாகச் சேர்';
  }

  @override
  String addOptionNamed(String value) {
    return '“$value” ஐச் சேர்';
  }

  @override
  String get ledgerNothingYet => 'இன்னும் எதுவும் செலுத்தப்படவில்லை';

  @override
  String get ledgerPaid => 'செலுத்தியது';

  @override
  String get ledgerPaidTotal => 'மொத்தம் செலுத்தியது';

  @override
  String get ledgerAdvance => 'முன்பணம்';

  @override
  String get ledgerAtPickup => 'வாங்கும்போது செலுத்தியது';

  @override
  String get ledgerGivenBack => 'திருப்பிக் கொடுத்தது';

  @override
  String get ledgerStillToCollect => 'இன்னும் வசூலிக்க வேண்டியது';

  @override
  String get ledgerAtCounter => 'கவுண்டரில் செலுத்தியது';

  @override
  String get ledgerCollectedLater => 'பிறகு வசூலித்தது';

  @override
  String get ledgerRefund => 'திருப்பிச் செலுத்தியது';

  @override
  String get ledgerToSeller => 'விற்பவருக்குச் செலுத்தியது';

  @override
  String get ledgerPurchase => 'போனுக்குச் செலுத்தியது';

  @override
  String get ledgerStillToPay => 'விற்பவருக்கு இன்னும் தர வேண்டியது';

  @override
  String get ledgerCosts => 'செலவுகள்';

  @override
  String get ledgerResult => 'விளைவு';

  @override
  String get imeiTopTitle => 'முதலில் IMEI-ஐ ஸ்கேன் செய்யவும்';

  @override
  String get imeiTopBody => 'பிராண்ட், மாடல், IMEI தானாக நிரம்பும்';

  @override
  String get imeiTopButton => 'IMEI ஸ்கேன்';

  @override
  String get imeiTopAgain => 'மீண்டும் ஸ்கேன்';

  @override
  String get imeiTopLooking => 'மாடலைத் தேடுகிறது...';

  @override
  String imeiTopFound(String device) {
    return 'மாடல் கிடைத்தது: $device';
  }

  @override
  String get imeiTopNotFound =>
      'இந்த மாடல் பட்டியலில் இன்னும் இல்லை. பிராண்டையும் மாடலையும் கீழே டைப் செய்யவும்.';

  @override
  String get imeiTopCouldNot =>
      'இப்போது மாடல் பட்டியலைப் பார்க்க முடியவில்லை. பிராண்டையும் மாடலையும் கீழே டைப் செய்யவும்.';

  @override
  String imeiTopDiffers(String device) {
    return 'பட்டியல் சொல்வது $device. கீழே டைப் செய்தது வேறு.';
  }

  @override
  String get imeiTopUse => 'பட்டியலை எடு';

  @override
  String get imeiTopCheckDigit =>
      'இந்த IMEI-யின் கடைசி எண் பொருந்தவில்லை. மீண்டும் ஸ்கேன் செய்யவும் அல்லது எண்ணைச் சரிபார்க்கவும்.';

  @override
  String idScanFrontOf(String card) {
    return '$card முன் பக்கத்தை புகைப்படம் எடுக்கவும்';
  }

  @override
  String get idScanCardAadhaar => 'ஆதார் அட்டை';

  @override
  String get idScanCardPan => 'பான் அட்டை';

  @override
  String get idScanCardVoter => 'வாக்காளர் அட்டை';

  @override
  String get idScanCardLicence => 'ஓட்டுநர் உரிமம்';

  @override
  String dateMonthsCount(int count) {
    return '$count மாதம்';
  }

  @override
  String get dateOneYear => '1 வருடம்';

  @override
  String get reportRangeFrom => 'எந்த நாளிலிருந்து?';

  @override
  String get reportRangeTo => 'எந்த நாள் வரை?';

  @override
  String get settingsSounds => 'கிளிக் மற்றும் அதிர்வு';

  @override
  String get settingsSoundsHelp =>
      'தேதி சக்கரங்களில் டிக், ஸ்கேன் படித்ததும் அல்லது சேமித்ததும் கிளிக் மற்றும் அதிர்வு, சேமிக்காவிட்டால் இரண்டு அதிர்வு. இந்த போனின் தொடு ஒலி, அதிர்வு அமைப்பைப் பின்பற்றும்.';

  @override
  String get attHowTitle => 'வருகையும் சம்பளமும் எப்படி வேலை செய்கிறது';

  @override
  String get attHow1 =>
      'ஊழியர்கள் வரும்போது ‘உள்ளே’ (Punch in), போகும்போது ‘வெளியே’ (Punch out) தட்டுவார்கள். இந்த பொத்தான் முகப்புத் திரையில் உள்ளது.';

  @override
  String get attHow2 =>
      'மாத இறுதியில் மேலும் > வருகை திறந்து ஒருவரைத் தட்டுங்கள். வேலை செய்த நாட்கள், தாமத நாட்கள், கூடுதல் நேரம் தெரியும்.';

  @override
  String get attHow3 =>
      'அதே பக்கத்தில் சம்பளம் வையுங்கள், முன்பணம், போனஸ் அல்லது பிடித்தம் சேருங்கள், பிறகு ‘கொடுத்ததாகக் குறி’ தட்டுங்கள். அந்தப் பணம் செலவுகளில் சேரும்.';

  @override
  String get attSetupTitle => 'அமைப்பு முன்னேற்றம்';

  @override
  String get attCheckSpot =>
      'கடை இடம் சேமிக்கப்பட்டது (அல்லது தூரச் சோதனை அணைந்துள்ளது)';

  @override
  String get attCheckHours => 'திறக்கும் நேரம் வைக்கப்பட்டது';

  @override
  String get attCheckOff => 'வாராந்திர விடுமுறை நாள் தேர்ந்தெடுக்கப்பட்டது';

  @override
  String get attCheckOffStatus => 'தூரச் சோதனை அணைந்துள்ளது';

  @override
  String get attCardWhere => 'உங்கள் கடை எங்கே உள்ளது?';

  @override
  String get attCardWhereHelp =>
      'இது இயக்கத்தில் இருந்தால், ஊழியர்கள் கடையில் இருக்கும்போது மட்டுமே பதிவு செய்ய முடியும். கடைக்குள் கல்லாவின் அருகில் நின்று பச்சை பொத்தானை ஒருமுறை தட்டுங்கள்.';

  @override
  String get attSpotIsSet => 'கடை இடம் சேமிக்கப்பட்டது';

  @override
  String get attSpotIsMissing => 'கடை இடம் இன்னும் சேமிக்கப்படவில்லை';

  @override
  String get attSpotHow =>
      'குறிப்பு: போனில் இருப்பிடத்தை இயக்கி சில வினாடிகள் காத்திருங்கள். கடைக்குள் இருக்கும்போது செய்யுங்கள், வெளியே அல்ல.';

  @override
  String get attRadiusSmall =>
      '50 மீ: சிறிய கடை. ஊழியர்கள் உள்ளே அல்லது வாசலில் இருக்க வேண்டும்.';

  @override
  String get attRadiusMedium =>
      '100 மீ: கடையும் அதன் முன் தெருவும். பெரும்பாலான கடைகளுக்கு நல்லது.';

  @override
  String get attRadiusLarge =>
      '200 மீ: பெரிய கடை, அல்லது சந்தை/மாலுக்குள் உள்ள கடை.';

  @override
  String get attRadiusHuge =>
      '500 மீ: மிகப் பெரிய பகுதி. ஊழியர்கள் வெகு தொலைவிலிருந்தும் பதிவு செய்யலாம்.';

  @override
  String get attLateHelp =>
      'திறக்கும் நேரமும் சலுகை நேரமும் முடிந்த பிறகு பதிவு செய்தால் அவர் தாமதம்.';

  @override
  String get attHalfDayHelp =>
      'ஒருவர் ஒரு நாளில் இதைவிடக் குறைந்த மணி நேரம் வேலை செய்தால் அந்த நாள் அரை நாள். அணைத்திருந்தால், பதிவு உள்ள ஒவ்வொரு நாளும் முழு நாள்.';

  @override
  String get attWeeklyOffHelp =>
      'ஊழியர்களுக்கு கடை மூடியிருக்கும் நாளை அல்லது நாட்களைத் தேர்ந்தெடுங்கள். இந்த நாட்கள் வராதது என கணக்கிடப்படாது.';

  @override
  String get attPayCardTitle => 'சம்பளம் எப்படி கணக்கிடப்படுகிறது';

  @override
  String get attPayCardHelp =>
      'ஒருவரின் மாதத்தைத் திறந்து சம்பளம் கொடுக்கும்போது இந்த இரண்டு அமைப்புகள் பயன்படும்.';

  @override
  String get attPayExampleMonth =>
      'எடுத்துக்காட்டு: 31 நாள் மாதத்தில், ஒரு நாள் சம்பளம் = சம்பளம் ÷ 31.';

  @override
  String attPayExample(String salary, String days, String perDay) {
    return 'எடுத்துக்காட்டு: ₹$salary சம்பளம் ÷ $days = ஒரு நாளுக்கு ₹$perDay.';
  }

  @override
  String get staffRolesTitle => 'யார் என்ன செய்யலாம்';

  @override
  String get staffRoleAdminLong =>
      'உரிமையாளர் மற்றும் நீங்கள் நம்பும் நபர்கள். செலவு, லாபம், அறிக்கைகள், சம்பளம் பார்க்கலாம்; அமைப்புகள், பணியாளர்களை மாற்றலாம்.';

  @override
  String get staffRoleStaffLong =>
      'உங்கள் குழு. வருகை பதிவு, பில் போடுதல், பழுது எடுத்தல், விற்பனை செய்யலாம். செலவு, லாபம், அறிக்கை, சம்பளத்தைப் பார்க்கவும் அமைப்புகளை மாற்றவும் முடியாது.';

  @override
  String get staffRolesHowTo =>
      'ஒருவரைச் சேர்க்க ‘அழை’ தட்டி அவர் மின்னஞ்சலை உள்ளிடுங்கள். அந்த மின்னஞ்சலால் உள்நுழைந்தால் அவர் சேர்ந்துவிடுவார். பங்கை மாற்ற அல்லது நீக்க, பெயருக்கு அருகில் உள்ள மூன்று-புள்ளி பொத்தானைத் தட்டுங்கள்.';

  @override
  String get staffRoleAdminShort =>
      'நிர்வாகி: செலவு, லாபம், அறிக்கை, சம்பளம் பார்க்கலாம்; அமைப்புகள், பணியாளர்களை மாற்றலாம்.';

  @override
  String get staffRoleStaffShort =>
      'பணியாளர்: பில், விற்பனை, பழுது எடுக்கலாம். செலவு, லாபம், அறிக்கை, சம்பளத்தைப் பார்க்கவும் அமைப்புகளை மாற்றவும் முடியாது.';

  @override
  String get salStepsTitle => 'சம்பளம் கொடுப்பது எப்படி';

  @override
  String get salSteps =>
      '1. மேலே உள்ள நாட்களையும் தொகைகளையும் சரிபாருங்கள்.\n2. ஏற்கனவே கொடுத்த முன்பணம், போனஸ் அல்லது பிடித்தம் இருந்தால் சேருங்கள்.\n3. வைத்துக்கொள்ள ‘மாதத்தைச் சேமி’ தட்டுங்கள்.\n4. பணம் கொடுக்கும்போது ‘கொடுத்ததாகக் குறி’ தட்டுங்கள். அது செலவுகளில் சேரும்.';

  @override
  String get salBasisMonthlyHelp =>
      'மாதம்: ஒவ்வொரு மாதமும் ஒரே சம்பளம். வராத நாட்கள், அரை நாட்களுக்குப் பணம் பிடிக்கப்படும்.';

  @override
  String get salBasisDailyHelp =>
      'நாள்: வேலை செய்த ஒவ்வொரு நாளுக்கும் ஒரு தொகை.';

  @override
  String get salBasisHourlyHelp =>
      'மணி: வேலை செய்த ஒவ்வொரு மணி நேரத்துக்கும் ஒரு தொகை.';

  @override
  String get setWhatIsThis => 'இது எதற்கு?';

  @override
  String get setDiscountsExample =>
      'எடுத்துக்காட்டு: ₹1,000 பில்லில் குடும்பம் (10%) என்றால் வாடிக்கையாளர் ₹900 செலுத்துவார்.';

  @override
  String get repairWarrantyExample =>
      'எடுத்துக்காட்டு: 30 நாட்கள். மார்ச் 1 அன்று திருப்பிக் கொடுத்த போனுக்கு மார்ச் 31 வரை வாரண்டி.';

  @override
  String get checklistExample =>
      'எடுத்துக்காட்டு: டிஸ்ப்ளே, டச், சார்ஜிங், ஸ்பீக்கர். போனைத் திருப்பிக் கொடுக்கும் முன் பழுது பக்கத்தில் ஒவ்வொன்றையும் டிக் செய்ய வேண்டும்.';

  @override
  String get shopDetailsExtra =>
      'இவற்றை ஒருமுறை நிரப்புங்கள். எல்லா ஊழியர் போன்களும் இதையே பயன்படுத்தும்.';

  @override
  String get setPapersSubLong =>
      'ஒவ்வொரு தாளும் எப்படி இருக்க வேண்டும் என்று தேர்ந்தெடுங்கள்: பில், வேலைத் தாள், வாங்கும் படிவம், சம்பளச் சீட்டு. மாதிரியைப் பார்க்க ஒரு வடிவைத் தட்டுங்கள்.';

  @override
  String get setLabelDesignSubLong =>
      'போன்கள், பொருட்களுக்கான சிறிய ஸ்டிக்கரில் என்ன அச்சிட வேண்டும் (பெயர், விலை, IMEI, பார்கோடு), எங்கே என்று தேர்ந்தெடுங்கள்.';

  @override
  String get helpStartTour => 'சுற்றிப் பார்க்கத் தொடங்கு';

  @override
  String get lineCustomers => 'இங்கே வாங்கிய, விற்ற, பழுது பார்த்த அனைவரும்';

  @override
  String get lineDuePayments => 'வாடிக்கையாளர்கள் தர வேண்டிய பணம்';

  @override
  String get lineEnquiries => 'வாடிக்கையாளர்கள் கேட்டவை';

  @override
  String get lineScanner =>
      'குறியீட்டை வைத்து போன், பொருள், பழுதைக் கண்டுபிடிக்க';

  @override
  String get lineLabels => 'போன், பொருட்களுக்கான விலை ஸ்டிக்கர்கள்';

  @override
  String get lineExpenses => 'கடையிலிருந்து வெளியே போகும் பணம்';

  @override
  String get lineSuppliers => 'நீங்கள் சரக்கு வாங்கும் கடைகள்';

  @override
  String get lineReports => 'கடை எப்படி நடக்கிறது';

  @override
  String get lineRatings => 'வாடிக்கையாளர்கள் தந்த நட்சத்திரங்கள்';

  @override
  String get lineTasksAdmin => 'ஊழியர்களுக்கு நீங்கள் தரும் வேலைகள்';

  @override
  String get lineTasksStaff => 'உரிமையாளர் உங்களுக்குத் தந்த வேலைகள்';

  @override
  String get lineImportContacts =>
      'இந்த போனின் தொடர்புகளிலிருந்து வாடிக்கையாளர்களைச் சேர்க்க';

  @override
  String get lineProducts => 'நீங்கள் விற்கும் பொருட்கள், மீதி எத்தனை';

  @override
  String get lineOutsideLabour => 'உங்களுக்காக பழுது பார்க்கும் வெளி ஆட்கள்';

  @override
  String get lineOwedToSellers => 'வாங்கிய போன்களுக்கு நீங்கள் தர வேண்டிய பணம்';

  @override
  String get lineStaff => 'கடையில் வேலை செய்பவர்கள்';

  @override
  String get lineAttendance => 'யார் எப்போது வேலைக்கு வந்தார்கள்';

  @override
  String get introProducts =>
      'கவர், சார்ஜர், கண்ணாடி போன்ற நீங்கள் விற்கும் பொருட்கள். மீதி எத்தனை, எதை வாங்க வேண்டும் என்று பார்க்கலாம். விற்றால் இருப்பு தானாகக் குறையும்.';

  @override
  String get introOutsideLabour =>
      'உங்களுக்காக பழுது பார்க்கும் வெளி ஆட்கள். ஒவ்வொருவரும் செய்த வேலை, தந்த பணம், இன்னும் தர வேண்டியது எல்லாம் பார்க்கலாம்.';

  @override
  String get introOwedToSellers =>
      'கடைக்கு போன் விற்று, முழுப் பணம் இன்னும் பெறாதவர்கள். பணம் தரும்போது விற்றவருக்குப் பணம் தரும் பொத்தானைத் தட்டவும்.';

  @override
  String get introStaff =>
      'கடையில் வேலை செய்பவர்கள். புதியவரைச் சேர்க்கலாம், ஒவ்வொருவரும் எதைப் பார்க்கலாம், செய்யலாம் என்று தேர்வு செய்யலாம்.';

  @override
  String get introAttendance =>
      'யார் எப்போது வேலைக்கு வந்தார்கள். ஊழியர்கள் வரும்போதும் போகும்போதும் பதிவு செய்வார்கள்.';

  @override
  String get rateSayFriendly => 'அன்பாகப் பேசினார்';

  @override
  String get rateSayExplained => 'நன்றாக விளக்கினார்';

  @override
  String get rateSayQuick => 'உடனே உதவினார்';

  @override
  String get rateSayRude => 'மரியாதை இல்லை';

  @override
  String get rateSayUnexplained => 'விளக்கவில்லை';

  @override
  String get rateSayWaited => 'காத்திருக்க வைத்தார்';

  @override
  String get rateSayWorks => 'நன்றாக வேலை செய்கிறது';

  @override
  String get rateSayNeat => 'நேர்த்தியான வேலை';

  @override
  String get rateSaySafe => 'தகவல்கள் பாதுகாப்பாக இருந்தன';

  @override
  String get rateSayNotfixed => 'பிரச்சனை சரியாகவில்லை';

  @override
  String get rateSayNewproblem => 'புதிய பிரச்சனை வந்தது';

  @override
  String get rateSayUntidy => 'நேர்த்தியாக இல்லை';

  @override
  String get rateSayQuality => 'நல்ல தரம்';

  @override
  String get rateSayWanted => 'நான் தேடியது கிடைத்தது';

  @override
  String get rateSayChoice => 'நிறைய வகைகள்';

  @override
  String get rateSayNotastold => 'சொன்னபடி இல்லை';

  @override
  String get rateSayFault => 'பிரச்சனை உள்ளது';

  @override
  String get rateSayFewchoices => 'வகைகள் குறைவு';

  @override
  String get rateSayOntime => 'சொன்ன நேரத்தில் கிடைத்தது';

  @override
  String get rateSayGoodprice => 'நல்ல விலை';

  @override
  String get rateSaySlow => 'நிறைய நேரம் ஆனது';

  @override
  String get rateSayCostly => 'விலை அதிகம்';

  @override
  String get rateSaySurprise => 'செலவை முன்பே சொல்லவில்லை';

  @override
  String get ratePartWho => 'உங்களுக்கு உதவியவர்';

  @override
  String get ratePartRepair => 'பழுதுபார்ப்பு';

  @override
  String get ratePartSale => 'நீங்கள் வாங்கியது';

  @override
  String get ratePartTime => 'நேரமும் விலையும்';

  @override
  String get rateStepPick => 'நட்சத்திரங்களைத் தட்டவும்';

  @override
  String get rateLike => 'எது பிடித்தது?';

  @override
  String get rateBetter => 'எதை இன்னும் நன்றாகச் செய்யலாம்?';

  @override
  String get rateWrong => 'என்ன தவறு நடந்தது?';

  @override
  String get rateMany => 'எத்தனை வேண்டுமானாலும் தேர்வு செய்யலாம்';

  @override
  String get rateNext => 'அடுத்து';

  @override
  String get rateSkip => 'தவிர்';

  @override
  String get rateTitleAny => 'எங்களை மதிப்பிடுங்கள்';

  @override
  String get ratingsWeakTitle => 'எந்தப் பகுதி பலவீனம்';

  @override
  String get ratingsNobody => 'பெயர் இல்லை';

  @override
  String get ratingsByPerson => 'ஆள் வாரியாக';

  @override
  String get ratingsSells => 'விற்பனை';

  @override
  String get ratingsPartWho => 'உதவியவர்';

  @override
  String get ratingsPartSale => 'வாங்கிய பொருள்';

  @override
  String get setRatingAnswers => 'தயார் பதில்கள்';

  @override
  String get setRatingAnswersSub =>
      'மதிப்பிடும்போது வாடிக்கையாளர் தட்டும் பதில்கள்';

  @override
  String get setRatingAnswersHelp =>
      'நட்சத்திரம் தந்த பிறகு வாடிக்கையாளர் இவற்றில் ஒன்றைத் தட்டலாம். அதிக நட்சத்திரத்துக்கும் குறைந்த நட்சத்திரத்துக்கும் தனிப் பட்டியல். மாற்றம் அடுத்து கேட்கும் மதிப்பீட்டிலிருந்து வரும்.';

  @override
  String get setRatingHigh => '4 அல்லது 5 நட்சத்திரம்';

  @override
  String get setRatingLow => '1 முதல் 3 நட்சத்திரம்';

  @override
  String get setRatingAdd => 'பதிலைச் சேர்';

  @override
  String get setRatingReset => 'வழக்கமான பதில்களை மீண்டும் வை';

  @override
  String get setRatingLong => '40 எழுத்துகளுக்குள் வைக்கவும்.';

  @override
  String get setRatingFull =>
      'ஒரு பட்டியலில் 8 பதில்கள் வரை. முதலில் ஒன்றை நீக்கவும்.';

  @override
  String get setRatingHave => 'இந்தப் பதில் ஏற்கனவே பட்டியலில் உள்ளது.';

  @override
  String get setRatingNone =>
      'இங்கே பதில்கள் இல்லை. வாடிக்கையாளர் நட்சத்திரங்களை மட்டும் பார்ப்பார்.';

  @override
  String ratingBill(String number) {
    return 'பில் $number';
  }

  @override
  String rateStepOf(int step, int total) {
    return 'படி $step / $total';
  }

  @override
  String get introCustomers =>
      'உங்களிடம் போன் வாங்கிய, விற்ற அல்லது பழுது பார்த்த அனைவரும். ஒருவரைத் தட்டினால் அவரின் பில்கள், பழுதுகள், வாலட், நிலுவை தெரியும். இங்கே சேர்க்கலாம், அல்லது பில் போடும்போதும் பழுது எடுக்கும்போதும் ‘புதியது சேர்’ மூலம் சேர்க்கலாம்.';

  @override
  String get introDuePayments =>
      'பில்கள், பழுதுகளில் வாடிக்கையாளர்கள் கடைக்குத் தர வேண்டிய பணம், ஒருவருக்கு ஒரு வரி. வசூலிக்க வாடிக்கையாளரைத் தட்டுங்கள். ஃபைனான்ஸ் பில்கள் இங்கே இல்லை, ஏனெனில் ஃபைனான்ஸ் நிறுவனம் உங்களுக்குக் கொடுக்கும்.';

  @override
  String get introEnquiries =>
      'உங்களிடம் இல்லாத போன் அல்லது பாகத்தைக் கேட்ட வாடிக்கையாளர்கள். அவர் கேட்டதையும் எண்ணையும் சேமித்து, திரும்ப அழைக்கும் நாளை வையுங்கள்; நேரம் வந்ததும் அழையுங்கள்.';

  @override
  String get introScanner =>
      'ஒரு IMEI அல்லது பார்கோடு மீது கேமராவைக் காட்டி, அது எந்த போன், பொருள் அல்லது பழுதுக்கு உரியது என்று கண்டுபிடியுங்கள்.';

  @override
  String get introLabels =>
      'போன்கள், பொருட்களுக்கு விலை ஸ்டிக்கரை லேபிள் பிரிண்டரில் அச்சிடுங்கள். ஸ்டிக்கரில் என்ன வரும் என்பது அமைப்புகள் > லேபிள் வடிவமைப்பில் உள்ளது.';

  @override
  String get introExpenses =>
      'கடையிலிருந்து வெளியே போகும் பணம்: வாடகை, டீ, பாகங்கள், சம்பளம் போன்றவை. ஒவ்வொன்றும் அறிக்கைகளில் கணக்கிடப்படும்.';

  @override
  String get introSuppliers =>
      'நீங்கள் சரக்கு வாங்கும் கடைகள். என்ன வாங்கினீர்கள், எவ்வளவு கொடுத்தீர்கள், இன்னும் எவ்வளவு தர வேண்டும் என்று பதிந்து, மீதியைப் பின்னர் கொடுங்கள்.';

  @override
  String get introReports =>
      'கடை எப்படி நடக்கிறது: ஒரு நாள், வாரம், மாதம் அல்லது நீங்கள் தேர்ந்தெடுக்கும் தேதிகளுக்கு வரவு, செலவு, லாபம். நிர்வாகிகள் மட்டுமே இதைப் பார்க்க முடியும்.';

  @override
  String get introRatings =>
      'பழுதுக்குப் பிறகு வாடிக்கையாளர்கள் கொடுத்த நட்சத்திரங்கள், எத்தனை பேர் பதில் அளித்தார்கள் என்பதுடன்.';

  @override
  String get introTasksAdmin =>
      'நீங்கள் பணியாளர்களுக்குக் கொடுக்கும் வேலைகள், ஒருமுறை அல்லது தினமும். பணியாளர்கள் ‘என் பணிகள்’ இல் பார்த்து, முடிந்ததும் டிக் செய்வார்கள்.';

  @override
  String get introTasksStaff =>
      'உரிமையாளர் உங்களுக்குக் கொடுத்த வேலைகள். முடிந்ததும் ஒவ்வொன்றையும் டிக் செய்யுங்கள்.';

  @override
  String get introImportContacts =>
      'இந்த போனின் தொடர்புகளிலிருந்து வாடிக்கையாளர்களைக் கொண்டு வாருங்கள்; மீண்டும் தட்டச்சு செய்ய வேண்டாம்.';

  @override
  String get homeAttendance => 'வருகை';

  @override
  String homeLateCount(int count) {
    return 'தாமதம் · $count';
  }

  @override
  String homeDueTodayCount(int count) {
    return 'இன்று தர வேண்டியது · $count';
  }

  @override
  String homeReadyCount(int count) {
    return 'எடுக்கத் தயார் · $count';
  }

  @override
  String homeCallBacksCount(int count) {
    return 'இன்று திரும்ப அழைக்க · $count';
  }

  @override
  String homeReadySince(String when) {
    return '$when முதல் தயார்';
  }

  @override
  String homeReadyMessage(String device) {
    return 'வணக்கம், உங்கள் $device தயார். வந்து வாங்கிக்கொள்ளுங்கள்.';
  }

  @override
  String homeWants(String model) {
    return '$model வேண்டும்';
  }

  @override
  String homeCallAt(String time) {
    return '$timeக்கு அழைக்கவும்';
  }

  @override
  String homeCallSince(String when) {
    return '$when முதல் அழைக்க வேண்டியது';
  }

  @override
  String get homeYesterday => 'நேற்று';

  @override
  String get homeCall => 'அழை';

  @override
  String get homeWhatsApp => 'WhatsApp';

  @override
  String get homeSwipeHint =>
      'அழைக்க வலப்பக்கம், WhatsApp-க்கு இடப்பக்கம் தள்ளவும்';

  @override
  String get homeNoNumber => 'இந்த வாடிக்கையாளருக்கு எண் இல்லை';

  @override
  String get homeCouldNotOpen => 'அழைப்பு அல்லது WhatsApp திறக்கவில்லை';

  @override
  String homeMostAsked(String models) {
    return 'அதிகம் கேட்டது: $models';
  }

  @override
  String get homeOwnerOnly => 'உரிமையாளருக்கு மட்டும்';

  @override
  String get homeBillsNotPaid => 'இன்னும் செலுத்தாத பில்கள்';

  @override
  String get homeStartNew =>
      'புதிய விற்பனை, பழுது, போன் வாங்குதல் அல்லது விசாரணை';

  @override
  String get homeCloseMenu => 'மூடு';

  @override
  String homeWorkedToday(String time) {
    return 'இன்று $time';
  }

  @override
  String homeClock(String h, String m, String s) {
    return '$h ம $m நி $s வி';
  }

  @override
  String tabHeaderOpen(int count) {
    return '$count திறந்தவை';
  }

  @override
  String tabHeaderLate(int count) {
    return '$count தாமதம்';
  }

  @override
  String tabHeaderDueToday(int count) {
    return 'இன்று $count';
  }

  @override
  String tabHeaderToday(String amount) {
    return 'இன்று ₹$amount';
  }

  @override
  String tabHeaderOwed(String amount) {
    return '₹$amount பாக்கி';
  }

  @override
  String tabHeaderOnHand(int count) {
    return 'கையில் $count';
  }

  @override
  String tabHeaderPaid(String amount) {
    return 'கொடுத்தது ₹$amount';
  }

  @override
  String get chipLate => 'தாமதம்';

  @override
  String get chipReady => 'தயார்';

  @override
  String get chipWaitingOk => 'ஒப்புதலுக்காக';

  @override
  String get chipPartsAwaiting => 'பாகங்களுக்காக';

  @override
  String get helpRepairTabsTitle => 'தாவல்களின் பொருள்';

  @override
  String get helpRepairTabs =>
      'திறந்தவை = கடையில் இன்னும் உள்ள எல்லா வேலைகளும். என் வேலைகள் = உங்களுக்குக் கொடுத்தவை. இன்று = இன்று தருவதாகச் சொன்னவை. தாமதம் = சொன்ன நாள் கடந்துவிட்டது. தயார் = சரிசெய்தாகிவிட்டது, வாடிக்கையாளருக்காகக் காத்திருக்கிறது. ஒப்புதலுக்காக = விலைக்கு வாடிக்கையாளர் ஒப்புக்கொள்ள வேண்டும். மற்றவை வேலையின் நிலை. தேடல் முடிந்த வேலைகள் உட்பட எல்லாவற்றிலும் தேடும்.';

  @override
  String get helpSaleTabsTitle => 'தாவல்களின் பொருள்';

  @override
  String get helpSaleTabs =>
      'முடிந்தவை = முடிந்த பில்கள்; சரக்கு வெளியே போய்விட்டது. வரைவுகள் = தொடங்கி முடிக்காத பில்கள்: இன்னும் எதுவும் நகரவில்லை, முடியுங்கள் அல்லது நீக்குங்கள். ரத்து = திரும்பப் பெற்ற பில்கள். எல்லாம் = எல்லா பில்களும்.';

  @override
  String get swipeToContactHint =>
      'அழைக்க வலதுபுறம், WhatsApp-க்கு இடதுபுறம் இழுக்கவும்';

  @override
  String get pickDateTitle => 'நாளைத் தேர்ந்தெடுங்கள்';

  @override
  String timeNowAt(String time) {
    return 'இப்போது · $time';
  }

  @override
  String get patternSheetSub =>
      'வாடிக்கையாளர் போனைத் திறப்பது போலவே வரையுங்கள்';

  @override
  String get patternOrder => 'வரிசை';

  @override
  String get patternSheetHint =>
      'வட்டமிட்ட புள்ளியில்தான் வாடிக்கையாளர் தொடங்குகிறார். அவர் பார்க்கும்போதே வரைந்து, சரிபார்க்கச் சொல்லுங்கள்.';

  @override
  String get imeiScanWaiting => 'பார்கோடைக் காட்டுங்கள்';

  @override
  String get formDraftSaved => 'வரைவு சேமிக்கப்பட்டது';

  @override
  String get repStepCustomer => 'வாடிக்கையாளர், போன்';

  @override
  String get repStepLock => 'லாக், பிரச்சனைகள்';

  @override
  String get repStepMoney => 'பணம், தேதிகள்';

  @override
  String get repStepCustomerQ => 'யாருடைய போன்?';

  @override
  String get repStepLockQ => 'எப்படி லாக் செய்யப்பட்டுள்ளது, என்ன பிரச்சனை?';

  @override
  String wizNextTo(String step) {
    return 'அடுத்து: $step';
  }

  @override
  String get ownerOnly => 'உரிமையாளருக்கு மட்டும்';

  @override
  String get saleStepBill => 'பில்';

  @override
  String get saleStepPayment => 'கட்டணம்';

  @override
  String get saleStepBillQ => 'யார் வாங்குகிறார், என்ன?';

  @override
  String get saleStepPaymentQ => 'எப்படிச் செலுத்துகிறார்?';

  @override
  String get saleScanTitle => 'போன் அல்லது பொருளை ஸ்கேன் செய்யுங்கள்';

  @override
  String get saleScanBody => 'நேராக பில்லில் சேரும்';

  @override
  String saleScanAlready(String name) {
    return '$name ஏற்கனவே இந்த பில்லில் உள்ளது';
  }

  @override
  String saleScanNothing(String code) {
    return '$code குறியீடுள்ள எதுவும் கடையில் இல்லை';
  }

  @override
  String saleScanAdded(String name) {
    return '$name பில்லில் சேர்ந்தது';
  }

  @override
  String get saleScanNext =>
      'அடுத்ததை ஸ்கேன் செய்யுங்கள், அல்லது முடிந்தது தட்டுங்கள்';

  @override
  String saleScanCount(int count) {
    return '$count சேர்க்கப்பட்டன';
  }

  @override
  String saleScanNoneLeft(String name) {
    return 'அலமாரியில் மேலும் $name இல்லை';
  }

  @override
  String saleLinesPieces(int lines, int pieces) {
    return '$lines வரிகள் · $pieces எண்ணிக்கை';
  }

  @override
  String get billDiscountRupees => '₹ தொகை';

  @override
  String get billDiscountPercent => 'பில்லில் %';

  @override
  String billDiscountNewTotal(String off, String total) {
    return '$off குறைவு · புதிய மொத்தம் $total';
  }

  @override
  String get pickSearchBrand => 'பிராண்டைத் தேடவும் அல்லது தட்டச்சு செய்யவும்';

  @override
  String pickSearchModels(String brand) {
    return '$brand மாடல்களைத் தேடுங்கள்';
  }

  @override
  String get salePaidBy => 'பணம் செலுத்திய விதம்';

  @override
  String get homeRowEnquiries => 'திறந்த விசாரணைகள்';

  @override
  String get homeRowLowStock => 'குறைந்த இருப்பு';

  @override
  String get homeRowPendingBills => 'முடிக்காத பில்கள்';

  @override
  String get homeRowCreditDue => 'நிலுவைத் தொகை';

  @override
  String homeSpentShort(String amount) {
    return 'செலவு $amount';
  }

  @override
  String rowTodayAt(String time) {
    return 'இன்று $time';
  }

  @override
  String get stkAcross => 'குறுக்கே';

  @override
  String get stkAdd => 'ஸ்டிக்கரில் சேர்';

  @override
  String get stkAddTitle => 'ஸ்டிக்கரில் சேர்';

  @override
  String get stkAlignLeft => 'இடது';

  @override
  String get stkAlignMiddle => 'நடுவில்';

  @override
  String get stkAlignRight => 'வலது';

  @override
  String get stkBarcode => 'பார்கோடு';

  @override
  String get stkBigger => 'பெரிய எழுத்து';

  @override
  String get stkBold => 'தடிமன்';

  @override
  String get stkBox => 'பெட்டி';

  @override
  String get stkCanvasHint =>
      'ஒரு பகுதியைத் தொட்டுத் தேர்ந்தெடுங்கள். எங்கும் இழுக்கலாம்; மூலையை இழுத்து பெரிதாக்கலாம்.';

  @override
  String get stkChangeWords => 'வார்த்தைகளை மாற்று';

  @override
  String get stkCodeType => 'கோடு வகை';

  @override
  String get stkCodesShapes => 'கோடுகளும் வடிவங்களும்';

  @override
  String get stkCopy => 'நகல்';

  @override
  String get stkDashed => 'புள்ளிக் கோடு';

  @override
  String get stkDate => 'தேதி';

  @override
  String get stkDelete => 'நீக்கு';

  @override
  String get stkDetails => 'விவரம்';

  @override
  String get stkFilledIn => 'அச்சிடும்போது நிரப்பப்படும்';

  @override
  String get stkForEveryone =>
      'கடையின் எல்லா போனும் இந்த ஸ்டிக்கரையே அச்சிடும்';

  @override
  String get stkGrade => 'கிரேடு';

  @override
  String get stkHolds => 'கோடில் என்ன இருக்கும்';

  @override
  String get stkImei => 'IMEI';

  @override
  String get stkImeiNote =>
      'ஸ்கேன் செய்தால் போன் லேபிள் எண்ணால் கிடைக்கும். IMEI கோடு வாடிக்கையாளர் படிப்பதற்கு.';

  @override
  String get stkKeepEditing => 'தொடர்ந்து மாற்று';

  @override
  String get stkLabelNumber => 'லேபிள் எண்';

  @override
  String get stkLarge => 'பெரியது';

  @override
  String get stkLeaveBody =>
      'ஸ்டிக்கர் மாற்றங்கள் சேமிக்கப்படவில்லை. மற்ற போன்கள் பழையதையே அச்சிடும்.';

  @override
  String get stkLeaveTitle => 'சேமிக்காமல் வெளியேறவா?';

  @override
  String get stkLine => 'கோடு';

  @override
  String get stkMedium => 'நடுத்தரம்';

  @override
  String get stkNotSaved => 'சேமிக்கவில்லை';

  @override
  String get stkOnSticker => 'ஸ்டிக்கரில்';

  @override
  String get stkOther => 'வேறு';

  @override
  String get stkOtherSize => 'ஸ்டிக்கர் அளவு (mm)';

  @override
  String get stkOwnWords => 'உங்கள் வார்த்தைகள்';

  @override
  String get stkOwnWordsHint => 'உதா: 7 நாளுக்குப் பின் திருப்பித் தர முடியாது';

  @override
  String get stkPhoneName => 'போன் பெயர்';

  @override
  String get stkPrice => 'விலை';

  @override
  String get stkPrintTest => 'இந்த ஸ்டிக்கரை என் பிரிண்டரில் அச்சிடு';

  @override
  String get stkQr => 'QR கோடு';

  @override
  String get stkRedo => 'மீண்டும் செய்';

  @override
  String get stkSave => 'எல்லோருக்கும் சேமி';

  @override
  String get stkSaved =>
      'சேமிக்கப்பட்டது. இனி எல்லா போனும் இந்த ஸ்டிக்கரை அச்சிடும்.';

  @override
  String get stkShopName => 'கடை பெயர்';

  @override
  String get stkShopPhone => 'கடை போன்';

  @override
  String get stkSize => 'ஸ்டிக்கர் அளவு';

  @override
  String get stkSizeRange => 'அகலம் 15 முதல் 72 mm, உயரம் 10 முதல் 150 mm.';

  @override
  String get stkSmall => 'சிறியது';

  @override
  String get stkSmaller => 'சிறிய எழுத்து';

  @override
  String get stkSolid => 'முழுக் கோடு';

  @override
  String get stkStyle => 'பாணி';

  @override
  String get stkTall => 'உயரம் (mm)';

  @override
  String get stkThick => 'தடித்த';

  @override
  String get stkThickness => 'தடிமன் அளவு';

  @override
  String get stkThin => 'மெல்லிய';

  @override
  String get stkThrowAway => 'மாற்றங்களை விடு';

  @override
  String get stkTopFirst => 'மேலே உள்ளது முதலில்';

  @override
  String get stkUndo => 'திரும்ப';

  @override
  String get stkUndoAll => 'எல்லாம் திரும்ப';

  @override
  String get stkUpDown => 'மேலும் கீழும்';

  @override
  String get stkWide => 'அகலம் (mm)';

  @override
  String stkQrSize(String mm) {
    return 'அளவு · $mm mm';
  }

  @override
  String stkShowOnSticker(String part) {
    return '$part ஸ்டிக்கரில் காட்டு';
  }

  @override
  String get lpLanguage => 'பிரிண்டர் மொழி';

  @override
  String get lpLangEscpos => 'பெரும்பாலான பிரிண்டர்கள்';

  @override
  String get lpLangTspl => 'TSPL லேபிள் பிரிண்டர்';

  @override
  String get lpLanguageHint =>
      'ஸ்டிக்கரில் எழுத்தும் எண்ணும் வரிசையாக வந்தால், மற்றதைத் தேர்ந்தெடுங்கள்.';

  @override
  String lpGap(String mm) {
    return 'ஸ்டிக்கர்களுக்கு இடையே இடைவெளி: $mm mm';
  }

  @override
  String get lpGapAuto =>
      'ஸ்டிக்கர்களுக்கு இடையிலான இடைவெளி: பிரிண்டர் தானே கண்டுபிடிக்கும்';

  @override
  String get payHoursTitle => 'சம்பளம் மற்றும் வேலை நேரம்';

  @override
  String get payHoursOptional =>
      'சம்பளத்தைக் காலியாக விட்டால், பின்னர் அவர்களின் வருகைப் பக்கத்தில் அமைக்கலாம்.';

  @override
  String get payType => 'சம்பள வகை';

  @override
  String get payAmountMonthly => 'மாதச் சம்பளம்';

  @override
  String get payAmountDaily => 'ஒரு நாள் சம்பளம்';

  @override
  String get payAmountHourly => 'ஒரு மணி நேரச் சம்பளம்';

  @override
  String get payWorkHoursTitle => 'வேலை நேரம்';

  @override
  String get payTimesHelp =>
      'உள்நுழைவு நேரத்திற்குப் பிறகு வந்தால் தாமதம். வெளியேறும் நேரத்திற்குப் பிறகான வேலை கூடுதல் நேரம்.';

  @override
  String get payPunchIn => 'உள்நுழைவு நேரம்';

  @override
  String get payPunchOut => 'வெளியேறும் நேரம்';

  @override
  String payShopTime(String time) {
    return '$time, கடையின் நேரம்';
  }

  @override
  String get payUseShopTime => 'கடையின் நேரத்தைப் பயன்படுத்து';

  @override
  String get payHalfDay => 'அரை நாள்';

  @override
  String get payHalfDayHelp =>
      'இதைவிடக் குறைவாக வேலை செய்த நாள் அரை நாளாகக் கணக்கிடப்படும்.';

  @override
  String get payHalfDayShop => 'கடையின் விதி (இல்லை)';

  @override
  String payHalfDayShopIs(String rule) {
    return 'கடையின் விதி: $rule';
  }

  @override
  String get payNeedAmount =>
      'இந்த நேரங்களைச் சேமிக்க சம்பளத்தை உள்ளிடுங்கள், அல்லது அவற்றை நீக்குங்கள்.';

  @override
  String get payEndsBeforeStart =>
      'வெளியேறும் நேரம் உள்நுழைவு நேரத்திற்குப் பிறகு இருக்க வேண்டும்.';

  @override
  String get payHalfDayTooLong =>
      'அரை நாள் முழு வேலை நாளைவிடக் குறைவாக இருக்க வேண்டும்.';

  @override
  String payHoursFromTo(String from, String to) {
    return '$from முதல் $to வரை';
  }

  @override
  String payInviteKept(String pay) {
    return 'முதல் நாளிலிருந்து சம்பளம்: $pay';
  }

  @override
  String get attHoursOrder =>
      'மூடும் நேரம் திறக்கும் நேரத்திற்குப் பிறகு இருக்க வேண்டும்.';

  @override
  String get salLineNeeded => 'இது எதற்கு என்றும் தொகையையும் எழுதுங்கள்.';

  @override
  String get paySaved => 'சம்பளமும் வேலை நேரமும் சேமிக்கப்பட்டன';

  @override
  String photoChooseMany(int count) {
    return 'கேலரியிலிருந்து படங்களைத் தேர்ந்தெடு ($count வரை)';
  }

  @override
  String photoBatch(int number, int count) {
    return '$count-இல் $number';
  }

  @override
  String photosSaved(int count) {
    return '$count படங்கள் சேமிக்கப்பட்டன';
  }

  @override
  String photosSavedSome(int saved, int count, String reason) {
    return '$count-இல் $saved படங்கள் சேமிக்கப்பட்டன. $reason';
  }

  @override
  String get compatibleModels => 'பொருந்தும் மாடல்கள்';

  @override
  String get compatibleModelsHelp =>
      'ஒவ்வொரு மாடலுக்குப் பிறகும் ஸ்பேஸ் அழுத்தவும்: T12, T67. இவற்றை வைத்தே தேடலில் பொருள் கிடைக்கும்.';

  @override
  String get rateAskHow => 'வாடிக்கையாளர் எப்படி மதிப்பிட வேண்டும்?';

  @override
  String get rateHereTitle => 'இந்த ஃபோனிலேயே வாடிக்கையாளர் மதிப்பிடட்டும்';

  @override
  String get rateHereHelp =>
      'உங்கள் ஃபோனை வாடிக்கையாளரிடம் கொடுங்கள். அமைக்க எதுவும் இல்லை.';

  @override
  String get rateLinkTitle => 'WhatsApp-இல் இணைப்பை அனுப்பு';

  @override
  String get rateLinkHelp =>
      'அவர்கள் பின்னர் தங்கள் ஃபோனிலிருந்து மதிப்பிடுவார்கள்.';

  @override
  String get ratePageNotUp =>
      'மதிப்பீட்டு இணைப்பு இன்னும் அமைக்கப்படவில்லை, அதனால் எதுவும் அனுப்பப்படவில்லை. அதற்குப் பதிலாக இந்த ஃபோனிலேயே வாடிக்கையாளர் மதிப்பிடட்டும்.';

  @override
  String get ratePageOffline =>
      'இணையம் இல்லை, அதனால் இணைப்பு அனுப்பப்படவில்லை. மீண்டும் முயலவும், அல்லது இந்த ஃபோனிலேயே மதிப்பிடச் சொல்லுங்கள்.';

  @override
  String get ratingsByTechnician => 'டெக்னீஷியன் வாரியாக';

  @override
  String get ratingsNoTechnician => 'டெக்னீஷியன் பெயர் இல்லை';

  @override
  String ratingsShowingFor(String name) {
    return '$name பெற்ற மதிப்பீடுகள்';
  }

  @override
  String get ratingsTapToFilter =>
      'ஒருவரின் மதிப்பீடுகளை மட்டும் பார்க்க அவர் பெயரைத் தட்டவும்.';

  @override
  String get importFileIsExcel =>
      'இது Excel கோப்பு. Excel அல்லது Google Sheets-இல் இதை CSV ஆகச் சேமித்து, அந்தக் கோப்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get importNoneInFile => 'அந்தக் கோப்பில் மொபைல் எண்கள் எதுவும் இல்லை.';

  @override
  String get importNoneOnPhone =>
      'இந்த போனின் தொடர்புகளில் மொபைல் எண்கள் எதுவும் இல்லை.';

  @override
  String get exportHow => 'சேமிக்கவா, அனுப்பவா?';

  @override
  String get exportSaveToPhone => 'இந்த போனில் சேமி';

  @override
  String get exportSaveToPhoneHelp =>
      'Downloads போன்ற ஒரு ஃபோல்டரைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get exportSendHelp => 'WhatsApp, Gmail, Drive மற்றும் பல.';

  @override
  String exportSaved(String name) {
    return 'சேமிக்கப்பட்டது: $name';
  }

  @override
  String get notifPushOn =>
      'குழுச் செய்திகள் (புதிய பழுதுகள், உங்களுக்குக் கொடுத்த வேலைகள்) ஆப் மூடியிருந்தாலும் வரும்.';

  @override
  String get notifPushWaiting =>
      'இந்த போன் குழுச் செய்திகளுக்குத் தயார், ஆனால் கடை சர்வரிலிருந்து இன்னும் எதுவும் அனுப்பவில்லை. அனுப்பும் வரை, ஆப் திறந்திருக்கும்போது மட்டுமே செய்திகள் தெரியும்.';

  @override
  String get notifPushOff =>
      'இந்த போன் இன்னும் குழுச் செய்திகளுக்குப் பதிவாகவில்லை, அதனால் ஆப் திறந்திருக்கும்போது மட்டுமே செய்திகள் தெரியும். அறிவிப்புகளை அனுமதித்து, ஆப்பை மூடி மீண்டும் திறக்கவும்.';

  @override
  String get forgotNeedsEmail =>
      'மேலே உங்கள் மின்னஞ்சலை டைப் செய்து, பிறகு \"கடவுச்சொல் மறந்துவிட்டதா\" என்பதைத் தட்டவும்.';

  @override
  String get cashSourcePhoneSold => 'பில் இல்லாமல் விற்ற போன்';

  @override
  String get soldHowPaid => 'எப்படிப் பணம் வந்தது?';

  @override
  String get setupTitle => 'கடையைத் தயார் செய்யுங்கள்';

  @override
  String setupProgress(int done, int total) {
    return '$total-ல் $done முடிந்தது';
  }

  @override
  String get setupHide => 'மறை';

  @override
  String setupSeeAll(int count) {
    return 'அனைத்தும் ($count) பார்க்க';
  }

  @override
  String get setupShowLess => 'குறைவாகக் காட்டு';

  @override
  String get setupHiddenNote =>
      'மறைக்கப்பட்டது. அமைப்புகளில் இருந்து மீண்டும் கொண்டு வரலாம்.';

  @override
  String get setupSettingsSub => 'அமைப்புப் பட்டியலை முகப்பில் மீண்டும் காட்டு';

  @override
  String get setupShopDetails => 'கடையின் போன் எண், முகவரி சேர்க்கவும்';

  @override
  String get setupShopDetailsWhy => 'இவை ஒவ்வொரு பில்லிலும் அச்சாகும்';

  @override
  String get setupLogo => 'கடையின் லோகோவைச் சேர்க்கவும்';

  @override
  String get setupLogoWhy => 'இது பில்லின் மேலே அச்சாகும்';

  @override
  String get setupRewards => 'வாலட் புள்ளிகளை இயக்கவும்';

  @override
  String get setupRewardsWhy =>
      'ஒவ்வொரு பில்லுக்கும் வாடிக்கையாளர் புள்ளிகள் பெற்று அடுத்த முறை பயன்படுத்தலாம்';

  @override
  String get setupDiscounts => 'தள்ளுபடிகளைச் சரிபார்க்கவும்';

  @override
  String setupDiscountsWhy(String list) {
    return 'இப்போது $list. மாற்றிக்கொள்ளலாம்.';
  }

  @override
  String get setupWarranty => 'பழுது வாரண்டி நாட்களை அமைக்கவும்';

  @override
  String get setupWarrantyWhy =>
      'முடிந்த ஒவ்வொரு பழுதுக்கும் வாரண்டி எந்த நாள் வரை என்று தெரியும்';

  @override
  String get setupStaff => 'உங்கள் ஊழியர்களை அழைக்கவும்';

  @override
  String get setupStaffWhy =>
      'ஒவ்வொருவருக்கும் தனி லாகின், வருகைப் பதிவு, சம்பளச் சீட்டு';

  @override
  String get setupCustomers => 'உங்கள் வாடிக்கையாளர்களைச் சேர்க்கவும்';

  @override
  String get setupCustomersWhy => 'போன் தொடர்புகள் அல்லது ஒரு ஃபைலில் இருந்து';

  @override
  String get setupProducts => 'உங்கள் பொருட்களைச் சேர்க்கவும்';

  @override
  String get setupProductsWhy =>
      'ஸ்டாக்கில் இருந்து விற்று, குறைவதைப் பார்க்கலாம்';

  @override
  String get deleteConfirmWithGoogle =>
      'நிரந்தரமாக நீக்கு என்பதைத் தட்டி, உறுதிசெய்ய உங்கள் Google கணக்கைத் தேர்வுசெய்யவும்.';

  @override
  String get wizIdDetails => 'விற்பவரின் அடையாள அட்டை';

  @override
  String get wizMoreMoney => 'மேலும்: பழுது செலவு, மற்ற செலவு';

  @override
  String get photoIdFront => 'அடையாளம் முன்';

  @override
  String get photoIdBack => 'அடையாளம் பின்';

  @override
  String get photoSeller => 'விற்பவர்';

  @override
  String get wizSign => 'கையொப்பம்';

  @override
  String get wizPhotosHeading => 'போனின் படங்கள்';

  @override
  String get wizHow => 'எப்படி';

  @override
  String get wizSaveBuyAnother => 'சேமி, அச்சிடு & இன்னொன்று வாங்கு';

  @override
  String get wizBuyAnother => 'இன்னொன்று வாங்கு';

  @override
  String get stkNoLogoTitle => 'கடை லோகோ இன்னும் இல்லை';

  @override
  String get stkNoLogoBody =>
      'அமைப்புகள் › பில் மற்றும் அச்சு விவரங்களில் உங்கள் லோகோவை ஒருமுறை சேர்க்கவும். அது பில்களில் அச்சாகும், ஒவ்வொரு ஸ்டிக்கரிலும் போடலாம்.';

  @override
  String get stkAddLogo => 'லோகோ சேர்';

  @override
  String get stkNotNow => 'இப்போது வேண்டாம்';

  @override
  String get stkFromShopDetails =>
      'ஸ்டிக்கர் அச்சாகும்போது கடை விவரங்களிலிருந்து நிரப்பப்படும்.';

  @override
  String get stkShowAs => 'இப்படிக் காட்டு';

  @override
  String get stkShopLogo => 'கடை லோகோ';

  @override
  String get stkLogoFrom =>
      'அமைப்புகள் › பில் மற்றும் அச்சு விவரங்களில் உள்ள லோகோ, கருப்பு வெள்ளையில் அச்சாகும்.';

  @override
  String get stkHowDark => 'எவ்வளவு கருமை';

  @override
  String get stkLighter => 'வெளிர்';

  @override
  String get stkDarker => 'கருமை';

  @override
  String get stkNormal => 'வழக்கம்';

  @override
  String get stkColours => 'நிறங்கள்';

  @override
  String get stkWhiteOnBlack => 'கருப்பில் வெள்ளை';

  @override
  String get stkBlackOnWhite => 'வெள்ளையில் கருப்பு';

  @override
  String get stkDragCorner => 'அல்லது ஸ்டிக்கரில் ஒரு மூலையை இழுக்கவும்.';

  @override
  String get stkProductName => 'பொருள் பெயர்';

  @override
  String get stkJobNumber => 'வேலை எண்';

  @override
  String get stkCustomer => 'வாடிக்கையாளர் பெயர்';

  @override
  String get stkCustomerPhone => 'வாடிக்கையாளர் தொலைபேசி';

  @override
  String get stkPhoneModel => 'போன் மாடல்';

  @override
  String get stkProblem => 'பிரச்சனை';

  @override
  String get stkDueDate => 'தர வேண்டிய தேதி';

  @override
  String get stkKindsHint =>
      'ஒவ்வொரு ஸ்டிக்கருக்கும் தனி வடிவம். மாற்ற ஒன்றைத் தட்டவும்.';

  @override
  String get stkUseProduct => 'பொருள் ஸ்டிக்கர்';

  @override
  String get stkUseProductSub => 'உபகரணங்கள் மற்றும் பொருட்கள்';

  @override
  String get stkUseSecondHand => 'பழைய போன் ஸ்டிக்கர்';

  @override
  String get stkUseSecondHandSub => 'நீங்கள் வாங்கி விற்கும் போன்கள்';

  @override
  String get stkUseRepair => 'பழுது ஸ்டிக்கர்';

  @override
  String get stkUseRepairSub => 'பழுதுக்கு விட்ட போனில் ஒட்டப்படும்';

  @override
  String stkSavedOn(String date) {
    return '$date அன்று சேமித்தது';
  }

  @override
  String get stkReadyDesign => 'தயார் வடிவம், இன்னும் மாற்றவில்லை';

  @override
  String get stkMoreDetails => 'மேலும் விவரங்கள்';

  @override
  String get stkFromRecord =>
      'ஸ்டிக்கர் அச்சிடும்போது போன் அல்லது ரிப்பேர் விவரத்திலிருந்து நிரப்பப்படும். பதிவு இல்லை என்றால் எதுவும் அச்சாகாது.';

  @override
  String get stkPrivateNote =>
      'ஸ்டிக்கரைப் பார்க்கும் யாரும் இதைப் படிக்கலாம்.';

  @override
  String get stkStorage => 'சேமிப்பகம்';

  @override
  String get stkMemory => 'RAM + சேமிப்பகம்';

  @override
  String get stkBattery => 'பேட்டரி நிலை';

  @override
  String get stkFaults => 'குறைகள்';

  @override
  String get stkRepairsDone => 'செய்த ரிப்பேர்';

  @override
  String get stkWarranty => 'வாரண்டி முடிவு';

  @override
  String get stkAccessories => 'துணைப்பொருட்கள்';

  @override
  String get stkFeatures => 'சிறப்பு அம்சங்கள்';

  @override
  String get stkSeller => 'விற்றவர் பெயர்';

  @override
  String get stkSellerPhone => 'விற்றவர் போன்';

  @override
  String get stkSellerAltPhone => 'விற்றவர் போன் 2';

  @override
  String get stkSellerAddress => 'விற்றவர் முகவரி';

  @override
  String get stkSupplier => 'சப்ளையர்';

  @override
  String get stkBoughtOn => 'வாங்கிய தேதி';

  @override
  String get stkCustomerAddress => 'வாடிக்கையாளர் முகவரி';

  @override
  String get stkLock => 'லாக் கோடு';

  @override
  String get stkProblemNotes => 'பிரச்சனை குறிப்பு';

  @override
  String get stkEstimate => 'மதிப்பீடு';

  @override
  String get stkBalance => 'மீதி பணம்';

  @override
  String get stkTurnLine => 'இந்தக் கோட்டைத் திருப்பு';

  @override
  String get stkAnotherLine => 'இன்னொரு கோடு சேர்';

  @override
  String get stkRows => 'எழுத்து வரிகள்';

  @override
  String get stkRowsNote =>
      'நீளமான எழுத்து அடுத்த வரிக்குச் செல்லும். ஒரே வரி என்றால், இடத்துக்கு ஏற்ப சிறியதாகும்.';

  @override
  String get printRepairSticker => 'ஸ்டிக்கர் அச்சிடு';

  @override
  String get tourChOwedTitle => 'விற்றவர்களுக்குத் தர வேண்டியது';

  @override
  String get tourChOwedBlurb =>
      'பகுதி பணம் கொடுத்து வாங்கிய போன்கள், மீதியைக் கொடுப்பது';

  @override
  String get tourOwed1T => 'கடை இன்னும் தர வேண்டியது';

  @override
  String get tourOwed1B =>
      'ஒரு போனை வாங்கி இப்போது ஒரு பகுதி மட்டும் கொடுத்தால், மீதி விற்றவருக்குத் தர வேண்டியது. ஒவ்வொரு விற்றவரும் அவர்களின் போன்களுடன் இங்கே இருப்பார்கள்; மொத்தம் மேலே.';

  @override
  String get tourOwed2T => 'விற்றவருக்குப் பணம் கொடுத்தல்';

  @override
  String tourOwed2B(String more, String pay) {
    return 'ஒரு போனைத் தட்டித் திறந்து, $more › $pay என்பதைத் தட்டுங்கள். ஒரு பகுதியோ முழுவதுமோ கொடுக்கலாம்; கொடுத்த நாளில் வெளியே போன பணமாகக் கணக்கிடப்படும்.';
  }

  @override
  String get tourChAttTitle => 'வருகைப் பதிவு';

  @override
  String get tourChAttBlurb =>
      'யார் வந்துள்ளனர், வருகை/வெளியேற்றப் பதிவு, கோரிக்கைகள்';

  @override
  String get tourAtt1T => 'இன்று யார் வந்துள்ளனர்';

  @override
  String get tourAtt1B =>
      'ஒவ்வொருவரும் எப்போது வந்தார்கள் அல்லது போனார்கள், தாமதமா என்று இங்கே தெரியும். ஒருவரைத் தட்டினால் அவரின் மாதமும் சம்பளமும்.';

  @override
  String get tourAtt2T => 'வருகை, வெளியேற்றப் பதிவு';

  @override
  String get tourAtt2B =>
      'பணியாளர்கள் முகப்பில் உள்ள பதிவு அட்டையில் வருகையும் வெளியேற்றமும் பதிவார்கள். அவர்கள் கடையில் இருக்கிறார்களா என்று போன் முதலில் பார்க்கும்.';

  @override
  String get tourAtt3T => 'பதிவு செய்ய மறந்தீர்களா?';

  @override
  String tourAtt3B(String waiting) {
    return 'தவறிய பதிவைப் பணியாளர்கள் கேட்கலாம். நீங்கள் ஏற்கும் வரை அல்லது மறுக்கும் வரை அது “$waiting” என்பதில் காத்திருக்கும்.';
  }

  @override
  String get tourChPrinterTitle => 'லேபிள் அச்சுப்பொறி';

  @override
  String get tourChPrinterBlurb =>
      'இந்த போனின் Bluetooth அச்சுப்பொறியைத் தேர்வுசெய்க';

  @override
  String get tourPrinter1T => 'ஒவ்வொரு போனுக்கும் அதன் அச்சுப்பொறி';

  @override
  String get tourPrinter1B =>
      'இந்த போனின் Bluetooth அச்சுப்பொறியை இங்கே தேர்வுசெய்யுங்கள். கடையின் மற்ற போன்கள் தங்களுடையதைத் தேர்வுசெய்யும்; ஸ்டிக்கர் வடிவமைப்பு எல்லோருக்கும் ஒன்றே.';

  @override
  String get settingsSearchHint => 'அமைப்புகளில் தேடு';

  @override
  String settingsSearchNone(String query) {
    return '“$query” உள்ள அமைப்பு இல்லை';
  }

  @override
  String get settingsSearchFound => 'கிடைத்தவை';

  @override
  String get supplierPurchasesTitle => 'கொள்முதல்கள்';

  @override
  String get lockBackupCode => 'மாற்று PIN அல்லது கடவுச்சொல்';

  @override
  String get fillExactAmount => 'முழுத் தொகையை நிரப்பு';

  @override
  String staysOwed(String amount) {
    return '$amount வாடிக்கையாளர் இன்னும் செலுத்த வேண்டும்';
  }

  @override
  String get nothingPaidTitle => 'இன்னும் எதுவும் செலுத்தவில்லை';

  @override
  String nothingPaidBody(String amount) {
    return '$amount வாடிக்கையாளரின் பாக்கியாகச் சேமிக்கவா?';
  }

  @override
  String get nothingPaidYes => 'ஆம், பாக்கி';

  @override
  String get nothingPaidNo => 'திரும்பிச் செல்';

  @override
  String get addACost => 'செலவைச் சேர்';

  @override
  String get costWhatFor => 'எதற்கான செலவு';

  @override
  String get costWhatExample => 'எ.கா. ஆட்டோ கட்டணம், சுத்தம்';

  @override
  String get costWhatNeeded => 'எதற்கான செலவு என்று சொல்லுங்கள்';

  @override
  String get phoneCostTitle => 'இந்த போனுக்கான செலவு';

  @override
  String repairNamed(String name) {
    return 'பழுது: $name';
  }

  @override
  String seeMoreDetails(int count) {
    return 'மேலும் பார்க்க (இன்னும் $count)';
  }

  @override
  String get showLess => 'குறைவாகக் காட்டு';

  @override
  String get repWorksQ => 'போன் வேலை செய்கிறதா?';

  @override
  String get repWorks => 'வேலை செய்கிறது';

  @override
  String get repWorksHint => 'ஆன் ஆகிறது, டிஸ்ப்ளே தெரிகிறது';

  @override
  String get repNoDisplay => 'டிஸ்ப்ளே இல்லை';

  @override
  String get repNoDisplayHint => 'ஆன் ஆகிறது, ஆனால் எதுவும் தெரியவில்லை';

  @override
  String get repDead => 'ஆன் ஆகவில்லை';

  @override
  String get repDeadHint => 'ஆன் ஆகவே இல்லை';

  @override
  String get repAfterPick =>
      'ஒன்றைத் தேர்ந்தெடுத்த பிறகு பிராண்டும் மாடலும் வரும்.';

  @override
  String get repNotSure => 'தெரியவில்லை';

  @override
  String get repModelNotSure => 'மாடல் தெரியவில்லை';

  @override
  String get repSee => 'பார்';

  @override
  String get repEarlierTitle => 'முந்தைய பழுதுபார்ப்புகள்';

  @override
  String get repDeadReceived => 'வாங்கும்போது ஆன் ஆகவில்லை';

  @override
  String get repNoDisplayReceived => 'வாங்கும்போது டிஸ்ப்ளே இல்லை';

  @override
  String get repNotTestedNote =>
      'மற்ற பாகங்கள் சோதிக்கப்படவில்லை என்று ஜாப் கார்டில் வரும்';

  @override
  String get repWhatWrong => 'என்ன பிரச்சனை?';

  @override
  String get repHowLocked => 'எப்படி லாக் செய்யப்பட்டுள்ளது?';

  @override
  String get buyLockCodeHelp =>
      'விற்பவர் தரும் PIN அல்லது பாஸ்வேர்ட். போனைத் திறந்து சோதிக்க இது தேவை.';

  @override
  String get repCodeIfTold => 'கோடு, வாடிக்கையாளர் சொன்னால்';

  @override
  String get repPhotosNeeded =>
      'போனைச் சோதிக்க முடியாததால் முன், பின் படங்கள் உதவும். ஒரு படம் கட்டாயம்.';

  @override
  String get repPhotoFront => 'முன்பக்கம்';

  @override
  String get repPhotoBack => 'பின்பக்கம்';

  @override
  String get repToldQ => 'வாடிக்கையாளரிடம் என்ன சொன்னீர்கள்?';

  @override
  String get repAdvanceHow => 'முன்பணம் எப்படிக் கொடுத்தார்';

  @override
  String get repLeftToPay => 'மீதி கொடுக்க வேண்டியது';

  @override
  String get repForShop => 'கடைக்கு';

  @override
  String get repCostsProfit => 'செலவும் லாபமும்';

  @override
  String get repCosts => 'செலவுகள்';

  @override
  String get repCameInDead => 'ஆன் ஆகாமல் வந்தது';

  @override
  String get repCameInNoDisplay => 'டிஸ்ப்ளே இல்லாமல் வந்தது';

  @override
  String get repAdd => 'சேர்';

  @override
  String get repFillTitle => 'விவரங்களை நிரப்பவும்';

  @override
  String get repBeforeReady => 'தயார் எனக் குறிக்கும் முன்';

  @override
  String get repTypeIn => 'டைப் செய்';

  @override
  String get repReadyAnyway => 'எப்படியும் தயார் எனக் குறி';

  @override
  String get repFoundAfter => 'ஆன் ஆன பிறகு தெரிந்தது';

  @override
  String get repFoundAfterNote =>
      'வேறு பிரச்சனையா? இங்கே சேர்த்து, விலை கூடும் முன் வாடிக்கையாளரிடம் கேளுங்கள்.';

  @override
  String get repAddFault => 'பிரச்சனையைச் சேர்';

  @override
  String get repNewPrice => 'புதிய விலை, மாறினால்';

  @override
  String get repPriceWaits =>
      'புதிய விலைக்கு வாடிக்கையாளர் சம்மதம் வேண்டும்: வேலை \"வாடிக்கையாளர் சம்மதத்திற்கு\" மாறும்.';

  @override
  String get repPickFault => 'வேறு என்ன பிரச்சனை என்று தேர்ந்தெடுக்கவும்';

  @override
  String get repFaultAdded => 'வேலையில் சேர்க்கப்பட்டது';

  @override
  String get repAskCustomer => 'வாடிக்கையாளரிடம் கேள்';

  @override
  String get repCameInAs => 'வந்தபோது';

  @override
  String repLastRepair(String what) {
    return 'கடைசி பழுது: $what';
  }

  @override
  String repEarlierOnName(int count) {
    return 'இந்தப் பெயரில் முந்தைய பழுதுகள்: $count';
  }

  @override
  String get repRepairAgain => 'இதே போனை மீண்டும் பழுது பார்';

  @override
  String repEarlierParts(String parts) {
    return 'பயன்படுத்திய பாகங்கள்: $parts';
  }

  @override
  String repEarlierCharged(String amount) {
    return 'வசூலித்தது ₹$amount';
  }

  @override
  String repEarlierNotes(String notes) {
    return 'குறிப்பு: $notes';
  }

  @override
  String repAgainBanner(String number) {
    return '$number இல் வந்த அதே போன். பழைய பிரச்சனைகள் தேர்வாகியுள்ளன: சரியானதை நீக்கி, புதியதைச் சேர்த்து, விலையை அமைக்கவும்.';
  }

  @override
  String repOldPhotos(String number) {
    return 'இந்தப் படங்கள் $number இலிருந்து வந்தவை. புதியவற்றை எடுக்கவும், தவிர்த்தால் இவையே இருக்கும்.';
  }

  @override
  String get repReplaceOldPhotos => 'பழைய படங்களை மாற்று';

  @override
  String get repKeepOldPhotos => 'தவிர், இவையே இருக்கட்டும்';

  @override
  String get calcTitle => 'கணிப்பான்';

  @override
  String calcAddUp(String what) {
    return 'கூட்டு: $what';
  }

  @override
  String costRemoved(String what) {
    return '$what நீக்கப்பட்டது';
  }

  @override
  String get calcOpen => 'கணிப்பானில் கூட்டு';

  @override
  String get calcBack => 'கடைசியை அழி';

  @override
  String get calcClear => 'அழி';

  @override
  String calcTotal(String amount) {
    return 'மொத்தம் ₹$amount';
  }

  @override
  String calcUse(String amount) {
    return '₹$amount பயன்படுத்து';
  }

  @override
  String get handOverDiscount => 'தள்ளுபடி கொடு';

  @override
  String get handOverDiscountTitle => 'பழுது கட்டணத்தில் தள்ளுபடி';

  @override
  String handOverDiscountLine(String amount, String reason) {
    return 'தள்ளுபடி − $amount · $reason';
  }

  @override
  String get handOverDiscountRemove => 'தள்ளுபடியை நீக்கு';

  @override
  String get handOverDiscountTooMuch =>
      'தள்ளுபடி கட்டணத்தை விட அதிகம். அதை நீக்குங்கள் அல்லது கட்டணத்தை மாற்றுங்கள்.';

  @override
  String get repairDiscount => 'தள்ளுபடி';

  @override
  String get chargeBeforeDiscount => 'தள்ளுபடிக்கு முன் கட்டணம்';

  @override
  String handOverWalletTooMuch(String amount) {
    return 'இது செலுத்த வேண்டியதை விட அதிகம் ($amount)';
  }

  @override
  String get paidFromWallet => 'வாலட்டிலிருந்து செலுத்தியது';

  @override
  String repStillMissing(String list) {
    return 'இன்னும் இல்லை: $list';
  }

  @override
  String repCostsOnly(String amount) {
    return 'செலவு $amount';
  }

  @override
  String repCostsAndProfit(String costs, String profit) {
    return 'செலவு $costs · லாபம் $profit';
  }

  @override
  String get tourRepairWorksT => 'போன் வேலை செய்கிறதா?';

  @override
  String get tourRepairWorksB =>
      'வேலை செய்கிறது, டிஸ்ப்ளே இல்லை, அல்லது ஆன் ஆகவில்லை. ஆன் ஆகாத போனுக்குக் குறைவாகவே கேட்கும்; எதைச் சோதிக்க முடியவில்லை என்று ஜாப் கார்டில் வரும். வேலை செய்கிறது என்றால் ஒரு குறியீடும் வரும்: அதை லேப்டாப்பில் தட்டச்சு செய்தால் போனின் விவரங்கள் தானாக நிரம்பும்.';

  @override
  String get repDraftsOnly => 'இந்த போனில் மட்டும்';

  @override
  String get repDraftFinish => 'முடி';

  @override
  String get repDraftNoPhone => 'போன் விவரம் இன்னும் இல்லை';

  @override
  String get repDraftReady => 'எல்லாம் நிரப்பியாச்சு. திறந்து சேமிக்கவும்.';

  @override
  String get repDraftKept =>
      'வரைவாக வைக்கப்பட்டது. ரிப்பேர்கள் பக்கத்தில் இருக்கும்.';

  @override
  String get repNoDrafts => 'வரைவுகள் இல்லை';

  @override
  String get tourRepairDraftT => 'பிறகு முடிக்க';

  @override
  String get tourRepairDraftB =>
      'வேலை இருக்கா? இங்கே மூடி, வெளியேறு என்பதைத் தட்டவும். அது வரைவாக வைக்கப்படும். எத்தனை வரைவுகளும் ரிப்பேர்கள் பக்கத்தில் ஒரே வரியில் இருக்கும்.';

  @override
  String repDraftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வரைவுகள்',
      one: '1 வரைவு',
    );
    return '$_temp0';
  }

  @override
  String get lapTitle => 'லேப்டாப்பில் சோதிக்க';

  @override
  String lapCodeEnds(String time) {
    return 'குறியீடு $time-ல் முடியும்';
  }

  @override
  String get lapStep1 => '1. இந்தக் குறியீட்டை லேப்டாப்பில் தட்டச்சு செய்யவும்';

  @override
  String get lapStep2 => '2. போனின் பூட்டைத் திறக்கவும்';

  @override
  String get lapStep3 => '3. கேபிளில் இணைக்கவும்';

  @override
  String get lapSkip => 'தவிர்';

  @override
  String get lapCarryOn => 'படிவத்தைத் தொடரவும்';

  @override
  String get lapClose => 'மூடு';

  @override
  String get lapAsking => 'குறியீடு வருகிறது…';

  @override
  String get lapChecking => 'லேப்டாப் சோதிக்கிறது…';

  @override
  String get lapCheckingNote =>
      'தொடரவும், அல்லது வரைவாக வைத்து வேறு வேலை பார்க்கவும்';

  @override
  String get lapCarryOnNote => 'படிவத்தைத் தொடர்ந்து நிரப்பவும்';

  @override
  String lapCode(String code) {
    return 'குறியீடு $code';
  }

  @override
  String lapTypeIt(String time) {
    return 'லேப்டாப்பில் தட்டச்சு செய்யவும் · $time';
  }

  @override
  String get lapOpen => 'திற';

  @override
  String get lapRead => 'போன் படிக்கப்பட்டது';

  @override
  String lapFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பெட்டிகள் நிரம்பின',
      one: '1 பெட்டி நிரம்பியது',
    );
    return '$_temp0';
  }

  @override
  String get lapNotRead => 'போன் படிக்கப்படவில்லை';

  @override
  String get lapFillBelow => 'கீழே உள்ள பெட்டிகளை நிரப்பவும்';

  @override
  String get lapFillFirst => 'முதல் படியில் பிராண்டையும் மாடலையும் எழுதவும்';

  @override
  String get lapExpired => 'குறியீட்டின் நேரம் முடிந்தது';

  @override
  String get lapExpiredNote => 'உங்கள் படிவம் அப்படியே உள்ளது';

  @override
  String get lapNewCode => 'புதிய குறியீடு';

  @override
  String get lapNoInternet =>
      'பதில் இல்லை. இணையத்தைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get lapNoCode =>
      'லேப்டாப் சோதனை நடக்கவில்லை. மீண்டும் முயலவும் அல்லது தவிர்க்கவும்.';

  @override
  String get lapMeasured => 'அளந்தது';

  @override
  String lapSays(String value) {
    return 'லேப்டாப் படித்தது: $value';
  }

  @override
  String get lapUse => 'இதை வை';

  @override
  String get lapStillT => 'லேப்டாப் இன்னும் சோதிக்கிறது';

  @override
  String get lapStillB =>
      'பிராண்டும் மாடலும் இன்னும் வரவில்லை, எனவே வேலையைச் சேமிக்க முடியாது. நீங்கள் எழுதியவை அனைத்தும் அப்படியே உள்ளன.';

  @override
  String get lapTypeMyself => 'பிராண்டையும் மாடலையும் நானே எழுதுகிறேன்';

  @override
  String get lapWait => 'இங்கே காத்திரு';

  @override
  String get lapPhoneWorks => 'போன் வேலை செய்கிறது';

  @override
  String get lapDraftChecking => 'லேப்டாப் சோதிக்கிறது';

  @override
  String get lapNotYet => 'போன் இன்னும் படிக்கப்படவில்லை';

  @override
  String lapIsRead(String name) {
    return '$name போன் படிக்கப்பட்டது';
  }

  @override
  String get lapIsReadNoName => 'போன் படிக்கப்பட்டது';

  @override
  String get buyCameIn => 'வாங்கும்போது';

  @override
  String get buyWorksNote =>
      'வேலை செய்கிறது: நீங்கள் மற்றதை நிரப்பும்போது லேப்டாப் போனையும் அதன் பூட்டுகளையும் படிக்கும்.';

  @override
  String get buyReadsNote =>
      'பிராண்ட், மாடல், RAM, ஸ்டோரேஜ், IMEI, சீரியல் தானாகவே நிரம்பும்.';

  @override
  String get buyFillPhone => 'போன் படியில் நிரப்பவும்';

  @override
  String get buyStillB =>
      'போனின் விவரங்கள் இன்னும் வரவில்லை, எனவே வாங்கியதைச் சேமிக்க முடியாது. நீங்கள் எழுதியவை அனைத்தும் அப்படியே உள்ளன.';

  @override
  String get buyNoLocks => 'பூட்டுகள் இல்லை';

  @override
  String get buyLocksUnread => 'பூட்டுகள் படிக்கப்படவில்லை';

  @override
  String get buyLocksUnreadB =>
      'பணம் கொடுக்கும் முன் போனின் Settings-இல் பாருங்கள்';

  @override
  String get buyLockedT => 'பூட்டப்பட்டுள்ளது. இப்போது பணம் கொடுக்க வேண்டாம்';

  @override
  String get buyLockedWord => 'பூட்டு உள்ளது';

  @override
  String get lockGoogle => 'Google கணக்கு';

  @override
  String get lockFindMy => 'Find My iPhone';

  @override
  String get lockCompany => 'நிறுவன அல்லது EMI ஆப்';

  @override
  String get lockOther => 'வேறு பூட்டு';

  @override
  String get lockSignedIn => 'உள்நுழைந்துள்ளது';

  @override
  String get lockOn => 'இயங்குகிறது';

  @override
  String get lockAfterReset => 'ரீசெட் செய்த பின் போன் இதைக் கேட்கும்';

  @override
  String get lockFromFar => 'தொலைவிலிருந்தே போனைப் பூட்ட முடியும்';

  @override
  String get lockTipAccounts =>
      'விற்பவரை Settings, Accounts திறந்து அவற்றை நீக்கச் சொல்லுங்கள். பிறகு மீண்டும் சோதிக்கவும்.';

  @override
  String get lockTipFindMy =>
      'விற்பவரை Settings திறந்து, தங்கள் பெயரைத் தட்டி, Find My-ஐ அணைக்கச் சொல்லுங்கள். பிறகு மீண்டும் சோதிக்கவும்.';

  @override
  String get lockTipCompany =>
      'நிறுவனமோ கடன் கொடுத்த கடையோ முதலில் இந்தப் போனை விடுவிக்க வேண்டும். விற்பவரிடம் அதைக் கேளுங்கள், பிறகு மீண்டும் சோதிக்கவும்.';

  @override
  String get lockTipOther =>
      'விற்பவரை அதை நீக்கச் சொல்லுங்கள். பிறகு மீண்டும் சோதிக்கவும்.';

  @override
  String get buySeeHow => 'எப்படி என்று பார்';

  @override
  String get buyCheckAgain => 'மீண்டும் சோதி';

  @override
  String get buyDontBuy => 'இந்தப் போனை வாங்க வேண்டாம்';

  @override
  String get buyCarryOnAnyway => 'இருந்தாலும் தொடர்';

  @override
  String get buyDraftKept =>
      'வரைவாக வைக்கப்பட்டது. மொபைல்கள் பக்கத்தில் உள்ளது.';

  @override
  String get tourBuyWorksT => 'போன் வேலை செய்கிறதா?';

  @override
  String get tourBuyWorksB =>
      'வேலை செய்கிறது என்றால் ஒரு குறியீடு வரும்: அதை லேப்டாப்பில் எழுதுங்கள், நீங்கள் தொடரும்போது போனின் விவரங்களும் பூட்டுகளும் படிக்கப்படும். போன் பூட்டப்பட்டிருந்தால் பணம் கொடுக்கும் முன் சிவப்பு எச்சரிக்கை வரும். டிஸ்ப்ளே இல்லை அல்லது டெட் என்றால் குறைவாகவே கேட்கும்: IMEI வேண்டாம், மாடல் தெரியவில்லை என்று சொல்லலாம்.';

  @override
  String get draftThrowTitle => 'இந்த வரைவைக் கைவிடவா?';

  @override
  String get draftThrowBody =>
      'இது இந்தப் போனிலிருந்து நீக்கப்படும். திரும்பப் பெற முடியாது.';

  @override
  String get draftThrowNo => 'வைத்திரு';

  @override
  String get tourBuyDraftT => 'பிறகு முடிக்க';

  @override
  String get tourBuyDraftB =>
      'வேலையாக உள்ளதா? இங்கே மூடி, வெளியேறு என்பதைத் தட்டுங்கள். அது வரைவாக வைக்கப்படும். வரைவுகள் மொபைல்கள் பக்கத்தில் ஒரே வரியில் காத்திருக்கும், எத்தனை வேண்டுமானாலும்.';

  @override
  String lockTwo(String first, String second) {
    return '$first, $second';
  }

  @override
  String buyLockedAccounts(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names உள்நுழைந்துள்ளன. விற்பவரை அவற்றை நீக்கச் சொல்லுங்கள்.',
      one: '$names உள்நுழைந்துள்ளது. விற்பவரை அதை நீக்கச் சொல்லுங்கள்.',
    );
    return '$_temp0';
  }

  @override
  String buyLockedFound(String names) {
    return 'கண்டது: $names. பணம் கொடுக்கும் முன் எப்படி என்று பாருங்கள்.';
  }

  @override
  String get shdOpenBill => 'பில்லைத் திற';

  @override
  String get shdOpenSupplier => 'சப்ளையரைத் திற';

  @override
  String get shdBoughtInBy => 'வாங்கியவர் (கடை)';

  @override
  String shdLockedWhenBought(String names) {
    return 'வாங்கும்போது பூட்டு இருந்தது: $names';
  }

  @override
  String get customerIdPhotosTitle => 'அடையாள அட்டை படங்கள்';

  @override
  String get customerIdPhotosNote =>
      'அவர்களின் ஆதார் அல்லது பிற அடையாள அட்டைகளின் படங்கள். கேலரியிலிருந்து பலவற்றை ஒரே நேரத்தில் தேர்வு செய்யலாம், அல்லது கேமராவைப் பயன்படுத்தலாம்.';

  @override
  String customerOwesTotal(String amount) {
    return 'கடைக்கு $amount பாக்கி';
  }

  @override
  String customerRowDue(String amount) {
    return '$amount பாக்கி';
  }

  @override
  String get supplierAddPhone => 'அவர்களின் எண்ணைச் சேர்க்கவும்';

  @override
  String get supplierChangePhone => 'அவர்களின் எண்ணை மாற்றவும்';

  @override
  String get supplierProductsTitle => 'இந்த சப்ளையரிடமிருந்து வரும் பொருட்கள்';

  @override
  String taskDoneBy(String name) {
    return '$name செய்தார்';
  }

  @override
  String get areaExpenses => 'செலவுகள்';

  @override
  String get areaSupplierPurchases => 'சப்ளையர் கொள்முதல்கள்';

  @override
  String get idDetailsAddLine =>
      'அட்டையில் உள்ள விவரத்தை தட்டச்சு செய்யவும் (ஒரு வரிக்கு ஒன்று)';

  @override
  String technicianOutside(String name) {
    return 'வெளியாள்: $name';
  }

  @override
  String get outsideLabourAddPerson => 'வெளியாளைச் சேர்க்கவும்';

  @override
  String outsideLabourPhoneOf(String name) {
    return '$name எண்';
  }

  @override
  String outsideLabourNotCosted(String count) {
    return 'தொகை இன்னும் எழுதாத வேலைகள்: $count';
  }

  @override
  String get outsideLabourNoAmount => 'தொகை இன்னும் இல்லை';

  @override
  String get reportProfitToday => 'இன்றைய லாபம்';

  @override
  String get reportProfitTitle => 'இந்தக் காலத்தின் லாபம்';

  @override
  String reportProfitRepairs(String count) {
    return 'திருப்பிக் கொடுத்த பழுதுகள் ($count)';
  }

  @override
  String reportProfitPhones(String count) {
    return 'விற்ற பழைய போன்கள் ($count)';
  }

  @override
  String get reportProfitProducts => 'விற்ற பொருட்கள்';

  @override
  String get reportProfitExpenses => 'கழித்த செலவுகள்';

  @override
  String get reportProfitNote =>
      'வசூலித்ததிலிருந்து அதன் செலவைக் கழித்து, பிறகு செலவுகளைக் கழித்தது. வாங்கிய போன்களும் சப்ளையர் பில்களும் அந்த போன் அல்லது பொருள் விற்கும்போது கணக்கில் வரும்.';

  @override
  String get reportProfitEstimate =>
      'சில பழைய பில்களில் அடக்க விலை சேமிக்கப்படவில்லை, அதனால் இன்றைய அடக்க விலை பயன்படுத்தப்பட்டது.';

  @override
  String get billsWalkIn => 'பெயரில்லா வாடிக்கையாளர்';

  @override
  String get billsWalkInLeaveEmpty => 'வாக்-இன்: காலியாக விடவும்';

  @override
  String get billsWalkInOwed =>
      'இன்னும் பாக்கி உள்ளது. முழுத் தொகையையும் வாங்குங்கள், அல்லது ஒரு வாடிக்கையாளரைத் தேர்வுசெய்யுங்கள்.';

  @override
  String get billsWalkInPhone =>
      'போன் அல்லது IMEI உள்ள பில்லுக்கு வாடிக்கையாளர் தேவை.';

  @override
  String get billsWalkInWallet =>
      'வாலட்டிலிருந்து பணம் எடுக்க வாடிக்கையாளர் தேவை.';

  @override
  String get billsWalkInFinanced => 'ஃபைனான்ஸ் பில்லுக்கு வாடிக்கையாளர் தேவை.';

  @override
  String get billsDoneTitle => 'பில் முடிந்தது';

  @override
  String get billsDoneShare => 'பில்லை அனுப்பு';

  @override
  String get billsDoneThanks => 'வாட்ஸ்அப்பில் நன்றி சொல்';

  @override
  String get billsCollectOldestFirst =>
      'பழைய பில்களும் பழுதுபார்ப்புகளும் முதலில் கட்டப்படும்';

  @override
  String get billsCollectTooMuch =>
      'இது அவர்கள் கொடுக்க வேண்டியதை விட அதிகம். கூடுதல் தொகையை அவர்களின் வாலட்டில் சேருங்கள்.';

  @override
  String get billsDueBills => 'பில்கள்';

  @override
  String get billsNewEnquiry => 'புதிய விசாரணை';

  @override
  String get billsKeysLetters => 'எழுத்து';

  @override
  String get billsKeysNumbers => 'எண்';

  @override
  String get navDialExpense => 'செலவு';

  @override
  String get navStartNew =>
      'புதிய விற்பனை, பழுது, போன் வாங்குதல், விசாரணை அல்லது செலவு';

  @override
  String get navTourActionsBody =>
      'கவுண்டரின் வேலைகள்: புதிய விற்பனை, புதிய பழுதுபார்ப்பு, போன் வாங்குதல், விசாரணையைக் குறித்தல், செலவைக் குறித்தல். ஒவ்வொன்றின் பெயரும் அதன் அருகில் தெரியும்.';

  @override
  String get navNewEnquiry => 'புதிய விசாரணை';

  @override
  String get navNewProduct => 'புதிய பொருள்';

  @override
  String get navNewCustomer => 'புதிய வாடிக்கையாளர்';

  @override
  String get phonesIdFromCustomer =>
      'அடையாள அட்டை படங்கள் அவர்களின் வாடிக்கையாளர் பதிவிலிருந்து';

  @override
  String get repairsAfterSaveWhatsApp => 'வாடிக்கையாளருக்கு WhatsApp அனுப்பு';

  @override
  String get repairsAfterSaveOpen => 'வேலையைத் திற';

  @override
  String get repairsTakeAdvance => 'முன்பணம் வாங்கு';

  @override
  String get repairsAdvanceAmount => 'இப்போது வாங்கிய தொகை';

  @override
  String repairsAdvanceTaken(String amount) {
    return '$amount முன்பணம் வாங்கப்பட்டது';
  }

  @override
  String get repairsHandOverOffline =>
      'இணையம் இல்லை. முழுத் தொகையையும் பெற இணையம் தேவை. இப்போது ஒரு பகுதியைப் பெற்று மீதியை நிலுவையாக விடலாம்; போன் மீண்டும் இணையத்தில் வந்ததும் அது அனுப்பப்படும்.';

  @override
  String get repairsSearchOlder => 'பழைய வேலைகளில் தேடு';

  @override
  String get repairsOlderJobs => 'பழைய வேலைகள்';

  @override
  String get repairsNoOlderJobs => 'இதற்குப் பழைய வேலைகள் எதுவும் இல்லை.';

  @override
  String get phonesCostCheckTitle => 'இது சரியா?';

  @override
  String phonesCostCheckBody(String cost, String price) {
    return '$cost என்பது இந்த போனுக்குக் கொடுத்த $price-க்குச் சமம் அல்லது அதைவிட அதிகம். செலவு சரியாக டைப் செய்யப்பட்டதா?';
  }

  @override
  String get phonesCostCheckYes => 'ஆம், சரிதான்';

  @override
  String get phonesCostCheckNo => 'மாற்று';

  @override
  String phonesAddToPrice(String amount) {
    return 'விற்பனை விலையுடன் $amount சேர்';
  }

  @override
  String get faultsFindInList => 'தேட தட்டச்சு செய்யவும்';

  @override
  String get checkThePhone => 'போனைச் சோதிக்கவும்';

  @override
  String get allFine => 'எல்லாம் சரி';

  @override
  String toCheckCount(int n) {
    return '$n சோதிக்க வேண்டும்';
  }

  @override
  String notWorkingCount(int n) {
    return '$n வேலை செய்யவில்லை';
  }

  @override
  String get buyWhatPaid => 'எவ்வளவு கொடுத்தீர்கள்?';

  @override
  String get buyWhatSell => 'எவ்வளவுக்கு விற்பீர்கள்?';

  @override
  String get walkInSeller => 'இல்லை, நேரில் வந்த விற்பனையாளர்';

  @override
  String photoNOfM(int n, int total) {
    return 'புகைப்படம் $n / $total';
  }

  @override
  String get askingPriceLater => 'காலியாக விட்டால்: விலைக்காகக் காத்திருக்கும்';

  @override
  String get noPriceYet => 'இன்னும் விலை இல்லை';

  @override
  String get needsPrice => 'விலை தேவை';

  @override
  String get showWord => 'காட்டு';

  @override
  String get showAllPhones => 'அனைத்தும் காட்டு';

  @override
  String get waitsForPrice => 'விற்பனை விலைக்காகக் காத்திருக்கிறது';

  @override
  String phonesWaitForPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count போன்கள் விலைக்காகக் காத்திருக்கின்றன',
      one: '1 போன் விலைக்காகக் காத்திருக்கிறது',
    );
    return '$_temp0';
  }

  @override
  String get setThePrice => 'விலையை அமைக்கவும்';

  @override
  String get waitsForOwnersPrice => 'உரிமையாளரின் விலைக்காக காத்திருக்கிறது';

  @override
  String get waitsForOwnersPriceHelp =>
      'இந்த போனுக்கு இன்னும் விற்பனை விலை இல்லை. உரிமையாளர் அல்லது நிர்வாகி அதை அமைத்த பிறகு விற்கலாம்.';

  @override
  String get stockRepairCheckedStaff =>
      'சோதனைகள் முடிந்தன. செலவைச் சேர்க்க \"பழுது முடிந்தது\" என்பதைத் தட்டவும்.';

  @override
  String get repHelpEstimate =>
      'இந்தப் பழுதுக்கு வாடிக்கையாளரிடம் சொன்ன விலை. பில்லும் லாபமும் இதைப் பயன்படுத்துகின்றன.';

  @override
  String get repHelpAdvance =>
      'வாடிக்கையாளர் இன்று கொடுத்த பணம். போனைத் திருப்பிக் கொடுக்கும்போது இது பில்லில் கழிக்கப்படும்.';

  @override
  String get repHelpRawMaterial =>
      'இந்தப் பழுதுக்கான பாகங்களுக்குக் கடை செலவழித்தது. உதாரணம்: புதிய திரை ₹800.';

  @override
  String get repHelpOutsideLabour =>
      'இந்த வேலைக்குக் கடைக்கு வெளியே உள்ளவருக்குக் கொடுக்கும் பணம். யார் செய்தார் என்பதைக் கீழே தேர்வு செய்யுங்கள்.';

  @override
  String get repHelpProfit =>
      'மதிப்பீட்டிலிருந்து பாகச் செலவும் வெளி வேலைச் செலவும் கழித்தது. பச்சை லாபம், சிவப்பு நஷ்டம். லாபம் பார்க்க அனுமதி உள்ளவர்கள் மட்டும் இதைப் பார்ப்பார்கள்.';

  @override
  String get setCardCharge => 'கார்டு கட்டணம்';

  @override
  String setCardChargeRule(String debit, String credit) {
    return 'டெபிட் $debit%, கிரெடிட் $credit%';
  }

  @override
  String get setCardChargeOff => 'கார்டு கட்டணம் இல்லை';

  @override
  String get setCardChargeHint =>
      'வாடிக்கையாளர் கார்டில் செலுத்தும்போது சேர்க்கப்படும். கார்டில் செலுத்திய பகுதிக்கு மட்டுமே கட்டணம்: பில், பழுது, முன்பணம், டவுன் பேமெண்ட், பின்னர் செலுத்தும் பாக்கி.';

  @override
  String get setCardChargeExample =>
      '2.5% டெபிட் கார்டில் ₹10,000 பில் ₹10,250 ஆகும். ₹250 பில்லில் தனி வரியில் காட்டப்படும்.';

  @override
  String get cardDebit => 'டெபிட் கார்டு';

  @override
  String get cardCredit => 'கிரெடிட் கார்டு';

  @override
  String setCardChargeSample(String debit, String credit) {
    return 'கார்டில் ₹10,000: டெபிட் $debit, கிரெடிட் $credit';
  }

  @override
  String get setCardChargeRefund =>
      'ரத்து அல்லது திருப்பும்போது கார்டு கட்டணத்தை திருப்பி கொடு';

  @override
  String get setCardChargeRefundOn =>
      'வாடிக்கையாளர் செலுத்திய முழுவதும் திருப்பி தரப்படும்.';

  @override
  String get setCardChargeRefundOff =>
      'திருப்பி தருவதில் கார்டு கட்டணம் சேராது.';

  @override
  String get setCardChargeTooHigh => 'அதிகபட்சம் 20%.';

  @override
  String get whichCard => 'எந்த கார்டு?';

  @override
  String cardChip(String card, String pct) {
    return '$card · $pct%';
  }

  @override
  String cardChargeLine(String card, String pct) {
    return 'கார்டு கட்டணம் ($card $pct%)';
  }

  @override
  String get onCardMachine => 'கார்டு மெஷினில்';

  @override
  String advanceBackWithCharge(String amount) {
    return '$amount திரும்பக் கொடுக்கப்படும், கார்டு கட்டணம் உட்பட';
  }

  @override
  String get attLatePerMinute => 'நிமிடக் கணக்கில் பிடித்தம்';

  @override
  String get attLateMinuteHelp =>
      'தாமதமான ஒவ்வொரு நிமிடமும், சீக்கிரம் கிளம்பிய ஒவ்வொரு நிமிடமும் அன்றைய சம்பளத்தில் பிடிக்கப்படும். 10 முதல் 6 வரை நாளுக்கு ₹200 என்றால், 10 நிமிடம் தாமதத்திற்கு சுமார் ₹4. சலுகை நேரத்திற்குள் எதுவும் பிடிக்கப்படாது. மணிநேர சம்பளத்தில் பிடித்தம் இல்லை: வேலை செய்த மணிநேரத்திற்கு மட்டுமே சம்பளம்.';

  @override
  String get attMinuteAmountBox =>
      'நிமிடத்திற்கு சொந்தத் தொகை (காலியாக: சம்பளத்திலிருந்து)';

  @override
  String attLeftEarlyBy(int min) {
    return '$min நிமி முன்பே கிளம்பினார்';
  }

  @override
  String get attEarlyMarks => 'முன்பே கிளம்பியது';

  @override
  String salMinuteCutLine(int min) {
    return 'தாமதம், முன்பே கிளம்பியது ($min நிமி)';
  }

  @override
  String salMinuteRate(String amount) {
    return 'நிமிடத்திற்கு $amount';
  }

  @override
  String salCutLate(int min) {
    return '$min நிமி தாமதம்';
  }

  @override
  String salCutEarly(int min) {
    return '$min நிமி முன்பே';
  }

  @override
  String get summaryTitle => 'உங்கள் கடை ஒரே பார்வையில்';

  @override
  String get summaryTapHint =>
      'ஒரு எண்ணைத் தட்டினால் அது எப்படி வந்தது என்று பார்க்கலாம்.';

  @override
  String get summaryHelp =>
      'மேலே தேர்ந்தெடுத்த தேதிகளுக்கான முக்கிய எண்கள் இவை. வந்த பணமும் போன பணமும் பணம் கொடுத்த நாளில் கணக்கிடப்படும். லாபம் என்பது நீங்கள் விற்றதிலும் சரிசெய்ததிலும் அதன் செலவையும் உங்கள் செலவுகளையும் கழித்து கிடைத்தது. எனவே லாபம் = வந்த பணம் − போன பணம் அல்ல. உதாரணம்: இன்று ₹15,000-க்கு வாங்கி அடுத்த வாரம் ₹18,000-க்கு விற்கும் போன், இன்று ₹15,000 போன பணம், அடுத்த வாரம் ₹3,000 லாபம்.';

  @override
  String get helpTooltip => 'இதன் பொருள் என்ன?';

  @override
  String get summaryHowWorked => 'இது எப்படிக் கணக்கிடப்படுகிறது';

  @override
  String get summaryMoneyIn => 'வாடிக்கையாளர்கள் கொடுத்த பணம்';

  @override
  String get summaryMoneyInNote =>
      'பில்கள், ரிப்பேர், விற்ற போன்கள், பணம் கொடுத்த நாளில்';

  @override
  String get summaryMoneyOut => 'நீங்கள் கொடுத்த பணம்';

  @override
  String get summaryMoneyOutNote =>
      'வாங்கிய போன்கள், சப்ளையர்கள், செலவுகள், திருப்பிக் கொடுத்தவை';

  @override
  String get summaryProfit => 'நீங்கள் பெற்ற லாபம்';

  @override
  String get summaryProfitNote =>
      'விற்பனையும் ரிப்பேரும், அவற்றின் செலவும் செலவுகளும் கழித்து';

  @override
  String get summaryLeft => 'மீதமுள்ள பணம்';

  @override
  String get summaryLeftNote => 'வந்த பணம் − போன பணம்';

  @override
  String get summaryCustomersOweNote =>
      'இன்னும் செலுத்தாத பில்களும் ரிப்பேரும், எந்தத் தேதியானாலும்';

  @override
  String get summarySellersNote =>
      'வாங்கி இன்னும் முழுப் பணம் கொடுக்காத போன்கள்';

  @override
  String get summarySuppliersNote =>
      'வாங்கி இன்னும் முழுப் பணம் கொடுக்காத சரக்கு';

  @override
  String get summaryByHowPaid => 'எப்படிச் செலுத்தப்பட்டது';

  @override
  String get summaryByWhat => 'எதற்காக';

  @override
  String get summaryInMinusOut => 'வந்த பணம் − போன பணம்';

  @override
  String get summaryMoneyInHow =>
      'இந்தத் தேதிகளில் வாடிக்கையாளர்கள் செலுத்திய ஒவ்வொரு பணமும், செலுத்திய நாளில் கணக்கிடப்படும்: கவுண்டரில், பிறகு கொடுத்த பாக்கி, ரிப்பேர் அட்வான்ஸ் அல்லது எடுக்கும்போது, பில் இல்லாமல் விற்ற போன், ஃபைனான்ஸ் நிறுவனத்தின் பங்கு. உதாரணம்: ₹10,000 பில்லுக்கு இன்று ₹6,000, அடுத்த வாரம் ₹4,000 கொடுத்தால், இன்று ₹6,000, அடுத்த வாரம் ₹4,000 கணக்கில் வரும்.';

  @override
  String get summaryMoneyOutHow =>
      'இந்தத் தேதிகளில் கடை கொடுத்த ஒவ்வொரு பணமும்: நீங்கள் வாங்கிய போன்களின் விற்பனையாளர்களுக்கு, சப்ளையர்களுக்கு, வெளி வேலையாட்களுக்கு, வாடகை, சம்பளம், டீ போன்ற செலவுகள், திருப்பிக் கொடுத்தவை, மீதச் சில்லறை. உதாரணம்: வாடகை ₹8,000, டீ ₹200 என்றால் ₹8,200 போன பணம்.';

  @override
  String get summaryProfitHow =>
      'திருப்பிக் கொடுத்த ஒவ்வொரு ரிப்பேருக்கும்: வசூலித்த விலை − பாகங்கள், மூலப்பொருள், வெளி வேலை. விற்ற ஒவ்வொரு போனுக்கும்: விற்ற விலை − அதன் மொத்தச் செலவு (வாங்கிய விலை, ரிப்பேர், மற்ற செலவுகள்). விற்ற ஒவ்வொரு பொருளுக்கும்: விலை − அடக்க விலை. பிறகு செலவுகள் கழிக்கப்படும். உதாரணம்: ₹15,000-க்கு வாங்கி ₹500 ரிப்பேர் செய்து ₹18,000-க்கு விற்ற போன் ₹2,500 லாபம்.';

  @override
  String get summaryProfitWhy =>
      'இந்த மாதம் வாங்கி அடுத்த மாதம் விற்கும் போன் இந்த மாதம் போன பணம்; அதன் லாபம் விற்ற மாதத்தில் மட்டும் வரும்.';

  @override
  String get summaryEachPhone => 'விற்ற ஒவ்வொரு போனும்';

  @override
  String summaryPhoneLine(String sold, String cost) {
    return 'விற்றது $sold, செலவு $cost';
  }

  @override
  String get summaryNoPhones =>
      'இந்தத் தேதிகளில் பழைய போன் எதுவும் விற்கவில்லை.';

  @override
  String get summaryCustomersOweHow =>
      'வாடிக்கையாளர் இன்னும் முழுப் பணம் கொடுக்காத பில்களும் ரிப்பேரும். தேர்ந்தெடுத்த தேதிகள் மட்டுமல்ல, எந்தத் தேதியானாலும் இன்று வர வேண்டிய மொத்தம். உதாரணம்: ₹5,000 ரிப்பேருக்கு ₹3,000 கொடுத்திருந்தால், ₹2,000 இங்கே வரும்.';

  @override
  String get summarySellersHow =>
      'விற்பவருக்கு இன்னும் முழுப் பணம் கொடுக்காமல் நீங்கள் வாங்கிய போன்கள். எந்தத் தேதியானாலும் இன்று நீங்கள் தர வேண்டிய மொத்தம். உதாரணம்: ₹25,000-க்கு போன் வாங்கி ₹15,000 கொடுத்தால், ₹10,000 இங்கே வரும்.';

  @override
  String get summarySuppliersHow =>
      'சப்ளையர்களிடம் வாங்கி இன்னும் முழுப் பணம் கொடுக்காத சரக்கு. எந்தத் தேதியானாலும் இன்று தர வேண்டிய மொத்தம்.';

  @override
  String get summaryOpenList => 'பட்டியலைத் திற';

  @override
  String get helpProfitCard =>
      'இந்தத் தேதிகளின் லாபம், பகுதி பகுதியாக. ஒவ்வொரு பகுதியும் வசூலித்தது − அதன் செலவு. கடைசியில் செலவுகள் கழிக்கப்படும். உதாரணம்: ரிப்பேர் ₹4,000 + போன்கள் ₹2,500 + பொருட்கள் ₹1,000 − செலவுகள் ₹1,500 = ₹6,000.';

  @override
  String get helpDayByDay =>
      'ஒவ்வொரு நாளும் (நீண்ட தேதிகளுக்கு ஒவ்வொரு வாரமும்) பில்களில் வந்தது. ஒரு கம்பத்தைத் தட்டினால் அந்த நாள் தெரியும். உயரமான கம்பம் உங்கள் சிறந்த நாள்.';

  @override
  String get helpCashBook =>
      'வந்த, போன ஒவ்வொரு பணமும், எப்படிச் செலுத்தப்பட்டது, எந்த நாள் என்று. மீதம் = வந்த பணம் − போன பணம். Cash வரிசை உங்கள் டிராயர். உதாரணம்: ₹20,000 வந்து ₹8,200 போனால் ₹11,800 மீதம்.';

  @override
  String get helpHowPaid =>
      'வாடிக்கையாளர்கள் பில்களுக்கும் ரிப்பேருக்கும் எப்படிச் செலுத்தினார்கள்: பணம், UPI, கார்டு அல்லது ஃபைனான்ஸ். பயன்படுத்திய வாலட்டும் இன்னும் வர வேண்டியதும் கீழே.';

  @override
  String get helpActivity =>
      'இந்தத் தேதிகளில் எத்தனை பில்கள், ரிப்பேர், போன்கள், புதிய வாடிக்கையாளர்கள். இவை எண்ணிக்கை, பணம் அல்ல.';

  @override
  String get helpWhatSold =>
      'இந்தத் தேதிகளில் பில்களில் அதிகப் பணம் கொண்டு வந்த பொருட்கள், ஒவ்வொன்றும் எத்தனை விற்றது.';

  @override
  String get helpMoneyOut =>
      'பணம் எதற்குப் போனது: வாங்கிய போன்கள், சப்ளையர்கள், வெளி வேலை, ஒவ்வொரு வகைச் செலவும், திருப்பிக் கொடுத்தவையும். டிராயரில் மீதமுள்ள பணம் = வந்த ரொக்கம் − போன ரொக்கம்; கடை மூடும்போது சரிபார்க்க வேண்டியது.';

  @override
  String get helpNotSettled =>
      'எந்தத் தேதியானாலும் இன்னும் செலுத்தப்படாத பணம்: வாடிக்கையாளர்கள் தர வேண்டியது, நீங்கள் விற்றவர்களுக்கும் சப்ளையர்களுக்கும் தர வேண்டியது, நீங்கள் வைத்திருக்கும் அட்வான்ஸ், வாலட் கிரெடிட். பணம் கொடுத்த பதிவு இல்லாத செலவுகள் சரிபார்க்கப் பட்டியலிடப்பட்டுள்ளன.';

  @override
  String get rateWhatYouLiked => 'எது பிடித்தது? பொருந்துவதைத் தட்டவும்.';

  @override
  String get rateWhatWentWrong => 'எது சரியில்லை? பொருந்துவதைத் தட்டவும்.';

  @override
  String get rateReasonLate => 'நேரத்தில் தயாராகவில்லை';

  @override
  String get rateReasonNotFixed => 'பிரச்சனை சரியாகவில்லை';

  @override
  String get rateReasonRude => 'ஊழியர்கள் மரியாதையாக இல்லை';

  @override
  String get rateReasonTooCostly => 'விலை அதிகம்';

  @override
  String get rateReasonFast => 'விரைவான சேவை';

  @override
  String get rateReasonFriendly => 'அன்பான ஊழியர்கள்';

  @override
  String get rateReasonGoodWork => 'நல்ல பழுதுபார்ப்பு';

  @override
  String get rateReasonFairPrice => 'நியாயமான விலை';

  @override
  String rewardPayTitle(String name) {
    return '$name பெற்ற மதிப்பீட்டு வெகுமதி';
  }

  @override
  String rewardSums(String earned, String paid, String due) {
    return 'மதிப்பீடுகளால் $earned ஈட்டினார். $paid கொடுக்கப்பட்டது, இன்னும் $due கொடுக்க வேண்டும்.';
  }

  @override
  String rewardSumsAllPaid(String earned) {
    return 'மதிப்பீடுகளால் $earned ஈட்டினார். முழுவதும் கொடுக்கப்பட்டது.';
  }

  @override
  String get rewardNothingDue => 'இப்போது நிலுவை எதுவும் இல்லை.';

  @override
  String get rewardPaidBefore => 'முன்பு கொடுத்தது';

  @override
  String get rewardUndo => 'திரும்பப் பெறு';

  @override
  String rewardMoreThanDue(String amount) {
    return 'இது நிலுவையை ($amount) விட அதிகம்.';
  }

  @override
  String get rewardPay => 'கொடு';

  @override
  String rewardUndoQuestion(String amount) {
    return 'இந்த $amount கொடுப்பனவைத் திரும்பப் பெறவா?';
  }

  @override
  String get rewardUndoBody =>
      'இந்த கொடுப்பனவும், செலவுப் பட்டியலில் உள்ள அதன் பதிவும் இரண்டும் நீக்கப்படும்.';

  @override
  String get rewardUndone => 'கொடுப்பனவு திரும்பப் பெறப்பட்டது.';

  @override
  String rewardPaidSaved(String amount, String name) {
    return '$name அவர்களுக்கு $amount கொடுக்கப்பட்டது. செலவுகளில் ஊழியர் வெகுமதியாகச் சேர்ந்தது.';
  }

  @override
  String get rewardNotPaid => 'கொடுக்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get ratingRewardsTitle => 'மதிப்பீட்டு வெகுமதிகள்';

  @override
  String get ratingRewardsOffHint =>
      'நல்ல மதிப்பீட்டுக்கு ஊழியர்களுக்குப் பணம் கொடுக்கலாம்: ஒவ்வொரு நட்சத்திரத்துக்கும் ஒரு தொகையை அமைக்கவும்.';

  @override
  String get ratingRewardsSetUp => 'அமை';

  @override
  String get ratingRewardsCardHint =>
      'ஒவ்வொரு மதிப்பீடும் அதன் நட்சத்திரத்துக்கான தொகையை, பழுது பார்த்தவர் அல்லது பில் போட்டவருக்குச் சேர்க்கும். வாலட்டைத் திறக்க பெயரைத் தட்டவும்.';

  @override
  String get ratingRewardsNoneYet => 'இன்னும் வெகுமதி எதுவும் ஈட்டப்படவில்லை.';

  @override
  String ratingRewardOne(String amount) {
    return 'இந்த மதிப்பீட்டுக்கு $amount கிடைத்தது.';
  }

  @override
  String get setRatingRewardsOff =>
      'அணைக்கப்பட்டது: எந்த மதிப்பீட்டுக்கும் வெகுமதி இல்லை';

  @override
  String get setRatingRewardsHint =>
      'நல்ல மதிப்பீடுகளுக்கு ஊழியர்களுக்குப் பணம் கொடுங்கள். ஒவ்வொரு மதிப்பீடும் அதன் நட்சத்திரத்துக்கான தொகையை, பழுது பார்த்தவர் அல்லது பில் போட்டவருக்குச் சேர்க்கும். எதுவும் வேண்டாம் என்றால் பெட்டியைக் காலியாக அல்லது 0 ஆக விடுங்கள்.';

  @override
  String get setRatingRewardsExtra =>
      'மாற்றம், நீங்கள் சேமித்த பிறகு வரும் மதிப்பீடுகளுக்கு மட்டும் பொருந்தும். பழைய மதிப்பீடுகள் ஈட்டியது அப்படியே இருக்கும். மதிப்பீடுகள் பக்கத்திலோ ஊழியர் பக்கத்திலோ கொடுக்கலாம்: ஒவ்வொரு கொடுப்பனவும் செலவுகளில் ஊழியர் வெகுமதியாகச் சேரும்.';

  @override
  String get setRatingRewardsExample =>
      '5 நட்சத்திரம் = ₹50, 4 நட்சத்திரம் = ₹20, 1 முதல் 3 = எதுவும் இல்லை. குமார் பழுதுபார்த்த போனுக்கு 5 நட்சத்திரம் வந்தால், கடை குமாருக்குத் தர வேண்டியதில் ₹50 சேரும்.';

  @override
  String get ratingOneStar => '1 நட்சத்திரம்';

  @override
  String ratingStars(String stars) {
    return '$stars நட்சத்திரங்கள்';
  }

  @override
  String get expenseKindStaffReward => 'ஊழியர் வெகுமதி';

  @override
  String get expenseLinkedReward =>
      'இது ஊழியர் மதிப்பீட்டு வெகுமதி. மதிப்பீடுகள் பக்கத்திலோ ஊழியர் பக்கத்திலோ திரும்பப் பெறவும்.';

  @override
  String get staffPayReward => 'மதிப்பீட்டு வெகுமதி கொடு';

  @override
  String get attRowDue => 'தர வேண்டியது';

  @override
  String get attRowPaid => 'கொடுத்தாயிற்று';

  @override
  String get attLegendOpen => 'வெளியேற்றப் பதிவு இல்லை';

  @override
  String get attLegendLate => 'தாமதம் / முன்பே கிளம்பியது';

  @override
  String get attLateEarlyMin => 'தாமதம், முன்பே கிளம்பியது';

  @override
  String attLateCutToday(int min, String amount) {
    return 'இன்று $min நிமி தாமதம், $amount பிடித்தம்';
  }

  @override
  String attDayLateCut(int min, String amount) {
    return '$min நிமி தாமதமாக வந்தார், அதனால் $amount பிடிக்கப்படும்.';
  }

  @override
  String attDayEarlyCut(int min, String amount) {
    return '$min நிமி முன்பே கிளம்பினார், அதனால் $amount பிடிக்கப்படும்.';
  }

  @override
  String attDayBothCut(int late, int early, String amount) {
    return '$late நிமி தாமதமாக வந்து, $early நிமி முன்பே கிளம்பினார், அதனால் $amount பிடிக்கப்படும்.';
  }

  @override
  String get attDayOpenHint =>
      'இன்னும் வெளியேற்றப் பதிவு இல்லை, அதனால் இந்த நாளுக்கு சம்பளம் இல்லை. கணக்கில் வர வெளியேற்றப் பதிவைச் சேர்க்கவும்.';

  @override
  String attMonthCutLine(int min, String amount) {
    return 'இந்த மாதம் $min நிமி தாமதம் அல்லது முன்பே கிளம்பியது, அதனால் சம்பளத்தில் $amount பிடிக்கப்படும்.';
  }

  @override
  String get attMonthOnTime => 'இந்த மாதம் தாமதமோ முன்பே கிளம்பியதோ இல்லை.';

  @override
  String get pprShared => 'எல்லா பேப்பரிலும் பொதுவானவை';

  @override
  String get pprSharedSub => 'லோகோ, நேரம், வாட்டர்மார்க்';

  @override
  String get pprBillSub => 'வாங்கும்போது';

  @override
  String get pprJobCardSub => 'போன் வரும்போது';

  @override
  String get pprFinalBillSub => 'திருப்பிக் கொடுக்கும்போது';

  @override
  String get pprDeclarationSub => 'விற்பவர் கையெழுத்து';

  @override
  String get pprPayslipSub => 'ஊழியருக்கு';

  @override
  String get pprSharedOnly => 'பொதுவான பகுதிகளை மட்டும் மாற்றலாம்';

  @override
  String get pprListHint =>
      'ஒவ்வொரு பேப்பருக்கும் அதன் சொந்த வாசகம். பார்த்து மாற்ற ஒன்றைத் தொடவும்.';

  @override
  String get pprTapHint =>
      'வாசகத்தை மாற்ற பச்சை பெட்டியைத் தொடவும். சேமி தொடும் வரை எதுவும் சேமிக்கப்படாது.';

  @override
  String get pprFilledIn => 'அச்சிடும்போது நிரப்பப்படும்';

  @override
  String get pprEveryPaper => 'இது எல்லா பேப்பரையும் மாற்றும்.';

  @override
  String get pprLogoAtOnce => 'லோகோவை தேர்ந்தெடுத்ததும் உடனே சேமிக்கப்படும்.';

  @override
  String get pprSeeRealPrint => 'உண்மையான அச்சைப் பார்';

  @override
  String get pprLeaveBody =>
      'இந்த பேப்பரில் செய்த மாற்றங்கள் சேமிக்கப்படவில்லை. பழைய வாசகமே அச்சாகும்.';

  @override
  String get pprNoWatermark => 'வாட்டர்மார்க் இல்லை (சேர்க்க தொடவும்)';

  @override
  String get pprAddHours => 'கடை நேரத்தைச் சேர்க்க தொடவும்';

  @override
  String get pprNothingPrinted => 'இங்கு எதுவும் அச்சாகாது (சேர்க்க தொடவும்)';

  @override
  String get pprSaysShared => 'எல்லா பேப்பரிலும் லோகோ உள்ளது';

  @override
  String get pprSaysNoLogo => 'இன்னும் லோகோ இல்லை';

  @override
  String get pprSaysBillOwn => 'உங்கள் வாசகம்';

  @override
  String get pprSaysBillStd => 'நிலையான வாசகம்';

  @override
  String get pprSaysJobOwn => 'உங்கள் நிபந்தனைகள்';

  @override
  String get pprSaysJobStd => 'நிலையான நிபந்தனைகள்';

  @override
  String get pprSaysFinalOwn => 'உங்கள் வாரண்டி வாசகம்';

  @override
  String get pprSaysFinalStd => 'நிலையான வாரண்டி வாசகம்';

  @override
  String get pprSaysDeclOwn => 'உங்கள் உறுதிமொழி';

  @override
  String get pprSaysDeclStd => 'நிலையான உறுதிமொழி';

  @override
  String get pprSaysPayslip => 'லோகோ, நேரம், வாட்டர்மார்க்';

  @override
  String get pprSavedNote =>
      'சேமிக்கப்பட்டது. இனி அச்சிடும் எல்லா பேப்பரிலும் இந்த வாசகம் வரும்.';

  @override
  String talkProfitToday(String amount) {
    return 'இன்று நீங்கள் $amount லாபம் பெற்றீர்கள்.';
  }

  @override
  String talkProfitRange(String amount) {
    return 'இந்தத் தேதிகளில் நீங்கள் $amount லாபம் பெற்றீர்கள்.';
  }

  @override
  String talkLossToday(String amount) {
    return 'இன்று உங்களுக்கு $amount நஷ்டம்.';
  }

  @override
  String talkLossRange(String amount) {
    return 'இந்தத் தேதிகளில் உங்களுக்கு $amount நஷ்டம்.';
  }

  @override
  String get talkNothingToday =>
      'இன்று இதுவரை எதுவும் விற்கவோ திருப்பிக் கொடுக்கவோ இல்லை.';

  @override
  String get talkNothingRange =>
      'இந்தத் தேதிகளில் எதுவும் விற்கவோ திருப்பிக் கொடுக்கவோ இல்லை.';

  @override
  String talkMostlyFrom(String thing) {
    return 'இதில் பெரும்பகுதி $thing மூலம் வந்தது.';
  }

  @override
  String get talkThingRepairs => 'ரிப்பேர்';

  @override
  String get talkThingPhones => 'பழைய போன்கள்';

  @override
  String get talkThingProducts => 'பில்களில் விற்ற பொருட்கள்';

  @override
  String talkMoney(String moneyIn, String moneyOut) {
    return 'வாடிக்கையாளர்கள் உங்களுக்கு $moneyIn கொடுத்தார்கள், நீங்கள் $moneyOut கொடுத்தீர்கள்.';
  }

  @override
  String talkCustomersOwe(String amount) {
    return 'வாடிக்கையாளர்கள் இன்னும் உங்களுக்கு $amount தர வேண்டும்.';
  }

  @override
  String talkSellersOwed(String amount) {
    return 'போன் விற்றவர்களுக்கு நீங்கள் இன்னும் $amount தர வேண்டும்.';
  }

  @override
  String get myDayRepairsDone => 'முடிந்த ரிப்பேர்';

  @override
  String get myDayPhonesSold => 'விற்ற போன்கள்';

  @override
  String get myDayRating => 'மதிப்பீடு';

  @override
  String myDayInCount(int inNow, int total) {
    return '$total பேரில் $inNow பேர் இப்போது உள்ளனர்';
  }

  @override
  String myDayAllIn(int total) {
    return '$total பேரும் இப்போது உள்ளனர்';
  }

  @override
  String get myDayNobodyIn => 'இன்னும் யாரும் வரவில்லை';

  @override
  String myDayYouAreIn(String time) {
    return '$time முதல் நீங்கள் உள்ளே இருக்கிறீர்கள்';
  }

  @override
  String myDayYouLeft(String time) {
    return 'நீங்கள் கிளம்பிய நேரம் $time';
  }

  @override
  String get myDayNotInYet => 'நீங்கள் இன்னும் வரவில்லை';

  @override
  String myDayLateBy(int min) {
    return 'நீங்கள் $min நிமி தாமதமாக வந்தீர்கள்';
  }

  @override
  String get myDayNoStaff => 'இன்னும் ஊழியர்கள் சேர்க்கப்படவில்லை';

  @override
  String get myDayOpenProfile => 'என் சுயவிவரத்தைத் திற';

  @override
  String get profileTitle => 'என் சுயவிவரம்';

  @override
  String get profileShop => 'கடை';

  @override
  String get profileRole => 'பணி';

  @override
  String get profileAccount => 'கணக்கு';

  @override
  String get profilePayslips => 'சம்பளச் சீட்டுகள்';

  @override
  String get profilePayslipsStaff => 'உங்கள் மாதம், சம்பளம், சம்பளச் சீட்டுகள்';

  @override
  String get profilePayslipsOwner => 'எல்லோரின் மாதமும் சம்பளச் சீட்டுகளும்';

  @override
  String get profileLanguageShop => 'முழு கடைக்கும் உரிமையாளர் அமைத்தது';

  @override
  String get tourMyDayTitle => 'உங்கள் நாள்';

  @override
  String get tourMyDayBody =>
      'ஊழியர்கள் இங்கே வருகையைப் பதிந்து, இன்றைய ரிப்பேர், விற்ற போன்கள், மதிப்பீட்டைப் பார்க்கலாம். யார் உள்ளனர் என்று உரிமையாளர் பார்க்கலாம். உங்கள் சுயவிவரத்தைத் திறக்க பெயரைத் தொடவும்.';

  @override
  String repairsSplitCashError(String amount) {
    return 'ரொக்கமாக எவ்வளவு வந்தது? ₹0-க்கு மேல், $amount-க்குக் கீழ் உள்ளிடவும்; மீதி UPI மூலம்.';
  }

  @override
  String get repairsSplitUpiRest => 'மீதி UPI மூலம்';

  @override
  String repairsSplitSays(String cash, String upi) {
    return '$cash ரொக்கமாகவும் $upi UPI மூலமும்.';
  }

  @override
  String get asstButton => 'உதவியாளர்';

  @override
  String get asstTitle => 'இன்று';

  @override
  String get asstNeedsNone => 'இப்போது உங்களுக்கு வேலை எதுவும் இல்லை.';

  @override
  String get asstNeedsOne => '1 விஷயம் உங்களுக்காகக் காத்திருக்கிறது.';

  @override
  String asstNeedsMany(String count) {
    return '$count விஷயங்கள் உங்களுக்காகக் காத்திருக்கின்றன.';
  }

  @override
  String asstBadgeLabel(String count) {
    return 'உதவியாளர், $count விஷயங்கள் காத்திருக்கின்றன';
  }

  @override
  String asstCouldNotRead(String area) {
    return '$area படிக்க முடியவில்லை, அதனால் இங்கே கணக்கில் இல்லை.';
  }

  @override
  String asstLateToday(String who, String what) {
    return '$who அவர்களின் $what இன்று முன்னதாகவே தருவதாகச் சொன்னது.';
  }

  @override
  String asstLateYesterday(String who, String what) {
    return '$who அவர்களின் $what நேற்றே தருவதாகச் சொன்னது.';
  }

  @override
  String asstLateDays(String who, String what, String days) {
    return '$who அவர்களின் $what $days நாட்களுக்கு முன்பே தருவதாகச் சொன்னது.';
  }

  @override
  String asstLateMany(String count) {
    return '$count ரிப்பேர்கள் சொன்ன நாளைத் தாண்டிவிட்டன.';
  }

  @override
  String asstReady(String who, String what) {
    return '$who அவர்களின் $what கொடுக்கத் தயார்.';
  }

  @override
  String asstReadyMany(String count) {
    return '$count ரிப்பேர்கள் கொடுக்கத் தயார்.';
  }

  @override
  String asstApprove(String who, String what, String amount) {
    return '$what-க்கு $amount என்பதற்கு $who இன்னும் சரி சொல்லவில்லை.';
  }

  @override
  String asstApproveNoPrice(String who, String what) {
    return '$what ரிப்பேர் விலைக்கு $who இன்னும் சரி சொல்லவில்லை.';
  }

  @override
  String asstApproveMany(String count) {
    return '$count வாடிக்கையாளர்கள் இன்னும் ரிப்பேர் விலைக்குச் சரி சொல்லவில்லை.';
  }

  @override
  String asstPartsOne(String who, String what) {
    return '$who அவர்களின் $what பாகங்களுக்காகக் காத்திருக்கிறது.';
  }

  @override
  String asstPartsMany(String count) {
    return '$count ரிப்பேர்கள் பாகங்களுக்காகக் காத்திருக்கின்றன.';
  }

  @override
  String asstOutsideOne(String who, String what) {
    return '$what வெளி வேலைக்காக $who அவர்களிடம் உள்ளது.';
  }

  @override
  String asstOutsideMany(String who, String count) {
    return 'வெளி வேலைக்காக $count ரிப்பேர்கள் $who அவர்களிடம் உள்ளன.';
  }

  @override
  String get asstDueTodayOne => '1 ரிப்பேர் இன்று தருவதாகச் சொன்னது.';

  @override
  String asstDueTodayMany(String count) {
    return '$count ரிப்பேர்கள் இன்று தருவதாகச் சொன்னவை.';
  }

  @override
  String asstCallBack(String who, String what) {
    return '$what பற்றி இன்று $who அவர்களைத் திரும்ப அழைக்கவும்.';
  }

  @override
  String asstCallBackPlain(String who) {
    return 'இன்று $who அவர்களைத் திரும்ப அழைக்கவும்.';
  }

  @override
  String asstCallBackMany(String count) {
    return 'இன்று $count பேர் திரும்ப அழைப்புக்காகக் காத்திருக்கிறார்கள்.';
  }

  @override
  String asstMatchSame(String who, String what) {
    return '$who அவர்கள் $what கேட்டார்கள், இப்போது ஒன்று வந்துள்ளது. அவர்களை அழைக்கவும்.';
  }

  @override
  String asstMatchNear(String phone, String what, String who) {
    return '$phone இப்போது வந்துள்ளது. இது $who அவர்கள் கேட்ட $what போன்றது, அவர்கள் விலைக்குள் உள்ளது. அவர்களை அழைக்கவும்.';
  }

  @override
  String asstMatchMaybe(String phone, String who, String what) {
    return '$phone இப்போது வந்துள்ளது. $who அவர்கள் $what கேட்டார்கள், இது அவர்களுக்குப் பொருந்தலாம்.';
  }

  @override
  String asstMatchMany(String count) {
    return 'வாடிக்கையாளர்கள் கேட்ட $count போன்கள் வந்துள்ளன.';
  }

  @override
  String asstMetaMatchPrice(String amount) {
    return 'விலை $amount';
  }

  @override
  String get asstMetaMatchNoPrice => 'இன்னும் விலை இல்லை';

  @override
  String asstMetaMatchBudget(String amount) {
    return 'அவர்கள் சொன்னது $amount';
  }

  @override
  String asstMetaMatchLastSold(String amount) {
    return 'கடைசியாக விற்றது $amount';
  }

  @override
  String get asstMetaMatchNoCheck => 'விலை சரிபார்க்கப்படவில்லை';

  @override
  String asstOwes(String who, String amount) {
    return '$who இன்னும் $amount தர வேண்டும்.';
  }

  @override
  String asstOwesDays(String who, String amount, String days) {
    return '$who இன்னும் $amount தர வேண்டும், $days நாட்களாக.';
  }

  @override
  String asstOwesMore(String count, String amount) {
    return 'இன்னும் $count வாடிக்கையாளர்கள் மொத்தம் $amount தர வேண்டும்.';
  }

  @override
  String asstOwesMoreOne(String amount) {
    return 'இன்னும் 1 வாடிக்கையாளர் $amount தர வேண்டும்.';
  }

  @override
  String asstSellerOne(String who, String amount, String what) {
    return '$what-க்காக $who அவர்களுக்கு இன்னும் $amount தர வேண்டும்.';
  }

  @override
  String asstSellerMany(String who, String amount, String count) {
    return '$count போன்களுக்காக $who அவர்களுக்கு இன்னும் $amount தர வேண்டும்.';
  }

  @override
  String asstSellersMore(String count, String amount) {
    return 'இன்னும் $count விற்றவர்களுக்கு மொத்தம் $amount தர வேண்டும்.';
  }

  @override
  String asstSellersMoreOne(String amount) {
    return 'இன்னும் 1 விற்றவருக்கு $amount தர வேண்டும்.';
  }

  @override
  String asstLabour(String who, String amount) {
    return 'வெளி வேலைக்காக $who அவர்களுக்கு $amount தர வேண்டும்.';
  }

  @override
  String asstSupplier(String who, String amount) {
    return 'சரக்குக்காக $who-க்கு $amount தர வேண்டும்.';
  }

  @override
  String asstPay(String who, String month, String amount) {
    return '$who அவர்களின் $month சம்பளம் $amount இன்னும் கொடுத்ததாகக் குறிக்கப்படவில்லை.';
  }

  @override
  String asstPayNoAmount(String who, String month) {
    return '$who அவர்களின் $month சம்பளம் இன்னும் கொடுத்ததாகக் குறிக்கப்படவில்லை.';
  }

  @override
  String asstStaffLate(String who, String minutes) {
    return '$who இன்று $minutes நிமிடம் தாமதமாக வந்தார்.';
  }

  @override
  String asstStaffLateCut(String who, String minutes, String amount) {
    return '$who இன்று $minutes நிமிடம் தாமதமாக வந்தார், அதனால் $amount பிடிக்கப்படும்.';
  }

  @override
  String asstPriceOne(String what) {
    return '$what விற்பனை விலைக்காகக் காத்திருக்கிறது.';
  }

  @override
  String asstPriceMany(String count) {
    return '$count போன்கள் விற்பனை விலைக்காகக் காத்திருக்கின்றன.';
  }

  @override
  String get asstLowOne => '1 பொருள் குறைவாக உள்ளது.';

  @override
  String asstLowMany(String count) {
    return '$count பொருட்கள் குறைவாக உள்ளன.';
  }

  @override
  String get asstDraftOne => '1 பில் தொடங்கி முடிக்கப்படவில்லை.';

  @override
  String asstDraftMany(String count) {
    return '$count பில்கள் தொடங்கி முடிக்கப்படவில்லை.';
  }

  @override
  String asstProfit(String amount) {
    return 'இன்று உங்களுக்கு $amount லாபம்.';
  }

  @override
  String asstProfitFrom(String amount, String what) {
    return 'இன்று உங்களுக்கு $amount லாபம், பெரும்பாலும் $what மூலம்.';
  }

  @override
  String asstProfitRepairs(String amount) {
    return 'இன்று உங்களுக்கு $amount லாபம், பெரும்பாலும் ரிப்பேர்கள் மூலம்.';
  }

  @override
  String asstProfitPhones(String amount) {
    return 'இன்று உங்களுக்கு $amount லாபம், பெரும்பாலும் பழைய போன்கள் மூலம்.';
  }

  @override
  String asstProfitProducts(String amount) {
    return 'இன்று உங்களுக்கு $amount லாபம், பெரும்பாலும் பொருட்கள் மூலம்.';
  }

  @override
  String asstLoss(String amount) {
    return 'இன்று இதுவரை $amount நஷ்டம்.';
  }

  @override
  String get asstHandOver => 'கொடுக்கவும்';

  @override
  String get asstPayButton => 'கொடுக்கவும்';

  @override
  String get asstSetPrice => 'விலை வைக்கவும்';

  @override
  String get asstOpen => 'திறக்கவும்';

  @override
  String get asstOpenPage => 'அவர்கள் பக்கத்தைத் திறக்கவும்';

  @override
  String asstOwesYou(String amount) {
    return 'உங்களுக்கு $amount தர வேண்டும்';
  }

  @override
  String asstYouOwe(String amount) {
    return 'நீங்கள் $amount தர வேண்டும்';
  }

  @override
  String get asstNothingOwed => 'இருபக்கமும் பாக்கி இல்லை.';

  @override
  String get asstMoveHint => 'நகர்த்த, வட்டப் பொத்தானை இழுக்கவும்.';

  @override
  String asstRewards(String who, String amount) {
    return '$who அவர்களுக்கு ரேட்டிங் பரிசாக இன்னும் $amount கொடுக்க வேண்டும்.';
  }

  @override
  String get attAutoOutTag => 'மூடும் நேரத்தில் தானாக வெளியேற்றம்';

  @override
  String get attAutomatic => 'தானாக';

  @override
  String attDayAutoOut(String time) {
    return 'வெளியேற்றப் பதிவு இல்லை, அதனால் மூடும் நேரமான $time-க்கு ஆப் தானாக வெளியேற்றியது. வேறு நேரத்தில் கிளம்பியிருந்தால் கையால் ஒரு வெளியேற்றப் பதிவைச் சேர்க்கவும்.';
  }

  @override
  String get myDayToCollect => 'பெற வேண்டியது';

  @override
  String get reportCollected => 'வசூலானது';

  @override
  String get reportStepRepairs => 'பழுதுகள்';

  @override
  String get reportStepPhones => 'போன்கள்';

  @override
  String get reportStepProducts => 'பொருட்கள்';

  @override
  String get reportStepExpenses => 'செலவுகள்';

  @override
  String get reportStepProfit => 'லாபம்';

  @override
  String settleToYou(String amount) {
    return 'உங்களுக்கு வர வேண்டியது $amount';
  }

  @override
  String settleYouOwe(String amount) {
    return 'நீங்கள் தர வேண்டியது $amount';
  }

  @override
  String suppliersOweLabel(int count) {
    return 'சப்ளையர்களுக்கு தர வேண்டியது · $count பேர்';
  }

  @override
  String outsideOweLabel(int count) {
    return 'வெளி வேலைக்கு தர வேண்டியது · $count பேர்';
  }

  @override
  String sellersOweLabel(int n) {
    return '$n விற்பவர்களுக்கு இன்னும் தர வேண்டியது';
  }

  @override
  String get nextLabelTitle => 'அடுத்த லேபிள்';

  @override
  String productsAndUnits(int lines, int units) {
    return '$lines பொருட்கள் · $units எண்ணிக்கை';
  }

  @override
  String get retailWord => 'விற்பனை';

  @override
  String enquiriesWonOfClosed(int won, int closed) {
    return 'முடிந்த $closed இல் $won வியாபாரமானது';
  }

  @override
  String enquiriesStillOpen(int count) {
    return '$count திறந்துள்ளது';
  }

  @override
  String get labelPrintAgain => 'மீண்டும் அச்சிடு';

  @override
  String get labelOpenRecord => 'பதிவைத் திற';

  @override
  String get walletToPay => 'கொடுக்க வேண்டியது';

  @override
  String get walletPaid => 'கொடுத்தது';

  @override
  String get walletPayments => 'கொடுத்த பணம்';

  @override
  String get walletNoPayments => 'இன்னும் பணம் கொடுக்கவில்லை.';

  @override
  String get navMyWallet => 'என் வாலட்';

  @override
  String get lineMyWallet => 'மதிப்பீடுகளால் நீங்கள் சம்பாதித்த பணம்';

  @override
  String get introMyWallet =>
      'உங்கள் பழுதுபார்ப்பு அல்லது பில்லுக்கு வாடிக்கையாளர் நல்ல நட்சத்திரம் கொடுத்தால், உரிமையாளர் வைத்த தொகை உங்களுக்குக் கிடைக்கும். சம்பாதித்தது, கொடுத்தது, இன்னும் வாங்க வேண்டியது எல்லாம் இங்கே தெரியும்.';

  @override
  String get rewardNotUndone =>
      'திரும்பப் பெற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get rewardWalletEarned => 'சம்பாதித்தது';

  @override
  String get financeCompany => 'ஃபைனான்ஸ் நிறுவனம்';

  @override
  String get financeCompanySearch => 'நிறுவனத்தைத் தேடு';

  @override
  String get financeCompanyNone => 'நிறுவனம் கிடைக்கவில்லை';

  @override
  String financeRest(String company, String amount) {
    return 'மீதி $amount $company செலுத்தும். வாடிக்கையாளர் எதுவும் தர வேண்டாம்.';
  }

  @override
  String financeNothing(String company) {
    return '$company ₹0 செலுத்தும். வாடிக்கையாளர் முழுவதும் கொடுத்தாரா? பணம் செலுத்திய விதத்தை ரொக்கம், UPI அல்லது கார்டு என மாற்றவும்.';
  }

  @override
  String get discountAdd => 'தள்ளுபடி சேர்';

  @override
  String get discountOwnAmount => 'நீங்களே தொகை இடுங்கள்';

  @override
  String get discountRemove => 'தள்ளுபடியை நீக்கு';

  @override
  String finalPriceBelow(String amount) {
    return '$amount விடக் குறைந்த விலையை இடுங்கள்';
  }

  @override
  String profitLeft(String amount) {
    return '$amount லாபம் மீதம்';
  }

  @override
  String get lineSetLanguage => 'இந்தக் கடை பயன்படுத்தும் மொழி';

  @override
  String get lineSetChecklist =>
      'பழுது பார்த்த போனைத் திருப்பித் தரும் முன் எல்லாவற்றையும் டிக் செய்ய வேண்டும்';

  @override
  String get lineSetRewards =>
      'சேமித்த வாடிக்கையாளர் செலுத்தும் பணத்துக்குப் புள்ளிகள் பெறுவார்';

  @override
  String get lineSetCardCharge =>
      'வாடிக்கையாளர் கார்டில் செலுத்தும்போது பில்லில் சேரும்';

  @override
  String get lineSetRatingRewards =>
      'நல்ல மதிப்பீட்டுக்கு ஊழியருக்குப் பணம் கொடுங்கள்';

  @override
  String get lineSetReminders => 'இந்த போன் உங்களுக்கு என்ன, எப்போது சொல்லும்';

  @override
  String get lineSetPrinter =>
      'கடையின் ஒவ்வொரு போனும் தன் பிரிண்டரைத் தேர்வு செய்யும்';

  @override
  String get lineSetWeb =>
      'கட்டாயம் இல்லை. இது இல்லாமலும் மதிப்பீட்டு இணைப்புகள் வேலை செய்யும்';

  @override
  String get lineSetAnswers =>
      'நட்சத்திரங்களுக்குப் பிறகு வாடிக்கையாளர் இவற்றில் ஒன்றைத் தொடலாம்';

  @override
  String setBillBecomes(String bill) {
    return '$bill பில் ஆகும் தொகை';
  }

  @override
  String setDiscountBecomes(String bill, String amount) {
    return '$bill பில் $amount ஆகும்';
  }

  @override
  String setPointsEarn(String bill) {
    return '$bill பில்லுக்குக் கிடைப்பது';
  }

  @override
  String get setPointsWhere => 'வாடிக்கையாளரின் வாலட்டில்';

  @override
  String get setFiveStarGives => 'ஒரு 5 நட்சத்திர மதிப்பீடு தருவது';

  @override
  String get notifBatteryTitle => 'அலாரமும் பேட்டரி சேமிப்பும்';

  @override
  String onShelfNowCount(String count) {
    return 'இப்போது இருப்பு: $count';
  }

  @override
  String get onShelfHelp =>
      'இருப்பைப் பொருளின் பக்கத்தில் காரணத்துடன் மாற்றலாம், இந்தப் படிவத்தில் அல்ல.';

  @override
  String get asstGroupNow => 'இப்போது கவனிக்க';

  @override
  String get asstGroupMoney => 'பணம்';

  @override
  String get asstGroupStaff => 'பணியாளர்கள்';

  @override
  String get asstGroupShop => 'சரக்கும் பில்களும்';

  @override
  String get asstGroupToday => 'இன்று இதுவரை';

  @override
  String asstChipLate(String count) {
    return '$count தாமதம்';
  }

  @override
  String asstChipReady(String count) {
    return '$count தயார்';
  }

  @override
  String asstChipCollect(String amount) {
    return '$amount வாங்க வேண்டும்';
  }

  @override
  String asstChipPay(String amount) {
    return '$amount கொடுக்க வேண்டும்';
  }

  @override
  String asstMetaReadySince(String time) {
    return '$time முதல் தயார்';
  }

  @override
  String asstMetaPromised(String date) {
    return 'தருவதாகச் சொன்னது $date';
  }

  @override
  String asstMetaSince(String date) {
    return '$date முதல்';
  }

  @override
  String asstMetaDue(String date) {
    return '$date அன்று';
  }

  @override
  String get asstMetaOwedOnOne => '1 பில் அல்லது ரிப்பேரில்';

  @override
  String asstMetaOwedOn(String count) {
    return '$count பில்கள் மற்றும் ரிப்பேர்களில்';
  }

  @override
  String get asstProfitLabel => 'இன்றைய லாபம்';

  @override
  String get asstLossLabel => 'இன்று இதுவரை நஷ்டம்';

  @override
  String asstMostlyFrom(String what) {
    return 'பெரும்பாலும் $what மூலம்.';
  }

  @override
  String get asstMostlyRepairs => 'பெரும்பாலும் ரிப்பேர்கள் மூலம்.';

  @override
  String get asstMostlyPhones => 'பெரும்பாலும் பழைய போன்கள் மூலம்.';

  @override
  String get asstMostlyProducts => 'பெரும்பாலும் பொருட்கள் மூலம்.';

  @override
  String get asstKindCustomer => 'வாடிக்கையாளர்';

  @override
  String get asstKindSeller => 'உங்களுக்குப் போன் விற்றவர்';

  @override
  String get asstKindLabour => 'வெளி வேலை';

  @override
  String get asstKindSupplier => 'சப்ளையர்';

  @override
  String get asstKindStaff => 'பணியாளர்';

  @override
  String get asstOwesYouLabel => 'உங்களுக்குத் தர வேண்டியது';

  @override
  String get asstYouOweLabel => 'நீங்கள் தர வேண்டியது';

  @override
  String asstForDays(String days) {
    return '$days நாட்களாக';
  }

  @override
  String get asstTheirPage => 'அவர்கள் பக்கம்';

  @override
  String get asstOpenThings => 'நிலுவையில் உள்ளவை';

  @override
  String get asstHideHint => 'நாளை வரை மறைக்க, செய்தியை இடப்பக்கம் தள்ளவும்.';

  @override
  String get asstHidden => 'நாளை வரை மறைக்கப்பட்டது';

  @override
  String get asstUndo => 'திரும்பப் பெறவும்';

  @override
  String get ckScan => 'பரிசோதனையை ஸ்கேன் செய்';

  @override
  String get ckScanHint =>
      'French Mobiles ஆப்பில் பரிசோதனை செய்து, அதன் குறியீட்டை ஸ்கேன் செய்யவும்.';

  @override
  String get ckPoint => 'மற்ற போனில் உள்ள குறியீட்டை நோக்கி காட்டவும்';

  @override
  String get ckNoCamera => 'இங்கே கேமராவைப் பயன்படுத்த முடியவில்லை.';

  @override
  String get ckNotOne => 'இது பரிசோதனைக் குறியீடு இல்லை';

  @override
  String get ckNewer =>
      'இந்தக் குறியீடு புதிய ஆப்பிலிருந்து வந்தது. Shop Manager-ஐப் புதுப்பிக்கவும்.';

  @override
  String get ckAgain => 'மீண்டும் ஸ்கேன்';

  @override
  String ckChecked(String when) {
    return '$when சோதிக்கப்பட்டது';
  }

  @override
  String ckTodayAt(String time) {
    return 'இன்று, $time';
  }

  @override
  String ckPassed(int n) {
    return '$n சரி';
  }

  @override
  String ckByHandCount(int n) {
    return '$n கையால் சோதிக்கவும்';
  }

  @override
  String get ckFrom => 'பரிசோதனையிலிருந்து';

  @override
  String get ckByHand => 'கையால் சோதிக்கவும்';

  @override
  String get ckRightPhone => 'இது சரியான போனா?';

  @override
  String get ckOtherKind => 'ஒன்று iPhone, மற்றொன்று இல்லை.';

  @override
  String get ckOtherName =>
      'பெயர்கள் ஒன்றாக இல்லை. சில போன்கள் குறியீட்டு எண்ணை மட்டுமே தரும்.';

  @override
  String get ckOld => 'இந்தப் பரிசோதனை ஒரு நாளுக்கு மேல் பழையது.';

  @override
  String get ckThisForm => 'இங்கே';

  @override
  String get ckTheCheckup => 'பரிசோதனை';

  @override
  String get ckUseIt => 'ஆம், பயன்படுத்து';

  @override
  String ckLeftTitle(int n) {
    return '$n சோதனைகள் மீதம்';
  }

  @override
  String get ckLeftTitleOne => '1 சோதனை மீதம்';

  @override
  String get ckLeftBody =>
      'இவற்றைப் பரிசோதனையால் சோதிக்க முடியவில்லை. நீங்களே பார்க்கவும்.';

  @override
  String get ckLook => 'சோதிக்கிறேன்';

  @override
  String get ckAllGood => 'அவை சரியாக உள்ளன';

  @override
  String ckBroken(String parts) {
    return 'பரிசோதனையில் வேலை செய்யவில்லை: $parts';
  }

  @override
  String ckNotTested(String parts) {
    return 'சோதிக்கப்படவில்லை, கையால் சோதிக்கவும்: $parts';
  }

  @override
  String ckTicks(String test) {
    return 'பரிசோதனை: $test';
  }

  @override
  String ckPickTitle(String line) {
    return '“$line” எதனால் டிக் ஆகும்?';
  }

  @override
  String get ckSetHint =>
      'ஸ்கேன் செய்த பரிசோதனையின் எந்தச் சோதனை ஒரு வரியை டிக் செய்யும் என்று தேர்வு செய்ய, அந்த வரியைத் தட்டவும். கையால் என்றால் எப்போதும் ஒருவரே டிக் செய்ய வேண்டும்.';

  @override
  String get ckTestSims => 'இரண்டு SIM இடங்கள்';

  @override
  String get ckTestCameras => 'இரண்டு கேமராக்கள்';

  @override
  String get ckTestSound => 'ஸ்பீக்கர், இயர்பீஸ்';

  @override
  String get ckTestWifiBt => 'வைஃபை, புளூடூத்';

  @override
  String get ckTestButtons => 'ஒலி, பவர் பட்டன்கள்';

  @override
  String get ckPartTouch => 'தொடுதிரை';

  @override
  String get ckPartFrontCamera => 'முன் கேமரா';

  @override
  String get ckPartBackCamera => 'பின் கேமரா';

  @override
  String get ckPartFlashlight => 'டார்ச்';

  @override
  String get ckPartSpeaker => 'ஸ்பீக்கர்';

  @override
  String get ckPartEarpiece => 'இயர்பீஸ்';

  @override
  String get ckPartMic => 'மைக்';

  @override
  String get ckPartWifi => 'வைஃபை';

  @override
  String get ckPartBluetooth => 'புளூடூத்';

  @override
  String get ckPartData => 'மொபைல் டேட்டா';

  @override
  String get ckPartSim1 => 'SIM இடம் 1';

  @override
  String get ckPartSim2 => 'SIM இடம் 2';

  @override
  String get ckPartPort => 'சார்ஜிங்';

  @override
  String get ckPartUnlock => 'கைரேகை அல்லது முகம்';

  @override
  String get ckPartVolume => 'ஒலி பட்டன்கள்';

  @override
  String get ckPartPower => 'பவர் பட்டன்';

  @override
  String get ckPartMute => 'மியூட் சுவிட்ச்';

  @override
  String get ckPartProximity => 'அருகாமை சென்சார்';

  @override
  String saleGroupGone(String name) {
    return '$name தள்ளுபடி குழு இப்போது அமைப்புகளில் இல்லை, அதனால் இந்த பில்லிலிருந்து எடுக்கப்பட்டது.';
  }

  @override
  String get zeroBillTitle => 'இந்த பில் ₹0 ஆகிறது';

  @override
  String get zeroBillBody =>
      'இதில் உள்ளவற்றுக்கு எதுவும் செலுத்தப்படவில்லை. இருந்தாலும் முடிக்கவா?';

  @override
  String get zeroBillYes => '₹0-க்கு முடி';

  @override
  String get saleKeptAfterTry =>
      'வரைவாக வைக்கப்பட்டது: முடிக்க ஒருமுறை முயற்சிக்கப்பட்டது, அதனால் ஒரு பகுதி நடந்திருக்கலாம். விற்பனையில் திறந்து முடிக்கவும் அல்லது ரத்து செய்யவும்.';

  @override
  String saleDiscountUnderPrice(String price) {
    return 'பில் இப்போது பேசிய விலையை ($price) விடக் குறைவு, அதனால் அதன் தள்ளுபடி எடுக்கப்பட்டது.';
  }

  @override
  String saleDiscountCapped(String amount) {
    return 'தள்ளுபடி இப்போதைய பில் தொகையை விட அதிகமாக இருந்தது, அதனால் இப்போது $amount.';
  }

  @override
  String saleScanCannotSell(String name, String why) {
    return '$name பில்லில் சேர்க்க முடியாது: $why';
  }

  @override
  String get billNotFinishedPill => 'முடிக்கப்படவில்லை';

  @override
  String billNotFinishedWhy(String reason) {
    return 'இந்த பில் இணையத்துக்காகக் காத்திருந்தது, ஆனால் தானாக முடிய முடியவில்லை: $reason திறந்து சரிசெய்து முடி என்பதை அழுத்தவும்.';
  }

  @override
  String buyPriceBelowPaid(String amount) {
    return 'விற்றவருக்கு ஏற்கனவே $amount கொடுக்கப்பட்டது, அதனால் விலை அதைவிடக் குறைவாக இருக்க முடியாது.';
  }

  @override
  String thankYouPurchaseOwed(String shop, String phone, String amount) {
    return 'உங்கள் $phone-ஐ $shop-க்கு விற்றதற்கு நன்றி. உங்களுக்கு $amount கொடுப்போம்.';
  }

  @override
  String thankYouPurchasePart(
    String shop,
    String phone,
    String paid,
    String owed,
  ) {
    return 'உங்கள் $phone-ஐ $shop-க்கு விற்றதற்கு நன்றி. உங்களுக்குக் கொடுத்தது: $paid. இன்னும் கொடுக்க வேண்டியது: $owed.';
  }

  @override
  String repAdvanceBackHow(String amount) {
    return '$amount வாடிக்கையாளருக்குத் திரும்பத் தரப்படுகிறது. எப்படி?';
  }

  @override
  String get repEditDraftBack =>
      'கடந்த முறை செய்த மாற்றங்கள் திரும்ப வந்துள்ளன. அவற்றை வைத்துக்கொள்ள சேமிக்கவும், அல்லது வேண்டாம் என்றால் X அழுத்தி மூடவும்.';

  @override
  String outsideLabourPayOnlyJobs(String name) {
    return 'இந்த வேலையின் வெளி வேலை $name உடையது. வேறு ஒருவருக்குக் கொடுக்க, முதலில் செலவுகளில் நபரை மாற்றவும்.';
  }

  @override
  String openingStockNotAdded(String what) {
    return '$what சேமிக்கப்பட்டது, ஆனால் தொடக்க ஸ்டாக் சேர்க்கப்படவில்லை. அதன் பக்கத்தில் வரவு மூலம் சேர்க்கவும்.';
  }

  @override
  String pickKnownCustomer(String name) {
    return 'பதிலாக $name ஐத் தேர்ந்தெடுக்கவும்';
  }

  @override
  String importSomeFailed(int added, int failed) {
    return '$added சேர்க்கப்பட்டது. $failed சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்க சேர் என்பதைத் தட்டவும்.';
  }

  @override
  String setDiscountNameTaken(String name) {
    return '$name என்ற பெயரில் ஏற்கெனவே ஒரு தள்ளுபடி உள்ளது. வேறு பெயரைத் தேர்ந்தெடுக்கவும்.';
  }

  @override
  String get handOverMakeBill => 'பில் போடு';

  @override
  String get handOverTicksFirst => 'பில் போட எல்லா சோதனைகளையும் டிக் செய்யவும்';

  @override
  String get handOverBillHint =>
      'விலை, தள்ளுபடி, வாலெட், கட்டணம் எல்லாம் பில்லில். போன்களும் பொருட்களும் அதே பில்லில் சேர்க்கலாம்.';

  @override
  String get handOverBillWaiting =>
      'பில் இணையத்துக்காக காத்திருக்கிறது. அது முடிந்ததும் போன் ஒப்படைக்கப்பட்டதாகக் காட்டும்.';

  @override
  String get repairAdvancePaid => 'பழுதுக்கு செலுத்திய முன்பணம்';

  @override
  String repairOnBill(String number) {
    return 'பில் $number இல் ஒப்படைக்கப்பட்டது';
  }

  @override
  String get handOverNextCosts => 'அடுத்து: செலவுகள்';

  @override
  String get handOverCostsAll =>
      'இந்த வேலைக்கு கடைக்கு ஆன செலவு. செலவு இல்லையென்றால் செலவு இல்லை என்பதைத் தட்டவும்.';

  @override
  String get handOverNoCost => 'செலவு இல்லை';

  @override
  String get handOverCostNeeded =>
      'செலவைத் தட்டச்சு செய்யவும், அல்லது செலவு இல்லை என்பதைத் தட்டவும்';

  @override
  String get pickHowPaid => 'எப்படி செலுத்தப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்';

  @override
  String get pickWhichCard => 'எந்த கார்டு என்பதைத் தேர்ந்தெடுக்கவும்';

  @override
  String fillAllAmount(String amount) {
    return 'முழுவதும் $amount';
  }

  @override
  String get paidNowQuestion => 'இப்போது செலுத்தியது?';

  @override
  String get paidNowNothing => 'எதுவும் இல்லை';

  @override
  String get paidNowAll => 'முழுவதும்';

  @override
  String get paidNowPart => 'ஒரு பகுதி';

  @override
  String get pickPaidNow =>
      'இப்போது எவ்வளவு செலுத்தப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்';

  @override
  String get paidNowPartLabel => 'இப்போது செலுத்திய தொகை';

  @override
  String useEstimateAmount(String amount) {
    return 'மதிப்பீடு $amount';
  }

  @override
  String get pickAdvanceBackOrKept =>
      'முன்பணம் திருப்பித் தரப்பட்டதா அல்லது வைத்துக்கொள்ளப்பட்டதா என்பதைத் தேர்ந்தெடுக்கவும்';

  @override
  String get costNoneTap => 'செலவு இல்லை';

  @override
  String get costNeededOrNone =>
      'செலவைத் தட்டச்சு செய்யவும், அல்லது செலவு இல்லை என்பதைத் தட்டவும்';

  @override
  String get soldPriceNeeded =>
      'எந்த விலைக்கு விற்கப்பட்டது என்பதைத் தட்டச்சு செய்யவும்';

  @override
  String get sellerHasNoId => 'விற்பவரிடம் அடையாள அட்டை இல்லை';

  @override
  String get paidNowPartHelp =>
      'இப்போது கொடுத்தது. மீதி நிலுவையில் இருக்கும், போனின் பக்கத்திலிருந்து செலுத்தலாம்.';

  @override
  String get sellerNoIdBadge => 'அடையாள அட்டை இல்லை';

  @override
  String get sellerNoIdLine => 'விற்பவரிடம் அடையாள அட்டை இல்லை';

  @override
  String buyExtraPaidTitle(String amount) {
    return 'விலை $amount உயர்ந்தது. அது விற்பவருக்குக் கொடுக்கப்பட்டதா?';
  }

  @override
  String get buyExtraPaidYes => 'இப்போது கொடுக்கப்பட்டது';

  @override
  String get buyExtraStillOwed => 'இன்னும் கொடுக்க வேண்டும்';

  @override
  String partOwedTitle(String amount) {
    return '$amount நிலுவையில் இருக்கும்';
  }

  @override
  String partOwedBody(String amount) {
    return 'வாடிக்கையாளர் பில்லை விடக் குறைவாகச் செலுத்தினார். $amount வாடிக்கையாளர் தர வேண்டியதாகச் சேமிக்கவா?';
  }

  @override
  String financeToReceiveTitle(String amount) {
    return 'ஃபைனான்ஸிடமிருந்து வர வேண்டியது: $amount';
  }

  @override
  String get financeToReceiveHint =>
      'ஃபைனான்ஸ் பில்களில் நிறுவனங்கள் கடைக்கு இன்னும் தர வேண்டியது. இவற்றில் வாடிக்கையாளர்கள் எதுவும் தர வேண்டியதில்லை.';

  @override
  String financeLoanNumber(String number) {
    return 'கடன் எண் $number';
  }

  @override
  String get financeNoLoanNumber => 'கடன் எண் இல்லை';

  @override
  String get financeReceived => 'பெறப்பட்டது';

  @override
  String financeReceivedQuestion(String amount, String company) {
    return '$company இடமிருந்து $amount கடைக்கு வந்ததா?';
  }

  @override
  String get financeRefNeeded =>
      'கடன் எண்ணைத் தட்டச்சு செய்யவும், அல்லது இன்னும் எண் இல்லை என்பதை டிக் செய்யவும்';

  @override
  String get financeNoRefYet => 'இன்னும் எண் இல்லை';

  @override
  String financeWaitingSince(String date) {
    return '$date முதல்';
  }

  @override
  String productCostQuestion(String product) {
    return 'ஒரு $product கடைக்கு எவ்வளவு செலவானது?';
  }

  @override
  String get productCostWhy =>
      'இதற்கு அடக்க விலை இல்லை, அதனால் லாபம் தெரியவில்லை.';

  @override
  String get productCostLabel => 'ஒன்றின் அடக்க விலை';

  @override
  String get productCostUnknown => 'தெரியாது';

  @override
  String get productCostSet => 'விலை இடு';

  @override
  String productsMissingCost(int count) {
    return 'அடக்க விலை இல்லாத பொருட்கள்: $count';
  }

  @override
  String get productsMissingCostHint =>
      'அடக்க விலை இடும் வரை அவற்றின் முழு விற்பனை விலையும் லாபமாகக் கணக்கிடப்படும்.';

  @override
  String get outsideCostNotKnownYet => 'இன்னும் தெரியாது';

  @override
  String get imeiCannotRead => 'IMEI-ஐப் படிக்க முடியவில்லை';

  @override
  String get lockCustomerWontSay =>
      'குறியீடு இல்லை, அல்லது வாடிக்கையாளர் சொல்லவில்லை';

  @override
  String get pickRepairTitle => 'பழுதைத் தேர்வு செய்';

  @override
  String get pickRepairNone => 'இங்கே பழுதுகள் இல்லை';

  @override
  String get pickRepairHandOver => 'ஒப்படை';

  @override
  String get pickRepairMakeReady => 'தயார் செய்';

  @override
  String get pickRepairCannot => 'இந்த பில்லில் சேர்க்க முடியாது';

  @override
  String repairScanNothing(String code) {
    return '$code குறியீட்டில் பழுது இல்லை';
  }

  @override
  String repairScanClosed(String number) {
    return '$number ஏற்கனவே ஒப்படைக்கப்பட்டது';
  }

  @override
  String repairScanOnBill(String number) {
    return '$number ஏற்கனவே வேறு பில்லில் உள்ளது';
  }

  @override
  String get repairOnWaitingBill =>
      'இணையத்துக்காக காத்திருக்கும் பில்லில் உள்ளது';

  @override
  String get repairShopPhoneNoBill => 'கடையின் சொந்த போனுக்கு பில் இல்லை';

  @override
  String repairAddedToBill(String number) {
    return '$number பில்லில் சேர்ந்தது';
  }

  @override
  String get handOverAddToBill => 'பில்லில் சேர்';

  @override
  String get handOverAddHint =>
      'நீங்கள் போடும் விற்பனையில் இது சேரும். விலை, தள்ளுபடி, கட்டணம் அங்கே.';

  @override
  String get repairForBillTitle => 'பில்லுக்குத் தயார் செய்';

  @override
  String get repairForBillNote =>
      'உங்கள் விற்பனை அப்படியே இருக்கிறது. இந்த பழுதைத் தயார் செய்து, பின் போனை ஒப்படை என்பதைத் தட்டவும். சோதனைகளும் செலவுகளும் முடிந்ததும் அது விற்பனையில் சேரும்.';

  @override
  String get backToSale => 'விற்பனைக்குத் திரும்பு';

  @override
  String stkDesignN(String n) {
    return 'வடிவம் $n';
  }

  @override
  String get stkPrimary => 'முதன்மை';

  @override
  String get stkDesigns => 'வடிவங்கள்';

  @override
  String get stkMakePrimary => 'இதை முதன்மையாக்கு';

  @override
  String get stkPrimaryNote =>
      'அச்சிடும்போது வேறொன்றைத் தேர்ந்தெடுக்காவிட்டால் ஒவ்வொரு ஸ்டிக்கரும் இந்த வடிவத்தில் அச்சாகும்.';

  @override
  String stkNotPrimaryNote(String n) {
    return 'தேர்ந்தெடுத்தால் மட்டுமே இது அச்சாகும். வடிவம் $n முதன்மை.';
  }

  @override
  String stkMadePrimary(String n) {
    return 'வடிவம் $n இப்போது முதன்மை. ஒவ்வொரு போனும் இதை அச்சிடும்.';
  }

  @override
  String stkPrintsWith(String n) {
    return '4-இல் வடிவம் $n அச்சாகிறது';
  }

  @override
  String get stkPrintSheetTitle => 'ஸ்டிக்கர் அச்சிடு';

  @override
  String get stkCopies => 'நகல்கள்';

  @override
  String get stkOneCopy => '1 ஸ்டிக்கர்';

  @override
  String stkManyCopies(String n) {
    return '$n ஸ்டிக்கர்கள், எல்லாம் ஒரே எண்ணுடன்';
  }

  @override
  String get stkPrintButton => 'அச்சிடு';

  @override
  String get stkOneLess => 'ஒன்று குறை';

  @override
  String get stkOneMore => 'ஒன்று கூட்டு';

  @override
  String get stkNotPrinted => 'ஸ்டிக்கர் அச்சிடவில்லை';

  @override
  String get stkForEveryoneToPick =>
      'கடையின் ஒவ்வொரு போனும் இந்த வடிவத்தைத் தேர்ந்தெடுக்கலாம்';

  @override
  String get stkSavedPick =>
      'சேமித்தது. ஒவ்வொரு போனும் இப்போது இந்த வடிவத்தைத் தேர்ந்தெடுக்கலாம்.';

  @override
  String get stkSwitchTitle => 'சேமிக்காமல் வேறு வடிவத்தைத் திறக்கவா?';

  @override
  String get lpSheetNoPrinter => 'இந்த போனில் இன்னும் பிரிண்டர் இல்லை';

  @override
  String get lpSheetPick => 'தேர்ந்தெடு';

  @override
  String get lpSheetBtOff => 'ப்ளூடூத் ஆஃப் ஆக உள்ளது';

  @override
  String get lpSheetTurnOn => 'ஆன் செய்';

  @override
  String get stkNudgeLeft => 'இடது பக்கம் நகர்த்து';

  @override
  String get stkNudgeRight => 'வலது பக்கம் நகர்த்து';

  @override
  String get stkNudgeUp => 'மேலே நகர்த்து';

  @override
  String get stkNudgeDown => 'கீழே நகர்த்து';

  @override
  String get roleTechnician => 'டெக்னீஷியன்';

  @override
  String get staffRoleTechnicianShort =>
      'டெக்னீஷியன்: பழுது வேலைகளை எடுத்து மாற்றலாம், செலவு சேர்க்கலாம், ஸ்டிக்கர் மீண்டும் அச்சிடலாம்.';

  @override
  String get makeTechnicianBody =>
      'அவர் பழுது வேலை மட்டும் செய்வார். வேறு என்ன செய்யலாம் என்பதை ‘யார் என்ன செய்யலாம்’ இல் நீங்கள் தேர்வு செய்யலாம்.';

  @override
  String get rolesOwnerLine => 'எல்லாம் செய்யலாம். இதை மாற்ற முடியாது.';

  @override
  String rolesCountOn(String count, String total) {
    return '$total-இல் $count இயக்கத்தில்';
  }

  @override
  String rolesPageTitle(String role) {
    return '$role செய்யக்கூடியவை';
  }

  @override
  String get rolesOnlyOwner => 'இவற்றை உரிமையாளர் மட்டுமே மாற்ற முடியும்.';

  @override
  String get rolesReset => 'தொடக்க நிலைக்கு மாற்று';

  @override
  String rolesResetAsk(String role) {
    return '$role-க்கான எல்லா ஸ்விட்சையும் தொடக்க நிலைக்கு மாற்றவா?';
  }

  @override
  String get permNotForYou =>
      'உங்கள் பங்கிற்கு இது அனுமதி இல்லை. உரிமையாளரிடம் கேளுங்கள்.';

  @override
  String get permGroupSales => 'விற்பனை & பில்';

  @override
  String get permGroupRepairs => 'பழுது';

  @override
  String get permGroupMobiles => 'மொபைல்கள்';

  @override
  String get permGroupStock => 'ஸ்டாக்';

  @override
  String get permGroupMoney => 'பணம்';

  @override
  String get permGroupStaff => 'பணியாளர்கள்';

  @override
  String get permGroupSettings => 'அமைப்புகள்';

  @override
  String get permBillMake => 'பில் போடலாம்';

  @override
  String get permBillMakeHelp => 'புதிய பில் போட்டு முடிக்கலாம்.';

  @override
  String get permBillDiscount => 'தள்ளுபடி தரலாம்';

  @override
  String get permBillDiscountHelp =>
      'பில் அல்லது ஒரு வரியில் பணம் குறைக்கலாம்.';

  @override
  String get permBillCancel => 'முடிந்த பில்லை ரத்து செய்யலாம்';

  @override
  String get permBillCancelHelp =>
      'பணம் திரும்பத் தரப்படும், போன்கள் ஸ்டாக்குக்குத் திரும்பும்.';

  @override
  String get permCollectDue => 'நிலுவைப் பணம் வசூலிக்கலாம்';

  @override
  String get permCollectDueHelp =>
      'பில் அல்லது பழுதில் இன்னும் தர வேண்டிய பணத்தை வாங்கலாம்.';

  @override
  String get permFinanceReceived => 'ஃபைனான்ஸ் பணம் வந்ததாகக் குறிக்கலாம்';

  @override
  String get permFinanceReceivedHelp =>
      'ஃபைனான்ஸ் நிறுவனம் தன் பங்கைக் கட்டியதாகச் சொல்லலாம்.';

  @override
  String get permWallet => 'வாலெட் பணம் சேர்க்க, செலவிட';

  @override
  String get permWalletHelp =>
      'வாடிக்கையாளர் பக்கத்தில் அவர் வாலெட்டில் பணம் சேர்க்கலாம் அல்லது எடுக்கலாம்.';

  @override
  String get permRepairTake => 'பழுது வேலை எடுத்து மாற்றலாம்';

  @override
  String get permRepairTakeHelp =>
      'பழுது வேலை போட்டு, நிலையை மாற்றி, திருப்பித் தரலாம்.';

  @override
  String get permRepairTechnician => 'வேலை யார் செய்வது என மாற்றலாம்';

  @override
  String get permRepairTechnicianHelp =>
      'பழுதுக்கு வேறு நபரையோ வெளி ஆளையோ தேர்வு செய்யலாம்.';

  @override
  String get permRepairBack => 'வேலையைப் பின்னுக்கு மாற்றலாம்';

  @override
  String get permRepairBackHelp => 'பழுதை முதல் படிக்குத் திரும்ப வைக்கலாம்.';

  @override
  String get permRepairCosts => 'திருப்பித் தந்த பின் செலவை மாற்றலாம்';

  @override
  String get permRepairCostsHelp =>
      'பழுதின் பாகம், கூலிச் செலவை எப்போதும் திருத்தலாம்.';

  @override
  String get permPhoneBuy => 'போன் வாங்கலாம்';

  @override
  String get permPhoneBuyHelp => 'வாடிக்கையாளரிடம் பழைய போன் வாங்கலாம்.';

  @override
  String get permPhonePrice => 'போனின் விற்பனை விலை வைக்கலாம்';

  @override
  String get permPhonePriceHelp =>
      'பழைய போன் என்ன விலைக்கு விற்கும் என முடிவு செய்யலாம்.';

  @override
  String get permSellersPay =>
      'விற்றவர்களுக்குத் தர வேண்டியதைப் பார்த்து கட்டலாம்';

  @override
  String get permSellersPayHelp =>
      'விற்றவர்களுக்குத் தர வேண்டியது, போன் பக்கத்திலிருந்து அவருக்குப் பணம் கட்டுவது.';

  @override
  String get permProductEdit => 'பொருள் சேர்க்க, மாற்ற';

  @override
  String get permProductEditHelp => 'பொருளைச் சேர்த்து விவரங்களை மாற்றலாம்.';

  @override
  String get permStockInCost => 'செலவுடன் ஸ்டாக் சேர்க்கலாம்';

  @override
  String get permStockInCostHelp =>
      'என்ன விலை, சப்ளையருக்கு எவ்வளவு கட்டியது என்பதுடன் ஸ்டாக் சேர்க்கலாம்.';

  @override
  String get permSuppliersHelp =>
      'சப்ளையர்களைத் திறக்கலாம்: வாங்கியதும் அவர்களுக்குத் தர வேண்டியதும்.';

  @override
  String get permDeleteRecords => 'பொருள், வாடிக்கையாளரை நீக்க அல்லது மறைக்க';

  @override
  String get permDeleteRecordsHelp =>
      'பொருளையோ வாடிக்கையாளரையோ பட்டியலிலிருந்து எடுக்கலாம்.';

  @override
  String get permImportContactsHelp =>
      'போன் தொடர்புகளிலிருந்து வாடிக்கையாளர்களைச் சேர்க்கலாம்.';

  @override
  String get permSeeCosts => 'அடக்க விலை, லாபம் பார்க்கலாம்';

  @override
  String get permSeeCostsHelp =>
      'கடை என்ன கொடுத்தது, என்ன சம்பாதிக்கிறது என்பதைக் காட்டும்.';

  @override
  String get permExpenseAdd => 'செலவு சேர்க்கலாம்';

  @override
  String get permExpenseAddHelp => 'செலவழித்த பணத்தை எழுதலாம்.';

  @override
  String get permExpenseEdit => 'செலவை மாற்ற அல்லது நீக்க';

  @override
  String get permExpenseEditHelp =>
      'சேமித்த பின் செலவை மாற்றலாம் அல்லது நீக்கலாம்.';

  @override
  String get permOutsideLabourHelp =>
      'வெளி ஆட்களைத் திறந்து அவர்களுக்குப் பணம் கட்டலாம்.';

  @override
  String get permReportsHelp =>
      'அறிக்கைகளைத் திறக்கலாம்: வசூல், லாபம், ஏற்றுமதி.';

  @override
  String get permHomeMoney => 'முகப்பில் பணம்';

  @override
  String get permHomeMoneyHelp =>
      'முகப்பிலும் உதவியாளரிலும் நிலுவைகள், காத்திருக்கும் பில்கள், கடை தர வேண்டியவை.';

  @override
  String get permAttendanceAll => 'எல்லோரின் வருகை';

  @override
  String get permAttendanceAllHelp =>
      'எல்லோரின் வருகையைப் பார்த்து, விடுப்பு குறித்து, பஞ்ச் சேர்க்கலாம்.';

  @override
  String get permSalary => 'சம்பளம் கொடுக்கலாம்';

  @override
  String get permSalaryHelp =>
      'சம்பளம் வைத்து, முன்பணம் தந்து, மாதச் சம்பளம் கொடுக்கலாம்.';

  @override
  String get permRatings => 'மதிப்பீடுகள், பரிசுகள்';

  @override
  String get permRatingsHelp =>
      'மதிப்பீடுகளைத் திறந்து பரிசுப் பணம் கொடுக்கலாம்.';

  @override
  String get permTasksGive => 'வேலைகள் கொடுக்கலாம்';

  @override
  String get permTasksGiveHelp => 'வேலைகளை எழுதி மற்றவர்களுக்குக் கொடுக்கலாம்.';

  @override
  String get permStaffManage => 'ஆட்களைச் சேர்க்க அல்லது நீக்க';

  @override
  String get permStaffManageHelp =>
      'பணியாளர்களைத் திறக்கலாம்: அழைக்க, நீக்க, பங்கை மாற்ற. ஒருவரை நிர்வாகி ஆக்க உரிமையாளர் அல்லது நிர்வாகி மட்டுமே முடியும்.';

  @override
  String get permSettingsHelp =>
      'அமைப்புகளைத் திறக்கலாம்: கடை விவரம், மொழி, தள்ளுபடி, புள்ளிகள், கார்டு கட்டணம், அச்சுப்பொறி.';

  @override
  String get permLabelsHelp =>
      'லேபிள்களைத் திறந்து ஸ்டிக்கர் மீண்டும் அச்சிடலாம்.';

  @override
  String repairReopenLater(String numbers) {
    return 'பழுது $numbers இன்னும் மீண்டும் திறக்கப்படவில்லை. ஆப் தானாக மீண்டும் முயலும்.';
  }

  @override
  String repairNotHandedBack(String numbers) {
    return 'பில் சேமிக்கப்பட்டது, ஆனால் பழுது $numbers திருப்பிக் கொடுத்ததாகக் குறிக்கப்படவில்லை. பழுதைத் திறந்து பார்க்கவும்.';
  }

  @override
  String get changeBackPickWay =>
      'மீதிப் பணத்திற்கு ரொக்கம் அல்லது UPI-ஐ தட்டவும்';

  @override
  String get enquiryCameIn => 'வந்த போன்';

  @override
  String enquiryCameInSticker(String number) {
    return 'ஸ்டிக்கர் $number · திறக்க தட்டவும்';
  }

  @override
  String get enquiryCameInOpen => 'திறக்க தட்டவும்';

  @override
  String repairImeiIsShopPhone(String phone) {
    return 'இந்த IMEI கடையின் சொந்த போன் ($phone). வாடிக்கையாளர் வேலையாகச் சேர்க்க வேண்டாம்: மொபைல்-இல் அதைத் திறந்து அங்கிருந்து பழுதுக்கு அனுப்பவும்.';
  }

  @override
  String saleScanRepairFound(String number) {
    return 'பழுது $number கிடைத்தது. அடுத்து அதன் சரிபார்ப்புகள்.';
  }

  @override
  String get supplierPhonesTitle =>
      'இவரிடம் வாங்கிய போன்கள், இன்னும் கொடுக்க வேண்டியது';

  @override
  String supplierPhonesPart(String amount) {
    return 'இதில் $amount போன்களுக்கு';
  }

  @override
  String get customersInBook => 'பட்டியலில் உள்ள வாடிக்கையாளர்கள்';

  @override
  String removeOpenRepairs(String count) {
    return 'இவர் பெயரில் இன்னும் உள்ள பழுதுகள்: $count. ஒவ்வொன்றையும் பழுது பக்கத்தில் வேறு ஒருவருக்குக் கொடுங்கள்.';
  }

  @override
  String rewardSumsUnknown(String earned) {
    return 'மதிப்பீடுகளால் $earned ஈட்டினார். கொடுத்தது, இன்னும் கொடுக்க வேண்டியது: –';
  }

  @override
  String salRewardPaidMonth(String amount) {
    return 'இந்த மாதம் கொடுத்த மதிப்பீட்டு வெகுமதி: $amount. இது மேலே உள்ள சம்பளத்திலிருந்து தனியாகக் கொடுக்கப்பட்டது.';
  }

  @override
  String get saleResumed => 'முடிக்காத பில்லிலிருந்து தொடர்கிறது';

  @override
  String get homeSalesCounts =>
      'இன்று போட்ட எல்லா பில்களும், பணம் வந்ததோ இல்லையோ';

  @override
  String get reportTakingsCounts =>
      'போட்ட பில்கள், பணம் வந்ததோ இல்லையோ. பழுது வேலைகள் சர்வீஸ் வருமானத்தில் உள்ளன.';

  @override
  String get cashBookCounts =>
      'உண்மையில் வந்த, போன பணம் மட்டும், அது நடந்த நாளில்';

  @override
  String get pickFinanceCompany => 'ஃபைனான்ஸ் நிறுவனத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String shopStillOwes(String name, String amount) {
    return '$name அவர்களுக்கு இன்னும் $amount தர வேண்டும்';
  }

  @override
  String shopStillOwesThem(String amount) {
    return 'அவர்களுக்கு இன்னும் $amount தர வேண்டும்';
  }

  @override
  String splitStaysDue(String amount) {
    return '$amount நிலுவையாக இருக்கும்.';
  }

  @override
  String splitStillToPay(String amount) {
    return '$amount இன்னும் கொடுக்க வேண்டும்.';
  }

  @override
  String get handOverVisitReadyOne => 'இந்த வருகையின் இன்னும் 1 போன் தயார்.';

  @override
  String handOverVisitReady(String count) {
    return 'இந்த வருகையின் இன்னும் $count போன்கள் தயார்.';
  }

  @override
  String get handOverVisitAddIt => 'அதையும் பில்லில் சேர்';

  @override
  String get handOverVisitAddThem => 'அவற்றையும் பில்லில் சேர்';

  @override
  String get walletCreditHowCame => 'எப்படி வந்தது?';

  @override
  String get walletCreditFree => 'இலவசம், பணம் இல்லை';

  @override
  String get cashSourceWalletIn => 'வாலெட்டில் செலுத்தியது';

  @override
  String repairOtherCustomer(String owner, String bill) {
    return 'இந்தப் பழுது $owner உடையது. $bill பில்லில் சேர்க்கவா?';
  }

  @override
  String get repairOtherCustomerYes => 'ஆம், சேர்';

  @override
  String get handOverReadyFirst => 'முதலில் விலையுடன் தயார் எனக் குறிக்கவும்';

  @override
  String get othersFine => 'மற்றவை சரி';

  @override
  String splitAllPaid(String amount) {
    return 'மொத்தம் $amount. விற்றவருக்குக் கொடுக்க மீதி இல்லை.';
  }

  @override
  String get sellerMoreHint => 'மற்றொரு எண், முகவரி';

  @override
  String get lockMayStayEmpty => 'விற்பவர் சொல்லாவிட்டால் காலியாக விடலாம்';

  @override
  String get codeNotTyped => 'இன்னும் தட்டச்சு செய்யவில்லை';

  @override
  String get idDetailsFix => 'தவறான எழுத்தை இங்கே திருத்தவும்';

  @override
  String get usualPayTitle => 'வழக்கமான பணம் செலுத்தும் முறை';

  @override
  String get usualPayEachTime => 'ஒவ்வொரு முறையும் தேர்வு செய்';

  @override
  String get lineSetUsualPay => 'ஒவ்வொரு பணப் பெட்டியும் இதிலேயே தொடங்கும்';

  @override
  String get usualPayNote =>
      'யார் வேண்டுமானாலும் வேறு முறையைத் தட்டலாம். பிரித்து, ஃபைனான்ஸ் ஒருபோதும் தானாகத் தேர்வாகாது.';

  @override
  String get usualPayMore =>
      'தொகைப் பெட்டிகள் இன்னும் காலியாகவே தொடங்கும். கிரெடிட் கார்டு என்றால் கிரெடிட் கார்டில் செலுத்தியது. செலுத்தாத பணம் முன்பு போலவே பாக்கியாக இருக்கும்.';

  @override
  String get priceTooLowAskOwner =>
      'இந்த விலை மிகக் குறைவு. உரிமையாளரிடம் கேளுங்கள்.';

  @override
  String get imeiScanOneRead => 'IMEI 1 கிடைத்தது. இப்போது IMEI 2';

  @override
  String get photoNext => 'அடுத்த படம்';

  @override
  String readAllPoints(int count) {
    return '$count வரிகளையும் படிக்கவும்';
  }

  @override
  String get extraIdWhich => 'எந்த அடையாள அட்டை?';

  @override
  String get photoAdded => 'படம் சேர்க்கப்பட்டது';

  @override
  String get photoMissing => 'இன்னும் படம் இல்லை';

  @override
  String faultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பழுதுகள் உள்ளன',
      one: '$count பழுது உள்ளது',
    );
    return '$_temp0';
  }

  @override
  String get gradeMeansA => 'எல்லாம் வேலை செய்கிறது';

  @override
  String get gradeMeansB => '1 முதல் 3 வேலை செய்யவில்லை';

  @override
  String get gradeMeansC =>
      '4 அல்லது அதற்கு மேல் வேலை செய்யவில்லை, அல்லது திரை மாற்றப்பட்டது';

  @override
  String get gradeMeansD => 'சேதம், வளைவு அல்லது iCloud பூட்டு';

  @override
  String get customerIdLine => 'அடையாள அட்டை';

  @override
  String get lossWord => 'நஷ்டம்';

  @override
  String get profitWord => 'லாபம்';

  @override
  String get lastFewThings => 'கடைசியாகச் சில விவரங்கள்';

  @override
  String get findOrAddSupplier => 'சப்ளையரைத் தேடு அல்லது சேர்';

  @override
  String get imeiCheckDigit =>
      'கடைசி இலக்கம் பொருந்தவில்லை. எண்ணைச் சரிபாருங்கள்.';

  @override
  String get exchangeAdd => 'பழைய போனை மாற்று';

  @override
  String exchangeNamed(String phone) {
    return 'மாற்று: $phone';
  }

  @override
  String get exchangeRemove => 'பழைய போனை நீக்கு';

  @override
  String get exchangeCustomerPays => 'வாடிக்கையாளர் செலுத்துவது';

  @override
  String exchangeExtraHow(String amount) {
    return '$amount வாடிக்கையாளருக்குத் தர வேண்டும். எப்படி?';
  }

  @override
  String exchangeTakenOff(String phone) {
    return '$phone இந்த பில்லில் இருந்து நீக்கப்பட்டது. அது மொபைல்களில் இருக்கும், இன்னும் பணம் தரவில்லை.';
  }

  @override
  String get exchangeOffBill => 'அவர்களின் பில்லில் கழிக்கப்படும்';

  @override
  String get exchangeWhich => 'எந்த போனைத் தருகிறார்கள்?';

  @override
  String get exchangeAnother => 'வேறு போனைச் சேர்';

  @override
  String exchangeOldPhone(String phone) {
    return 'அவர்களின் பழைய போன்: $phone';
  }

  @override
  String get exchangeGiveBack => 'திருப்பிக் கொடு';

  @override
  String get exchangeKeep => 'கடை வைத்துக்கொள்ளும்';

  @override
  String exchangeKeepOwes(String amount) {
    return 'அப்போது கடை அதற்கு $amount தர வேண்டும்.';
  }

  @override
  String exchangeBackTakes(String amount) {
    return 'அவர்கள் $amount திருப்பித் தர வேண்டும்.';
  }

  @override
  String get exchangePickCancel =>
      'பழைய போனை என்ன செய்வது என்பதைத் தேர்ந்தெடுக்கவும்';

  @override
  String exchangeWalletShort(String amount) {
    return '$amount அவர்களின் வாலட்டில் இருந்து திரும்ப எடுக்க முடியவில்லை: பயன்படுத்திவிட்டார்கள்.';
  }

  @override
  String get exchangePaidPart => 'மாற்றாகத் தந்த பழைய போன்';

  @override
  String get exchangeOpenPhone => 'பழைய போனைத் திற';

  @override
  String get exchangeStateBack => 'திருப்பிக் கொடுத்தது';

  @override
  String get exchangeReport => 'பழைய போன்களால் செலுத்தியது';

  @override
  String get payNote => 'பணம் பற்றிய குறிப்பு';

  @override
  String get settingsBuzz => 'ஒவ்வொரு தட்டலுக்கும் அதிர்வு';

  @override
  String get settingsBuzzHelp =>
      'பட்டனைத் தட்டும்போது லேசான அதிர்வும், அடுத்த பக்கம் திறக்கும்போது சற்று அழுத்தமான அதிர்வும் வரும். எதுவும் உணரவில்லை என்றால், இந்த போனின் அமைப்புகளில் தொடு அதிர்வை இயக்கவும்.';

  @override
  String get formMoreSaves => 'சேமிக்கும் வேறு வழிகள்';

  @override
  String get formSaveNoPrint => 'அச்சிடாமல் சேமி';

  @override
  String get rawBoughtFrom => 'எந்த சப்ளையரிடம் வாங்கியது?';

  @override
  String get rawAddAnother => 'இன்னொரு சப்ளையரைச் சேர்';

  @override
  String get rawDoneAnother => 'முடிந்தது, இன்னொன்று சேர்';

  @override
  String get rawPickSupplier => 'சப்ளையரைத் தேர்ந்தெடுக்கவும்';

  @override
  String get rawFromHelp =>
      'மூலப்பொருள் எங்கிருந்து வந்தது, விலை என்ன என்பதை மட்டும் நினைவில் வைக்கும். கடை அவர்களுக்குத் தர வேண்டிய தொகையில் எதுவும் சேராது.';

  @override
  String get supplierRawTitle => 'பழுதுபார்ப்புக்கான மூலப்பொருள்';

  @override
  String supplierRawTotal(String amount) {
    return 'மொத்தம்: $amount';
  }

  @override
  String get supplierRawFailed =>
      'பழைய பழுதுபார்ப்புகளைப் படிக்க முடியவில்லை. இந்த போனில் உள்ளவை மட்டும் காட்டப்படுகின்றன.';

  @override
  String waStatusLink(String link) {
    return 'எப்போது வேண்டுமானாலும் நிலையைப் பார்க்க: $link';
  }

  @override
  String get afterSaveWhatsAppLink => 'நிலை இணைப்புடன் WhatsApp';

  @override
  String get sendStatusLink => 'நிலை இணைப்பை அனுப்பு';

  @override
  String get statusPageNotUp =>
      'நிலைப் பக்கம் இன்னும் அமைக்கப்படவில்லை, அதனால் எதுவும் அனுப்பப்படவில்லை.';

  @override
  String get statusPageOffline =>
      'இணையம் இல்லை, அதனால் இணைப்பு அனுப்பப்படவில்லை. மீண்டும் முயலவும்.';

  @override
  String get statusNoWhatsApp =>
      'இந்த பழுதுபார்ப்பில் WhatsApp எண் இல்லை, அதனால் செய்தி நகலெடுக்கப்பட்டது.';

  @override
  String get callNumbers => 'அழைப்பு எண்கள்';

  @override
  String get lineSetCallNumbers =>
      'நிலைப் பக்கத்திலிருந்து வாடிக்கையாளர் யாரை அழைப்பார்';

  @override
  String get callNumbersHelp =>
      'வாடிக்கையாளரின் நிலைப் பக்கத்தில் அழைப்பு பட்டன் உள்ளது. அது பழுதுபார்ப்பில் உள்ள டெக்னீஷியனை அழைக்கும். வெளி வேலை, யாரும் தேர்ந்தெடுக்கப்படாதபோது, அல்லது டெக்னீஷியனுக்கு இங்கே எண் இல்லாதபோது உரிமையாளரை அழைக்கும்.';

  @override
  String get callOwner => 'உரிமையாளர்';

  @override
  String get callOwnerNone => 'எண் இல்லை: கடையின் எண் அழைக்கப்படும்';

  @override
  String get callStaffNone => 'எண் இல்லை: உரிமையாளர் அழைக்கப்படுவார்';

  @override
  String get callStaffTitle => 'டெக்னீஷியன்கள்';

  @override
  String callNumberOf(String name) {
    return '$name எண்';
  }

  @override
  String get callNumberSaved => 'எண் சேமிக்கப்பட்டது';

  @override
  String get scanLookingUp => 'தேடுகிறது…';

  @override
  String payMoreThanBill(String amount) {
    return 'பில்லை விட $amount அதிகம். தொகை சரியா?';
  }

  @override
  String thankYouSaleOwed(
    String shop,
    String invoice,
    String amount,
    String owed,
  ) {
    return '$shop-இல் வாங்கியதற்கு நன்றி! பில் $invoice: $amount. இன்னும் செலுத்த வேண்டியது: $owed. எப்போதும் உதவத் தயார்.';
  }

  @override
  String get goToHome => 'முகப்புக்குச் செல்';

  @override
  String get partUndoFailed =>
      'திரும்பப் பெற முடியவில்லை. மேலும் > பாகத்தை நீக்கு மூலம் எடுக்கவும்.';

  @override
  String get repairOnKeptBill => 'வைத்த பில்லில் உள்ளது, இன்னும் முடியவில்லை';

  @override
  String get searchTitle => 'தேடல்';

  @override
  String get pickHowBack =>
      'பணம் எப்படித் திருப்பித் தரப்பட்டது என்பதைத் தேர்ந்தெடுக்கவும்';

  @override
  String get priceWhy => 'விலை ஏன் மாறியது';

  @override
  String get priceWhyHelp =>
      'இந்த விலை நீங்கள் சொன்ன மதிப்பீடு அல்ல. இங்கே எழுதுவது வாடிக்கையாளருக்குச் செல்லும்: வாட்ஸ்அப் செய்தியிலும் அவர்களின் பழுது பக்கத்திலும். காலியாக விட்டால் எதுவும் சொல்லப்படாது.';

  @override
  String waPriceChanged(String was, String now, String why) {
    return 'விலை ₹$was இலிருந்து ₹$now ஆக மாறியுள்ளது: $why';
  }

  @override
  String waPhoneCameIn(
    String name,
    String shop,
    String asked,
    String phone,
    String price,
  ) {
    return 'வணக்கம் $name, $shop இலிருந்து. நீங்கள் $asked கேட்டிருந்தீர்கள். $phone வந்துள்ளது, விலை $price. பார்க்க விரும்புகிறீர்களா?';
  }

  @override
  String waPhoneCameInNoPrice(
    String name,
    String shop,
    String asked,
    String phone,
  ) {
    return 'வணக்கம் $name, $shop இலிருந்து. நீங்கள் $asked கேட்டிருந்தீர்கள். $phone வந்துள்ளது. பார்க்க விரும்புகிறீர்களா?';
  }

  @override
  String get moreForJob => 'இந்த வேலை';

  @override
  String get moreForMoney => 'பணமும் பாகங்களும்';

  @override
  String get moreForPrint => 'அச்சிடு';

  @override
  String get moreTilePart => 'பாகம் எடு';

  @override
  String get moreTileSticker => 'ஸ்டிக்கர்';

  @override
  String get periodMonthShort => 'மாதம்';

  @override
  String get periodDatesShort => 'தேதிகள்';

  @override
  String get reportShareShort => 'பகிர்';

  @override
  String get reportTabSummary => 'சுருக்கம்';

  @override
  String get reportTabOwed => 'நிலுவை';

  @override
  String get reportOwedToYou => 'உங்களுக்கு வர வேண்டியது';

  @override
  String get reportYouOwe => 'நீங்கள் தர வேண்டியது';

  @override
  String get reportOpenExpenses => 'செலவுகளைத் திற';

  @override
  String get reportPhonesSoldTitle => 'விற்ற பழைய போன்கள்';

  @override
  String get reportCostLabel => 'ஆன செலவு';

  @override
  String get attPlaceTitle => 'ஊழியர்கள் பதிவு செய்ய';

  @override
  String attPlaceBoth(String m) {
    return 'கடை Wi-Fi-ல், அல்லது $m மீ-க்குள்';
  }

  @override
  String get attPlaceWifi => 'கடை Wi-Fi-ல் இருக்கும்போது';

  @override
  String attPlaceSpot(String m) {
    return 'கடையிலிருந்து $m மீ-க்குள்';
  }

  @override
  String get attPlaceNone =>
      'இன்னும் முடியாது. கடை Wi-Fi அல்லது இடத்தைச் சேமிக்கவும்.';

  @override
  String get attWifiTitle => 'கடை Wi-Fi';

  @override
  String get attWifiHelp =>
      'கடை Wi-Fi-ல் இருப்பவர், கடைக்குள் இடம் சரியாகக் கிடைக்காவிட்டாலும் பதிவு செய்யலாம். பெயரை மட்டும் அல்ல, உங்கள் ரவுட்டரையே ஆப் அறியும். அதனால் அதே பெயரில் உள்ள ஹாட்ஸ்பாட் வேலை செய்யாது.\n\nஇரண்டு ரவுட்டர் இருந்தால், ஒவ்வொன்றின் அருகிலும் நின்று இரண்டையும் சேமிக்கவும்.\n\nLocation ஆனில் இருந்தால் மட்டுமே Android ஆப்பிற்கு Wi-Fi-ஐச் சொல்லும். அதனால் அது ஆனில் இருக்க வேண்டும்.';

  @override
  String get attWifiUse => 'இப்போது உள்ள Wi-Fi-ஐ பயன்படுத்து';

  @override
  String get attWifiMissing => 'இன்னும் Wi-Fi சேமிக்கவில்லை';

  @override
  String attWifiSaved(String name) {
    return 'சேமிக்கப்பட்டது: $name';
  }

  @override
  String attWifiHave(String name) {
    return '$name ஏற்கனவே சேமிக்கப்பட்டுள்ளது';
  }

  @override
  String attWifiRemove(String name) {
    return '$name-ஐ நீக்கு';
  }

  @override
  String get attWifiNotRead =>
      'Wi-Fi பெயரைப் படிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get attSpotHere => 'இப்போது கடையில் இருக்கிறேன்';

  @override
  String get attReasonWifi => 'கடை Wi-Fi-ல் இல்லை';

  @override
  String get wifiHelpTitle => 'கடை Wi-Fi-ல் இல்லை';

  @override
  String wifiHelpBody(String name) {
    return 'இந்த போனை $name-உடன் இணைத்துவிட்டு, திரும்பி வந்து பதிவு செய்யவும்.';
  }

  @override
  String get wifiOpenSettings => 'Wi-Fi அமைப்பைத் திற';

  @override
  String get punchGapPlace => 'கடை Wi-Fi அல்லது இடம் அமைக்கப்படவில்லை';

  @override
  String get attRowLate => 'தாமதம்';

  @override
  String get attRowOff => 'விடுமுறை நாட்கள்';

  @override
  String get attRowPay => 'சம்பளம்';

  @override
  String get attWifiNotOn => 'இந்த போன் Wi-Fi-ல் இல்லை';

  @override
  String get attOpenSettings => 'அமைப்பைத் திற';

  @override
  String get setTileLists => 'பட்டியல்கள்';

  @override
  String get setTileCustomers => 'வாடிக்கையாளர்கள்';

  @override
  String get setTileApp => 'ஆப்';

  @override
  String setTileListsN(String n) {
    return '$n பட்டியல்கள்';
  }

  @override
  String setTileWarranty(String days) {
    return 'உத்தரவாதம்: $days';
  }

  @override
  String get setTileCustomersSub => 'இணைப்பு, அழைப்பு, பதில்';

  @override
  String setTileBuild(String n) {
    return 'பில்ட் $n';
  }

  @override
  String get setTileWifi => 'கடை Wi-Fi';

  @override
  String searchTry(String a, String b) {
    return '\"$a\" அல்லது \"$b\" என்று தேடுங்கள்';
  }

  @override
  String get searchTrySet1 => 'உத்தரவாதம்';

  @override
  String get searchTrySet2 => 'அச்சுப்பொறி';

  @override
  String get searchTryMore1 => 'செலவுகள்';

  @override
  String get searchTryMore2 => 'அறிக்கைகள்';

  @override
  String get moreGroupMoneyStock => 'பணம், ஸ்டாக்';

  @override
  String get moreGroupPeopleWork => 'நபர்கள், வேலை';

  @override
  String moreTileDue(String amount) {
    return '$amount வர வேண்டும்';
  }

  @override
  String get moreTileDueNone => 'பாக்கி இல்லை';

  @override
  String moreTileToday(String amount) {
    return 'இன்று $amount';
  }

  @override
  String get moreTileSettings => 'கடை, பணம், அச்சு';

  @override
  String get voiceTitle => 'குரல் அறிவிப்புகள்';

  @override
  String get voiceHear => 'நீங்கள் கேட்பது';

  @override
  String get voicePlay => 'கேட்டுப் பாருங்கள்';

  @override
  String get voiceNewJobs => 'புதிய வேலைகள்';

  @override
  String get voiceDueReminders => 'டெலிவரி நினைவூட்டல்கள்';

  @override
  String get voiceBefore => 'எவ்வளவு முன்பு சொல்ல';

  @override
  String voiceMinutes(String n) {
    return '$n நிமி';
  }

  @override
  String get voiceSpeed => 'வேகம்';

  @override
  String get voiceSlow => 'மெதுவாக';

  @override
  String get voiceNormal => 'சாதாரணம்';

  @override
  String get voiceFast => 'வேகமாக';

  @override
  String voiceJob(String number) {
    return 'வேலை $number';
  }

  @override
  String voiceNewJob(String number) {
    return 'புதிய வேலை $number';
  }

  @override
  String voiceDueIn(String n) {
    return 'இன்னும் $n நிமிடத்தில் டெலிவரி';
  }

  @override
  String get voiceDueInOne => 'இன்னும் 1 நிமிடத்தில் டெலிவரி';

  @override
  String voiceMissing(String language) {
    return 'இந்த போனில் $language குரல் இன்னும் இல்லை. அதைப் பெற்று மீண்டும் கேளுங்கள்.';
  }

  @override
  String get voiceFailed =>
      'இந்த போனால் சொல்ல முடியவில்லை. அதன் குரலைப் பாருங்கள்.';

  @override
  String get voiceGet => 'குரலைப் பெறுங்கள்';

  @override
  String get voiceLine =>
      'புதிய வேலைகளையும் விரைவில் தர வேண்டியவற்றையும் இந்த போன் சத்தமாகச் சொல்லும்.';

  @override
  String get voiceHelp =>
      'இந்த போனில் மட்டும், ஆப் திறந்திருக்கும்போது மட்டும். போனின் ஒலியைக் கூட்டுங்கள். புதிய வேலைகள் என்பது வேறொருவர் எடுத்த அல்லது உங்களுக்குக் கொடுத்த பழுதுகள். டெலிவரி நினைவூட்டல்கள் உங்கள் வேலைகளுக்கு; உரிமையாளருக்கு, யாருக்கும் கொடுக்காத வேலைகளுக்கும். இது போனின் சொந்தக் குரலைப் பயன்படுத்துகிறது; தமிழ் அல்லது இந்திக்கு அந்தக் குரல் போனில் வேண்டும்.';

  @override
  String get alarmTitle => 'பழுது அலாரம்';

  @override
  String get alarmMinutesLeft => 'நிமிடங்கள் உள்ளன';

  @override
  String get alarmHoursLeft => 'மணி நேரம் உள்ளது';

  @override
  String get alarmNow => 'இப்போது';

  @override
  String get alarmNowDue => 'தர வேண்டிய நேரம்';

  @override
  String get alarmMinutesLate => 'நிமிடங்கள் தாமதம்';

  @override
  String get alarmHoursLate => 'மணி நேரம் தாமதம்';

  @override
  String get alarmDaysLate => 'நாட்கள் தாமதம்';

  @override
  String get alarmJobsLate => 'வேலைகள் தாமதம்';

  @override
  String alarmLateCount(String n) {
    return '$n வேலைகள் தாமதம்';
  }

  @override
  String alarmJobDue(String number, String when) {
    return '$number · $when';
  }

  @override
  String alarmDueAt(String device, String time) {
    return '$device: $time மணிக்கு தர வேண்டும்';
  }

  @override
  String get alarmItIsReady => 'தயாராகிவிட்டது';

  @override
  String get alarmTenMinutes => '10 நிமிடம்';

  @override
  String get alarmCallCustomer => 'அழை';

  @override
  String get alarmStop => 'ஒலியை நிறுத்து';

  @override
  String get alarmSeeThem => 'அவற்றைப் பார்';

  @override
  String get alarmAgainSet => '10 நிமிடத்தில் மீண்டும் ஒலிக்கும்';

  @override
  String get alarmAgainFail =>
      'போனால் அமைக்க முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get alarmDone => 'இந்த அலாரத்துக்கு இனி வேலை இல்லை.';

  @override
  String get notifFullOn => 'பூட்டிய போனில் அலாரம் முழுத் திரையில் வரும்';

  @override
  String get notifFullOff => 'அலாரம் முழுத் திரையில் வர போன் அனுமதிக்கவில்லை';

  @override
  String get notifFullButton => 'முழுத் திரையை அனுமதி';

  @override
  String dtlPhotoCount(String n) {
    return '$n படங்கள்';
  }

  @override
  String get dtlImeiCopied => 'IMEI நகலெடுக்கப்பட்டது';

  @override
  String get dtlCopyImei => 'IMEI ஐ நகலெடு';

  @override
  String get stockKeptLong => 'நீண்ட நாள்';

  @override
  String get afterTitle => 'சேமித்த பிறகு';

  @override
  String get afterTabRepair => 'ரிப்பேர்';

  @override
  String get afterTabBill => 'பில்';

  @override
  String get afterTabBought => 'வாங்கிய போன்';

  @override
  String get afterTabBack => 'திருப்பிக் கொடுத்தது';

  @override
  String get afterAsk => 'என்னைக் கேள்';

  @override
  String get afterAuto => 'தானாகவே';

  @override
  String get afterOn => 'ஆன்';

  @override
  String get afterLink => 'மெசேஜில் நிலை லிங்க்';

  @override
  String get afterTerms => 'மெசேஜில் ரிப்பேர் விதிமுறைகள்';

  @override
  String get afterLabel => 'லேபிள் பிரிண்ட்';

  @override
  String get afterSeller => 'விற்றவருக்கு WhatsApp';

  @override
  String get afterLine => 'சேமித்ததும் ஆப் என்ன செய்யும்';

  @override
  String get afterHelp =>
      'ஆஃப்: சேமித்த பிறகு அதற்கான பட்டன் இருக்காது. அந்த ரிப்பேர், பில் அல்லது போனின் பக்கத்தில் இருந்து செய்யலாம்.\n\nஎன்னைக் கேள்: சேமித்த பிறகு அதற்கான பட்டன் வரும்.\n\nதானாகவே: தட்டாமலே தொடங்கும். பேப்பர் என்றால் போனின் பிரிண்ட் பக்கம் திறக்கும். WhatsApp மெசேஜ் தயாராகத் திறக்கும், அனுப்பு பட்டனை நீங்கள் தட்ட வேண்டும்: ஆப் தானாக அனுப்ப WhatsApp அனுமதிக்காது.\n\nதிருப்பிக் கொடுத்த ரிப்பேரின் பில் \"திருப்பிக் கொடுத்தது\" சொல்வதுபோல் பிரிண்ட் ஆகும். மற்ற பில்கள் \"பில்\" சொல்வதுபோல்.\n\nகடையின் எல்லா போன்களுக்கும் இது பொருந்தும்.';

  @override
  String get afterPrintPaper => 'உறுதிமொழிப் படிவம் பிரிண்ட் செய்யவா?';

  @override
  String get voiceGettingReady => 'குரல் தயாராகிறது…';

  @override
  String get voicePlaying => 'ஒலிக்கிறது';

  @override
  String get dtlCopyNumber => 'எண்ணை நகலெடு';

  @override
  String get dtlNumberCopied => 'எண் நகலெடுக்கப்பட்டது';

  @override
  String get stkTestPrint => 'சோதனை அச்சு';

  @override
  String get stkSizeTab => 'அளவு';

  @override
  String get taskThisWeek => 'இந்த வாரம்';

  @override
  String get taskAllDone => 'எல்லாம் முடிந்தது';

  @override
  String supplierBuys(String n) {
    return 'கொள்முதல்கள்: $n';
  }

  @override
  String customersCountLine(String n) {
    return 'பட்டியலில் $n';
  }

  @override
  String get dueOver30 => '30 நாட்களுக்கு மேல்';

  @override
  String get due8to30 => '8 முதல் 30 நாட்கள்';

  @override
  String get dueUpTo7 => '7 நாட்கள் வரை';

  @override
  String get customersNoName => 'பெயர் இல்லை';

  @override
  String outsidePeopleCount(int n) {
    return '$n பேர்';
  }

  @override
  String enquiriesNotWon(String count) {
    return 'வெற்றி இல்லை $count';
  }

  @override
  String get enquiryNoDate => 'தேதி இல்லை';

  @override
  String get staffJobsWord => 'முடியாத ரிப்பேர்கள்';

  @override
  String get staffRewardWord => 'தர வேண்டிய பரிசு';

  @override
  String get ratingsSaidTitle => 'அவர்கள் சொன்னது';

  @override
  String labelsPrintedCount(String count) {
    return '$count அச்சிடப்பட்டது';
  }

  @override
  String get labelsPrintedTitle => 'அச்சிட்டவை';

  @override
  String get attInShopNow => 'இப்போது கடையில்';

  @override
  String attCountOf(String some, String all) {
    return '$all இல் $some';
  }

  @override
  String get attPayDueTitle => 'இந்த மாத சம்பள பாக்கி';

  @override
  String get attAllPayslips => 'எல்லா சம்பள சீட்டுகள்';

  @override
  String get attStillIn => 'இன்னும் உள்ளார்';

  @override
  String get importPhoneTile => 'போன் தொடர்புகள்';

  @override
  String get importPhoneTileLine => 'இந்த போனில் இருந்து';

  @override
  String get importFileTile => 'கோப்பில் இருந்து';

  @override
  String get importFileTileLine => 'CSV அல்லது VCF';

  @override
  String get importOrPasteList => 'அல்லது பட்டியலை ஒட்டவும்';

  @override
  String get setWarEvery => 'ஒவ்வொரு பழுதுக்கும்';

  @override
  String get setWebOpens => 'உங்கள் வாடிக்கையாளர்கள் திறப்பது';

  @override
  String get setRulesHead => 'விதிகள்';

  @override
  String get setEveryMorning => 'தினமும் காலை';

  @override
  String get setTestHead => 'சோதித்துப் பாருங்கள்';

  @override
  String setCallHave(String n, String all) {
    return '$all பேரில் $n பேருக்கு எண் உள்ளது';
  }

  @override
  String setMemoryLine(String ram, String rom) {
    return '$ram RAM · $rom சேமிப்பு';
  }

  @override
  String get newsTitle => 'புதியவை';

  @override
  String newsUpdated(String day) {
    return 'புதுப்பித்தது · $day';
  }

  @override
  String get newsRow => 'கடைசி அப்டேட்டில் வந்தவை';

  @override
  String get newsSizeT => 'ஒரே எழுத்து அளவு';

  @override
  String get newsSizeS => 'எல்லா பக்கங்களிலும் ஒன்று போல';

  @override
  String get newsPayT => 'பணம், UPI, கார்டில் ஐகான்';

  @override
  String get newsPayS => 'கீழே உள்ள குறிப்பிலும்';

  @override
  String get newsPhotoT => 'Google படங்கள்';

  @override
  String get newsPhotoS => 'எழுத்துக்குப் பதில் உங்கள் குழு';

  @override
  String get newsSetT => 'புதிய அமைப்பு பக்கங்கள்';

  @override
  String get newsSetS => 'படிக்க எளிது';

  @override
  String fitsModels(String models) {
    return '$models பொருந்தும்';
  }

  @override
  String get newsFitsT => 'ஒரு பொருள் எந்த போன்களுக்குப் பொருந்தும்';

  @override
  String get newsFitsS => 'இப்போது ஒவ்வொரு பொருள் அட்டையிலும் தெரியும்.';

  @override
  String get newsFindT => 'பொருட்களைத் தேடுவது எளிது';

  @override
  String get newsFindS =>
      '\"sam a12\", \"rlm 5\" அல்லது தவறான எழுத்தும் போதும்.';

  @override
  String get chatOpen => 'எதையும் கேளுங்கள், சொல்லுங்கள்';

  @override
  String get chatHello =>
      'என்ன வந்தது என்று சொல்லுங்கள், அல்லது கடை பற்றி எதையும் கேளுங்கள்.';

  @override
  String get chatBuy => 'போன் வாங்கு';

  @override
  String get chatPhonesToday => 'இன்று வந்த மொபைல்கள்';

  @override
  String get chatRepairsToday => 'இன்றைய ரிப்பேர்கள்';

  @override
  String get chatFind => 'மொபைல் தேடு';

  @override
  String get chatHelp =>
      'ஒருவரிடம் சொல்வது போல் சொல்லுங்க: \"Samsung A12 வருது, 4GB 64GB, black\", \"Redmi Note 12 display broken, 1500\", \"tea 60 cash\". இல்லாததை நான் கேட்பேன், படிவத்தின் அதே விதிகளோடு இங்கேயே சேமிப்பேன். மாற்ற \"change the IMEI\" என்று சொல்லுங்க. கடைசி பதிலை எடுக்க \"undo\", நிறுத்த \"cancel\".\n\n\"how much did we sell today?\", \"who owes money?\", \"how many mobiles in stock?\" என்று கேளுங்க. தேட \"find iPhone 13\", பக்கம் திறக்க \"open customers\".\n\nஎதுவும் வெளி சேவைக்கு அனுப்பப்படாது.';

  @override
  String get chatNotClear => 'அது புரியவில்லை.';

  @override
  String get chatNotKnown => 'அது புரியவில்லை. இவற்றைச் செய்ய முடியும்:';

  @override
  String get chatGotIt => 'சரி.';

  @override
  String chatWas(String old) {
    return 'முன்பு $old';
  }

  @override
  String chatChange(String what) {
    return '$what மாற்று';
  }

  @override
  String chatQAny(String what) {
    return '$what என்ன?';
  }

  @override
  String get chatQBrand => 'எந்த பிராண்ட்?';

  @override
  String get chatQModel => 'எந்த மாடல்?';

  @override
  String get chatQRam => 'RAM எவ்வளவு?';

  @override
  String get chatQRom => 'ஸ்டோரேஜ் எவ்வளவு?';

  @override
  String get chatQWorks => 'ஆன் ஆகி வேலை செய்கிறதா?';

  @override
  String get chatQColour => 'என்ன நிறம்?';

  @override
  String get chatQImei => 'IMEI ஸ்கேன் செய்யுங்கள், அல்லது டைப் செய்யுங்கள்.';

  @override
  String get chatQSerial => 'சீரியல் எண்ணை ஸ்கேன் அல்லது டைப் செய்யுங்கள்.';

  @override
  String get chatQBattery => 'பேட்டரி ஹெல்த் எத்தனை %?';

  @override
  String get chatQWarranty => 'வாரண்டி இன்னும் எத்தனை மாதம்?';

  @override
  String get chatQPhotos => 'இப்போது மொபைலின் படங்கள். முன்பக்கம் கட்டாயம்.';

  @override
  String get chatQPrice => 'எவ்வளவுக்கு வாங்குகிறீர்கள்?';

  @override
  String get chatQPaid => 'இப்போது எவ்வளவு கொடுத்தீர்கள்?';

  @override
  String get chatQMethod => 'எப்படிக் கொடுத்தீர்கள்?';

  @override
  String get chatQSell => 'எவ்வளவுக்கு விற்பீர்கள்?';

  @override
  String get chatQSellerPhone => 'யார் விற்கிறார்கள்? அவர்களின் மொபைல் எண்.';

  @override
  String get chatQSellerName => 'அவர்களின் பெயர்?';

  @override
  String get chatQId => 'அவர்களின் ID எண்?';

  @override
  String get chatQSellerPhoto => 'விற்பவரைப் படம் எடுங்கள்.';

  @override
  String get chatQIdPhotos => 'இப்போது அவர்களின் ID கார்டு, இரண்டு பக்கமும்.';

  @override
  String get chatQBench => 'இதை ரிப்பேருக்கும் அனுப்பவா?';

  @override
  String chatSoldFor(String amount) {
    return 'இதே போன்றது $amount க்கு விற்றது.';
  }

  @override
  String get chatPaidAll => 'முழுவதும்';

  @override
  String get chatPaidNone => 'இன்னும் இல்லை';

  @override
  String chatMean(String value) {
    return '$value என்று சொன்னீர்களா?';
  }

  @override
  String chatMeanAs(String value, String what) {
    return '$value: இது $what தானா?';
  }

  @override
  String chatOdd(String value) {
    return 'இந்த போனுக்கு $value வழக்கமல்ல. சரியா?';
  }

  @override
  String chatLoss(String value) {
    return '$value நீங்கள் கொடுப்பதை விட அதிகம் இல்லை. சரியா?';
  }

  @override
  String chatSamePerson(String name) {
    return 'இது $name தானா? உங்கள் வாடிக்கையாளர்களில் இருக்கிறார்.';
  }

  @override
  String get chatSamePhone =>
      'இந்த போன் முன்பு வந்தது. அப்போது எழுதியதைப் பயன்படுத்தவா?';

  @override
  String get chatBadSize => 'எந்த போனிலும் அந்த அளவு இல்லை. எது சரி?';

  @override
  String get chatBadPrice => 'விலை 0 ஐ விட அதிகமாக வேண்டும்.';

  @override
  String get chatPaidOver => 'அது விலையை விட அதிகம்.';

  @override
  String get chatBadImei =>
      'அந்த IMEI சரியில்லை. ஸ்கேன் செய்யுங்கள், அல்லது மீண்டும் டைப் செய்யுங்கள்.';

  @override
  String get chatStillHere =>
      'அந்த போன் இப்போது உங்கள் ஸ்டாக்கில் உள்ளது. IMEI சரிபாருங்கள்.';

  @override
  String get chatSameNumber => 'அந்த எண் ஏற்கனவே உள்ளது. மற்றதைச் சொல்லுங்கள்.';

  @override
  String get chatReady =>
      'எல்லாம் வந்துவிட்டது. சரிபார்த்து, கையொப்பமிட்டு சேமியுங்கள்.';

  @override
  String get chatOpenForm => 'கையொப்பமிட்டு சேமி';

  @override
  String chatSaved(String phone) {
    return 'சேமிக்கப்பட்டது: $phone.';
  }

  @override
  String get chatPhotosDone => 'முடிந்தது';

  @override
  String chatMonths(String n) {
    return '$n மாதங்கள்';
  }

  @override
  String chatPhotosN(String n) {
    return '$n எடுக்கப்பட்டது';
  }

  @override
  String chatPhonesIn(String n) {
    return 'இன்று $n மொபைல்கள் வந்தன.';
  }

  @override
  String chatPhonesInY(String n) {
    return 'நேற்று $n மொபைல்கள் வந்தன.';
  }

  @override
  String chatPhonesSold(String n) {
    return 'இன்று $n மொபைல்கள் விற்றன.';
  }

  @override
  String chatPhonesSoldY(String n) {
    return 'நேற்று $n மொபைல்கள் விற்றன.';
  }

  @override
  String chatPaidSum(String amount) {
    return 'மொத்த விலை $amount.';
  }

  @override
  String get chatRepairsY => 'நேற்றைய ரிப்பேர்கள்';

  @override
  String get chatCameIn => 'வந்தவை';

  @override
  String get chatReadyNow => 'இப்போது தயார்';

  @override
  String get chatHandedOver => 'கொடுக்கப்பட்டவை';

  @override
  String chatFrom(String name) {
    return '$name இடமிருந்து';
  }

  @override
  String get chatOpenMobiles => 'மொபைல்களைத் திற';

  @override
  String get chatOpenRepairs => 'ரிப்பேர்களைத் திற';

  @override
  String get chatOpenSearch => 'தேடலில் எல்லாம் பார்';

  @override
  String get chatFindWhat => 'எதைத் தேட வேண்டும்?';

  @override
  String chatFound(String n, String what) {
    return '\"$what\" க்கு $n கிடைத்தன.';
  }

  @override
  String chatFoundNone(String what) {
    return '\"$what\" க்கு எதுவும் இல்லை.';
  }

  @override
  String chatBuyThis(String what) {
    return 'இதை வாங்கு: $what';
  }

  @override
  String get chatIdCard => 'ID கார்டு';

  @override
  String get chatTitle => 'உதவியாளர்';

  @override
  String get chatWarranty => 'வாரண்டி';

  @override
  String get newsChatT => 'சாட்டில் வாங்குதல், ரிப்பேர், செலவு';

  @override
  String get newsChatS =>
      'ஃபார்முக்கு வேண்டியதை அசிஸ்டன்ட் கேட்டு, அதுவே சேமிக்கும். வட்டமான பச்சை பட்டனில் திறங்க.';

  @override
  String get tourChatT => 'உதவியாளருடன் பேசுங்கள்';

  @override
  String get tourChatB =>
      'என்ன வந்தது என்று சொன்னால் படிவத்தை நிரப்பும்; தேடவும் கேட்கலாம்.';

  @override
  String get chatRepair => 'ரிப்பேர் எடுக்க';

  @override
  String get chatExpense => 'செலவு எழுத';

  @override
  String get chatMoneyToday => 'இன்றைய விற்பனை';

  @override
  String get chatWhoOwes => 'யார் பாக்கி';

  @override
  String get chatStockNow => 'ஸ்டாக்கில் மொபைல்கள்';

  @override
  String get chatReadyList => 'கொடுக்க ரெடி';

  @override
  String get chatWorkLeft => 'முடியாத ரிப்பேர்கள்';

  @override
  String get chatQIssues => 'இதில் என்ன பிரச்சனை?';

  @override
  String get chatQLock => 'PIN அல்லது பாஸ்வேர்ட் உண்டா? டைப் பண்ணுங்க.';

  @override
  String get chatQOnePhoto => 'இப்போ மொபைல் போட்டோ. ஒன்று கட்டாயம்.';

  @override
  String get chatQEstimate => 'கஸ்டமருக்கு என்ன விலை சொன்னீங்க?';

  @override
  String chatUsual(String amount) {
    return 'போன முறை $amount.';
  }

  @override
  String get chatQAdvance => 'முன்பணம் கொடுத்தாங்களா? எவ்வளவு?';

  @override
  String get chatQAdvanceHow => 'எப்படி கொடுத்தாங்க?';

  @override
  String get chatQCard => 'டெபிட் கார்டா, கிரெடிட் கார்டா?';

  @override
  String get chatQReady => 'எப்போ ரெடி ஆகும்?';

  @override
  String get chatQCustomer => 'கஸ்டமர் மொபைல் நம்பர் என்ன?';

  @override
  String get chatQCustomerName => 'கஸ்டமர் பேர் என்ன?';

  @override
  String get chatQAmount => 'எவ்வளவு ஆச்சு?';

  @override
  String get chatQWhatFor => 'எதுக்காக?';

  @override
  String get chatQNote => 'ஏதாவது குறிப்பு எழுதணுமா?';

  @override
  String get chatQIdNow =>
      'இப்போ விற்பவர் ID: நம்பர் டைப் பண்ணுங்க, இல்ல இரண்டு பக்கமும் போட்டோ எடுங்க.';

  @override
  String get chatIdPhotosPick => 'ID போட்டோ';

  @override
  String get chatNoId => 'விற்பவரிடம் ID இல்லை';

  @override
  String get chatUnread => 'படிக்க முடியல';

  @override
  String get chatNoLock => 'லாக் இல்லை';

  @override
  String get chatNoAdvance => 'முன்பணம் இல்லை';

  @override
  String get chatQSign =>
      'கடைசியா, இதை விற்பவருக்கு படிச்சு கையெழுத்து வாங்குங்க.';

  @override
  String get chatNeedFront =>
      'முன்பக்க போட்டோ கட்டாயம். எடுத்தா தான் அடுத்தது.';

  @override
  String get chatNeedBoth => 'ID இரண்டு பக்கமும் வேணும்.';

  @override
  String get chatNeedPhoto => 'ஒரு போட்டோ கட்டாயம். எடுத்தா தான் அடுத்தது.';

  @override
  String get chatMust => 'இது கட்டாயம் வேணும்.';

  @override
  String get chatCheckSave => 'எல்லாம் வந்தாச்சு. பார்த்துட்டு சேமியுங்க.';

  @override
  String get chatSoFar => 'இதுவரை என்னிடம் உள்ளது இது.';

  @override
  String get chatSeeForm => 'படிவத்தைத் திற';

  @override
  String get chatStopped => 'நிறுத்திட்டேன். டிராஃப்டில் இருக்கு.';

  @override
  String get chatThanks => 'சந்தோஷம். அடுத்து என்ன?';

  @override
  String get chatWhich => 'இதை வாங்குறீங்களா, இல்ல ரிப்பேருக்கா?';

  @override
  String chatOpening(String page) {
    return '$page திறக்கிறேன்.';
  }

  @override
  String chatLearned(String short, String full) {
    return 'கத்துக்கிட்டேன்: $short என்றால் $full.';
  }

  @override
  String chatPhonesInR(String when, String n) {
    return 'வந்த மொபைல்கள், $when: $n.';
  }

  @override
  String chatPhonesSoldR(String when, String n) {
    return 'விற்ற மொபைல்கள், $when: $n.';
  }

  @override
  String chatRepairsR(String when) {
    return 'ரிப்பேர்கள், $when';
  }

  @override
  String get chatWhenToday => 'இன்று';

  @override
  String get chatWhenYesterday => 'நேற்று';

  @override
  String get chatWhenWeek => 'கடந்த 7 நாட்கள்';

  @override
  String get chatWhenMonth => 'இந்த மாதம்';

  @override
  String chatSalesR(String when, String amount) {
    return 'விற்பனை, $when: $amount.';
  }

  @override
  String chatProfitR(String when, String amount) {
    return 'லாபம், $when: $amount.';
  }

  @override
  String get chatMoneyCame => 'வந்த பணம்';

  @override
  String get chatMoneyWent => 'போன பணம்';

  @override
  String get chatOpenReports => 'ரிப்போர்ட் திற';

  @override
  String get chatOpenDues => 'பாக்கி பக்கம் திற';

  @override
  String chatOwing(String n, String amount) {
    return '$n பேர் மொத்தம் $amount பாக்கி.';
  }

  @override
  String get chatOwesNone => 'யாரும் பாக்கி இல்லை.';

  @override
  String chatOwesThey(String name, String amount) {
    return '$name பாக்கி $amount.';
  }

  @override
  String chatOwesNot(String name) {
    return '\"$name\" பாக்கி எதுவும் இல்லை.';
  }

  @override
  String chatStockN(String n) {
    return 'ஸ்டாக்கில் மொபைல்கள்: $n.';
  }

  @override
  String chatReadyN(String n) {
    return 'கொடுக்க ரெடி: $n.';
  }

  @override
  String chatWorkN(String n) {
    return 'முடியாத ரிப்பேர்கள்: $n.';
  }

  @override
  String get chatSetTitle => 'உதவியாளர்';

  @override
  String get chatSetLine =>
      'அதன் பட்டன்கள், உங்க சுருக்க வார்த்தைகள், அதன் குரல்.';

  @override
  String get chatSetHelp =>
      'பட்டன்களும் குரலும் இந்த போனுக்கு மட்டும். சுருக்க வார்த்தைகள் முழு கடைக்கும்: Samsung-க்கு \"sam\" என்று எழுதினால் உதவியாளர் அப்படியே புரிந்துகொள்ளும். சாட்டிலும் கற்றுக்கொடுக்கலாம்: \"sam means Samsung\" என்று சொல்லுங்க. போனின் சொந்த குரலில் பேசும்.';

  @override
  String get chatSetButtons => 'விரைவு பட்டன்கள்';

  @override
  String get chatSetWords => 'உங்க சுருக்க வார்த்தைகள்';

  @override
  String get chatSetAddWord => 'சுருக்க வார்த்தை சேர்';

  @override
  String get chatSetShort => 'சுருக்க வார்த்தை';

  @override
  String get chatSetFull => 'அதன் பொருள்';

  @override
  String get chatSetSpeak => 'பதிலை சத்தமாக சொல்';

  @override
  String get chatSpentSaved => 'செலவு சேமிக்கப்பட்டது.';

  @override
  String get chatReadyBy => 'ரெடி ஆகும் நாள்';

  @override
  String get chatCustomerPhone => 'கஸ்டமர் நம்பர்';

  @override
  String get chatCustomerName => 'கஸ்டமர் பேர்';

  @override
  String get chatWhichOne => 'இவர்களில் ஒருவரா? இல்ல நம்பர் டைப் பண்ணுங்க.';

  @override
  String get chatSaveNow => 'சேமி';

  @override
  String get chatRememberWord => 'மேனேஜர் மட்டும் வார்த்தை கத்துக்கொடுக்கலாம்.';

  @override
  String get earSpeak => 'பேசுங்க';

  @override
  String get earListening => 'கேட்கிறேன்…';

  @override
  String get earThinking => 'எழுதுகிறேன்…';

  @override
  String get earFinish => 'பேசி முடிச்சாச்சு';

  @override
  String get earNothing =>
      'எதுவும் கேட்கல. மைக்கைத் தட்டி, ஃபோனுக்குப் பக்கத்துல பேசுங்க.';

  @override
  String get earNoMic =>
      'இந்த ஆப்புக்கு மைக் அனுமதி இல்ல. ஃபோன் செட்டிங்ஸ்ல அனுமதிங்க.';

  @override
  String get earFailed =>
      'கேட்க முடியல. மறுபடி முயற்சி பண்ணுங்க, இல்ல டைப் பண்ணுங்க.';

  @override
  String get earLanguages => 'நான் கேட்கும் மொழிகள்';

  @override
  String get earHelp =>
      'ஒவ்வொரு மொழியும் ஒரு தடவை டவுன்லோட் ஆகும், அப்புறம் இன்டர்நெட் வேண்டாம். நீங்க பேசுறது இந்த ஃபோனை விட்டு வெளியே போகாது.';

  @override
  String earSize(String mb) {
    return '$mb எம்பி';
  }

  @override
  String earUsed(String mb) {
    return '$mb எம்பி, இதுல கேட்கிறேன்';
  }

  @override
  String earHave(String mb) {
    return '$mb எம்பி, இதுல கேட்க தட்டுங்க';
  }

  @override
  String earAsk(String language) {
    return '$language டவுன்லோட் பண்ணவா?';
  }

  @override
  String earAskBody(String mb) {
    return 'இது பெரிய ஃபைல்: $mb எம்பி. முடிஞ்சா Wi-Fi யூஸ் பண்ணுங்க. முதல் தடவை பேசும்போது தொடங்க சில நொடி ஆகும்.';
  }

  @override
  String get earDownload => 'டவுன்லோட்';

  @override
  String earGoing(String percent, String mb) {
    return '$mb எம்பியில் $percent%';
  }

  @override
  String earRemove(String language) {
    return '$language இந்த ஃபோன்ல இருந்து எடுக்கவா?';
  }

  @override
  String earRemoveBody(String mb) {
    return '$mb எம்பி இடம் கிடைக்கும். மறுபடி டவுன்லோட் பண்ணலாம்.';
  }

  @override
  String get earNoNet =>
      'டவுன்லோட் நின்னுடுச்சு. இன்டர்நெட்டைப் பாத்து டவுன்லோட் தட்டுங்க, விட்ட இடத்துல இருந்து தொடரும்.';

  @override
  String get earNoSpace => 'இந்த ஃபோன்ல இடம் போதல.';

  @override
  String get earBroken => 'ஃபைல் முழுசா வரல. மறுபடி டவுன்லோட் தட்டுங்க.';
}
