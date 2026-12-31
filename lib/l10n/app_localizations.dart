import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ta'),
  ];

  /// The app's own name, in the title bar
  ///
  /// In en, this message translates to:
  /// **'Shop Manager'**
  String get appTitle;

  /// Drawer: the board staff open on
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// Drawer: the customer book
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// Drawer: second-hand handset stock
  ///
  /// In en, this message translates to:
  /// **'Second-Hand'**
  String get navSecondHand;

  /// Drawer: new goods — chargers, cases, screen guards
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// Drawer: repair jobs
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get navService;

  /// Drawer: bills
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// Drawer: what customers still owe
  ///
  /// In en, this message translates to:
  /// **'Due Payments'**
  String get navDuePayments;

  /// Drawer: walk-in questions
  ///
  /// In en, this message translates to:
  /// **'Enquiries'**
  String get navEnquiries;

  /// Drawer: the barcode and IMEI scanner
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get navScanner;

  /// Drawer: the label registry
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get navLabels;

  /// Drawer: the shop's own vocabulary and options
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Drawer: revenue and activity
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// Drawer: who works here
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// Drawer: sign out
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get navLogout;

  /// Bottom bar
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom bar: second-hand handsets
  ///
  /// In en, this message translates to:
  /// **'Mobiles'**
  String get tabMobiles;

  /// Bottom bar: the raised scan button
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tabScan;

  /// Bottom bar: the page listing every other area, and logout
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// Under the app name on the login screen
  ///
  /// In en, this message translates to:
  /// **'Sign in to your shop.'**
  String get signInSubtitle;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// Link under the sign-in button
  ///
  /// In en, this message translates to:
  /// **'Create account (new shop or invited staff)'**
  String get setUpNewShop;

  /// Link under the sign-in button
  ///
  /// In en, this message translates to:
  /// **'Forgotten password'**
  String get forgottenPassword;

  /// Create-shop screen heading
  ///
  /// In en, this message translates to:
  /// **'Set up your shop'**
  String get createShopTitle;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get shopPhone;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get shopAddress;

  /// Field label; the tax number is not translated
  ///
  /// In en, this message translates to:
  /// **'GSTIN'**
  String get shopGstin;

  /// Button at the end of shop setup
  ///
  /// In en, this message translates to:
  /// **'Create shop'**
  String get createShop;

  /// Section heading and field label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Explains that the language belongs to the shop, not the phone
  ///
  /// In en, this message translates to:
  /// **'The language this shop works in. Everyone here sees the same one; you can change it later in Settings.'**
  String get languageHint;

  /// Snack bar after changing the language
  ///
  /// In en, this message translates to:
  /// **'Language saved'**
  String get languageSaved;

  /// Greeting before noon
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// Greeting from noon to five
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// Greeting after five
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// The greeting with the person's first name after it
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingNamed(String greeting, String name);

  /// Dashboard alert row
  ///
  /// In en, this message translates to:
  /// **'Overdue service orders'**
  String get overdueServiceOrders;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @dateNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dateNextWeek;

  /// No description provided for @dateInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String dateInDays(int count);

  /// No description provided for @dateDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String dateDaysAgo(int count);

  /// No description provided for @navExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get navExpenses;

  /// No description provided for @expenseAgain.
  ///
  /// In en, this message translates to:
  /// **'Again? One tap fills it in'**
  String get expenseAgain;

  /// No description provided for @expenseNew.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseNew;

  /// No description provided for @expenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseEdit;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @expenseDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get expenseDeleteConfirm;

  /// No description provided for @expenseOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can change or delete an expense once it is saved.'**
  String get expenseOwnerOnly;

  /// No description provided for @expenseNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Type how much was paid'**
  String get expenseNeedAmount;

  /// No description provided for @expenseNeedKind.
  ///
  /// In en, this message translates to:
  /// **'Pick what it was for'**
  String get expenseNeedKind;

  /// No description provided for @expenseWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get expenseWhatFor;

  /// No description provided for @expensePaidHow.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get expensePaidHow;

  /// No description provided for @expenseDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get expenseDay;

  /// No description provided for @expenseNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get expenseNote;

  /// No description provided for @expenseNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. A54 display from the supplier'**
  String get expenseNoteHint;

  /// No description provided for @expenseCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get expenseCash;

  /// No description provided for @expenseKindParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get expenseKindParts;

  /// No description provided for @expenseKindTea.
  ///
  /// In en, this message translates to:
  /// **'Tea & food'**
  String get expenseKindTea;

  /// No description provided for @expenseKindRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get expenseKindRent;

  /// No description provided for @expenseKindPower.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get expenseKindPower;

  /// No description provided for @expenseKindSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get expenseKindSalary;

  /// No description provided for @expenseKindTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseKindTransport;

  /// No description provided for @expenseKindSupplies.
  ///
  /// In en, this message translates to:
  /// **'Shop supplies'**
  String get expenseKindSupplies;

  /// No description provided for @expenseKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseKindOther;

  /// No description provided for @expensesCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load expenses'**
  String get expensesCouldNotLoad;

  /// No description provided for @loadingExpenses.
  ///
  /// In en, this message translates to:
  /// **'Getting the expenses…'**
  String get loadingExpenses;

  /// No description provided for @expensesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get expensesEmpty;

  /// No description provided for @expensesEmptyDetail.
  ///
  /// In en, this message translates to:
  /// **'Write down what the shop pays for — parts, tea, rent — and the reports show what is left.'**
  String get expensesEmptyDetail;

  /// No description provided for @expenseThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get expenseThisMonth;

  /// No description provided for @expenseCashPart.
  ///
  /// In en, this message translates to:
  /// **'{amount} in cash'**
  String expenseCashPart(String amount);

  /// No description provided for @reportMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get reportMoneyOut;

  /// No description provided for @reportMoneyOutNone.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get reportMoneyOutNone;

  /// No description provided for @reportCashLeft.
  ///
  /// In en, this message translates to:
  /// **'Cash left in the drawer'**
  String get reportCashLeft;

  /// No description provided for @reportCashLeftHint.
  ///
  /// In en, this message translates to:
  /// **'All cash in, less all cash out.'**
  String get reportCashLeftHint;

  /// No description provided for @reportAfterExpenses.
  ///
  /// In en, this message translates to:
  /// **'Left after money out'**
  String get reportAfterExpenses;

  /// No description provided for @exportExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses, as a spreadsheet (CSV)'**
  String get exportExpenses;

  /// No description provided for @homeSpentToday.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent today'**
  String homeSpentToday(String amount);

  /// No description provided for @loadingShopDetails.
  ///
  /// In en, this message translates to:
  /// **'Getting the shop\'s details…'**
  String get loadingShopDetails;

  /// No description provided for @shopDetailsCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not open the shop\'s details'**
  String get shopDetailsCouldNotLoad;

  /// No description provided for @shopDetailsNoAccount.
  ///
  /// In en, this message translates to:
  /// **'This phone is not connected to the shop\'s account. Sign out and sign in again with internet on.'**
  String get shopDetailsNoAccount;

  /// No description provided for @shopDetailsNotFound.
  ///
  /// In en, this message translates to:
  /// **'The shop\'s record was not found.'**
  String get shopDetailsNotFound;

  /// No description provided for @handOverCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the phone'**
  String get handOverCheck;

  /// No description provided for @handOverPay.
  ///
  /// In en, this message translates to:
  /// **'What they pay'**
  String get handOverPay;

  /// No description provided for @handOverHowPaid.
  ///
  /// In en, this message translates to:
  /// **'How they paid'**
  String get handOverHowPaid;

  /// No description provided for @handOverToCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect now'**
  String get handOverToCollect;

  /// No description provided for @handOverNeedPrice.
  ///
  /// In en, this message translates to:
  /// **'Type what is charged (0 for a free repair)'**
  String get handOverNeedPrice;

  /// No description provided for @handOverChecksLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check left} other{{count} checks left}}'**
  String handOverChecksLeft(int count);

  /// No description provided for @handOverAndCollect.
  ///
  /// In en, this message translates to:
  /// **'Hand over · collect {amount}'**
  String handOverAndCollect(String amount);

  /// No description provided for @handOverButton.
  ///
  /// In en, this message translates to:
  /// **'Hand over the phone'**
  String get handOverButton;

  /// No description provided for @handOverCard.
  ///
  /// In en, this message translates to:
  /// **'Before hand-over'**
  String get handOverCard;

  /// No description provided for @saveAddAnotherPhone.
  ///
  /// In en, this message translates to:
  /// **'Save & add another phone'**
  String get saveAddAnotherPhone;

  /// No description provided for @savedAddAnother.
  ///
  /// In en, this message translates to:
  /// **'{number} saved — now the next phone'**
  String savedAddAnother(String number);

  /// No description provided for @visitAnotherPhoneFor.
  ///
  /// In en, this message translates to:
  /// **'Another phone for {name}'**
  String visitAnotherPhoneFor(String name);

  /// No description provided for @visitSameAs.
  ///
  /// In en, this message translates to:
  /// **'Same visit as {number}: one job card and one bill for all'**
  String visitSameAs(String number);

  /// No description provided for @visitPhones.
  ///
  /// In en, this message translates to:
  /// **'Phones in this visit'**
  String get visitPhones;

  /// No description provided for @visitAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Add another phone'**
  String get visitAddPhone;

  /// No description provided for @visitPhoneCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 phone, one job card and one bill} other{{count} phones, one job card and one bill}}'**
  String visitPhoneCount(int count);

  /// No description provided for @saveBuyAnotherFromSeller.
  ///
  /// In en, this message translates to:
  /// **'Save, print label & buy another from this seller'**
  String get saveBuyAnotherFromSeller;

  /// No description provided for @buyNextFromSeller.
  ///
  /// In en, this message translates to:
  /// **'now the next phone from this seller'**
  String get buyNextFromSeller;

  /// No description provided for @buyAnotherFrom.
  ///
  /// In en, this message translates to:
  /// **'Another phone from {name}'**
  String buyAnotherFrom(String name);

  /// No description provided for @buyAnotherSameSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller, ID and signature carried over: one declaration for all'**
  String get buyAnotherSameSeller;

  /// No description provided for @boughtTogether.
  ///
  /// In en, this message translates to:
  /// **'Bought together'**
  String get boughtTogether;

  /// No description provided for @boughtTogetherCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 phone from this seller, one declaration} other{{count} phones from this seller, one declaration}}'**
  String boughtTogetherCount(int count);

  /// No description provided for @buyAnotherFromSeller.
  ///
  /// In en, this message translates to:
  /// **'Buy another from this seller'**
  String get buyAnotherFromSeller;

  /// No description provided for @billsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String billsCount(int count);

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @alreadyOnBill.
  ///
  /// In en, this message translates to:
  /// **'Already on this bill'**
  String get alreadyOnBill;

  /// No description provided for @allOnThisBill.
  ///
  /// In en, this message translates to:
  /// **'All of it is already on this bill'**
  String get allOnThisBill;

  /// No description provided for @leftCount.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String leftCount(int count);

  /// No description provided for @onShelfCount.
  ///
  /// In en, this message translates to:
  /// **'{count} on the shelf'**
  String onShelfCount(int count);

  /// No description provided for @onlyLeftCount.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left — that is all there is'**
  String onlyLeftCount(int count);

  /// No description provided for @quantityAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'At least 1'**
  String get quantityAtLeastOne;

  /// No description provided for @walletHoldsOnly.
  ///
  /// In en, this message translates to:
  /// **'Their wallet holds ₹{amount}'**
  String walletHoldsOnly(String amount);

  /// No description provided for @splitSayHowMuch.
  ///
  /// In en, this message translates to:
  /// **'Say how much came in by each way'**
  String get splitSayHowMuch;

  /// No description provided for @downPaymentAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Down payment at the counter'**
  String get downPaymentAtCounter;

  /// No description provided for @downPaymentEmptyMeansNone.
  ///
  /// In en, this message translates to:
  /// **'Empty means no down payment — the financier pays it all'**
  String get downPaymentEmptyMeansNone;

  /// No description provided for @downPaymentPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Down payment paid by'**
  String get downPaymentPaidBy;

  /// No description provided for @changeToGiveBack.
  ///
  /// In en, this message translates to:
  /// **'Change to give back'**
  String get changeToGiveBack;

  /// No description provided for @draftTotal.
  ///
  /// In en, this message translates to:
  /// **'₹{total} · draft, nothing paid yet'**
  String draftTotal(String total);

  /// No description provided for @cancelledTotal.
  ///
  /// In en, this message translates to:
  /// **'₹{total} · cancelled'**
  String cancelledTotal(String total);

  /// No description provided for @otherMethods.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other} other{{count} others}}'**
  String otherMethods(int count);

  /// No description provided for @billCancelledDone.
  ///
  /// In en, this message translates to:
  /// **'Bill cancelled'**
  String get billCancelledDone;

  /// No description provided for @billCancelKept.
  ///
  /// In en, this message translates to:
  /// **'The bill is kept on record as cancelled.'**
  String get billCancelKept;

  /// No description provided for @refundHow.
  ///
  /// In en, this message translates to:
  /// **'{amount} was paid — how did it go back?'**
  String refundHow(String amount);

  /// No description provided for @refundToWallet.
  ///
  /// In en, this message translates to:
  /// **'Leave on their wallet'**
  String get refundToWallet;

  /// No description provided for @cancelNeedReason.
  ///
  /// In en, this message translates to:
  /// **'Say why — it goes on the record'**
  String get cancelNeedReason;

  /// No description provided for @advanceWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'The {amount} advance'**
  String advanceWhatHappened(String amount);

  /// No description provided for @advanceGivenBack.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get advanceGivenBack;

  /// No description provided for @advanceKeptAsFee.
  ///
  /// In en, this message translates to:
  /// **'Kept as the fee'**
  String get advanceKeptAsFee;

  /// No description provided for @returnNeedReason.
  ///
  /// In en, this message translates to:
  /// **'Say why — it goes on the record'**
  String get returnNeedReason;

  /// No description provided for @changeGiveBack.
  ///
  /// In en, this message translates to:
  /// **'Change to give back'**
  String get changeGiveBack;

  /// No description provided for @enquiryMarkAs.
  ///
  /// In en, this message translates to:
  /// **'Mark as {status}'**
  String enquiryMarkAs(String status);

  /// No description provided for @enquiryMarkAsBody.
  ///
  /// In en, this message translates to:
  /// **'The enquiry is closed and leaves the open list. You can open it again.'**
  String get enquiryMarkAsBody;

  /// No description provided for @makeABill.
  ///
  /// In en, this message translates to:
  /// **'Make a bill'**
  String get makeABill;

  /// No description provided for @stocktakeTypeCount.
  ///
  /// In en, this message translates to:
  /// **'Type what is on the shelf — 0 if it is empty'**
  String get stocktakeTypeCount;

  /// No description provided for @purchaseResumed.
  ///
  /// In en, this message translates to:
  /// **'Carried on from an unfinished purchase'**
  String get purchaseResumed;

  /// No description provided for @startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get startFresh;

  /// No description provided for @discardPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Throw this purchase away?'**
  String get discardPurchaseTitle;

  /// No description provided for @discardPurchaseBody.
  ///
  /// In en, this message translates to:
  /// **'Everything typed in all six steps is lost.'**
  String get discardPurchaseBody;

  /// No description provided for @discardPurchaseYes.
  ///
  /// In en, this message translates to:
  /// **'Throw away'**
  String get discardPurchaseYes;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// Dashboard: today's takings card
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Under today's takings: drafts are not money
  ///
  /// In en, this message translates to:
  /// **'Completed bills only'**
  String get completedBillsOnly;

  /// Dashboard section heading
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// Quick action
  ///
  /// In en, this message translates to:
  /// **'New service order'**
  String get newServiceOrder;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get newPurchase;

  /// Quick action
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// Dashboard tile
  ///
  /// In en, this message translates to:
  /// **'Pending Orders'**
  String get tilePendingOrders;

  /// Dashboard tile
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get tileOverdue;

  /// Dashboard tile: promised back today
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get tileDueToday;

  /// Dashboard tile
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get tileLowStock;

  /// Dashboard tile
  ///
  /// In en, this message translates to:
  /// **'Due Payments'**
  String get tileDuePayments;

  /// Dashboard tile: bills started and not finished
  ///
  /// In en, this message translates to:
  /// **'Pending Bills'**
  String get tilePendingBills;

  /// Dashboard tile
  ///
  /// In en, this message translates to:
  /// **'Open Enquiries'**
  String get tileOpenEnquiries;

  /// Dashboard tile
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tileCustomers;

  /// Dashboard tile: customers added today
  ///
  /// In en, this message translates to:
  /// **'New Today'**
  String get tileNewToday;

  /// Dashboard section heading
  ///
  /// In en, this message translates to:
  /// **'Recent orders'**
  String get recentOrders;

  /// Dashboard: no service orders at all
  ///
  /// In en, this message translates to:
  /// **'Nothing taken in yet'**
  String get nothingTakenInYet;

  /// On a tile whose count failed — never shown as a zero
  ///
  /// In en, this message translates to:
  /// **'Could not be read'**
  String get couldNotBeRead;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Under the app name while signing up
  ///
  /// In en, this message translates to:
  /// **'Invited by a shop? Use the email they invited and you join it straight away. Otherwise you set up your shop next.'**
  String get signUpSubtitle;

  /// Button while signing up
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// Link back to signing in
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// Snack bar after a password reset
  ///
  /// In en, this message translates to:
  /// **'Reset link sent to {email}'**
  String resetLinkSent(String email);

  /// Customer list: the read failed
  ///
  /// In en, this message translates to:
  /// **'The customer book could not be loaded'**
  String get customerBookFailed;

  /// Retry button on a failed load
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Search box in the customer list
  ///
  /// In en, this message translates to:
  /// **'Name or number'**
  String get searchNameOrNumber;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Button that adds the thing just typed
  ///
  /// In en, this message translates to:
  /// **'Add {what}'**
  String addNamed(String what);

  /// A customer recorded by number alone
  ///
  /// In en, this message translates to:
  /// **'No name given'**
  String get noNameGiven;

  /// Empty customer list
  ///
  /// In en, this message translates to:
  /// **'Nobody in the book yet'**
  String get nobodyInBookYet;

  /// Search found nothing
  ///
  /// In en, this message translates to:
  /// **'No match for \"{query}\"'**
  String noMatchFor(String query);

  /// The record is gone
  ///
  /// In en, this message translates to:
  /// **'No customer {id}'**
  String noCustomer(String id);

  /// Button and tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Section heading on a detail page
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Second number'**
  String get secondNumber;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// Handsets this customer sold in
  ///
  /// In en, this message translates to:
  /// **'Sold to the shop'**
  String get soldToTheShop;

  /// Empty section on a detail page
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get nothingYet;

  /// The customer's shop credit
  ///
  /// In en, this message translates to:
  /// **'Wallet ₹{amount}'**
  String wallet(String amount);

  /// Wallet button
  ///
  /// In en, this message translates to:
  /// **'Add credit'**
  String get addCredit;

  /// Wallet button
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get spend;

  /// Empty wallet history
  ///
  /// In en, this message translates to:
  /// **'No wallet moves yet.'**
  String get noWalletMoves;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Add credit to the wallet'**
  String get addCreditToWallet;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Spend from the wallet'**
  String get spendFromWallet;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// Why a wallet move was made
  ///
  /// In en, this message translates to:
  /// **'What it is for'**
  String get whatItIsFor;

  /// Helper text under a field that must be filled
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// Confirm button in a dialog
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Snack bar after a wallet move
  ///
  /// In en, this message translates to:
  /// **'Wallet is now ₹{amount}'**
  String walletIsNow(String amount);

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Add a customer'**
  String get addACustomer;

  /// Tooltip on the X of a form sheet
  ///
  /// In en, this message translates to:
  /// **'Throw away this draft'**
  String get discardThisDraft;

  /// Helper under the phone field
  ///
  /// In en, this message translates to:
  /// **'How the shop finds them again'**
  String get howTheShopFindsThem;

  /// Helper under the name field
  ///
  /// In en, this message translates to:
  /// **'Can stay empty: a number on its own is a customer.'**
  String get nameOptionalHelp;

  /// Snack bar after saving a record
  ///
  /// In en, this message translates to:
  /// **'Saved {what}'**
  String savedNamed(String what);

  /// The handset record is gone
  ///
  /// In en, this message translates to:
  /// **'No second-hand record {id}.'**
  String noSecondHandRecord(String id);

  /// Explains an empty handset page reached from a label
  ///
  /// In en, this message translates to:
  /// **'A label scanned for a record that has since been deleted lands here — the label number is still worth noting down.'**
  String get deletedLabelNote;

  /// Chip on a handset
  ///
  /// In en, this message translates to:
  /// **'Grade {grade}'**
  String gradeNamed(String grade);

  /// Chip showing the sticker number
  ///
  /// In en, this message translates to:
  /// **'Label {number}'**
  String labelNamed(String number);

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// Section heading and a cost line
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get repairs;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// Field label: the RAM/storage version
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variant;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// Field label for a dual-SIM handset's second IMEI
  ///
  /// In en, this message translates to:
  /// **'IMEI 2'**
  String get imei2;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Serial'**
  String get serial;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Paid to seller'**
  String get paidToSeller;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Other costs'**
  String get otherCosts;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get totalCost;

  /// Money row: the shelf price
  ///
  /// In en, this message translates to:
  /// **'Asking'**
  String get asking;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Expected profit'**
  String get expectedProfit;

  /// Money row: what it actually made
  ///
  /// In en, this message translates to:
  /// **'Realised profit'**
  String get realisedProfit;

  /// Value where a profit is not known yet
  ///
  /// In en, this message translates to:
  /// **'not sold yet'**
  String get notSoldYet;

  /// Condition row
  ///
  /// In en, this message translates to:
  /// **'Stored grade'**
  String get storedGrade;

  /// Condition row
  ///
  /// In en, this message translates to:
  /// **'From the checklist'**
  String get fromTheChecklist;

  /// Condition row
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get answered;

  /// A count against a total
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String outOf(String done, String total);

  /// Condition row: the grade was overridden
  ///
  /// In en, this message translates to:
  /// **'Set by hand'**
  String get setByHand;

  /// Condition row
  ///
  /// In en, this message translates to:
  /// **'Critical faults open'**
  String get criticalFaultsOpen;

  /// Where no grade could be worked out
  ///
  /// In en, this message translates to:
  /// **'not graded'**
  String get notGraded;

  /// Seller row
  ///
  /// In en, this message translates to:
  /// **'ID proof'**
  String get idProof;

  /// Value for something nobody filled in
  ///
  /// In en, this message translates to:
  /// **'not recorded'**
  String get notRecorded;

  /// Seller row: did they sign the declaration
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get signed;

  /// Value
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get yes;

  /// Value
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get no;

  /// Snack bar after taking a handset off the bench
  ///
  /// In en, this message translates to:
  /// **'Back on the shelf'**
  String get backOnTheShelf;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Moved to the bench'**
  String get movedToTheBench;

  /// Button: take it off the bench
  ///
  /// In en, this message translates to:
  /// **'Repair finished'**
  String get repairFinished;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Send to the bench'**
  String get sendToTheBench;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Mark sold'**
  String get markSold;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Assign and print a label'**
  String get assignAndPrintLabel;

  /// Form sheet title for a purchase
  ///
  /// In en, this message translates to:
  /// **'Take in a handset'**
  String get takeInAHandset;

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit purchase'**
  String get editPurchase;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'IMEI & serial'**
  String get imeiAndSerial;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Repair and fix up'**
  String get repairAndRefurb;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add a repair'**
  String get addARepair;

  /// Switch on the purchase form
  ///
  /// In en, this message translates to:
  /// **'Send to repair'**
  String get stillOnTheBench;

  /// Under that switch
  ///
  /// In en, this message translates to:
  /// **'Saves the phone, then asks what is wrong and who fixes it. It becomes a job in Repairs and comes back to stock when the repair is done.'**
  String get stillOnTheBenchHint;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Condition & grade'**
  String get conditionAndGrade;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// The first photo of a handset
  ///
  /// In en, this message translates to:
  /// **'Front view'**
  String get frontView;

  /// A later photo
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String photoNumbered(String number);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add the front view'**
  String get addTheFrontView;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addAPhoto;

  /// Switch on the purchase form
  ///
  /// In en, this message translates to:
  /// **'Seller has signed the declaration'**
  String get sellerSigned;

  /// Under that switch
  ///
  /// In en, this message translates to:
  /// **'Needed only to print it — a declaration nobody signed looks like proof.'**
  String get sellerSignedHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save & print'**
  String get saveAndPrint;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Repair done before resale'**
  String get repairDoneBeforeResale;

  /// Field label in the repair dialog
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get whatWasDone;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// Condition summary with an empty checklist
  ///
  /// In en, this message translates to:
  /// **'Not graded — nothing answered yet'**
  String get notGradedNothingAnswered;

  /// The critical faults found
  ///
  /// In en, this message translates to:
  /// **'Critical: {faults}'**
  String criticalNamed(String faults);

  /// Before the grade override dropdown
  ///
  /// In en, this message translates to:
  /// **'Override: '**
  String get overrideLabel;

  /// Under a critical checklist item
  ///
  /// In en, this message translates to:
  /// **'Critical — caps the grade'**
  String get criticalCapsGrade;

  /// Running total on the purchase form
  ///
  /// In en, this message translates to:
  /// **'Expected profit ₹{amount}'**
  String expectedProfitNamed(String amount);

  /// Second-hand list: the read failed
  ///
  /// In en, this message translates to:
  /// **'Stock could not be loaded'**
  String get stockCouldNotBeLoaded;

  /// Search box in the stock list
  ///
  /// In en, this message translates to:
  /// **'Model, IMEI or label'**
  String get searchStock;

  /// Total asking price of the stock on screen
  ///
  /// In en, this message translates to:
  /// **'asking ₹{amount}'**
  String askingTotal(String amount);

  /// Empty tab
  ///
  /// In en, this message translates to:
  /// **'Nothing in {tab}'**
  String nothingInTab(String tab);

  /// Empty stock list
  ///
  /// In en, this message translates to:
  /// **'Take a handset in with the + at the bottom.'**
  String get takeAHandsetIn;

  /// When a stock search finds nothing
  ///
  /// In en, this message translates to:
  /// **'The search covers brand, model, IMEI, label number and seller.'**
  String get stockSearchCovers;

  /// Button that starts a purchase
  ///
  /// In en, this message translates to:
  /// **'Take in'**
  String get takeIn;

  /// Subtitle of a sold handset
  ///
  /// In en, this message translates to:
  /// **'Sold ₹{price} · made ₹{profit}'**
  String soldMade(String price, String profit);

  /// Subtitle of a handset in stock
  ///
  /// In en, this message translates to:
  /// **'Asking ₹{asking} · cost ₹{cost}'**
  String askingCost(String asking, String cost);

  /// Snack bar after saving a purchase with a declaration
  ///
  /// In en, this message translates to:
  /// **'Saved {what} — declaration queued to print'**
  String declarationQueued(String what);

  /// Snack bar when a typed value joins the dropdowns
  ///
  /// In en, this message translates to:
  /// **'Added to the shop lists: {count, plural, =1{1 new value} other{{count} new values}}'**
  String addedToShopLists(int count);

  /// The product record is gone
  ///
  /// In en, this message translates to:
  /// **'No product {id}.'**
  String noProduct(String id);

  /// Explains an empty product page reached from a label
  ///
  /// In en, this message translates to:
  /// **'A shelf label scanned for a product that has since been deleted lands here — the label number is still worth noting down.'**
  String get deletedShelfLabelNote;

  /// Banner on a product with no stock
  ///
  /// In en, this message translates to:
  /// **'Out of stock — this cannot be sold until some comes in.'**
  String get outOfStockCannotSell;

  /// Banner on a low-stock product
  ///
  /// In en, this message translates to:
  /// **'At or below the reorder level of {level}'**
  String atOrBelowReorder(String level);

  /// The stored count and its movements disagree
  ///
  /// In en, this message translates to:
  /// **'The history adds up to {ledger}, not {count}. This record needs looking at.'**
  String historyDisagreesStock(String ledger, String count);

  /// Section heading on a product
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get whatItIs;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Value where no category was picked
  ///
  /// In en, this message translates to:
  /// **'no category'**
  String get notCategorised;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Cost price'**
  String get costPrice;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get sellingPrice;

  /// MRP on a product detail page
  ///
  /// In en, this message translates to:
  /// **'Printed maximum'**
  String get printedMaximum;

  /// MRP field label on the form
  ///
  /// In en, this message translates to:
  /// **'Printed maximum (MRP)'**
  String get printedMaximumMrp;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Profit per unit'**
  String get profitPerUnit;

  /// Running total on the product form
  ///
  /// In en, this message translates to:
  /// **'Profit per unit ₹{amount}'**
  String profitPerUnitNamed(String amount);

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Stock at cost'**
  String get stockAtCost;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Stock at retail'**
  String get stockAtRetail;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get reordering;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Reorder level'**
  String get reorderLevel;

  /// Value where no threshold was set
  ///
  /// In en, this message translates to:
  /// **'not set — this will only ever show as out of stock'**
  String get noReorderLevelSet;

  /// How many to reorder
  ///
  /// In en, this message translates to:
  /// **'Suggested order'**
  String get suggestedOrder;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Stock history'**
  String get stockHistory;

  /// Empty stock history
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Record the first delivery and the history will say where the stock came from.'**
  String get noStockHistory;

  /// Button: record a delivery
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// Button: count the shelf
  ///
  /// In en, this message translates to:
  /// **'Stock-take'**
  String get stockTake;

  /// Button: write stock off
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get damaged;

  /// Button on a record that already has a label
  ///
  /// In en, this message translates to:
  /// **'Reprint label {number}'**
  String reprintLabel(String number);

  /// Snack bar after a stock movement
  ///
  /// In en, this message translates to:
  /// **'Now {count} on the shelf'**
  String nowOnTheShelf(String count);

  /// Snack bar after adding a product
  ///
  /// In en, this message translates to:
  /// **'Saved {what} — receive stock from its page to set the count'**
  String savedReceiveStock(String what);

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get addAProduct;

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// Helper under the product name
  ///
  /// In en, this message translates to:
  /// **'What the counter searches for'**
  String get whatTheCounterSearches;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Variant (model it fits, size)'**
  String get variantFits;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'When to reorder'**
  String get whenToReorder;

  /// Helper under the reorder level
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no low-stock alert on this product'**
  String get reorderLevelHelp;

  /// Note on the product form
  ///
  /// In en, this message translates to:
  /// **'On the shelf now: {count}. Stock is changed from the product page, with a reason — never from this form.'**
  String onTheShelfNow(String count);

  /// Note on the product form
  ///
  /// In en, this message translates to:
  /// **'A new product starts at zero. Its first delivery is recorded from its page, so the history says where the stock came from.'**
  String get newProductStartsAtZero;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// The first product photo
  ///
  /// In en, this message translates to:
  /// **'Main photo'**
  String get mainPhoto;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get addAnother;

  /// Product list: the read failed
  ///
  /// In en, this message translates to:
  /// **'Products could not be loaded'**
  String get productsCouldNotBeLoaded;

  /// Search box in the product list
  ///
  /// In en, this message translates to:
  /// **'Name, brand or SKU'**
  String get searchProducts;

  /// Totals over the product list
  ///
  /// In en, this message translates to:
  /// **'cost ₹{cost} · retail ₹{retail}'**
  String costRetail(String cost, String retail);

  /// Empty product list
  ///
  /// In en, this message translates to:
  /// **'Nothing on the list yet. Add a product with the button below.'**
  String get nothingOnTheListYet;

  /// Subtitle on a product row
  ///
  /// In en, this message translates to:
  /// **'Reorder at {level}'**
  String reorderAt(String level);

  /// Subtitle on a product row
  ///
  /// In en, this message translates to:
  /// **'No reorder level set'**
  String get noReorderLevel;

  /// Helper under the SKU field
  ///
  /// In en, this message translates to:
  /// **'The shop\'s own code — not the shop label'**
  String get skuHelp;

  /// The order record is gone
  ///
  /// In en, this message translates to:
  /// **'No service order {id}.'**
  String noServiceOrder(String id);

  /// Explains an empty order page reached from a label
  ///
  /// In en, this message translates to:
  /// **'A job card scanned for an order that has since been deleted lands here — the order number is still worth noting down.'**
  String get deletedJobCardNote;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// Field label: the screen lock type
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// Field label: the pattern or PIN
  ///
  /// In en, this message translates to:
  /// **'Unlock with'**
  String get unlockWith;

  /// Accessories left with the handset
  ///
  /// In en, this message translates to:
  /// **'Left with it'**
  String get leftWithIt;

  /// Value where no accessories were left
  ///
  /// In en, this message translates to:
  /// **'nothing'**
  String get nothingValue;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get complaints;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Estimate quoted'**
  String get estimateQuoted;

  /// Money row: parts
  ///
  /// In en, this message translates to:
  /// **'Raw material'**
  String get rawMaterial;

  /// Money row: work sent out
  ///
  /// In en, this message translates to:
  /// **'Outside labour'**
  String get outsideLabour;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Profit at the estimate'**
  String get profitAtEstimate;

  /// Money row: what the customer actually paid
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get charged;

  /// Value where a job has no final price
  ///
  /// In en, this message translates to:
  /// **'not charged yet'**
  String get notChargedYet;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Profit made'**
  String get profitMade;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// Date row
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get cameIn;

  /// Date row: when it was promised back
  ///
  /// In en, this message translates to:
  /// **'Promised'**
  String get promised;

  /// Date row
  ///
  /// In en, this message translates to:
  /// **'Handed back'**
  String get handedBack;

  /// Who is working on it
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get technician;

  /// Value where nobody is assigned
  ///
  /// In en, this message translates to:
  /// **'nobody yet'**
  String get nobodyYet;

  /// Value for a date nobody filled in
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get notSet;

  /// Banner on a closed order
  ///
  /// In en, this message translates to:
  /// **'Handed back on {date}. Nothing more is owed on it.'**
  String handedBackOn(String date);

  /// Section heading on an order
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Why Completed is missing from the status list
  ///
  /// In en, this message translates to:
  /// **'Completed is not here for anyone — a phone goes back by passing the pre-delivery checklist below.'**
  String get completedIsNotHere;

  /// Snack bar after a status change
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusNamed(String status);

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Pre-delivery checklist'**
  String get preDeliveryChecklist;

  /// When the checklist is empty
  ///
  /// In en, this message translates to:
  /// **'No checklist is set in Settings, so there is nothing to check before giving the phone back.'**
  String get noChecklistConfigured;

  /// Snack bar after taking a repair in
  ///
  /// In en, this message translates to:
  /// **'Saved {what} — job card queued to print'**
  String savedJobCard(String what);

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Take in a repair'**
  String get takeInARepair;

  /// Form sheet title when editing
  ///
  /// In en, this message translates to:
  /// **'Edit {what}'**
  String editNamed(String what);

  /// Helper under the phone field
  ///
  /// In en, this message translates to:
  /// **'Finds whoever has been here before'**
  String get findsWhoeverBeenHere;

  /// Helper for a pattern lock
  ///
  /// In en, this message translates to:
  /// **'Pattern, as 1-2-3-6-9'**
  String get patternAs;

  /// Field label for a PIN or password
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// Heading over the accessory chips
  ///
  /// In en, this message translates to:
  /// **'Left with the device'**
  String get leftWithTheDevice;

  /// Search box above the repair complaints row
  ///
  /// In en, this message translates to:
  /// **'Type to find an issue'**
  String get findAnIssue;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Issues & complaints'**
  String get issuesAndComplaints;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'What the customer said'**
  String get whatTheCustomerSaid;

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Estimate & schedule'**
  String get estimateAndSchedule;

  /// Running total on the intake form
  ///
  /// In en, this message translates to:
  /// **'Costs ₹{costs} · profit at the estimate ₹{profit}'**
  String costsProfitNamed(String costs, String profit);

  /// Date field label
  ///
  /// In en, this message translates to:
  /// **'Device came in'**
  String get deviceCameIn;

  /// Date field label
  ///
  /// In en, this message translates to:
  /// **'Promised to the customer'**
  String get promisedToCustomer;

  /// When a phone number matches no customer
  ///
  /// In en, this message translates to:
  /// **'Nobody in the book on that number — the order will carry the number and the name typed here.'**
  String get nobodyOnThatNumber;

  /// Service list: the read failed
  ///
  /// In en, this message translates to:
  /// **'Service orders could not be loaded'**
  String get serviceOrdersCouldNotLoad;

  /// Search box in the service list
  ///
  /// In en, this message translates to:
  /// **'Job no., name, phone or IMEI'**
  String get searchServiceOrders;

  /// Subtitle on an order with no complaint
  ///
  /// In en, this message translates to:
  /// **'No complaint recorded'**
  String get noComplaintRecorded;

  /// Subtitle of a date field nobody has filled in
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSetTitle;

  /// Totals over the second-hand list
  ///
  /// In en, this message translates to:
  /// **'{count} on hand · cost ₹{cost} · asking ₹{asking}'**
  String stockSummary(String count, String cost, String asking);

  /// Empty due-payments list
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed'**
  String get nothingOutstanding;

  /// Empty due-payments list
  ///
  /// In en, this message translates to:
  /// **'Financed sales are not counted here — those customers owe the shop nothing.'**
  String get financedNotCountedHere;

  /// Heading over the due-payments list
  ///
  /// In en, this message translates to:
  /// **'₹{total} owed by {count, plural, =1{1 customer} other{{count} customers}}'**
  String owedByCustomers(String total, int count);

  /// Under the due-payments heading
  ///
  /// In en, this message translates to:
  /// **'Financed sales are not here. The customer owes nothing, and what the finance company pays you is kept separately.'**
  String get financedNotHere;

  /// How long a balance has been outstanding
  ///
  /// In en, this message translates to:
  /// **'oldest {days, plural, =1{1 day} other{{days} days}}'**
  String oldestDays(int days);

  /// A bill line in due payments
  ///
  /// In en, this message translates to:
  /// **'₹{total} billed · ₹{paid} paid · {method}'**
  String billedPaidMethod(String total, String paid, String method);

  /// Button in due payments
  ///
  /// In en, this message translates to:
  /// **'Open the customer'**
  String get openTheCustomer;

  /// The bill record is gone
  ///
  /// In en, this message translates to:
  /// **'No sale {id}'**
  String noSale(String id);

  /// Status line on a draft bill
  ///
  /// In en, this message translates to:
  /// **'Draft — nothing has come off the shelf'**
  String get draftNothingOffShelf;

  /// Status of a finished bill
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedStatus;

  /// Status of a cancelled bill
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledStatus;

  /// Status chip on a bill
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftStatus;

  /// Short status chip on a bill
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneStatus;

  /// Section heading on a bill
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// Section heading: the totals
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// Bill row before discount
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get gross;

  /// Bill row
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// Bill row
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Bill row
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// Bill row
  ///
  /// In en, this message translates to:
  /// **'From the wallet'**
  String get fromTheWallet;

  /// Bill row
  ///
  /// In en, this message translates to:
  /// **'Customer owes'**
  String get customerOwes;

  /// Bill row
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// Value where a financier pays the rest
  ///
  /// In en, this message translates to:
  /// **'nothing — financed through {method}'**
  String nothingFinancedThrough(String method);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Finish this bill'**
  String get finishThisBill;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Collect ₹{amount}'**
  String collectAmount(Object amount);

  /// Button and dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel this bill'**
  String get cancelThisBill;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Print bill'**
  String get printInvoice;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Bill {number} is waiting to print'**
  String invoiceQueued(String number);

  /// Snack bar after a part payment
  ///
  /// In en, this message translates to:
  /// **'Collected ₹{amount} — ₹{remaining} still owed'**
  String collectedStillOwed(String amount, String remaining);

  /// Snack bar after the final payment
  ///
  /// In en, this message translates to:
  /// **'Collected ₹{amount}. Fully paid'**
  String collectedSettled(String amount);

  /// Snack bar after cancelling a completed bill
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The phones and products are back on the shelf'**
  String get cancelledHandsetsBack;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Draft cancelled'**
  String get draftCancelled;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Collect from the customer'**
  String get collectFromCustomer;

  /// Helper in the collect dialog
  ///
  /// In en, this message translates to:
  /// **'₹{owed} owed — part payments are fine'**
  String owedPartPaymentsFine(String owed);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;

  /// In the cancel dialog for a completed bill
  ///
  /// In en, this message translates to:
  /// **'The phones and products on this bill go back on the shelf. The bill itself is kept, marked cancelled.'**
  String get handsetsGoBack;

  /// In the cancel dialog for a draft
  ///
  /// In en, this message translates to:
  /// **'Nothing has come off the shelf, so there is nothing to put back.'**
  String get nothingToPutBack;

  /// Field label asking for a reason
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get why;

  /// Helper under a reason field
  ///
  /// In en, this message translates to:
  /// **'Goes on the record'**
  String get goesOnTheRecord;

  /// Button that cancels a cancellation
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// Snack bar after saving a draft bill
  ///
  /// In en, this message translates to:
  /// **'Kept as a draft — nothing has come off the shelf'**
  String get keptAsDraft;

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSaleTitle;

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get editBill;

  /// Tooltip on the X of the bill sheet
  ///
  /// In en, this message translates to:
  /// **'Close without saving'**
  String get closeWithoutSaving;

  /// Button on the bill
  ///
  /// In en, this message translates to:
  /// **'Add from stock'**
  String get addFromStock;

  /// Button: a free-text bill line
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get addALine;

  /// Payment method field
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Paid at the counter'**
  String get paidAtTheCounter;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Also from the wallet'**
  String get ofWhichFromWallet;

  /// Helper under the wallet field
  ///
  /// In en, this message translates to:
  /// **'Wallet holds ₹{balance} — covers ₹{covers} of this bill'**
  String walletCovers(String balance, String covers);

  /// Form section
  ///
  /// In en, this message translates to:
  /// **'Bill summary'**
  String get billSummary;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Keep as draft'**
  String get keepAsDraft;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Complete sale'**
  String get completeSale;

  /// When a phone number matches no customer
  ///
  /// In en, this message translates to:
  /// **'Nobody in the book on that number — the bill will carry the number typed here.'**
  String get nobodyOnThatNumberBill;

  /// Heading in the stock picker
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// Empty stock picker
  ///
  /// In en, this message translates to:
  /// **'Nothing sellable in second-hand stock.'**
  String get nothingSellable;

  /// Heading over handsets on the bench or sold
  ///
  /// In en, this message translates to:
  /// **'Not sellable'**
  String get notSellable;

  /// Sale list: the read failed
  ///
  /// In en, this message translates to:
  /// **'Sales could not be loaded'**
  String get salesCouldNotBeLoaded;

  /// Search box in the sale list
  ///
  /// In en, this message translates to:
  /// **'Bill, customer or IMEI'**
  String get searchSales;

  /// Tab in the sale list
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get drafts;

  /// Tab in a list
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Banner over the sale list
  ///
  /// In en, this message translates to:
  /// **'₹{amount} owed by customers'**
  String owedByCustomersShort(String amount);

  /// Empty sale list
  ///
  /// In en, this message translates to:
  /// **'No bills here yet'**
  String get noBillsHereYet;

  /// Subtitle on a financed bill
  ///
  /// In en, this message translates to:
  /// **'₹{total} · financed, customer owes nothing'**
  String financedOwesNothing(String total);

  /// Snack bar after saving a draft bill
  ///
  /// In en, this message translates to:
  /// **'Kept as a draft — nothing has come off the shelf ({count, plural, =1{1 item} other{{count} items}})'**
  String keptAsDraftItems(int count);

  /// Added to the completed-bill snack bar
  ///
  /// In en, this message translates to:
  /// **', ₹{balance} still owed'**
  String billStillOwed(String balance);

  /// Button on the bill that adds a product line
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get addAProductLine;

  /// Form section on the bill
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// The enquiry record is gone
  ///
  /// In en, this message translates to:
  /// **'No enquiry {id}'**
  String noEnquiry(String id);

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Who asked'**
  String get whoAsked;

  /// Who recorded the enquiry
  ///
  /// In en, this message translates to:
  /// **'Taken by'**
  String get takenBy;

  /// Section heading and field label
  ///
  /// In en, this message translates to:
  /// **'What they asked'**
  String get whatTheyAsked;

  /// Field label: the subject of an enquiry
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'In their words'**
  String get inTheirWords;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Their budget'**
  String get theirBudget;

  /// Value where no budget was given
  ///
  /// In en, this message translates to:
  /// **'they did not say'**
  String get theyDidNotSay;

  /// Money row
  ///
  /// In en, this message translates to:
  /// **'Quoted'**
  String get quoted;

  /// Value where nothing was quoted
  ///
  /// In en, this message translates to:
  /// **'not quoted'**
  String get notQuoted;

  /// Warning when a quote is over budget
  ///
  /// In en, this message translates to:
  /// **'Quoted ₹{quoted} against a ₹{budget} budget.'**
  String quotedAgainstBudget(String quoted, String budget);

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get followUp;

  /// Date row
  ///
  /// In en, this message translates to:
  /// **'Asked on'**
  String get askedOn;

  /// Date row
  ///
  /// In en, this message translates to:
  /// **'Ring back'**
  String get ringBack;

  /// Date row
  ///
  /// In en, this message translates to:
  /// **'Dealt with'**
  String get dealtWith;

  /// The sale or repair an enquiry turned into
  ///
  /// In en, this message translates to:
  /// **'What it became'**
  String get whatItBecame;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Set a follow-up'**
  String get setAFollowUp;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Change the follow-up'**
  String get changeTheFollowUp;

  /// Snack bar after setting a follow-up
  ///
  /// In en, this message translates to:
  /// **'Ring back on {date}'**
  String ringBackOn(String date);

  /// Snack bar after saving an enquiry
  ///
  /// In en, this message translates to:
  /// **'Saved: {what}'**
  String savedColon(String what);

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Record an enquiry'**
  String get recordAnEnquiry;

  /// Form sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit enquiry'**
  String get editEnquiry;

  /// Helper under the phone field
  ///
  /// In en, this message translates to:
  /// **'The point of recording this is ringing them back'**
  String get pointIsRingingBack;

  /// Helper under the question field
  ///
  /// In en, this message translates to:
  /// **'In their words where you can — this is what makes the record worth keeping'**
  String get inTheirWordsHelp;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Brand, if they named one'**
  String get brandIfNamed;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Model, if they named one'**
  String get modelIfNamed;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'What they said they would spend'**
  String get whatTheyWouldSpend;

  /// Helper under the budget field
  ///
  /// In en, this message translates to:
  /// **'Leave empty if they did not say'**
  String get leaveEmptyIfNotSaid;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'What they were quoted'**
  String get whatTheyWereQuoted;

  /// Date field on the enquiry form
  ///
  /// In en, this message translates to:
  /// **'Ring them back on'**
  String get ringThemBackOn;

  /// Under an empty follow-up date
  ///
  /// In en, this message translates to:
  /// **'Not set — this will not come up again on its own'**
  String get notSetWillNotComeUp;

  /// Tooltip on the clear-date button
  ///
  /// In en, this message translates to:
  /// **'No follow-up needed'**
  String get noFollowUpNeeded;

  /// Enquiry list: the read failed
  ///
  /// In en, this message translates to:
  /// **'Enquiries could not be loaded'**
  String get enquiriesCouldNotLoad;

  /// Search box in the enquiry list
  ///
  /// In en, this message translates to:
  /// **'Name, number or phone'**
  String get searchEnquiries;

  /// Button that records an enquiry
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// Subtitle on an enquiry row
  ///
  /// In en, this message translates to:
  /// **'No follow-up set'**
  String get noFollowUpSet;

  /// Subtitle on an enquiry row
  ///
  /// In en, this message translates to:
  /// **'Ring back {when}'**
  String ringBackNamed(String when);

  /// Note on the scanner screen
  ///
  /// In en, this message translates to:
  /// **'Camera scanning is not wired up yet. Type or paste the number — the same rules apply either way.'**
  String get cameraNotWired;

  /// Field label on the scanner
  ///
  /// In en, this message translates to:
  /// **'Label number or IMEI'**
  String get labelNumberOrImei;

  /// Helper under the scanner field
  ///
  /// In en, this message translates to:
  /// **'A shop label is five digits; an IMEI is fourteen to sixteen'**
  String get labelIsFiveDigits;

  /// Button on the scanner
  ///
  /// In en, this message translates to:
  /// **'Look it up'**
  String get lookItUp;

  /// Scan result
  ///
  /// In en, this message translates to:
  /// **'Label {number} is not in the registry'**
  String labelNotInRegistry(String number);

  /// Scan result detail
  ///
  /// In en, this message translates to:
  /// **'Nothing has been printed under that number. Check the number on the sticker, or look it up in the registry.'**
  String get nothingPrintedUnder;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Open the registry'**
  String get openTheRegistry;

  /// Scan result
  ///
  /// In en, this message translates to:
  /// **'Not a number this shop uses'**
  String get notANumberShopUses;

  /// Scan result detail
  ///
  /// In en, this message translates to:
  /// **'Nothing was scanned.'**
  String get nothingWasScanned;

  /// Scan result detail
  ///
  /// In en, this message translates to:
  /// **'Scanned \"{raw}\". Shop labels are five digits and an IMEI is fourteen to sixteen — this is neither, so it is probably a barcode off a retail box.'**
  String scannedNeither(String raw);

  /// Where a label snapshot has no title
  ///
  /// In en, this message translates to:
  /// **'No title on the label'**
  String get noTitleOnLabel;

  /// When a label is out of date
  ///
  /// In en, this message translates to:
  /// **'Changed since this sticker was printed — the values above are the current ones.'**
  String get changedSincePrinted;

  /// Unreadable label kind
  ///
  /// In en, this message translates to:
  /// **'This label was printed by a version of the app this one does not understand, so there is nowhere to open. What is shown above is what was printed.'**
  String get printedByNewerBuild;

  /// The record was deleted
  ///
  /// In en, this message translates to:
  /// **'The record behind this label is gone. What is shown above is what was printed on it.'**
  String get recordBehindLabelGone;

  /// TAC lookup found nothing
  ///
  /// In en, this message translates to:
  /// **'Not in the device table — the brand and model will need typing in.'**
  String get notInDeviceTable;

  /// TAC lookup result
  ///
  /// In en, this message translates to:
  /// **'Looks like a {device}. The form opens with that filled in, and stays editable.'**
  String looksLikeDevice(String device);

  /// Scanning an IMEI in label mode
  ///
  /// In en, this message translates to:
  /// **'That is a factory IMEI, not a shop label — length alone tells them apart.'**
  String get factoryImeiNotLabel;

  /// Label registry: the read failed
  ///
  /// In en, this message translates to:
  /// **'The label registry could not be loaded'**
  String get registryCouldNotLoad;

  /// Explains the label counter
  ///
  /// In en, this message translates to:
  /// **'Numbers come off one counter for the whole shop, so two people assigning at the same moment cannot get the same one. Labels start at 26001.'**
  String get oneCounterExplainer;

  /// Search box in the registry
  ///
  /// In en, this message translates to:
  /// **'Label number or item'**
  String get searchLabels;

  /// Empty registry
  ///
  /// In en, this message translates to:
  /// **'Nothing printed yet. A label is assigned from a record — open a handset or a repair and print one there.'**
  String get nothingPrintedYet;

  /// Registry search found nothing
  ///
  /// In en, this message translates to:
  /// **'No label matching \"{query}\"'**
  String noLabelMatching(String query);

  /// A label whose kind this build does not know
  ///
  /// In en, this message translates to:
  /// **'Cannot read the type'**
  String get unreadableKind;

  /// How many times a label was reprinted
  ///
  /// In en, this message translates to:
  /// **'reprinted {count}×'**
  String reprintedTimes(String count);

  /// Which fields changed since printing
  ///
  /// In en, this message translates to:
  /// **'Sticker out of date: {fields}'**
  String stickerOutOfDate(String fields);

  /// On a registry row whose record was deleted
  ///
  /// In en, this message translates to:
  /// **'Record gone — showing what was printed'**
  String get recordGoneShowingPrinted;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Open the record'**
  String get openTheRecord;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Label {number} sent to the printer'**
  String labelSentToPrinter(String number);

  /// Public scan page, unknown label
  ///
  /// In en, this message translates to:
  /// **'No phone has that number. If this is a sticker from the shop, tell the number at the counter.'**
  String get nothingRegisteredUnder;

  /// Row on the public scan page
  ///
  /// In en, this message translates to:
  /// **'What this is'**
  String get whatThisIs;

  /// Row on the public scan page
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// Public scan page
  ///
  /// In en, this message translates to:
  /// **'Some details have changed since this label was printed. What is shown here is current.'**
  String get someDetailsChanged;

  /// Public scan page
  ///
  /// In en, this message translates to:
  /// **'Shown as the shop saved it.'**
  String get shownAsRecorded;

  /// Public scan page
  ///
  /// In en, this message translates to:
  /// **'This is what was printed on the label. Please ask at the counter for anything more.'**
  String get askAtTheCounter;

  /// Enquiry conversion line
  ///
  /// In en, this message translates to:
  /// **'{open} open · nothing closed yet'**
  String openNothingClosed(String open);

  /// Stale label on the scanner
  ///
  /// In en, this message translates to:
  /// **'Changed since this sticker was printed: {fields}. The values above are the current ones.'**
  String changedSinceStickerFields(String fields);

  /// Scanning an IMEI in label mode
  ///
  /// In en, this message translates to:
  /// **'That is a factory IMEI, not a shop label — length alone tells them apart. Did you mean to start an intake?'**
  String get factoryImeiIntake;

  /// Warning over a report with unreadable areas
  ///
  /// In en, this message translates to:
  /// **'These figures are short: {areas} could not be read. Do not file this report.'**
  String figuresAreShort(String areas);

  /// Reports section heading
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Bills completed'**
  String get billsCompleted;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Bills cancelled'**
  String get billsCancelled;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Jobs taken in'**
  String get jobsTakenIn;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Jobs completed'**
  String get jobsCompleted;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Handsets bought'**
  String get handsetsBought;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Handsets sold'**
  String get handsetsSold;

  /// Activity row
  ///
  /// In en, this message translates to:
  /// **'Customers added'**
  String get customersAdded;

  /// Reports card heading
  ///
  /// In en, this message translates to:
  /// **'How the handset margin is made up'**
  String get howMarginMadeUp;

  /// Reports card line
  ///
  /// In en, this message translates to:
  /// **'Sold for ₹{amount}'**
  String soldForAmount(String amount);

  /// Reports card line
  ///
  /// In en, this message translates to:
  /// **'Cost ₹{amount} — purchase, repairs and anything else spent'**
  String costPurchaseRepairs(String amount);

  /// Empty report
  ///
  /// In en, this message translates to:
  /// **'Nothing happened in this period.'**
  String get nothingHappened;

  /// Under a report figure
  ///
  /// In en, this message translates to:
  /// **'from {count, plural, =1{1 record} other{{count} records}}'**
  String fromRecords(int count);

  /// Named in the unreadable-areas warning
  ///
  /// In en, this message translates to:
  /// **'sales'**
  String get areaSales;

  /// Named in the unreadable-areas warning
  ///
  /// In en, this message translates to:
  /// **'service orders'**
  String get areaServiceOrders;

  /// Named in the unreadable-areas warning
  ///
  /// In en, this message translates to:
  /// **'second-hand stock'**
  String get areaSecondHandStock;

  /// Named in the unreadable-areas warning
  ///
  /// In en, this message translates to:
  /// **'customers'**
  String get areaCustomers;

  /// Staff page without Firebase
  ///
  /// In en, this message translates to:
  /// **'Staff cannot be managed while the app is offline — this page reads and writes the shop itself.'**
  String get staffOffline;

  /// Heading on the staff page
  ///
  /// In en, this message translates to:
  /// **'{count} working here'**
  String workingHere(String count);

  /// Staff page section
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get invited;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// Empty invite list
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting to join'**
  String get nobodyWaitingToJoin;

  /// Subtitle of a pending invite
  ///
  /// In en, this message translates to:
  /// **'{role} · waiting for them to sign in or create an account with this email'**
  String claimedOnFirstSignIn(String role);

  /// Tooltip on an invite
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Invite somebody'**
  String get inviteSomebody;

  /// Helper under the invite email
  ///
  /// In en, this message translates to:
  /// **'They claim it the first time they sign in'**
  String get claimFirstSignIn;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Saved. No email is sent. Ask them to open the app with {email}: tap \"Create account\" if they are new, or \"Sign in\" if they already have an account. A person who works at another shop can join this one only after leaving that shop.'**
  String inviteSentTo(String email);

  /// A shop role
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// A shop role
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// Badge on the shop's owner
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// Badge on your own row
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// Menu item that changes somebody's role
  ///
  /// In en, this message translates to:
  /// **'Make {role}'**
  String makeRole(String role);

  /// Menu item
  ///
  /// In en, this message translates to:
  /// **'Remove from shop'**
  String get removeFromShop;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Role changed'**
  String get roleChanged;

  /// Confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeNamed(String name);

  /// Confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'They lose access to this shop straight away. Their work stays on the records they made.'**
  String get loseAccessNow;

  /// Button that cancels a removal
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get removed;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// On the create-shop page
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// Explains tenant isolation on shop setup
  ///
  /// In en, this message translates to:
  /// **'Everything this app records — stock, customers, sales, repairs — belongs to your shop and is visible only to you and the staff you add.'**
  String get everythingBelongsToShop;

  /// Helper under the shop name
  ///
  /// In en, this message translates to:
  /// **'Goes on every bill and job card'**
  String get goesOnEveryBill;

  /// Helper under GSTIN
  ///
  /// In en, this message translates to:
  /// **'Printed on bills if you have one. Can stay empty.'**
  String get gstinOptional;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Create the shop'**
  String get createTheShop;

  /// Under the create-shop button
  ///
  /// In en, this message translates to:
  /// **'You can change any of this later in Settings, and add staff by their email address.'**
  String get changeLaterInSettings;

  /// Settings: the read failed
  ///
  /// In en, this message translates to:
  /// **'Settings could not be loaded'**
  String get settingsCouldNotLoad;

  /// Settings heading
  ///
  /// In en, this message translates to:
  /// **'These lists grow by themselves'**
  String get listsGrowThemselves;

  /// Explains self-growing option lists
  ///
  /// In en, this message translates to:
  /// **'If you type something new in a form, it is added to the list, so the next person can pick it. Use this page to tidy up: remove what the shop no longer uses, or fix a wrong spelling.'**
  String get listsGrowExplainer;

  /// An empty option list
  ///
  /// In en, this message translates to:
  /// **'Empty. The next value typed into a form will start it off again.'**
  String get emptyWillStartAgain;

  /// Hint in the add-value field
  ///
  /// In en, this message translates to:
  /// **'Add to {list}'**
  String addToList(String list);

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Added \"{value}\"'**
  String addedValue(String value);

  /// Confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Remove \"{value}\"?'**
  String removeValue(String value);

  /// Confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'It stops being offered in forms. Records that already use it are not changed.'**
  String get stopsBeingOffered;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Removed \"{value}\"'**
  String removedValue(String value);

  /// Settings section
  ///
  /// In en, this message translates to:
  /// **'Models, by brand'**
  String get modelsByBrand;

  /// Empty brand list
  ///
  /// In en, this message translates to:
  /// **'No brands yet.'**
  String get noBrandsYet;

  /// Empty model list
  ///
  /// In en, this message translates to:
  /// **'None yet. The next model typed in under this brand will land here.'**
  String get noModelsUnderBrand;

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Removed \"{model}\" from {brand}'**
  String removedModelFrom(String model, String brand);

  /// Hint in the add-model field
  ///
  /// In en, this message translates to:
  /// **'Add a model under {brand}'**
  String addModelUnder(String brand);

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Added \"{value}\" under {brand}'**
  String addedUnderBrand(String value, String brand);

  /// Settings section hint
  ///
  /// In en, this message translates to:
  /// **'Every item has to be ticked before a repair can be handed back. The order is the order somebody works through the phone.'**
  String get checklistHint;

  /// Empty checklist warning
  ///
  /// In en, this message translates to:
  /// **'Empty, so there is nothing to verify and any repair can be handed back.'**
  String get checklistEmpty;

  /// Drawer header when nobody is signed in
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get signedOut;

  /// Router error page title
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// Router error page
  ///
  /// In en, this message translates to:
  /// **'No screen for {uri}'**
  String noScreenFor(String uri);

  /// App bar on the public scan page
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get labelTitle;

  /// Settings section hint
  ///
  /// In en, this message translates to:
  /// **'Offered on an intake once a brand is chosen — only that brand\'s models.'**
  String get modelsOfferedHint;

  /// How many models a brand has
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 model} other{{count} models}}'**
  String modelCount(int count);

  /// Empty checklist warning
  ///
  /// In en, this message translates to:
  /// **'Empty, so there is nothing to verify and any repair can be handed back once it has been charged.'**
  String get checklistEmptyCharged;

  /// Snack bar when a value is a duplicate
  ///
  /// In en, this message translates to:
  /// **'\"{value}\" is already on the list'**
  String alreadyOnTheList(String value);

  /// Snack bar when a model is a duplicate
  ///
  /// In en, this message translates to:
  /// **'\"{value}\" is already under {brand}'**
  String alreadyUnderBrand(String value, String brand);

  /// A handset that can be sold
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get stateInStock;

  /// A handset on the bench
  ///
  /// In en, this message translates to:
  /// **'Being repaired'**
  String get stateBeingRepaired;

  /// A handset that has gone out
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get stateSold;

  /// Stock tab
  ///
  /// In en, this message translates to:
  /// **'Repairing'**
  String get tabRepairing;

  /// Product tab: low or out of stock
  ///
  /// In en, this message translates to:
  /// **'To order'**
  String get tabToOrder;

  /// Product tab and stock level
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get tabOutOfStock;

  /// Stock level
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get levelLow;

  /// Service and enquiry tab
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tabOpen;

  /// Service tab
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get tabDueToday;

  /// Service tab
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get tabOverdue;

  /// Service status: just taken in
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get statusReceived;

  /// Service status
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// Service status
  ///
  /// In en, this message translates to:
  /// **'Parts awaiting'**
  String get statusPartsAwaiting;

  /// Service status
  ///
  /// In en, this message translates to:
  /// **'Awaiting customer approval'**
  String get statusAwaitingApproval;

  /// Service status: handed back
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// Service status: came back with a complaint
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get statusReturned;

  /// Enquiry tab
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get tabDueTodayLower;

  /// Enquiry tab: became business
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get tabWon;

  /// What a label is stuck to
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get kindProduct;

  /// What a label is stuck to
  ///
  /// In en, this message translates to:
  /// **'Second-hand handset'**
  String get kindSecondHand;

  /// What a label is stuck to
  ///
  /// In en, this message translates to:
  /// **'Service order'**
  String get kindServiceOrder;

  /// What a label is stuck to
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get kindSale;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get optionBrands;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get optionSuppliers;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get optionColours;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Product categories'**
  String get optionCategories;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Complaint types'**
  String get optionComplaintTypes;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Accessories left with a device'**
  String get optionAccessories;

  /// Settings list
  ///
  /// In en, this message translates to:
  /// **'Lock types'**
  String get optionLockTypes;

  /// Button on a scan result
  ///
  /// In en, this message translates to:
  /// **'Open the {kind}'**
  String openTheKind(String kind);

  /// Field label while signing up
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// Tooltip on a checklist item
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// Tooltip on a checklist item
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// Settings section
  ///
  /// In en, this message translates to:
  /// **'Label printer'**
  String get labelPrinter;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Print server address'**
  String get printServerAddress;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get saveAddress;

  /// Field label for a quantity
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get howMany;

  /// Helper under a reason field
  ///
  /// In en, this message translates to:
  /// **'Required — it goes in the history'**
  String get requiredGoesInHistory;

  /// What the app thinks is on the shelf
  ///
  /// In en, this message translates to:
  /// **'Recorded: {count}'**
  String recordedCount(String count);

  /// Field label in a stock take
  ///
  /// In en, this message translates to:
  /// **'Counted on the shelf'**
  String get countedOnShelf;

  /// Helper in a stock take
  ///
  /// In en, this message translates to:
  /// **'The change is saved in the history'**
  String get differenceGoesInHistory;

  /// Button in a stock take
  ///
  /// In en, this message translates to:
  /// **'Correct it'**
  String get correctIt;

  /// Button in the cancel dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel the bill'**
  String get cancelTheBill;

  /// Heading in the product picker
  ///
  /// In en, this message translates to:
  /// **'On the shelf'**
  String get onTheShelf;

  /// Empty product picker
  ///
  /// In en, this message translates to:
  /// **'Nothing in new-goods stock.'**
  String get nothingInNewGoods;

  /// Subtitle of an out-of-stock product
  ///
  /// In en, this message translates to:
  /// **'None on the shelf'**
  String get noneOnTheShelf;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'What is being charged?'**
  String get whatIsBeingCharged;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Final price'**
  String get finalPrice;

  /// Helper under the final price
  ///
  /// In en, this message translates to:
  /// **'Zero is allowed — a goodwill repair is a decision'**
  String get zeroIsAllowed;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Returned without being repaired'**
  String get returnedWithoutRepair;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Return it'**
  String get returnIt;

  /// Section heading on an enquiry
  ///
  /// In en, this message translates to:
  /// **'What came of it'**
  String get whatCameOfIt;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'What did this become?'**
  String get whatDidThisBecome;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Sale, repair, or a note'**
  String get saleRepairOrNote;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Mark won'**
  String get markWon;

  /// Button on a scan result
  ///
  /// In en, this message translates to:
  /// **'Start a repair'**
  String get startARepair;

  /// Button on a scan result
  ///
  /// In en, this message translates to:
  /// **'Buy this handset'**
  String get buyThisHandset;

  /// Scanner: a scanned IMEI is on a phone in stock
  ///
  /// In en, this message translates to:
  /// **'This phone is in your shop'**
  String get scanInShop;

  /// Scanner: button
  ///
  /// In en, this message translates to:
  /// **'Open this phone'**
  String get scanOpenPhone;

  /// Scanner: earlier sold records of the scanned phone
  ///
  /// In en, this message translates to:
  /// **'Your shop had this phone before'**
  String get scanHadBefore;

  /// Scanner: repairs with the scanned IMEI
  ///
  /// In en, this message translates to:
  /// **'Repairs on this phone'**
  String get scanRepairsBefore;

  /// Scanner: nothing in the shop has the scanned IMEI
  ///
  /// In en, this message translates to:
  /// **'This phone is not in your shop.'**
  String get scanNotInShop;

  /// Scanner: a scanned barcode is a product
  ///
  /// In en, this message translates to:
  /// **'This product is in your shop'**
  String get scanProductFound;

  /// Scanner: button
  ///
  /// In en, this message translates to:
  /// **'Open this product'**
  String get scanOpenProduct;

  /// Button on a purchase
  ///
  /// In en, this message translates to:
  /// **'Print declaration'**
  String get printDeclaration;

  /// Dialog title when marking a handset sold
  ///
  /// In en, this message translates to:
  /// **'What did it go out at?'**
  String get whatDidItGoOutAt;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Sold price'**
  String get soldPrice;

  /// Field label on a free-text bill line
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get whatItIsLine;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// Button that completes a repair
  ///
  /// In en, this message translates to:
  /// **'Hand the phone back'**
  String get handThePhoneBack;

  /// More row on a customer's repair: the shop buys the phone into second-hand stock
  ///
  /// In en, this message translates to:
  /// **'Buy this phone'**
  String get buyThisPhone;

  /// Said when Buy this phone is tapped on a repair that is still open
  ///
  /// In en, this message translates to:
  /// **'Finish this repair first: hand the phone back, or mark it returned unrepaired, so its bill is settled. Then buy the phone.'**
  String get buyPhoneCloseFirst;

  /// Said when Buy this phone is tapped and a phone with the same IMEI is in stock, not sold
  ///
  /// In en, this message translates to:
  /// **'This phone is already in your stock'**
  String get buyPhoneAlreadyInStock;

  /// Notes of a phone bought from a repair customer
  ///
  /// In en, this message translates to:
  /// **'Bought from repair job {ref}'**
  String boughtFromRepair(String ref);

  /// Notes of a phone bought from a repair customer, with what it came in for
  ///
  /// In en, this message translates to:
  /// **'Bought from repair job {ref}. It came in for: {faults}'**
  String boughtFromRepairFor(String ref, String faults);

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Returned unrepaired'**
  String get returnedUnrepaired;

  /// Snack bar after setting the final price
  ///
  /// In en, this message translates to:
  /// **'Charging ₹{amount}'**
  String chargingAmount(String amount);

  /// Snack bar
  ///
  /// In en, this message translates to:
  /// **'Returned to the customer'**
  String get returnedToCustomer;

  /// No description provided for @helpWhatIsThis.
  ///
  /// In en, this message translates to:
  /// **'What is this?'**
  String get helpWhatIsThis;

  /// No description provided for @helpGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get helpGotIt;

  /// No description provided for @fieldVariant.
  ///
  /// In en, this message translates to:
  /// **'Storage / RAM'**
  String get fieldVariant;

  /// No description provided for @fieldAskingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get fieldAskingPrice;

  /// No description provided for @fieldSellerName.
  ///
  /// In en, this message translates to:
  /// **'Seller\'s name'**
  String get fieldSellerName;

  /// No description provided for @fieldSellerPhone.
  ///
  /// In en, this message translates to:
  /// **'Seller\'s phone number'**
  String get fieldSellerPhone;

  /// No description provided for @checkWorks.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get checkWorks;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Check each part'**
  String get checklistTitle;

  /// No description provided for @gradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get gradeTitle;

  /// No description provided for @profitTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profit'**
  String get profitTitle;

  /// No description provided for @lossTitle.
  ///
  /// In en, this message translates to:
  /// **'You will lose'**
  String get lossTitle;

  /// No description provided for @helpStockTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the colours mean'**
  String get helpStockTabsTitle;

  /// No description provided for @helpBrand.
  ///
  /// In en, this message translates to:
  /// **'The company that made the phone. Example: Samsung, Vivo, Apple. It is written on the back of the phone. Tap a name below to fill it quickly.'**
  String get helpBrand;

  /// No description provided for @helpModel.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s model name. Example: Galaxy A54, Y21. Find it in Settings > About phone.'**
  String get helpModel;

  /// No description provided for @helpColour.
  ///
  /// In en, this message translates to:
  /// **'The colour of the phone\'s back. Example: Black, Blue. Helps find the right phone on the shelf.'**
  String get helpColour;

  /// No description provided for @helpImei.
  ///
  /// In en, this message translates to:
  /// **'A 15-digit number that belongs to this phone only. Dial *#06# on the phone to see it. Copy it from the phone, not the box, because the box may belong to a different phone. Police use this number to find stolen phones.'**
  String get helpImei;

  /// No description provided for @helpImei2.
  ///
  /// In en, this message translates to:
  /// **'Phones with two SIM slots have a second IMEI. *#06# shows both. Leave empty if there is only one.'**
  String get helpImei2;

  /// No description provided for @helpSerial.
  ///
  /// In en, this message translates to:
  /// **'The maker\'s serial number, found in Settings > About phone. Not needed for most phones — fill it if you have it.'**
  String get helpSerial;

  /// No description provided for @helpPaid.
  ///
  /// In en, this message translates to:
  /// **'The money you gave the person who sold you this phone. Example: 6000. Only numbers, no ₹ sign.'**
  String get helpPaid;

  /// No description provided for @helpOtherCost.
  ///
  /// In en, this message translates to:
  /// **'Any other money spent on this phone that is not a repair. Example: auto fare to collect it, cleaning, a new cover. Leave empty if none.'**
  String get helpOtherCost;

  /// No description provided for @helpAsking.
  ///
  /// In en, this message translates to:
  /// **'The price you want to sell this phone for. The ring at the top shows your profit straight away; red means you lose money at this price. You can leave it empty: the phone then waits for a price and cannot be sold until it has one.'**
  String get helpAsking;

  /// No description provided for @helpProfit.
  ///
  /// In en, this message translates to:
  /// **'Selling price minus everything spent: what you paid, repairs and other costs. Green means profit, red means loss.'**
  String get helpProfit;

  /// No description provided for @helpRepairs.
  ///
  /// In en, this message translates to:
  /// **'Work done to make this phone ready to sell, and what it cost. Example: new battery ₹800. It is added to the cost, so the profit stays correct.'**
  String get helpRepairs;

  /// No description provided for @helpBench.
  ///
  /// In en, this message translates to:
  /// **'Turn this on if the phone needs repair before it is sold. You choose the fault, the technician and the day right away. Once the phone is saved it shows in Repairs, and it goes back on the shelf when the repair is done.'**
  String get helpBench;

  /// No description provided for @helpGrade.
  ///
  /// In en, this message translates to:
  /// **'A letter for how good the phone is. A: everything works. B: 1 to 3 things do not work. C: 4 or more do not work, or the screen was changed or has white spots. D: damaged, bent or iCloud locked. The app picks it from the checks. Tap a letter to choose it yourself.'**
  String get helpGrade;

  /// No description provided for @helpChecklist.
  ///
  /// In en, this message translates to:
  /// **'Everything starts as Working. Tap Not working only for what is broken. For questions like \"Display replaced\", tap Yes only if it is true.'**
  String get helpChecklist;

  /// No description provided for @helpPhotos.
  ///
  /// In en, this message translates to:
  /// **'Take photos of the phone. Only the front is needed. The rest help if the phone comes back: they prove what state it was in when you bought it.'**
  String get helpPhotos;

  /// No description provided for @helpSellerName.
  ///
  /// In en, this message translates to:
  /// **'Full name of the person who sold you this phone, as on their ID card.'**
  String get helpSellerName;

  /// No description provided for @helpSellerPhone.
  ///
  /// In en, this message translates to:
  /// **'The seller\'s 10-digit mobile number. Needed if the police ask about this phone later.'**
  String get helpSellerPhone;

  /// No description provided for @helpIdProof.
  ///
  /// In en, this message translates to:
  /// **'Which ID the seller showed, and its last 4 digits. Example: Aadhaar 4412. This protects the shop if the phone turns out to be stolen.'**
  String get helpIdProof;

  /// No description provided for @helpSigned.
  ///
  /// In en, this message translates to:
  /// **'Turn on after the seller has signed the paper saying the phone is theirs to sell. Needed to print the declaration.'**
  String get helpSigned;

  /// No description provided for @helpNotes.
  ///
  /// In en, this message translates to:
  /// **'Anything else to remember about this phone. Example: small scratch near the camera, comes with charger.'**
  String get helpNotes;

  /// No description provided for @helpSearchStock.
  ///
  /// In en, this message translates to:
  /// **'Type anything you know about the phone: brand, model, IMEI number, label number or the seller\'s name. The list shows only phones that match.'**
  String get helpSearchStock;

  /// No description provided for @helpStockTabs.
  ///
  /// In en, this message translates to:
  /// **'Green = in the shop. Orange label on a phone = it is being repaired. Kept long = in the shop 30 days or more. Tap a box to see only those phones.'**
  String get helpStockTabs;

  /// No description provided for @chkFrontCamera.
  ///
  /// In en, this message translates to:
  /// **'Front Camera (Clear dust)'**
  String get chkFrontCamera;

  /// No description provided for @chkRearCamera.
  ///
  /// In en, this message translates to:
  /// **'Rear Camera (Clear dust)'**
  String get chkRearCamera;

  /// No description provided for @chkFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint Sensor'**
  String get chkFingerprint;

  /// No description provided for @chkBatteryHealth.
  ///
  /// In en, this message translates to:
  /// **'Battery Health %'**
  String get chkBatteryHealth;

  /// No description provided for @newToShopList.
  ///
  /// In en, this message translates to:
  /// **'New — it will be added to your shop\'s list when you save'**
  String get newToShopList;

  /// No description provided for @pickBrandFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the brand first to see its models'**
  String get pickBrandFirst;

  /// Placeholder in an empty Device field, showing a real value from the shop's list
  ///
  /// In en, this message translates to:
  /// **'e.g. {example}'**
  String exampleHint(String example);

  /// No description provided for @wizStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String wizStepOf(String n, String total);

  /// No description provided for @wizPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get wizPhoto;

  /// No description provided for @wizPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get wizPhone;

  /// No description provided for @wizMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get wizMoney;

  /// No description provided for @wizPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the phone'**
  String get wizPhotoTitle;

  /// No description provided for @wizPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'The front of the phone, screen on, so anyone can see what it looks like.'**
  String get wizPhotoHint;

  /// No description provided for @wizPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Which phone is it?'**
  String get wizPhoneTitle;

  /// No description provided for @wizMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'How much money?'**
  String get wizMoneyTitle;

  /// No description provided for @wizSellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Who sold it to you?'**
  String get wizSellerTitle;

  /// No description provided for @wizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get wizNext;

  /// No description provided for @wizBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get wizBack;

  /// No description provided for @wizMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'Add more details'**
  String get wizMoreDetails;

  /// No description provided for @wizHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide extra details'**
  String get wizHideDetails;

  /// No description provided for @optionRam.
  ///
  /// In en, this message translates to:
  /// **'RAM'**
  String get optionRam;

  /// No description provided for @optionExpenseKinds.
  ///
  /// In en, this message translates to:
  /// **'Expense types'**
  String get optionExpenseKinds;

  /// No description provided for @optionRom.
  ///
  /// In en, this message translates to:
  /// **'Storage (ROM)'**
  String get optionRom;

  /// No description provided for @chkDisplayClarity.
  ///
  /// In en, this message translates to:
  /// **'Display Clarity'**
  String get chkDisplayClarity;

  /// No description provided for @chkWhiteSpots.
  ///
  /// In en, this message translates to:
  /// **'White Spots on Display'**
  String get chkWhiteSpots;

  /// No description provided for @chkDisplayReplaced.
  ///
  /// In en, this message translates to:
  /// **'Display Replaced'**
  String get chkDisplayReplaced;

  /// No description provided for @chkPhysicalDamage.
  ///
  /// In en, this message translates to:
  /// **'Physical Damage / Bent'**
  String get chkPhysicalDamage;

  /// No description provided for @chkFaceTouchId.
  ///
  /// In en, this message translates to:
  /// **'Face ID / Touch ID'**
  String get chkFaceTouchId;

  /// No description provided for @chkIcloudLock.
  ///
  /// In en, this message translates to:
  /// **'iCloud Lock Check'**
  String get chkIcloudLock;

  /// No description provided for @chkTrueTone.
  ///
  /// In en, this message translates to:
  /// **'True Tone Display'**
  String get chkTrueTone;

  /// No description provided for @chkEarpiece.
  ///
  /// In en, this message translates to:
  /// **'Earpiece Speaker'**
  String get chkEarpiece;

  /// No description provided for @chkLoudspeaker.
  ///
  /// In en, this message translates to:
  /// **'Loudspeaker'**
  String get chkLoudspeaker;

  /// No description provided for @chkMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get chkMicrophone;

  /// No description provided for @chkMobileData.
  ///
  /// In en, this message translates to:
  /// **'Mobile Data'**
  String get chkMobileData;

  /// No description provided for @chkBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get chkBluetooth;

  /// No description provided for @chkWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get chkWifi;

  /// No description provided for @chkPowerButton.
  ///
  /// In en, this message translates to:
  /// **'Power Button'**
  String get chkPowerButton;

  /// No description provided for @chkVolumeButtons.
  ///
  /// In en, this message translates to:
  /// **'Volume Buttons'**
  String get chkVolumeButtons;

  /// No description provided for @chkMuteSwitch.
  ///
  /// In en, this message translates to:
  /// **'Mute Switch'**
  String get chkMuteSwitch;

  /// No description provided for @chkLightningPort.
  ///
  /// In en, this message translates to:
  /// **'Lightning / USB-C Port'**
  String get chkLightningPort;

  /// No description provided for @chkSimSlot.
  ///
  /// In en, this message translates to:
  /// **'SIM Slot'**
  String get chkSimSlot;

  /// No description provided for @chkFlashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get chkFlashlight;

  /// No description provided for @chkFaceUnlock.
  ///
  /// In en, this message translates to:
  /// **'Face Unlock'**
  String get chkFaceUnlock;

  /// No description provided for @chkChargingPort.
  ///
  /// In en, this message translates to:
  /// **'Charging Port'**
  String get chkChargingPort;

  /// No description provided for @chkSimSlot1.
  ///
  /// In en, this message translates to:
  /// **'SIM Slot 1'**
  String get chkSimSlot1;

  /// No description provided for @chkSimSlot2.
  ///
  /// In en, this message translates to:
  /// **'SIM Slot 2'**
  String get chkSimSlot2;

  /// No description provided for @chkSdCardSlot.
  ///
  /// In en, this message translates to:
  /// **'SD Card Slot'**
  String get chkSdCardSlot;

  /// No description provided for @chkProximitySensor.
  ///
  /// In en, this message translates to:
  /// **'Proximity Sensor'**
  String get chkProximitySensor;

  /// No description provided for @catDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get catDisplay;

  /// No description provided for @catPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get catPhysical;

  /// No description provided for @catSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catSecurity;

  /// No description provided for @catBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get catBattery;

  /// No description provided for @catCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get catCamera;

  /// No description provided for @catAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get catAudio;

  /// No description provided for @catConnectivity.
  ///
  /// In en, this message translates to:
  /// **'Connectivity'**
  String get catConnectivity;

  /// No description provided for @catSim.
  ///
  /// In en, this message translates to:
  /// **'SIM & card slots'**
  String get catSim;

  /// No description provided for @checkNotWorking.
  ///
  /// In en, this message translates to:
  /// **'Not working'**
  String get checkNotWorking;

  /// No description provided for @answerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get answerYes;

  /// No description provided for @answerNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get answerNo;

  /// No description provided for @checksCommon.
  ///
  /// In en, this message translates to:
  /// **'Checks for every phone'**
  String get checksCommon;

  /// No description provided for @checksIphone.
  ///
  /// In en, this message translates to:
  /// **'iPhone checks'**
  String get checksIphone;

  /// No description provided for @checksAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android checks'**
  String get checksAndroid;

  /// No description provided for @gradeAuto.
  ///
  /// In en, this message translates to:
  /// **'Worked out from the checks'**
  String get gradeAuto;

  /// No description provided for @gradeManual.
  ///
  /// In en, this message translates to:
  /// **'Chosen by hand'**
  String get gradeManual;

  /// No description provided for @faultsFound.
  ///
  /// In en, this message translates to:
  /// **'Faults: {list}'**
  String faultsFound(String list);

  /// No description provided for @noFaults.
  ///
  /// In en, this message translates to:
  /// **'No faults found'**
  String get noFaults;

  /// No description provided for @warrantyExpiry.
  ///
  /// In en, this message translates to:
  /// **'Warranty ends on'**
  String get warrantyExpiry;

  /// No description provided for @accessoriesIncluded.
  ///
  /// In en, this message translates to:
  /// **'Accessories included'**
  String get accessoriesIncluded;

  /// No description provided for @describeWear.
  ///
  /// In en, this message translates to:
  /// **'What wear does it have?'**
  String get describeWear;

  /// No description provided for @describeCondition.
  ///
  /// In en, this message translates to:
  /// **'Describe its condition'**
  String get describeCondition;

  /// No description provided for @describeDamage.
  ///
  /// In en, this message translates to:
  /// **'Describe the damage'**
  String get describeDamage;

  /// No description provided for @notesFeatures.
  ///
  /// In en, this message translates to:
  /// **'Special features / notes'**
  String get notesFeatures;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get purchaseDate;

  /// No description provided for @fieldSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier (if not a walk-in)'**
  String get fieldSupplier;

  /// No description provided for @sellerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get sellerSearch;

  /// No description provided for @sellerCantFind.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find the seller?'**
  String get sellerCantFind;

  /// No description provided for @addNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add new customer'**
  String get addNewCustomer;

  /// No description provided for @saveAndSelect.
  ///
  /// In en, this message translates to:
  /// **'Save & select'**
  String get saveAndSelect;

  /// No description provided for @idTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'ID type'**
  String get idTypeLabel;

  /// No description provided for @idTypeShort.
  ///
  /// In en, this message translates to:
  /// **'ID type'**
  String get idTypeShort;

  /// No description provided for @idLicenceShort.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get idLicenceShort;

  /// No description provided for @idNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'ID number'**
  String get idNumberLabel;

  /// No description provided for @fieldAltPhone.
  ///
  /// In en, this message translates to:
  /// **'Another phone number'**
  String get fieldAltPhone;

  /// No description provided for @changeSeller.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeSeller;

  /// No description provided for @photoSlotFront.
  ///
  /// In en, this message translates to:
  /// **'Front view'**
  String get photoSlotFront;

  /// No description provided for @photoSlotBack.
  ///
  /// In en, this message translates to:
  /// **'Back view'**
  String get photoSlotBack;

  /// No description provided for @photoSlotLeft.
  ///
  /// In en, this message translates to:
  /// **'Left side'**
  String get photoSlotLeft;

  /// No description provided for @photoSlotRight.
  ///
  /// In en, this message translates to:
  /// **'Right side'**
  String get photoSlotRight;

  /// No description provided for @photoSlotTopBottom.
  ///
  /// In en, this message translates to:
  /// **'Top / bottom'**
  String get photoSlotTopBottom;

  /// No description provided for @photoSlotExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get photoSlotExtra;

  /// No description provided for @idCardFront.
  ///
  /// In en, this message translates to:
  /// **'ID card — front'**
  String get idCardFront;

  /// No description provided for @idCardBack.
  ///
  /// In en, this message translates to:
  /// **'ID card — back'**
  String get idCardBack;

  /// No description provided for @idCardMore.
  ///
  /// In en, this message translates to:
  /// **'Another photo'**
  String get idCardMore;

  /// No description provided for @idCardPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'ID card photos'**
  String get idCardPhotosTitle;

  /// No description provided for @tapToAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to add'**
  String get tapToAddPhoto;

  /// No description provided for @wizCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get wizCondition;

  /// No description provided for @wizConditionTitle.
  ///
  /// In en, this message translates to:
  /// **'What condition is it in?'**
  String get wizConditionTitle;

  /// No description provided for @wizPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Take photos of the phone'**
  String get wizPhotosTitle;

  /// No description provided for @saveAndPrintLabel.
  ///
  /// In en, this message translates to:
  /// **'Save & print label'**
  String get saveAndPrintLabel;

  /// No description provided for @checklistNeedsBrand.
  ///
  /// In en, this message translates to:
  /// **'Choose the brand on the Phone step to see its checks.'**
  String get checklistNeedsBrand;

  /// No description provided for @labelPrinted.
  ///
  /// In en, this message translates to:
  /// **'Saved — label {number} sent to the printer'**
  String labelPrinted(String number);

  /// No description provided for @helpRam.
  ///
  /// In en, this message translates to:
  /// **'How much RAM the phone has. Find it in Settings > About phone. Example: 6GB.'**
  String get helpRam;

  /// No description provided for @helpRom.
  ///
  /// In en, this message translates to:
  /// **'How much storage the phone has. Find it in Settings > Storage. Example: 128GB. More storage sells for more.'**
  String get helpRom;

  /// No description provided for @helpPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'The day you bought this phone. Today is already filled in — change it only if you bought it on another day.'**
  String get helpPurchaseDate;

  /// No description provided for @helpSupplier.
  ///
  /// In en, this message translates to:
  /// **'Only if you bought it from a dealer or another shop. Leave it empty when a customer sold it to you.'**
  String get helpSupplier;

  /// No description provided for @helpSellerSearch.
  ///
  /// In en, this message translates to:
  /// **'Type the seller\'s name or phone number. If they have come to the shop before, they appear below — tap to fill everything in.'**
  String get helpSellerSearch;

  /// No description provided for @helpAltPhone.
  ///
  /// In en, this message translates to:
  /// **'A second number for the seller, in case the first one is switched off.'**
  String get helpAltPhone;

  /// No description provided for @helpIdType.
  ///
  /// In en, this message translates to:
  /// **'Which ID the seller showed you — Aadhaar, PAN, driving licence or voter ID.'**
  String get helpIdType;

  /// No description provided for @helpIdNumber.
  ///
  /// In en, this message translates to:
  /// **'The number printed on that ID card.'**
  String get helpIdNumber;

  /// No description provided for @helpIdCardPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of the seller\'s ID card, front and back. They prove who sold the phone if the police ask later.'**
  String get helpIdCardPhotos;

  /// No description provided for @helpGradeDetails.
  ///
  /// In en, this message translates to:
  /// **'A few words about the phone\'s state, so the next person knows without checking again.'**
  String get helpGradeDetails;

  /// No description provided for @helpSerialApple.
  ///
  /// In en, this message translates to:
  /// **'The serial number from Settings > General > About. It is needed for every iPhone.'**
  String get helpSerialApple;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get navMyTasks;

  /// No description provided for @tasksCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Tasks could not be loaded'**
  String get tasksCouldNotLoad;

  /// No description provided for @taskTabToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get taskTabToDo;

  /// No description provided for @taskTabDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskTabDone;

  /// No description provided for @taskFreqDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get taskFreqDaily;

  /// No description provided for @taskFreqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get taskFreqWeekly;

  /// No description provided for @taskFreqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get taskFreqMonthly;

  /// No description provided for @taskFreqOnce.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get taskFreqOnce;

  /// No description provided for @taskTabUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get taskTabUnassigned;

  /// No description provided for @taskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// No description provided for @taskPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taskPriorityMedium;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAdd;

  /// No description provided for @taskNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get taskNew;

  /// No description provided for @taskEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskEdit;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What has to be done'**
  String get taskTitleLabel;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get taskDescriptionLabel;

  /// No description provided for @taskAssignLabel.
  ///
  /// In en, this message translates to:
  /// **'Who does it'**
  String get taskAssignLabel;

  /// No description provided for @taskFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get taskFrequencyLabel;

  /// No description provided for @taskPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'How important'**
  String get taskPriorityLabel;

  /// No description provided for @taskDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Do it by'**
  String get taskDueLabel;

  /// No description provided for @taskPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get taskPickDate;

  /// No description provided for @taskMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskMarkDone;

  /// No description provided for @taskUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get taskUndo;

  /// No description provided for @taskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get taskOverdue;

  /// No description provided for @taskDueOn.
  ///
  /// In en, this message translates to:
  /// **'Do it by {date}'**
  String taskDueOn(String date);

  /// No description provided for @taskNobodySees.
  ///
  /// In en, this message translates to:
  /// **'Given to nobody — staff cannot see it yet'**
  String get taskNobodySees;

  /// No description provided for @taskAllStaff.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get taskAllStaff;

  /// No description provided for @taskDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get taskDelete;

  /// No description provided for @taskDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get taskDeleteConfirm;

  /// No description provided for @taskSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved'**
  String get taskSaved;

  /// No description provided for @taskNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks here'**
  String get taskNoTasks;

  /// No description provided for @taskBlockNoTitle.
  ///
  /// In en, this message translates to:
  /// **'Write what has to be done.'**
  String get taskBlockNoTitle;

  /// No description provided for @taskBlockNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'Pick the day this has to be done by.'**
  String get taskBlockNoDueDate;

  /// No description provided for @taskBlockAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the shop owner can change tasks.'**
  String get taskBlockAdminOnly;

  /// No description provided for @taskBlockNotYours.
  ///
  /// In en, this message translates to:
  /// **'This task belongs to someone else.'**
  String get taskBlockNotYours;

  /// No description provided for @helpTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Write the job in a few plain words. Example: Clean the display cabinet.'**
  String get helpTaskTitle;

  /// No description provided for @helpTaskAssign.
  ///
  /// In en, this message translates to:
  /// **'The staff member who must do this job. Only that person sees it on their phone. If you choose nobody, no staff member will see it.'**
  String get helpTaskAssign;

  /// No description provided for @helpTaskFrequency.
  ///
  /// In en, this message translates to:
  /// **'How often the job comes back. Daily: every morning. Weekly: once a week. Monthly: once a month. One time: do it once and it is done.'**
  String get helpTaskFrequency;

  /// No description provided for @helpTaskPriority.
  ///
  /// In en, this message translates to:
  /// **'High jobs are shown first and in red. Use High only for jobs that cannot wait.'**
  String get helpTaskPriority;

  /// No description provided for @helpTaskDue.
  ///
  /// In en, this message translates to:
  /// **'The last day to finish this job. After this day it shows as Late.'**
  String get helpTaskDue;

  /// Second-hand summary card
  ///
  /// In en, this message translates to:
  /// **'{count} on hand'**
  String stockOnHand(String count);

  /// Second-hand summary card
  ///
  /// In en, this message translates to:
  /// **'Selling for ₹{amount}'**
  String stockSellingFor(String amount);

  /// Second-hand summary card
  ///
  /// In en, this message translates to:
  /// **'Paid ₹{amount}'**
  String stockPaidFor(String amount);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new customer'**
  String addAsNewCustomer(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new brand'**
  String addAsNewBrand(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new model'**
  String addAsNewModel(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new RAM size'**
  String addAsNewRam(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new storage size'**
  String addAsNewRom(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new colour'**
  String addAsNewColour(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Add \"{value}\" as a new supplier'**
  String addAsNewSupplier(String value);

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerSearchLabel;

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Type a name or phone number'**
  String get sellerSearchHint;

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatchingRecord;

  /// Search-or-add fields on the forms
  ///
  /// In en, this message translates to:
  /// **'Could not add it to the shop\'s list: {error}'**
  String couldNotAddToList(String error);

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Seller\'s signature'**
  String get signatureLabel;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Sign again'**
  String get signatureClear;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Sign here with a finger'**
  String get signatureHint;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Signed already'**
  String get signatureOnRecord;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Scan the IMEI'**
  String get imeiScanTitle;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the IMEI barcode: on the box, under the battery, or on the phone\'s screen after dialling *#06#.'**
  String get imeiScanPoint;

  /// IMEI camera prompt on New repair, where the phone is in hand
  ///
  /// In en, this message translates to:
  /// **'Phone switches on? Dial *#06# and scan the barcode on its screen. If not, scan the IMEI sticker on the phone.'**
  String get imeiScanPointPhone;

  /// Under Model when the chosen brand has no models yet
  ///
  /// In en, this message translates to:
  /// **'No {brand} models saved yet. Type it once and it is offered here next time.'**
  String noModelsYet(String brand);

  /// Serial number barcode scanner
  ///
  /// In en, this message translates to:
  /// **'Scan the serial number'**
  String get serialScanTitle;

  /// Serial number barcode scanner
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the barcode next to \"Serial No.\" on the box or label.'**
  String get serialScanPoint;

  /// Serial number barcode scanner
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get serialScanAgain;

  /// Serial number barcode scanner
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used. Type the serial number instead.'**
  String get serialScanNoCamera;

  /// Shown over the screen while a save is going on
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingNow;

  /// Sign-in box left empty
  ///
  /// In en, this message translates to:
  /// **'Your email is needed'**
  String get emailNeeded;

  /// Sign-in box left empty
  ///
  /// In en, this message translates to:
  /// **'Your password is needed'**
  String get passwordNeeded;

  /// Shown over the screen while a label prints
  ///
  /// In en, this message translates to:
  /// **'Printing…'**
  String get printingNow;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your data…'**
  String get loadingData;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Still working on it…'**
  String get loadingStill;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Almost there…'**
  String get loadingAlmost;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Slow internet? Hang on…'**
  String get loadingSlow;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your repairs…'**
  String get loadingRepairs;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your phones…'**
  String get loadingPhones;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your bills…'**
  String get loadingBills;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your customers…'**
  String get loadingCustomers;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your products…'**
  String get loadingProducts;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting enquiries…'**
  String get loadingEnquiries;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting tasks…'**
  String get loadingTasks;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Opening it…'**
  String get loadingRecord;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting your staff…'**
  String get loadingStaff;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting ratings…'**
  String get loadingRatings;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get loadingSearch;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Looking for printers…'**
  String get loadingPrinters;

  /// Loading words while data comes
  ///
  /// In en, this message translates to:
  /// **'Getting older bills and jobs…'**
  String get loadingOlder;

  /// Camera text reading
  ///
  /// In en, this message translates to:
  /// **'Read numbers'**
  String get readNumbersButton;

  /// Camera text reading
  ///
  /// In en, this message translates to:
  /// **'Reading the numbers…'**
  String get readingNumbers;

  /// Camera text reading
  ///
  /// In en, this message translates to:
  /// **'No IMEI found in the photo. Hold the phone closer, keep it sharp, and try again, or type it.'**
  String get readNoImei;

  /// Camera text reading
  ///
  /// In en, this message translates to:
  /// **'No serial number found in the photo. Try again closer, or type it.'**
  String get readNoSerial;

  /// Text reading failed
  ///
  /// In en, this message translates to:
  /// **'The camera could not read it: {reason}'**
  String readFailed(String reason);

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Welcome to your shop app'**
  String get tourWelcomeTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A one-minute look at each page and what it is for. Tap Next, or Skip any time. You can watch it again from Settings.'**
  String get tourWelcomeBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Find anything'**
  String get tourSearchTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Type a name, phone number, IMEI, job number or bill number. The scan button reads a label or an IMEI barcode.'**
  String get tourSearchBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Today\'s money'**
  String get tourTodayTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What came in today, split into UPI, cash and card. The eye hides the amounts. Daybook opens today\'s full figures (owner only).'**
  String get tourTodayBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get tourActionsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'The four jobs of the counter: a new sale, a new repair, buying a phone, and noting an enquiry.'**
  String get tourActionsBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Repairs that need you'**
  String get tourQueueTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Late, due today and ready jobs. Tap one to see them; call or WhatsApp the customer from the card.'**
  String get tourQueueBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Move around'**
  String get tourNavTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Home, Mobiles, Repairs, Sales and More sit here on every page. Settings is inside More.'**
  String get tourNavBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Phones in stock'**
  String get tourStockTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'How many phones you hold, what they would sell for, and the profit in them.'**
  String get tourStockBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'In stock and sold'**
  String get tourStockTabsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tap to switch. Each phone shows its price, profit and how many days it has waited.'**
  String get tourStockTabsBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Buying a phone'**
  String get tourBuyTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Five short steps: seller, phone, condition, money, photos. The price label prints at the end.'**
  String get tourBuyBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Every repair, by where it is'**
  String get tourRepairsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Open, due today, overdue, ready. Open a job to change its status, charge it and hand it back.'**
  String get tourRepairsBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Taking in a repair'**
  String get tourNewRepairTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Phone number, brand, model and what is wrong. Save & print gives the customer their job card.'**
  String get tourNewRepairBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get tourBillsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Completed bills, drafts and cancelled ones. A bill can be finished without internet; it completes itself when the connection is back.'**
  String get tourBillsBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A new bill'**
  String get tourNewBillTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Add phones from stock, accessories or a typed line, take the payment, and share the bill.'**
  String get tourNewBillBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tourSettingsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Your shop\'s lists, the label printer and the language. This tour is here too, under Help.'**
  String get tourSettingsBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'That\'s the tour'**
  String get tourDoneTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'The (i) buttons inside boxes explain each one. Start with the button you need most.'**
  String get tourDoneBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourDone;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get tourOfferTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Take a one-minute tour of the app: what each page is for and where to tap.'**
  String get tourOfferBody;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Show me around'**
  String get tourOfferStart;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get tourOfferLater;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get setGroupHelp;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get settingsTour;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'See how each page works, step by step'**
  String get settingsTourSub;

  /// App tour step count
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String tourStepOf(int n, int total);

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Take in a repair'**
  String get tourChRepairTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Fill a job card, then follow the job until the phone goes back'**
  String get tourChRepairBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Repairs, by where they are'**
  String get tourRepair1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Open, due today, overdue and ready. Tap a tab to see those jobs. Swipe a job right to call the customer, left to WhatsApp them.'**
  String get tourRepair1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Taking one in'**
  String get tourRepair2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'This starts a new repair. Watch: the tour fills one in with practice data.'**
  String get tourRepair2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Find the customer'**
  String get tourRepair3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Type a name or number. Someone who came before shows up; tap them. A new person: tap Add.'**
  String get tourRepair3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get tourRepair4T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Only a name and a 10 digit number are needed. Address is optional.'**
  String get tourRepair4B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get tourRepair5T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tap it in the row under the box, or type a new one; it joins your list.'**
  String get tourRepair5B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get tourRepair6T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Once the brand is picked, its models appear in a row. Tap one.'**
  String get tourRepair6B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'IMEI'**
  String get tourRepair7T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Off the phone (dial *#06#), not the box. The camera button scans it.'**
  String get tourRepair7B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get tourRepair8T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'How it is locked, and the code, so the phone can be tested.'**
  String get tourRepair8B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What is wrong'**
  String get tourRepair9T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tap one or more; typing finds the rest. The job card and the bill are made from these.'**
  String get tourRepair9B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get tourRepair10T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'The price you told them. Advance and parts cost go just below.'**
  String get tourRepair10B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Promised date'**
  String get tourRepair11T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'When they get it back. Late jobs come up on Home.'**
  String get tourRepair11B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get tourRepair12T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Save, or Save & print for their job card. A missing box turns red and the cursor goes to it.'**
  String get tourRepair12B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A job\'s page'**
  String get tourRepair13T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tap a status as the work moves. Mark ready offers to WhatsApp the customer.'**
  String get tourRepair13B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Before hand-over'**
  String get tourRepair15T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'How many checks are done. Tap it, or Hand the phone back, to open the hand-over page.'**
  String get tourRepair15B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'The hand-over'**
  String get tourRepair16T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tick each check, confirm the price and how they paid, then one button hands it back. Miss something and it takes you to it.'**
  String get tourRepair16B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Charge, parts, hand back'**
  String get tourRepair14T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Set what is charged, use parts from stock, print, and hand the phone back after the checklist.'**
  String get tourRepair14B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Buy a phone'**
  String get tourChBuyTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Five steps from the seller to the price label'**
  String get tourChBuyBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Buying a phone'**
  String get tourBuy1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Six short steps. Watch: the tour fills one in with practice data.'**
  String get tourBuy1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'1 · Seller'**
  String get tourBuy2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Search by name or number and tap them, or add someone new. Their ID goes under More details.'**
  String get tourBuy2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'2 · Phone'**
  String get tourBuy3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Brand, model, RAM and storage are a tap each in the rows.'**
  String get tourBuy3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Picked'**
  String get tourBuy4T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Navy means chosen. A wrong tap is fixed with one more tap.'**
  String get tourBuy4B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'IMEI and serial'**
  String get tourBuy5T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Scan the box, or read the numbers off the screen with the camera. An iPhone needs its serial too.'**
  String get tourBuy5B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'3 · Condition'**
  String get tourBuy6T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Mark anything that does not work. The grade A to D works itself out; battery health goes here too.'**
  String get tourBuy6B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'4 · Money'**
  String get tourBuy7T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What you paid and what it will sell for. The profit shows as you type.'**
  String get tourBuy7B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'5 · Photos'**
  String get tourBuy8T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Front and back photos, the seller\'s ID and signature. Save prints the price label.'**
  String get tourBuy8B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A phone\'s page'**
  String get tourBuy9T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Sell it on a bill, send it to the bench for repair, or reprint its label.'**
  String get tourBuy9B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Make a bill'**
  String get tourChBillTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Who buys, what they buy, how they pay, and the bill'**
  String get tourChBillBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get tourBill1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Completed bills, drafts and cancelled ones.'**
  String get tourBill1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Who is buying'**
  String get tourBill2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Type a name or number to find them. A new person is added to your customers.'**
  String get tourBill2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What they buy'**
  String get tourBill3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Add a phone from stock, an accessory, or type a line.'**
  String get tourBill3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'How they paid'**
  String get tourBill4T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Cash, UPI or card: a tap.'**
  String get tourBill4B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get tourBill5T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Leave it empty for the full amount. Anything less stays as a due payment.'**
  String get tourBill5B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Complete sale'**
  String get tourBill6T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Gives the bill number and takes the phone out of stock. To finish later, tap the three dots, then Keep as draft.'**
  String get tourBill6B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A bill\'s page'**
  String get tourBill7T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Share or print the bill, take a part payment, or cancel it.'**
  String get tourBill7B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tourChCustomersTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Everyone who bought, sold or left a phone'**
  String get tourChCustomersBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tourCustomers1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Search by name or number. A tap opens their page.'**
  String get tourCustomers1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Adding someone'**
  String get tourCustomers2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Their number is the one thing needed. ID and address are for when they sell you a phone.'**
  String get tourCustomers2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A customer\'s page'**
  String get tourCustomers3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Call or WhatsApp them, their store credit, and every repair, bill and enquiry of theirs.'**
  String get tourCustomers3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Products and stock'**
  String get tourChProductsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Accessories and parts: what is on the shelf and what to order'**
  String get tourChProductsBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get tourProducts1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Accessories and parts you keep. Search by name or code.'**
  String get tourProducts1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get tourProducts2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Send the to-order list to your supplier on WhatsApp.'**
  String get tourProducts2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Adding a product'**
  String get tourProducts3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Name, selling price and category. The count on the shelf starts at zero.'**
  String get tourProducts3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'A product\'s page'**
  String get tourProducts4T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Stock in, damaged, a stock count, and its label.'**
  String get tourProducts4B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Enquiries'**
  String get tourChEnquiriesTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Note what people asked for and ring them back'**
  String get tourChEnquiriesBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Enquiries'**
  String get tourEnquiries1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'People who asked for something you did not have yet. Ring them back when it comes in.'**
  String get tourEnquiries1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Noting one'**
  String get tourEnquiries2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Their number, what it is about, and what they asked. A follow-up date reminds you.'**
  String get tourEnquiries2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What came of it'**
  String get tourEnquiries3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Mark it won, lost or still open; start a repair straight from it.'**
  String get tourEnquiries3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Money and reports'**
  String get tourChMoneyTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What came in, how, and who still owes'**
  String get tourChMoneyBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tourMoney1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Pick a period: today, this week, this month, or your own dates.'**
  String get tourMoney1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'How it came in'**
  String get tourMoney2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Cash, UPI and card, to match your drawer and your bank.'**
  String get tourMoney2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Share it'**
  String get tourMoney3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Send the report on WhatsApp, or save it.'**
  String get tourMoney3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get tourMoney5T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Write down what the shop pays for: parts, tea, rent. Today\'s and this month\'s spending are at the top.'**
  String get tourMoney5B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Adding one'**
  String get tourMoney6T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'The amount, then what it was for. Cash and today are already picked, so tea is the amount and two taps.'**
  String get tourMoney6B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What is left'**
  String get tourMoney7T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Reports take the expenses off. Cash left in the drawer is what you should count when closing.'**
  String get tourMoney7B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Due payments'**
  String get tourMoney4T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Everyone with money left on a bill. Remind sends them a polite WhatsApp.'**
  String get tourMoney4B;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Outside labour'**
  String get tourMoneyOutsideT;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Everyone who did repair work outside the shop: what was agreed, what was paid and what is still owed. Pay one job, or all of a person\'s at once.'**
  String get tourMoneyOutsideB;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Labels, scanner and search'**
  String get tourChLabelsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Find anything by its sticker, IMEI or a word'**
  String get tourChLabelsBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Search everything'**
  String get tourLabels1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Name, number, IMEI, job or bill, across repairs, phones, bills and customers.'**
  String get tourLabels1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get tourLabels2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Scan a label or an IMEI to open what it belongs to, or to start a repair or a purchase.'**
  String get tourLabels2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get tourLabels3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Every number printed and what it is on. Reprint one from here.'**
  String get tourLabels3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Staff, tasks and ratings'**
  String get tourChTeamTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Your team, their jobs, and what customers said'**
  String get tourChTeamBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get tourTeam1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Invite people by email as staff or admin. Staff do not see costs unless you allow it.'**
  String get tourTeam1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tourTeam2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Jobs for the team, once or repeating. Each person sees their own.'**
  String get tourTeam2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get tourTeam3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What customers said after a repair, from the link sent when it was ready.'**
  String get tourTeam3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tourChSettingsTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Your lists, the label printer, language and more'**
  String get tourChSettingsBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get tourSettings1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Every tour is here, any time.'**
  String get tourSettings1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Your lists'**
  String get tourSettings2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Brands, models, RAM, colours, complaints: the rows in the forms come from these.'**
  String get tourSettings2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Label printer'**
  String get tourSettings3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Pair the Bluetooth label printer and print a test label.'**
  String get tourSettings3B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Public web address'**
  String get tourSettings4T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Optional. Rating links work without it. Only set your own website here if you have one.'**
  String get tourSettings4B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get tourChAroundTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What each page is for and where to tap'**
  String get tourChAroundBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tour of this page'**
  String get tourThisPage;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'App tours'**
  String get tourMenuTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Practice data: nothing here is saved'**
  String get tourPractice;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'The tour is filling this in…'**
  String get tourFilling;

  /// App icon shortcut
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get shortcutNewBill;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'Today at the shop'**
  String get reminderMorningTitle;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get setGroupReminders;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'Morning reminder'**
  String get settingsReminders;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'At opening time this phone tells you what today holds: repairs due today, late and ready, and enquiries to call back. It uses what this phone last saw, so open the app every day to keep it right.'**
  String get remindersHelp;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'Off on this phone'**
  String get remindersOff;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'{n} due today'**
  String reminderDue(int n);

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'{n} late'**
  String reminderLate(int n);

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'{n} ready to hand back'**
  String reminderReady(int n);

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'{n} to ring back'**
  String reminderRingBack(int n);

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'Ring back: {name}'**
  String reminderRingBackTitle(String name);

  /// Reports export
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportCsv;

  /// Reports export
  ///
  /// In en, this message translates to:
  /// **'Bills, as a spreadsheet (CSV)'**
  String get exportBills;

  /// Reports export
  ///
  /// In en, this message translates to:
  /// **'Repairs, as a spreadsheet (CSV)'**
  String get exportRepairs;

  /// Reports export failed
  ///
  /// In en, this message translates to:
  /// **'Could not export: {reason}'**
  String exportFailed(String reason);

  /// Reports export
  ///
  /// In en, this message translates to:
  /// **'Phones in stock today (CSV)'**
  String get exportStock;

  /// Reminders
  ///
  /// In en, this message translates to:
  /// **'{n} to reorder'**
  String reminderReorder(int n);

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'A phone can have two IMEIs. Scan the second one too, or tap Done.'**
  String get imeiScanSecond;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Both IMEIs scanned.'**
  String get imeiScanBoth;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used. Type the IMEI instead.'**
  String get imeiScanNoCamera;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get imeiScanDone;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Seller\'s declaration'**
  String get declarationTitle;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'The seller has heard and agreed to all of this'**
  String get declarationAgreed;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'Government photo ID checked'**
  String get idCheckedTitle;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'You looked at the seller\'s Aadhaar, PAN, voter ID or licence.'**
  String get idCheckedHint;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'This protects the shop if the phone turns out to be stolen. Read each line to the seller. When they agree, tick the box and let them sign with a finger.'**
  String get helpDeclaration;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'I am the lawful owner of this phone and I have the right to sell it.'**
  String get purchaseTerm1;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'The phone is not stolen or lost, was not got in any illegal way, and is not part of any police complaint, FIR or court case.'**
  String get purchaseTerm2;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'The phone has no loan, EMI, insurance claim or anyone else\'s claim on it.'**
  String get purchaseTerm3;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'I have removed my personal data, signed out of every account (Google, iCloud, Mi, Samsung and others) and removed every screen lock.'**
  String get purchaseTerm4;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'I am selling this phone of my own free will, for the amount written above, and I have received that amount in full.'**
  String get purchaseTerm5;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'The phone belongs to the shop once I am paid. This is a final sale: it will not be returned to me, and there is no buy-back.'**
  String get purchaseTerm6;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'The shop may repair, fix up or sell the phone straight away without asking me, and I will have no claim on it.'**
  String get purchaseTerm7;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'I will make good any loss, claim or legal action against the shop that comes from the phone\'s past ownership or use before this sale.'**
  String get purchaseTerm8;

  /// Purchase declaration, signature and IMEI scan
  ///
  /// In en, this message translates to:
  /// **'I have shown valid government photo ID, and a copy is kept with this form.'**
  String get purchaseTerm9;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printNow;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Send (WhatsApp and more)'**
  String get printShare;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Could not print: {error}'**
  String printFailed(String error);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paper is printed in English letters: Tamil or Hindi typed here will not show on paper.'**
  String get printEnglishNote;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Print the PIN or pattern'**
  String get printLockCode;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Only if the customer agrees. The card may lie on the counter.'**
  String get printLockCodeHint;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Job card'**
  String get printJobCardTitle;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Final bill'**
  String get printFinalBillTitle;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get printBillTitle;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Purchase declaration'**
  String get printDeclarationTitle;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get printLabelTitle;

  /// Printing documents
  ///
  /// In en, this message translates to:
  /// **'Print label sticker'**
  String get printLabelPdf;

  /// Camera scanning
  ///
  /// In en, this message translates to:
  /// **'Scan with camera'**
  String get scanWithCamera;

  /// Full-screen scan camera
  ///
  /// In en, this message translates to:
  /// **'Point at the code'**
  String get scanPoint;

  /// Full-screen scan camera
  ///
  /// In en, this message translates to:
  /// **'Type the number'**
  String get scanTypeNumber;

  /// Full-screen scan camera
  ///
  /// In en, this message translates to:
  /// **'No code found in this photo. Try another one.'**
  String get scanPhotoNoCode;

  /// Full-screen scan camera
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used. Type the number below.'**
  String get scanNoCamera;

  /// Camera scanning
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get scanTorch;

  /// Camera scanning
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the sticker\'s barcode or the IMEI barcode.'**
  String get scanPointAtLabel;

  /// Camera scanning
  ///
  /// In en, this message translates to:
  /// **'Or type the number'**
  String get scanOrType;

  /// Unlock pattern grid
  ///
  /// In en, this message translates to:
  /// **'Draw the pattern with a finger'**
  String get patternDraw;

  /// Unlock pattern grid
  ///
  /// In en, this message translates to:
  /// **'Draw again'**
  String get patternClear;

  /// Unlock pattern grid
  ///
  /// In en, this message translates to:
  /// **'The customer\'s unlock pattern'**
  String get patternTitle;

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactCall;

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get contactWhatsApp;

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'There is no mobile number on this record to send to.'**
  String get contactNoNumber;

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Could not open it on this phone.'**
  String get contactCouldNotOpen;

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Remind on WhatsApp'**
  String get contactRemind;

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is {shop}.'**
  String waHello(String name, String shop);

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, we have received your {device} (order {order}). We will keep you updated. - {shop}'**
  String waServiceReceived(
    String name,
    String device,
    String order,
    String shop,
  );

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your {device} (order {order}) is being repaired now. We will tell you when it is ready. - {shop}'**
  String waServiceInProgress(
    String name,
    String device,
    String order,
    String shop,
  );

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, we are waiting for parts for your {device} (order {order}). We will update you when they arrive. - {shop}'**
  String waServiceParts(String name, String device, String order, String shop);

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your {device} (order {order}) needs your approval for extra work. Please call or visit us. - {shop}'**
  String waServiceApproval(
    String name,
    String device,
    String order,
    String shop,
  );

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your {device} (order {order}) is ready. Please come and collect it. - {shop}'**
  String waServiceReady(String name, String device, String order, String shop);

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your {device} (order {order}) has been handed back. Thank you for choosing {shop}.'**
  String waServiceReturned(
    String name,
    String device,
    String order,
    String shop,
  );

  /// Due payments: small words over the total
  ///
  /// In en, this message translates to:
  /// **'Owed by {count, plural, =1{1 customer} other{{count} customers}}'**
  String owedByCount(int count);

  /// WhatsApp reminder for bills and repairs together
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a gentle reminder that {amount} in all is still pending on bill {bills} and repair {jobs}. - {shop}'**
  String waAllDueReminder(
    String name,
    String amount,
    String bills,
    String jobs,
    String shop,
  );

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a gentle reminder that {amount} is still pending on bill {bill}. - {shop}'**
  String waDueReminder(String name, String amount, String bill, String shop);

  /// Calling and WhatsApp messages to customers
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is {shop} about your enquiry: {about}'**
  String waEnquiry(String name, String shop, String about);

  /// Reports: day by day and best sellers
  ///
  /// In en, this message translates to:
  /// **'Takings day by day'**
  String get reportDayByDay;

  /// Reports: day by day and best sellers
  ///
  /// In en, this message translates to:
  /// **'Completed bills. A quiet day shows as a gap.'**
  String get reportDayByDayHint;

  /// Reports: day by day and best sellers
  ///
  /// In en, this message translates to:
  /// **'What sold best'**
  String get reportWhatSold;

  /// Reports: day by day and best sellers
  ///
  /// In en, this message translates to:
  /// **'{count} sold'**
  String reportSoldCount(String count);

  /// Reports: day by day and best sellers
  ///
  /// In en, this message translates to:
  /// **'No completed bills in this period.'**
  String get reportNoSales;

  /// Settings: the shop's own details
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get shopDetailsTitle;

  /// Settings: the shop's own details
  ///
  /// In en, this message translates to:
  /// **'Printed at the top of every bill, job card and declaration.'**
  String get shopDetailsHint;

  /// Settings: the shop's own details
  ///
  /// In en, this message translates to:
  /// **'Shop details saved'**
  String get shopDetailsSaved;

  /// Settings: the shop's own details
  ///
  /// In en, this message translates to:
  /// **'Save shop details'**
  String get shopDetailsSave;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Import contacts'**
  String get navImportContacts;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Paste a phone book or a list. Every line with a mobile number becomes a customer.'**
  String get importHint;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Copy your contacts or a list from Excel or WhatsApp, then tap Paste. Nothing is saved until you tap Add. People already in your customers are skipped.'**
  String get helpImport;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get importPaste;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Read it'**
  String get importRead;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'No mobile numbers found in what was pasted.'**
  String get importNoneFound;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'{fresh} new · {skipped} already in your customers'**
  String importSummary(String fresh, String skipped);

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 customer} other{Add {count} customers}}'**
  String importAddAll(int count);

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer added} other{{count} customers added}}'**
  String importAdded(int count);

  /// Photo slot choices
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// Photo slot choices
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoChoose;

  /// No description provided for @navRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get navRatings;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your repair'**
  String get rateTitle;

  /// No description provided for @rateHowDidWeDo.
  ///
  /// In en, this message translates to:
  /// **'How did we do?'**
  String get rateHowDidWeDo;

  /// No description provided for @rateCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Anything to add?'**
  String get rateCommentHint;

  /// No description provided for @rateSend.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get rateSend;

  /// No description provided for @rateThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your rating has been sent.'**
  String get rateThanks;

  /// No description provided for @rateAlreadyAnswered.
  ///
  /// In en, this message translates to:
  /// **'This job has already been rated. Thank you.'**
  String get rateAlreadyAnswered;

  /// No description provided for @rateNotFound.
  ///
  /// In en, this message translates to:
  /// **'This rating link is not valid. Check the link the shop sent you.'**
  String get rateNotFound;

  /// No description provided for @ratePickStars.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars to choose a rating.'**
  String get ratePickStars;

  /// No description provided for @rateCommentTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the comment under 500 characters.'**
  String get rateCommentTooLong;

  /// No description provided for @rateCouldNotSend.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Check your connection and try again.'**
  String get rateCouldNotSend;

  /// No description provided for @askForRating.
  ///
  /// In en, this message translates to:
  /// **'Ask for a rating'**
  String get askForRating;

  /// No description provided for @sendRatingAgain.
  ///
  /// In en, this message translates to:
  /// **'Send rating link again'**
  String get sendRatingAgain;

  /// No description provided for @ratingReceived.
  ///
  /// In en, this message translates to:
  /// **'Customer rated {stars} of 5'**
  String ratingReceived(int stars);

  /// No description provided for @ratingNeedsWebAddress.
  ///
  /// In en, this message translates to:
  /// **'Set the public web address in Settings to share rating links.'**
  String get ratingNeedsWebAddress;

  /// No description provided for @ratingLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp number on this order, so the rating link was copied.'**
  String get ratingLinkCopied;

  /// No description provided for @ratingsSummary.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {sent} answered'**
  String ratingsSummary(int answered, int sent);

  /// No description provided for @ratingsAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get ratingsAverage;

  /// No description provided for @ratingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet. Ask for one from a finished repair.'**
  String get ratingsEmpty;

  /// No description provided for @ratingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the customer'**
  String get ratingWaiting;

  /// No description provided for @publicWebAddress.
  ///
  /// In en, this message translates to:
  /// **'Public web address'**
  String get publicWebAddress;

  /// No description provided for @publicWebAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer links'**
  String get publicWebAddressTitle;

  /// No description provided for @publicWebAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Rating links work without it, on this app\'s own free web address. Set your own website here only if you have one.'**
  String get publicWebAddressHint;

  /// No description provided for @publicWebAddressSaved.
  ///
  /// In en, this message translates to:
  /// **'Web address saved'**
  String get publicWebAddressSaved;

  /// No description provided for @ratingsNoAnswerYet.
  ///
  /// In en, this message translates to:
  /// **'No answers yet'**
  String get ratingsNoAnswerYet;

  /// No description provided for @ratingJob.
  ///
  /// In en, this message translates to:
  /// **'Job {number}'**
  String ratingJob(String number);

  /// No description provided for @setButton.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setButton;

  /// No description provided for @setWhatIsCharged.
  ///
  /// In en, this message translates to:
  /// **'Set what is charged'**
  String get setWhatIsCharged;

  /// No description provided for @chargedAmount.
  ///
  /// In en, this message translates to:
  /// **'Charged ₹{amount}'**
  String chargedAmount(String amount);

  /// No description provided for @printFinalBill.
  ///
  /// In en, this message translates to:
  /// **'Print final bill'**
  String get printFinalBill;

  /// No description provided for @printJobCard.
  ///
  /// In en, this message translates to:
  /// **'Print job card'**
  String get printJobCard;

  /// No description provided for @handedBackPrintBill.
  ///
  /// In en, this message translates to:
  /// **'Handed back — final bill can be printed'**
  String get handedBackPrintBill;

  /// No description provided for @stillToCheck.
  ///
  /// In en, this message translates to:
  /// **'Still to check: {items}'**
  String stillToCheck(String items);

  /// No description provided for @stillToCheckMore.
  ///
  /// In en, this message translates to:
  /// **'Still to check: {items} and {count} more'**
  String stillToCheckMore(String items, int count);

  /// No description provided for @cannotHandBackYet.
  ///
  /// In en, this message translates to:
  /// **'Cannot hand this back yet'**
  String get cannotHandBackYet;

  /// No description provided for @markedSold.
  ///
  /// In en, this message translates to:
  /// **'Marked sold'**
  String get markedSold;

  /// No description provided for @alreadySold.
  ///
  /// In en, this message translates to:
  /// **'Already sold'**
  String get alreadySold;

  /// No description provided for @onBenchNotReady.
  ///
  /// In en, this message translates to:
  /// **'On the bench — not ready to sell'**
  String get onBenchNotReady;

  /// No description provided for @atLeastSixChars.
  ///
  /// In en, this message translates to:
  /// **'At least six characters'**
  String get atLeastSixChars;

  /// No description provided for @addACheck.
  ///
  /// In en, this message translates to:
  /// **'Add a check'**
  String get addACheck;

  /// No description provided for @printServerSaved.
  ///
  /// In en, this message translates to:
  /// **'Print server saved'**
  String get printServerSaved;

  /// No description provided for @printServerHint.
  ///
  /// In en, this message translates to:
  /// **'The small server on the counter PC that talks to the label printer. Printing never blocks a save — a printer that is off is reported, not an error.'**
  String get printServerHint;

  /// No description provided for @stockCountMatched.
  ///
  /// In en, this message translates to:
  /// **'The count already matched — nothing recorded'**
  String get stockCountMatched;

  /// No description provided for @stockCorrectedTo.
  ///
  /// In en, this message translates to:
  /// **'Changed to {count}. The change is saved in the history'**
  String stockCorrectedTo(int count);

  /// No description provided for @historyDisagrees.
  ///
  /// In en, this message translates to:
  /// **'The history adds up to ₹{ledger}, not ₹{balance}. This record needs looking at.'**
  String historyDisagrees(String ledger, String balance);

  /// No description provided for @offlineModeNote.
  ///
  /// In en, this message translates to:
  /// **'Offline mode — no account, and nothing is saved beyond this session. Pick a role to walk the app.'**
  String get offlineModeNote;

  /// No description provided for @checklistCollisions.
  ///
  /// In en, this message translates to:
  /// **'These look the same when punctuation and capital letters are ignored: {items}. They are kept as separate items, but they will look like repeats on the checklist.'**
  String checklistCollisions(String items);

  /// No description provided for @enquiryNobodyOnNumber.
  ///
  /// In en, this message translates to:
  /// **'Nobody in the book on that number — the enquiry will carry the number typed here.'**
  String get enquiryNobodyOnNumber;

  /// No description provided for @wonAsksWhich.
  ///
  /// In en, this message translates to:
  /// **'Marking this Won asks which sale or repair it became.'**
  String get wonAsksWhich;

  /// No description provided for @wonOutcomeHelp.
  ///
  /// In en, this message translates to:
  /// **'A bill number, a repair number, or a note. A won enquiry with nothing to point to cannot be counted.'**
  String get wonOutcomeHelp;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @deleteAccountExplain.
  ///
  /// In en, this message translates to:
  /// **'This deletes your login and takes you out of this shop. The shop\'s own records — stock, bills, customers — stay with the shop. This cannot be undone.'**
  String get deleteAccountExplain;

  /// No description provided for @passwordToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your password, to confirm'**
  String get passwordToConfirm;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete for ever'**
  String get deleteForever;

  /// No description provided for @advancePaid.
  ///
  /// In en, this message translates to:
  /// **'Advance paid'**
  String get advancePaid;

  /// No description provided for @toCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect at pickup'**
  String get toCollect;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get statusReady;

  /// No description provided for @tileReadyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready for Pickup'**
  String get tileReadyForPickup;

  /// No description provided for @waServiceReadyPay.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your {device} (order {order}) is ready. Amount to pay: ₹{amount}. Please come and collect it. - {shop}'**
  String waServiceReadyPay(
    String name,
    String device,
    String order,
    String amount,
    String shop,
  );

  /// No description provided for @staffSeeCostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff can see cost and profit'**
  String get staffSeeCostsTitle;

  /// No description provided for @staffSeeCostsHint.
  ///
  /// In en, this message translates to:
  /// **'Off: staff phones hide what the shop paid and what it makes. Admins always see them.'**
  String get staffSeeCostsHint;

  /// No description provided for @soldFor.
  ///
  /// In en, this message translates to:
  /// **'Sold ₹{price}'**
  String soldFor(String price);

  /// No description provided for @reportHowPaid.
  ///
  /// In en, this message translates to:
  /// **'How it was paid'**
  String get reportHowPaid;

  /// No description provided for @reportWalletUsed.
  ///
  /// In en, this message translates to:
  /// **'Customer wallet used'**
  String get reportWalletUsed;

  /// No description provided for @reportStillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed by customers'**
  String get reportStillOwed;

  /// No description provided for @reportFinanceNote.
  ///
  /// In en, this message translates to:
  /// **'Finance amounts are paid by the finance company, not into the drawer.'**
  String get reportFinanceNote;

  /// No description provided for @reportBillsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}}'**
  String reportBillsCount(int count);

  /// No description provided for @lifeOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get lifeOverdue;

  /// No description provided for @lifeInShop.
  ///
  /// In en, this message translates to:
  /// **'In the shop'**
  String get lifeInShop;

  /// No description provided for @lifeFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get lifeFinished;

  /// No description provided for @moveReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get moveReceived;

  /// No description provided for @moveSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get moveSold;

  /// No description provided for @moveReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get moveReturned;

  /// No description provided for @moveAdjustedUp.
  ///
  /// In en, this message translates to:
  /// **'Stock-take: more than recorded'**
  String get moveAdjustedUp;

  /// No description provided for @moveAdjustedDown.
  ///
  /// In en, this message translates to:
  /// **'Stock-take: less than recorded'**
  String get moveAdjustedDown;

  /// No description provided for @moveDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged or written off'**
  String get moveDamaged;

  /// No description provided for @scanModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop label'**
  String get scanModeLabel;

  /// No description provided for @scanModeRepair.
  ///
  /// In en, this message translates to:
  /// **'New repair'**
  String get scanModeRepair;

  /// No description provided for @scanModePurchase.
  ///
  /// In en, this message translates to:
  /// **'Buy a handset'**
  String get scanModePurchase;

  /// No description provided for @scanHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan a sticker to open the record it was printed for.'**
  String get scanHintLabel;

  /// No description provided for @scanHintRepair.
  ///
  /// In en, this message translates to:
  /// **'Scan the phone\'s barcode to start a repair with the brand and model filled in.'**
  String get scanHintRepair;

  /// No description provided for @scanHintPurchase.
  ///
  /// In en, this message translates to:
  /// **'Scan the phone\'s barcode to start a purchase with the brand and model filled in.'**
  String get scanHintPurchase;

  /// No description provided for @enqFollowUpOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get enqFollowUpOverdue;

  /// No description provided for @enqOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get enqOpen;

  /// No description provided for @enqDealtWith.
  ///
  /// In en, this message translates to:
  /// **'Dealt with'**
  String get enqDealtWith;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @period7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get period7;

  /// No description provided for @period30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get period30;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodMonth;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get periodCustom;

  /// No description provided for @figTakings.
  ///
  /// In en, this message translates to:
  /// **'Takings'**
  String get figTakings;

  /// No description provided for @figTakingsNote.
  ///
  /// In en, this message translates to:
  /// **'Completed bills, on the day they were completed — paid or still owed'**
  String get figTakingsNote;

  /// No description provided for @figService.
  ///
  /// In en, this message translates to:
  /// **'Service revenue'**
  String get figService;

  /// No description provided for @figServiceNote.
  ///
  /// In en, this message translates to:
  /// **'Jobs that went back to the customer, at the price charged'**
  String get figServiceNote;

  /// No description provided for @figMargin.
  ///
  /// In en, this message translates to:
  /// **'Second-hand margin'**
  String get figMargin;

  /// No description provided for @figMarginNote.
  ///
  /// In en, this message translates to:
  /// **'Sale price less purchase, repairs and other costs. Part of takings, not on top of it'**
  String get figMarginNote;

  /// No description provided for @figOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get figOutstanding;

  /// No description provided for @figOutstandingNote.
  ///
  /// In en, this message translates to:
  /// **'Owed right now, across all unpaid bills — not just this period. Financed sales are not counted'**
  String get figOutstandingNote;

  /// No description provided for @repairWarranty.
  ///
  /// In en, this message translates to:
  /// **'Repair warranty'**
  String get repairWarranty;

  /// No description provided for @repairWarrantyHint.
  ///
  /// In en, this message translates to:
  /// **'Printed on the final bill and checked when a phone comes back.'**
  String get repairWarrantyHint;

  /// No description provided for @warrantyNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get warrantyNone;

  /// No description provided for @warrantyDaysN.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String warrantyDaysN(int days);

  /// No description provided for @warrantyUntil.
  ///
  /// In en, this message translates to:
  /// **'Under warranty until {date}'**
  String warrantyUntil(String date);

  /// No description provided for @warrantyEnded.
  ///
  /// In en, this message translates to:
  /// **'Warranty ended {date}'**
  String warrantyEnded(String date);

  /// No description provided for @warrantyReturning.
  ///
  /// In en, this message translates to:
  /// **'Repaired here on {date} ({order}) — still under warranty until {until}.'**
  String warrantyReturning(String date, String order, String until);

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share report'**
  String get shareReport;

  /// No description provided for @checksTicked.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ticked'**
  String checksTicked(int done, int total);

  /// No description provided for @beforeItGoesBack.
  ///
  /// In en, this message translates to:
  /// **'Check before it goes back'**
  String get beforeItGoesBack;

  /// No description provided for @searchEverythingHint.
  ///
  /// In en, this message translates to:
  /// **'Search anything'**
  String get searchEverythingHint;

  /// Search page, before typing: records opened lately on this phone.
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get recentlyOpened;

  /// No description provided for @moreSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find a page'**
  String get moreSearchHint;

  /// No description provided for @searchPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get searchPages;

  /// No description provided for @searchEverythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Find anything'**
  String get searchEverythingTitle;

  /// No description provided for @searchEverythingDetail.
  ///
  /// In en, this message translates to:
  /// **'Repairs, phones, bills, customers, products and enquiries, all at once.'**
  String get searchEverythingDetail;

  /// No description provided for @searchMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more in this list'**
  String searchMore(int count);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @collectedLaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Collected later'**
  String get collectedLaterTitle;

  /// No description provided for @paidAtPickup.
  ///
  /// In en, this message translates to:
  /// **'Paid at pickup'**
  String get paidAtPickup;

  /// No description provided for @howPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'₹{amount} to collect — how was it paid?'**
  String howPaidAmount(String amount);

  /// No description provided for @sendOrderList.
  ///
  /// In en, this message translates to:
  /// **'Send order list on WhatsApp'**
  String get sendOrderList;

  /// No description provided for @sellMakeBill.
  ///
  /// In en, this message translates to:
  /// **'Sell — make a bill'**
  String get sellMakeBill;

  /// No description provided for @soldWithoutBill.
  ///
  /// In en, this message translates to:
  /// **'Sold without a bill (to a dealer, elsewhere)'**
  String get soldWithoutBill;

  /// No description provided for @moveUsedOnRepair.
  ///
  /// In en, this message translates to:
  /// **'Used on a repair'**
  String get moveUsedOnRepair;

  /// No description provided for @usePartFromStock.
  ///
  /// In en, this message translates to:
  /// **'Use a part from stock'**
  String get usePartFromStock;

  /// No description provided for @partsUsed.
  ///
  /// In en, this message translates to:
  /// **'Parts used'**
  String get partsUsed;

  /// No description provided for @partUsedSaved.
  ///
  /// In en, this message translates to:
  /// **'{part} taken off stock and added to this job'**
  String partUsedSaved(String part);

  /// No description provided for @noPartsInStock.
  ///
  /// In en, this message translates to:
  /// **'Nothing in stock to use. Add parts on the Products page.'**
  String get noPartsInStock;

  /// No description provided for @gstRateTitle.
  ///
  /// In en, this message translates to:
  /// **'GST on bills'**
  String get gstRateTitle;

  /// No description provided for @gstRateHint.
  ///
  /// In en, this message translates to:
  /// **'The GST rate your prices already include. Bills show CGST and SGST when you also have a GSTIN. Used phones are left out (margin scheme). Ask your accountant for the right rate.'**
  String get gstRateHint;

  /// No description provided for @gstOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get gstOff;

  /// No description provided for @hintBrands.
  ///
  /// In en, this message translates to:
  /// **'Offered on every intake and purchase form.'**
  String get hintBrands;

  /// No description provided for @hintSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Offered when adding a product.'**
  String get hintSuppliers;

  /// No description provided for @hintColours.
  ///
  /// In en, this message translates to:
  /// **'Offered on purchase and product forms.'**
  String get hintColours;

  /// No description provided for @hintCategories.
  ///
  /// In en, this message translates to:
  /// **'Groups the products list.'**
  String get hintCategories;

  /// No description provided for @hintComplaintTypes.
  ///
  /// In en, this message translates to:
  /// **'The job card and the final bill are both built from these.'**
  String get hintComplaintTypes;

  /// No description provided for @hintAccessories.
  ///
  /// In en, this message translates to:
  /// **'Ticked at intake, printed on the job card.'**
  String get hintAccessories;

  /// No description provided for @hintLockTypes.
  ///
  /// In en, this message translates to:
  /// **'How a device was locked when it came in.'**
  String get hintLockTypes;

  /// No description provided for @hintRam.
  ///
  /// In en, this message translates to:
  /// **'Offered on the purchase form.'**
  String get hintRam;

  /// No description provided for @hintExpenseKinds.
  ///
  /// In en, this message translates to:
  /// **'Offered when adding an expense.'**
  String get hintExpenseKinds;

  /// No description provided for @hintRom.
  ///
  /// In en, this message translates to:
  /// **'Offered on the purchase form.'**
  String get hintRom;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — work is saved on this phone and uploads when the internet is back.'**
  String get offlineBanner;

  /// No description provided for @photosWaitingUpload.
  ///
  /// In en, this message translates to:
  /// **'Photos waiting to upload: {count}'**
  String photosWaitingUpload(String count);

  /// No description provided for @plusFromRepairs.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} from repairs'**
  String plusFromRepairs(String amount);

  /// No description provided for @enquiryWonAs.
  ///
  /// In en, this message translates to:
  /// **'Repair taken in — enquiry marked Won ({ref})'**
  String enquiryWonAs(String ref);

  /// No description provided for @tellTheCustomer.
  ///
  /// In en, this message translates to:
  /// **'Tell the customer'**
  String get tellTheCustomer;

  /// No description provided for @pricePaidBefore.
  ///
  /// In en, this message translates to:
  /// **'Bought {count} of these before, for {paid}'**
  String pricePaidBefore(int count, String paid);

  /// No description provided for @priceSoldBefore.
  ///
  /// In en, this message translates to:
  /// **'{count} sold, for {avg} on average'**
  String priceSoldBefore(int count, String avg);

  /// No description provided for @homeBuyPhone.
  ///
  /// In en, this message translates to:
  /// **'Buy phone'**
  String get homeBuyPhone;

  /// No description provided for @homeEnquiry.
  ///
  /// In en, this message translates to:
  /// **'Enquiry'**
  String get homeEnquiry;

  /// No description provided for @tabRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get tabRepairs;

  /// No description provided for @homeTodaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get homeTodaysSales;

  /// No description provided for @homeBillsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String homeBillsCount(int count);

  /// No description provided for @homeNewRepair.
  ///
  /// In en, this message translates to:
  /// **'New repair'**
  String get homeNewRepair;

  /// No description provided for @homeNeedsAction.
  ///
  /// In en, this message translates to:
  /// **'Repairs needing action'**
  String get homeNeedsAction;

  /// No description provided for @homeAllCount.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAllCount(int count);

  /// No description provided for @homeLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get homeLate;

  /// No description provided for @homeDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get homeDueToday;

  /// No description provided for @homeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get homeReady;

  /// No description provided for @homeJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get homeJob;

  /// No description provided for @homeDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Late today} =1{1 day late} other{{days} days late}}'**
  String homeDaysLate(int days);

  /// No description provided for @homeDueAt.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String homeDueAt(String time);

  /// No description provided for @homeAmountDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} due'**
  String homeAmountDue(String amount);

  /// No description provided for @homeNothingNeedsAction.
  ///
  /// In en, this message translates to:
  /// **'Nothing here right now'**
  String get homeNothingNeedsAction;

  /// No description provided for @homeAlsoToday.
  ///
  /// In en, this message translates to:
  /// **'Also on the board'**
  String get homeAlsoToday;

  /// No description provided for @homeOpenJob.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpenJob;

  /// No description provided for @stockDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{1 day} other{{days} days}}'**
  String stockDays(int days);

  /// No description provided for @saveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get saveFailedTitle;

  /// No description provided for @saveNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet. Nothing you typed is lost — try again when the phone is online.'**
  String get saveNoInternet;

  /// No description provided for @saveNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to save this. Ask the shop owner.'**
  String get saveNotAllowed;

  /// No description provided for @saveTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed after 20 seconds. Check the internet, then save again.'**
  String get saveTimedOut;

  /// No description provided for @saveFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {reason}'**
  String saveFailedReason(String reason);

  /// No description provided for @okButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @markReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get markReady;

  /// No description provided for @lpHint.
  ///
  /// In en, this message translates to:
  /// **'Kept on this phone: each phone in the shop chooses its own Bluetooth printer. The sticker itself is the same for everyone (Sticker label design).'**
  String get lpHint;

  /// No description provided for @lpBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth printer'**
  String get lpBluetooth;

  /// No description provided for @lpPhoneMenu.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s print menu'**
  String get lpPhoneMenu;

  /// No description provided for @lpChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose printer'**
  String get lpChoose;

  /// No description provided for @lpNone.
  ///
  /// In en, this message translates to:
  /// **'No printer chosen'**
  String get lpNone;

  /// No description provided for @lpPairFirst.
  ///
  /// In en, this message translates to:
  /// **'No paired printers. Turn the printer on, pair it in the phone\'s Bluetooth settings, then come back.'**
  String get lpPairFirst;

  /// No description provided for @lpSize.
  ///
  /// In en, this message translates to:
  /// **'Sticker size'**
  String get lpSize;

  /// No description provided for @lpDarkness.
  ///
  /// In en, this message translates to:
  /// **'Darkness'**
  String get lpDarkness;

  /// No description provided for @lpTest.
  ///
  /// In en, this message translates to:
  /// **'Print test label'**
  String get lpTest;

  /// No description provided for @lpTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test label sent to the printer'**
  String get lpTestSent;

  /// No description provided for @lpRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get lpRefresh;

  /// No description provided for @btNoPrinter.
  ///
  /// In en, this message translates to:
  /// **'No label printer chosen. Pick one in Settings.'**
  String get btNoPrinter;

  /// No description provided for @btOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn it on and print again.'**
  String get btOff;

  /// No description provided for @btPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth for this app, then print again.'**
  String get btPermission;

  /// No description provided for @btConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the printer. Another phone may be using it: try again in a moment. Or is it off, or too far from the phone?'**
  String get btConnect;

  /// No description provided for @btWrite.
  ///
  /// In en, this message translates to:
  /// **'The printer did not take the label. Check the sticker roll and try again.'**
  String get btWrite;

  /// Label printer error
  ///
  /// In en, this message translates to:
  /// **'This printer prints only on NIIMBOT rolls with a chip. Put in a NIIMBOT or NIIMBOT-compatible roll and try again.'**
  String get btNiimbotChip;

  /// No description provided for @setGroupShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get setGroupShop;

  /// No description provided for @setGroupLists.
  ///
  /// In en, this message translates to:
  /// **'Phones & stock lists'**
  String get setGroupLists;

  /// No description provided for @setGroupRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get setGroupRepairs;

  /// No description provided for @setGroupPrinting.
  ///
  /// In en, this message translates to:
  /// **'Printing'**
  String get setGroupPrinting;

  /// No description provided for @setGroupStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff & money'**
  String get setGroupStaff;

  /// No description provided for @setGroupOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get setGroupOnline;

  /// No description provided for @setBrandsModels.
  ///
  /// In en, this message translates to:
  /// **'Brands & models'**
  String get setBrandsModels;

  /// No description provided for @setMemory.
  ///
  /// In en, this message translates to:
  /// **'RAM & storage'**
  String get setMemory;

  /// No description provided for @setBrandsModelsCount.
  ///
  /// In en, this message translates to:
  /// **'{brands, plural, =1{1 brand} other{{brands} brands}} · {models, plural, =1{1 model} other{{models} models}}'**
  String setBrandsModelsCount(int brands, int models);

  /// No description provided for @setItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 item} other{{count} items}}'**
  String setItemsCount(int count);

  /// No description provided for @setSearchList.
  ///
  /// In en, this message translates to:
  /// **'Search this list'**
  String get setSearchList;

  /// No description provided for @setRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get setRename;

  /// No description provided for @setMemoryCount.
  ///
  /// In en, this message translates to:
  /// **'{ram} RAM sizes · {rom} storage sizes'**
  String setMemoryCount(int ram, int rom);

  /// No description provided for @setAddNew.
  ///
  /// In en, this message translates to:
  /// **'Type a new one'**
  String get setAddNew;

  /// No description provided for @whereIsItNow.
  ///
  /// In en, this message translates to:
  /// **'Where is it now?'**
  String get whereIsItNow;

  /// No description provided for @trackReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get trackReceived;

  /// No description provided for @trackWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get trackWorking;

  /// No description provided for @trackHandedBack.
  ///
  /// In en, this message translates to:
  /// **'Handed back'**
  String get trackHandedBack;

  /// No description provided for @sellerSoldBefore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sold you 1 phone} other{Sold you {count} phones}}'**
  String sellerSoldBefore(int count);

  /// No description provided for @igstTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer in another state (IGST)'**
  String get igstTitle;

  /// No description provided for @igstHint.
  ///
  /// In en, this message translates to:
  /// **'The bill shows IGST instead of CGST + SGST.'**
  String get igstHint;

  /// No description provided for @batteryHealthLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery health %'**
  String get batteryHealthLabel;

  /// No description provided for @batteryHealthHelp.
  ///
  /// In en, this message translates to:
  /// **'As the phone shows it. iPhone: Settings > Battery > Battery Health. Android: use a battery or phone-check app. Leave empty if you could not check.'**
  String get batteryHealthHelp;

  /// No description provided for @batteryHealthHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 91'**
  String get batteryHealthHint;

  /// No description provided for @batteryHealthValue.
  ///
  /// In en, this message translates to:
  /// **'Battery {percent}%'**
  String batteryHealthValue(int percent);

  /// No description provided for @billQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet: the bill is kept on this phone and will be completed by itself as soon as the internet is back.'**
  String get billQueuedOffline;

  /// No description provided for @pendingInternet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for internet'**
  String get pendingInternet;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Two phones, one visit'**
  String get tourRepairAnotherT;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Did the customer bring more than one phone? Tap the three dots, then Save & add another phone. The next job starts with their details filled in, both jobs are linked, and one final bill covers all.'**
  String get tourRepairAnotherB;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'More phones from the same seller'**
  String get tourBuyAnotherT;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Buying several phones from one person? Tap the three dots, then Save, print & buy another. The seller, ID and signature carry over, and one form lists every phone with the total.'**
  String get tourBuyAnotherB;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Pick a phone from stock'**
  String get tourBillStockT;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Add from stock shows the phones ready to sell. Type a model or IMEI, or tap a brand, then tap + Add. Phones on the bench or already sold are grey, with the reason.'**
  String get tourBillStockB;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Bring in your contacts'**
  String get tourImportT;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Paste a list of names and numbers (or read it from the clipboard). Numbers already in the book are skipped, so nobody is added twice.'**
  String get tourImportB;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Allow Contacts for this app to import from the phone.'**
  String get importContactsDenied;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get importOpenSettings;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'That file couldn\'t be read. Use a .csv or .vcf file.'**
  String get importFileUnreadable;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Tick all'**
  String get importTickAll;

  /// Import contacts
  ///
  /// In en, this message translates to:
  /// **'Untick all'**
  String get importUntickAll;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Phones & accessories'**
  String get homeSaleSub;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Daybook'**
  String get homeDaybook;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get homeHideAmounts;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get homeShowAmounts;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Bench is clear'**
  String get homeBenchClear;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'No pending credit'**
  String get homeNoCredit;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Log walk-in leads'**
  String get homeLogLeads;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer pending} other{{count} customers pending}}'**
  String homeDueCustomers(int count);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Customers owe {amount}'**
  String widgetOwed(String amount);

  /// Expenses
  ///
  /// In en, this message translates to:
  /// **'That\'s more than ₹9,99,99,999 — check the amount'**
  String get expenseTooMuch;

  /// Expenses
  ///
  /// In en, this message translates to:
  /// **'Can\'t be a day that hasn\'t come yet'**
  String get expenseFutureDay;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'On your phone\'s home screen too'**
  String get tourWidgetTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Press and hold an empty spot on the phone\'s home screen, tap Widgets, find Shop Manager and drag \"Shop today\" out. It shows today\'s sales and the repairs waiting. The green button refreshes it.'**
  String get tourWidgetBody;

  /// Tasks
  ///
  /// In en, this message translates to:
  /// **'Pick today or a later day'**
  String get taskBlockPastDue;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'Tap to view'**
  String get photoTapToView;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoAdd;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'No photo yet'**
  String get photoNoneYet;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get lockShow;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get lockHide;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'No lock'**
  String get lockNone;

  /// Record pages
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get lockNotGiven;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Adding someone'**
  String get tourTeamInviteT;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tap Invite, type the email they will sign in with, and pick Staff or Admin. When they sign up with that email, they join your shop on their own. There is no code to share.'**
  String get tourTeamInviteB;

  /// Buy phone
  ///
  /// In en, this message translates to:
  /// **'Tap to sign'**
  String get signatureTapToSign;

  /// Buy phone
  ///
  /// In en, this message translates to:
  /// **'Sign full screen'**
  String get signatureFullScreen;

  /// No description provided for @signaturePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signaturePageTitle;

  /// No description provided for @signatureUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get signatureUndo;

  /// Buy phone
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get signatureDone;

  /// Buy phone
  ///
  /// In en, this message translates to:
  /// **'Declaration'**
  String get wizDeclaration;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'6 · Declaration and signature'**
  String get tourBuySignT;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Read every line to the seller, tick that they agree and that you saw their photo ID, then tap the box. They sign on a full screen. A new purchase cannot be saved without the signature.'**
  String get tourBuySignB;

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Repairs {amount} · {back} handed back · {taken} taken in'**
  String widgetRepairs(String amount, int back, int taken);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} · Net {net}'**
  String widgetNet(String spent, String net);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Most late: {device} · {customer} · {late}'**
  String widgetLateJob(String device, String customer, String late);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{phones, plural, =1{1 phone} other{{phones} phones}} in stock · {low} products low · {calls, plural, =1{1 call} other{{calls} calls}} today'**
  String widgetStock(int phones, int low, int calls);

  /// Buy phone
  ///
  /// In en, this message translates to:
  /// **'Add both sides of the ID card first, then tick'**
  String get idPhotosFirst;

  /// Buy phone
  ///
  /// In en, this message translates to:
  /// **'ID card photos from the {date} purchase'**
  String idFromEarlier(String date);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Net {amount}'**
  String widgetNetOnly(String amount);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String widgetSpentOnly(String amount);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get widgetRepairsLabel;

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Repairs · {taken} in · {back} back'**
  String widgetJobsTitle(int taken, int back);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'No repairs waiting'**
  String get widgetNoJobs;

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String widgetLeft(String time);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{time} late'**
  String widgetLateBy(String time);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{n}m'**
  String widgetUnitMin(int n);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{n}h'**
  String widgetUnitHour(int n);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{n}d'**
  String widgetUnitDay(int n);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{n} late'**
  String widgetChipLate(int n);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{n} today'**
  String widgetChipDue(int n);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{n} ready'**
  String widgetChipReady(int n);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'{phones} in stock · {low} low · {calls} calls'**
  String widgetStockShort(int phones, int low, int calls);

  /// Home-screen widget
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String widgetOwedShort(String amount);

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get moreGroupMoney;

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get moreGroupStock;

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get moreGroupPeople;

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get moreGroupWork;

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get moreGroupOther;

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'Build {number} · version {version}'**
  String appBuild(String number, String version);

  /// More page / Settings
  ///
  /// In en, this message translates to:
  /// **'Test build (not from GitHub) · version {version}'**
  String appBuildLocal(String version);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'App update'**
  String get updGroup;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Check for update'**
  String get updRow;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'You have build {build}'**
  String updYouHave(String build);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Looking for a new build'**
  String get updRowChecking;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Downloading build {build}: {pct}%'**
  String updRowGetting(String build, String pct);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Build {build} is ready to install'**
  String updRowReady(String build);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Could not update. Tap to try again'**
  String get updRowProblem;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Only builds from GitHub update here'**
  String get updRowOff;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'App update'**
  String get updTitle;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'New build {build}'**
  String updNewTitle(String build);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Looking for a new build...'**
  String get updChecking;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'You have the newest build, {build}.'**
  String updUpToDate(String build);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} MB downloaded'**
  String updGettingMb(String done, String total);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'You can close this. The download goes on while the app is open.'**
  String get updGettingNote;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'It is downloaded and checked. Save your work first: the app closes while the phone installs it. Then tap Update on the phone\'s screen.'**
  String get updReadyBody;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'The phone asks once. Turn on \"Allow from this source\" for Shop Manager, then come back here.'**
  String get updAllowBody;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updInstall;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updLater;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get updClose;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get updTryAgain;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Open setting'**
  String get updOpenSetting;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'No internet. The app tries again when the phone is back online.'**
  String get updNoInternet;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'Could not check for a new build. Try again in a while.'**
  String get updCheckFailed;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'The download stopped. Tap Try again. It goes on from where it stopped.'**
  String get updDownloadFailed;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'The downloaded file was broken, so it was deleted. Tap Try again.'**
  String get updBadFile;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'The phone needs {mb} MB more free space. Free some space, then tap Try again.'**
  String updNoSpace(String mb);

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'The phone\'s install screen did not open. Tap Try again.'**
  String get updInstallFailed;

  /// Settings / app update
  ///
  /// In en, this message translates to:
  /// **'This is a test build, not from GitHub, so it does not update here.'**
  String get updOff;

  /// Button on the message after a save: opens the record
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openSaved;

  /// New repair: quick picks for the promised day
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get promiseToday;

  /// New repair: quick picks for the promised day
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get promiseTomorrow;

  /// New repair: quick picks for the promised day
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String promiseInDays(int n);

  /// New repair: quick picks for the promised day
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get promiseWeek;

  /// Repair technician
  ///
  /// In en, this message translates to:
  /// **'{name} (not linked)'**
  String technicianNotLinked(String name);

  /// Repair technician
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get technicianChange;

  /// Repair technician
  ///
  /// In en, this message translates to:
  /// **'Technician: {name}'**
  String technicianChanged(String name);

  /// Repair technician
  ///
  /// In en, this message translates to:
  /// **'Their phone gets this job\'s reminders and alarms.'**
  String get technicianPickHint;

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'Your repairs today'**
  String get reminderMorningMineTitle;

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'Due in 1 hour: {device}'**
  String alarmHourTitle(String device);

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'Due now, not ready: {device}'**
  String alarmDueTitle(String device);

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'New repair for you: {device}'**
  String assignedTitle(String device);

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'{customer} · due {when}'**
  String assignedBody(String customer, String when);

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'Repair alarms'**
  String get settingsRepairAlarms;

  /// Repair alarms and notifications
  ///
  /// In en, this message translates to:
  /// **'On each technician\'s phone: an alert when a repair is given to them, an alarm an hour before it is promised, and another when it is due and not ready. A repair with no technician rings on the admins\' phones.'**
  String get settingsRepairAlarmsHelp;

  /// Phone page declaration / technician
  ///
  /// In en, this message translates to:
  /// **'Not signed'**
  String get notSigned;

  /// Phone page declaration / technician
  ///
  /// In en, this message translates to:
  /// **'Agreed on {date}'**
  String agreedOn(String date);

  /// Phone page declaration / technician
  ///
  /// In en, this message translates to:
  /// **'Not agreed'**
  String get notAgreed;

  /// Phone page declaration / technician
  ///
  /// In en, this message translates to:
  /// **'ID not checked'**
  String get idNotChecked;

  /// Phone page declaration / technician
  ///
  /// In en, this message translates to:
  /// **'{name} (me)'**
  String technicianMe(String name);

  /// Eye button on a password box
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Eye button on a password box
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Time picker
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickTimeTitle;

  /// Time picker
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pickTimeDone;

  /// Time picker
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get pickTimeButton;

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Taken in'**
  String get historyReceived;

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Given to {name}'**
  String historyTechnician(String name);

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Technician removed'**
  String get historyTechnicianNone;

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String historyStatus(String status);

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Final price {amount}'**
  String historyPrice(String amount);

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Handed back'**
  String get historyHandedBack;

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Handed back · {amount} collected'**
  String historyHandedBackPaid(String amount);

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'Returned unrepaired'**
  String get historyReturned;

  /// Repair history
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String historyBy(String name);

  /// Repairs tab: open jobs given to me
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get tabMyJobs;

  /// Owner notice: a repair is ready
  ///
  /// In en, this message translates to:
  /// **'Ready: {device}'**
  String readyTitle(String device);

  /// Owner notice: a repair is ready
  ///
  /// In en, this message translates to:
  /// **'{customer} · made ready by {by}'**
  String readyBody(String customer, String by);

  /// Reports page
  ///
  /// In en, this message translates to:
  /// **'Best day {day} · {amount}'**
  String reportBestDay(String day, String amount);

  /// Reports page
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see it'**
  String get reportTapDay;

  /// Reports page
  ///
  /// In en, this message translates to:
  /// **'{day} · {amount} · {bills}'**
  String reportDayLine(String day, String amount, String bills);

  /// Reports page
  ///
  /// In en, this message translates to:
  /// **'What these figures mean'**
  String get reportWhatTheyMean;

  /// Reports page
  ///
  /// In en, this message translates to:
  /// **'Week of {day}'**
  String reportWeekOf(String day);

  /// Reports page
  ///
  /// In en, this message translates to:
  /// **'Phones sold for {sold} · cost {cost}'**
  String reportPhonesSoldFor(String sold, String cost);

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get tileFromStock;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get tileProduct;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Other item'**
  String get tileOtherItem;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get tileRepair;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Repair done'**
  String get tileRepairDone;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get tileLabel;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Label {number}'**
  String tileLabelNumber(String number);

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Declaration'**
  String get tileDeclaration;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Sold elsewhere (no bill)'**
  String get soldElsewhere;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Repair done: back on the shelf'**
  String get repairDoneTitle;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'What the repair cost'**
  String get repairDoneCost;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get repairDoneWhat;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'The phone now costs you {amount}'**
  String repairDoneCostNow(String amount);

  /// Repair done sheet: the cost of the phone's own repair job (stock parts, material, outside labour), put on the phone
  ///
  /// In en, this message translates to:
  /// **'Parts and work on its repair job: {amount}, added to its cost'**
  String repairDoneFromJob(String amount);

  /// Repair done sheet: the cost box when the repair job's cost is already added
  ///
  /// In en, this message translates to:
  /// **'Anything else it cost'**
  String get repairDoneOtherCost;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get repairDonePrice;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Old price plus the repair, so the profit stays the same'**
  String get repairDonePriceHint;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Profit at this price: {amount}'**
  String repairDoneProfit(String amount);

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Save and put on the shelf'**
  String get repairDoneSave;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'Say what was done'**
  String get repairDoneWhatNeeded;

  /// Tiles / repair done sheet
  ///
  /// In en, this message translates to:
  /// **'A selling price is needed'**
  String get repairDonePriceNeeded;

  /// Alarm for a late repair
  ///
  /// In en, this message translates to:
  /// **'Late, not ready: {device}'**
  String alarmLateTitle(String device);

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Making it smaller…'**
  String get photoShrinking;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get photoUploadingStart;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Uploading {percent}%'**
  String photoUploading(int percent);

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get photoSaved;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoTitle;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Pinch or double-tap to zoom'**
  String get photoZoomHint;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get photoDetails;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get photoFileSize;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Picture size'**
  String get photoPixels;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get photoTakenAt;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Taken by'**
  String get photoTakenBy;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get photoFrom;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get photoFromCamera;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get photoFromGallery;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Before shrinking'**
  String get photoOriginalSize;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Only this shop\'s staff can see it'**
  String get photoPrivate;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// Photos: upload and full-screen view
  ///
  /// In en, this message translates to:
  /// **'This photo could not be loaded. Check the internet and try again.'**
  String get photoLoadFailed;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Send to repair'**
  String get sendToRepairTitle;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'What is wrong'**
  String get sendToRepairWhat;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Ready by'**
  String get sendToRepairBy;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Pick at least one fault'**
  String get sendToRepairNeedWhat;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Send to Repairs'**
  String get sendToRepairSave;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Shop stock'**
  String get shopStockCustomer;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Sent to Repairs'**
  String get sentToRepair;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Tick the checklist on its repair first'**
  String get stockRepairNeedsChecks;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Checks done'**
  String get stockChecksDone;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Checks done. Tap Repair done to add the cost and price.'**
  String get stockRepairChecked;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Do the checks'**
  String get stockDoChecks;

  /// Shop stock phone sent to Repairs
  ///
  /// In en, this message translates to:
  /// **'Open the phone'**
  String get stockOpenPhone;

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'Customer returned it'**
  String get reasonReturned;

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'Wrong item'**
  String get reasonWrongItem;

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'Mistake on the bill'**
  String get reasonBillMistake;

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get refundGivenBack;

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'Say how much is given back (0 if nothing)'**
  String get refundNeedAmount;

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'The shop keeps {amount}'**
  String refundShopKeeps(String amount);

  /// Cancel a bill / return a phone
  ///
  /// In en, this message translates to:
  /// **'Not more than was paid: {amount}'**
  String refundTooMuch(String amount);

  /// Report figure
  ///
  /// In en, this message translates to:
  /// **'Kept on returns'**
  String get figKept;

  /// Report figure
  ///
  /// In en, this message translates to:
  /// **'Bills taken back where less was given back than was paid'**
  String get figKeptNote;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get paidNowLabel;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Leave empty if paid in full. Less is an advance; the rest is paid from the phone\'s page.'**
  String get paidNowHelp;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Pay seller'**
  String get paySeller;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Pay the seller'**
  String get paySellerTitle;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Paid to the seller'**
  String get paidSeller;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Phones bought (paid to sellers)'**
  String get reportPhonesBought;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Still owed to sellers'**
  String get reportOwedToSellers;

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'To pay the seller later: {amount}'**
  String balanceToSeller(String amount);

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Owed to the seller: {amount}'**
  String owedToSellerLine(String amount);

  /// Paying a phone seller
  ///
  /// In en, this message translates to:
  /// **'Not more than is owed: {amount}'**
  String paySellerTooMuch(String amount);

  /// Money box left empty
  ///
  /// In en, this message translates to:
  /// **'Type the amount'**
  String get amountNeeded;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get setGroupMoney;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get setDiscounts;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get setDiscountsNone;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Picked on a bill with one tap: the percent comes off every line.'**
  String get setDiscountsHint;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Add a discount'**
  String get setDiscountAdd;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Name (Family, Friends…)'**
  String get setDiscountName;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Percent off'**
  String get setDiscountPercent;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'A name is needed'**
  String get setDiscountNeedName;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'1 to 90%'**
  String get setDiscountNeedPercent;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Wallet points'**
  String get setRewards;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get setRewardsOff;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'A customer who is saved earns points on what they pay. The points go into their wallet as money off a later bill. Leave \'For every\' empty to turn points off.'**
  String get setRewardsHint;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'For every (₹ paid)'**
  String get setRewardEvery;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Points earned'**
  String get setRewardPoints;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'1 point = ₹'**
  String get setRewardValue;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'Discount for'**
  String get discountFor;

  /// Settings: discounts and wallet points
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get discountNone;

  /// Wallet points
  ///
  /// In en, this message translates to:
  /// **'A ₹1,000 bill earns {amount} on the wallet'**
  String setRewardsExample(String amount);

  /// Wallet points
  ///
  /// In en, this message translates to:
  /// **'{amount} added to the wallet'**
  String walletEarned(String amount);

  /// Wallet points rule
  ///
  /// In en, this message translates to:
  /// **'₹{every} = {points} pt, 1 pt = ₹{value}'**
  String setRewardsRule(String every, String points, String value);

  /// Camera text reading found several numbers
  ///
  /// In en, this message translates to:
  /// **'More than one number was read. Tap the right one.'**
  String get readTapTheRight;

  /// Bill line edit
  ///
  /// In en, this message translates to:
  /// **'Change price or discount'**
  String get changePrice;

  /// Bill line edit
  ///
  /// In en, this message translates to:
  /// **'Remove from the bill'**
  String get removeLine;

  /// Bill line edit
  ///
  /// In en, this message translates to:
  /// **'Price each'**
  String get priceEach;

  /// Bill line edit
  ///
  /// In en, this message translates to:
  /// **'A price is needed'**
  String get priceNeeded;

  /// Bill line edit
  ///
  /// In en, this message translates to:
  /// **'This line: {amount}'**
  String lineTotalIs(String amount);

  /// Wallet hand move
  ///
  /// In en, this message translates to:
  /// **'No money is taken here: this is credit the shop gives. Money paid in goes through a bill.'**
  String get walletCreditIsFree;

  /// Wallet hand move
  ///
  /// In en, this message translates to:
  /// **'Nothing handed back'**
  String get walletNothingBack;

  /// Wallet hand move
  ///
  /// In en, this message translates to:
  /// **'Cash back'**
  String get walletCashBack;

  /// Wallet hand move
  ///
  /// In en, this message translates to:
  /// **'UPI back'**
  String get walletUpiBack;

  /// New bill X
  ///
  /// In en, this message translates to:
  /// **'Throw this bill away?'**
  String get discardBillTitle;

  /// New bill X
  ///
  /// In en, this message translates to:
  /// **'The customer and the items on it are lost.'**
  String get discardBillBody;

  /// Cancelled bill refund row
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get givenBackLabel;

  /// Quantity box refused a dot or minus
  ///
  /// In en, this message translates to:
  /// **'Whole numbers only'**
  String get wholeNumbersOnly;

  /// Repair page money row
  ///
  /// In en, this message translates to:
  /// **'Change given back'**
  String get changeGivenBack;

  /// Bill row: what the finance company pays
  ///
  /// In en, this message translates to:
  /// **'{company} pays'**
  String financePays(String company);

  /// Cancel a split bill: each part back by its own method
  ///
  /// In en, this message translates to:
  /// **'Back the way it came'**
  String get refundSameWays;

  /// Remove the picked customer from a new bill
  ///
  /// In en, this message translates to:
  /// **'Not this customer'**
  String get notThisCustomer;

  /// New bill points line
  ///
  /// In en, this message translates to:
  /// **'Wallet points are off. The owner can turn them on in Settings > Money.'**
  String get pointsOffHint;

  /// New bill points line
  ///
  /// In en, this message translates to:
  /// **'Points go to a customer with a record: pick them by their number.'**
  String get pointsNeedCustomer;

  /// New bill points line
  ///
  /// In en, this message translates to:
  /// **'This bill puts {amount} on their wallet'**
  String pointsThisBill(String amount);

  /// Enquiry: keep this model and type the next
  ///
  /// In en, this message translates to:
  /// **'Add another model'**
  String get addAnotherModel;

  /// Enquiry: the most they will pay
  ///
  /// In en, this message translates to:
  /// **'Maximum budget'**
  String get maximumBudget;

  /// WhatsApp thank-you
  ///
  /// In en, this message translates to:
  /// **'Say thank you on WhatsApp?'**
  String get thankYouTitle;

  /// WhatsApp thank-you
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// WhatsApp thank-you
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendOnWhatsApp;

  /// WhatsApp thank-you
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping at {shop}! Bill {invoice}: {amount}. We are happy to help any time.'**
  String thankYouSale(String shop, String invoice, String amount);

  /// WhatsApp thank-you
  ///
  /// In en, this message translates to:
  /// **'Thank you for selling your {phone} to {shop}. Paid to you: {amount}.'**
  String thankYouPurchase(String shop, String phone, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get attAbsent;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Add a punch by hand'**
  String get attAddPunch;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get attApprove;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'approved'**
  String get attApproved;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Send to the owner'**
  String get attAskOwnerTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'by the owner'**
  String get attByOwner;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Clear times'**
  String get attClearHours;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get attCloses;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Days worked'**
  String get attDaysWorked;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Forgot to punch? Ask the owner'**
  String get attForgot;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get attFri;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Grace time: how many minutes after opening still count as on time?'**
  String get attGrace;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Half day'**
  String get attHalfDay;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'When does a day count as a half day?'**
  String get attHalfDayTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Half days'**
  String get attHalfDays;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get attHours;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Opening time is used to find who is late. Closing time is used to count overtime. If you leave them empty, nobody is marked late.'**
  String get attHoursHint;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Opening and closing time'**
  String get attHoursTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get attIn;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Cut some money'**
  String get attLateAmount;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Money cut for each late day'**
  String get attLateAmountBox;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Cut half a day'**
  String get attLateHalfDay;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Late marks'**
  String get attLateMarks;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Just note it'**
  String get attLateNone;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'What happens when someone is late?'**
  String get attLateTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Staff must be at the shop to punch'**
  String get attLocationCheck;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'The app looks at the phone\'s location only at the moment of a punch. It never tracks anyone.'**
  String get attLocationHint;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get attLocationTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'A fake location was found. The punch was not saved.'**
  String get attMocked;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get attMon;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get attNextMonth;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Could not find where you are. Turn on Location in your phone, then try again.'**
  String get attNoFix;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'No punches this month'**
  String get attNoPunches;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get attNoRequests;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Not in yet'**
  String get attNotInYet;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get attNotSet;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Attendance is not switched on for this shop.'**
  String get attOff;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get attOff2;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Open: no punch out'**
  String get attOpenDay;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Days without a punch out'**
  String get attOpenDays;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get attOpens;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get attOtherTime;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get attOut;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Overtime hours'**
  String get attOvertime;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Money for each hour after closing'**
  String get attOvertimeBox;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you do not pay overtime.'**
  String get attOvertimeHint;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get attOvertimeTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Salary ÷ 26'**
  String get attPayDays26;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Salary ÷ 30'**
  String get attPayDays30;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'For a monthly salary, the app divides it to find one day\'s pay (used for absent days and half days).'**
  String get attPayDaysHint;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Salary ÷ days in that month'**
  String get attPayDaysMonth;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'How much is one day of salary?'**
  String get attPayDaysTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get attPrevMonth;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Punch in'**
  String get attPunchIn;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Punch out'**
  String get attPunchOut;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Punched in'**
  String get attPunchedIn;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Punched out'**
  String get attPunchedOut;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'How far from the shop can staff punch?'**
  String get attRadius;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Forgot to punch'**
  String get attReasonForgot;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'The location could not be read'**
  String get attReasonNoLocation;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'No internet: the time could not be checked'**
  String get attReasonOffline;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Not at the shop'**
  String get attReasonOutside;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Refuse'**
  String get attRefuse;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get attRequests;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get attSat;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get attSendToOwner;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Sent to the owner'**
  String get attSentToOwner;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Do these in order. Anything you skip stays off, and staff can still punch in and out.'**
  String get attSettingsHint;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Set the shop spot first. Without it, the distance check cannot work.'**
  String get attSpotNeeded;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Done. This is now the shop spot.'**
  String get attSpotSaved;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Use where I am now as the shop spot'**
  String get attSpotSet;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Change the shop spot to where I am now'**
  String get attSpotSetAgain;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Out with no in'**
  String get attStrayOut;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get attSummary;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get attSun;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get attThu;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get attTue;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Strike out'**
  String get attVoid;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Strike out this punch?'**
  String get attVoidTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get attWed;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Weekly off'**
  String get attWeeklyOff;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Weekly day off'**
  String get attWeeklyOffTitle;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get attWhen;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get attWhoIsIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tap a name to see their month calendar and pay.'**
  String get attTapForCalendar;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Every {n} late marks'**
  String attEveryNLate(int n);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'In since {time}'**
  String attInSince(String time);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Late {min} min'**
  String attLateBy(int min);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String attMinutes(int n);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Out at {time}'**
  String attOutAt(String time);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Under {h} h'**
  String attUnderHours(num h);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'struck out: {why}'**
  String attVoided(String why);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'{n} waiting for the owner'**
  String attWaitingOwner(int n);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Bonus or deduction'**
  String get salAddLine;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get salAdvance;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Advances this month'**
  String get salAdvances;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Bonus (+)'**
  String get salBonus;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get salDaily;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Deduction (−)'**
  String get salDeduction;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Give an advance'**
  String get salGiveAdvance;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Pay for the days worked'**
  String get salGross;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Hourly'**
  String get salHourly;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'What it is for'**
  String get salLineWhat;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get salMarkPaid;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get salMonthly;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'What comes off the pay came to more than the pay.'**
  String get salNegative;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get salNet;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'No pay set yet'**
  String get salNoRate;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Not worked out yet'**
  String get salNotYet;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get salOvertime;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get salRate;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Save the month'**
  String get salSave;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Set the pay'**
  String get salSetRate;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salTitle;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Late marks ({n})'**
  String salLate(int n);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day without a punch out: settle it first} other{{n} days without a punch out: settle them first}}'**
  String salOpenDays(int n);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Paid {day} · {method}'**
  String salPaidOn(String day, String method);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String salPayTitle(String amount);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'{basis}: {amount}'**
  String salRateIs(String basis, String amount);

  /// Pattern lock sheet
  ///
  /// In en, this message translates to:
  /// **'Draw the pattern'**
  String get patternDrawButton;

  /// Pattern lock sheet
  ///
  /// In en, this message translates to:
  /// **'Draw again'**
  String get patternRedraw;

  /// Pattern lock sheet
  ///
  /// In en, this message translates to:
  /// **'A pattern joins at least 4 dots'**
  String get patternFourDots;

  /// Pattern lock sheet
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Repair form IMEI help
  ///
  /// In en, this message translates to:
  /// **'Off the phone (*#06#), not the box'**
  String get imeiOffPhoneHint;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Parts not available'**
  String get reasonNoParts;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Customer did not want it'**
  String get reasonCustomerDeclined;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Cannot be repaired'**
  String get reasonCannotRepair;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Too costly'**
  String get reasonTooCostly;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'New stock'**
  String get reasonNewStock;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get reasonDamaged;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get reasonLost;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Counted again'**
  String get reasonCountedAgain;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Back to the supplier'**
  String get reasonBackToSupplier;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Goodwill'**
  String get reasonGoodwill;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get reasonGift;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get reasonRefund;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get reasonCorrection;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Wrong person'**
  String get reasonWrongPerson;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Wrong time'**
  String get reasonWrongTime;

  /// Usual reason, one tap
  ///
  /// In en, this message translates to:
  /// **'Tapped twice'**
  String get reasonTappedTwice;

  /// Hand-over: method of the change given back
  ///
  /// In en, this message translates to:
  /// **'How was the change given?'**
  String get changeHowGiven;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Make {name} {role}?'**
  String makeRoleQuestion(String name, String role);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'They will see costs, profit and reports, and can change settings and staff.'**
  String get makeAdminBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'They will no longer see reports or change settings and staff.'**
  String get makeStaffBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeRole;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String memberActionsFor(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Throw away your changes?'**
  String get discardChangesTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What you changed here is not saved.'**
  String get discardChangesBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Throw away'**
  String get discardChangesYes;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Returned by a customer'**
  String get reasonReturnedByCustomer;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String rowDue(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Back {date}'**
  String rowHandedBack(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 refund} other{{count} refunds}}'**
  String reportRefundsCount(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Part used: {part}'**
  String historyPart(String part);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Part taken off: {part}'**
  String historyPartRemoved(String part);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Take a part off'**
  String get removePart;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Which part comes off?'**
  String get removePartTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{part} goes back on the shelf and off this job.'**
  String removePartBody(String part);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{part} put back on the shelf'**
  String partRemovedSaved(String part);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{amount} below cost'**
  String belowCost(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Save invite'**
  String get saveInvite;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Log out of this phone?'**
  String get logoutQuestion;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'You will need your email and password to come back in.'**
  String get logoutBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stayLoggedIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'How did the advance go back?'**
  String get advanceHowBack;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Label {number} sent to the printer again'**
  String labelSentAgain(String number);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Label {number} assigned and sent to the printer'**
  String labelAssignedSent(String number);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{problem} — the label is still {number}'**
  String labelStillIs(String problem, String number);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Withdraw the invite for {email}?'**
  String withdrawInviteQuestion(String email);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Added by mistake'**
  String get reasonAddedByMistake;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid out to the customer'**
  String get reasonPaidOut;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'You are the only person in this shop. Nobody will be able to open it again. To keep it, invite somebody and make them admin first.'**
  String get deleteAloneWarning;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The shop will belong to {name} from now on.'**
  String deleteOwnerHandover(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type your password to confirm'**
  String get passwordNeededToDelete;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} has left the shop — nobody sees this task now'**
  String taskGivenToLeaver(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task is given to them. It will show as given to somebody who has left until you give it to someone else.} other{{count} tasks are given to them. They will show as given to somebody who has left until you give them to someone else.}}'**
  String removeOpenTasks(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} (left)'**
  String personLeft(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'On: staff phones show what the shop paid and what it makes.'**
  String get staffSeeCostsOnHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{count} · {cancelled} cancelled'**
  String countWithCancelled(int count, int cancelled);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get recDelete;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get recHide;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show in lists again'**
  String get recUnhide;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hidden from lists'**
  String get recHiddenPill;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String recDeleteTitle(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing in the shop uses it, so it goes from every list. This cannot be undone.'**
  String get recDeleteBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hide {name}?'**
  String recHideTitle(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'It is on bills or repairs, so it cannot be deleted. It is hidden from lists and pickers, and old bills can still open it. You can show it again from its page.'**
  String get recHideBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String recDeleted(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} hidden from lists'**
  String recHidden(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Checking where it is used…'**
  String get recChecking;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Use attendance in this shop'**
  String get attUseTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Off: the punch card, the Attendance page and salary are hidden for everybody. Nothing recorded is lost.'**
  String get attUseHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What is your name?'**
  String get askNameTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The shop sees it on bills, repairs and attendance, instead of your email.'**
  String get askNameBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type your name'**
  String get askNameNeeded;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Salary · {month}'**
  String salTitleFor(String month);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This closes {month} for {name}: no more advances, bonuses or changes, unless you open it again.'**
  String salCloses(String month, String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{month} is not over yet: the days still to come are not counted.'**
  String salNotOver(String month);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} owes {amount}'**
  String salOwesTitle(String name, String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What comes off the pay came to more than the pay. Nothing is paid: {amount} is taken off next month\'s pay.'**
  String salOwesBody(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Carry to next month'**
  String get salCarry;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Closed {date}: {amount} carried to next month'**
  String salCarriedOn(String date, String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open the month again'**
  String get salReopen;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open {month} again?'**
  String salReopenTitle(String month);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What closing it wrote is taken back: the salary expense, or the amount carried to next month. You can change the month and close it again.'**
  String get salReopenBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remove this advance?'**
  String get salRemoveAdvance;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}. It also comes off Expenses.'**
  String salRemoveAdvanceBody(String amount, String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Carried from last month'**
  String get salCarriedLine;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Month saved'**
  String get salSaved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This is part of a salary. Change or remove it on the Salary card: More > Attendance > the person.'**
  String get expenseLinked;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'That time has not come yet. Pick {time} or earlier.'**
  String timeNotYet(String time);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'That time has not come yet: only what already happened is recorded.'**
  String get punchFuture;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The same request is already waiting for the owner.'**
  String get punchRequestWaiting;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'A punch of that kind at that time is already there.'**
  String get punchSameAsPunch;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Already punched that way today: punch the other way first.'**
  String get punchSameKindTwice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The printer did not answer in 30 seconds. Is it on, with paper, and near the phone?'**
  String get btTimeout;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Printing stopped. Print it again from its page.'**
  String get printStopped;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get busyCancel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, your {device} (Order: {order}) has been handed back to you. Thank you for choosing {shop}. - {shop}'**
  String thankYouRepairBack(
    String name,
    String device,
    String order,
    String shop,
  );

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, your {device} (Order: {order}) has been returned to you without repair. Thank you for choosing {shop}. - {shop}'**
  String thankYouRepairReturned(
    String name,
    String device,
    String order,
    String shop,
  );

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Sold before on {date}: open that record'**
  String soldBeforeOn(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'On: staff punch in and out on Home; you see each person\'s month and salary in More > Attendance.'**
  String get attUseOnHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Attendance · {name}'**
  String attMonthOf(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Forgot to punch? Add it by hand'**
  String get attOwnerForgot;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This deletes your login. It cannot be undone.'**
  String get deleteAccountExplainNoShop;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get pickNew;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add a new one'**
  String get pickNewTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Saved to the shop\'s list in Settings and picked here.'**
  String get pickNewHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Loan / App No'**
  String get financeRefLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discount on the whole bill'**
  String get billDiscountButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill discount − {amount} · {reason}'**
  String billDiscountLine(String amount, String reason);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discount in rupees'**
  String get billDiscountAmount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get billDiscountWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'It cannot be more than the bill ({amount})'**
  String billDiscountTooMuch(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Say why — it goes on the bill\'s record'**
  String get billDiscountNeedWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remove the bill discount'**
  String get billDiscountRemove;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Regular customer'**
  String get reasonRegularCustomer;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bargained'**
  String get reasonBargained;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Round off'**
  String get reasonRoundOff;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill discount'**
  String get billDiscountBy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Seller\'s ID card and photo'**
  String get sellerIdAndPhoto;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Seller (camera)'**
  String get sellerLivePhoto;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'ID proof {n}'**
  String extraIdTitle(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Photo of this ID'**
  String get extraIdPhoto;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add another ID proof'**
  String get addAnotherId;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'struck out'**
  String get attVoidedNoReason;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get salGrossMonthly;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Monthly salary, less days missed'**
  String get salGrossMonthlyLess;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Days worked × daily pay'**
  String get salGrossDaily;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hours worked × hourly pay'**
  String get salGrossHourly;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Former staff'**
  String get formerStaff;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'People who have left. Open one to see their month and pay what is owed.'**
  String get formerStaffHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Former staff member'**
  String get formerUnnamed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left on {date}'**
  String formerLeftOn(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left before this was kept'**
  String get formerLeftUnknown;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owed to sellers'**
  String get homeOwedToSellers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n} to pay'**
  String homeOwedSellersCount(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'You owe no seller anything.'**
  String get owedToSellersNone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get owedSellerUnnamed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{owed} left of {price}'**
  String owedPhoneOfPrice(String owed, String price);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Joined on {date}. There is no pay for a month before that.'**
  String salJoinedOn(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left on {date}. There is no pay for a month after that.'**
  String salLeftOn(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This person was not in the shop this month. There is no pay.'**
  String get salNoServiceMonth;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Before joining: 1 day} other{Before joining: {n} days}}'**
  String salBeforeJoining(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{After leaving: 1 day} other{After leaving: {n} days}}'**
  String salAfterLeaving(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get attPresent;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get attLeave;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Leave days'**
  String get attLeaveDays;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Mark as leave'**
  String get attMarkLeave;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Not on leave'**
  String get attUnmarkLeave;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Set this person\'s pay first, then you can mark leave.'**
  String get attLeaveNeedsPay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No punch on this day'**
  String get attNoPunchDay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see its punches.'**
  String get attTapDay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 absent day taken off} other{{n} absent days taken off}}'**
  String salAbsentCut(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 leave day, not taken off} other{{n} leave days, not taken off}}'**
  String salLeaveNotCut(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 leave day, not paid} other{{n} leave days, not paid}}'**
  String salLeaveUnpaid(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server'**
  String get cannotReachTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}. Your shop is safe. The app will try again by itself when the connection is back.'**
  String cannotReachBody(String email);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Trying…'**
  String get cannotReachTrying;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left the shop on {date}'**
  String attRequestLeftOn(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Has left the shop'**
  String get attRequestLeft;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Approved. The punch is on {who}\'s page.'**
  String attApprovedOn(String who);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Approved. {who} has left, so the punch is on their page under Staff > Former staff.'**
  String attApprovedLeft(String who);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Summary · {month}'**
  String attSummaryFor(String month);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No punches in {month}'**
  String attNoPunchesIn(String month);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remove the advance of {amount}'**
  String salRemoveAdvanceOf(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{amount} carried from last month is taken off this month.'**
  String salCarriedFromLast(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tell the customer on WhatsApp?'**
  String get tellCustomerTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Attendance could not be loaded'**
  String get attCouldNotLoad;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay could not be loaded'**
  String get payCouldNotLoad;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Location is turned off'**
  String get locOffTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn on location in the phone\'s settings, so the punch can show you are at the shop. Tap the button: we take you there, and punch when you come back.'**
  String get locOffBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Location is not allowed for this app'**
  String get locDeniedTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Allow location for this app in the phone\'s settings (Permissions, Location). Tap the button: we take you there, and punch when you come back.'**
  String get locDeniedBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The location could not be read'**
  String get locFailedTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Go near a window or outside, make sure location is on, then try again.'**
  String get locFailedBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get locOpenSettings;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Send to the owner instead'**
  String get locSendOwner;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Flip the card'**
  String get homeFlipTooltip;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get homeBackMonth;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Today\'s work'**
  String get homeBackWork;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get homeBackSales;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repairs delivered'**
  String get homeBackRepairs;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get homeBackMoneyOut;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owed by customers'**
  String get homeBackOwed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open reports'**
  String get homeBackReports;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Start the repair'**
  String get stepStart;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Parts arrived: back to work'**
  String get stepResumeParts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Customer said yes: back to work'**
  String get stepResumeApproval;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More for this repair'**
  String get moreRepairTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More for this bill'**
  String get moreBillTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More for this phone'**
  String get morePhoneTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More for this customer'**
  String get moreCustomerTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More for this product'**
  String get moreProductTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More for this enquiry'**
  String get moreEnquiryTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get busyFindingLocation;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Saving your punch…'**
  String get busySavingPunch;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Creating your shop…'**
  String get busyCreatingShop;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get busySigningIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Creating your account…'**
  String get busyCreatingAccount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get busyDeleting;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Checking your day…'**
  String get attLoadingDay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Adding it to the record…'**
  String get photoSavingToRecord;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String photoStep(int n, int total);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'How many you have'**
  String get productStockSection;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Opening stock: how many you have now'**
  String get openingStockLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Recorded as the first delivery, so the history says where the stock started.'**
  String get openingStockHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get reasonOpeningStock;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Order this many'**
  String get reorderQuantityLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'How many to ask the supplier for when it runs low. Empty: enough to get back above the reorder level.'**
  String get reorderQuantityHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Supplier\'s WhatsApp number'**
  String get supplierPhoneLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Saved with the supplier, so a low-stock message goes to them in one tap.'**
  String get supplierPhoneHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number'**
  String get enterValidNumber;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get contactAddSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get contactEditSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add outside person'**
  String get contactAddOutside;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Edit outside person'**
  String get contactEditOutside;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get contactPhoneOptional;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get contactNote;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type a name'**
  String get contactNameNeeded;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} is already on your list. Open their card to change it.'**
  String contactNameTaken(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The name stays the same, so their old bills and repairs still match.'**
  String get contactNameFixed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} is saved.'**
  String contactSaved(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Usual prices'**
  String get usualPricesTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No usual prices yet. Add one here, or the app remembers one from a repair.'**
  String get usualPricesNone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tap a price to change it or take it off.'**
  String get usualPriceHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add usual price'**
  String get usualPriceAdd;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Change usual price'**
  String get usualPriceChange;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get usualPriceProblem;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Like Display change. Join two with +'**
  String get usualPriceProblemHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get usualPricePrice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type the problem'**
  String get usualPriceNeedsProblem;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type a price'**
  String get usualPriceNeedsPrice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Usually {price} with {person} for {problem}.'**
  String usualPriceFor(String person, String price, String problem);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Use {price}'**
  String usualPriceUse(String price);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remember {price} as {person}\'s price for {problem} next time'**
  String usualPriceKeep(String price, String person, String problem);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Message {supplier}'**
  String messageSupplierName(Object supplier);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Only {have} left. Ask {supplier} for {qty}?'**
  String lowStockAskLine(int have, String supplier, int qty);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Out of stock. Ask {supplier} for {qty}?'**
  String outOfStockAskLine(String supplier, int qty);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Message your suppliers'**
  String get messageYourSuppliers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}}'**
  String supplierItemsCount(int n);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add their number'**
  String get supplierAddNumber;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No supplier on this product yet. Add one when you edit it.'**
  String get noSupplierOnProduct;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Received from {supplier}'**
  String receivedFromSupplier(String supplier);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'From which supplier?'**
  String get fromWhichSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No supplier saved'**
  String get noSupplierGroup;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get locAllow;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'not sent to repair (use Repair on its page)'**
  String get notSentToRepair;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'On the bench in Repairs'**
  String get benchTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Marked as being repaired, but there is no repair job for it.'**
  String get benchNoJob;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open the repair job'**
  String get benchOpenJob;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Make the repair job'**
  String get benchMakeJob;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No technician yet'**
  String get benchNoTechnician;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The shop\'s own phone'**
  String get stockPhoneCardTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'When it is repaired it goes back on the shelf.'**
  String get stockPhoneCardHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Opening Google…'**
  String get busyGoogle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Photo taken'**
  String get photoTaken;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get photoRetake;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'ID proof on file'**
  String get idProofOnFile;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'From the phone bought on {date}'**
  String idProofFrom(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What this job cost the shop (only you see this)'**
  String get handOverCostsHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add or change costs'**
  String get editCosts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'New repair: {device}'**
  String newsRepairTitle(String device);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{customer} · taken in by {by}'**
  String newsRepairBody(String customer, String by);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Phone bought: {device}'**
  String newsHandsetTitle(String device);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{seller} · bought in by {by}'**
  String newsHandsetBody(String seller, String by);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bought in by {by}'**
  String newsHandsetBodyNoSeller(String by);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'A phone came in for {customer}'**
  String newsMatchTitle(String customer);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{phone} · they asked about a {asked}. Give them a call.'**
  String newsMatchBody(String phone, String asked);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'A phone may suit {customer}'**
  String newsMaybeTitle(String customer);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{phone} · they asked about a {asked}. Have a look first.'**
  String newsMaybeBody(String phone, String asked);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'New bill {invoice}'**
  String newsBillTitle(String invoice);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{customer} · billed by {by}'**
  String newsBillBody(String customer, String by);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name} sent a punch request'**
  String newsRequestTitle(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open Attendance to approve or refuse'**
  String get newsRequestBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your punch request was approved'**
  String get newsRequestApproved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your punch request was refused'**
  String get newsRequestRefused;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open Attendance to see it'**
  String get newsRequestAnswerBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Check notifications on this phone'**
  String get notifCheckTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed'**
  String get notifAllowed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked — alarms cannot ring'**
  String get notifBlocked;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notifAllowButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get notifOpenSettings;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Alarms ring at the exact minute'**
  String get notifExactOn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Alarms may come a few minutes late'**
  String get notifExactOff;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get notifExactButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'On some phones (Realme, Oppo, Xiaomi, Vivo, Samsung) the phone stops alarms to save battery. Open this app\'s battery settings, choose \"Unrestricted\" or \"No restrictions\", and allow auto-start.'**
  String get notifBatteryNote;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get notifTestNow;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Test the alarm (rings in 1 minute)'**
  String get notifTestAlarm;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get notifTestTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'If you see and hear this, notifications work on this phone.'**
  String get notifTestBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Test alarm'**
  String get notifTestAlarmTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This is how a repair alarm sounds.'**
  String get notifTestAlarmBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Alarm set. Lock the phone and wait one minute.'**
  String get notifTestAlarmSet;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Could not set the alarm on this phone'**
  String get notifTestAlarmFail;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Notifications are only on the phone app'**
  String get notifUnavailable;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get navSuppliers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing owed to suppliers'**
  String get suppliersNothingOwed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No supplier purchases yet. Add one here, or receive stock on a product and say what it cost.'**
  String get suppliersNone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get supplierBought;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get supplierPaid;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get supplierOwed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owed since {date}'**
  String supplierOwedSince(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get supplierPurchaseWord;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get supplierSettled;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get supplierPaymentsTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing paid yet'**
  String get supplierNoPayments;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay supplier'**
  String get paySupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{supplier}: {amount} still owed'**
  String supplierStillOwed(String supplier, String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get supplierPayAmount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get supplierPaymentSaved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Purchase saved'**
  String get supplierPurchaseSaved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What it came to'**
  String get purchaseAmount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get purchasePaidNow;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Leave empty if nothing was paid yet — the rest stays owed until you pay it'**
  String get purchasePaidNowHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill number'**
  String get purchaseInvoice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pick the supplier'**
  String get purchaseNeedSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'More than the purchase came to'**
  String get purchasePaidTooMuch;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Save purchase'**
  String get purchaseSave;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owed to suppliers'**
  String get homeOwedSuppliers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What this delivery cost'**
  String get receiveCostTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Adds it to what you owe the supplier'**
  String get receiveCostHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Money in & out'**
  String get reportCashBookTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get cashBookIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get cashBookOut;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left over'**
  String get cashBookNet;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'How it moved'**
  String get cashBookByMethod;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get cashBookColIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get cashBookColOut;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get cashBookColNet;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{moneyIn} in − {moneyOut} out = {net} · {count} entries'**
  String cashBookCheck(String moneyIn, String moneyOut, String net, int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get cashBookByDay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show all {count} days'**
  String cashBookAllDays(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'See every entry'**
  String get cashBookEveryEntry;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cashBookFilterAll;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No money moved in this period.'**
  String get cashBookNone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The finance company\'s share counts as money in, but it is not in your drawer or bank until they pay you.'**
  String get cashBookFinanceHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill paid'**
  String get cashSourceBillPaid;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Balance collected'**
  String get cashSourceBillBalance;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Finance company\'s share'**
  String get cashSourceFinanced;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repair payment'**
  String get cashSourceRepair;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Change given back'**
  String get cashSourceRepairBack;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill refund'**
  String get cashSourceBillRefund;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get cashSourceExpense;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Phone bought'**
  String get cashSourcePhone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Supplier payment'**
  String get cashSourceSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Not settled yet'**
  String get notSettledTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Customers owe you'**
  String get notSettledOwedToYou;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Finance companies owe you (this period)'**
  String get notSettledFinance;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'You owe phone sellers'**
  String get notSettledSellers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'You owe suppliers'**
  String get notSettledSuppliers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Advances held on repairs in the shop'**
  String get notSettledAdvances;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Wallet credit owed to customers'**
  String get notSettledWallet;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Everything is settled.'**
  String get notSettledNothing;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String notSettledRecords(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Costs with no payment record'**
  String get costsNoPaymentTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'These are costs written on repairs and phones. Nothing says when or how they were paid, so they are not in Money out. If cash was paid for them, add it as an expense so it shows.'**
  String get costsNoPaymentHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repair raw material'**
  String get costRepairRaw;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repair outside labour'**
  String get costRepairOutside;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Phone repairs & other costs'**
  String get costPhoneRepairs;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Money in & out, as a spreadsheet (CSV)'**
  String get exportLedger;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get handOverPaidFull;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Part now, rest due'**
  String get handOverPartDue;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'They pay now'**
  String get handOverPayingNow;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left due: {amount}'**
  String handOverLeftDue(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The rest stays on their account. Collect it later from the repair page or Due payments.'**
  String get handOverLeftDueHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hand over · {amount} left due'**
  String handOverLeaveDue(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'That is more than is owed'**
  String get handOverPaidTooMuch;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} due'**
  String collectDueButton(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Collect a due payment'**
  String get collectDueTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Amount collected'**
  String get collectDueAmount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get collectDueSaved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Due collected'**
  String get ledgerDueCollected;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Still due'**
  String get ledgerStillDue;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repair balances'**
  String get dueRepairsHeading;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{amount} due on {job}'**
  String dueOnRepair(String amount, String job);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a gentle reminder that {amount} is still pending on your repair {job}. - {shop}'**
  String waRepairDueReminder(
    String name,
    String amount,
    String job,
    String shop,
  );

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Find a customer'**
  String get customerSearchLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type a name or number'**
  String get customerSearchHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nobody found. Type their number below to add them.'**
  String get customerSearchNobody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'These are asked when the app opens. If you missed one, or your phone did not show the question, allow it here.'**
  String get notifAskedAtOpen;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'If the button does nothing: phone Settings > Apps > this app > Notifications > turn on \"Allow notifications\".'**
  String get notifWhereNotif;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'If the button does nothing (Oppo, Realme and some others hide this page): phone Settings > Apps > this app > look for \"Alarms & reminders\" and turn it on. Or Settings > Apps > Special app access > Alarms & reminders > this app. Without it, alarms come a few minutes late.'**
  String get notifWhereExact;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Battery (the phone cannot tell the app this one, so check it yourself): phone Settings > Battery > this app > \"Unrestricted\" / \"Allow background activity\". On Oppo/Realme also Settings > Apps > this app > \"Auto-start\" on.'**
  String get notifWhereBattery;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill and print details'**
  String get setPrintDetails;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Logo, hours, terms, warranty wording'**
  String get printDetailsSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What your printed bills, job sheets and purchase forms say besides the shop\'s name and address (those are in Shop details). If you leave a box empty, the standard words are printed.'**
  String get printDetailsHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Shop logo'**
  String get printLogoTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Printed at the top left of every bill and sheet. A square picture works best.'**
  String get printLogoHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No logo yet'**
  String get printLogoNone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Choose picture'**
  String get printLogoGallery;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get printLogoCamera;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get printLogoRemove;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Logo saved'**
  String get printLogoSaved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Logo removed'**
  String get printLogoRemoved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Could not save the logo. {error}'**
  String printLogoFailed(String error);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Business hours'**
  String get printHours;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'For example 10:00 AM - 9:00 PM. Left empty: not printed.'**
  String get printHoursHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Faint watermark behind the page'**
  String get printWatermarkOn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Watermark text'**
  String get printWatermark;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left empty: the shop\'s name'**
  String get printWatermarkHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Message at the foot of a bill'**
  String get printFooter;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left empty: Thank you for your business!'**
  String get printFooterHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Technician\'s title on job sheets'**
  String get printTechLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Left empty: Repair Engineer'**
  String get printTechLabelHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Warranty wording on the repair bill'**
  String get printWarrantyText;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Terms under a sale bill'**
  String get printInvoiceTerms;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Terms on the repair job sheet'**
  String get printServiceTerms;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Seller\'s declaration when you buy a phone'**
  String get printPurchaseTerms;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'One point on each line. Empty prints none.'**
  String get printTermsHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Use the standard wording'**
  String get printUseStandard;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Save print details'**
  String get printSave;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Print details saved'**
  String get printSaved;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'See a sample bill'**
  String get printPreview;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid for what (adds to stock)'**
  String get purchaseForWhat;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pick a product you already have, or add a new one. What you bought goes into its stock.'**
  String get purchaseForWhatHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'New product: {name}'**
  String purchaseProductNew(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'How many bought'**
  String get purchaseQuantity;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Enter how many were bought (1 or more)'**
  String get purchaseNeedQuantity;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Selling price of one'**
  String get purchaseSellingPrice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'A new product needs its selling price'**
  String get purchaseNeedSelling;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Purchase saved. {quantity} added to {name}'**
  String purchaseStockAdded(int quantity, String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Purchase saved, but the stock was not added. Receive it on the product\'s page.'**
  String get purchaseStockFailed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Outside labour people'**
  String get optionOutsideLabour;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Offered when you pay someone for outside work on a repair.'**
  String get hintOutsideLabour;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Outside labour paid'**
  String get cashSourceOutsideLabour;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Outside work done by'**
  String get outsideLabourPerson;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid to them'**
  String get outsideLabourPaidSoFar;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Still to pay them'**
  String get outsideLabourStillOwed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay outside labour'**
  String get outsideLabourPayButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay for outside work'**
  String get outsideLabourPayTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Amount paid now'**
  String get outsideLabourPayAmount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pick who did the outside work'**
  String get outsideLabourNeedPerson;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Still owed to them: {amount}'**
  String outsideLabourOwedHint(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Payment to {name} saved'**
  String outsideLabourPaidSaved(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pick from the row or add a new name'**
  String get outsideLabourPickOrAdd;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Card photos added (no number typed)'**
  String get idProofPhotosOnly;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Address (house, street, area)'**
  String get addressLineLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'City or town'**
  String get addressCityLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get addressPincodeLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'A pincode has 6 digits'**
  String get addressPincodeBad;

  /// No description provided for @idScanPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'Reading a card works only on the phone'**
  String get idScanPhoneOnly;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Read the card with the camera'**
  String get idScanButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Photograph the FRONT of the Aadhaar card'**
  String get idScanFront;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Now the BACK of the card'**
  String get idScanBack;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Skip the back'**
  String get idScanSkipBack;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Check what was read'**
  String get idScanTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'A camera can make mistakes. Fix any line that is wrong.'**
  String get idScanHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing could be read. Try again in good light, or type it.'**
  String get idScanNothing;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Use these details'**
  String get idScanUse;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get idScanDob;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get idScanGender;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Father / mother / husband'**
  String get idScanRelative;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Address on the card'**
  String get idScanAddress;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Details from the ID card'**
  String get idDetailsTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remove these details'**
  String get idDetailsRemove;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'When you save the purchase, the ID number is kept on it and these details go on the seller\'s customer record.'**
  String get idScanSavesPurchase;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'When you save, these details go on this customer\'s record.'**
  String get idScanSavesCustomer;

  /// Asked when a scanned ID card has an address different from the customer's (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Use the address from the ID card?'**
  String get idAddressUseTitle;

  /// The two addresses, the customer's and the card's
  ///
  /// In en, this message translates to:
  /// **'The ID card says {fromCard}. The saved address is {current}.'**
  String idAddressUseBody(String current, String fromCard);

  /// Replace the customer's address with the card's
  ///
  /// In en, this message translates to:
  /// **'Use the card\'s address'**
  String get idAddressUseYes;

  /// Keep the customer's address
  ///
  /// In en, this message translates to:
  /// **'Keep the saved one'**
  String get idAddressUseNo;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get idScanPincode;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discard the scanned details?'**
  String get idScanDiscardTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What the camera read, and anything you fixed here, will be lost.'**
  String get idScanDiscardBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get idScanDiscardYes;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Leave this form?'**
  String get leaveFormTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What you typed is kept as a draft. Open the form again to carry on.'**
  String get leaveFormBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveFormYes;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Photo {number} of {total}: {name}'**
  String shotsNext(String number, String total, String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get shotsTake;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get shotsSkip;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Skipped: {name}'**
  String shotsSkipped(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No repair has outside work yet. When a job sends work outside, pick who did it beside the outside labour amount.'**
  String get outsideLabourPageEmpty;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing owed for outside work'**
  String get outsideLabourNothingOwed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No person picked'**
  String get outsideLabourNoPerson;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get outsideLabourAgreed;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get outsideLabourPaidLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get outsideLabourOwedLabel;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay all ₹{amount}'**
  String outsideLabourPayAll(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get outsideLabourJobPaid;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Older jobs did not load. Showing recent ones only.'**
  String get outsideLabourOlderNotLoaded;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String outsideLabourPayOne(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get shotsClose;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo taken} other{{count} photos taken}}'**
  String shotsTaken(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The camera did not open. Close this to use the phone\'s own camera.'**
  String get shotsNoCamera;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show the front of the phone'**
  String get shotGuideFront;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn the phone over'**
  String get shotGuideTurnOver;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn the phone to show its left side'**
  String get shotGuideLeft;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn the phone to show its right side'**
  String get shotGuideRight;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tip the phone to show its top and bottom'**
  String get shotGuideEdges;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show the front of the ID card'**
  String get shotGuideCardFront;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn the ID card over'**
  String get shotGuideCardTurnOver;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the seller\'s face'**
  String get shotGuideFace;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Line up the next photo'**
  String get shotGuideAny;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Punching is not ready yet'**
  String get punchNotReadyTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The shop location is not set'**
  String get punchGapLocation;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Opening and closing time are not set'**
  String get punchGapHours;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your pay is not set'**
  String get punchGapPay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Ask the owner to finish this in Settings. Then you can punch in.'**
  String get punchAskOwner;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Set up attendance'**
  String get punchOpenSetup;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Set each staff member\'s pay on their attendance page.'**
  String get punchOwnerSetPay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Overtime pay per hour'**
  String get salOvertimeRate;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the shop\'s overtime rate. Type 0 for no overtime pay for this person.'**
  String get salOvertimeHelp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Monthly is for full-time staff. Daily or hourly suits part-time staff.'**
  String get salBasisHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Print payslip'**
  String get salPrintSlip;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Print all payslips'**
  String get salPrintAllSlips;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No one has pay set for this month yet.'**
  String get salSlipNothing;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paper designs'**
  String get setPapers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Choose how bills and forms look'**
  String get setPapersSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Sticker label design'**
  String get setLabelDesign;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Choose what shows on the sticker and where'**
  String get setLabelDesignSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get paperBill;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repair job card'**
  String get paperJobCard;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Final repair bill'**
  String get paperFinalBill;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Phone purchase form'**
  String get paperDeclaration;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pay slip'**
  String get paperPayslip;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get designClassic;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get designModern;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get designCompact;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Black and white'**
  String get designPlain;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pick a design'**
  String get designPick;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get designInUse;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Changed by you'**
  String get designChanged;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Change this design'**
  String get designChange;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Main colour'**
  String get designColour;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Top of the page'**
  String get designTop;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get designTopClassic;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Colour bar'**
  String get designTopBand;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'In the middle'**
  String get designTopCentered;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get designTopSimple;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Space at the edge'**
  String get designMargin;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get marginTight;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get marginNormal;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get marginWide;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show my logo'**
  String get designShowLogo;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show terms and warranty'**
  String get designShowTerms;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show the faint shop name behind'**
  String get designShowWatermark;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Light colour behind boxes'**
  String get designShaded;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Go back to the original'**
  String get designReset;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'See a sample'**
  String get designSample;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Everyone in this shop prints with what you choose here.'**
  String get designThisPhone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No preview'**
  String get designNoPreview;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get labelPartShop;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Phone name'**
  String get labelPartTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get labelPartSubtitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get labelPartBarcode;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Number (always shown)'**
  String get labelPartNumber;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get labelPartPrice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get labelDesignStandard;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Big price'**
  String get labelDesignBigPrice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Barcode only'**
  String get labelDesignBarcode;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Name and price'**
  String get labelDesignNamePrice;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What shows, top to bottom'**
  String get labelParts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Sticker size'**
  String get labelSizeTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bigger writing'**
  String get labelBigText;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get labelMoveUp;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get labelMoveDown;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This size is used when printing from the phone\'s print menu. A Bluetooth printer uses the size set under Label printer.'**
  String get labelSizeNote;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewButton;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get previewZoomIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get previewZoomOut;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Fit to screen'**
  String get previewFit;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Pinch or double-tap to zoom. Drag to move.'**
  String get previewHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The preview cannot be drawn on this phone. You can still print or send it.'**
  String get previewUnavailable;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Getting the page ready'**
  String get previewLoading;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String previewPage(int n, int total);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Messages when the app is closed'**
  String get pushCheckTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This phone is signed up for messages when the app is closed.'**
  String get pushPhoneYes;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This phone is not signed up yet. Open the app with internet on, allow notifications, then look here again.'**
  String get pushPhoneNo;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The shop\'s server has not sent any message yet. If your team has been working, the server part is not set up or not deployed.'**
  String get pushServerNever;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The shop\'s server last sent a message on {date}.'**
  String pushServerLast(String date);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'You are not sent news about what you did yourself. To test, ask a staff member on another phone to take in a repair or make a bill. The owner phone should buzz even when the app is closed.'**
  String get pushNotYours;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get moreChangeStatus;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Looks like one you already have'**
  String get similarTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'“{value}” is close to one on the list. Use that one, or add yours as a new one?'**
  String similarBody(String value);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Use “{value}”'**
  String similarUse(String value);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add “{value}” as new'**
  String similarAddNew(String value);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add “{value}”'**
  String addOptionNamed(String value);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing paid yet'**
  String get ledgerNothingYet;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get ledgerPaid;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid in total'**
  String get ledgerPaidTotal;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get ledgerAdvance;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid at pickup'**
  String get ledgerAtPickup;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get ledgerGivenBack;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get ledgerStillToCollect;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid at the counter'**
  String get ledgerAtCounter;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Collected later'**
  String get ledgerCollectedLater;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get ledgerRefund;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid to the seller'**
  String get ledgerToSeller;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid for the phone'**
  String get ledgerPurchase;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Still to pay the seller'**
  String get ledgerStillToPay;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get ledgerCosts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get ledgerResult;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Scan the IMEI first'**
  String get imeiTopTitle;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Brand, model and IMEI fill in'**
  String get imeiTopBody;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Scan IMEI'**
  String get imeiTopButton;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get imeiTopAgain;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Looking for the model...'**
  String get imeiTopLooking;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Model found: {device}'**
  String imeiTopFound(String device);

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'This model is not in the list yet. Type the brand and model below.'**
  String get imeiTopNotFound;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Could not check the model list now. Type the brand and model below.'**
  String get imeiTopCouldNot;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'The list says {device}. What is typed below is different.'**
  String imeiTopDiffers(String device);

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'Use the list'**
  String get imeiTopUse;

  /// Scan the IMEI first, at the top of a form
  ///
  /// In en, this message translates to:
  /// **'The last digit of this IMEI does not add up. Scan again or check the number.'**
  String get imeiTopCheckDigit;

  /// Reading an ID card with the camera
  ///
  /// In en, this message translates to:
  /// **'Photograph the FRONT of the {card}'**
  String idScanFrontOf(String card);

  /// Reading an ID card with the camera
  ///
  /// In en, this message translates to:
  /// **'Aadhaar card'**
  String get idScanCardAadhaar;

  /// Reading an ID card with the camera
  ///
  /// In en, this message translates to:
  /// **'PAN card'**
  String get idScanCardPan;

  /// Reading an ID card with the camera
  ///
  /// In en, this message translates to:
  /// **'Voter ID card'**
  String get idScanCardVoter;

  /// Reading an ID card with the camera
  ///
  /// In en, this message translates to:
  /// **'driving licence'**
  String get idScanCardLicence;

  /// No description provided for @dateMonthsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String dateMonthsCount(int count);

  /// No description provided for @dateOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get dateOneYear;

  /// No description provided for @reportRangeFrom.
  ///
  /// In en, this message translates to:
  /// **'From which day?'**
  String get reportRangeFrom;

  /// No description provided for @reportRangeTo.
  ///
  /// In en, this message translates to:
  /// **'Until which day?'**
  String get reportRangeTo;

  /// No description provided for @settingsSounds.
  ///
  /// In en, this message translates to:
  /// **'Clicks and buzzes'**
  String get settingsSounds;

  /// No description provided for @settingsSoundsHelp.
  ///
  /// In en, this message translates to:
  /// **'A tick on the date wheels, a click and buzz when a scan is read or something is saved, two buzzes when it did not save. Follows this phone\'s touch sounds and vibration settings.'**
  String get settingsSoundsHelp;

  /// No description provided for @attHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How attendance and pay work'**
  String get attHowTitle;

  /// No description provided for @attHow1.
  ///
  /// In en, this message translates to:
  /// **'Staff tap Punch in when they arrive and Punch out when they leave. The button is on the Home screen.'**
  String get attHow1;

  /// No description provided for @attHow2.
  ///
  /// In en, this message translates to:
  /// **'At the end of the month, open More > Attendance and tap a person. You see days worked, late days and overtime.'**
  String get attHow2;

  /// No description provided for @attHow3.
  ///
  /// In en, this message translates to:
  /// **'On that same page you set the salary, add advances, bonus or cuts, and tap Paid. The money is added to Money out.'**
  String get attHow3;

  /// No description provided for @attSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup progress'**
  String get attSetupTitle;

  /// No description provided for @attCheckSpot.
  ///
  /// In en, this message translates to:
  /// **'Shop spot saved (or the distance check is off)'**
  String get attCheckSpot;

  /// No description provided for @attCheckHours.
  ///
  /// In en, this message translates to:
  /// **'Opening time set'**
  String get attCheckHours;

  /// No description provided for @attCheckOff.
  ///
  /// In en, this message translates to:
  /// **'Weekly day off chosen'**
  String get attCheckOff;

  /// No description provided for @attCheckOffStatus.
  ///
  /// In en, this message translates to:
  /// **'Distance check is off'**
  String get attCheckOffStatus;

  /// No description provided for @attCardWhere.
  ///
  /// In en, this message translates to:
  /// **'Where is your shop?'**
  String get attCardWhere;

  /// No description provided for @attCardWhereHelp.
  ///
  /// In en, this message translates to:
  /// **'If this is on, staff can punch only when they are at the shop. Stand inside your shop, near the counter, and tap the green button once.'**
  String get attCardWhereHelp;

  /// No description provided for @attSpotIsSet.
  ///
  /// In en, this message translates to:
  /// **'Shop spot is saved'**
  String get attSpotIsSet;

  /// No description provided for @attSpotIsMissing.
  ///
  /// In en, this message translates to:
  /// **'Shop spot is not saved yet'**
  String get attSpotIsMissing;

  /// No description provided for @attSpotHow.
  ///
  /// In en, this message translates to:
  /// **'Tip: switch on Location in your phone and wait a few seconds. Do this when you are inside the shop, not outside.'**
  String get attSpotHow;

  /// No description provided for @attRadiusSmall.
  ///
  /// In en, this message translates to:
  /// **'50 m: a small shop, staff must be inside or at the door.'**
  String get attRadiusSmall;

  /// No description provided for @attRadiusMedium.
  ///
  /// In en, this message translates to:
  /// **'100 m: the shop and the street in front of it. A good choice for most shops.'**
  String get attRadiusMedium;

  /// No description provided for @attRadiusLarge.
  ///
  /// In en, this message translates to:
  /// **'200 m: a big shop, or a shop inside a market or mall.'**
  String get attRadiusLarge;

  /// No description provided for @attRadiusHuge.
  ///
  /// In en, this message translates to:
  /// **'500 m: a very large area. Staff can punch from quite far away.'**
  String get attRadiusHuge;

  /// No description provided for @attLateHelp.
  ///
  /// In en, this message translates to:
  /// **'A person is late if they punch in after opening time plus grace time.'**
  String get attLateHelp;

  /// No description provided for @attHalfDayHelp.
  ///
  /// In en, this message translates to:
  /// **'If someone works fewer hours than this in a day, the day counts as half. Off means every day with a punch counts as a full day.'**
  String get attHalfDayHelp;

  /// No description provided for @attWeeklyOffHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick the day or days the shop is closed for staff. These days are not counted as absent.'**
  String get attWeeklyOffHelp;

  /// No description provided for @attPayCardTitle.
  ///
  /// In en, this message translates to:
  /// **'How pay is worked out'**
  String get attPayCardTitle;

  /// No description provided for @attPayCardHelp.
  ///
  /// In en, this message translates to:
  /// **'These two settings are used when you open a person\'s month to pay their salary.'**
  String get attPayCardHelp;

  /// No description provided for @attPayExampleMonth.
  ///
  /// In en, this message translates to:
  /// **'Example: in a 31-day month, a day of salary is the salary ÷ 31.'**
  String get attPayExampleMonth;

  /// No description provided for @attPayExample.
  ///
  /// In en, this message translates to:
  /// **'Example: a salary of ₹{salary} ÷ {days} = ₹{perDay} for one day.'**
  String attPayExample(String salary, String days, String perDay);

  /// No description provided for @staffRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can do what'**
  String get staffRolesTitle;

  /// No description provided for @staffRoleAdminLong.
  ///
  /// In en, this message translates to:
  /// **'The owner and people you trust. They see costs, profit, reports and salary, and can change settings and staff.'**
  String get staffRoleAdminLong;

  /// No description provided for @staffRoleStaffLong.
  ///
  /// In en, this message translates to:
  /// **'Your team. They punch in, make bills, take repairs and sell. They cannot see costs, profit, reports or salary, and cannot change settings.'**
  String get staffRoleStaffLong;

  /// No description provided for @staffRolesHowTo.
  ///
  /// In en, this message translates to:
  /// **'To add a person, tap Invite and type their email. They sign in with that email and join. To change a role or remove a person, tap the three-dot (more) button next to their name.'**
  String get staffRolesHowTo;

  /// No description provided for @staffRoleAdminShort.
  ///
  /// In en, this message translates to:
  /// **'Admin: sees costs, profit, reports and salary, and can change settings and staff.'**
  String get staffRoleAdminShort;

  /// No description provided for @staffRoleStaffShort.
  ///
  /// In en, this message translates to:
  /// **'Staff: can bill, sell and take repairs. Cannot see costs, profit, reports or salary, and cannot change settings.'**
  String get staffRoleStaffShort;

  /// No description provided for @salStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'How to pay this salary'**
  String get salStepsTitle;

  /// No description provided for @salSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Check the days and amounts above.\n2. Add any advance already given, and any bonus or cut.\n3. Tap Save the month to keep it.\n4. Tap Mark paid when you hand over the money. It is added to Money out.'**
  String get salSteps;

  /// No description provided for @salBasisMonthlyHelp.
  ///
  /// In en, this message translates to:
  /// **'Monthly: the same salary every month. Money is cut for absent days and half days.'**
  String get salBasisMonthlyHelp;

  /// No description provided for @salBasisDailyHelp.
  ///
  /// In en, this message translates to:
  /// **'Daily: a rate for each day the person worked.'**
  String get salBasisDailyHelp;

  /// No description provided for @salBasisHourlyHelp.
  ///
  /// In en, this message translates to:
  /// **'Hourly: a rate for each hour the person worked.'**
  String get salBasisHourlyHelp;

  /// No description provided for @setWhatIsThis.
  ///
  /// In en, this message translates to:
  /// **'What is this for?'**
  String get setWhatIsThis;

  /// No description provided for @setDiscountsExample.
  ///
  /// In en, this message translates to:
  /// **'Example: a ₹1,000 bill with Family (10%) means the customer pays ₹900.'**
  String get setDiscountsExample;

  /// No description provided for @repairWarrantyExample.
  ///
  /// In en, this message translates to:
  /// **'Example: 30 days. A phone handed back on 1 March is in warranty until 31 March.'**
  String get repairWarrantyExample;

  /// No description provided for @checklistExample.
  ///
  /// In en, this message translates to:
  /// **'Example: Display, Touch, Charging, Speaker. Staff tick each one on the repair page before handing the phone back.'**
  String get checklistExample;

  /// No description provided for @shopDetailsExtra.
  ///
  /// In en, this message translates to:
  /// **'Fill these once. Every staff phone uses the same details.'**
  String get shopDetailsExtra;

  /// No description provided for @setPapersSubLong.
  ///
  /// In en, this message translates to:
  /// **'Pick how each paper looks: bills, job sheets, purchase forms and payslips. Tap a design to see a sample, then choose it.'**
  String get setPapersSubLong;

  /// No description provided for @setLabelDesignSubLong.
  ///
  /// In en, this message translates to:
  /// **'Pick what is printed on the small sticker for phones and products (name, price, IMEI, barcode) and where it goes.'**
  String get setLabelDesignSubLong;

  /// No description provided for @helpStartTour.
  ///
  /// In en, this message translates to:
  /// **'Start the tour'**
  String get helpStartTour;

  /// No description provided for @lineCustomers.
  ///
  /// In en, this message translates to:
  /// **'Everyone who bought, sold or repaired here'**
  String get lineCustomers;

  /// No description provided for @lineDuePayments.
  ///
  /// In en, this message translates to:
  /// **'Money customers still owe you'**
  String get lineDuePayments;

  /// No description provided for @lineEnquiries.
  ///
  /// In en, this message translates to:
  /// **'What customers asked for'**
  String get lineEnquiries;

  /// No description provided for @lineScanner.
  ///
  /// In en, this message translates to:
  /// **'Find a phone, product or repair by its code'**
  String get lineScanner;

  /// No description provided for @lineLabels.
  ///
  /// In en, this message translates to:
  /// **'Price stickers for phones and products'**
  String get lineLabels;

  /// No description provided for @lineExpenses.
  ///
  /// In en, this message translates to:
  /// **'Money going out of the shop'**
  String get lineExpenses;

  /// No description provided for @lineSuppliers.
  ///
  /// In en, this message translates to:
  /// **'The shops you buy stock from'**
  String get lineSuppliers;

  /// No description provided for @lineReports.
  ///
  /// In en, this message translates to:
  /// **'How the shop is doing'**
  String get lineReports;

  /// No description provided for @lineRatings.
  ///
  /// In en, this message translates to:
  /// **'Stars your customers gave'**
  String get lineRatings;

  /// No description provided for @lineTasksAdmin.
  ///
  /// In en, this message translates to:
  /// **'Jobs you give to staff'**
  String get lineTasksAdmin;

  /// No description provided for @lineTasksStaff.
  ///
  /// In en, this message translates to:
  /// **'Jobs the owner gave you'**
  String get lineTasksStaff;

  /// No description provided for @lineImportContacts.
  ///
  /// In en, this message translates to:
  /// **'Bring customers in from this phone\'s contacts'**
  String get lineImportContacts;

  /// No description provided for @lineProducts.
  ///
  /// In en, this message translates to:
  /// **'Things you sell, and how many are left'**
  String get lineProducts;

  /// No description provided for @lineOutsideLabour.
  ///
  /// In en, this message translates to:
  /// **'People outside the shop who do repairs for you'**
  String get lineOutsideLabour;

  /// No description provided for @lineOwedToSellers.
  ///
  /// In en, this message translates to:
  /// **'Money you still owe for phones you bought'**
  String get lineOwedToSellers;

  /// No description provided for @lineStaff.
  ///
  /// In en, this message translates to:
  /// **'People who work in the shop'**
  String get lineStaff;

  /// No description provided for @lineAttendance.
  ///
  /// In en, this message translates to:
  /// **'Who came to work, and when'**
  String get lineAttendance;

  /// No description provided for @introProducts.
  ///
  /// In en, this message translates to:
  /// **'Things you sell, like cases, chargers and glass. See how many are left and what to order. A sale takes the stock down by itself.'**
  String get introProducts;

  /// No description provided for @introOutsideLabour.
  ///
  /// In en, this message translates to:
  /// **'People outside the shop who do repairs for you. See what each one did, what you paid and what you still owe them.'**
  String get introOutsideLabour;

  /// No description provided for @introOwedToSellers.
  ///
  /// In en, this message translates to:
  /// **'People who sold a phone to the shop and are not paid in full yet. Tap Pay seller when you give the money.'**
  String get introOwedToSellers;

  /// No description provided for @introStaff.
  ///
  /// In en, this message translates to:
  /// **'People who work in the shop. Add a person, and choose what each one can see and do.'**
  String get introStaff;

  /// No description provided for @introAttendance.
  ///
  /// In en, this message translates to:
  /// **'Who came to work, and when. Staff punch in when they come and punch out when they leave.'**
  String get introAttendance;

  /// No description provided for @rateSayFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get rateSayFriendly;

  /// No description provided for @rateSayExplained.
  ///
  /// In en, this message translates to:
  /// **'Explained well'**
  String get rateSayExplained;

  /// No description provided for @rateSayQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick to help'**
  String get rateSayQuick;

  /// No description provided for @rateSayRude.
  ///
  /// In en, this message translates to:
  /// **'Not polite'**
  String get rateSayRude;

  /// No description provided for @rateSayUnexplained.
  ///
  /// In en, this message translates to:
  /// **'Did not explain'**
  String get rateSayUnexplained;

  /// No description provided for @rateSayWaited.
  ///
  /// In en, this message translates to:
  /// **'Made me wait'**
  String get rateSayWaited;

  /// No description provided for @rateSayWorks.
  ///
  /// In en, this message translates to:
  /// **'Works perfectly'**
  String get rateSayWorks;

  /// No description provided for @rateSayNeat.
  ///
  /// In en, this message translates to:
  /// **'Neat work'**
  String get rateSayNeat;

  /// No description provided for @rateSaySafe.
  ///
  /// In en, this message translates to:
  /// **'Data was safe'**
  String get rateSaySafe;

  /// No description provided for @rateSayNotfixed.
  ///
  /// In en, this message translates to:
  /// **'Problem not fixed'**
  String get rateSayNotfixed;

  /// No description provided for @rateSayNewproblem.
  ///
  /// In en, this message translates to:
  /// **'New problem came'**
  String get rateSayNewproblem;

  /// No description provided for @rateSayUntidy.
  ///
  /// In en, this message translates to:
  /// **'Not neat'**
  String get rateSayUntidy;

  /// No description provided for @rateSayQuality.
  ///
  /// In en, this message translates to:
  /// **'Good quality'**
  String get rateSayQuality;

  /// No description provided for @rateSayWanted.
  ///
  /// In en, this message translates to:
  /// **'Just what I wanted'**
  String get rateSayWanted;

  /// No description provided for @rateSayChoice.
  ///
  /// In en, this message translates to:
  /// **'Many choices'**
  String get rateSayChoice;

  /// No description provided for @rateSayNotastold.
  ///
  /// In en, this message translates to:
  /// **'Not as told'**
  String get rateSayNotastold;

  /// No description provided for @rateSayFault.
  ///
  /// In en, this message translates to:
  /// **'Has a problem'**
  String get rateSayFault;

  /// No description provided for @rateSayFewchoices.
  ///
  /// In en, this message translates to:
  /// **'Few choices'**
  String get rateSayFewchoices;

  /// No description provided for @rateSayOntime.
  ///
  /// In en, this message translates to:
  /// **'Ready on time'**
  String get rateSayOntime;

  /// No description provided for @rateSayGoodprice.
  ///
  /// In en, this message translates to:
  /// **'Good price'**
  String get rateSayGoodprice;

  /// No description provided for @rateSaySlow.
  ///
  /// In en, this message translates to:
  /// **'Took too long'**
  String get rateSaySlow;

  /// No description provided for @rateSayCostly.
  ///
  /// In en, this message translates to:
  /// **'Price too high'**
  String get rateSayCostly;

  /// No description provided for @rateSaySurprise.
  ///
  /// In en, this message translates to:
  /// **'Not told about the cost'**
  String get rateSaySurprise;

  /// No description provided for @ratePartWho.
  ///
  /// In en, this message translates to:
  /// **'The person who helped you'**
  String get ratePartWho;

  /// No description provided for @ratePartRepair.
  ///
  /// In en, this message translates to:
  /// **'The repair'**
  String get ratePartRepair;

  /// No description provided for @ratePartSale.
  ///
  /// In en, this message translates to:
  /// **'What you bought'**
  String get ratePartSale;

  /// No description provided for @ratePartTime.
  ///
  /// In en, this message translates to:
  /// **'Time and price'**
  String get ratePartTime;

  /// No description provided for @rateStepPick.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars'**
  String get rateStepPick;

  /// No description provided for @rateLike.
  ///
  /// In en, this message translates to:
  /// **'What did you like?'**
  String get rateLike;

  /// No description provided for @rateBetter.
  ///
  /// In en, this message translates to:
  /// **'What could be better?'**
  String get rateBetter;

  /// No description provided for @rateWrong.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get rateWrong;

  /// No description provided for @rateMany.
  ///
  /// In en, this message translates to:
  /// **'Pick as many as you want'**
  String get rateMany;

  /// No description provided for @rateNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get rateNext;

  /// No description provided for @rateSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get rateSkip;

  /// No description provided for @rateTitleAny.
  ///
  /// In en, this message translates to:
  /// **'Rate us'**
  String get rateTitleAny;

  /// No description provided for @ratingsWeakTitle.
  ///
  /// In en, this message translates to:
  /// **'Which part is weak'**
  String get ratingsWeakTitle;

  /// No description provided for @ratingsNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody named'**
  String get ratingsNobody;

  /// No description provided for @ratingsByPerson.
  ///
  /// In en, this message translates to:
  /// **'By person'**
  String get ratingsByPerson;

  /// No description provided for @ratingsSells.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get ratingsSells;

  /// No description provided for @ratingsPartWho.
  ///
  /// In en, this message translates to:
  /// **'The person who helped'**
  String get ratingsPartWho;

  /// No description provided for @ratingsPartSale.
  ///
  /// In en, this message translates to:
  /// **'What was bought'**
  String get ratingsPartSale;

  /// No description provided for @setRatingAnswers.
  ///
  /// In en, this message translates to:
  /// **'Ready answers'**
  String get setRatingAnswers;

  /// No description provided for @setRatingAnswersSub.
  ///
  /// In en, this message translates to:
  /// **'What customers can tap when they rate'**
  String get setRatingAnswersSub;

  /// No description provided for @setRatingAnswersHelp.
  ///
  /// In en, this message translates to:
  /// **'After the stars, the customer can tap one of these. High stars and low stars have their own list. A change is used for the next rating you ask for.'**
  String get setRatingAnswersHelp;

  /// No description provided for @setRatingHigh.
  ///
  /// In en, this message translates to:
  /// **'4 or 5 stars'**
  String get setRatingHigh;

  /// No description provided for @setRatingLow.
  ///
  /// In en, this message translates to:
  /// **'1 to 3 stars'**
  String get setRatingLow;

  /// No description provided for @setRatingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an answer'**
  String get setRatingAdd;

  /// No description provided for @setRatingReset.
  ///
  /// In en, this message translates to:
  /// **'Put back the usual answers'**
  String get setRatingReset;

  /// No description provided for @setRatingLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 40 letters.'**
  String get setRatingLong;

  /// No description provided for @setRatingFull.
  ///
  /// In en, this message translates to:
  /// **'Up to 8 answers in one list. Take one off first.'**
  String get setRatingFull;

  /// No description provided for @setRatingHave.
  ///
  /// In en, this message translates to:
  /// **'This answer is already in the list.'**
  String get setRatingHave;

  /// No description provided for @setRatingNone.
  ///
  /// In en, this message translates to:
  /// **'No answers here. The customer sees only the stars.'**
  String get setRatingNone;

  /// No description provided for @ratingBill.
  ///
  /// In en, this message translates to:
  /// **'Bill {number}'**
  String ratingBill(String number);

  /// No description provided for @rateStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String rateStepOf(int step, int total);

  /// No description provided for @introCustomers.
  ///
  /// In en, this message translates to:
  /// **'Everyone who bought, sold or repaired a phone with you. Tap a person to see their bills, repairs, wallet and what they owe. You can add a person here, or with Add new while making a bill or taking a repair.'**
  String get introCustomers;

  /// No description provided for @introDuePayments.
  ///
  /// In en, this message translates to:
  /// **'Money customers still owe the shop, from bills and repairs, one row per customer. Tap a customer to collect. Bills paid by finance are not here, because the finance company pays you.'**
  String get introDuePayments;

  /// No description provided for @introEnquiries.
  ///
  /// In en, this message translates to:
  /// **'Customers who asked for a phone or part you did not have. Save what they want and their number, set a call-back day, and tap Call when it is due.'**
  String get introEnquiries;

  /// No description provided for @introScanner.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at an IMEI or a barcode to find the phone, product or repair it belongs to.'**
  String get introScanner;

  /// No description provided for @introLabels.
  ///
  /// In en, this message translates to:
  /// **'Print price stickers for phones and products on your label printer. What the sticker shows is set in Settings > Label design.'**
  String get introLabels;

  /// No description provided for @introExpenses.
  ///
  /// In en, this message translates to:
  /// **'Money going out of the shop: rent, tea, parts, salary and more. Every entry is counted in Reports.'**
  String get introExpenses;

  /// No description provided for @introSuppliers.
  ///
  /// In en, this message translates to:
  /// **'The shops you buy stock from. Record what you bought, what you paid and what you still owe, and pay the rest later.'**
  String get introSuppliers;

  /// No description provided for @introReports.
  ///
  /// In en, this message translates to:
  /// **'How the shop is doing: money in, money out and profit for a day, week, month or any dates you pick. Only admins see this page.'**
  String get introReports;

  /// No description provided for @introRatings.
  ///
  /// In en, this message translates to:
  /// **'Stars customers gave after a repair, with how many people answered the rating link.'**
  String get introRatings;

  /// No description provided for @introTasksAdmin.
  ///
  /// In en, this message translates to:
  /// **'Jobs you give to staff, one-time or every day. Staff see their jobs in My Tasks and tick them when done.'**
  String get introTasksAdmin;

  /// No description provided for @introTasksStaff.
  ///
  /// In en, this message translates to:
  /// **'Jobs the owner gave you. Tick each one when it is done.'**
  String get introTasksStaff;

  /// No description provided for @introImportContacts.
  ///
  /// In en, this message translates to:
  /// **'Bring customers in from this phone\'s contacts, so nobody has to type them again.'**
  String get introImportContacts;

  /// No description provided for @homeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get homeAttendance;

  /// No description provided for @homeLateCount.
  ///
  /// In en, this message translates to:
  /// **'Late · {count}'**
  String homeLateCount(int count);

  /// No description provided for @homeDueTodayCount.
  ///
  /// In en, this message translates to:
  /// **'Due today · {count}'**
  String homeDueTodayCount(int count);

  /// No description provided for @homeReadyCount.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup · {count}'**
  String homeReadyCount(int count);

  /// No description provided for @homeCallBacksCount.
  ///
  /// In en, this message translates to:
  /// **'Call-backs today · {count}'**
  String homeCallBacksCount(int count);

  /// No description provided for @homeReadySince.
  ///
  /// In en, this message translates to:
  /// **'ready since {when}'**
  String homeReadySince(String when);

  /// No description provided for @homeReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello, your {device} is ready. Please come and collect it.'**
  String homeReadyMessage(String device);

  /// No description provided for @homeWants.
  ///
  /// In en, this message translates to:
  /// **'Wants {model}'**
  String homeWants(String model);

  /// No description provided for @homeCallAt.
  ///
  /// In en, this message translates to:
  /// **'call at {time}'**
  String homeCallAt(String time);

  /// No description provided for @homeCallSince.
  ///
  /// In en, this message translates to:
  /// **'call back since {when}'**
  String homeCallSince(String when);

  /// No description provided for @homeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get homeYesterday;

  /// No description provided for @homeCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get homeCall;

  /// No description provided for @homeWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get homeWhatsApp;

  /// No description provided for @homeSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to call, left for WhatsApp'**
  String get homeSwipeHint;

  /// No description provided for @homeNoNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number saved for this customer'**
  String get homeNoNumber;

  /// No description provided for @homeCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the dialler or WhatsApp'**
  String get homeCouldNotOpen;

  /// No description provided for @homeMostAsked.
  ///
  /// In en, this message translates to:
  /// **'Most asked: {models}'**
  String homeMostAsked(String models);

  /// No description provided for @homeOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'owner only'**
  String get homeOwnerOnly;

  /// No description provided for @homeBillsNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Bills not paid yet'**
  String get homeBillsNotPaid;

  /// No description provided for @homeStartNew.
  ///
  /// In en, this message translates to:
  /// **'New sale, repair, phone buy or enquiry'**
  String get homeStartNew;

  /// No description provided for @homeCloseMenu.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get homeCloseMenu;

  /// No description provided for @homeWorkedToday.
  ///
  /// In en, this message translates to:
  /// **'{time} today'**
  String homeWorkedToday(String time);

  /// No description provided for @homeClock.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min {s} s'**
  String homeClock(String h, String m, String s);

  /// No description provided for @tabHeaderOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String tabHeaderOpen(int count);

  /// No description provided for @tabHeaderLate.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String tabHeaderLate(int count);

  /// No description provided for @tabHeaderDueToday.
  ///
  /// In en, this message translates to:
  /// **'{count} due today'**
  String tabHeaderDueToday(int count);

  /// No description provided for @tabHeaderToday.
  ///
  /// In en, this message translates to:
  /// **'Today ₹{amount}'**
  String tabHeaderToday(String amount);

  /// No description provided for @tabHeaderOwed.
  ///
  /// In en, this message translates to:
  /// **'₹{amount} owed'**
  String tabHeaderOwed(String amount);

  /// No description provided for @tabHeaderOnHand.
  ///
  /// In en, this message translates to:
  /// **'{count} on hand'**
  String tabHeaderOnHand(int count);

  /// No description provided for @tabHeaderPaid.
  ///
  /// In en, this message translates to:
  /// **'paid ₹{amount}'**
  String tabHeaderPaid(String amount);

  /// No description provided for @chipLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get chipLate;

  /// No description provided for @chipReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get chipReady;

  /// No description provided for @chipWaitingOk.
  ///
  /// In en, this message translates to:
  /// **'Waiting for OK'**
  String get chipWaitingOk;

  /// No description provided for @chipPartsAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for parts'**
  String get chipPartsAwaiting;

  /// No description provided for @helpRepairTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the tabs mean'**
  String get helpRepairTabsTitle;

  /// No description provided for @helpRepairTabs.
  ///
  /// In en, this message translates to:
  /// **'Open = every job still in the shop. My jobs = the ones given to you. Due today = promised for today. Late = the promised day has passed. Ready = fixed, waiting for the customer. Waiting for OK = the customer has to agree to the price. The rest are the job\'s step. A search looks through every job, finished ones too.'**
  String get helpRepairTabs;

  /// No description provided for @helpSaleTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the tabs mean'**
  String get helpSaleTabsTitle;

  /// No description provided for @helpSaleTabs.
  ///
  /// In en, this message translates to:
  /// **'Completed = bills that are done; the stock has gone out. Drafts = bills started and not finished: nothing has moved yet, so finish them or throw them away. Cancelled = bills that were undone. All = every bill.'**
  String get helpSaleTabs;

  /// No description provided for @swipeToContactHint.
  ///
  /// In en, this message translates to:
  /// **'Slide right to call, left for WhatsApp'**
  String get swipeToContactHint;

  /// No description provided for @pickDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDateTitle;

  /// No description provided for @timeNowAt.
  ///
  /// In en, this message translates to:
  /// **'Now · {time}'**
  String timeNowAt(String time);

  /// No description provided for @patternSheetSub.
  ///
  /// In en, this message translates to:
  /// **'Draw it the way the customer unlocks the phone'**
  String get patternSheetSub;

  /// No description provided for @patternOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get patternOrder;

  /// No description provided for @patternSheetHint.
  ///
  /// In en, this message translates to:
  /// **'The ringed dot is where the customer starts. Draw it while they watch, then ask them to check.'**
  String get patternSheetHint;

  /// No description provided for @imeiScanWaiting.
  ///
  /// In en, this message translates to:
  /// **'Point at the barcode'**
  String get imeiScanWaiting;

  /// No description provided for @formDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'draft saved'**
  String get formDraftSaved;

  /// No description provided for @repStepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer and phone'**
  String get repStepCustomer;

  /// No description provided for @repStepLock.
  ///
  /// In en, this message translates to:
  /// **'Lock and issues'**
  String get repStepLock;

  /// No description provided for @repStepMoney.
  ///
  /// In en, this message translates to:
  /// **'Money and dates'**
  String get repStepMoney;

  /// No description provided for @repStepCustomerQ.
  ///
  /// In en, this message translates to:
  /// **'Whose phone is it?'**
  String get repStepCustomerQ;

  /// No description provided for @repStepLockQ.
  ///
  /// In en, this message translates to:
  /// **'How is it locked, and what is wrong?'**
  String get repStepLockQ;

  /// No description provided for @wizNextTo.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String wizNextTo(String step);

  /// No description provided for @ownerOnly.
  ///
  /// In en, this message translates to:
  /// **'Owner only'**
  String get ownerOnly;

  /// No description provided for @saleStepBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get saleStepBill;

  /// No description provided for @saleStepPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get saleStepPayment;

  /// No description provided for @saleStepBillQ.
  ///
  /// In en, this message translates to:
  /// **'Who is buying, and what?'**
  String get saleStepBillQ;

  /// No description provided for @saleStepPaymentQ.
  ///
  /// In en, this message translates to:
  /// **'How are they paying?'**
  String get saleStepPaymentQ;

  /// No description provided for @saleScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a phone or product'**
  String get saleScanTitle;

  /// No description provided for @saleScanBody.
  ///
  /// In en, this message translates to:
  /// **'It goes straight onto the bill'**
  String get saleScanBody;

  /// No description provided for @saleScanAlready.
  ///
  /// In en, this message translates to:
  /// **'{name} is already on this bill'**
  String saleScanAlready(String name);

  /// No description provided for @saleScanNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the shop has the code {code}'**
  String saleScanNothing(String code);

  /// No description provided for @saleScanAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the bill'**
  String saleScanAdded(String name);

  /// Sale: the camera that stays open
  ///
  /// In en, this message translates to:
  /// **'Scan the next item, or tap Done'**
  String get saleScanNext;

  /// No description provided for @saleScanCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item added} other{{count} items added}}'**
  String saleScanCount(int count);

  /// No description provided for @saleScanNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'No more {name} on the shelf'**
  String saleScanNoneLeft(String name);

  /// No description provided for @saleLinesPieces.
  ///
  /// In en, this message translates to:
  /// **'{lines, plural, =1{1 line} other{{lines} lines}} · {pieces, plural, =1{1 piece} other{{pieces} pieces}}'**
  String saleLinesPieces(int lines, int pieces);

  /// No description provided for @billDiscountRupees.
  ///
  /// In en, this message translates to:
  /// **'₹ amount'**
  String get billDiscountRupees;

  /// No description provided for @billDiscountPercent.
  ///
  /// In en, this message translates to:
  /// **'% of the bill'**
  String get billDiscountPercent;

  /// No description provided for @billDiscountNewTotal.
  ///
  /// In en, this message translates to:
  /// **'{off} off · new total {total}'**
  String billDiscountNewTotal(String off, String total);

  /// No description provided for @pickSearchBrand.
  ///
  /// In en, this message translates to:
  /// **'Search or type a brand'**
  String get pickSearchBrand;

  /// No description provided for @pickSearchModels.
  ///
  /// In en, this message translates to:
  /// **'Search {brand} models'**
  String pickSearchModels(String brand);

  /// Label over the payment method chips on the sale form (board Sale-B2).
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get salePaidBy;

  /// Home row name (board C-Home): sentence case.
  ///
  /// In en, this message translates to:
  /// **'Open enquiries'**
  String get homeRowEnquiries;

  /// Home row name (board C-Home).
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get homeRowLowStock;

  /// Home row name (board C-Home).
  ///
  /// In en, this message translates to:
  /// **'Pending bills'**
  String get homeRowPendingBills;

  /// Home row for money customers owe (board C-Home calls it Credit due).
  ///
  /// In en, this message translates to:
  /// **'Credit due'**
  String get homeRowCreditDue;

  /// Home forest top: what went out today, short (board C-Home).
  ///
  /// In en, this message translates to:
  /// **'{amount} spent'**
  String homeSpentShort(String amount);

  /// No description provided for @rowTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today {time}'**
  String rowTodayAt(String time);

  /// No description provided for @stkAcross.
  ///
  /// In en, this message translates to:
  /// **'Across'**
  String get stkAcross;

  /// No description provided for @stkAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to the sticker'**
  String get stkAdd;

  /// No description provided for @stkAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to the sticker'**
  String get stkAddTitle;

  /// No description provided for @stkAlignLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get stkAlignLeft;

  /// No description provided for @stkAlignMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get stkAlignMiddle;

  /// No description provided for @stkAlignRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get stkAlignRight;

  /// No description provided for @stkBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get stkBarcode;

  /// No description provided for @stkBigger.
  ///
  /// In en, this message translates to:
  /// **'Bigger writing'**
  String get stkBigger;

  /// No description provided for @stkBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get stkBold;

  /// No description provided for @stkBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get stkBox;

  /// No description provided for @stkCanvasHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a part to pick it. Drag it anywhere; drag a corner to make it bigger or smaller.'**
  String get stkCanvasHint;

  /// No description provided for @stkChangeWords.
  ///
  /// In en, this message translates to:
  /// **'Change words'**
  String get stkChangeWords;

  /// No description provided for @stkCodeType.
  ///
  /// In en, this message translates to:
  /// **'Code type'**
  String get stkCodeType;

  /// No description provided for @stkCodesShapes.
  ///
  /// In en, this message translates to:
  /// **'Codes and shapes'**
  String get stkCodesShapes;

  /// No description provided for @stkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get stkCopy;

  /// No description provided for @stkDashed.
  ///
  /// In en, this message translates to:
  /// **'Dashed'**
  String get stkDashed;

  /// No description provided for @stkDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get stkDate;

  /// No description provided for @stkDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get stkDelete;

  /// No description provided for @stkDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stkDetails;

  /// No description provided for @stkFilledIn.
  ///
  /// In en, this message translates to:
  /// **'Filled in when printing'**
  String get stkFilledIn;

  /// No description provided for @stkForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Every phone in the shop prints this sticker'**
  String get stkForEveryone;

  /// No description provided for @stkGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get stkGrade;

  /// No description provided for @stkHolds.
  ///
  /// In en, this message translates to:
  /// **'What the code holds'**
  String get stkHolds;

  /// No description provided for @stkImei.
  ///
  /// In en, this message translates to:
  /// **'IMEI'**
  String get stkImei;

  /// No description provided for @stkImeiNote.
  ///
  /// In en, this message translates to:
  /// **'Scanning finds the phone by its label number. A code with the IMEI is for the customer or a buyer to read.'**
  String get stkImeiNote;

  /// No description provided for @stkKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get stkKeepEditing;

  /// No description provided for @stkLabelNumber.
  ///
  /// In en, this message translates to:
  /// **'Label number'**
  String get stkLabelNumber;

  /// No description provided for @stkLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get stkLarge;

  /// No description provided for @stkLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to the sticker are not saved. Other phones still print the old one.'**
  String get stkLeaveBody;

  /// No description provided for @stkLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get stkLeaveTitle;

  /// No description provided for @stkLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get stkLine;

  /// No description provided for @stkMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get stkMedium;

  /// No description provided for @stkNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get stkNotSaved;

  /// No description provided for @stkOnSticker.
  ///
  /// In en, this message translates to:
  /// **'On the sticker'**
  String get stkOnSticker;

  /// No description provided for @stkOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get stkOther;

  /// No description provided for @stkOtherSize.
  ///
  /// In en, this message translates to:
  /// **'Sticker size in mm'**
  String get stkOtherSize;

  /// No description provided for @stkOwnWords.
  ///
  /// In en, this message translates to:
  /// **'Your own words'**
  String get stkOwnWords;

  /// No description provided for @stkOwnWordsHint.
  ///
  /// In en, this message translates to:
  /// **'For example: No return after 7 days'**
  String get stkOwnWordsHint;

  /// No description provided for @stkPhoneName.
  ///
  /// In en, this message translates to:
  /// **'Phone name'**
  String get stkPhoneName;

  /// No description provided for @stkPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get stkPrice;

  /// No description provided for @stkPrintTest.
  ///
  /// In en, this message translates to:
  /// **'Print this sticker on my printer'**
  String get stkPrintTest;

  /// No description provided for @stkQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get stkQr;

  /// No description provided for @stkRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get stkRedo;

  /// No description provided for @stkSave.
  ///
  /// In en, this message translates to:
  /// **'Save for everyone'**
  String get stkSave;

  /// No description provided for @stkSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Every phone now prints this sticker.'**
  String get stkSaved;

  /// No description provided for @stkShopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get stkShopName;

  /// No description provided for @stkShopPhone.
  ///
  /// In en, this message translates to:
  /// **'Shop phone'**
  String get stkShopPhone;

  /// No description provided for @stkSize.
  ///
  /// In en, this message translates to:
  /// **'Sticker size'**
  String get stkSize;

  /// No description provided for @stkSizeRange.
  ///
  /// In en, this message translates to:
  /// **'Width 15 to 72 mm, height 10 to 150 mm.'**
  String get stkSizeRange;

  /// No description provided for @stkSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get stkSmall;

  /// No description provided for @stkSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller writing'**
  String get stkSmaller;

  /// No description provided for @stkSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get stkSolid;

  /// No description provided for @stkStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get stkStyle;

  /// No description provided for @stkTall.
  ///
  /// In en, this message translates to:
  /// **'Tall (mm)'**
  String get stkTall;

  /// No description provided for @stkThick.
  ///
  /// In en, this message translates to:
  /// **'Thick'**
  String get stkThick;

  /// No description provided for @stkThickness.
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get stkThickness;

  /// No description provided for @stkThin.
  ///
  /// In en, this message translates to:
  /// **'Thin'**
  String get stkThin;

  /// No description provided for @stkThrowAway.
  ///
  /// In en, this message translates to:
  /// **'Throw away changes'**
  String get stkThrowAway;

  /// No description provided for @stkTopFirst.
  ///
  /// In en, this message translates to:
  /// **'top layer first'**
  String get stkTopFirst;

  /// No description provided for @stkUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get stkUndo;

  /// No description provided for @stkUndoAll.
  ///
  /// In en, this message translates to:
  /// **'Undo all'**
  String get stkUndoAll;

  /// No description provided for @stkUpDown.
  ///
  /// In en, this message translates to:
  /// **'Up and down'**
  String get stkUpDown;

  /// No description provided for @stkWide.
  ///
  /// In en, this message translates to:
  /// **'Wide (mm)'**
  String get stkWide;

  /// No description provided for @stkQrSize.
  ///
  /// In en, this message translates to:
  /// **'Size · {mm} mm'**
  String stkQrSize(String mm);

  /// No description provided for @stkShowOnSticker.
  ///
  /// In en, this message translates to:
  /// **'Show {part} on the sticker'**
  String stkShowOnSticker(String part);

  /// No description provided for @lpLanguage.
  ///
  /// In en, this message translates to:
  /// **'Printer language'**
  String get lpLanguage;

  /// No description provided for @lpLangEscpos.
  ///
  /// In en, this message translates to:
  /// **'Most printers'**
  String get lpLangEscpos;

  /// No description provided for @lpLangTspl.
  ///
  /// In en, this message translates to:
  /// **'TSPL label printer'**
  String get lpLangTspl;

  /// No description provided for @lpLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'If the sticker comes out as lines of letters and numbers, pick the other one.'**
  String get lpLanguageHint;

  /// No description provided for @lpGap.
  ///
  /// In en, this message translates to:
  /// **'Gap between stickers: {mm} mm'**
  String lpGap(String mm);

  /// No description provided for @lpGapAuto.
  ///
  /// In en, this message translates to:
  /// **'Gap between stickers: the printer finds it'**
  String get lpGapAuto;

  /// No description provided for @payHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay and work hours'**
  String get payHoursTitle;

  /// No description provided for @payHoursOptional.
  ///
  /// In en, this message translates to:
  /// **'Leave the pay empty to set it later from their attendance page.'**
  String get payHoursOptional;

  /// No description provided for @payType.
  ///
  /// In en, this message translates to:
  /// **'Pay type'**
  String get payType;

  /// No description provided for @payAmountMonthly.
  ///
  /// In en, this message translates to:
  /// **'Salary a month'**
  String get payAmountMonthly;

  /// No description provided for @payAmountDaily.
  ///
  /// In en, this message translates to:
  /// **'Pay for one day'**
  String get payAmountDaily;

  /// No description provided for @payAmountHourly.
  ///
  /// In en, this message translates to:
  /// **'Pay for one hour'**
  String get payAmountHourly;

  /// No description provided for @payWorkHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Work hours'**
  String get payWorkHoursTitle;

  /// No description provided for @payTimesHelp.
  ///
  /// In en, this message translates to:
  /// **'Late is counted after the punch-in time. Work after the punch-out time is overtime.'**
  String get payTimesHelp;

  /// No description provided for @payPunchIn.
  ///
  /// In en, this message translates to:
  /// **'Punch-in time'**
  String get payPunchIn;

  /// No description provided for @payPunchOut.
  ///
  /// In en, this message translates to:
  /// **'Punch-out time'**
  String get payPunchOut;

  /// No description provided for @payShopTime.
  ///
  /// In en, this message translates to:
  /// **'{time}, the shop\'s'**
  String payShopTime(String time);

  /// No description provided for @payUseShopTime.
  ///
  /// In en, this message translates to:
  /// **'Use the shop\'s time'**
  String get payUseShopTime;

  /// No description provided for @payHalfDay.
  ///
  /// In en, this message translates to:
  /// **'Half day'**
  String get payHalfDay;

  /// No description provided for @payHalfDayHelp.
  ///
  /// In en, this message translates to:
  /// **'A day worked shorter than this counts as half a day.'**
  String get payHalfDayHelp;

  /// No description provided for @payHalfDayShop.
  ///
  /// In en, this message translates to:
  /// **'Shop\'s rule (off)'**
  String get payHalfDayShop;

  /// No description provided for @payHalfDayShopIs.
  ///
  /// In en, this message translates to:
  /// **'Shop\'s rule: {rule}'**
  String payHalfDayShopIs(String rule);

  /// No description provided for @payNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the pay to keep these hours, or clear them.'**
  String get payNeedAmount;

  /// No description provided for @payEndsBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The punch-out time must be after the punch-in time.'**
  String get payEndsBeforeStart;

  /// No description provided for @payHalfDayTooLong.
  ///
  /// In en, this message translates to:
  /// **'A half day must be shorter than the whole working day.'**
  String get payHalfDayTooLong;

  /// No description provided for @payHoursFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String payHoursFromTo(String from, String to);

  /// No description provided for @payInviteKept.
  ///
  /// In en, this message translates to:
  /// **'Pay from their first day: {pay}'**
  String payInviteKept(String pay);

  /// No description provided for @attHoursOrder.
  ///
  /// In en, this message translates to:
  /// **'The closing time must be after the opening time.'**
  String get attHoursOrder;

  /// No description provided for @salLineNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write what it is for and the amount.'**
  String get salLineNeeded;

  /// No description provided for @paySaved.
  ///
  /// In en, this message translates to:
  /// **'Pay and work hours saved'**
  String get paySaved;

  /// No description provided for @photoChooseMany.
  ///
  /// In en, this message translates to:
  /// **'Choose photos from gallery (up to {count})'**
  String photoChooseMany(int count);

  /// No description provided for @photoBatch.
  ///
  /// In en, this message translates to:
  /// **'{number} of {count}'**
  String photoBatch(int number, int count);

  /// No description provided for @photosSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} photos saved'**
  String photosSaved(int count);

  /// No description provided for @photosSavedSome.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {count} photos saved. {reason}'**
  String photosSavedSome(int saved, int count, String reason);

  /// No description provided for @compatibleModels.
  ///
  /// In en, this message translates to:
  /// **'Compatible models'**
  String get compatibleModels;

  /// No description provided for @compatibleModelsHelp.
  ///
  /// In en, this message translates to:
  /// **'Press space after each model: T12, T67. Search finds the product by these.'**
  String get compatibleModelsHelp;

  /// No description provided for @rateAskHow.
  ///
  /// In en, this message translates to:
  /// **'How should the customer rate?'**
  String get rateAskHow;

  /// No description provided for @rateHereTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer rates on this phone'**
  String get rateHereTitle;

  /// No description provided for @rateHereHelp.
  ///
  /// In en, this message translates to:
  /// **'Hand your phone to the customer. Nothing to set up.'**
  String get rateHereHelp;

  /// No description provided for @rateLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a link on WhatsApp'**
  String get rateLinkTitle;

  /// No description provided for @rateLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'They rate later, from their own phone.'**
  String get rateLinkHelp;

  /// No description provided for @ratePageNotUp.
  ///
  /// In en, this message translates to:
  /// **'Rating links are not set up yet, so nothing was sent. Let the customer rate on this phone instead.'**
  String get ratePageNotUp;

  /// No description provided for @ratePageOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet, so the link was not sent. Try again, or let the customer rate on this phone.'**
  String get ratePageOffline;

  /// No description provided for @ratingsByTechnician.
  ///
  /// In en, this message translates to:
  /// **'By technician'**
  String get ratingsByTechnician;

  /// No description provided for @ratingsNoTechnician.
  ///
  /// In en, this message translates to:
  /// **'No technician named'**
  String get ratingsNoTechnician;

  /// No description provided for @ratingsShowingFor.
  ///
  /// In en, this message translates to:
  /// **'Ratings for {name}'**
  String ratingsShowingFor(String name);

  /// No description provided for @ratingsTapToFilter.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to see only their ratings.'**
  String get ratingsTapToFilter;

  /// No description provided for @importFileIsExcel.
  ///
  /// In en, this message translates to:
  /// **'This is an Excel file. In Excel or Google Sheets, save it as CSV, then pick that file.'**
  String get importFileIsExcel;

  /// No description provided for @importNoneInFile.
  ///
  /// In en, this message translates to:
  /// **'No mobile numbers found in that file.'**
  String get importNoneInFile;

  /// No description provided for @importNoneOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No mobile numbers found in this phone\'s contacts.'**
  String get importNoneOnPhone;

  /// No description provided for @exportHow.
  ///
  /// In en, this message translates to:
  /// **'Save or send?'**
  String get exportHow;

  /// No description provided for @exportSaveToPhone.
  ///
  /// In en, this message translates to:
  /// **'Save on this phone'**
  String get exportSaveToPhone;

  /// No description provided for @exportSaveToPhoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder, like Downloads.'**
  String get exportSaveToPhoneHelp;

  /// No description provided for @exportSendHelp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, Gmail, Drive and more.'**
  String get exportSendHelp;

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {name}'**
  String exportSaved(String name);

  /// No description provided for @notifPushOn.
  ///
  /// In en, this message translates to:
  /// **'Team news (new repairs, jobs given to you) comes even when the app is closed.'**
  String get notifPushOn;

  /// No description provided for @notifPushWaiting.
  ///
  /// In en, this message translates to:
  /// **'This phone is ready for team news, but the shop has not sent any from the server yet. Until it does, news shows only while the app is open.'**
  String get notifPushWaiting;

  /// No description provided for @notifPushOff.
  ///
  /// In en, this message translates to:
  /// **'This phone is not signed up for team news yet, so news shows only while the app is open. Allow notifications, then close and open the app.'**
  String get notifPushOff;

  /// No description provided for @forgotNeedsEmail.
  ///
  /// In en, this message translates to:
  /// **'Type your email above, then tap \"Forgotten password\".'**
  String get forgotNeedsEmail;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Phone sold, no bill'**
  String get cashSourcePhoneSold;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'How was it paid?'**
  String get soldHowPaid;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Get your shop ready'**
  String get setupTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String setupProgress(int done, int total);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get setupHide;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String setupSeeAll(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get setupShowLess;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Hidden. You can bring it back from Settings.'**
  String get setupHiddenNote;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Show the setup list on Home again'**
  String get setupSettingsSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add shop phone and address'**
  String get setupShopDetails;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'They print on every bill'**
  String get setupShopDetailsWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add your shop logo'**
  String get setupLogo;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'It prints at the top of your bills'**
  String get setupLogoWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Turn on wallet points'**
  String get setupRewards;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Customers earn points on each bill and spend them next time'**
  String get setupRewardsWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Check your discounts'**
  String get setupDiscounts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bills offer {list}. Make them yours.'**
  String setupDiscountsWhy(String list);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Set repair warranty days'**
  String get setupWarranty;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Each finished repair shows until when it is covered'**
  String get setupWarrantyWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Invite your staff'**
  String get setupStaff;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Each person gets their own login, punch in and pay slip'**
  String get setupStaffWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bring in your customers'**
  String get setupCustomers;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'From your phone\'s contacts or a file'**
  String get setupCustomersWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add your products'**
  String get setupProducts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Sell from stock and see what is running low'**
  String get setupProductsWhy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tap Delete for ever, then pick your Google account to confirm.'**
  String get deleteConfirmWithGoogle;

  /// No description provided for @wizIdDetails.
  ///
  /// In en, this message translates to:
  /// **'Seller\'s ID'**
  String get wizIdDetails;

  /// No description provided for @wizMoreMoney.
  ///
  /// In en, this message translates to:
  /// **'More: repair cost, other cost'**
  String get wizMoreMoney;

  /// No description provided for @photoIdFront.
  ///
  /// In en, this message translates to:
  /// **'ID front'**
  String get photoIdFront;

  /// No description provided for @photoIdBack.
  ///
  /// In en, this message translates to:
  /// **'ID back'**
  String get photoIdBack;

  /// No description provided for @photoSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get photoSeller;

  /// No description provided for @wizSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get wizSign;

  /// No description provided for @wizPhotosHeading.
  ///
  /// In en, this message translates to:
  /// **'Photos of the phone'**
  String get wizPhotosHeading;

  /// No description provided for @wizHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get wizHow;

  /// No description provided for @wizSaveBuyAnother.
  ///
  /// In en, this message translates to:
  /// **'Save, print & buy another'**
  String get wizSaveBuyAnother;

  /// No description provided for @wizBuyAnother.
  ///
  /// In en, this message translates to:
  /// **'Buy another'**
  String get wizBuyAnother;

  /// No description provided for @stkNoLogoTitle.
  ///
  /// In en, this message translates to:
  /// **'No shop logo yet'**
  String get stkNoLogoTitle;

  /// No description provided for @stkNoLogoBody.
  ///
  /// In en, this message translates to:
  /// **'Add your logo once in Settings › Bill and print details. It prints on bills and can go on every sticker.'**
  String get stkNoLogoBody;

  /// No description provided for @stkAddLogo.
  ///
  /// In en, this message translates to:
  /// **'Add the logo'**
  String get stkAddLogo;

  /// No description provided for @stkNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get stkNotNow;

  /// No description provided for @stkFromShopDetails.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the shop\'s details when the sticker prints.'**
  String get stkFromShopDetails;

  /// No description provided for @stkShowAs.
  ///
  /// In en, this message translates to:
  /// **'Show as'**
  String get stkShowAs;

  /// No description provided for @stkShopLogo.
  ///
  /// In en, this message translates to:
  /// **'Shop logo'**
  String get stkShopLogo;

  /// No description provided for @stkLogoFrom.
  ///
  /// In en, this message translates to:
  /// **'The logo from Settings › Bill and print details, printed in black and white.'**
  String get stkLogoFrom;

  /// No description provided for @stkHowDark.
  ///
  /// In en, this message translates to:
  /// **'How dark'**
  String get stkHowDark;

  /// No description provided for @stkLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get stkLighter;

  /// No description provided for @stkDarker.
  ///
  /// In en, this message translates to:
  /// **'Darker'**
  String get stkDarker;

  /// No description provided for @stkNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get stkNormal;

  /// No description provided for @stkColours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get stkColours;

  /// No description provided for @stkWhiteOnBlack.
  ///
  /// In en, this message translates to:
  /// **'White on black'**
  String get stkWhiteOnBlack;

  /// No description provided for @stkBlackOnWhite.
  ///
  /// In en, this message translates to:
  /// **'Black on white'**
  String get stkBlackOnWhite;

  /// No description provided for @stkDragCorner.
  ///
  /// In en, this message translates to:
  /// **'Or drag a corner on the sticker.'**
  String get stkDragCorner;

  /// No description provided for @stkProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get stkProductName;

  /// No description provided for @stkJobNumber.
  ///
  /// In en, this message translates to:
  /// **'Job number'**
  String get stkJobNumber;

  /// No description provided for @stkCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get stkCustomer;

  /// No description provided for @stkCustomerPhone.
  ///
  /// In en, this message translates to:
  /// **'Customer phone'**
  String get stkCustomerPhone;

  /// No description provided for @stkPhoneModel.
  ///
  /// In en, this message translates to:
  /// **'Phone model'**
  String get stkPhoneModel;

  /// No description provided for @stkProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get stkProblem;

  /// No description provided for @stkDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get stkDueDate;

  /// No description provided for @stkKindsHint.
  ///
  /// In en, this message translates to:
  /// **'Each sticker has its own design. Tap one to change it.'**
  String get stkKindsHint;

  /// No description provided for @stkUseProduct.
  ///
  /// In en, this message translates to:
  /// **'Product sticker'**
  String get stkUseProduct;

  /// No description provided for @stkUseProductSub.
  ///
  /// In en, this message translates to:
  /// **'Accessories and products'**
  String get stkUseProductSub;

  /// No description provided for @stkUseSecondHand.
  ///
  /// In en, this message translates to:
  /// **'Second-hand phone sticker'**
  String get stkUseSecondHand;

  /// No description provided for @stkUseSecondHandSub.
  ///
  /// In en, this message translates to:
  /// **'Phones you buy and sell'**
  String get stkUseSecondHandSub;

  /// No description provided for @stkUseRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair sticker'**
  String get stkUseRepair;

  /// No description provided for @stkUseRepairSub.
  ///
  /// In en, this message translates to:
  /// **'Stuck on the phone left for repair'**
  String get stkUseRepairSub;

  /// No description provided for @stkSavedOn.
  ///
  /// In en, this message translates to:
  /// **'Saved {date}'**
  String stkSavedOn(String date);

  /// No description provided for @stkReadyDesign.
  ///
  /// In en, this message translates to:
  /// **'Ready design, not changed yet'**
  String get stkReadyDesign;

  /// No description provided for @stkMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get stkMoreDetails;

  /// No description provided for @stkFromRecord.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the phone or the repair when the sticker prints. Prints nothing when it is not recorded.'**
  String get stkFromRecord;

  /// No description provided for @stkPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Anyone who sees the sticker can read this.'**
  String get stkPrivateNote;

  /// No description provided for @stkStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get stkStorage;

  /// No description provided for @stkMemory.
  ///
  /// In en, this message translates to:
  /// **'RAM + storage'**
  String get stkMemory;

  /// No description provided for @stkBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery health'**
  String get stkBattery;

  /// No description provided for @stkFaults.
  ///
  /// In en, this message translates to:
  /// **'Faults found'**
  String get stkFaults;

  /// No description provided for @stkRepairsDone.
  ///
  /// In en, this message translates to:
  /// **'Repairs done'**
  String get stkRepairsDone;

  /// No description provided for @stkWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty until'**
  String get stkWarranty;

  /// No description provided for @stkAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get stkAccessories;

  /// No description provided for @stkFeatures.
  ///
  /// In en, this message translates to:
  /// **'Special features'**
  String get stkFeatures;

  /// No description provided for @stkSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller name'**
  String get stkSeller;

  /// No description provided for @stkSellerPhone.
  ///
  /// In en, this message translates to:
  /// **'Seller phone'**
  String get stkSellerPhone;

  /// No description provided for @stkSellerAltPhone.
  ///
  /// In en, this message translates to:
  /// **'Seller phone 2'**
  String get stkSellerAltPhone;

  /// No description provided for @stkSellerAddress.
  ///
  /// In en, this message translates to:
  /// **'Seller address'**
  String get stkSellerAddress;

  /// No description provided for @stkSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get stkSupplier;

  /// No description provided for @stkBoughtOn.
  ///
  /// In en, this message translates to:
  /// **'Bought on'**
  String get stkBoughtOn;

  /// No description provided for @stkCustomerAddress.
  ///
  /// In en, this message translates to:
  /// **'Customer address'**
  String get stkCustomerAddress;

  /// No description provided for @stkLock.
  ///
  /// In en, this message translates to:
  /// **'Lock code'**
  String get stkLock;

  /// No description provided for @stkProblemNotes.
  ///
  /// In en, this message translates to:
  /// **'Problem notes'**
  String get stkProblemNotes;

  /// No description provided for @stkEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get stkEstimate;

  /// No description provided for @stkBalance.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get stkBalance;

  /// No description provided for @stkTurnLine.
  ///
  /// In en, this message translates to:
  /// **'Turn this line'**
  String get stkTurnLine;

  /// No description provided for @stkAnotherLine.
  ///
  /// In en, this message translates to:
  /// **'Add another line'**
  String get stkAnotherLine;

  /// No description provided for @stkRows.
  ///
  /// In en, this message translates to:
  /// **'Rows of writing'**
  String get stkRows;

  /// No description provided for @stkRowsNote.
  ///
  /// In en, this message translates to:
  /// **'Long words go onto the next row. With one row they are made smaller to fit.'**
  String get stkRowsNote;

  /// No description provided for @printRepairSticker.
  ///
  /// In en, this message translates to:
  /// **'Print sticker'**
  String get printRepairSticker;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Money owed to sellers'**
  String get tourChOwedTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Phones bought with part paid, and paying the rest'**
  String get tourChOwedBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'What the shop still owes'**
  String get tourOwed1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'When you buy a phone and pay only part now, the rest is owed to the seller. Each seller is listed here with their phones, and the total is on top.'**
  String get tourOwed1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Paying a seller'**
  String get tourOwed2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Tap a phone to open it, then {more} › {pay}. Pay part or all; it counts as money out on the day you pay.'**
  String tourOwed2B(String more, String pay);

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get tourChAttTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Who is in, punching in and out, and requests'**
  String get tourChAttBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Who is in today'**
  String get tourAtt1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Each person shows when they came in or left, and if they were late. Tap a person for their month and their pay.'**
  String get tourAtt1B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Punching in and out'**
  String get tourAtt2T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Staff punch in and out on the punch card on Home. The phone first checks they are at the shop.'**
  String get tourAtt2B;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Forgot to punch?'**
  String get tourAtt3T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Staff can ask for a punch they missed. It waits here under “{waiting}” until you approve or refuse it.'**
  String tourAtt3B(String waiting);

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Label printer'**
  String get tourChPrinterTitle;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Choose this phone\'s Bluetooth printer'**
  String get tourChPrinterBlurb;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Each phone, its own printer'**
  String get tourPrinter1T;

  /// App tour
  ///
  /// In en, this message translates to:
  /// **'Pick this phone\'s Bluetooth printer here. Other phones in the shop choose their own; the sticker design is the same for everyone.'**
  String get tourPrinter1B;

  /// Settings search
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// Settings search
  ///
  /// In en, this message translates to:
  /// **'No setting has “{query}”'**
  String settingsSearchNone(String query);

  /// Settings search
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get settingsSearchFound;

  /// Heading over every purchase on a supplier's own page.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get supplierPurchasesTitle;

  /// No description provided for @lockBackupCode.
  ///
  /// In en, this message translates to:
  /// **'Backup PIN or password'**
  String get lockBackupCode;

  /// No description provided for @fillExactAmount.
  ///
  /// In en, this message translates to:
  /// **'Fill exact amount'**
  String get fillExactAmount;

  /// No description provided for @staysOwed.
  ///
  /// In en, this message translates to:
  /// **'{amount} stays to be paid by the customer'**
  String staysOwed(String amount);

  /// No description provided for @nothingPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid yet'**
  String get nothingPaidTitle;

  /// No description provided for @nothingPaidBody.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} as owed by the customer?'**
  String nothingPaidBody(String amount);

  /// No description provided for @nothingPaidYes.
  ///
  /// In en, this message translates to:
  /// **'Save as owed'**
  String get nothingPaidYes;

  /// No description provided for @nothingPaidNo.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get nothingPaidNo;

  /// No description provided for @addACost.
  ///
  /// In en, this message translates to:
  /// **'Add a cost'**
  String get addACost;

  /// No description provided for @costWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What it was for'**
  String get costWhatFor;

  /// No description provided for @costWhatExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Auto fare, cleaning'**
  String get costWhatExample;

  /// No description provided for @costWhatNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say what it was for'**
  String get costWhatNeeded;

  /// No description provided for @phoneCostTitle.
  ///
  /// In en, this message translates to:
  /// **'What this phone cost'**
  String get phoneCostTitle;

  /// No description provided for @repairNamed.
  ///
  /// In en, this message translates to:
  /// **'Repair: {name}'**
  String repairNamed(String name);

  /// No description provided for @seeMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'See more details ({count} more)'**
  String seeMoreDetails(int count);

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @repWorksQ.
  ///
  /// In en, this message translates to:
  /// **'Does the phone work?'**
  String get repWorksQ;

  /// No description provided for @repWorks.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get repWorks;

  /// No description provided for @repWorksHint.
  ///
  /// In en, this message translates to:
  /// **'Turns on and the display shows'**
  String get repWorksHint;

  /// No description provided for @repNoDisplay.
  ///
  /// In en, this message translates to:
  /// **'No display'**
  String get repNoDisplay;

  /// No description provided for @repNoDisplayHint.
  ///
  /// In en, this message translates to:
  /// **'Turns on, but nothing to see'**
  String get repNoDisplayHint;

  /// No description provided for @repDead.
  ///
  /// In en, this message translates to:
  /// **'Dead'**
  String get repDead;

  /// No description provided for @repDeadHint.
  ///
  /// In en, this message translates to:
  /// **'Does not turn on'**
  String get repDeadHint;

  /// No description provided for @repAfterPick.
  ///
  /// In en, this message translates to:
  /// **'Brand and model open after you pick one.'**
  String get repAfterPick;

  /// No description provided for @repNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get repNotSure;

  /// No description provided for @repModelNotSure.
  ///
  /// In en, this message translates to:
  /// **'model not sure'**
  String get repModelNotSure;

  /// No description provided for @repSee.
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get repSee;

  /// No description provided for @repEarlierTitle.
  ///
  /// In en, this message translates to:
  /// **'Earlier repairs'**
  String get repEarlierTitle;

  /// No description provided for @repDeadReceived.
  ///
  /// In en, this message translates to:
  /// **'Dead when received'**
  String get repDeadReceived;

  /// No description provided for @repNoDisplayReceived.
  ///
  /// In en, this message translates to:
  /// **'No display when received'**
  String get repNoDisplayReceived;

  /// No description provided for @repNotTestedNote.
  ///
  /// In en, this message translates to:
  /// **'The job card will say other parts were not tested'**
  String get repNotTestedNote;

  /// No description provided for @repWhatWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get repWhatWrong;

  /// No description provided for @repHowLocked.
  ///
  /// In en, this message translates to:
  /// **'How is it locked?'**
  String get repHowLocked;

  /// No description provided for @buyLockCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'The PIN or password the seller gives. Staff use it to open the phone and check it.'**
  String get buyLockCodeHelp;

  /// No description provided for @repCodeIfTold.
  ///
  /// In en, this message translates to:
  /// **'Code, if the customer tells you'**
  String get repCodeIfTold;

  /// No description provided for @repPhotosNeeded.
  ///
  /// In en, this message translates to:
  /// **'Photos of the front and back help, as the phone cannot be tested. One photo is a must.'**
  String get repPhotosNeeded;

  /// No description provided for @repPhotoFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get repPhotoFront;

  /// No description provided for @repPhotoBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get repPhotoBack;

  /// No description provided for @repToldQ.
  ///
  /// In en, this message translates to:
  /// **'What did you tell the customer?'**
  String get repToldQ;

  /// No description provided for @repAdvanceHow.
  ///
  /// In en, this message translates to:
  /// **'How the advance was paid'**
  String get repAdvanceHow;

  /// No description provided for @repLeftToPay.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get repLeftToPay;

  /// No description provided for @repForShop.
  ///
  /// In en, this message translates to:
  /// **'For the shop'**
  String get repForShop;

  /// No description provided for @repCostsProfit.
  ///
  /// In en, this message translates to:
  /// **'Costs and profit'**
  String get repCostsProfit;

  /// No description provided for @repCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get repCosts;

  /// No description provided for @repCameInDead.
  ///
  /// In en, this message translates to:
  /// **'Came in dead'**
  String get repCameInDead;

  /// No description provided for @repCameInNoDisplay.
  ///
  /// In en, this message translates to:
  /// **'Came in with no display'**
  String get repCameInNoDisplay;

  /// No description provided for @repAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get repAdd;

  /// No description provided for @repFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details'**
  String get repFillTitle;

  /// No description provided for @repBeforeReady.
  ///
  /// In en, this message translates to:
  /// **'Before you mark it Ready'**
  String get repBeforeReady;

  /// No description provided for @repTypeIn.
  ///
  /// In en, this message translates to:
  /// **'Type it in'**
  String get repTypeIn;

  /// No description provided for @repReadyAnyway.
  ///
  /// In en, this message translates to:
  /// **'Mark it Ready anyway'**
  String get repReadyAnyway;

  /// No description provided for @repFoundAfter.
  ///
  /// In en, this message translates to:
  /// **'Found after it turned on'**
  String get repFoundAfter;

  /// No description provided for @repFoundAfterNote.
  ///
  /// In en, this message translates to:
  /// **'Another fault? Add it here and ask the customer before the price goes up.'**
  String get repFoundAfterNote;

  /// No description provided for @repAddFault.
  ///
  /// In en, this message translates to:
  /// **'Add a fault'**
  String get repAddFault;

  /// No description provided for @repNewPrice.
  ///
  /// In en, this message translates to:
  /// **'New price, if it changes'**
  String get repNewPrice;

  /// No description provided for @repPriceWaits.
  ///
  /// In en, this message translates to:
  /// **'A new price waits for the customer: the job moves to Awaiting Customer Approval.'**
  String get repPriceWaits;

  /// No description provided for @repPickFault.
  ///
  /// In en, this message translates to:
  /// **'Pick what else is wrong'**
  String get repPickFault;

  /// No description provided for @repFaultAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to the job'**
  String get repFaultAdded;

  /// No description provided for @repAskCustomer.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer'**
  String get repAskCustomer;

  /// No description provided for @repCameInAs.
  ///
  /// In en, this message translates to:
  /// **'When it came in'**
  String get repCameInAs;

  /// No description provided for @repLastRepair.
  ///
  /// In en, this message translates to:
  /// **'Last repair: {what}'**
  String repLastRepair(String what);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Earlier repairs on this name: {count}'**
  String repEarlierOnName(int count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repair this phone again'**
  String get repRepairAgain;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Parts used: {parts}'**
  String repEarlierParts(String parts);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Charged ₹{amount}'**
  String repEarlierCharged(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Notes: {notes}'**
  String repEarlierNotes(String notes);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Same phone as {number}. Its old problems are ticked: untick what is fixed, add anything new and set the price.'**
  String repAgainBanner(String number);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'These photos are from {number}. Take new ones, or keep them if you skip.'**
  String repOldPhotos(String number);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Replace old photos'**
  String get repReplaceOldPhotos;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Skip, keep them'**
  String get repKeepOldPhotos;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calcTitle;

  /// No description provided for @calcAddUp.
  ///
  /// In en, this message translates to:
  /// **'Add up: {what}'**
  String calcAddUp(String what);

  /// No description provided for @costRemoved.
  ///
  /// In en, this message translates to:
  /// **'{what} removed'**
  String costRemoved(String what);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add up with the calculator'**
  String get calcOpen;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Delete the last key'**
  String get calcBack;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get calcClear;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Total ₹{amount}'**
  String calcTotal(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Use ₹{amount}'**
  String calcUse(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Give a discount'**
  String get handOverDiscount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discount on the repair charge'**
  String get handOverDiscountTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discount − {amount} · {reason}'**
  String handOverDiscountLine(String amount, String reason);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Remove the discount'**
  String get handOverDiscountRemove;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The discount is more than the charge. Remove it or change the charge.'**
  String get handOverDiscountTooMuch;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get repairDiscount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Charge before discount'**
  String get chargeBeforeDiscount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'That is more than is left to pay ({amount})'**
  String handOverWalletTooMuch(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Paid from wallet'**
  String get paidFromWallet;

  /// No description provided for @repStillMissing.
  ///
  /// In en, this message translates to:
  /// **'Still missing: {list}'**
  String repStillMissing(String list);

  /// No description provided for @repCostsOnly.
  ///
  /// In en, this message translates to:
  /// **'Costs {amount}'**
  String repCostsOnly(String amount);

  /// No description provided for @repCostsAndProfit.
  ///
  /// In en, this message translates to:
  /// **'Costs {costs} · profit {profit}'**
  String repCostsAndProfit(String costs, String profit);

  /// No description provided for @tourRepairWorksT.
  ///
  /// In en, this message translates to:
  /// **'Does the phone work?'**
  String get tourRepairWorksT;

  /// No description provided for @tourRepairWorksB.
  ///
  /// In en, this message translates to:
  /// **'Works, No display or Dead. A dead phone is asked for less, and the job card says what could not be tested. Works also gives a code: type it on the laptop and the phone\'s details fill in by themselves.'**
  String get tourRepairWorksB;

  /// No description provided for @repDraftsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get repDraftsOnly;

  /// No description provided for @repDraftFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get repDraftFinish;

  /// No description provided for @repDraftNoPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone not filled in yet'**
  String get repDraftNoPhone;

  /// No description provided for @repDraftReady.
  ///
  /// In en, this message translates to:
  /// **'Everything is filled. Open it and save.'**
  String get repDraftReady;

  /// No description provided for @repDraftKept.
  ///
  /// In en, this message translates to:
  /// **'Kept as a draft. Find it on Repairs.'**
  String get repDraftKept;

  /// No description provided for @repNoDrafts.
  ///
  /// In en, this message translates to:
  /// **'No drafts'**
  String get repNoDrafts;

  /// No description provided for @tourRepairDraftT.
  ///
  /// In en, this message translates to:
  /// **'Finish later'**
  String get tourRepairDraftT;

  /// No description provided for @tourRepairDraftB.
  ///
  /// In en, this message translates to:
  /// **'Busy? Close it here and tap Leave. It is kept as a draft. Drafts wait in one line on Repairs, as many as you need.'**
  String get tourRepairDraftB;

  /// No description provided for @repDraftsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 draft} other{{count} drafts}}'**
  String repDraftsCount(int count);

  /// No description provided for @lapTitle.
  ///
  /// In en, this message translates to:
  /// **'Check with the laptop'**
  String get lapTitle;

  /// No description provided for @lapCodeEnds.
  ///
  /// In en, this message translates to:
  /// **'Code ends in {time}'**
  String lapCodeEnds(String time);

  /// No description provided for @lapStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Type this code on the laptop'**
  String get lapStep1;

  /// No description provided for @lapStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Unlock the phone'**
  String get lapStep2;

  /// No description provided for @lapStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Plug it in'**
  String get lapStep3;

  /// No description provided for @lapSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get lapSkip;

  /// No description provided for @lapCarryOn.
  ///
  /// In en, this message translates to:
  /// **'Carry on with form'**
  String get lapCarryOn;

  /// No description provided for @lapClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get lapClose;

  /// No description provided for @lapAsking.
  ///
  /// In en, this message translates to:
  /// **'Getting a code…'**
  String get lapAsking;

  /// No description provided for @lapChecking.
  ///
  /// In en, this message translates to:
  /// **'Laptop is checking…'**
  String get lapChecking;

  /// No description provided for @lapCheckingNote.
  ///
  /// In en, this message translates to:
  /// **'Carry on, or keep it as a draft and do other work'**
  String get lapCheckingNote;

  /// No description provided for @lapCarryOnNote.
  ///
  /// In en, this message translates to:
  /// **'Carry on with the form'**
  String get lapCarryOnNote;

  /// No description provided for @lapCode.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String lapCode(String code);

  /// No description provided for @lapTypeIt.
  ///
  /// In en, this message translates to:
  /// **'Type it on the laptop · {time}'**
  String lapTypeIt(String time);

  /// No description provided for @lapOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get lapOpen;

  /// No description provided for @lapRead.
  ///
  /// In en, this message translates to:
  /// **'Phone read'**
  String get lapRead;

  /// No description provided for @lapFilled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 box filled in} other{{count} boxes filled in}}'**
  String lapFilled(int count);

  /// No description provided for @lapNotRead.
  ///
  /// In en, this message translates to:
  /// **'Phone not read'**
  String get lapNotRead;

  /// No description provided for @lapFillBelow.
  ///
  /// In en, this message translates to:
  /// **'Fill in the boxes below'**
  String get lapFillBelow;

  /// No description provided for @lapFillFirst.
  ///
  /// In en, this message translates to:
  /// **'Type the brand and model on the first step'**
  String get lapFillFirst;

  /// No description provided for @lapExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get lapExpired;

  /// No description provided for @lapExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'Your form is kept'**
  String get lapExpiredNote;

  /// No description provided for @lapNewCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get lapNewCode;

  /// No description provided for @lapNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No answer. Check the internet and try again.'**
  String get lapNoInternet;

  /// No description provided for @lapNoCode.
  ///
  /// In en, this message translates to:
  /// **'The laptop check did not work. Try again, or skip it.'**
  String get lapNoCode;

  /// No description provided for @lapMeasured.
  ///
  /// In en, this message translates to:
  /// **'Measured'**
  String get lapMeasured;

  /// No description provided for @lapSays.
  ///
  /// In en, this message translates to:
  /// **'The laptop read {value}'**
  String lapSays(String value);

  /// No description provided for @lapUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get lapUse;

  /// No description provided for @lapStillT.
  ///
  /// In en, this message translates to:
  /// **'The laptop is still checking'**
  String get lapStillT;

  /// No description provided for @lapStillB.
  ///
  /// In en, this message translates to:
  /// **'Brand and model are not here yet, so the job cannot be saved. Everything you typed is kept.'**
  String get lapStillB;

  /// No description provided for @lapTypeMyself.
  ///
  /// In en, this message translates to:
  /// **'Type brand and model myself'**
  String get lapTypeMyself;

  /// No description provided for @lapWait.
  ///
  /// In en, this message translates to:
  /// **'Wait here'**
  String get lapWait;

  /// No description provided for @lapPhoneWorks.
  ///
  /// In en, this message translates to:
  /// **'Phone works'**
  String get lapPhoneWorks;

  /// No description provided for @lapDraftChecking.
  ///
  /// In en, this message translates to:
  /// **'Laptop checking'**
  String get lapDraftChecking;

  /// No description provided for @lapNotYet.
  ///
  /// In en, this message translates to:
  /// **'Phone not read yet'**
  String get lapNotYet;

  /// No description provided for @lapIsRead.
  ///
  /// In en, this message translates to:
  /// **'{name}’s phone is read'**
  String lapIsRead(String name);

  /// No description provided for @lapIsReadNoName.
  ///
  /// In en, this message translates to:
  /// **'The phone is read'**
  String get lapIsReadNoName;

  /// No description provided for @buyCameIn.
  ///
  /// In en, this message translates to:
  /// **'When bought'**
  String get buyCameIn;

  /// No description provided for @buyWorksNote.
  ///
  /// In en, this message translates to:
  /// **'Works: the laptop reads the phone and its locks while you fill in the rest.'**
  String get buyWorksNote;

  /// No description provided for @buyReadsNote.
  ///
  /// In en, this message translates to:
  /// **'Brand, model, RAM, storage, IMEI and serial fill in by themselves.'**
  String get buyReadsNote;

  /// No description provided for @buyFillPhone.
  ///
  /// In en, this message translates to:
  /// **'Fill them in on the Phone step'**
  String get buyFillPhone;

  /// No description provided for @buyStillB.
  ///
  /// In en, this message translates to:
  /// **'The phone’s details are not here yet, so the purchase cannot be saved. Everything you typed is kept.'**
  String get buyStillB;

  /// No description provided for @buyNoLocks.
  ///
  /// In en, this message translates to:
  /// **'No locks'**
  String get buyNoLocks;

  /// No description provided for @buyLocksUnread.
  ///
  /// In en, this message translates to:
  /// **'Locks not read'**
  String get buyLocksUnread;

  /// No description provided for @buyLocksUnreadB.
  ///
  /// In en, this message translates to:
  /// **'Look in Settings on the phone before you pay'**
  String get buyLocksUnreadB;

  /// No description provided for @buyLockedT.
  ///
  /// In en, this message translates to:
  /// **'Locked. Do not pay yet'**
  String get buyLockedT;

  /// No description provided for @buyLockedWord.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get buyLockedWord;

  /// No description provided for @lockGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get lockGoogle;

  /// No description provided for @lockFindMy.
  ///
  /// In en, this message translates to:
  /// **'Find My iPhone'**
  String get lockFindMy;

  /// No description provided for @lockCompany.
  ///
  /// In en, this message translates to:
  /// **'Company or EMI app'**
  String get lockCompany;

  /// No description provided for @lockOther.
  ///
  /// In en, this message translates to:
  /// **'Another lock'**
  String get lockOther;

  /// No description provided for @lockSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get lockSignedIn;

  /// No description provided for @lockOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get lockOn;

  /// No description provided for @lockAfterReset.
  ///
  /// In en, this message translates to:
  /// **'The phone asks for it after a reset'**
  String get lockAfterReset;

  /// No description provided for @lockFromFar.
  ///
  /// In en, this message translates to:
  /// **'It can lock the phone from far away'**
  String get lockFromFar;

  /// No description provided for @lockTipAccounts.
  ///
  /// In en, this message translates to:
  /// **'Ask the seller to open Settings, Accounts and remove them. Then check again.'**
  String get lockTipAccounts;

  /// No description provided for @lockTipFindMy.
  ///
  /// In en, this message translates to:
  /// **'Ask the seller to open Settings, tap their name, and turn off Find My. Then check again.'**
  String get lockTipFindMy;

  /// No description provided for @lockTipCompany.
  ///
  /// In en, this message translates to:
  /// **'The company or finance shop has to release this phone first. Ask the seller for that, then check again.'**
  String get lockTipCompany;

  /// No description provided for @lockTipOther.
  ///
  /// In en, this message translates to:
  /// **'Ask the seller to remove it. Then check again.'**
  String get lockTipOther;

  /// No description provided for @buySeeHow.
  ///
  /// In en, this message translates to:
  /// **'See how'**
  String get buySeeHow;

  /// No description provided for @buyCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get buyCheckAgain;

  /// No description provided for @buyDontBuy.
  ///
  /// In en, this message translates to:
  /// **'Don’t buy this phone'**
  String get buyDontBuy;

  /// No description provided for @buyCarryOnAnyway.
  ///
  /// In en, this message translates to:
  /// **'Carry on anyway'**
  String get buyCarryOnAnyway;

  /// No description provided for @buyDraftKept.
  ///
  /// In en, this message translates to:
  /// **'Kept as a draft. Find it on Mobiles.'**
  String get buyDraftKept;

  /// No description provided for @tourBuyWorksT.
  ///
  /// In en, this message translates to:
  /// **'Does the phone work?'**
  String get tourBuyWorksT;

  /// No description provided for @tourBuyWorksB.
  ///
  /// In en, this message translates to:
  /// **'Works gives a code: type it on the laptop, and the phone’s details and locks are read while you go on. If the phone is locked you see a red warning before you pay. No display or Dead asks for less: no IMEI, and Model can be Not sure.'**
  String get tourBuyWorksB;

  /// No description provided for @draftThrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Throw away this draft?'**
  String get draftThrowTitle;

  /// No description provided for @draftThrowBody.
  ///
  /// In en, this message translates to:
  /// **'It is deleted from this phone. You cannot get it back.'**
  String get draftThrowBody;

  /// No description provided for @draftThrowNo.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get draftThrowNo;

  /// No description provided for @tourBuyDraftT.
  ///
  /// In en, this message translates to:
  /// **'Finish later'**
  String get tourBuyDraftT;

  /// No description provided for @tourBuyDraftB.
  ///
  /// In en, this message translates to:
  /// **'Busy? Close it here and tap Leave. It is kept as a draft. Drafts wait in one line on Mobiles, as many as you need.'**
  String get tourBuyDraftB;

  /// No description provided for @lockTwo.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String lockTwo(String first, String second);

  /// No description provided for @buyLockedAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{names} is signed in. Ask the seller to remove it.} other{{names} are signed in. Ask the seller to remove them.}}'**
  String buyLockedAccounts(int count, String names);

  /// No description provided for @buyLockedFound.
  ///
  /// In en, this message translates to:
  /// **'Found: {names}. Tap See how before you pay.'**
  String buyLockedFound(String names);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open the bill'**
  String get shdOpenBill;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Open the supplier'**
  String get shdOpenSupplier;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Bought in by'**
  String get shdBoughtInBy;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Locked when bought: {names}'**
  String shdLockedWhenBought(String names);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'ID photos'**
  String get customerIdPhotosTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Photos of their Aadhaar or other ID cards. Pick several from the gallery at once, or use the camera.'**
  String get customerIdPhotosNote;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Owes the shop {amount}'**
  String customerOwesTotal(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{amount} due'**
  String customerRowDue(String amount);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add their number'**
  String get supplierAddPhone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Change their number'**
  String get supplierChangePhone;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Products from this supplier'**
  String get supplierProductsTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Done by {name}'**
  String taskDoneBy(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'expenses'**
  String get areaExpenses;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'supplier purchases'**
  String get areaSupplierPurchases;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Type a detail from the card (one per line)'**
  String get idDetailsAddLine;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Outside: {name}'**
  String technicianOutside(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Add an outside person'**
  String get outsideLabourAddPerson;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'{name}\'s number'**
  String outsideLabourPhoneOf(String name);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Jobs with no amount typed yet: {count}'**
  String outsideLabourNotCosted(String count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No amount yet'**
  String get outsideLabourNoAmount;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Today\'s profit'**
  String get reportProfitToday;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Profit for this period'**
  String get reportProfitTitle;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Repairs handed back ({count})'**
  String reportProfitRepairs(String count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Second-hand phones sold ({count})'**
  String reportProfitPhones(String count);

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Products sold'**
  String get reportProfitProducts;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Expenses taken off'**
  String get reportProfitExpenses;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'What was charged less what it cost, then expenses taken off. Phones bought and supplier bills count when the phone or product is sold.'**
  String get reportProfitNote;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Some older bills had no cost price saved, so today\'s cost price was used for them.'**
  String get reportProfitEstimate;

  /// Bill form customer box: the choice for a quick sale with nobody named, and how such a bill's customer is shown on bill pages and lists
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get billsWalkIn;

  /// Bill form: inside the empty customer box; short, one line
  ///
  /// In en, this message translates to:
  /// **'Leave empty for walk-in'**
  String get billsWalkInLeaveEmpty;

  /// Bill form: a walk-in bill cannot leave money owed
  ///
  /// In en, this message translates to:
  /// **'Something is still owed. Take the full amount, or pick a customer.'**
  String get billsWalkInOwed;

  /// Bill form: a walk-in bill cannot have a second-hand phone or an IMEI on it
  ///
  /// In en, this message translates to:
  /// **'A bill with a phone or an IMEI needs a customer.'**
  String get billsWalkInPhone;

  /// Bill form: a walk-in bill cannot use a wallet
  ///
  /// In en, this message translates to:
  /// **'Money from a wallet needs a customer.'**
  String get billsWalkInWallet;

  /// Bill form: a walk-in bill cannot be financed
  ///
  /// In en, this message translates to:
  /// **'A financed bill needs a customer.'**
  String get billsWalkInFinanced;

  /// Sheet shown after a bill is completed
  ///
  /// In en, this message translates to:
  /// **'Bill done'**
  String get billsDoneTitle;

  /// Bill done sheet: send the bill's PDF (WhatsApp and more)
  ///
  /// In en, this message translates to:
  /// **'Share bill'**
  String get billsDoneShare;

  /// Bill done sheet: open WhatsApp with the thank-you message
  ///
  /// In en, this message translates to:
  /// **'Thank on WhatsApp'**
  String get billsDoneThanks;

  /// Collect sheet on Due payments and the customer page: how one amount is split
  ///
  /// In en, this message translates to:
  /// **'The oldest bills and repairs are paid first'**
  String get billsCollectOldestFirst;

  /// Collect sheet: the amount typed is more than the person owes in all
  ///
  /// In en, this message translates to:
  /// **'That is more than they owe. Put the extra in their wallet instead.'**
  String get billsCollectTooMuch;

  /// Due payments: heading over a person's bills on their card
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get billsDueBills;

  /// Customer page, More: start an enquiry filled with this customer
  ///
  /// In en, this message translates to:
  /// **'New enquiry'**
  String get billsNewEnquiry;

  /// Customer search box: button that switches the phone's keyboard from the number pad to letters (keep very short)
  ///
  /// In en, this message translates to:
  /// **'ABC'**
  String get billsKeysLetters;

  /// Customer search box: button that switches the phone's keyboard back to the number pad (keep very short)
  ///
  /// In en, this message translates to:
  /// **'123'**
  String get billsKeysNumbers;

  /// Name beside the Expense button on Home's + menu
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get navDialExpense;

  /// Screen-reader name and tooltip of Home's + button, which opens the menu of jobs
  ///
  /// In en, this message translates to:
  /// **'New sale, repair, phone buy, enquiry or expense'**
  String get navStartNew;

  /// App tour step that points at Home's + button and its menu
  ///
  /// In en, this message translates to:
  /// **'The jobs of the counter: a new sale, a new repair, buying a phone, noting an enquiry, and noting an expense. Each one\'s name shows beside it.'**
  String get navTourActionsBody;

  /// Tooltip and screen-reader name of the + on the Enquiries page, which opens the enquiry form
  ///
  /// In en, this message translates to:
  /// **'New enquiry'**
  String get navNewEnquiry;

  /// Tooltip and screen-reader name of the + on the Products page, which opens the product form
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get navNewProduct;

  /// Tooltip and screen-reader name of the + on the Customers page, which opens the customer form
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get navNewCustomer;

  /// Purchase form, Declaration step: a line above the ID card photos when they were filled from the seller's customer record (no earlier purchase had them)
  ///
  /// In en, this message translates to:
  /// **'ID card photos from their customer record'**
  String get phonesIdFromCustomer;

  /// Row on the small sheet shown after a new repair is saved: opens WhatsApp with the phone-received message
  ///
  /// In en, this message translates to:
  /// **'WhatsApp the customer'**
  String get repairsAfterSaveWhatsApp;

  /// Row on the small sheet shown after a new repair is saved: opens the repair's page
  ///
  /// In en, this message translates to:
  /// **'Open job'**
  String get repairsAfterSaveOpen;

  /// Button on the repair page's Money card, and the title and save button of its sheet: takes one more advance on an open job
  ///
  /// In en, this message translates to:
  /// **'Take advance'**
  String get repairsTakeAdvance;

  /// Amount box on the Take advance sheet
  ///
  /// In en, this message translates to:
  /// **'Amount taken now'**
  String get repairsAdvanceAmount;

  /// Snackbar after an advance is taken on the repair page
  ///
  /// In en, this message translates to:
  /// **'Advance of {amount} taken'**
  String repairsAdvanceTaken(String amount);

  /// Note at the top of 'What they pay' on the repair hand-over page when the phone has no internet
  ///
  /// In en, this message translates to:
  /// **'No internet. Taking the whole amount needs internet. Taking part now and leaving the rest due works, and is sent when the phone is back online.'**
  String get repairsHandOverOffline;

  /// Button under the repair list's search results when a phone or job number is typed: also looks through jobs older than 90 days
  ///
  /// In en, this message translates to:
  /// **'Search older jobs'**
  String get repairsSearchOlder;

  /// Heading over the older jobs found by 'Search older jobs' on the repair list
  ///
  /// In en, this message translates to:
  /// **'Older jobs'**
  String get repairsOlderJobs;

  /// Shown on the repair list when 'Search older jobs' finds nothing
  ///
  /// In en, this message translates to:
  /// **'No older jobs found for this.'**
  String get repairsNoOlderJobs;

  /// Asked before a repair or other cost as big as the phone's buy price is kept
  ///
  /// In en, this message translates to:
  /// **'Is this right?'**
  String get phonesCostCheckTitle;

  /// Body of the cost check; cost and price are amounts with ₹
  ///
  /// In en, this message translates to:
  /// **'{cost} is as much as or more than the {price} paid for this phone. Is the cost typed right?'**
  String phonesCostCheckBody(String cost, String price);

  /// Keeps the big cost
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s right'**
  String get phonesCostCheckYes;

  /// Goes back to the cost box
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get phonesCostCheckNo;

  /// Tick under a repair or other cost on a second-hand phone
  ///
  /// In en, this message translates to:
  /// **'Add {amount} to the selling price'**
  String phonesAddToPrice(String amount);

  /// Small search box above a long sideways row of choices (brands, suppliers, accessories, categories, staff); it narrows the row as you type
  ///
  /// In en, this message translates to:
  /// **'Type to find'**
  String get faultsFindInList;

  /// Title of the card on the Buy phone Condition step that holds one closed line per part of the phone
  ///
  /// In en, this message translates to:
  /// **'Check the phone'**
  String get checkThePhone;

  /// On a closed line of checks: nothing in it is wrong. Also the button that marks every check in the line as working
  ///
  /// In en, this message translates to:
  /// **'All fine'**
  String get allFine;

  /// On a closed line of checks not looked at yet: how many checks it holds
  ///
  /// In en, this message translates to:
  /// **'{n} to check'**
  String toCheckCount(int n);

  /// On a closed line of checks: how many of them were marked not working
  ///
  /// In en, this message translates to:
  /// **'{n} not working'**
  String notWorkingCount(int n);

  /// Heading on the Buy phone Money step, above what was paid to the seller
  ///
  /// In en, this message translates to:
  /// **'What did you pay?'**
  String get buyWhatPaid;

  /// Heading on the Buy phone Money step, above the selling price
  ///
  /// In en, this message translates to:
  /// **'What will you sell it for?'**
  String get buyWhatSell;

  /// On the closed Supplier line of the Buy phone Money step when no supplier is picked
  ///
  /// In en, this message translates to:
  /// **'None, walk-in seller'**
  String get walkInSeller;

  /// On the Buy phone Photos step, the card for the next photo to take: which one of how many
  ///
  /// In en, this message translates to:
  /// **'Photo {n} of {total}'**
  String photoNOfM(int n, int total);

  /// No description provided for @askingPriceLater.
  ///
  /// In en, this message translates to:
  /// **'Empty: it waits for a price'**
  String get askingPriceLater;

  /// No description provided for @noPriceYet.
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get noPriceYet;

  /// No description provided for @needsPrice.
  ///
  /// In en, this message translates to:
  /// **'Needs price'**
  String get needsPrice;

  /// No description provided for @showWord.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showWord;

  /// No description provided for @showAllPhones.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAllPhones;

  /// No description provided for @waitsForPrice.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a selling price'**
  String get waitsForPrice;

  /// No description provided for @phonesWaitForPrice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 phone waits for a price} other{{count} phones wait for a price}}'**
  String phonesWaitForPrice(int count);

  /// No description provided for @setThePrice.
  ///
  /// In en, this message translates to:
  /// **'Set the price'**
  String get setThePrice;

  /// No description provided for @waitsForOwnersPrice.
  ///
  /// In en, this message translates to:
  /// **'Waits for the owner\'s price'**
  String get waitsForOwnersPrice;

  /// No description provided for @waitsForOwnersPriceHelp.
  ///
  /// In en, this message translates to:
  /// **'This phone has no selling price yet. The owner or an admin sets it, then it can be sold.'**
  String get waitsForOwnersPriceHelp;

  /// No description provided for @stockRepairCheckedStaff.
  ///
  /// In en, this message translates to:
  /// **'Checks done. Tap Repair done to add the cost.'**
  String get stockRepairCheckedStaff;

  /// Help under the (i) on the repair form's money step.
  ///
  /// In en, this message translates to:
  /// **'The price you told the customer for this repair. The bill and the profit use it.'**
  String get repHelpEstimate;

  /// Help under the (i) on the repair form's money step.
  ///
  /// In en, this message translates to:
  /// **'Money the customer paid today. It comes off the bill when the phone is handed back.'**
  String get repHelpAdvance;

  /// Help under the (i) on the repair form's money step.
  ///
  /// In en, this message translates to:
  /// **'What the parts for this repair cost the shop. Example: a new screen ₹800.'**
  String get repHelpRawMaterial;

  /// Help under the (i) on the repair form's money step.
  ///
  /// In en, this message translates to:
  /// **'What you pay someone outside the shop for this work. Pick who did it below.'**
  String get repHelpOutsideLabour;

  /// Help under the (i) on the repair form's money step.
  ///
  /// In en, this message translates to:
  /// **'The estimate minus the raw material and the outside labour. Green is a profit, red is a loss. Only people allowed to see profit see this.'**
  String get repHelpProfit;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Card charge'**
  String get setCardCharge;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Debit {debit}%, credit {credit}%'**
  String setCardChargeRule(String debit, String credit);

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'No card charge'**
  String get setCardChargeOff;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Added to the bill when a customer pays by card. Only the part paid by card is charged: on a bill, a repair, an advance, a down payment or a balance paid later.'**
  String get setCardChargeHint;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'A ₹10,000 bill paid by debit card at 2.5% is ₹10,250. The ₹250 is shown on its own line on the bill.'**
  String get setCardChargeExample;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Debit card'**
  String get cardDebit;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get cardCredit;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'₹10,000 by card: {debit} by debit, {credit} by credit'**
  String setCardChargeSample(String debit, String credit);

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Give the card charge back on a cancel or return'**
  String get setCardChargeRefund;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'The refund is everything the customer paid.'**
  String get setCardChargeRefundOn;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'The refund leaves out the card charge.'**
  String get setCardChargeRefundOff;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'At most 20%.'**
  String get setCardChargeTooHigh;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Which card?'**
  String get whichCard;

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'{card} · {pct}%'**
  String cardChip(String card, String pct);

  /// Card charge (owner, 2026-12-22)
  ///
  /// In en, this message translates to:
  /// **'Card charge ({card} {pct}%)'**
  String cardChargeLine(String card, String pct);

  /// What the card machine must take, charge included
  ///
  /// In en, this message translates to:
  /// **'On the card machine'**
  String get onCardMachine;

  /// Advance of a returned repair, paid by card
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back, card charge included'**
  String advanceBackWithCharge(String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Cut by the minute'**
  String get attLatePerMinute;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Each minute late, and each minute left early, comes off the day\'s pay. For 10 to 6 at ₹200 a day, 10 minutes late takes about ₹4. Within the grace time nothing is cut. Hourly pay is not cut: it pays only the hours worked.'**
  String get attLateMinuteHelp;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Own amount a minute (empty: from the pay)'**
  String get attMinuteAmountBox;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Left {min} min early'**
  String attLeftEarlyBy(int min);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Left early'**
  String get attEarlyMarks;

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'Late and left early ({min} min)'**
  String salMinuteCutLine(int min);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'{amount} a minute'**
  String salMinuteRate(String amount);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'late {min} min'**
  String salCutLate(int min);

  /// Salary
  ///
  /// In en, this message translates to:
  /// **'left early {min} min'**
  String salCutEarly(int min);

  /// Reports: top card title
  ///
  /// In en, this message translates to:
  /// **'Your shop at a glance'**
  String get summaryTitle;

  /// Reports: under the top card
  ///
  /// In en, this message translates to:
  /// **'Tap a number to see where it comes from.'**
  String get summaryTapHint;

  /// Reports: top card help
  ///
  /// In en, this message translates to:
  /// **'These are the main numbers for the dates picked above. Money in and money out are payments, counted on the day they were paid. Profit is what you earned on what you sold or repaired, after its cost and your expenses. So profit is not money in minus money out. Example: a phone you buy today for ₹15,000 and sell next week for ₹18,000 is ₹15,000 money out today, and ₹3,000 profit next week.'**
  String get summaryHelp;

  /// Reports: tooltip of the ? button
  ///
  /// In en, this message translates to:
  /// **'What does this mean?'**
  String get helpTooltip;

  /// Reports: heading in a help sheet
  ///
  /// In en, this message translates to:
  /// **'How it is worked out'**
  String get summaryHowWorked;

  /// Reports: top card row
  ///
  /// In en, this message translates to:
  /// **'Money customers paid you'**
  String get summaryMoneyIn;

  /// Reports: line under Money in
  ///
  /// In en, this message translates to:
  /// **'Bills, repairs and phones sold, on the day paid'**
  String get summaryMoneyInNote;

  /// Reports: top card row
  ///
  /// In en, this message translates to:
  /// **'Money you paid out'**
  String get summaryMoneyOut;

  /// Reports: line under Money out
  ///
  /// In en, this message translates to:
  /// **'Phones bought, suppliers, expenses and refunds'**
  String get summaryMoneyOutNote;

  /// Reports: top card row
  ///
  /// In en, this message translates to:
  /// **'Profit you made'**
  String get summaryProfit;

  /// Reports: line under Profit
  ///
  /// In en, this message translates to:
  /// **'Sales and repairs, minus their cost and expenses'**
  String get summaryProfitNote;

  /// Reports: top card row when profit is hidden
  ///
  /// In en, this message translates to:
  /// **'Money left'**
  String get summaryLeft;

  /// Reports: line under Money left
  ///
  /// In en, this message translates to:
  /// **'Money in minus money out'**
  String get summaryLeftNote;

  /// Reports: line under Customers owe you
  ///
  /// In en, this message translates to:
  /// **'Bills and repairs not paid yet, from any date'**
  String get summaryCustomersOweNote;

  /// Reports: line under You owe phone sellers
  ///
  /// In en, this message translates to:
  /// **'Phones you bought and have not fully paid for'**
  String get summarySellersNote;

  /// Reports: line under You owe suppliers
  ///
  /// In en, this message translates to:
  /// **'Stock you bought and have not fully paid for'**
  String get summarySuppliersNote;

  /// Reports: sheet heading
  ///
  /// In en, this message translates to:
  /// **'By how it was paid'**
  String get summaryByHowPaid;

  /// Reports: sheet heading
  ///
  /// In en, this message translates to:
  /// **'By what it was for'**
  String get summaryByWhat;

  /// Reports: line in the money sheets
  ///
  /// In en, this message translates to:
  /// **'Money in minus money out'**
  String get summaryInMinusOut;

  /// Reports: Money in help
  ///
  /// In en, this message translates to:
  /// **'Every payment customers made in these dates, counted on the day it was paid: at the counter, a balance paid later, a repair advance or pickup, a phone sold without a bill, and a finance company\'s share of a bill. Example: a ₹10,000 bill paid ₹6,000 today and ₹4,000 next week counts ₹6,000 today and ₹4,000 next week.'**
  String get summaryMoneyInHow;

  /// Reports: Money out help
  ///
  /// In en, this message translates to:
  /// **'Every payment the shop made in these dates: to sellers of phones you bought, to suppliers, to outside workers, expenses like rent, salary and tea, refunds and change given back. Example: rent ₹8,000 and tea ₹200 make ₹8,200 money out.'**
  String get summaryMoneyOutHow;

  /// Reports: Profit help
  ///
  /// In en, this message translates to:
  /// **'For each repair handed back: the price charged minus parts, raw material and outside work. For each phone sold: the selling price minus everything it cost (buy price, repairs, other costs). For each product sold: its price minus its cost price. Then the expenses are taken off. Example: a phone bought for ₹15,000 with a ₹500 repair, sold for ₹18,000, makes ₹2,500.'**
  String get summaryProfitHow;

  /// Reports: Profit help, second part
  ///
  /// In en, this message translates to:
  /// **'A phone you buy this month and sell next month is money out this month, but its profit counts only in the month it is sold.'**
  String get summaryProfitWhy;

  /// Reports: Profit sheet heading
  ///
  /// In en, this message translates to:
  /// **'Each phone sold'**
  String get summaryEachPhone;

  /// Reports: one phone sold
  ///
  /// In en, this message translates to:
  /// **'Sold for {sold}, cost {cost}'**
  String summaryPhoneLine(String sold, String cost);

  /// Reports: no phone sold
  ///
  /// In en, this message translates to:
  /// **'No second-hand phone sold in these dates.'**
  String get summaryNoPhones;

  /// Reports: Customers owe help
  ///
  /// In en, this message translates to:
  /// **'Bills and repairs where the customer has not paid the full amount yet. This is everything owed today, from any date, not only the dates picked. Example: a ₹5,000 repair where the customer paid ₹3,000 leaves ₹2,000 here.'**
  String get summaryCustomersOweHow;

  /// Reports: You owe sellers help
  ///
  /// In en, this message translates to:
  /// **'Phones you bought where you have not paid the seller in full yet. This is everything you owe today, from any date. Example: you bought a phone for ₹25,000 and paid ₹15,000, so ₹10,000 shows here.'**
  String get summarySellersHow;

  /// Reports: You owe suppliers help
  ///
  /// In en, this message translates to:
  /// **'Stock you bought from suppliers and have not paid in full yet. This is everything you owe today, from any date.'**
  String get summarySuppliersHow;

  /// Reports: button in a sheet
  ///
  /// In en, this message translates to:
  /// **'Open the list'**
  String get summaryOpenList;

  /// Reports: ? on the profit card
  ///
  /// In en, this message translates to:
  /// **'Profit for these dates, part by part. Each part is what you charged minus what it cost. Expenses are taken off at the end. Example: repairs ₹4,000 + phones ₹2,500 + products ₹1,000 − expenses ₹1,500 = ₹6,000.'**
  String get helpProfitCard;

  /// Reports: ? on the chart
  ///
  /// In en, this message translates to:
  /// **'How much you took on bills each day (each week for long dates). Tap a column to see that day. The tallest column is your best day.'**
  String get helpDayByDay;

  /// Reports: ? on the cash book
  ///
  /// In en, this message translates to:
  /// **'Every payment in and out, by how it was paid and by day. Left over is money in minus money out. The Cash row is your drawer. Example: ₹20,000 in and ₹8,200 out leaves ₹11,800.'**
  String get helpCashBook;

  /// Reports: ? on how paid
  ///
  /// In en, this message translates to:
  /// **'How customers paid for bills and repairs: cash, UPI, card or a finance company. Wallet used and money still owed are shown under it.'**
  String get helpHowPaid;

  /// Reports: ? on activity
  ///
  /// In en, this message translates to:
  /// **'How many bills, repairs, phones and new customers there were in these dates. These are counts, not money.'**
  String get helpActivity;

  /// Reports: ? on what sold
  ///
  /// In en, this message translates to:
  /// **'The items that brought in the most money on bills in these dates, and how many of each were sold.'**
  String get helpWhatSold;

  /// Reports: ? on money out
  ///
  /// In en, this message translates to:
  /// **'What the money went on: phones bought, suppliers, outside work, each kind of expense and refunds. Cash left in the drawer is cash in minus cash out, the figure to check at closing.'**
  String get helpMoneyOut;

  /// Reports: ? on not settled
  ///
  /// In en, this message translates to:
  /// **'Money not paid yet, from any date: what customers owe you, what you owe sellers and suppliers, advances you are holding and wallet credit. Costs written with no payment are listed so you can check them.'**
  String get helpNotSettled;

  /// No description provided for @rateWhatYouLiked.
  ///
  /// In en, this message translates to:
  /// **'What did you like? Tap any.'**
  String get rateWhatYouLiked;

  /// No description provided for @rateWhatWentWrong.
  ///
  /// In en, this message translates to:
  /// **'What went wrong? Tap any.'**
  String get rateWhatWentWrong;

  /// No description provided for @rateReasonLate.
  ///
  /// In en, this message translates to:
  /// **'Not ready on time'**
  String get rateReasonLate;

  /// No description provided for @rateReasonNotFixed.
  ///
  /// In en, this message translates to:
  /// **'Problem not fixed'**
  String get rateReasonNotFixed;

  /// No description provided for @rateReasonRude.
  ///
  /// In en, this message translates to:
  /// **'Staff were not polite'**
  String get rateReasonRude;

  /// No description provided for @rateReasonTooCostly.
  ///
  /// In en, this message translates to:
  /// **'Price too high'**
  String get rateReasonTooCostly;

  /// No description provided for @rateReasonFast.
  ///
  /// In en, this message translates to:
  /// **'Quick service'**
  String get rateReasonFast;

  /// No description provided for @rateReasonFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly staff'**
  String get rateReasonFriendly;

  /// No description provided for @rateReasonGoodWork.
  ///
  /// In en, this message translates to:
  /// **'Good repair work'**
  String get rateReasonGoodWork;

  /// No description provided for @rateReasonFairPrice.
  ///
  /// In en, this message translates to:
  /// **'Fair price'**
  String get rateReasonFairPrice;

  /// No description provided for @rewardPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating reward for {name}'**
  String rewardPayTitle(String name);

  /// No description provided for @rewardSums.
  ///
  /// In en, this message translates to:
  /// **'Earned {earned} from ratings. {paid} paid, so {due} is still to give.'**
  String rewardSums(String earned, String paid, String due);

  /// No description provided for @rewardSumsAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Earned {earned} from ratings. All of it is paid.'**
  String rewardSumsAllPaid(String earned);

  /// No description provided for @rewardNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due now.'**
  String get rewardNothingDue;

  /// No description provided for @rewardPaidBefore.
  ///
  /// In en, this message translates to:
  /// **'Paid before'**
  String get rewardPaidBefore;

  /// No description provided for @rewardUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get rewardUndo;

  /// No description provided for @rewardMoreThanDue.
  ///
  /// In en, this message translates to:
  /// **'That is more than is due ({amount}).'**
  String rewardMoreThanDue(String amount);

  /// No description provided for @rewardPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get rewardPay;

  /// No description provided for @rewardUndoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment of {amount}?'**
  String rewardUndoQuestion(String amount);

  /// No description provided for @rewardUndoBody.
  ///
  /// In en, this message translates to:
  /// **'The payment and its entry in Money out are both removed.'**
  String get rewardUndoBody;

  /// No description provided for @rewardUndone.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back.'**
  String get rewardUndone;

  /// No description provided for @rewardPaidSaved.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} to {name}. It is in Money out as a staff reward.'**
  String rewardPaidSaved(String amount, String name);

  /// No description provided for @rewardNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Could not pay. Try again.'**
  String get rewardNotPaid;

  /// No description provided for @ratingRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating rewards'**
  String get ratingRewardsTitle;

  /// No description provided for @ratingRewardsOffHint.
  ///
  /// In en, this message translates to:
  /// **'Give staff money for good ratings: set an amount for each star.'**
  String get ratingRewardsOffHint;

  /// No description provided for @ratingRewardsSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get ratingRewardsSetUp;

  /// No description provided for @ratingRewardsCardHint.
  ///
  /// In en, this message translates to:
  /// **'Each rating adds the amount for its stars to the person who did the repair or made the bill. Tap a name to open the wallet.'**
  String get ratingRewardsCardHint;

  /// No description provided for @ratingRewardsNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No rewards earned yet.'**
  String get ratingRewardsNoneYet;

  /// No description provided for @ratingRewardOne.
  ///
  /// In en, this message translates to:
  /// **'This rating earned {amount}.'**
  String ratingRewardOne(String amount);

  /// No description provided for @setRatingRewardsOff.
  ///
  /// In en, this message translates to:
  /// **'Off: no reward for any rating'**
  String get setRatingRewardsOff;

  /// No description provided for @setRatingRewardsHint.
  ///
  /// In en, this message translates to:
  /// **'Give staff money for good ratings. Each rating adds the amount for its stars to the person who did the repair or made the bill. Leave a box empty or 0 for nothing.'**
  String get setRatingRewardsHint;

  /// No description provided for @setRatingRewardsExtra.
  ///
  /// In en, this message translates to:
  /// **'A change counts for ratings given after you save. Older ratings keep what they earned. Pay it on the Ratings page or the Staff page: each payment goes into Money out as a staff reward.'**
  String get setRatingRewardsExtra;

  /// No description provided for @setRatingRewardsExample.
  ///
  /// In en, this message translates to:
  /// **'5 stars = ₹50, 4 stars = ₹20, 1 to 3 stars = nothing. A 5 star rating for Kumar\'s repair adds ₹50 to what the shop owes Kumar.'**
  String get setRatingRewardsExample;

  /// No description provided for @ratingOneStar.
  ///
  /// In en, this message translates to:
  /// **'1 star'**
  String get ratingOneStar;

  /// No description provided for @ratingStars.
  ///
  /// In en, this message translates to:
  /// **'{stars} stars'**
  String ratingStars(String stars);

  /// No description provided for @expenseKindStaffReward.
  ///
  /// In en, this message translates to:
  /// **'Staff reward'**
  String get expenseKindStaffReward;

  /// No description provided for @expenseLinkedReward.
  ///
  /// In en, this message translates to:
  /// **'This is a staff rating reward. Take it back on the Ratings page or the Staff page.'**
  String get expenseLinkedReward;

  /// No description provided for @staffPayReward.
  ///
  /// In en, this message translates to:
  /// **'Pay rating reward'**
  String get staffPayReward;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'due'**
  String get attRowDue;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get attRowPaid;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'No punch out'**
  String get attLegendOpen;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Late or left early'**
  String get attLegendLate;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Late and left early'**
  String get attLateEarlyMin;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'{min} min late today, {amount} cut'**
  String attLateCutToday(int min, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Came in {min} min late, so {amount} is cut.'**
  String attDayLateCut(int min, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Left {min} min early, so {amount} is cut.'**
  String attDayEarlyCut(int min, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Came in {late} min late and left {early} min early, so {amount} is cut.'**
  String attDayBothCut(int late, int early, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'There is no punch out yet, so this day is not paid. Add the punch out to count it.'**
  String get attDayOpenHint;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'{min} min late or early this month, so {amount} is cut from pay.'**
  String attMonthCutLine(int min, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'No late or early minutes this month.'**
  String get attMonthOnTime;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Shared on every paper'**
  String get pprShared;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Logo, hours, watermark'**
  String get pprSharedSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'When they buy'**
  String get pprBillSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'When a phone comes in'**
  String get pprJobCardSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'When it is handed back'**
  String get pprFinalBillSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Signed by the seller'**
  String get pprDeclarationSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Given to staff'**
  String get pprPayslipSub;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Only the shared parts can be changed'**
  String get pprSharedOnly;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Each paper has its own words. Tap one to see it and change them.'**
  String get pprListHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tap a green box to change its words. Nothing is kept until you tap Save.'**
  String get pprTapHint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Filled in when you print'**
  String get pprFilledIn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'This changes every paper.'**
  String get pprEveryPaper;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'The logo is saved as soon as you choose it.'**
  String get pprLogoAtOnce;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'See the real print'**
  String get pprSeeRealPrint;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your changes to this paper are not saved. Papers still print the old words.'**
  String get pprLeaveBody;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No watermark (tap to add)'**
  String get pprNoWatermark;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Tap to add business hours'**
  String get pprAddHours;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Nothing printed here (tap to add)'**
  String get pprNothingPrinted;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your logo is on every paper'**
  String get pprSaysShared;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'No logo yet'**
  String get pprSaysNoLogo;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your own words'**
  String get pprSaysBillOwn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Standard words'**
  String get pprSaysBillStd;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your own terms'**
  String get pprSaysJobOwn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Standard terms'**
  String get pprSaysJobStd;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your own warranty words'**
  String get pprSaysFinalOwn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Standard warranty words'**
  String get pprSaysFinalStd;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Your own declaration'**
  String get pprSaysDeclOwn;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Standard declaration'**
  String get pprSaysDeclStd;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Logo, hours, watermark'**
  String get pprSaysPayslip;

  /// UI text
  ///
  /// In en, this message translates to:
  /// **'Saved. Every paper you print from now on uses these words.'**
  String get pprSavedNote;

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit today.'**
  String talkProfitToday(String amount);

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit in these dates.'**
  String talkProfitRange(String amount);

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'You are at a loss of {amount} today.'**
  String talkLossToday(String amount);

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'You are at a loss of {amount} in these dates.'**
  String talkLossRange(String amount);

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'Nothing has been sold or handed back today yet.'**
  String get talkNothingToday;

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'Nothing was sold or handed back in these dates.'**
  String get talkNothingRange;

  /// Reports: friendly line, a phone name or a kind
  ///
  /// In en, this message translates to:
  /// **'Most of it came from {thing}.'**
  String talkMostlyFrom(String thing);

  /// Reports: what most profit came from
  ///
  /// In en, this message translates to:
  /// **'repairs'**
  String get talkThingRepairs;

  /// Reports: what most profit came from
  ///
  /// In en, this message translates to:
  /// **'second-hand phones'**
  String get talkThingPhones;

  /// Reports: what most profit came from
  ///
  /// In en, this message translates to:
  /// **'products sold on bills'**
  String get talkThingProducts;

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'Customers paid you {moneyIn}, and you paid out {moneyOut}.'**
  String talkMoney(String moneyIn, String moneyOut);

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'Customers still owe you {amount}.'**
  String talkCustomersOwe(String amount);

  /// Reports: friendly line
  ///
  /// In en, this message translates to:
  /// **'You still owe phone sellers {amount}.'**
  String talkSellersOwed(String amount);

  /// My day card: repairs this person finished today
  ///
  /// In en, this message translates to:
  /// **'Repairs done'**
  String get myDayRepairsDone;

  /// My day card: phones this person sold today
  ///
  /// In en, this message translates to:
  /// **'Phones sold'**
  String get myDayPhonesSold;

  /// My day card: this person's customer rating
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get myDayRating;

  /// My day card, owner: how many of the staff are in
  ///
  /// In en, this message translates to:
  /// **'{inNow} of {total} are in now'**
  String myDayInCount(int inNow, int total);

  /// My day card, owner: every member of staff is in
  ///
  /// In en, this message translates to:
  /// **'All {total} are in now'**
  String myDayAllIn(int total);

  /// My day card, owner: no member of staff is in
  ///
  /// In en, this message translates to:
  /// **'Nobody is in yet'**
  String get myDayNobodyIn;

  /// My day card, staff: in, since the time of the last punch in
  ///
  /// In en, this message translates to:
  /// **'You\'re in since {time}'**
  String myDayYouAreIn(String time);

  /// My day card, staff: punched out
  ///
  /// In en, this message translates to:
  /// **'You left at {time}'**
  String myDayYouLeft(String time);

  /// My day card, staff: no punch today
  ///
  /// In en, this message translates to:
  /// **'You\'re not in yet'**
  String get myDayNotInYet;

  /// My day card, staff: how late the first punch in was
  ///
  /// In en, this message translates to:
  /// **'You came in {min} min late'**
  String myDayLateBy(int min);

  /// My day card, owner: the shop has nobody else
  ///
  /// In en, this message translates to:
  /// **'No staff added yet'**
  String get myDayNoStaff;

  /// My day card: what tapping it does
  ///
  /// In en, this message translates to:
  /// **'Open my profile'**
  String get myDayOpenProfile;

  /// Profile page title
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileTitle;

  /// Profile page: the shop row
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get profileShop;

  /// Profile page: owner or staff
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// Profile page: heading over sign out and delete
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// Profile page: the payslips row
  ///
  /// In en, this message translates to:
  /// **'Payslips'**
  String get profilePayslips;

  /// Profile page, staff: what the payslips row opens
  ///
  /// In en, this message translates to:
  /// **'Your month, pay and payslips'**
  String get profilePayslipsStaff;

  /// Profile page, owner: what the payslips row opens
  ///
  /// In en, this message translates to:
  /// **'Everybody\'s month and payslips'**
  String get profilePayslipsOwner;

  /// Profile page, staff: why the language cannot be changed here
  ///
  /// In en, this message translates to:
  /// **'Set for the whole shop by the owner'**
  String get profileLanguageShop;

  /// Tour step on the My day card at the top of More
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get tourMyDayTitle;

  /// Tour step on the My day card at the top of More
  ///
  /// In en, this message translates to:
  /// **'Staff punch in here and see today\'s repairs, phones sold and rating. The owner sees who is in. Tap the name to open your profile.'**
  String get tourMyDayBody;

  /// Hand-over, paid in two ways: the cash box is empty or not less than what is paid now
  ///
  /// In en, this message translates to:
  /// **'How much came in cash? Type more than ₹0 and less than {amount}, and the rest goes by UPI.'**
  String repairsSplitCashError(String amount);

  /// Hand-over, paid in two ways: the line that shows what is paid by UPI
  ///
  /// In en, this message translates to:
  /// **'The rest by UPI'**
  String get repairsSplitUpiRest;

  /// Hand-over, paid in two ways: one sentence that says how the money came in, from the two parts
  ///
  /// In en, this message translates to:
  /// **'{cash} in cash and {upi} by UPI.'**
  String repairsSplitSays(String cash, String upi);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get asstButton;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get asstTitle;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Nothing needs you right now.'**
  String get asstNeedsNone;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'1 thing needs you.'**
  String get asstNeedsOne;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} things need you.'**
  String asstNeedsMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Assistant, {count} things need you'**
  String asstBadgeLabel(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t read {area}, so it isn\'t counted here.'**
  String asstCouldNotRead(String area);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {what} was promised for earlier today.'**
  String asstLateToday(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {what} was promised yesterday.'**
  String asstLateYesterday(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {what} was promised {days} days ago.'**
  String asstLateDays(String who, String what, String days);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} repairs are past their promised day.'**
  String asstLateMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {what} is ready to hand over.'**
  String asstReady(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} repairs are ready to hand over.'**
  String asstReadyMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} hasn\'t said yes to {amount} for the {what} yet.'**
  String asstApprove(String who, String what, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} hasn\'t said yes to the repair price for the {what} yet.'**
  String asstApproveNoPrice(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} customers haven\'t said yes to a repair price yet.'**
  String asstApproveMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {what} is waiting for parts.'**
  String asstPartsOne(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} repairs are waiting for parts.'**
  String asstPartsMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} has the {what} for outside work.'**
  String asstOutsideOne(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} has {count} repairs for outside work.'**
  String asstOutsideMany(String who, String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'1 repair is promised for today.'**
  String get asstDueTodayOne;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} repairs are promised for today.'**
  String asstDueTodayMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Ring {who} back today about the {what}.'**
  String asstCallBack(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Ring {who} back today.'**
  String asstCallBackPlain(String who);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} people are waiting for a call back today.'**
  String asstCallBackMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} asked for a {what}, and one just came in. Give them a call.'**
  String asstMatchSame(String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'A {phone} just came in. It is close to the {what} {who} asked for, and in their price. Give them a call.'**
  String asstMatchNear(String phone, String what, String who);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'A {phone} just came in. {who} asked for a {what}, so it may suit them.'**
  String asstMatchMaybe(String phone, String who, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} phones came in that customers asked for.'**
  String asstMatchMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Price {amount}'**
  String asstMetaMatchPrice(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get asstMetaMatchNoPrice;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'They said {amount}'**
  String asstMetaMatchBudget(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Last sold at {amount}'**
  String asstMetaMatchLastSold(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Price not checked'**
  String get asstMetaMatchNoCheck;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} still owes {amount}.'**
  String asstOwes(String who, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} still owes {amount}, for {days} days now.'**
  String asstOwesDays(String who, String amount, String days);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} more customers owe {amount} in all.'**
  String asstOwesMore(String count, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'1 more customer owes {amount}.'**
  String asstOwesMoreOne(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You still owe {who} {amount} for the {what}.'**
  String asstSellerOne(String who, String amount, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You still owe {who} {amount} for {count} phones.'**
  String asstSellerMany(String who, String amount, String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You owe {count} more sellers {amount} in all.'**
  String asstSellersMore(String count, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You owe 1 more seller {amount}.'**
  String asstSellersMoreOne(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You owe {who} {amount} for outside work.'**
  String asstLabour(String who, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You owe {who} {amount} for stock.'**
  String asstSupplier(String who, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {month} pay of {amount} isn\'t marked paid yet.'**
  String asstPay(String who, String month, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who}\'s {month} pay isn\'t marked paid yet.'**
  String asstPayNoAmount(String who, String month);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} came in {minutes} min late today.'**
  String asstStaffLate(String who, String minutes);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} came in {minutes} min late today, so {amount} is cut.'**
  String asstStaffLateCut(String who, String minutes, String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'The {what} is waiting for a selling price.'**
  String asstPriceOne(String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} phones are waiting for a selling price.'**
  String asstPriceMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'1 product is running low.'**
  String get asstLowOne;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} products are running low.'**
  String asstLowMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'1 bill was started and not finished.'**
  String get asstDraftOne;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} bills were started and not finished.'**
  String asstDraftMany(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit today.'**
  String asstProfit(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit today, mostly from the {what}.'**
  String asstProfitFrom(String amount, String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit today, mostly from repairs.'**
  String asstProfitRepairs(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit today, mostly from second-hand phones.'**
  String asstProfitPhones(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You made {amount} profit today, mostly from products.'**
  String asstProfitProducts(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You\'re {amount} down today so far.'**
  String asstLoss(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get asstHandOver;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get asstPayButton;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Set price'**
  String get asstSetPrice;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get asstOpen;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Open their page'**
  String get asstOpenPage;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Owes you {amount}'**
  String asstOwesYou(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You owe them {amount}'**
  String asstYouOwe(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Nothing owed either way.'**
  String get asstNothingOwed;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Drag the round button to move it.'**
  String get asstMoveHint;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{who} has {amount} in rating rewards still to be given.'**
  String asstRewards(String who, String amount);

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'Punched out at closing'**
  String get attAutoOutTag;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'automatic'**
  String get attAutomatic;

  /// Attendance
  ///
  /// In en, this message translates to:
  /// **'No punch out, so the app punched out at {time}, closing time. Add a punch out by hand if they left at another time.'**
  String attDayAutoOut(String time);

  /// My day card, staff: rating reward earned and not yet paid
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get myDayToCollect;

  /// No description provided for @reportCollected.
  ///
  /// In en, this message translates to:
  /// **'collected'**
  String get reportCollected;

  /// No description provided for @reportStepRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get reportStepRepairs;

  /// No description provided for @reportStepPhones.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get reportStepPhones;

  /// No description provided for @reportStepProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get reportStepProducts;

  /// No description provided for @reportStepExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get reportStepExpenses;

  /// No description provided for @reportStepProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get reportStepProfit;

  /// No description provided for @settleToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you {amount}'**
  String settleToYou(String amount);

  /// No description provided for @settleYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String settleYouOwe(String amount);

  /// No description provided for @suppliersOweLabel.
  ///
  /// In en, this message translates to:
  /// **'You owe suppliers · {count} to pay'**
  String suppliersOweLabel(int count);

  /// No description provided for @outsideOweLabel.
  ///
  /// In en, this message translates to:
  /// **'You owe for outside work · {count} to pay'**
  String outsideOweLabel(int count);

  /// No description provided for @sellersOweLabel.
  ///
  /// In en, this message translates to:
  /// **'Still to pay to {n, plural, =1{1 seller} other{{n} sellers}}'**
  String sellersOweLabel(int n);

  /// No description provided for @nextLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Next label'**
  String get nextLabelTitle;

  /// No description provided for @productsAndUnits.
  ///
  /// In en, this message translates to:
  /// **'{lines, plural, =1{1 product} other{{lines} products}} · {units, plural, =1{1 unit} other{{units} units}}'**
  String productsAndUnits(int lines, int units);

  /// No description provided for @retailWord.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get retailWord;

  /// No description provided for @enquiriesWonOfClosed.
  ///
  /// In en, this message translates to:
  /// **'{won} of {closed} closed became business'**
  String enquiriesWonOfClosed(int won, int closed);

  /// No description provided for @enquiriesStillOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String enquiriesStillOpen(int count);

  /// No description provided for @labelPrintAgain.
  ///
  /// In en, this message translates to:
  /// **'Print again'**
  String get labelPrintAgain;

  /// No description provided for @labelOpenRecord.
  ///
  /// In en, this message translates to:
  /// **'Open record'**
  String get labelOpenRecord;

  /// No description provided for @walletToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get walletToPay;

  /// No description provided for @walletPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get walletPaid;

  /// No description provided for @walletPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get walletPayments;

  /// No description provided for @walletNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get walletNoPayments;

  /// No description provided for @navMyWallet.
  ///
  /// In en, this message translates to:
  /// **'My wallet'**
  String get navMyWallet;

  /// No description provided for @lineMyWallet.
  ///
  /// In en, this message translates to:
  /// **'Money you earned from ratings'**
  String get lineMyWallet;

  /// No description provided for @introMyWallet.
  ///
  /// In en, this message translates to:
  /// **'When a customer gives good stars for your repair or your bill, you earn the amount the owner has set. Here you see what you earned, what was paid and what is still to collect.'**
  String get introMyWallet;

  /// No description provided for @rewardNotUndone.
  ///
  /// In en, this message translates to:
  /// **'Could not take it back. Try again.'**
  String get rewardNotUndone;

  /// No description provided for @rewardWalletEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get rewardWalletEarned;

  /// New sale, paid through a finance company
  ///
  /// In en, this message translates to:
  /// **'Finance company'**
  String get financeCompany;

  /// New sale, paid through a finance company
  ///
  /// In en, this message translates to:
  /// **'Search company'**
  String get financeCompanySearch;

  /// New sale, paid through a finance company
  ///
  /// In en, this message translates to:
  /// **'No company found'**
  String get financeCompanyNone;

  /// New sale, paid through a finance company
  ///
  /// In en, this message translates to:
  /// **'{company} pays the rest: {amount}. The customer owes nothing.'**
  String financeRest(String company, String amount);

  /// New sale, paid through a finance company
  ///
  /// In en, this message translates to:
  /// **'{company} pays ₹0. Did the customer pay it all? Change Paid by to Cash, UPI or Card.'**
  String financeNothing(String company);

  /// No description provided for @discountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add discount'**
  String get discountAdd;

  /// No description provided for @discountOwnAmount.
  ///
  /// In en, this message translates to:
  /// **'Your own amount'**
  String get discountOwnAmount;

  /// No description provided for @discountRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the discount'**
  String get discountRemove;

  /// No description provided for @finalPriceBelow.
  ///
  /// In en, this message translates to:
  /// **'Type a price below {amount}'**
  String finalPriceBelow(String amount);

  /// No description provided for @profitLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} profit left'**
  String profitLeft(String amount);

  /// No description provided for @lineSetLanguage.
  ///
  /// In en, this message translates to:
  /// **'The language this shop works in'**
  String get lineSetLanguage;

  /// No description provided for @lineSetChecklist.
  ///
  /// In en, this message translates to:
  /// **'Every item is ticked before a repair is handed back'**
  String get lineSetChecklist;

  /// No description provided for @lineSetRewards.
  ///
  /// In en, this message translates to:
  /// **'A saved customer earns points on what they pay'**
  String get lineSetRewards;

  /// No description provided for @lineSetCardCharge.
  ///
  /// In en, this message translates to:
  /// **'Added to the bill when a customer pays by card'**
  String get lineSetCardCharge;

  /// No description provided for @lineSetRatingRewards.
  ///
  /// In en, this message translates to:
  /// **'Give staff money for good ratings'**
  String get lineSetRatingRewards;

  /// No description provided for @lineSetReminders.
  ///
  /// In en, this message translates to:
  /// **'What this phone tells you, and when'**
  String get lineSetReminders;

  /// No description provided for @lineSetPrinter.
  ///
  /// In en, this message translates to:
  /// **'Each phone in the shop chooses its own printer'**
  String get lineSetPrinter;

  /// No description provided for @lineSetWeb.
  ///
  /// In en, this message translates to:
  /// **'Optional. Rating links work without it'**
  String get lineSetWeb;

  /// No description provided for @lineSetAnswers.
  ///
  /// In en, this message translates to:
  /// **'After the stars, the customer can tap one of these'**
  String get lineSetAnswers;

  /// No description provided for @setBillBecomes.
  ///
  /// In en, this message translates to:
  /// **'A {bill} bill becomes'**
  String setBillBecomes(String bill);

  /// No description provided for @setDiscountBecomes.
  ///
  /// In en, this message translates to:
  /// **'A {bill} bill becomes {amount}'**
  String setDiscountBecomes(String bill, String amount);

  /// No description provided for @setPointsEarn.
  ///
  /// In en, this message translates to:
  /// **'A {bill} bill earns'**
  String setPointsEarn(String bill);

  /// No description provided for @setPointsWhere.
  ///
  /// In en, this message translates to:
  /// **'on the customer\'s wallet'**
  String get setPointsWhere;

  /// No description provided for @setFiveStarGives.
  ///
  /// In en, this message translates to:
  /// **'One 5 star rating gives'**
  String get setFiveStarGives;

  /// No description provided for @notifBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Alarms and battery saving'**
  String get notifBatteryTitle;

  /// No description provided for @onShelfNowCount.
  ///
  /// In en, this message translates to:
  /// **'On the shelf now: {count}'**
  String onShelfNowCount(String count);

  /// No description provided for @onShelfHelp.
  ///
  /// In en, this message translates to:
  /// **'Stock is changed from the product page, with a reason, never from this form.'**
  String get onShelfHelp;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Needs you now'**
  String get asstGroupNow;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get asstGroupMoney;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get asstGroupStaff;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Stock and bills'**
  String get asstGroupShop;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Today so far'**
  String get asstGroupToday;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String asstChipLate(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{count} ready'**
  String asstChipReady(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{amount} to collect'**
  String asstChipCollect(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay'**
  String asstChipPay(String amount);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Ready since {time}'**
  String asstMetaReadySince(String time);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Promised {date}'**
  String asstMetaPromised(String date);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String asstMetaSince(String date);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String asstMetaDue(String date);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'On 1 bill or repair'**
  String get asstMetaOwedOnOne;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'On {count} bills and repairs'**
  String asstMetaOwedOn(String count);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Profit today'**
  String get asstProfitLabel;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Down today so far'**
  String get asstLossLabel;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Mostly from the {what}.'**
  String asstMostlyFrom(String what);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Mostly from repairs.'**
  String get asstMostlyRepairs;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Mostly from second-hand phones.'**
  String get asstMostlyPhones;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Mostly from products.'**
  String get asstMostlyProducts;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get asstKindCustomer;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Sold you a phone'**
  String get asstKindSeller;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Outside labour'**
  String get asstKindLabour;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get asstKindSupplier;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get asstKindStaff;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get asstOwesYouLabel;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'You owe them'**
  String get asstYouOweLabel;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'For {days} days'**
  String asstForDays(String days);

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Their page'**
  String get asstTheirPage;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Open things'**
  String get asstOpenThings;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Swipe a message left to hide it until tomorrow.'**
  String get asstHideHint;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Hidden until tomorrow'**
  String get asstHidden;

  /// Assistant
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get asstUndo;

  /// No description provided for @ckScan.
  ///
  /// In en, this message translates to:
  /// **'Scan checkup'**
  String get ckScan;

  /// No description provided for @ckScanHint.
  ///
  /// In en, this message translates to:
  /// **'Run the checkup in the French Mobiles app, then scan its code.'**
  String get ckScanHint;

  /// No description provided for @ckPoint.
  ///
  /// In en, this message translates to:
  /// **'Point at the code on the other phone'**
  String get ckPoint;

  /// No description provided for @ckNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used here.'**
  String get ckNoCamera;

  /// No description provided for @ckNotOne.
  ///
  /// In en, this message translates to:
  /// **'This is not a checkup code'**
  String get ckNotOne;

  /// No description provided for @ckNewer.
  ///
  /// In en, this message translates to:
  /// **'This code is from a newer app. Update Shop Manager.'**
  String get ckNewer;

  /// No description provided for @ckAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get ckAgain;

  /// No description provided for @ckChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {when}'**
  String ckChecked(String when);

  /// No description provided for @ckTodayAt.
  ///
  /// In en, this message translates to:
  /// **'today, {time}'**
  String ckTodayAt(String time);

  /// No description provided for @ckPassed.
  ///
  /// In en, this message translates to:
  /// **'{n} passed'**
  String ckPassed(int n);

  /// No description provided for @ckByHandCount.
  ///
  /// In en, this message translates to:
  /// **'{n} to check by hand'**
  String ckByHandCount(int n);

  /// No description provided for @ckFrom.
  ///
  /// In en, this message translates to:
  /// **'From the checkup'**
  String get ckFrom;

  /// No description provided for @ckByHand.
  ///
  /// In en, this message translates to:
  /// **'Check by hand'**
  String get ckByHand;

  /// No description provided for @ckRightPhone.
  ///
  /// In en, this message translates to:
  /// **'Is this the right phone?'**
  String get ckRightPhone;

  /// No description provided for @ckOtherKind.
  ///
  /// In en, this message translates to:
  /// **'One is an iPhone and the other is not.'**
  String get ckOtherKind;

  /// No description provided for @ckOtherName.
  ///
  /// In en, this message translates to:
  /// **'The names are not the same. Some phones give only a code number.'**
  String get ckOtherName;

  /// No description provided for @ckOld.
  ///
  /// In en, this message translates to:
  /// **'This checkup is more than a day old.'**
  String get ckOld;

  /// No description provided for @ckThisForm.
  ///
  /// In en, this message translates to:
  /// **'Here'**
  String get ckThisForm;

  /// No description provided for @ckTheCheckup.
  ///
  /// In en, this message translates to:
  /// **'The checkup'**
  String get ckTheCheckup;

  /// No description provided for @ckUseIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, use it'**
  String get ckUseIt;

  /// No description provided for @ckLeftTitle.
  ///
  /// In en, this message translates to:
  /// **'{n} checks are left'**
  String ckLeftTitle(int n);

  /// No description provided for @ckLeftTitleOne.
  ///
  /// In en, this message translates to:
  /// **'1 check is left'**
  String get ckLeftTitleOne;

  /// No description provided for @ckLeftBody.
  ///
  /// In en, this message translates to:
  /// **'The checkup could not test these. Please look at them yourself.'**
  String get ckLeftBody;

  /// No description provided for @ckLook.
  ///
  /// In en, this message translates to:
  /// **'Check them'**
  String get ckLook;

  /// No description provided for @ckAllGood.
  ///
  /// In en, this message translates to:
  /// **'They are fine'**
  String get ckAllGood;

  /// No description provided for @ckBroken.
  ///
  /// In en, this message translates to:
  /// **'Did not work in the checkup: {parts}'**
  String ckBroken(String parts);

  /// No description provided for @ckNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested, check by hand: {parts}'**
  String ckNotTested(String parts);

  /// No description provided for @ckTicks.
  ///
  /// In en, this message translates to:
  /// **'Checkup: {test}'**
  String ckTicks(String test);

  /// No description provided for @ckPickTitle.
  ///
  /// In en, this message translates to:
  /// **'What ticks “{line}”?'**
  String ckPickTitle(String line);

  /// No description provided for @ckSetHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a line to choose which test of a scanned checkup ticks it. By hand means a person always ticks it.'**
  String get ckSetHint;

  /// No description provided for @ckTestSims.
  ///
  /// In en, this message translates to:
  /// **'Both SIM slots'**
  String get ckTestSims;

  /// No description provided for @ckTestCameras.
  ///
  /// In en, this message translates to:
  /// **'Both cameras'**
  String get ckTestCameras;

  /// No description provided for @ckTestSound.
  ///
  /// In en, this message translates to:
  /// **'Speaker and earpiece'**
  String get ckTestSound;

  /// No description provided for @ckTestWifiBt.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi and Bluetooth'**
  String get ckTestWifiBt;

  /// No description provided for @ckTestButtons.
  ///
  /// In en, this message translates to:
  /// **'Volume and power buttons'**
  String get ckTestButtons;

  /// No description provided for @ckPartTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch'**
  String get ckPartTouch;

  /// No description provided for @ckPartFrontCamera.
  ///
  /// In en, this message translates to:
  /// **'Front camera'**
  String get ckPartFrontCamera;

  /// No description provided for @ckPartBackCamera.
  ///
  /// In en, this message translates to:
  /// **'Back camera'**
  String get ckPartBackCamera;

  /// No description provided for @ckPartFlashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get ckPartFlashlight;

  /// No description provided for @ckPartSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get ckPartSpeaker;

  /// No description provided for @ckPartEarpiece.
  ///
  /// In en, this message translates to:
  /// **'Earpiece'**
  String get ckPartEarpiece;

  /// No description provided for @ckPartMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get ckPartMic;

  /// No description provided for @ckPartWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get ckPartWifi;

  /// No description provided for @ckPartBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get ckPartBluetooth;

  /// No description provided for @ckPartData.
  ///
  /// In en, this message translates to:
  /// **'Mobile data'**
  String get ckPartData;

  /// No description provided for @ckPartSim1.
  ///
  /// In en, this message translates to:
  /// **'SIM slot 1'**
  String get ckPartSim1;

  /// No description provided for @ckPartSim2.
  ///
  /// In en, this message translates to:
  /// **'SIM slot 2'**
  String get ckPartSim2;

  /// No description provided for @ckPartPort.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get ckPartPort;

  /// No description provided for @ckPartUnlock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face'**
  String get ckPartUnlock;

  /// No description provided for @ckPartVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume buttons'**
  String get ckPartVolume;

  /// No description provided for @ckPartPower.
  ///
  /// In en, this message translates to:
  /// **'Power button'**
  String get ckPartPower;

  /// No description provided for @ckPartMute.
  ///
  /// In en, this message translates to:
  /// **'Mute switch'**
  String get ckPartMute;

  /// No description provided for @ckPartProximity.
  ///
  /// In en, this message translates to:
  /// **'Proximity sensor'**
  String get ckPartProximity;

  /// No description provided for @saleGroupGone.
  ///
  /// In en, this message translates to:
  /// **'The discount group {name} is no longer in Settings, so it was taken off this bill.'**
  String saleGroupGone(String name);

  /// No description provided for @zeroBillTitle.
  ///
  /// In en, this message translates to:
  /// **'This bill comes to ₹0'**
  String get zeroBillTitle;

  /// No description provided for @zeroBillBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is paid for what is on it. Complete it anyway?'**
  String get zeroBillBody;

  /// No description provided for @zeroBillYes.
  ///
  /// In en, this message translates to:
  /// **'Complete at ₹0'**
  String get zeroBillYes;

  /// No description provided for @saleKeptAfterTry.
  ///
  /// In en, this message translates to:
  /// **'Kept as a draft: Complete was tried once, so part of it may have gone through. Open it from Sales to finish it or cancel it.'**
  String get saleKeptAfterTry;

  /// No description provided for @saleDiscountUnderPrice.
  ///
  /// In en, this message translates to:
  /// **'The bill is now below the price agreed ({price}), so its discount was taken off.'**
  String saleDiscountUnderPrice(String price);

  /// No description provided for @saleDiscountCapped.
  ///
  /// In en, this message translates to:
  /// **'The discount was more than the bill now comes to, so it is {amount} now.'**
  String saleDiscountCapped(String amount);

  /// No description provided for @saleScanCannotSell.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot go on the bill: {why}'**
  String saleScanCannotSell(String name, String why);

  /// No description provided for @billNotFinishedPill.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get billNotFinishedPill;

  /// No description provided for @billNotFinishedWhy.
  ///
  /// In en, this message translates to:
  /// **'This bill waited for the internet but could not finish by itself: {reason} Open it, fix it and press Complete.'**
  String billNotFinishedWhy(String reason);

  /// No description provided for @buyPriceBelowPaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} was already paid to the seller, so the price cannot be less.'**
  String buyPriceBelowPaid(String amount);

  /// No description provided for @thankYouPurchaseOwed.
  ///
  /// In en, this message translates to:
  /// **'Thank you for selling your {phone} to {shop}. We will pay you {amount}.'**
  String thankYouPurchaseOwed(String shop, String phone, String amount);

  /// No description provided for @thankYouPurchasePart.
  ///
  /// In en, this message translates to:
  /// **'Thank you for selling your {phone} to {shop}. Paid to you: {paid}. Still to pay you: {owed}.'**
  String thankYouPurchasePart(
    String shop,
    String phone,
    String paid,
    String owed,
  );

  /// No description provided for @repAdvanceBackHow.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back to the customer. How?'**
  String repAdvanceBackHow(String amount);

  /// No description provided for @repEditDraftBack.
  ///
  /// In en, this message translates to:
  /// **'Your changes from last time are back. Save to keep them, or close with X to throw them away.'**
  String get repEditDraftBack;

  /// No description provided for @outsideLabourPayOnlyJobs.
  ///
  /// In en, this message translates to:
  /// **'This job\'s outside work is {name}\'s. To pay someone else, first change the person in Add or change costs.'**
  String outsideLabourPayOnlyJobs(String name);

  /// No description provided for @openingStockNotAdded.
  ///
  /// In en, this message translates to:
  /// **'{what} is saved, but the opening stock was not added. Add it with Receive on its page.'**
  String openingStockNotAdded(String what);

  /// No description provided for @pickKnownCustomer.
  ///
  /// In en, this message translates to:
  /// **'Pick {name} instead'**
  String pickKnownCustomer(String name);

  /// No description provided for @importSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{added} added. {failed} could not be saved. Tap Add to try them again.'**
  String importSomeFailed(int added, int failed);

  /// No description provided for @setDiscountNameTaken.
  ///
  /// In en, this message translates to:
  /// **'There is already a discount called {name}. Pick another name.'**
  String setDiscountNameTaken(String name);

  /// No description provided for @handOverMakeBill.
  ///
  /// In en, this message translates to:
  /// **'Make the bill'**
  String get handOverMakeBill;

  /// No description provided for @handOverTicksFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick every check to make the bill'**
  String get handOverTicksFirst;

  /// No description provided for @handOverBillHint.
  ///
  /// In en, this message translates to:
  /// **'The price, discount, wallet and payment are set on the bill. Phones and products can go on the same bill.'**
  String get handOverBillHint;

  /// No description provided for @handOverBillWaiting.
  ///
  /// In en, this message translates to:
  /// **'The bill waits for the internet. The phone shows as handed back once it goes through.'**
  String get handOverBillWaiting;

  /// No description provided for @repairAdvancePaid.
  ///
  /// In en, this message translates to:
  /// **'Advance paid on the repair'**
  String get repairAdvancePaid;

  /// No description provided for @repairOnBill.
  ///
  /// In en, this message translates to:
  /// **'Handed back on bill {number}'**
  String repairOnBill(String number);

  /// No description provided for @handOverNextCosts.
  ///
  /// In en, this message translates to:
  /// **'Next: costs'**
  String get handOverNextCosts;

  /// No description provided for @handOverCostsAll.
  ///
  /// In en, this message translates to:
  /// **'What this job cost the shop. Tap No cost when there was none.'**
  String get handOverCostsAll;

  /// No description provided for @handOverNoCost.
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get handOverNoCost;

  /// No description provided for @handOverCostNeeded.
  ///
  /// In en, this message translates to:
  /// **'Type the cost, or tap No cost'**
  String get handOverCostNeeded;

  /// No description provided for @pickHowPaid.
  ///
  /// In en, this message translates to:
  /// **'Pick how it was paid'**
  String get pickHowPaid;

  /// No description provided for @pickWhichCard.
  ///
  /// In en, this message translates to:
  /// **'Pick which card'**
  String get pickWhichCard;

  /// No description provided for @fillAllAmount.
  ///
  /// In en, this message translates to:
  /// **'All {amount}'**
  String fillAllAmount(String amount);

  /// No description provided for @paidNowQuestion.
  ///
  /// In en, this message translates to:
  /// **'Paid now?'**
  String get paidNowQuestion;

  /// No description provided for @paidNowNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get paidNowNothing;

  /// No description provided for @paidNowAll.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get paidNowAll;

  /// No description provided for @paidNowPart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get paidNowPart;

  /// No description provided for @pickPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Pick how much was paid now'**
  String get pickPaidNow;

  /// No description provided for @paidNowPartLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount paid now'**
  String get paidNowPartLabel;

  /// No description provided for @useEstimateAmount.
  ///
  /// In en, this message translates to:
  /// **'Estimate {amount}'**
  String useEstimateAmount(String amount);

  /// No description provided for @pickAdvanceBackOrKept.
  ///
  /// In en, this message translates to:
  /// **'Pick whether the advance was given back or kept'**
  String get pickAdvanceBackOrKept;

  /// No description provided for @costNoneTap.
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get costNoneTap;

  /// No description provided for @costNeededOrNone.
  ///
  /// In en, this message translates to:
  /// **'Type what it cost, or tap No cost'**
  String get costNeededOrNone;

  /// No description provided for @soldPriceNeeded.
  ///
  /// In en, this message translates to:
  /// **'Type what it was sold for'**
  String get soldPriceNeeded;

  /// No description provided for @sellerHasNoId.
  ///
  /// In en, this message translates to:
  /// **'Seller has no ID'**
  String get sellerHasNoId;

  /// No description provided for @paidNowPartHelp.
  ///
  /// In en, this message translates to:
  /// **'What was handed over now. The rest stays owed and is paid from the phone\'s page.'**
  String get paidNowPartHelp;

  /// No description provided for @sellerNoIdBadge.
  ///
  /// In en, this message translates to:
  /// **'No ID'**
  String get sellerNoIdBadge;

  /// No description provided for @sellerNoIdLine.
  ///
  /// In en, this message translates to:
  /// **'The seller had no ID'**
  String get sellerNoIdLine;

  /// No description provided for @buyExtraPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'The price went up by {amount}. Was it paid to the seller?'**
  String buyExtraPaidTitle(String amount);

  /// No description provided for @buyExtraPaidYes.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get buyExtraPaidYes;

  /// No description provided for @buyExtraStillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get buyExtraStillOwed;

  /// No description provided for @partOwedTitle.
  ///
  /// In en, this message translates to:
  /// **'{amount} stays owed'**
  String partOwedTitle(String amount);

  /// No description provided for @partOwedBody.
  ///
  /// In en, this message translates to:
  /// **'The customer paid less than the bill. Save {amount} as owed by the customer?'**
  String partOwedBody(String amount);

  /// No description provided for @financeToReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance to receive: {amount}'**
  String financeToReceiveTitle(String amount);

  /// No description provided for @financeToReceiveHint.
  ///
  /// In en, this message translates to:
  /// **'What finance companies still owe the shop on financed bills. The customers owe nothing on these.'**
  String get financeToReceiveHint;

  /// No description provided for @financeLoanNumber.
  ///
  /// In en, this message translates to:
  /// **'Loan {number}'**
  String financeLoanNumber(String number);

  /// No description provided for @financeNoLoanNumber.
  ///
  /// In en, this message translates to:
  /// **'No loan number'**
  String get financeNoLoanNumber;

  /// No description provided for @financeReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get financeReceived;

  /// No description provided for @financeReceivedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did {amount} from {company} reach the shop?'**
  String financeReceivedQuestion(String amount, String company);

  /// No description provided for @financeRefNeeded.
  ///
  /// In en, this message translates to:
  /// **'Type the loan number, or tick No number yet'**
  String get financeRefNeeded;

  /// No description provided for @financeNoRefYet.
  ///
  /// In en, this message translates to:
  /// **'No number yet'**
  String get financeNoRefYet;

  /// No description provided for @financeWaitingSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String financeWaitingSince(String date);

  /// No description provided for @productCostQuestion.
  ///
  /// In en, this message translates to:
  /// **'What did one {product} cost the shop?'**
  String productCostQuestion(String product);

  /// No description provided for @productCostWhy.
  ///
  /// In en, this message translates to:
  /// **'It has no cost price, so its profit is not known.'**
  String get productCostWhy;

  /// No description provided for @productCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost of one'**
  String get productCostLabel;

  /// No description provided for @productCostUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get productCostUnknown;

  /// No description provided for @productCostSet.
  ///
  /// In en, this message translates to:
  /// **'Set cost'**
  String get productCostSet;

  /// No description provided for @productsMissingCost.
  ///
  /// In en, this message translates to:
  /// **'Products with no cost price: {count}'**
  String productsMissingCost(int count);

  /// No description provided for @productsMissingCostHint.
  ///
  /// In en, this message translates to:
  /// **'Their whole selling price counts as profit until the cost is set.'**
  String get productsMissingCostHint;

  /// No description provided for @outsideCostNotKnownYet.
  ///
  /// In en, this message translates to:
  /// **'Not known yet'**
  String get outsideCostNotKnownYet;

  /// No description provided for @imeiCannotRead.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read the IMEI'**
  String get imeiCannotRead;

  /// No description provided for @lockCustomerWontSay.
  ///
  /// In en, this message translates to:
  /// **'No code, or the customer won\'t say'**
  String get lockCustomerWontSay;

  /// Title of the repair picker on a new sale
  ///
  /// In en, this message translates to:
  /// **'Pick a repair'**
  String get pickRepairTitle;

  /// Repair picker: nothing under this filter
  ///
  /// In en, this message translates to:
  /// **'No repairs here'**
  String get pickRepairNone;

  /// Repair picker button on a Ready repair
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get pickRepairHandOver;

  /// Repair picker button on a repair not ready yet
  ///
  /// In en, this message translates to:
  /// **'Make ready'**
  String get pickRepairMakeReady;

  /// Repair picker: heading over repairs that cannot be picked
  ///
  /// In en, this message translates to:
  /// **'Can\'t go on this bill'**
  String get pickRepairCannot;

  /// A scan in the repair picker found nothing
  ///
  /// In en, this message translates to:
  /// **'No repair has the code {code}'**
  String repairScanNothing(String code);

  /// The repair was already handed back
  ///
  /// In en, this message translates to:
  /// **'{number} was already handed back'**
  String repairScanClosed(String number);

  /// The repair is on another bill
  ///
  /// In en, this message translates to:
  /// **'{number} is already on another bill'**
  String repairScanOnBill(String number);

  /// The repair is on a bill waiting for the internet
  ///
  /// In en, this message translates to:
  /// **'On a bill waiting for the internet'**
  String get repairOnWaitingBill;

  /// A shop phone's repair cannot go on a bill
  ///
  /// In en, this message translates to:
  /// **'The shop\'s own phone is not billed'**
  String get repairShopPhoneNoBill;

  /// A repair was added to the sale
  ///
  /// In en, this message translates to:
  /// **'{number} is on the bill'**
  String repairAddedToBill(String number);

  /// Last hand-over button when opened from a sale
  ///
  /// In en, this message translates to:
  /// **'Add to the bill'**
  String get handOverAddToBill;

  /// Hand-over hint when opened from a sale
  ///
  /// In en, this message translates to:
  /// **'It goes on the sale you are making. The price, discount and payment are set there.'**
  String get handOverAddHint;

  /// Title of a repair page opened from a sale
  ///
  /// In en, this message translates to:
  /// **'Get it ready for the bill'**
  String get repairForBillTitle;

  /// Note on a repair page opened from a sale
  ///
  /// In en, this message translates to:
  /// **'Your sale is kept as you left it. Make this repair ready, then tap Hand the phone back. After the checks and costs it goes on the sale.'**
  String get repairForBillNote;

  /// Back button on a repair page opened from a sale
  ///
  /// In en, this message translates to:
  /// **'Back to the sale'**
  String get backToSale;

  /// No description provided for @stkDesignN.
  ///
  /// In en, this message translates to:
  /// **'Design {n}'**
  String stkDesignN(String n);

  /// No description provided for @stkPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get stkPrimary;

  /// No description provided for @stkDesigns.
  ///
  /// In en, this message translates to:
  /// **'Designs'**
  String get stkDesigns;

  /// No description provided for @stkMakePrimary.
  ///
  /// In en, this message translates to:
  /// **'Make this the primary'**
  String get stkMakePrimary;

  /// No description provided for @stkPrimaryNote.
  ///
  /// In en, this message translates to:
  /// **'Every sticker prints with this design unless you pick another when printing.'**
  String get stkPrimaryNote;

  /// No description provided for @stkNotPrimaryNote.
  ///
  /// In en, this message translates to:
  /// **'This one prints only when you pick it. Design {n} is the primary.'**
  String stkNotPrimaryNote(String n);

  /// No description provided for @stkMadePrimary.
  ///
  /// In en, this message translates to:
  /// **'Design {n} is now the primary. Every phone prints it.'**
  String stkMadePrimary(String n);

  /// No description provided for @stkPrintsWith.
  ///
  /// In en, this message translates to:
  /// **'Prints design {n} of 4'**
  String stkPrintsWith(String n);

  /// No description provided for @stkPrintSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Print sticker'**
  String get stkPrintSheetTitle;

  /// No description provided for @stkCopies.
  ///
  /// In en, this message translates to:
  /// **'Copies'**
  String get stkCopies;

  /// No description provided for @stkOneCopy.
  ///
  /// In en, this message translates to:
  /// **'1 sticker'**
  String get stkOneCopy;

  /// No description provided for @stkManyCopies.
  ///
  /// In en, this message translates to:
  /// **'{n} stickers, all with the same number'**
  String stkManyCopies(String n);

  /// No description provided for @stkPrintButton.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get stkPrintButton;

  /// No description provided for @stkOneLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get stkOneLess;

  /// No description provided for @stkOneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get stkOneMore;

  /// No description provided for @stkNotPrinted.
  ///
  /// In en, this message translates to:
  /// **'sticker not printed'**
  String get stkNotPrinted;

  /// No description provided for @stkForEveryoneToPick.
  ///
  /// In en, this message translates to:
  /// **'Every phone in the shop can pick this design'**
  String get stkForEveryoneToPick;

  /// No description provided for @stkSavedPick.
  ///
  /// In en, this message translates to:
  /// **'Saved. Every phone can now pick this design.'**
  String get stkSavedPick;

  /// No description provided for @stkSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Open another design without saving?'**
  String get stkSwitchTitle;

  /// Print sticker sheet: this phone has no label printer picked
  ///
  /// In en, this message translates to:
  /// **'No printer on this phone yet'**
  String get lpSheetNoPrinter;

  /// Print sticker sheet: button that opens the printer list
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get lpSheetPick;

  /// Print sticker sheet: the phone's Bluetooth is off
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get lpSheetBtOff;

  /// Print sticker sheet: button that asks the phone to turn Bluetooth on
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get lpSheetTurnOn;

  /// Sticker editor: moves the picked part half a millimetre left
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get stkNudgeLeft;

  /// Sticker editor: moves the picked part half a millimetre right
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get stkNudgeRight;

  /// Sticker editor: moves the picked part half a millimetre up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get stkNudgeUp;

  /// Sticker editor: moves the picked part half a millimetre down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get stkNudgeDown;

  /// No description provided for @roleTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get roleTechnician;

  /// No description provided for @staffRoleTechnicianShort.
  ///
  /// In en, this message translates to:
  /// **'Technician: takes and updates repairs, adds expenses and reprints stickers.'**
  String get staffRoleTechnicianShort;

  /// No description provided for @makeTechnicianBody.
  ///
  /// In en, this message translates to:
  /// **'They will work on repairs only. You choose what else they can do under Who can do what.'**
  String get makeTechnicianBody;

  /// No description provided for @rolesOwnerLine.
  ///
  /// In en, this message translates to:
  /// **'Can do everything. This can\'t be changed.'**
  String get rolesOwnerLine;

  /// No description provided for @rolesCountOn.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} on'**
  String rolesCountOn(String count, String total);

  /// No description provided for @rolesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'{role} can'**
  String rolesPageTitle(String role);

  /// No description provided for @rolesOnlyOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can change these.'**
  String get rolesOnlyOwner;

  /// No description provided for @rolesReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to start'**
  String get rolesReset;

  /// No description provided for @rolesResetAsk.
  ///
  /// In en, this message translates to:
  /// **'Put every switch for {role} back to how it started?'**
  String rolesResetAsk(String role);

  /// No description provided for @permNotForYou.
  ///
  /// In en, this message translates to:
  /// **'Your role can\'t do this. Ask the owner.'**
  String get permNotForYou;

  /// No description provided for @permGroupSales.
  ///
  /// In en, this message translates to:
  /// **'Sales & bills'**
  String get permGroupSales;

  /// No description provided for @permGroupRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get permGroupRepairs;

  /// No description provided for @permGroupMobiles.
  ///
  /// In en, this message translates to:
  /// **'Mobiles'**
  String get permGroupMobiles;

  /// No description provided for @permGroupStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get permGroupStock;

  /// No description provided for @permGroupMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get permGroupMoney;

  /// No description provided for @permGroupStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get permGroupStaff;

  /// No description provided for @permGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get permGroupSettings;

  /// No description provided for @permBillMake.
  ///
  /// In en, this message translates to:
  /// **'Make bills'**
  String get permBillMake;

  /// No description provided for @permBillMakeHelp.
  ///
  /// In en, this message translates to:
  /// **'Make a new bill and finish it.'**
  String get permBillMakeHelp;

  /// No description provided for @permBillDiscount.
  ///
  /// In en, this message translates to:
  /// **'Give a discount'**
  String get permBillDiscount;

  /// No description provided for @permBillDiscountHelp.
  ///
  /// In en, this message translates to:
  /// **'Take money off a bill or a line.'**
  String get permBillDiscountHelp;

  /// No description provided for @permBillCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel a finished bill'**
  String get permBillCancel;

  /// No description provided for @permBillCancelHelp.
  ///
  /// In en, this message translates to:
  /// **'Gives money back, and phones go back to stock.'**
  String get permBillCancelHelp;

  /// No description provided for @permCollectDue.
  ///
  /// In en, this message translates to:
  /// **'Collect due money'**
  String get permCollectDue;

  /// No description provided for @permCollectDueHelp.
  ///
  /// In en, this message translates to:
  /// **'Take the money still owed on a bill or a repair.'**
  String get permCollectDueHelp;

  /// No description provided for @permFinanceReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark finance money received'**
  String get permFinanceReceived;

  /// No description provided for @permFinanceReceivedHelp.
  ///
  /// In en, this message translates to:
  /// **'Say the finance company has paid its share.'**
  String get permFinanceReceivedHelp;

  /// No description provided for @permWallet.
  ///
  /// In en, this message translates to:
  /// **'Add and spend wallet money'**
  String get permWallet;

  /// No description provided for @permWalletHelp.
  ///
  /// In en, this message translates to:
  /// **'Add credit or spend from a customer\'s wallet, on the customer page.'**
  String get permWalletHelp;

  /// No description provided for @permRepairTake.
  ///
  /// In en, this message translates to:
  /// **'Take and update repairs'**
  String get permRepairTake;

  /// No description provided for @permRepairTakeHelp.
  ///
  /// In en, this message translates to:
  /// **'Make repair jobs, change their status and hand them back.'**
  String get permRepairTakeHelp;

  /// No description provided for @permRepairTechnician.
  ///
  /// In en, this message translates to:
  /// **'Change who does a job'**
  String get permRepairTechnician;

  /// No description provided for @permRepairTechnicianHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick another person or outside labour for a repair.'**
  String get permRepairTechnicianHelp;

  /// No description provided for @permRepairBack.
  ///
  /// In en, this message translates to:
  /// **'Move a job back to Received'**
  String get permRepairBack;

  /// No description provided for @permRepairBackHelp.
  ///
  /// In en, this message translates to:
  /// **'Put a repair back to the first step.'**
  String get permRepairBackHelp;

  /// No description provided for @permRepairCosts.
  ///
  /// In en, this message translates to:
  /// **'Change costs after hand-over'**
  String get permRepairCosts;

  /// No description provided for @permRepairCostsHelp.
  ///
  /// In en, this message translates to:
  /// **'Fix a repair\'s parts and labour costs at any time.'**
  String get permRepairCostsHelp;

  /// No description provided for @permPhoneBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy phones'**
  String get permPhoneBuy;

  /// No description provided for @permPhoneBuyHelp.
  ///
  /// In en, this message translates to:
  /// **'Buy a second-hand phone from a customer.'**
  String get permPhoneBuyHelp;

  /// No description provided for @permPhonePrice.
  ///
  /// In en, this message translates to:
  /// **'Set a phone\'s selling price'**
  String get permPhonePrice;

  /// No description provided for @permPhonePriceHelp.
  ///
  /// In en, this message translates to:
  /// **'Decide what a second-hand phone sells for.'**
  String get permPhonePriceHelp;

  /// No description provided for @permSellersPay.
  ///
  /// In en, this message translates to:
  /// **'See and pay what sellers are owed'**
  String get permSellersPay;

  /// No description provided for @permSellersPayHelp.
  ///
  /// In en, this message translates to:
  /// **'Owed to sellers, and paying a seller from a phone\'s page.'**
  String get permSellersPayHelp;

  /// No description provided for @permProductEdit.
  ///
  /// In en, this message translates to:
  /// **'Add and edit products'**
  String get permProductEdit;

  /// No description provided for @permProductEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Add a product and change its details.'**
  String get permProductEditHelp;

  /// No description provided for @permStockInCost.
  ///
  /// In en, this message translates to:
  /// **'Stock in with cost'**
  String get permStockInCost;

  /// No description provided for @permStockInCostHelp.
  ///
  /// In en, this message translates to:
  /// **'Add stock with what it cost and what was paid to the supplier.'**
  String get permStockInCostHelp;

  /// No description provided for @permSuppliersHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Suppliers: what was bought and what is owed to them.'**
  String get permSuppliersHelp;

  /// No description provided for @permDeleteRecords.
  ///
  /// In en, this message translates to:
  /// **'Delete or hide products and customers'**
  String get permDeleteRecords;

  /// No description provided for @permDeleteRecordsHelp.
  ///
  /// In en, this message translates to:
  /// **'Take a product or a customer off the lists.'**
  String get permDeleteRecordsHelp;

  /// No description provided for @permImportContactsHelp.
  ///
  /// In en, this message translates to:
  /// **'Bring customers in from the phone\'s contacts.'**
  String get permImportContactsHelp;

  /// No description provided for @permSeeCosts.
  ///
  /// In en, this message translates to:
  /// **'See cost and profit'**
  String get permSeeCosts;

  /// No description provided for @permSeeCostsHelp.
  ///
  /// In en, this message translates to:
  /// **'Show what the shop paid and what it makes.'**
  String get permSeeCostsHelp;

  /// No description provided for @permExpenseAdd.
  ///
  /// In en, this message translates to:
  /// **'Add expenses'**
  String get permExpenseAdd;

  /// No description provided for @permExpenseAddHelp.
  ///
  /// In en, this message translates to:
  /// **'Write down money spent.'**
  String get permExpenseAddHelp;

  /// No description provided for @permExpenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Change or delete expenses'**
  String get permExpenseEdit;

  /// No description provided for @permExpenseEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Change or delete an expense after it is saved.'**
  String get permExpenseEditHelp;

  /// No description provided for @permOutsideLabourHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Outside labour and pay outside workers.'**
  String get permOutsideLabourHelp;

  /// No description provided for @permReportsHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Reports: takings, profit and exports.'**
  String get permReportsHelp;

  /// No description provided for @permHomeMoney.
  ///
  /// In en, this message translates to:
  /// **'Money on Home'**
  String get permHomeMoney;

  /// No description provided for @permHomeMoneyHelp.
  ///
  /// In en, this message translates to:
  /// **'Due payments, pending bills and what the shop owes, on Home and in the helper.'**
  String get permHomeMoneyHelp;

  /// No description provided for @permAttendanceAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s attendance'**
  String get permAttendanceAll;

  /// No description provided for @permAttendanceAllHelp.
  ///
  /// In en, this message translates to:
  /// **'See everyone\'s attendance, mark leave and add punches.'**
  String get permAttendanceAllHelp;

  /// No description provided for @permSalary.
  ///
  /// In en, this message translates to:
  /// **'Pay salary'**
  String get permSalary;

  /// No description provided for @permSalaryHelp.
  ///
  /// In en, this message translates to:
  /// **'Set pay, give an advance and pay a month.'**
  String get permSalaryHelp;

  /// No description provided for @permRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings and rewards'**
  String get permRatings;

  /// No description provided for @permRatingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Ratings and pay rating rewards.'**
  String get permRatingsHelp;

  /// No description provided for @permTasksGive.
  ///
  /// In en, this message translates to:
  /// **'Give tasks'**
  String get permTasksGive;

  /// No description provided for @permTasksGiveHelp.
  ///
  /// In en, this message translates to:
  /// **'Write tasks and give them to people.'**
  String get permTasksGiveHelp;

  /// No description provided for @permStaffManage.
  ///
  /// In en, this message translates to:
  /// **'Add or remove people'**
  String get permStaffManage;

  /// No description provided for @permStaffManageHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Staff: invite people, remove them and change their role. Only the owner or an admin makes someone an admin.'**
  String get permStaffManageHelp;

  /// No description provided for @permSettingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Settings: shop details, language, discounts, points, card charge, printer.'**
  String get permSettingsHelp;

  /// No description provided for @permLabelsHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Labels and reprint stickers.'**
  String get permLabelsHelp;

  /// No description provided for @repairReopenLater.
  ///
  /// In en, this message translates to:
  /// **'Repair {numbers} is not open again yet. The app will try again by itself.'**
  String repairReopenLater(String numbers);

  /// No description provided for @repairNotHandedBack.
  ///
  /// In en, this message translates to:
  /// **'Bill saved, but repair {numbers} is not marked handed back. Open the repair to check.'**
  String repairNotHandedBack(String numbers);

  /// No description provided for @changeBackPickWay.
  ///
  /// In en, this message translates to:
  /// **'Tap Cash or UPI for the change'**
  String get changeBackPickWay;

  /// No description provided for @enquiryCameIn.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get enquiryCameIn;

  /// No description provided for @enquiryCameInSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker {number} · tap to open'**
  String enquiryCameInSticker(String number);

  /// No description provided for @enquiryCameInOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open'**
  String get enquiryCameInOpen;

  /// No description provided for @repairImeiIsShopPhone.
  ///
  /// In en, this message translates to:
  /// **'This IMEI is the shop\'s own phone ({phone}). Do not make a customer job: open it in Mobiles and send it to repair from there.'**
  String repairImeiIsShopPhone(String phone);

  /// No description provided for @saleScanRepairFound.
  ///
  /// In en, this message translates to:
  /// **'Repair {number} found. Its checks come next.'**
  String saleScanRepairFound(String number);

  /// No description provided for @supplierPhonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Phones from them, still to pay'**
  String get supplierPhonesTitle;

  /// No description provided for @supplierPhonesPart.
  ///
  /// In en, this message translates to:
  /// **'{amount} of it is for phones'**
  String supplierPhonesPart(String amount);

  /// No description provided for @customersInBook.
  ///
  /// In en, this message translates to:
  /// **'Customers in the book'**
  String get customersInBook;

  /// No description provided for @removeOpenRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs still on them: {count}. Give each one to someone else from the repair page.'**
  String removeOpenRepairs(String count);

  /// No description provided for @rewardSumsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Earned {earned} from ratings. Paid and still to give: –'**
  String rewardSumsUnknown(String earned);

  /// No description provided for @salRewardPaidMonth.
  ///
  /// In en, this message translates to:
  /// **'Rating reward paid this month: {amount}. It is paid apart from the salary above.'**
  String salRewardPaidMonth(String amount);

  /// No description provided for @saleResumed.
  ///
  /// In en, this message translates to:
  /// **'Carried on from an unfinished bill'**
  String get saleResumed;

  /// No description provided for @homeSalesCounts.
  ///
  /// In en, this message translates to:
  /// **'All bills made today, paid or not'**
  String get homeSalesCounts;

  /// No description provided for @reportTakingsCounts.
  ///
  /// In en, this message translates to:
  /// **'Bills made, paid or not. Repairs are in Service revenue.'**
  String get reportTakingsCounts;

  /// No description provided for @cashBookCounts.
  ///
  /// In en, this message translates to:
  /// **'Only money that really came in or went out, on the day it moved'**
  String get cashBookCounts;

  /// No description provided for @pickFinanceCompany.
  ///
  /// In en, this message translates to:
  /// **'Pick the finance company'**
  String get pickFinanceCompany;

  /// No description provided for @shopStillOwes.
  ///
  /// In en, this message translates to:
  /// **'We still owe {name} {amount}'**
  String shopStillOwes(String name, String amount);

  /// No description provided for @shopStillOwesThem.
  ///
  /// In en, this message translates to:
  /// **'We still owe them {amount}'**
  String shopStillOwesThem(String amount);

  /// No description provided for @splitStaysDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} stays due.'**
  String splitStaysDue(String amount);

  /// No description provided for @splitStillToPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still to pay.'**
  String splitStillToPay(String amount);

  /// No description provided for @handOverVisitReadyOne.
  ///
  /// In en, this message translates to:
  /// **'1 more phone from this visit is ready.'**
  String get handOverVisitReadyOne;

  /// No description provided for @handOverVisitReady.
  ///
  /// In en, this message translates to:
  /// **'{count} more phones from this visit are ready.'**
  String handOverVisitReady(String count);

  /// No description provided for @handOverVisitAddIt.
  ///
  /// In en, this message translates to:
  /// **'Add it to the bill'**
  String get handOverVisitAddIt;

  /// No description provided for @handOverVisitAddThem.
  ///
  /// In en, this message translates to:
  /// **'Add them to the bill'**
  String get handOverVisitAddThem;

  /// No description provided for @walletCreditHowCame.
  ///
  /// In en, this message translates to:
  /// **'How did it come in?'**
  String get walletCreditHowCame;

  /// No description provided for @walletCreditFree.
  ///
  /// In en, this message translates to:
  /// **'Free, no money'**
  String get walletCreditFree;

  /// No description provided for @cashSourceWalletIn.
  ///
  /// In en, this message translates to:
  /// **'Paid into wallet'**
  String get cashSourceWalletIn;

  /// No description provided for @repairOtherCustomer.
  ///
  /// In en, this message translates to:
  /// **'This repair is {owner}\'s. Put it on {bill}\'s bill?'**
  String repairOtherCustomer(String owner, String bill);

  /// No description provided for @repairOtherCustomerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, add it'**
  String get repairOtherCustomerYes;

  /// No description provided for @handOverReadyFirst.
  ///
  /// In en, this message translates to:
  /// **'Mark it Ready first, with its price'**
  String get handOverReadyFirst;

  /// No description provided for @othersFine.
  ///
  /// In en, this message translates to:
  /// **'The rest are fine'**
  String get othersFine;

  /// No description provided for @splitAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}. Nothing left to pay the seller.'**
  String splitAllPaid(String amount);

  /// No description provided for @sellerMoreHint.
  ///
  /// In en, this message translates to:
  /// **'Another number, address'**
  String get sellerMoreHint;

  /// No description provided for @lockMayStayEmpty.
  ///
  /// In en, this message translates to:
  /// **'It can stay empty if the seller does not say'**
  String get lockMayStayEmpty;

  /// No description provided for @codeNotTyped.
  ///
  /// In en, this message translates to:
  /// **'Not typed yet'**
  String get codeNotTyped;

  /// No description provided for @idDetailsFix.
  ///
  /// In en, this message translates to:
  /// **'Fix a wrong letter here'**
  String get idDetailsFix;

  /// No description provided for @usualPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Usual way to pay'**
  String get usualPayTitle;

  /// No description provided for @usualPayEachTime.
  ///
  /// In en, this message translates to:
  /// **'Pick each time'**
  String get usualPayEachTime;

  /// No description provided for @lineSetUsualPay.
  ///
  /// In en, this message translates to:
  /// **'Every pay box starts on this'**
  String get lineSetUsualPay;

  /// No description provided for @usualPayNote.
  ///
  /// In en, this message translates to:
  /// **'Anyone can still tap another way. Split and Finance are never picked for you.'**
  String get usualPayNote;

  /// No description provided for @usualPayMore.
  ///
  /// In en, this message translates to:
  /// **'The amount boxes still start empty. Credit card means paid by credit card. Money not paid stays due, as before.'**
  String get usualPayMore;

  /// No description provided for @priceTooLowAskOwner.
  ///
  /// In en, this message translates to:
  /// **'This price is too low. Ask the owner.'**
  String get priceTooLowAskOwner;

  /// No description provided for @imeiScanOneRead.
  ///
  /// In en, this message translates to:
  /// **'IMEI 1 read. Now scan IMEI 2'**
  String get imeiScanOneRead;

  /// No description provided for @photoNext.
  ///
  /// In en, this message translates to:
  /// **'Next photo'**
  String get photoNext;

  /// No description provided for @readAllPoints.
  ///
  /// In en, this message translates to:
  /// **'Read all {count} points'**
  String readAllPoints(int count);

  /// No description provided for @extraIdWhich.
  ///
  /// In en, this message translates to:
  /// **'Which ID?'**
  String get extraIdWhich;

  /// No description provided for @photoAdded.
  ///
  /// In en, this message translates to:
  /// **'photo added'**
  String get photoAdded;

  /// No description provided for @photoMissing.
  ///
  /// In en, this message translates to:
  /// **'no photo yet'**
  String get photoMissing;

  /// No description provided for @faultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} fault found} other{{count} faults found}}'**
  String faultsCount(int count);

  /// No description provided for @gradeMeansA.
  ///
  /// In en, this message translates to:
  /// **'Everything works'**
  String get gradeMeansA;

  /// No description provided for @gradeMeansB.
  ///
  /// In en, this message translates to:
  /// **'1 to 3 things do not work'**
  String get gradeMeansB;

  /// No description provided for @gradeMeansC.
  ///
  /// In en, this message translates to:
  /// **'4 or more do not work, or the screen was changed'**
  String get gradeMeansC;

  /// No description provided for @gradeMeansD.
  ///
  /// In en, this message translates to:
  /// **'Damaged, bent or iCloud locked'**
  String get gradeMeansD;

  /// No description provided for @customerIdLine.
  ///
  /// In en, this message translates to:
  /// **'ID card'**
  String get customerIdLine;

  /// No description provided for @lossWord.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get lossWord;

  /// No description provided for @profitWord.
  ///
  /// In en, this message translates to:
  /// **'profit'**
  String get profitWord;

  /// No description provided for @lastFewThings.
  ///
  /// In en, this message translates to:
  /// **'Last few things'**
  String get lastFewThings;

  /// No description provided for @findOrAddSupplier.
  ///
  /// In en, this message translates to:
  /// **'Find or add a supplier'**
  String get findOrAddSupplier;

  /// No description provided for @imeiCheckDigit.
  ///
  /// In en, this message translates to:
  /// **'The last digit does not match. Check the number.'**
  String get imeiCheckDigit;

  /// No description provided for @exchangeAdd.
  ///
  /// In en, this message translates to:
  /// **'Exchange a phone'**
  String get exchangeAdd;

  /// No description provided for @exchangeNamed.
  ///
  /// In en, this message translates to:
  /// **'Exchange: {phone}'**
  String exchangeNamed(String phone);

  /// No description provided for @exchangeRemove.
  ///
  /// In en, this message translates to:
  /// **'Take the old phone off'**
  String get exchangeRemove;

  /// No description provided for @exchangeCustomerPays.
  ///
  /// In en, this message translates to:
  /// **'Customer pays'**
  String get exchangeCustomerPays;

  /// No description provided for @exchangeExtraHow.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes to the customer. How?'**
  String exchangeExtraHow(String amount);

  /// No description provided for @exchangeTakenOff.
  ///
  /// In en, this message translates to:
  /// **'{phone} is off this bill. It stays in Mobiles, not paid for yet.'**
  String exchangeTakenOff(String phone);

  /// No description provided for @exchangeOffBill.
  ///
  /// In en, this message translates to:
  /// **'Comes off their bill'**
  String get exchangeOffBill;

  /// No description provided for @exchangeWhich.
  ///
  /// In en, this message translates to:
  /// **'Which phone are they giving?'**
  String get exchangeWhich;

  /// No description provided for @exchangeAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another phone'**
  String get exchangeAnother;

  /// No description provided for @exchangeOldPhone.
  ///
  /// In en, this message translates to:
  /// **'Their old phone: {phone}'**
  String exchangeOldPhone(String phone);

  /// No description provided for @exchangeGiveBack.
  ///
  /// In en, this message translates to:
  /// **'Give it back'**
  String get exchangeGiveBack;

  /// No description provided for @exchangeKeep.
  ///
  /// In en, this message translates to:
  /// **'Shop keeps it'**
  String get exchangeKeep;

  /// No description provided for @exchangeKeepOwes.
  ///
  /// In en, this message translates to:
  /// **'The shop then owes them {amount} for it.'**
  String exchangeKeepOwes(String amount);

  /// No description provided for @exchangeBackTakes.
  ///
  /// In en, this message translates to:
  /// **'They give back {amount}.'**
  String exchangeBackTakes(String amount);

  /// No description provided for @exchangePickCancel.
  ///
  /// In en, this message translates to:
  /// **'Pick what happens to the old phone'**
  String get exchangePickCancel;

  /// No description provided for @exchangeWalletShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} could not be taken back from their wallet: they have used it.'**
  String exchangeWalletShort(String amount);

  /// No description provided for @exchangePaidPart.
  ///
  /// In en, this message translates to:
  /// **'Old phone given in exchange'**
  String get exchangePaidPart;

  /// No description provided for @exchangeOpenPhone.
  ///
  /// In en, this message translates to:
  /// **'Open the old phone'**
  String get exchangeOpenPhone;

  /// No description provided for @exchangeStateBack.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get exchangeStateBack;

  /// No description provided for @exchangeReport.
  ///
  /// In en, this message translates to:
  /// **'Paid with old phones'**
  String get exchangeReport;

  /// No description provided for @payNote.
  ///
  /// In en, this message translates to:
  /// **'Payment note'**
  String get payNote;

  /// No description provided for @settingsBuzz.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on every tap'**
  String get settingsBuzz;

  /// No description provided for @settingsBuzzHelp.
  ///
  /// In en, this message translates to:
  /// **'A light buzz when a button is tapped and a firmer one when the next page opens. If nothing is felt, switch on touch vibration in this phone\'s own settings.'**
  String get settingsBuzzHelp;

  /// No description provided for @formMoreSaves.
  ///
  /// In en, this message translates to:
  /// **'Other ways to save'**
  String get formMoreSaves;

  /// No description provided for @formSaveNoPrint.
  ///
  /// In en, this message translates to:
  /// **'Save without printing'**
  String get formSaveNoPrint;

  /// No description provided for @rawBoughtFrom.
  ///
  /// In en, this message translates to:
  /// **'Bought from which supplier?'**
  String get rawBoughtFrom;

  /// No description provided for @rawAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another supplier'**
  String get rawAddAnother;

  /// No description provided for @rawDoneAnother.
  ///
  /// In en, this message translates to:
  /// **'Done, add another'**
  String get rawDoneAnother;

  /// No description provided for @rawPickSupplier.
  ///
  /// In en, this message translates to:
  /// **'Pick the supplier'**
  String get rawPickSupplier;

  /// No description provided for @rawFromHelp.
  ///
  /// In en, this message translates to:
  /// **'This only remembers where the raw material came from and what it cost. It adds nothing to what the shop owes them.'**
  String get rawFromHelp;

  /// No description provided for @supplierRawTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw material for repairs'**
  String get supplierRawTitle;

  /// No description provided for @supplierRawTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String supplierRawTotal(String amount);

  /// No description provided for @supplierRawFailed.
  ///
  /// In en, this message translates to:
  /// **'Older repairs could not be read. Only the ones on this phone are shown.'**
  String get supplierRawFailed;

  /// No description provided for @waStatusLink.
  ///
  /// In en, this message translates to:
  /// **'See its status any time: {link}'**
  String waStatusLink(String link);

  /// No description provided for @afterSaveWhatsAppLink.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp with status link'**
  String get afterSaveWhatsAppLink;

  /// No description provided for @sendStatusLink.
  ///
  /// In en, this message translates to:
  /// **'Send status link'**
  String get sendStatusLink;

  /// No description provided for @statusPageNotUp.
  ///
  /// In en, this message translates to:
  /// **'The status page is not set up yet, so nothing was sent.'**
  String get statusPageNotUp;

  /// No description provided for @statusPageOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet, so the link was not sent. Try again.'**
  String get statusPageOffline;

  /// No description provided for @statusNoWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp number on this repair, so the message was copied.'**
  String get statusNoWhatsApp;

  /// No description provided for @callNumbers.
  ///
  /// In en, this message translates to:
  /// **'Call numbers'**
  String get callNumbers;

  /// No description provided for @lineSetCallNumbers.
  ///
  /// In en, this message translates to:
  /// **'Who the customer calls from the status page'**
  String get lineSetCallNumbers;

  /// No description provided for @callNumbersHelp.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s status page has a Call button. It rings the technician on the repair. For outside labour, when nobody is picked, or when the technician has no number here, it rings the owner.'**
  String get callNumbersHelp;

  /// No description provided for @callOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get callOwner;

  /// No description provided for @callOwnerNone.
  ///
  /// In en, this message translates to:
  /// **'No number: the shop\'s number is called'**
  String get callOwnerNone;

  /// No description provided for @callStaffNone.
  ///
  /// In en, this message translates to:
  /// **'No number: owner is called'**
  String get callStaffNone;

  /// No description provided for @callStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get callStaffTitle;

  /// No description provided for @callNumberOf.
  ///
  /// In en, this message translates to:
  /// **'Number for {name}'**
  String callNumberOf(String name);

  /// No description provided for @callNumberSaved.
  ///
  /// In en, this message translates to:
  /// **'Number saved'**
  String get callNumberSaved;

  /// No description provided for @scanLookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking it up…'**
  String get scanLookingUp;

  /// No description provided for @payMoreThanBill.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the bill. Is the amount right?'**
  String payMoreThanBill(String amount);

  /// No description provided for @thankYouSaleOwed.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping at {shop}! Bill {invoice}: {amount}. Still to pay: {owed}. We are happy to help any time.'**
  String thankYouSaleOwed(
    String shop,
    String invoice,
    String amount,
    String owed,
  );

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goToHome;

  /// No description provided for @partUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo. Take it off from More > Take a part off.'**
  String get partUndoFailed;

  /// No description provided for @repairOnKeptBill.
  ///
  /// In en, this message translates to:
  /// **'On a kept bill, not finished'**
  String get repairOnKeptBill;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @pickHowBack.
  ///
  /// In en, this message translates to:
  /// **'Pick how the money went back'**
  String get pickHowBack;

  /// No description provided for @priceWhy.
  ///
  /// In en, this message translates to:
  /// **'Why the price changed'**
  String get priceWhy;

  /// No description provided for @priceWhyHelp.
  ///
  /// In en, this message translates to:
  /// **'The price is not the estimate you gave. What you write here goes to the customer: in the WhatsApp message and on their repair page. Leave it empty and nothing is said.'**
  String get priceWhyHelp;

  /// No description provided for @waPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'The price changed from ₹{was} to ₹{now}: {why}'**
  String waPriceChanged(String was, String now, String why);

  /// No description provided for @waPhoneCameIn.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is {shop}. You asked for a {asked}. A {phone} has come in, price {price}. Would you like to see it?'**
  String waPhoneCameIn(
    String name,
    String shop,
    String asked,
    String phone,
    String price,
  );

  /// No description provided for @waPhoneCameInNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is {shop}. You asked for a {asked}. A {phone} has come in. Would you like to see it?'**
  String waPhoneCameInNoPrice(
    String name,
    String shop,
    String asked,
    String phone,
  );

  /// No description provided for @moreForJob.
  ///
  /// In en, this message translates to:
  /// **'This job'**
  String get moreForJob;

  /// No description provided for @moreForMoney.
  ///
  /// In en, this message translates to:
  /// **'Money and parts'**
  String get moreForMoney;

  /// No description provided for @moreForPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get moreForPrint;

  /// No description provided for @moreTilePart.
  ///
  /// In en, this message translates to:
  /// **'Use a part'**
  String get moreTilePart;

  /// No description provided for @moreTileSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get moreTileSticker;

  /// No description provided for @periodMonthShort.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonthShort;

  /// No description provided for @periodDatesShort.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get periodDatesShort;

  /// No description provided for @reportShareShort.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get reportShareShort;

  /// No description provided for @reportTabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get reportTabSummary;

  /// No description provided for @reportTabOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get reportTabOwed;

  /// No description provided for @reportOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get reportOwedToYou;

  /// No description provided for @reportYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get reportYouOwe;

  /// No description provided for @reportOpenExpenses.
  ///
  /// In en, this message translates to:
  /// **'Open Expenses'**
  String get reportOpenExpenses;

  /// No description provided for @reportPhonesSoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Second-hand phones sold'**
  String get reportPhonesSoldTitle;

  /// No description provided for @reportCostLabel.
  ///
  /// In en, this message translates to:
  /// **'What they cost'**
  String get reportCostLabel;

  /// No description provided for @attPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff can punch'**
  String get attPlaceTitle;

  /// No description provided for @attPlaceBoth.
  ///
  /// In en, this message translates to:
  /// **'On the shop Wi-Fi, or within {m} m'**
  String attPlaceBoth(String m);

  /// No description provided for @attPlaceWifi.
  ///
  /// In en, this message translates to:
  /// **'On the shop Wi-Fi'**
  String get attPlaceWifi;

  /// No description provided for @attPlaceSpot.
  ///
  /// In en, this message translates to:
  /// **'Within {m} m of the shop'**
  String attPlaceSpot(String m);

  /// No description provided for @attPlaceNone.
  ///
  /// In en, this message translates to:
  /// **'Not yet. Save the shop Wi-Fi or the location.'**
  String get attPlaceNone;

  /// No description provided for @attWifiTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Wi-Fi'**
  String get attWifiTitle;

  /// No description provided for @attWifiHelp.
  ///
  /// In en, this message translates to:
  /// **'A person on the shop Wi-Fi can punch, even where the location is weak inside the shop. The app knows your router, not only its name, so a hotspot with the same name does not work.\n\nIf the shop has two routers, stand near each one and save both.\n\nAndroid tells the app the Wi-Fi only while Location is on, so it must stay on.'**
  String get attWifiHelp;

  /// No description provided for @attWifiUse.
  ///
  /// In en, this message translates to:
  /// **'Use the Wi-Fi I am on now'**
  String get attWifiUse;

  /// No description provided for @attWifiMissing.
  ///
  /// In en, this message translates to:
  /// **'No Wi-Fi saved yet'**
  String get attWifiMissing;

  /// No description provided for @attWifiSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {name}'**
  String attWifiSaved(String name);

  /// No description provided for @attWifiHave.
  ///
  /// In en, this message translates to:
  /// **'{name} is already saved'**
  String attWifiHave(String name);

  /// No description provided for @attWifiRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String attWifiRemove(String name);

  /// No description provided for @attWifiNotRead.
  ///
  /// In en, this message translates to:
  /// **'The Wi-Fi name could not be read. Try again.'**
  String get attWifiNotRead;

  /// No description provided for @attSpotHere.
  ///
  /// In en, this message translates to:
  /// **'I am at the shop now'**
  String get attSpotHere;

  /// No description provided for @attReasonWifi.
  ///
  /// In en, this message translates to:
  /// **'Not on the shop Wi-Fi'**
  String get attReasonWifi;

  /// No description provided for @wifiHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Not on the shop Wi-Fi'**
  String get wifiHelpTitle;

  /// No description provided for @wifiHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Connect this phone to {name}, then punch when you come back.'**
  String wifiHelpBody(String name);

  /// No description provided for @wifiOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Wi-Fi settings'**
  String get wifiOpenSettings;

  /// No description provided for @punchGapPlace.
  ///
  /// In en, this message translates to:
  /// **'The shop Wi-Fi or location is not set'**
  String get punchGapPlace;

  /// No description provided for @attRowLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get attRowLate;

  /// No description provided for @attRowOff.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get attRowOff;

  /// No description provided for @attRowPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get attRowPay;

  /// No description provided for @attWifiNotOn.
  ///
  /// In en, this message translates to:
  /// **'This phone is not on Wi-Fi'**
  String get attWifiNotOn;

  /// No description provided for @attOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get attOpenSettings;

  /// No description provided for @setTileLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get setTileLists;

  /// No description provided for @setTileCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get setTileCustomers;

  /// No description provided for @setTileApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get setTileApp;

  /// No description provided for @setTileListsN.
  ///
  /// In en, this message translates to:
  /// **'{n} lists'**
  String setTileListsN(String n);

  /// No description provided for @setTileWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty: {days}'**
  String setTileWarranty(String days);

  /// No description provided for @setTileCustomersSub.
  ///
  /// In en, this message translates to:
  /// **'Links, calls, answers'**
  String get setTileCustomersSub;

  /// No description provided for @setTileBuild.
  ///
  /// In en, this message translates to:
  /// **'Build {n}'**
  String setTileBuild(String n);

  /// No description provided for @setTileWifi.
  ///
  /// In en, this message translates to:
  /// **'Shop Wi-Fi'**
  String get setTileWifi;

  /// No description provided for @searchTry.
  ///
  /// In en, this message translates to:
  /// **'Try \"{a}\" or \"{b}\"'**
  String searchTry(String a, String b);

  /// No description provided for @searchTrySet1.
  ///
  /// In en, this message translates to:
  /// **'warranty'**
  String get searchTrySet1;

  /// No description provided for @searchTrySet2.
  ///
  /// In en, this message translates to:
  /// **'printer'**
  String get searchTrySet2;

  /// No description provided for @searchTryMore1.
  ///
  /// In en, this message translates to:
  /// **'salary'**
  String get searchTryMore1;

  /// No description provided for @searchTryMore2.
  ///
  /// In en, this message translates to:
  /// **'stock'**
  String get searchTryMore2;

  /// No description provided for @moreGroupMoneyStock.
  ///
  /// In en, this message translates to:
  /// **'Money and stock'**
  String get moreGroupMoneyStock;

  /// No description provided for @moreGroupPeopleWork.
  ///
  /// In en, this message translates to:
  /// **'People and work'**
  String get moreGroupPeopleWork;

  /// No description provided for @moreTileDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} to get'**
  String moreTileDue(String amount);

  /// No description provided for @moreTileDueNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get moreTileDueNone;

  /// No description provided for @moreTileToday.
  ///
  /// In en, this message translates to:
  /// **'Today {amount}'**
  String moreTileToday(String amount);

  /// No description provided for @moreTileSettings.
  ///
  /// In en, this message translates to:
  /// **'Shop, money, printing'**
  String get moreTileSettings;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice announcements'**
  String get voiceTitle;

  /// No description provided for @voiceHear.
  ///
  /// In en, this message translates to:
  /// **'You will hear'**
  String get voiceHear;

  /// No description provided for @voicePlay.
  ///
  /// In en, this message translates to:
  /// **'Play it'**
  String get voicePlay;

  /// No description provided for @voiceNewJobs.
  ///
  /// In en, this message translates to:
  /// **'New jobs'**
  String get voiceNewJobs;

  /// No description provided for @voiceDueReminders.
  ///
  /// In en, this message translates to:
  /// **'Delivery reminders'**
  String get voiceDueReminders;

  /// No description provided for @voiceBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me before'**
  String get voiceBefore;

  /// No description provided for @voiceMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String voiceMinutes(String n);

  /// No description provided for @voiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get voiceSpeed;

  /// No description provided for @voiceSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get voiceSlow;

  /// No description provided for @voiceNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get voiceNormal;

  /// No description provided for @voiceFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get voiceFast;

  /// No description provided for @voiceJob.
  ///
  /// In en, this message translates to:
  /// **'Job {number}'**
  String voiceJob(String number);

  /// No description provided for @voiceNewJob.
  ///
  /// In en, this message translates to:
  /// **'New job {number}'**
  String voiceNewJob(String number);

  /// No description provided for @voiceDueIn.
  ///
  /// In en, this message translates to:
  /// **'Delivery due in {n} minutes'**
  String voiceDueIn(String n);

  /// No description provided for @voiceDueInOne.
  ///
  /// In en, this message translates to:
  /// **'Delivery due in 1 minute'**
  String get voiceDueInOne;

  /// No description provided for @voiceMissing.
  ///
  /// In en, this message translates to:
  /// **'This phone has no {language} voice yet. Get it, then play again.'**
  String voiceMissing(String language);

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone could not say it. Check its voice.'**
  String get voiceFailed;

  /// No description provided for @voiceGet.
  ///
  /// In en, this message translates to:
  /// **'Get the voice'**
  String get voiceGet;

  /// No description provided for @voiceLine.
  ///
  /// In en, this message translates to:
  /// **'This phone says new jobs and jobs soon due aloud.'**
  String get voiceLine;

  /// No description provided for @voiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Only this phone, and only while the app is open on it. Turn the phone\'s sound up. New jobs are repairs somebody else took in or gave to you. Delivery reminders are for your own jobs; for the owner, also jobs given to nobody. It uses the phone\'s own voice, so Tamil or Hindi needs that voice on the phone.'**
  String get voiceHelp;

  /// No description provided for @alarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair alarm'**
  String get alarmTitle;

  /// No description provided for @alarmMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'minutes left'**
  String get alarmMinutesLeft;

  /// No description provided for @alarmHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'hours left'**
  String get alarmHoursLeft;

  /// No description provided for @alarmNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get alarmNow;

  /// No description provided for @alarmNowDue.
  ///
  /// In en, this message translates to:
  /// **'It is due'**
  String get alarmNowDue;

  /// No description provided for @alarmMinutesLate.
  ///
  /// In en, this message translates to:
  /// **'minutes late'**
  String get alarmMinutesLate;

  /// No description provided for @alarmHoursLate.
  ///
  /// In en, this message translates to:
  /// **'hours late'**
  String get alarmHoursLate;

  /// No description provided for @alarmDaysLate.
  ///
  /// In en, this message translates to:
  /// **'days late'**
  String get alarmDaysLate;

  /// No description provided for @alarmJobsLate.
  ///
  /// In en, this message translates to:
  /// **'jobs late'**
  String get alarmJobsLate;

  /// No description provided for @alarmLateCount.
  ///
  /// In en, this message translates to:
  /// **'{n} jobs are late'**
  String alarmLateCount(String n);

  /// No description provided for @alarmJobDue.
  ///
  /// In en, this message translates to:
  /// **'{number} · due {when}'**
  String alarmJobDue(String number, String when);

  /// No description provided for @alarmDueAt.
  ///
  /// In en, this message translates to:
  /// **'{device}: due {time}'**
  String alarmDueAt(String device, String time);

  /// No description provided for @alarmItIsReady.
  ///
  /// In en, this message translates to:
  /// **'It is ready'**
  String get alarmItIsReady;

  /// No description provided for @alarmTenMinutes.
  ///
  /// In en, this message translates to:
  /// **'10 minutes'**
  String get alarmTenMinutes;

  /// No description provided for @alarmCallCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get alarmCallCustomer;

  /// No description provided for @alarmStop.
  ///
  /// In en, this message translates to:
  /// **'Stop the sound'**
  String get alarmStop;

  /// No description provided for @alarmSeeThem.
  ///
  /// In en, this message translates to:
  /// **'See them'**
  String get alarmSeeThem;

  /// No description provided for @alarmAgainSet.
  ///
  /// In en, this message translates to:
  /// **'Rings again in 10 minutes'**
  String get alarmAgainSet;

  /// No description provided for @alarmAgainFail.
  ///
  /// In en, this message translates to:
  /// **'The phone could not set it. Try again.'**
  String get alarmAgainFail;

  /// No description provided for @alarmDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to do for this alarm.'**
  String get alarmDone;

  /// No description provided for @notifFullOn.
  ///
  /// In en, this message translates to:
  /// **'Alarms open full screen on a locked phone'**
  String get notifFullOn;

  /// No description provided for @notifFullOff.
  ///
  /// In en, this message translates to:
  /// **'The phone does not let alarms open full screen'**
  String get notifFullOff;

  /// No description provided for @notifFullButton.
  ///
  /// In en, this message translates to:
  /// **'Allow full screen'**
  String get notifFullButton;

  /// No description provided for @dtlPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{n} photos'**
  String dtlPhotoCount(String n);

  /// No description provided for @dtlImeiCopied.
  ///
  /// In en, this message translates to:
  /// **'IMEI copied'**
  String get dtlImeiCopied;

  /// No description provided for @dtlCopyImei.
  ///
  /// In en, this message translates to:
  /// **'Copy the IMEI'**
  String get dtlCopyImei;

  /// No description provided for @stockKeptLong.
  ///
  /// In en, this message translates to:
  /// **'Kept long'**
  String get stockKeptLong;

  /// No description provided for @afterTitle.
  ///
  /// In en, this message translates to:
  /// **'After saving'**
  String get afterTitle;

  /// No description provided for @afterTabRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get afterTabRepair;

  /// No description provided for @afterTabBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get afterTabBill;

  /// No description provided for @afterTabBought.
  ///
  /// In en, this message translates to:
  /// **'Phone bought'**
  String get afterTabBought;

  /// No description provided for @afterTabBack.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get afterTabBack;

  /// No description provided for @afterAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask me'**
  String get afterAsk;

  /// No description provided for @afterAuto.
  ///
  /// In en, this message translates to:
  /// **'By itself'**
  String get afterAuto;

  /// No description provided for @afterOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get afterOn;

  /// No description provided for @afterLink.
  ///
  /// In en, this message translates to:
  /// **'Status link in the message'**
  String get afterLink;

  /// No description provided for @afterTerms.
  ///
  /// In en, this message translates to:
  /// **'Repair terms in the message'**
  String get afterTerms;

  /// No description provided for @afterLabel.
  ///
  /// In en, this message translates to:
  /// **'Print the label'**
  String get afterLabel;

  /// No description provided for @afterSeller.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp the seller'**
  String get afterSeller;

  /// No description provided for @afterLine.
  ///
  /// In en, this message translates to:
  /// **'What the app does once you save'**
  String get afterLine;

  /// No description provided for @afterHelp.
  ///
  /// In en, this message translates to:
  /// **'Off: no button for it after saving. You can still do it from the page of that repair, bill or phone.\n\nAsk me: a button for it after saving.\n\nBy itself: it starts without a tap. A paper opens the phone\'s print page. WhatsApp opens with the message ready, and you press send: WhatsApp does not let an app send by itself.\n\nA repair given back prints as Given back says. Every other bill prints as Bill says.\n\nThis is for every phone in the shop.'**
  String get afterHelp;

  /// No description provided for @afterPrintPaper.
  ///
  /// In en, this message translates to:
  /// **'Print the declaration?'**
  String get afterPrintPaper;

  /// No description provided for @voiceGettingReady.
  ///
  /// In en, this message translates to:
  /// **'Getting the voice ready…'**
  String get voiceGettingReady;

  /// No description provided for @voicePlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get voicePlaying;

  /// No description provided for @dtlCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy the number'**
  String get dtlCopyNumber;

  /// No description provided for @dtlNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get dtlNumberCopied;

  /// No description provided for @stkTestPrint.
  ///
  /// In en, this message translates to:
  /// **'Test print'**
  String get stkTestPrint;

  /// No description provided for @stkSizeTab.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get stkSizeTab;

  /// No description provided for @taskThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get taskThisWeek;

  /// No description provided for @taskAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get taskAllDone;

  /// No description provided for @supplierBuys.
  ///
  /// In en, this message translates to:
  /// **'Purchases: {n}'**
  String supplierBuys(String n);

  /// No description provided for @customersCountLine.
  ///
  /// In en, this message translates to:
  /// **'{n} in the book'**
  String customersCountLine(String n);

  /// No description provided for @dueOver30.
  ///
  /// In en, this message translates to:
  /// **'Over 30 days'**
  String get dueOver30;

  /// No description provided for @due8to30.
  ///
  /// In en, this message translates to:
  /// **'8 to 30 days'**
  String get due8to30;

  /// No description provided for @dueUpTo7.
  ///
  /// In en, this message translates to:
  /// **'Up to 7 days'**
  String get dueUpTo7;

  /// No description provided for @customersNoName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get customersNoName;

  /// No description provided for @outsidePeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person} other{{n} people}}'**
  String outsidePeopleCount(int n);

  /// No description provided for @enquiriesNotWon.
  ///
  /// In en, this message translates to:
  /// **'Not won {count}'**
  String enquiriesNotWon(String count);

  /// No description provided for @enquiryNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get enquiryNoDate;

  /// No description provided for @staffJobsWord.
  ///
  /// In en, this message translates to:
  /// **'Open repairs'**
  String get staffJobsWord;

  /// No description provided for @staffRewardWord.
  ///
  /// In en, this message translates to:
  /// **'Reward due'**
  String get staffRewardWord;

  /// No description provided for @ratingsSaidTitle.
  ///
  /// In en, this message translates to:
  /// **'What they said'**
  String get ratingsSaidTitle;

  /// No description provided for @labelsPrintedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} printed'**
  String labelsPrintedCount(String count);

  /// No description provided for @labelsPrintedTitle.
  ///
  /// In en, this message translates to:
  /// **'Printed'**
  String get labelsPrintedTitle;

  /// No description provided for @attInShopNow.
  ///
  /// In en, this message translates to:
  /// **'In the shop now'**
  String get attInShopNow;

  /// No description provided for @attCountOf.
  ///
  /// In en, this message translates to:
  /// **'{some} of {all}'**
  String attCountOf(String some, String all);

  /// No description provided for @attPayDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay due this month'**
  String get attPayDueTitle;

  /// No description provided for @attAllPayslips.
  ///
  /// In en, this message translates to:
  /// **'All payslips'**
  String get attAllPayslips;

  /// No description provided for @attStillIn.
  ///
  /// In en, this message translates to:
  /// **'Still in'**
  String get attStillIn;

  /// No description provided for @importPhoneTile.
  ///
  /// In en, this message translates to:
  /// **'Phone contacts'**
  String get importPhoneTile;

  /// No description provided for @importPhoneTileLine.
  ///
  /// In en, this message translates to:
  /// **'Pick from this phone'**
  String get importPhoneTileLine;

  /// No description provided for @importFileTile.
  ///
  /// In en, this message translates to:
  /// **'From a file'**
  String get importFileTile;

  /// No description provided for @importFileTileLine.
  ///
  /// In en, this message translates to:
  /// **'CSV or VCF'**
  String get importFileTileLine;

  /// No description provided for @importOrPasteList.
  ///
  /// In en, this message translates to:
  /// **'Or paste a list'**
  String get importOrPasteList;

  /// No description provided for @setWarEvery.
  ///
  /// In en, this message translates to:
  /// **'on every repair'**
  String get setWarEvery;

  /// No description provided for @setWebOpens.
  ///
  /// In en, this message translates to:
  /// **'Your customers open'**
  String get setWebOpens;

  /// No description provided for @setRulesHead.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get setRulesHead;

  /// No description provided for @setEveryMorning.
  ///
  /// In en, this message translates to:
  /// **'Every morning'**
  String get setEveryMorning;

  /// No description provided for @setTestHead.
  ///
  /// In en, this message translates to:
  /// **'Test it'**
  String get setTestHead;

  /// No description provided for @setCallHave.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} have a number'**
  String setCallHave(String n, String all);

  /// No description provided for @setMemoryLine.
  ///
  /// In en, this message translates to:
  /// **'{ram} RAM · {rom} storage'**
  String setMemoryLine(String ram, String rom);

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get newsTitle;

  /// No description provided for @newsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated · {day}'**
  String newsUpdated(String day);

  /// No description provided for @newsRow.
  ///
  /// In en, this message translates to:
  /// **'See what the last update brought'**
  String get newsRow;

  /// No description provided for @newsSizeT.
  ///
  /// In en, this message translates to:
  /// **'One text size'**
  String get newsSizeT;

  /// No description provided for @newsSizeS.
  ///
  /// In en, this message translates to:
  /// **'The same on every page'**
  String get newsSizeS;

  /// No description provided for @newsPayT.
  ///
  /// In en, this message translates to:
  /// **'Icons on Cash, UPI and Card'**
  String get newsPayT;

  /// No description provided for @newsPayS.
  ///
  /// In en, this message translates to:
  /// **'And on the note below'**
  String get newsPayS;

  /// No description provided for @newsPhotoT.
  ///
  /// In en, this message translates to:
  /// **'Google photos'**
  String get newsPhotoT;

  /// No description provided for @newsPhotoS.
  ///
  /// In en, this message translates to:
  /// **'Your team, not letters'**
  String get newsPhotoS;

  /// No description provided for @newsSetT.
  ///
  /// In en, this message translates to:
  /// **'New Settings pages'**
  String get newsSetT;

  /// No description provided for @newsSetS.
  ///
  /// In en, this message translates to:
  /// **'Easier to read'**
  String get newsSetS;

  /// No description provided for @fitsModels.
  ///
  /// In en, this message translates to:
  /// **'Fits {models}'**
  String fitsModels(String models);

  /// No description provided for @newsFitsT.
  ///
  /// In en, this message translates to:
  /// **'Which phones a product fits'**
  String get newsFitsT;

  /// No description provided for @newsFitsS.
  ///
  /// In en, this message translates to:
  /// **'It is on every product card now, like \"Fits iPhone 13\".'**
  String get newsFitsS;

  /// No description provided for @newsFindT.
  ///
  /// In en, this message translates to:
  /// **'Products are easier to find'**
  String get newsFindT;

  /// No description provided for @newsFindS.
  ///
  /// In en, this message translates to:
  /// **'Type \"sam a12\", \"rlm 5\" or a wrong spelling.'**
  String get newsFindS;

  /// No description provided for @chatOpen.
  ///
  /// In en, this message translates to:
  /// **'Ask or tell me anything'**
  String get chatOpen;

  /// No description provided for @chatHello.
  ///
  /// In en, this message translates to:
  /// **'Tell me what came in, or ask me anything about the shop.'**
  String get chatHello;

  /// No description provided for @chatBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy a phone'**
  String get chatBuy;

  /// No description provided for @chatPhonesToday.
  ///
  /// In en, this message translates to:
  /// **'Mobiles in today'**
  String get chatPhonesToday;

  /// No description provided for @chatRepairsToday.
  ///
  /// In en, this message translates to:
  /// **'Repairs today'**
  String get chatRepairsToday;

  /// No description provided for @chatFind.
  ///
  /// In en, this message translates to:
  /// **'Find a mobile'**
  String get chatFind;

  /// No description provided for @chatHelp.
  ///
  /// In en, this message translates to:
  /// **'Say it as you would to a person: \"Samsung A12 is coming in, 4GB 64GB, black\", \"Redmi Note 12 display broken, 1500\", \"tea 60 cash\". I ask for what is missing, by the same rules as the form, and save it here. To change something, say \"change the IMEI\". Say \"undo\" to take the last answer back, \"cancel\" to stop.\n\nAsk \"how much did we sell today?\", \"who owes money?\", \"how many mobiles in stock?\". Say \"find iPhone 13\" to search, \"open customers\" to go to a page.\n\nNothing is sent to any outside service.'**
  String get chatHelp;

  /// No description provided for @chatNotClear.
  ///
  /// In en, this message translates to:
  /// **'I did not get that.'**
  String get chatNotClear;

  /// No description provided for @chatNotKnown.
  ///
  /// In en, this message translates to:
  /// **'I did not get that. I can do these:'**
  String get chatNotKnown;

  /// No description provided for @chatGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it.'**
  String get chatGotIt;

  /// No description provided for @chatWas.
  ///
  /// In en, this message translates to:
  /// **'was {old}'**
  String chatWas(String old);

  /// No description provided for @chatChange.
  ///
  /// In en, this message translates to:
  /// **'Change {what}'**
  String chatChange(String what);

  /// No description provided for @chatQAny.
  ///
  /// In en, this message translates to:
  /// **'{what}?'**
  String chatQAny(String what);

  /// No description provided for @chatQBrand.
  ///
  /// In en, this message translates to:
  /// **'Which brand is it?'**
  String get chatQBrand;

  /// No description provided for @chatQModel.
  ///
  /// In en, this message translates to:
  /// **'Which model?'**
  String get chatQModel;

  /// No description provided for @chatQRam.
  ///
  /// In en, this message translates to:
  /// **'How much RAM?'**
  String get chatQRam;

  /// No description provided for @chatQRom.
  ///
  /// In en, this message translates to:
  /// **'How much storage?'**
  String get chatQRom;

  /// No description provided for @chatQWorks.
  ///
  /// In en, this message translates to:
  /// **'Does it switch on and work?'**
  String get chatQWorks;

  /// No description provided for @chatQColour.
  ///
  /// In en, this message translates to:
  /// **'What colour?'**
  String get chatQColour;

  /// No description provided for @chatQImei.
  ///
  /// In en, this message translates to:
  /// **'Scan the IMEI, or type it.'**
  String get chatQImei;

  /// No description provided for @chatQSerial.
  ///
  /// In en, this message translates to:
  /// **'Scan the serial number, or type it.'**
  String get chatQSerial;

  /// No description provided for @chatQBattery.
  ///
  /// In en, this message translates to:
  /// **'What is the battery health, in %?'**
  String get chatQBattery;

  /// No description provided for @chatQWarranty.
  ///
  /// In en, this message translates to:
  /// **'How many months of warranty are left?'**
  String get chatQWarranty;

  /// No description provided for @chatQPhotos.
  ///
  /// In en, this message translates to:
  /// **'Now the photos of the mobile. The front is a must.'**
  String get chatQPhotos;

  /// No description provided for @chatQPrice.
  ///
  /// In en, this message translates to:
  /// **'How much are you buying it for?'**
  String get chatQPrice;

  /// No description provided for @chatQPaid.
  ///
  /// In en, this message translates to:
  /// **'How much did you pay now?'**
  String get chatQPaid;

  /// No description provided for @chatQMethod.
  ///
  /// In en, this message translates to:
  /// **'How did you pay?'**
  String get chatQMethod;

  /// No description provided for @chatQSell.
  ///
  /// In en, this message translates to:
  /// **'What will you sell it for?'**
  String get chatQSell;

  /// No description provided for @chatQSellerPhone.
  ///
  /// In en, this message translates to:
  /// **'Who is selling? Their mobile number.'**
  String get chatQSellerPhone;

  /// No description provided for @chatQSellerName.
  ///
  /// In en, this message translates to:
  /// **'What is their name?'**
  String get chatQSellerName;

  /// No description provided for @chatQId.
  ///
  /// In en, this message translates to:
  /// **'What is their ID number?'**
  String get chatQId;

  /// No description provided for @chatQSellerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the seller.'**
  String get chatQSellerPhoto;

  /// No description provided for @chatQIdPhotos.
  ///
  /// In en, this message translates to:
  /// **'Now their ID card, both sides.'**
  String get chatQIdPhotos;

  /// No description provided for @chatQBench.
  ///
  /// In en, this message translates to:
  /// **'Shall I send it to Repairs too?'**
  String get chatQBench;

  /// No description provided for @chatSoldFor.
  ///
  /// In en, this message translates to:
  /// **'One like it sold for {amount}.'**
  String chatSoldFor(String amount);

  /// No description provided for @chatPaidAll.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get chatPaidAll;

  /// No description provided for @chatPaidNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get chatPaidNone;

  /// No description provided for @chatMean.
  ///
  /// In en, this message translates to:
  /// **'Did you mean {value}?'**
  String chatMean(String value);

  /// No description provided for @chatMeanAs.
  ///
  /// In en, this message translates to:
  /// **'{value}: is that the {what}?'**
  String chatMeanAs(String value, String what);

  /// No description provided for @chatOdd.
  ///
  /// In en, this message translates to:
  /// **'{value} is not usual for this phone. Is it right?'**
  String chatOdd(String value);

  /// No description provided for @chatLoss.
  ///
  /// In en, this message translates to:
  /// **'{value} is not more than what you pay for it. Is it right?'**
  String chatLoss(String value);

  /// No description provided for @chatSamePerson.
  ///
  /// In en, this message translates to:
  /// **'Is this {name}? They are in your customers.'**
  String chatSamePerson(String name);

  /// No description provided for @chatSamePhone.
  ///
  /// In en, this message translates to:
  /// **'This phone was here before. Use what you wrote then?'**
  String get chatSamePhone;

  /// No description provided for @chatBadSize.
  ///
  /// In en, this message translates to:
  /// **'No phone has that size. Which one is it?'**
  String get chatBadSize;

  /// No description provided for @chatBadPrice.
  ///
  /// In en, this message translates to:
  /// **'The price must be more than 0.'**
  String get chatBadPrice;

  /// No description provided for @chatPaidOver.
  ///
  /// In en, this message translates to:
  /// **'That is more than the price.'**
  String get chatPaidOver;

  /// No description provided for @chatBadImei.
  ///
  /// In en, this message translates to:
  /// **'That IMEI is not right. Scan it, or type it again.'**
  String get chatBadImei;

  /// No description provided for @chatStillHere.
  ///
  /// In en, this message translates to:
  /// **'That phone is in your stock now. Check the IMEI.'**
  String get chatStillHere;

  /// No description provided for @chatSameNumber.
  ///
  /// In en, this message translates to:
  /// **'That number is already in. Give the other one.'**
  String get chatSameNumber;

  /// No description provided for @chatReady.
  ///
  /// In en, this message translates to:
  /// **'That is everything. Check it, then sign and save.'**
  String get chatReady;

  /// No description provided for @chatOpenForm.
  ///
  /// In en, this message translates to:
  /// **'Sign and save'**
  String get chatOpenForm;

  /// No description provided for @chatSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {phone}.'**
  String chatSaved(String phone);

  /// No description provided for @chatPhotosDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get chatPhotosDone;

  /// No description provided for @chatMonths.
  ///
  /// In en, this message translates to:
  /// **'{n} months'**
  String chatMonths(String n);

  /// No description provided for @chatPhotosN.
  ///
  /// In en, this message translates to:
  /// **'{n} taken'**
  String chatPhotosN(String n);

  /// No description provided for @chatPhonesIn.
  ///
  /// In en, this message translates to:
  /// **'Mobiles in today: {n}.'**
  String chatPhonesIn(String n);

  /// No description provided for @chatPhonesInY.
  ///
  /// In en, this message translates to:
  /// **'Mobiles in yesterday: {n}.'**
  String chatPhonesInY(String n);

  /// No description provided for @chatPhonesSold.
  ///
  /// In en, this message translates to:
  /// **'Mobiles sold today: {n}.'**
  String chatPhonesSold(String n);

  /// No description provided for @chatPhonesSoldY.
  ///
  /// In en, this message translates to:
  /// **'Mobiles sold yesterday: {n}.'**
  String chatPhonesSoldY(String n);

  /// No description provided for @chatPaidSum.
  ///
  /// In en, this message translates to:
  /// **'They cost {amount}.'**
  String chatPaidSum(String amount);

  /// No description provided for @chatRepairsY.
  ///
  /// In en, this message translates to:
  /// **'Repairs yesterday'**
  String get chatRepairsY;

  /// No description provided for @chatCameIn.
  ///
  /// In en, this message translates to:
  /// **'came in'**
  String get chatCameIn;

  /// No description provided for @chatReadyNow.
  ///
  /// In en, this message translates to:
  /// **'ready now'**
  String get chatReadyNow;

  /// No description provided for @chatHandedOver.
  ///
  /// In en, this message translates to:
  /// **'handed over'**
  String get chatHandedOver;

  /// No description provided for @chatFrom.
  ///
  /// In en, this message translates to:
  /// **'from {name}'**
  String chatFrom(String name);

  /// No description provided for @chatOpenMobiles.
  ///
  /// In en, this message translates to:
  /// **'Open Mobiles'**
  String get chatOpenMobiles;

  /// No description provided for @chatOpenRepairs.
  ///
  /// In en, this message translates to:
  /// **'Open Repairs'**
  String get chatOpenRepairs;

  /// No description provided for @chatOpenSearch.
  ///
  /// In en, this message translates to:
  /// **'See all in Search'**
  String get chatOpenSearch;

  /// No description provided for @chatFindWhat.
  ///
  /// In en, this message translates to:
  /// **'What shall I look for?'**
  String get chatFindWhat;

  /// No description provided for @chatFound.
  ///
  /// In en, this message translates to:
  /// **'{n} found for \"{what}\".'**
  String chatFound(String n, String what);

  /// No description provided for @chatFoundNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing here for \"{what}\".'**
  String chatFoundNone(String what);

  /// No description provided for @chatBuyThis.
  ///
  /// In en, this message translates to:
  /// **'Buy one: {what}'**
  String chatBuyThis(String what);

  /// No description provided for @chatIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card'**
  String get chatIdCard;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get chatTitle;

  /// No description provided for @chatWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get chatWarranty;

  /// No description provided for @newsChatT.
  ///
  /// In en, this message translates to:
  /// **'Buy, repair and expenses by chat'**
  String get newsChatT;

  /// No description provided for @newsChatS.
  ///
  /// In en, this message translates to:
  /// **'The assistant asks what the form needs, and saves it for you. Open it from the round green button.'**
  String get newsChatS;

  /// No description provided for @tourChatT.
  ///
  /// In en, this message translates to:
  /// **'Talk to the assistant'**
  String get tourChatT;

  /// No description provided for @tourChatB.
  ///
  /// In en, this message translates to:
  /// **'Tell it what came in and it fills the form, or ask it to find something.'**
  String get tourChatB;

  /// No description provided for @chatRepair.
  ///
  /// In en, this message translates to:
  /// **'Take in a repair'**
  String get chatRepair;

  /// No description provided for @chatExpense.
  ///
  /// In en, this message translates to:
  /// **'Write an expense'**
  String get chatExpense;

  /// No description provided for @chatMoneyToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get chatMoneyToday;

  /// No description provided for @chatWhoOwes.
  ///
  /// In en, this message translates to:
  /// **'Who owes money'**
  String get chatWhoOwes;

  /// No description provided for @chatStockNow.
  ///
  /// In en, this message translates to:
  /// **'Mobiles in stock'**
  String get chatStockNow;

  /// No description provided for @chatReadyList.
  ///
  /// In en, this message translates to:
  /// **'Ready to give back'**
  String get chatReadyList;

  /// No description provided for @chatWorkLeft.
  ///
  /// In en, this message translates to:
  /// **'Repairs not finished'**
  String get chatWorkLeft;

  /// No description provided for @chatQIssues.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with it?'**
  String get chatQIssues;

  /// No description provided for @chatQLock.
  ///
  /// In en, this message translates to:
  /// **'Is there a PIN or a password? Type it.'**
  String get chatQLock;

  /// No description provided for @chatQOnePhoto.
  ///
  /// In en, this message translates to:
  /// **'Now a photo of the mobile. One is a must.'**
  String get chatQOnePhoto;

  /// No description provided for @chatQEstimate.
  ///
  /// In en, this message translates to:
  /// **'What price did you tell the customer?'**
  String get chatQEstimate;

  /// No description provided for @chatUsual.
  ///
  /// In en, this message translates to:
  /// **'Last time it was {amount}.'**
  String chatUsual(String amount);

  /// No description provided for @chatQAdvance.
  ///
  /// In en, this message translates to:
  /// **'Did they pay an advance? How much?'**
  String get chatQAdvance;

  /// No description provided for @chatQAdvanceHow.
  ///
  /// In en, this message translates to:
  /// **'How did they pay it?'**
  String get chatQAdvanceHow;

  /// No description provided for @chatQCard.
  ///
  /// In en, this message translates to:
  /// **'Debit card or credit card?'**
  String get chatQCard;

  /// No description provided for @chatQReady.
  ///
  /// In en, this message translates to:
  /// **'When will it be ready?'**
  String get chatQReady;

  /// No description provided for @chatQCustomer.
  ///
  /// In en, this message translates to:
  /// **'What is the customer\'s mobile number?'**
  String get chatQCustomer;

  /// No description provided for @chatQCustomerName.
  ///
  /// In en, this message translates to:
  /// **'What is the customer\'s name?'**
  String get chatQCustomerName;

  /// No description provided for @chatQAmount.
  ///
  /// In en, this message translates to:
  /// **'How much was it?'**
  String get chatQAmount;

  /// No description provided for @chatQWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get chatQWhatFor;

  /// No description provided for @chatQNote.
  ///
  /// In en, this message translates to:
  /// **'Any note to keep with it?'**
  String get chatQNote;

  /// No description provided for @chatQIdNow.
  ///
  /// In en, this message translates to:
  /// **'Now the seller\'s ID: type the number, or take photos of both sides.'**
  String get chatQIdNow;

  /// No description provided for @chatIdPhotosPick.
  ///
  /// In en, this message translates to:
  /// **'Photos of the ID'**
  String get chatIdPhotosPick;

  /// No description provided for @chatNoId.
  ///
  /// In en, this message translates to:
  /// **'Seller has no ID'**
  String get chatNoId;

  /// No description provided for @chatUnread.
  ///
  /// In en, this message translates to:
  /// **'It can\'t be read'**
  String get chatUnread;

  /// No description provided for @chatNoLock.
  ///
  /// In en, this message translates to:
  /// **'No lock'**
  String get chatNoLock;

  /// No description provided for @chatNoAdvance.
  ///
  /// In en, this message translates to:
  /// **'No advance'**
  String get chatNoAdvance;

  /// No description provided for @chatQSign.
  ///
  /// In en, this message translates to:
  /// **'Last, read this to the seller and let them sign.'**
  String get chatQSign;

  /// No description provided for @chatNeedFront.
  ///
  /// In en, this message translates to:
  /// **'The front photo is a must. Take it to go on.'**
  String get chatNeedFront;

  /// No description provided for @chatNeedBoth.
  ///
  /// In en, this message translates to:
  /// **'Both sides of the ID are needed.'**
  String get chatNeedBoth;

  /// No description provided for @chatNeedPhoto.
  ///
  /// In en, this message translates to:
  /// **'One photo is a must. Take it to go on.'**
  String get chatNeedPhoto;

  /// No description provided for @chatMust.
  ///
  /// In en, this message translates to:
  /// **'This one is a must.'**
  String get chatMust;

  /// No description provided for @chatCheckSave.
  ///
  /// In en, this message translates to:
  /// **'That is everything. Check it and save.'**
  String get chatCheckSave;

  /// No description provided for @chatSoFar.
  ///
  /// In en, this message translates to:
  /// **'This is what I have so far.'**
  String get chatSoFar;

  /// No description provided for @chatSeeForm.
  ///
  /// In en, this message translates to:
  /// **'Open the form'**
  String get chatSeeForm;

  /// No description provided for @chatStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. It is kept in your drafts.'**
  String get chatStopped;

  /// No description provided for @chatThanks.
  ///
  /// In en, this message translates to:
  /// **'Happy to help. What next?'**
  String get chatThanks;

  /// No description provided for @chatWhich.
  ///
  /// In en, this message translates to:
  /// **'Are you buying it, or is it for repair?'**
  String get chatWhich;

  /// No description provided for @chatOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening {page}.'**
  String chatOpening(String page);

  /// No description provided for @chatLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned: {short} means {full}.'**
  String chatLearned(String short, String full);

  /// No description provided for @chatPhonesInR.
  ///
  /// In en, this message translates to:
  /// **'Mobiles in, {when}: {n}.'**
  String chatPhonesInR(String when, String n);

  /// No description provided for @chatPhonesSoldR.
  ///
  /// In en, this message translates to:
  /// **'Mobiles sold, {when}: {n}.'**
  String chatPhonesSoldR(String when, String n);

  /// No description provided for @chatRepairsR.
  ///
  /// In en, this message translates to:
  /// **'Repairs, {when}'**
  String chatRepairsR(String when);

  /// No description provided for @chatWhenToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get chatWhenToday;

  /// No description provided for @chatWhenYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get chatWhenYesterday;

  /// No description provided for @chatWhenWeek.
  ///
  /// In en, this message translates to:
  /// **'last 7 days'**
  String get chatWhenWeek;

  /// No description provided for @chatWhenMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get chatWhenMonth;

  /// No description provided for @chatSalesR.
  ///
  /// In en, this message translates to:
  /// **'Sales, {when}: {amount}.'**
  String chatSalesR(String when, String amount);

  /// No description provided for @chatProfitR.
  ///
  /// In en, this message translates to:
  /// **'Profit, {when}: {amount}.'**
  String chatProfitR(String when, String amount);

  /// No description provided for @chatMoneyCame.
  ///
  /// In en, this message translates to:
  /// **'Money that came in'**
  String get chatMoneyCame;

  /// No description provided for @chatMoneyWent.
  ///
  /// In en, this message translates to:
  /// **'Money that went out'**
  String get chatMoneyWent;

  /// No description provided for @chatOpenReports.
  ///
  /// In en, this message translates to:
  /// **'Open Reports'**
  String get chatOpenReports;

  /// No description provided for @chatOpenDues.
  ///
  /// In en, this message translates to:
  /// **'Open Due payments'**
  String get chatOpenDues;

  /// No description provided for @chatOwing.
  ///
  /// In en, this message translates to:
  /// **'{n} people owe {amount} in all.'**
  String chatOwing(String n, String amount);

  /// No description provided for @chatOwesNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes the shop money.'**
  String get chatOwesNone;

  /// No description provided for @chatOwesThey.
  ///
  /// In en, this message translates to:
  /// **'{name} owes {amount}.'**
  String chatOwesThey(String name, String amount);

  /// No description provided for @chatOwesNot.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed by \"{name}\".'**
  String chatOwesNot(String name);

  /// No description provided for @chatStockN.
  ///
  /// In en, this message translates to:
  /// **'Mobiles in stock: {n}.'**
  String chatStockN(String n);

  /// No description provided for @chatReadyN.
  ///
  /// In en, this message translates to:
  /// **'Ready to give back: {n}.'**
  String chatReadyN(String n);

  /// No description provided for @chatWorkN.
  ///
  /// In en, this message translates to:
  /// **'Repairs not finished: {n}.'**
  String chatWorkN(String n);

  /// No description provided for @chatSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get chatSetTitle;

  /// No description provided for @chatSetLine.
  ///
  /// In en, this message translates to:
  /// **'Its quick buttons, your own short words and its voice.'**
  String get chatSetLine;

  /// No description provided for @chatSetHelp.
  ///
  /// In en, this message translates to:
  /// **'The quick buttons and the voice are for this phone only. The short words are for the whole shop: write \"sam\" for Samsung and the assistant reads it so everywhere. You can also teach it in the chat: say \"sam means Samsung\". It speaks with the phone\'s own voice.'**
  String get chatSetHelp;

  /// No description provided for @chatSetButtons.
  ///
  /// In en, this message translates to:
  /// **'Quick buttons'**
  String get chatSetButtons;

  /// No description provided for @chatSetWords.
  ///
  /// In en, this message translates to:
  /// **'Your short words'**
  String get chatSetWords;

  /// No description provided for @chatSetAddWord.
  ///
  /// In en, this message translates to:
  /// **'Add a short word'**
  String get chatSetAddWord;

  /// No description provided for @chatSetShort.
  ///
  /// In en, this message translates to:
  /// **'Short word'**
  String get chatSetShort;

  /// No description provided for @chatSetFull.
  ///
  /// In en, this message translates to:
  /// **'What it means'**
  String get chatSetFull;

  /// No description provided for @chatSetSpeak.
  ///
  /// In en, this message translates to:
  /// **'Say its answers aloud'**
  String get chatSetSpeak;

  /// No description provided for @chatSpentSaved.
  ///
  /// In en, this message translates to:
  /// **'The expense is saved.'**
  String get chatSpentSaved;

  /// No description provided for @chatReadyBy.
  ///
  /// In en, this message translates to:
  /// **'Ready by'**
  String get chatReadyBy;

  /// No description provided for @chatCustomerPhone.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s number'**
  String get chatCustomerPhone;

  /// No description provided for @chatCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s name'**
  String get chatCustomerName;

  /// No description provided for @chatWhichOne.
  ///
  /// In en, this message translates to:
  /// **'Is it one of these? Or type the number.'**
  String get chatWhichOne;

  /// No description provided for @chatSaveNow.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get chatSaveNow;

  /// No description provided for @chatRememberWord.
  ///
  /// In en, this message translates to:
  /// **'A manager can teach me words. You cannot.'**
  String get chatRememberWord;

  /// No description provided for @earSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get earSpeak;

  /// No description provided for @earListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get earListening;

  /// No description provided for @earThinking.
  ///
  /// In en, this message translates to:
  /// **'Writing it down…'**
  String get earThinking;

  /// No description provided for @earFinish.
  ///
  /// In en, this message translates to:
  /// **'I have finished speaking'**
  String get earFinish;

  /// No description provided for @earNothing.
  ///
  /// In en, this message translates to:
  /// **'I did not hear anything. Tap the microphone and speak close to the phone.'**
  String get earNothing;

  /// No description provided for @earNoMic.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not allowed for this app. Allow it in the phone settings.'**
  String get earNoMic;

  /// No description provided for @earFailed.
  ///
  /// In en, this message translates to:
  /// **'Listening did not work. Try again, or type it.'**
  String get earFailed;

  /// No description provided for @earLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages I can listen in'**
  String get earLanguages;

  /// No description provided for @earHelp.
  ///
  /// In en, this message translates to:
  /// **'Each language is downloaded once and works without internet after that. What you say never leaves this phone.'**
  String get earHelp;

  /// No description provided for @earSize.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB'**
  String earSize(String mb);

  /// No description provided for @earUsed.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB, listening in this'**
  String earUsed(String mb);

  /// No description provided for @earHave.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB, tap to listen in this'**
  String earHave(String mb);

  /// No description provided for @earAsk.
  ///
  /// In en, this message translates to:
  /// **'Download {language}?'**
  String earAsk(String language);

  /// No description provided for @earAskBody.
  ///
  /// In en, this message translates to:
  /// **'It is a big file: {mb} MB. Use Wi-Fi if you can. The first time you speak, it takes a few seconds to start.'**
  String earAskBody(String mb);

  /// No description provided for @earDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get earDownload;

  /// No description provided for @earGoing.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {mb} MB'**
  String earGoing(String percent, String mb);

  /// No description provided for @earRemove.
  ///
  /// In en, this message translates to:
  /// **'Take {language} off this phone?'**
  String earRemove(String language);

  /// No description provided for @earRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It frees {mb} MB. You can download it again.'**
  String earRemoveBody(String mb);

  /// No description provided for @earNoNet.
  ///
  /// In en, this message translates to:
  /// **'The download stopped. Check the internet and tap Download: it goes on from there.'**
  String get earNoNet;

  /// No description provided for @earNoSpace.
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this phone.'**
  String get earNoSpace;

  /// No description provided for @earBroken.
  ///
  /// In en, this message translates to:
  /// **'The file did not arrive whole. Tap Download to get it again.'**
  String get earBroken;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
