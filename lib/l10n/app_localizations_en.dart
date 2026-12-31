// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shop Manager';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navSecondHand => 'Second-Hand';

  @override
  String get navProducts => 'Products';

  @override
  String get navService => 'Service';

  @override
  String get navSales => 'Sales';

  @override
  String get navDuePayments => 'Due Payments';

  @override
  String get navEnquiries => 'Enquiries';

  @override
  String get navScanner => 'Scanner';

  @override
  String get navLabels => 'Labels';

  @override
  String get navSettings => 'Settings';

  @override
  String get navReports => 'Reports';

  @override
  String get navStaff => 'Staff';

  @override
  String get navLogout => 'Logout';

  @override
  String get tabHome => 'Home';

  @override
  String get tabMobiles => 'Mobiles';

  @override
  String get tabScan => 'Scan';

  @override
  String get tabMore => 'More';

  @override
  String get signInSubtitle => 'Sign in to your shop.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get setUpNewShop => 'Create account (new shop or invited staff)';

  @override
  String get forgottenPassword => 'Forgotten password';

  @override
  String get createShopTitle => 'Set up your shop';

  @override
  String get shopName => 'Shop name';

  @override
  String get shopPhone => 'Phone';

  @override
  String get shopAddress => 'Address';

  @override
  String get shopGstin => 'GSTIN';

  @override
  String get createShop => 'Create shop';

  @override
  String get language => 'Language';

  @override
  String get languageHint =>
      'The language this shop works in. Everyone here sees the same one; you can change it later in Settings.';

  @override
  String get languageSaved => 'Language saved';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get overdueServiceOrders => 'Overdue service orders';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dateNextWeek => 'Next week';

  @override
  String dateInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String dateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get navExpenses => 'Expenses';

  @override
  String get expenseAgain => 'Again? One tap fills it in';

  @override
  String get expenseNew => 'Add expense';

  @override
  String get expenseEdit => 'Expense';

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String get expenseDeleteConfirm => 'Delete this expense?';

  @override
  String get expenseOwnerOnly =>
      'Only the owner can change or delete an expense once it is saved.';

  @override
  String get expenseNeedAmount => 'Type how much was paid';

  @override
  String get expenseNeedKind => 'Pick what it was for';

  @override
  String get expenseWhatFor => 'What for';

  @override
  String get expensePaidHow => 'Paid by';

  @override
  String get expenseDay => 'Day';

  @override
  String get expenseNote => 'Note';

  @override
  String get expenseNoteHint => 'e.g. A54 display from the supplier';

  @override
  String get expenseCash => 'Cash';

  @override
  String get expenseKindParts => 'Parts';

  @override
  String get expenseKindTea => 'Tea & food';

  @override
  String get expenseKindRent => 'Rent';

  @override
  String get expenseKindPower => 'Electricity';

  @override
  String get expenseKindSalary => 'Salary';

  @override
  String get expenseKindTransport => 'Transport';

  @override
  String get expenseKindSupplies => 'Shop supplies';

  @override
  String get expenseKindOther => 'Other';

  @override
  String get expensesCouldNotLoad => 'Could not load expenses';

  @override
  String get loadingExpenses => 'Getting the expenses…';

  @override
  String get expensesEmpty => 'No expenses yet';

  @override
  String get expensesEmptyDetail =>
      'Write down what the shop pays for — parts, tea, rent — and the reports show what is left.';

  @override
  String get expenseThisMonth => 'This month';

  @override
  String expenseCashPart(String amount) {
    return '$amount in cash';
  }

  @override
  String get reportMoneyOut => 'Money out';

  @override
  String get reportMoneyOutNone => 'No expenses in this period.';

  @override
  String get reportCashLeft => 'Cash left in the drawer';

  @override
  String get reportCashLeftHint => 'All cash in, less all cash out.';

  @override
  String get reportAfterExpenses => 'Left after money out';

  @override
  String get exportExpenses => 'Expenses, as a spreadsheet (CSV)';

  @override
  String homeSpentToday(String amount) {
    return '$amount spent today';
  }

  @override
  String get loadingShopDetails => 'Getting the shop\'s details…';

  @override
  String get shopDetailsCouldNotLoad => 'Could not open the shop\'s details';

  @override
  String get shopDetailsNoAccount =>
      'This phone is not connected to the shop\'s account. Sign out and sign in again with internet on.';

  @override
  String get shopDetailsNotFound => 'The shop\'s record was not found.';

  @override
  String get handOverCheck => 'Check the phone';

  @override
  String get handOverPay => 'What they pay';

  @override
  String get handOverHowPaid => 'How they paid';

  @override
  String get handOverToCollect => 'To collect now';

  @override
  String get handOverNeedPrice => 'Type what is charged (0 for a free repair)';

  @override
  String handOverChecksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks left',
      one: '1 check left',
    );
    return '$_temp0';
  }

  @override
  String handOverAndCollect(String amount) {
    return 'Hand over · collect $amount';
  }

  @override
  String get handOverButton => 'Hand over the phone';

  @override
  String get handOverCard => 'Before hand-over';

  @override
  String get saveAddAnotherPhone => 'Save & add another phone';

  @override
  String savedAddAnother(String number) {
    return '$number saved — now the next phone';
  }

  @override
  String visitAnotherPhoneFor(String name) {
    return 'Another phone for $name';
  }

  @override
  String visitSameAs(String number) {
    return 'Same visit as $number: one job card and one bill for all';
  }

  @override
  String get visitPhones => 'Phones in this visit';

  @override
  String get visitAddPhone => 'Add another phone';

  @override
  String visitPhoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phones, one job card and one bill',
      one: '1 phone, one job card and one bill',
    );
    return '$_temp0';
  }

  @override
  String get saveBuyAnotherFromSeller =>
      'Save, print label & buy another from this seller';

  @override
  String get buyNextFromSeller => 'now the next phone from this seller';

  @override
  String buyAnotherFrom(String name) {
    return 'Another phone from $name';
  }

  @override
  String get buyAnotherSameSeller =>
      'Seller, ID and signature carried over: one declaration for all';

  @override
  String get boughtTogether => 'Bought together';

  @override
  String boughtTogetherCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phones from this seller, one declaration',
      one: '1 phone from this seller, one declaration',
    );
    return '$_temp0';
  }

  @override
  String get buyAnotherFromSeller => 'Buy another from this seller';

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get alreadyOnBill => 'Already on this bill';

  @override
  String get allOnThisBill => 'All of it is already on this bill';

  @override
  String leftCount(int count) {
    return '$count left';
  }

  @override
  String onShelfCount(int count) {
    return '$count on the shelf';
  }

  @override
  String onlyLeftCount(int count) {
    return 'Only $count left — that is all there is';
  }

  @override
  String get quantityAtLeastOne => 'At least 1';

  @override
  String walletHoldsOnly(String amount) {
    return 'Their wallet holds ₹$amount';
  }

  @override
  String get splitSayHowMuch => 'Say how much came in by each way';

  @override
  String get downPaymentAtCounter => 'Down payment at the counter';

  @override
  String get downPaymentEmptyMeansNone =>
      'Empty means no down payment — the financier pays it all';

  @override
  String get downPaymentPaidBy => 'Down payment paid by';

  @override
  String get changeToGiveBack => 'Change to give back';

  @override
  String draftTotal(String total) {
    return '₹$total · draft, nothing paid yet';
  }

  @override
  String cancelledTotal(String total) {
    return '₹$total · cancelled';
  }

  @override
  String otherMethods(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count others',
      one: '1 other',
    );
    return '$_temp0';
  }

  @override
  String get billCancelledDone => 'Bill cancelled';

  @override
  String get billCancelKept => 'The bill is kept on record as cancelled.';

  @override
  String refundHow(String amount) {
    return '$amount was paid — how did it go back?';
  }

  @override
  String get refundToWallet => 'Leave on their wallet';

  @override
  String get cancelNeedReason => 'Say why — it goes on the record';

  @override
  String advanceWhatHappened(String amount) {
    return 'The $amount advance';
  }

  @override
  String get advanceGivenBack => 'Given back';

  @override
  String get advanceKeptAsFee => 'Kept as the fee';

  @override
  String get returnNeedReason => 'Say why — it goes on the record';

  @override
  String get changeGiveBack => 'Change to give back';

  @override
  String enquiryMarkAs(String status) {
    return 'Mark as $status';
  }

  @override
  String get enquiryMarkAsBody =>
      'The enquiry is closed and leaves the open list. You can open it again.';

  @override
  String get makeABill => 'Make a bill';

  @override
  String get stocktakeTypeCount =>
      'Type what is on the shelf — 0 if it is empty';

  @override
  String get purchaseResumed => 'Carried on from an unfinished purchase';

  @override
  String get startFresh => 'Start fresh';

  @override
  String get discardPurchaseTitle => 'Throw this purchase away?';

  @override
  String get discardPurchaseBody =>
      'Everything typed in all six steps is lost.';

  @override
  String get discardPurchaseYes => 'Throw away';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Today';

  @override
  String get completedBillsOnly => 'Completed bills only';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get newServiceOrder => 'New service order';

  @override
  String get newPurchase => 'New purchase';

  @override
  String get newSale => 'New sale';

  @override
  String get tilePendingOrders => 'Pending Orders';

  @override
  String get tileOverdue => 'Overdue';

  @override
  String get tileDueToday => 'Due Today';

  @override
  String get tileLowStock => 'Low Stock';

  @override
  String get tileDuePayments => 'Due Payments';

  @override
  String get tilePendingBills => 'Pending Bills';

  @override
  String get tileOpenEnquiries => 'Open Enquiries';

  @override
  String get tileCustomers => 'Customers';

  @override
  String get tileNewToday => 'New Today';

  @override
  String get recentOrders => 'Recent orders';

  @override
  String get nothingTakenInYet => 'Nothing taken in yet';

  @override
  String get couldNotBeRead => 'Could not be read';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get signUpSubtitle =>
      'Invited by a shop? Use the email they invited and you join it straight away. Otherwise you set up your shop next.';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String resetLinkSent(String email) {
    return 'Reset link sent to $email';
  }

  @override
  String get customerBookFailed => 'The customer book could not be loaded';

  @override
  String get tryAgain => 'Try again';

  @override
  String get searchNameOrNumber => 'Name or number';

  @override
  String get add => 'Add';

  @override
  String addNamed(String what) {
    return 'Add $what';
  }

  @override
  String get noNameGiven => 'No name given';

  @override
  String get nobodyInBookYet => 'Nobody in the book yet';

  @override
  String noMatchFor(String query) {
    return 'No match for \"$query\"';
  }

  @override
  String noCustomer(String id) {
    return 'No customer $id';
  }

  @override
  String get edit => 'Edit';

  @override
  String get details => 'Details';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get secondNumber => 'Second number';

  @override
  String get name => 'Name';

  @override
  String get address => 'Address';

  @override
  String get notes => 'Notes';

  @override
  String get soldToTheShop => 'Sold to the shop';

  @override
  String get nothingYet => 'Nothing yet.';

  @override
  String wallet(String amount) {
    return 'Wallet ₹$amount';
  }

  @override
  String get addCredit => 'Add credit';

  @override
  String get spend => 'Spend';

  @override
  String get noWalletMoves => 'No wallet moves yet.';

  @override
  String get addCreditToWallet => 'Add credit to the wallet';

  @override
  String get spendFromWallet => 'Spend from the wallet';

  @override
  String get amount => 'Amount';

  @override
  String get whatItIsFor => 'What it is for';

  @override
  String get required => 'Required';

  @override
  String get apply => 'Apply';

  @override
  String walletIsNow(String amount) {
    return 'Wallet is now ₹$amount';
  }

  @override
  String get addACustomer => 'Add a customer';

  @override
  String get discardThisDraft => 'Throw away this draft';

  @override
  String get howTheShopFindsThem => 'How the shop finds them again';

  @override
  String get nameOptionalHelp =>
      'Can stay empty: a number on its own is a customer.';

  @override
  String savedNamed(String what) {
    return 'Saved $what';
  }

  @override
  String noSecondHandRecord(String id) {
    return 'No second-hand record $id.';
  }

  @override
  String get deletedLabelNote =>
      'A label scanned for a record that has since been deleted lands here — the label number is still worth noting down.';

  @override
  String gradeNamed(String grade) {
    return 'Grade $grade';
  }

  @override
  String labelNamed(String number) {
    return 'Label $number';
  }

  @override
  String get device => 'Device';

  @override
  String get money => 'Money';

  @override
  String get repairs => 'Repairs';

  @override
  String get condition => 'Condition';

  @override
  String get seller => 'Seller';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get variant => 'Variant';

  @override
  String get colour => 'Colour';

  @override
  String get imei2 => 'IMEI 2';

  @override
  String get serial => 'Serial';

  @override
  String get paidToSeller => 'Paid to seller';

  @override
  String get otherCosts => 'Other costs';

  @override
  String get totalCost => 'Total cost';

  @override
  String get asking => 'Asking';

  @override
  String get expectedProfit => 'Expected profit';

  @override
  String get realisedProfit => 'Realised profit';

  @override
  String get notSoldYet => 'not sold yet';

  @override
  String get storedGrade => 'Stored grade';

  @override
  String get fromTheChecklist => 'From the checklist';

  @override
  String get answered => 'Answered';

  @override
  String outOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String get setByHand => 'Set by hand';

  @override
  String get criticalFaultsOpen => 'Critical faults open';

  @override
  String get notGraded => 'not graded';

  @override
  String get idProof => 'ID proof';

  @override
  String get notRecorded => 'not recorded';

  @override
  String get signed => 'Signed';

  @override
  String get yes => 'yes';

  @override
  String get no => 'no';

  @override
  String get backOnTheShelf => 'Back on the shelf';

  @override
  String get movedToTheBench => 'Moved to the bench';

  @override
  String get repairFinished => 'Repair finished';

  @override
  String get sendToTheBench => 'Send to the bench';

  @override
  String get markSold => 'Mark sold';

  @override
  String get assignAndPrintLabel => 'Assign and print a label';

  @override
  String get takeInAHandset => 'Take in a handset';

  @override
  String get editPurchase => 'Edit purchase';

  @override
  String get imeiAndSerial => 'IMEI & serial';

  @override
  String get pricing => 'Pricing';

  @override
  String get repairAndRefurb => 'Repair and fix up';

  @override
  String get addARepair => 'Add a repair';

  @override
  String get stillOnTheBench => 'Send to repair';

  @override
  String get stillOnTheBenchHint =>
      'Saves the phone, then asks what is wrong and who fixes it. It becomes a job in Repairs and comes back to stock when the repair is done.';

  @override
  String get conditionAndGrade => 'Condition & grade';

  @override
  String get photos => 'Photos';

  @override
  String get frontView => 'Front view';

  @override
  String photoNumbered(String number) {
    return 'Photo $number';
  }

  @override
  String get addTheFrontView => 'Add the front view';

  @override
  String get addAPhoto => 'Add a photo';

  @override
  String get sellerSigned => 'Seller has signed the declaration';

  @override
  String get sellerSignedHint =>
      'Needed only to print it — a declaration nobody signed looks like proof.';

  @override
  String get saveAndPrint => 'Save & print';

  @override
  String get repairDoneBeforeResale => 'Repair done before resale';

  @override
  String get whatWasDone => 'What was done';

  @override
  String get cost => 'Cost';

  @override
  String get notGradedNothingAnswered => 'Not graded — nothing answered yet';

  @override
  String criticalNamed(String faults) {
    return 'Critical: $faults';
  }

  @override
  String get overrideLabel => 'Override: ';

  @override
  String get criticalCapsGrade => 'Critical — caps the grade';

  @override
  String expectedProfitNamed(String amount) {
    return 'Expected profit ₹$amount';
  }

  @override
  String get stockCouldNotBeLoaded => 'Stock could not be loaded';

  @override
  String get searchStock => 'Model, IMEI or label';

  @override
  String askingTotal(String amount) {
    return 'asking ₹$amount';
  }

  @override
  String nothingInTab(String tab) {
    return 'Nothing in $tab';
  }

  @override
  String get takeAHandsetIn => 'Take a handset in with the + at the bottom.';

  @override
  String get stockSearchCovers =>
      'The search covers brand, model, IMEI, label number and seller.';

  @override
  String get takeIn => 'Take in';

  @override
  String soldMade(String price, String profit) {
    return 'Sold ₹$price · made ₹$profit';
  }

  @override
  String askingCost(String asking, String cost) {
    return 'Asking ₹$asking · cost ₹$cost';
  }

  @override
  String declarationQueued(String what) {
    return 'Saved $what — declaration queued to print';
  }

  @override
  String addedToShopLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new values',
      one: '1 new value',
    );
    return 'Added to the shop lists: $_temp0';
  }

  @override
  String noProduct(String id) {
    return 'No product $id.';
  }

  @override
  String get deletedShelfLabelNote =>
      'A shelf label scanned for a product that has since been deleted lands here — the label number is still worth noting down.';

  @override
  String get outOfStockCannotSell =>
      'Out of stock — this cannot be sold until some comes in.';

  @override
  String atOrBelowReorder(String level) {
    return 'At or below the reorder level of $level';
  }

  @override
  String historyDisagreesStock(String ledger, String count) {
    return 'The history adds up to $ledger, not $count. This record needs looking at.';
  }

  @override
  String get whatItIs => 'What it is';

  @override
  String get category => 'Category';

  @override
  String get notCategorised => 'no category';

  @override
  String get supplier => 'Supplier';

  @override
  String get costPrice => 'Cost price';

  @override
  String get sellingPrice => 'Selling price';

  @override
  String get printedMaximum => 'Printed maximum';

  @override
  String get printedMaximumMrp => 'Printed maximum (MRP)';

  @override
  String get profitPerUnit => 'Profit per unit';

  @override
  String profitPerUnitNamed(String amount) {
    return 'Profit per unit ₹$amount';
  }

  @override
  String get stockAtCost => 'Stock at cost';

  @override
  String get stockAtRetail => 'Stock at retail';

  @override
  String get reordering => 'Order again';

  @override
  String get reorderLevel => 'Reorder level';

  @override
  String get noReorderLevelSet =>
      'not set — this will only ever show as out of stock';

  @override
  String get suggestedOrder => 'Suggested order';

  @override
  String get stockHistory => 'Stock history';

  @override
  String get noStockHistory =>
      'Nothing yet. Record the first delivery and the history will say where the stock came from.';

  @override
  String get receive => 'Receive';

  @override
  String get stockTake => 'Stock-take';

  @override
  String get damaged => 'Damaged';

  @override
  String reprintLabel(String number) {
    return 'Reprint label $number';
  }

  @override
  String nowOnTheShelf(String count) {
    return 'Now $count on the shelf';
  }

  @override
  String savedReceiveStock(String what) {
    return 'Saved $what — receive stock from its page to set the count';
  }

  @override
  String get addAProduct => 'Add a product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get whatTheCounterSearches => 'What the counter searches for';

  @override
  String get variantFits => 'Variant (model it fits, size)';

  @override
  String get whenToReorder => 'When to reorder';

  @override
  String get reorderLevelHelp =>
      'Leave empty for no low-stock alert on this product';

  @override
  String onTheShelfNow(String count) {
    return 'On the shelf now: $count. Stock is changed from the product page, with a reason — never from this form.';
  }

  @override
  String get newProductStartsAtZero =>
      'A new product starts at zero. Its first delivery is recorded from its page, so the history says where the stock came from.';

  @override
  String get photo => 'Photo';

  @override
  String get mainPhoto => 'Main photo';

  @override
  String get addAnother => 'Add another';

  @override
  String get productsCouldNotBeLoaded => 'Products could not be loaded';

  @override
  String get searchProducts => 'Name, brand or SKU';

  @override
  String costRetail(String cost, String retail) {
    return 'cost ₹$cost · retail ₹$retail';
  }

  @override
  String get nothingOnTheListYet =>
      'Nothing on the list yet. Add a product with the button below.';

  @override
  String reorderAt(String level) {
    return 'Reorder at $level';
  }

  @override
  String get noReorderLevel => 'No reorder level set';

  @override
  String get skuHelp => 'The shop\'s own code — not the shop label';

  @override
  String noServiceOrder(String id) {
    return 'No service order $id.';
  }

  @override
  String get deletedJobCardNote =>
      'A job card scanned for an order that has since been deleted lands here — the order number is still worth noting down.';

  @override
  String get customer => 'Customer';

  @override
  String get lock => 'Lock';

  @override
  String get unlockWith => 'Unlock with';

  @override
  String get leftWithIt => 'Left with it';

  @override
  String get nothingValue => 'nothing';

  @override
  String get complaints => 'Complaints';

  @override
  String get estimateQuoted => 'Estimate quoted';

  @override
  String get rawMaterial => 'Raw material';

  @override
  String get outsideLabour => 'Outside labour';

  @override
  String get costs => 'Costs';

  @override
  String get profitAtEstimate => 'Profit at the estimate';

  @override
  String get charged => 'Charged';

  @override
  String get notChargedYet => 'not charged yet';

  @override
  String get profitMade => 'Profit made';

  @override
  String get schedule => 'Schedule';

  @override
  String get cameIn => 'Came in';

  @override
  String get promised => 'Promised';

  @override
  String get handedBack => 'Handed back';

  @override
  String get technician => 'Technician';

  @override
  String get nobodyYet => 'nobody yet';

  @override
  String get notSet => 'not set';

  @override
  String handedBackOn(String date) {
    return 'Handed back on $date. Nothing more is owed on it.';
  }

  @override
  String get status => 'Status';

  @override
  String get completedIsNotHere =>
      'Completed is not here for anyone — a phone goes back by passing the pre-delivery checklist below.';

  @override
  String statusNamed(String status) {
    return 'Status: $status';
  }

  @override
  String get preDeliveryChecklist => 'Pre-delivery checklist';

  @override
  String get noChecklistConfigured =>
      'No checklist is set in Settings, so there is nothing to check before giving the phone back.';

  @override
  String savedJobCard(String what) {
    return 'Saved $what — job card queued to print';
  }

  @override
  String get takeInARepair => 'Take in a repair';

  @override
  String editNamed(String what) {
    return 'Edit $what';
  }

  @override
  String get findsWhoeverBeenHere => 'Finds whoever has been here before';

  @override
  String get patternAs => 'Pattern, as 1-2-3-6-9';

  @override
  String get code => 'Code';

  @override
  String get leftWithTheDevice => 'Left with the device';

  @override
  String get findAnIssue => 'Type to find an issue';

  @override
  String get issuesAndComplaints => 'Issues & complaints';

  @override
  String get whatTheCustomerSaid => 'What the customer said';

  @override
  String get estimateAndSchedule => 'Estimate & schedule';

  @override
  String costsProfitNamed(String costs, String profit) {
    return 'Costs ₹$costs · profit at the estimate ₹$profit';
  }

  @override
  String get deviceCameIn => 'Device came in';

  @override
  String get promisedToCustomer => 'Promised to the customer';

  @override
  String get nobodyOnThatNumber =>
      'Nobody in the book on that number — the order will carry the number and the name typed here.';

  @override
  String get serviceOrdersCouldNotLoad => 'Service orders could not be loaded';

  @override
  String get searchServiceOrders => 'Job no., name, phone or IMEI';

  @override
  String get noComplaintRecorded => 'No complaint recorded';

  @override
  String get notSetTitle => 'Not set';

  @override
  String stockSummary(String count, String cost, String asking) {
    return '$count on hand · cost ₹$cost · asking ₹$asking';
  }

  @override
  String get nothingOutstanding => 'Nothing is owed';

  @override
  String get financedNotCountedHere =>
      'Financed sales are not counted here — those customers owe the shop nothing.';

  @override
  String owedByCustomers(String total, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return '₹$total owed by $_temp0';
  }

  @override
  String get financedNotHere =>
      'Financed sales are not here. The customer owes nothing, and what the finance company pays you is kept separately.';

  @override
  String oldestDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'oldest $_temp0';
  }

  @override
  String billedPaidMethod(String total, String paid, String method) {
    return '₹$total billed · ₹$paid paid · $method';
  }

  @override
  String get openTheCustomer => 'Open the customer';

  @override
  String noSale(String id) {
    return 'No sale $id';
  }

  @override
  String get draftNothingOffShelf => 'Draft — nothing has come off the shelf';

  @override
  String get completedStatus => 'Completed';

  @override
  String get cancelledStatus => 'Cancelled';

  @override
  String get draftStatus => 'Draft';

  @override
  String get doneStatus => 'Done';

  @override
  String get items => 'Items';

  @override
  String get bill => 'Bill';

  @override
  String get gross => 'Gross';

  @override
  String get discount => 'Discount';

  @override
  String get total => 'Total';

  @override
  String get paid => 'Paid';

  @override
  String get fromTheWallet => 'From the wallet';

  @override
  String get customerOwes => 'Customer owes';

  @override
  String get balance => 'Balance';

  @override
  String nothingFinancedThrough(String method) {
    return 'nothing — financed through $method';
  }

  @override
  String get finishThisBill => 'Finish this bill';

  @override
  String collectAmount(Object amount) {
    return 'Collect ₹$amount';
  }

  @override
  String get cancelThisBill => 'Cancel this bill';

  @override
  String get printInvoice => 'Print bill';

  @override
  String invoiceQueued(String number) {
    return 'Bill $number is waiting to print';
  }

  @override
  String collectedStillOwed(String amount, String remaining) {
    return 'Collected ₹$amount — ₹$remaining still owed';
  }

  @override
  String collectedSettled(String amount) {
    return 'Collected ₹$amount. Fully paid';
  }

  @override
  String get cancelledHandsetsBack =>
      'Cancelled. The phones and products are back on the shelf';

  @override
  String get draftCancelled => 'Draft cancelled';

  @override
  String get collectFromCustomer => 'Collect from the customer';

  @override
  String owedPartPaymentsFine(String owed) {
    return '₹$owed owed — part payments are fine';
  }

  @override
  String get collect => 'Collect';

  @override
  String get handsetsGoBack =>
      'The phones and products on this bill go back on the shelf. The bill itself is kept, marked cancelled.';

  @override
  String get nothingToPutBack =>
      'Nothing has come off the shelf, so there is nothing to put back.';

  @override
  String get why => 'Why';

  @override
  String get goesOnTheRecord => 'Goes on the record';

  @override
  String get keepIt => 'Keep it';

  @override
  String get keptAsDraft => 'Kept as a draft — nothing has come off the shelf';

  @override
  String get newSaleTitle => 'New sale';

  @override
  String get editBill => 'Edit bill';

  @override
  String get closeWithoutSaving => 'Close without saving';

  @override
  String get addFromStock => 'Add from stock';

  @override
  String get addALine => 'Add a line';

  @override
  String get method => 'Method';

  @override
  String get paidAtTheCounter => 'Paid at the counter';

  @override
  String get ofWhichFromWallet => 'Also from the wallet';

  @override
  String walletCovers(String balance, String covers) {
    return 'Wallet holds ₹$balance — covers ₹$covers of this bill';
  }

  @override
  String get billSummary => 'Bill summary';

  @override
  String get keepAsDraft => 'Keep as draft';

  @override
  String get completeSale => 'Complete sale';

  @override
  String get nobodyOnThatNumberBill =>
      'Nobody in the book on that number — the bill will carry the number typed here.';

  @override
  String get inStock => 'In stock';

  @override
  String get nothingSellable => 'Nothing sellable in second-hand stock.';

  @override
  String get notSellable => 'Not sellable';

  @override
  String get salesCouldNotBeLoaded => 'Sales could not be loaded';

  @override
  String get searchSales => 'Bill, customer or IMEI';

  @override
  String get drafts => 'Drafts';

  @override
  String get all => 'All';

  @override
  String owedByCustomersShort(String amount) {
    return '₹$amount owed by customers';
  }

  @override
  String get noBillsHereYet => 'No bills here yet';

  @override
  String financedOwesNothing(String total) {
    return '₹$total · financed, customer owes nothing';
  }

  @override
  String keptAsDraftItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Kept as a draft — nothing has come off the shelf ($_temp0)';
  }

  @override
  String billStillOwed(String balance) {
    return ', ₹$balance still owed';
  }

  @override
  String get addAProductLine => 'Add a product';

  @override
  String get payment => 'Payment';

  @override
  String noEnquiry(String id) {
    return 'No enquiry $id';
  }

  @override
  String get whoAsked => 'Who asked';

  @override
  String get takenBy => 'Taken by';

  @override
  String get whatTheyAsked => 'What they asked';

  @override
  String get about => 'About';

  @override
  String get inTheirWords => 'In their words';

  @override
  String get theirBudget => 'Their budget';

  @override
  String get theyDidNotSay => 'they did not say';

  @override
  String get quoted => 'Quoted';

  @override
  String get notQuoted => 'not quoted';

  @override
  String quotedAgainstBudget(String quoted, String budget) {
    return 'Quoted ₹$quoted against a ₹$budget budget.';
  }

  @override
  String get followUp => 'Follow-up';

  @override
  String get askedOn => 'Asked on';

  @override
  String get ringBack => 'Ring back';

  @override
  String get dealtWith => 'Dealt with';

  @override
  String get whatItBecame => 'What it became';

  @override
  String get setAFollowUp => 'Set a follow-up';

  @override
  String get changeTheFollowUp => 'Change the follow-up';

  @override
  String ringBackOn(String date) {
    return 'Ring back on $date';
  }

  @override
  String savedColon(String what) {
    return 'Saved: $what';
  }

  @override
  String get recordAnEnquiry => 'Record an enquiry';

  @override
  String get editEnquiry => 'Edit enquiry';

  @override
  String get pointIsRingingBack =>
      'The point of recording this is ringing them back';

  @override
  String get inTheirWordsHelp =>
      'In their words where you can — this is what makes the record worth keeping';

  @override
  String get brandIfNamed => 'Brand, if they named one';

  @override
  String get modelIfNamed => 'Model, if they named one';

  @override
  String get whatTheyWouldSpend => 'What they said they would spend';

  @override
  String get leaveEmptyIfNotSaid => 'Leave empty if they did not say';

  @override
  String get whatTheyWereQuoted => 'What they were quoted';

  @override
  String get ringThemBackOn => 'Ring them back on';

  @override
  String get notSetWillNotComeUp =>
      'Not set — this will not come up again on its own';

  @override
  String get noFollowUpNeeded => 'No follow-up needed';

  @override
  String get enquiriesCouldNotLoad => 'Enquiries could not be loaded';

  @override
  String get searchEnquiries => 'Name, number or phone';

  @override
  String get record => 'Record';

  @override
  String get noFollowUpSet => 'No follow-up set';

  @override
  String ringBackNamed(String when) {
    return 'Ring back $when';
  }

  @override
  String get cameraNotWired =>
      'Camera scanning is not wired up yet. Type or paste the number — the same rules apply either way.';

  @override
  String get labelNumberOrImei => 'Label number or IMEI';

  @override
  String get labelIsFiveDigits =>
      'A shop label is five digits; an IMEI is fourteen to sixteen';

  @override
  String get lookItUp => 'Look it up';

  @override
  String labelNotInRegistry(String number) {
    return 'Label $number is not in the registry';
  }

  @override
  String get nothingPrintedUnder =>
      'Nothing has been printed under that number. Check the number on the sticker, or look it up in the registry.';

  @override
  String get openTheRegistry => 'Open the registry';

  @override
  String get notANumberShopUses => 'Not a number this shop uses';

  @override
  String get nothingWasScanned => 'Nothing was scanned.';

  @override
  String scannedNeither(String raw) {
    return 'Scanned \"$raw\". Shop labels are five digits and an IMEI is fourteen to sixteen — this is neither, so it is probably a barcode off a retail box.';
  }

  @override
  String get noTitleOnLabel => 'No title on the label';

  @override
  String get changedSincePrinted =>
      'Changed since this sticker was printed — the values above are the current ones.';

  @override
  String get printedByNewerBuild =>
      'This label was printed by a version of the app this one does not understand, so there is nowhere to open. What is shown above is what was printed.';

  @override
  String get recordBehindLabelGone =>
      'The record behind this label is gone. What is shown above is what was printed on it.';

  @override
  String get notInDeviceTable =>
      'Not in the device table — the brand and model will need typing in.';

  @override
  String looksLikeDevice(String device) {
    return 'Looks like a $device. The form opens with that filled in, and stays editable.';
  }

  @override
  String get factoryImeiNotLabel =>
      'That is a factory IMEI, not a shop label — length alone tells them apart.';

  @override
  String get registryCouldNotLoad => 'The label registry could not be loaded';

  @override
  String get oneCounterExplainer =>
      'Numbers come off one counter for the whole shop, so two people assigning at the same moment cannot get the same one. Labels start at 26001.';

  @override
  String get searchLabels => 'Label number or item';

  @override
  String get nothingPrintedYet =>
      'Nothing printed yet. A label is assigned from a record — open a handset or a repair and print one there.';

  @override
  String noLabelMatching(String query) {
    return 'No label matching \"$query\"';
  }

  @override
  String get unreadableKind => 'Cannot read the type';

  @override
  String reprintedTimes(String count) {
    return 'reprinted $count×';
  }

  @override
  String stickerOutOfDate(String fields) {
    return 'Sticker out of date: $fields';
  }

  @override
  String get recordGoneShowingPrinted =>
      'Record gone — showing what was printed';

  @override
  String get openTheRecord => 'Open the record';

  @override
  String labelSentToPrinter(String number) {
    return 'Label $number sent to the printer';
  }

  @override
  String get nothingRegisteredUnder =>
      'No phone has that number. If this is a sticker from the shop, tell the number at the counter.';

  @override
  String get whatThisIs => 'What this is';

  @override
  String get price => 'Price';

  @override
  String get someDetailsChanged =>
      'Some details have changed since this label was printed. What is shown here is current.';

  @override
  String get shownAsRecorded => 'Shown as the shop saved it.';

  @override
  String get askAtTheCounter =>
      'This is what was printed on the label. Please ask at the counter for anything more.';

  @override
  String openNothingClosed(String open) {
    return '$open open · nothing closed yet';
  }

  @override
  String changedSinceStickerFields(String fields) {
    return 'Changed since this sticker was printed: $fields. The values above are the current ones.';
  }

  @override
  String get factoryImeiIntake =>
      'That is a factory IMEI, not a shop label — length alone tells them apart. Did you mean to start an intake?';

  @override
  String figuresAreShort(String areas) {
    return 'These figures are short: $areas could not be read. Do not file this report.';
  }

  @override
  String get activity => 'Activity';

  @override
  String get billsCompleted => 'Bills completed';

  @override
  String get billsCancelled => 'Bills cancelled';

  @override
  String get jobsTakenIn => 'Jobs taken in';

  @override
  String get jobsCompleted => 'Jobs completed';

  @override
  String get handsetsBought => 'Handsets bought';

  @override
  String get handsetsSold => 'Handsets sold';

  @override
  String get customersAdded => 'Customers added';

  @override
  String get howMarginMadeUp => 'How the handset margin is made up';

  @override
  String soldForAmount(String amount) {
    return 'Sold for ₹$amount';
  }

  @override
  String costPurchaseRepairs(String amount) {
    return 'Cost ₹$amount — purchase, repairs and anything else spent';
  }

  @override
  String get nothingHappened => 'Nothing happened in this period.';

  @override
  String fromRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return 'from $_temp0';
  }

  @override
  String get areaSales => 'sales';

  @override
  String get areaServiceOrders => 'service orders';

  @override
  String get areaSecondHandStock => 'second-hand stock';

  @override
  String get areaCustomers => 'customers';

  @override
  String get staffOffline =>
      'Staff cannot be managed while the app is offline — this page reads and writes the shop itself.';

  @override
  String workingHere(String count) {
    return '$count working here';
  }

  @override
  String get invited => 'Invited';

  @override
  String get invite => 'Invite';

  @override
  String get nobodyWaitingToJoin => 'Nobody is waiting to join';

  @override
  String claimedOnFirstSignIn(String role) {
    return '$role · waiting for them to sign in or create an account with this email';
  }

  @override
  String get withdraw => 'Withdraw';

  @override
  String get inviteSomebody => 'Invite somebody';

  @override
  String get claimFirstSignIn => 'They claim it the first time they sign in';

  @override
  String get send => 'Send';

  @override
  String inviteSentTo(String email) {
    return 'Saved. No email is sent. Ask them to open the app with $email: tap \"Create account\" if they are new, or \"Sign in\" if they already have an account. A person who works at another shop can join this one only after leaving that shop.';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleStaff => 'Staff';

  @override
  String get owner => 'Owner';

  @override
  String get you => 'You';

  @override
  String makeRole(String role) {
    return 'Make $role';
  }

  @override
  String get removeFromShop => 'Remove from shop';

  @override
  String get roleChanged => 'Role changed';

  @override
  String removeNamed(String name) {
    return 'Remove $name?';
  }

  @override
  String get loseAccessNow =>
      'They lose access to this shop straight away. Their work stays on the records they made.';

  @override
  String get keep => 'Keep';

  @override
  String get remove => 'Remove';

  @override
  String get removed => 'Removed';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get everythingBelongsToShop =>
      'Everything this app records — stock, customers, sales, repairs — belongs to your shop and is visible only to you and the staff you add.';

  @override
  String get goesOnEveryBill => 'Goes on every bill and job card';

  @override
  String get gstinOptional =>
      'Printed on bills if you have one. Can stay empty.';

  @override
  String get createTheShop => 'Create the shop';

  @override
  String get changeLaterInSettings =>
      'You can change any of this later in Settings, and add staff by their email address.';

  @override
  String get settingsCouldNotLoad => 'Settings could not be loaded';

  @override
  String get listsGrowThemselves => 'These lists grow by themselves';

  @override
  String get listsGrowExplainer =>
      'If you type something new in a form, it is added to the list, so the next person can pick it. Use this page to tidy up: remove what the shop no longer uses, or fix a wrong spelling.';

  @override
  String get emptyWillStartAgain =>
      'Empty. The next value typed into a form will start it off again.';

  @override
  String addToList(String list) {
    return 'Add to $list';
  }

  @override
  String addedValue(String value) {
    return 'Added \"$value\"';
  }

  @override
  String removeValue(String value) {
    return 'Remove \"$value\"?';
  }

  @override
  String get stopsBeingOffered =>
      'It stops being offered in forms. Records that already use it are not changed.';

  @override
  String removedValue(String value) {
    return 'Removed \"$value\"';
  }

  @override
  String get modelsByBrand => 'Models, by brand';

  @override
  String get noBrandsYet => 'No brands yet.';

  @override
  String get noModelsUnderBrand =>
      'None yet. The next model typed in under this brand will land here.';

  @override
  String removedModelFrom(String model, String brand) {
    return 'Removed \"$model\" from $brand';
  }

  @override
  String addModelUnder(String brand) {
    return 'Add a model under $brand';
  }

  @override
  String addedUnderBrand(String value, String brand) {
    return 'Added \"$value\" under $brand';
  }

  @override
  String get checklistHint =>
      'Every item has to be ticked before a repair can be handed back. The order is the order somebody works through the phone.';

  @override
  String get checklistEmpty =>
      'Empty, so there is nothing to verify and any repair can be handed back.';

  @override
  String get signedOut => 'Signed out';

  @override
  String get notFound => 'Not found';

  @override
  String noScreenFor(String uri) {
    return 'No screen for $uri';
  }

  @override
  String get labelTitle => 'Label';

  @override
  String get modelsOfferedHint =>
      'Offered on an intake once a brand is chosen — only that brand\'s models.';

  @override
  String modelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String get checklistEmptyCharged =>
      'Empty, so there is nothing to verify and any repair can be handed back once it has been charged.';

  @override
  String alreadyOnTheList(String value) {
    return '\"$value\" is already on the list';
  }

  @override
  String alreadyUnderBrand(String value, String brand) {
    return '\"$value\" is already under $brand';
  }

  @override
  String get stateInStock => 'In stock';

  @override
  String get stateBeingRepaired => 'Being repaired';

  @override
  String get stateSold => 'Sold';

  @override
  String get tabRepairing => 'Repairing';

  @override
  String get tabToOrder => 'To order';

  @override
  String get tabOutOfStock => 'Out of stock';

  @override
  String get levelLow => 'Low';

  @override
  String get tabOpen => 'Open';

  @override
  String get tabDueToday => 'Due today';

  @override
  String get tabOverdue => 'Overdue';

  @override
  String get statusReceived => 'Received';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusPartsAwaiting => 'Parts awaiting';

  @override
  String get statusAwaitingApproval => 'Awaiting customer approval';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusReturned => 'Returned';

  @override
  String get tabDueTodayLower => 'Due today';

  @override
  String get tabWon => 'Won';

  @override
  String get kindProduct => 'Product';

  @override
  String get kindSecondHand => 'Second-hand handset';

  @override
  String get kindServiceOrder => 'Service order';

  @override
  String get kindSale => 'Sale';

  @override
  String get optionBrands => 'Brands';

  @override
  String get optionSuppliers => 'Suppliers';

  @override
  String get optionColours => 'Colours';

  @override
  String get optionCategories => 'Product categories';

  @override
  String get optionComplaintTypes => 'Complaint types';

  @override
  String get optionAccessories => 'Accessories left with a device';

  @override
  String get optionLockTypes => 'Lock types';

  @override
  String openTheKind(String kind) {
    return 'Open the $kind';
  }

  @override
  String get yourName => 'Your name';

  @override
  String get continueLabel => 'Continue';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get labelPrinter => 'Label printer';

  @override
  String get printServerAddress => 'Print server address';

  @override
  String get saveAddress => 'Save address';

  @override
  String get howMany => 'How many';

  @override
  String get requiredGoesInHistory => 'Required — it goes in the history';

  @override
  String recordedCount(String count) {
    return 'Recorded: $count';
  }

  @override
  String get countedOnShelf => 'Counted on the shelf';

  @override
  String get differenceGoesInHistory => 'The change is saved in the history';

  @override
  String get correctIt => 'Correct it';

  @override
  String get cancelTheBill => 'Cancel the bill';

  @override
  String get onTheShelf => 'On the shelf';

  @override
  String get nothingInNewGoods => 'Nothing in new-goods stock.';

  @override
  String get noneOnTheShelf => 'None on the shelf';

  @override
  String get whatIsBeingCharged => 'What is being charged?';

  @override
  String get finalPrice => 'Final price';

  @override
  String get zeroIsAllowed =>
      'Zero is allowed — a goodwill repair is a decision';

  @override
  String get returnedWithoutRepair => 'Returned without being repaired';

  @override
  String get returnIt => 'Return it';

  @override
  String get whatCameOfIt => 'What came of it';

  @override
  String get whatDidThisBecome => 'What did this become?';

  @override
  String get saleRepairOrNote => 'Sale, repair, or a note';

  @override
  String get markWon => 'Mark won';

  @override
  String get startARepair => 'Start a repair';

  @override
  String get buyThisHandset => 'Buy this handset';

  @override
  String get scanInShop => 'This phone is in your shop';

  @override
  String get scanOpenPhone => 'Open this phone';

  @override
  String get scanHadBefore => 'Your shop had this phone before';

  @override
  String get scanRepairsBefore => 'Repairs on this phone';

  @override
  String get scanNotInShop => 'This phone is not in your shop.';

  @override
  String get scanProductFound => 'This product is in your shop';

  @override
  String get scanOpenProduct => 'Open this product';

  @override
  String get printDeclaration => 'Print declaration';

  @override
  String get whatDidItGoOutAt => 'What did it go out at?';

  @override
  String get soldPrice => 'Sold price';

  @override
  String get whatItIsLine => 'What it is';

  @override
  String get priceLabel => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String get handThePhoneBack => 'Hand the phone back';

  @override
  String get buyThisPhone => 'Buy this phone';

  @override
  String get buyPhoneCloseFirst =>
      'Finish this repair first: hand the phone back, or mark it returned unrepaired, so its bill is settled. Then buy the phone.';

  @override
  String get buyPhoneAlreadyInStock => 'This phone is already in your stock';

  @override
  String boughtFromRepair(String ref) {
    return 'Bought from repair job $ref';
  }

  @override
  String boughtFromRepairFor(String ref, String faults) {
    return 'Bought from repair job $ref. It came in for: $faults';
  }

  @override
  String get returnedUnrepaired => 'Returned unrepaired';

  @override
  String chargingAmount(String amount) {
    return 'Charging ₹$amount';
  }

  @override
  String get returnedToCustomer => 'Returned to the customer';

  @override
  String get helpWhatIsThis => 'What is this?';

  @override
  String get helpGotIt => 'Got it';

  @override
  String get fieldVariant => 'Storage / RAM';

  @override
  String get fieldAskingPrice => 'Selling price';

  @override
  String get fieldSellerName => 'Seller\'s name';

  @override
  String get fieldSellerPhone => 'Seller\'s phone number';

  @override
  String get checkWorks => 'Works';

  @override
  String get checklistTitle => 'Check each part';

  @override
  String get gradeTitle => 'Grade';

  @override
  String get profitTitle => 'Your profit';

  @override
  String get lossTitle => 'You will lose';

  @override
  String get helpStockTabsTitle => 'What the colours mean';

  @override
  String get helpBrand =>
      'The company that made the phone. Example: Samsung, Vivo, Apple. It is written on the back of the phone. Tap a name below to fill it quickly.';

  @override
  String get helpModel =>
      'The phone\'s model name. Example: Galaxy A54, Y21. Find it in Settings > About phone.';

  @override
  String get helpColour =>
      'The colour of the phone\'s back. Example: Black, Blue. Helps find the right phone on the shelf.';

  @override
  String get helpImei =>
      'A 15-digit number that belongs to this phone only. Dial *#06# on the phone to see it. Copy it from the phone, not the box, because the box may belong to a different phone. Police use this number to find stolen phones.';

  @override
  String get helpImei2 =>
      'Phones with two SIM slots have a second IMEI. *#06# shows both. Leave empty if there is only one.';

  @override
  String get helpSerial =>
      'The maker\'s serial number, found in Settings > About phone. Not needed for most phones — fill it if you have it.';

  @override
  String get helpPaid =>
      'The money you gave the person who sold you this phone. Example: 6000. Only numbers, no ₹ sign.';

  @override
  String get helpOtherCost =>
      'Any other money spent on this phone that is not a repair. Example: auto fare to collect it, cleaning, a new cover. Leave empty if none.';

  @override
  String get helpAsking =>
      'The price you want to sell this phone for. The ring at the top shows your profit straight away; red means you lose money at this price. You can leave it empty: the phone then waits for a price and cannot be sold until it has one.';

  @override
  String get helpProfit =>
      'Selling price minus everything spent: what you paid, repairs and other costs. Green means profit, red means loss.';

  @override
  String get helpRepairs =>
      'Work done to make this phone ready to sell, and what it cost. Example: new battery ₹800. It is added to the cost, so the profit stays correct.';

  @override
  String get helpBench =>
      'Turn this on if the phone needs repair before it is sold. You choose the fault, the technician and the day right away. Once the phone is saved it shows in Repairs, and it goes back on the shelf when the repair is done.';

  @override
  String get helpGrade =>
      'A letter for how good the phone is. A: everything works. B: 1 to 3 things do not work. C: 4 or more do not work, or the screen was changed or has white spots. D: damaged, bent or iCloud locked. The app picks it from the checks. Tap a letter to choose it yourself.';

  @override
  String get helpChecklist =>
      'Everything starts as Working. Tap Not working only for what is broken. For questions like \"Display replaced\", tap Yes only if it is true.';

  @override
  String get helpPhotos =>
      'Take photos of the phone. Only the front is needed. The rest help if the phone comes back: they prove what state it was in when you bought it.';

  @override
  String get helpSellerName =>
      'Full name of the person who sold you this phone, as on their ID card.';

  @override
  String get helpSellerPhone =>
      'The seller\'s 10-digit mobile number. Needed if the police ask about this phone later.';

  @override
  String get helpIdProof =>
      'Which ID the seller showed, and its last 4 digits. Example: Aadhaar 4412. This protects the shop if the phone turns out to be stolen.';

  @override
  String get helpSigned =>
      'Turn on after the seller has signed the paper saying the phone is theirs to sell. Needed to print the declaration.';

  @override
  String get helpNotes =>
      'Anything else to remember about this phone. Example: small scratch near the camera, comes with charger.';

  @override
  String get helpSearchStock =>
      'Type anything you know about the phone: brand, model, IMEI number, label number or the seller\'s name. The list shows only phones that match.';

  @override
  String get helpStockTabs =>
      'Green = in the shop. Orange label on a phone = it is being repaired. Kept long = in the shop 30 days or more. Tap a box to see only those phones.';

  @override
  String get chkFrontCamera => 'Front Camera (Clear dust)';

  @override
  String get chkRearCamera => 'Rear Camera (Clear dust)';

  @override
  String get chkFingerprint => 'Fingerprint Sensor';

  @override
  String get chkBatteryHealth => 'Battery Health %';

  @override
  String get newToShopList =>
      'New — it will be added to your shop\'s list when you save';

  @override
  String get pickBrandFirst => 'Choose the brand first to see its models';

  @override
  String exampleHint(String example) {
    return 'e.g. $example';
  }

  @override
  String wizStepOf(String n, String total) {
    return 'Step $n of $total';
  }

  @override
  String get wizPhoto => 'Photo';

  @override
  String get wizPhone => 'Phone';

  @override
  String get wizMoney => 'Money';

  @override
  String get wizPhotoTitle => 'Take a photo of the phone';

  @override
  String get wizPhotoHint =>
      'The front of the phone, screen on, so anyone can see what it looks like.';

  @override
  String get wizPhoneTitle => 'Which phone is it?';

  @override
  String get wizMoneyTitle => 'How much money?';

  @override
  String get wizSellerTitle => 'Who sold it to you?';

  @override
  String get wizNext => 'Next';

  @override
  String get wizBack => 'Back';

  @override
  String get wizMoreDetails => 'Add more details';

  @override
  String get wizHideDetails => 'Hide extra details';

  @override
  String get optionRam => 'RAM';

  @override
  String get optionExpenseKinds => 'Expense types';

  @override
  String get optionRom => 'Storage (ROM)';

  @override
  String get chkDisplayClarity => 'Display Clarity';

  @override
  String get chkWhiteSpots => 'White Spots on Display';

  @override
  String get chkDisplayReplaced => 'Display Replaced';

  @override
  String get chkPhysicalDamage => 'Physical Damage / Bent';

  @override
  String get chkFaceTouchId => 'Face ID / Touch ID';

  @override
  String get chkIcloudLock => 'iCloud Lock Check';

  @override
  String get chkTrueTone => 'True Tone Display';

  @override
  String get chkEarpiece => 'Earpiece Speaker';

  @override
  String get chkLoudspeaker => 'Loudspeaker';

  @override
  String get chkMicrophone => 'Microphone';

  @override
  String get chkMobileData => 'Mobile Data';

  @override
  String get chkBluetooth => 'Bluetooth';

  @override
  String get chkWifi => 'Wi-Fi';

  @override
  String get chkPowerButton => 'Power Button';

  @override
  String get chkVolumeButtons => 'Volume Buttons';

  @override
  String get chkMuteSwitch => 'Mute Switch';

  @override
  String get chkLightningPort => 'Lightning / USB-C Port';

  @override
  String get chkSimSlot => 'SIM Slot';

  @override
  String get chkFlashlight => 'Flashlight';

  @override
  String get chkFaceUnlock => 'Face Unlock';

  @override
  String get chkChargingPort => 'Charging Port';

  @override
  String get chkSimSlot1 => 'SIM Slot 1';

  @override
  String get chkSimSlot2 => 'SIM Slot 2';

  @override
  String get chkSdCardSlot => 'SD Card Slot';

  @override
  String get chkProximitySensor => 'Proximity Sensor';

  @override
  String get catDisplay => 'Display';

  @override
  String get catPhysical => 'Physical';

  @override
  String get catSecurity => 'Security';

  @override
  String get catBattery => 'Battery';

  @override
  String get catCamera => 'Camera';

  @override
  String get catAudio => 'Audio';

  @override
  String get catConnectivity => 'Connectivity';

  @override
  String get catSim => 'SIM & card slots';

  @override
  String get checkNotWorking => 'Not working';

  @override
  String get answerYes => 'Yes';

  @override
  String get answerNo => 'No';

  @override
  String get checksCommon => 'Checks for every phone';

  @override
  String get checksIphone => 'iPhone checks';

  @override
  String get checksAndroid => 'Android checks';

  @override
  String get gradeAuto => 'Worked out from the checks';

  @override
  String get gradeManual => 'Chosen by hand';

  @override
  String faultsFound(String list) {
    return 'Faults: $list';
  }

  @override
  String get noFaults => 'No faults found';

  @override
  String get warrantyExpiry => 'Warranty ends on';

  @override
  String get accessoriesIncluded => 'Accessories included';

  @override
  String get describeWear => 'What wear does it have?';

  @override
  String get describeCondition => 'Describe its condition';

  @override
  String get describeDamage => 'Describe the damage';

  @override
  String get notesFeatures => 'Special features / notes';

  @override
  String get purchaseDate => 'Purchase date';

  @override
  String get fieldSupplier => 'Supplier (if not a walk-in)';

  @override
  String get sellerSearch => 'Search by name or phone';

  @override
  String get sellerCantFind => 'Can\'t find the seller?';

  @override
  String get addNewCustomer => 'Add new customer';

  @override
  String get saveAndSelect => 'Save & select';

  @override
  String get idTypeLabel => 'ID type';

  @override
  String get idTypeShort => 'ID type';

  @override
  String get idLicenceShort => 'License';

  @override
  String get idNumberLabel => 'ID number';

  @override
  String get fieldAltPhone => 'Another phone number';

  @override
  String get changeSeller => 'Change';

  @override
  String get photoSlotFront => 'Front view';

  @override
  String get photoSlotBack => 'Back view';

  @override
  String get photoSlotLeft => 'Left side';

  @override
  String get photoSlotRight => 'Right side';

  @override
  String get photoSlotTopBottom => 'Top / bottom';

  @override
  String get photoSlotExtra => 'Extra';

  @override
  String get idCardFront => 'ID card — front';

  @override
  String get idCardBack => 'ID card — back';

  @override
  String get idCardMore => 'Another photo';

  @override
  String get idCardPhotosTitle => 'ID card photos';

  @override
  String get tapToAddPhoto => 'Tap to add';

  @override
  String get wizCondition => 'Condition';

  @override
  String get wizConditionTitle => 'What condition is it in?';

  @override
  String get wizPhotosTitle => 'Take photos of the phone';

  @override
  String get saveAndPrintLabel => 'Save & print label';

  @override
  String get checklistNeedsBrand =>
      'Choose the brand on the Phone step to see its checks.';

  @override
  String labelPrinted(String number) {
    return 'Saved — label $number sent to the printer';
  }

  @override
  String get helpRam =>
      'How much RAM the phone has. Find it in Settings > About phone. Example: 6GB.';

  @override
  String get helpRom =>
      'How much storage the phone has. Find it in Settings > Storage. Example: 128GB. More storage sells for more.';

  @override
  String get helpPurchaseDate =>
      'The day you bought this phone. Today is already filled in — change it only if you bought it on another day.';

  @override
  String get helpSupplier =>
      'Only if you bought it from a dealer or another shop. Leave it empty when a customer sold it to you.';

  @override
  String get helpSellerSearch =>
      'Type the seller\'s name or phone number. If they have come to the shop before, they appear below — tap to fill everything in.';

  @override
  String get helpAltPhone =>
      'A second number for the seller, in case the first one is switched off.';

  @override
  String get helpIdType =>
      'Which ID the seller showed you — Aadhaar, PAN, driving licence or voter ID.';

  @override
  String get helpIdNumber => 'The number printed on that ID card.';

  @override
  String get helpIdCardPhotos =>
      'Photos of the seller\'s ID card, front and back. They prove who sold the phone if the police ask later.';

  @override
  String get helpGradeDetails =>
      'A few words about the phone\'s state, so the next person knows without checking again.';

  @override
  String get helpSerialApple =>
      'The serial number from Settings > General > About. It is needed for every iPhone.';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navMyTasks => 'My Tasks';

  @override
  String get tasksCouldNotLoad => 'Tasks could not be loaded';

  @override
  String get taskTabToDo => 'To do';

  @override
  String get taskTabDone => 'Done';

  @override
  String get taskFreqDaily => 'Daily';

  @override
  String get taskFreqWeekly => 'Weekly';

  @override
  String get taskFreqMonthly => 'Monthly';

  @override
  String get taskFreqOnce => 'One time';

  @override
  String get taskTabUnassigned => 'Nobody yet';

  @override
  String get taskPriorityLow => 'Low';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String get taskPriorityHigh => 'High';

  @override
  String get taskAdd => 'Add task';

  @override
  String get taskNew => 'New task';

  @override
  String get taskEdit => 'Edit task';

  @override
  String get taskTitleLabel => 'What has to be done';

  @override
  String get taskDescriptionLabel => 'More details';

  @override
  String get taskAssignLabel => 'Who does it';

  @override
  String get taskFrequencyLabel => 'How often';

  @override
  String get taskPriorityLabel => 'How important';

  @override
  String get taskDueLabel => 'Do it by';

  @override
  String get taskPickDate => 'Pick a day';

  @override
  String get taskMarkDone => 'Done';

  @override
  String get taskUndo => 'Undo';

  @override
  String get taskOverdue => 'Late';

  @override
  String taskDueOn(String date) {
    return 'Do it by $date';
  }

  @override
  String get taskNobodySees => 'Given to nobody — staff cannot see it yet';

  @override
  String get taskAllStaff => 'Everyone';

  @override
  String get taskDelete => 'Delete';

  @override
  String get taskDeleteConfirm => 'Delete this task?';

  @override
  String get taskSaved => 'Task saved';

  @override
  String get taskNoTasks => 'No tasks here';

  @override
  String get taskBlockNoTitle => 'Write what has to be done.';

  @override
  String get taskBlockNoDueDate => 'Pick the day this has to be done by.';

  @override
  String get taskBlockAdminOnly => 'Only the shop owner can change tasks.';

  @override
  String get taskBlockNotYours => 'This task belongs to someone else.';

  @override
  String get helpTaskTitle =>
      'Write the job in a few plain words. Example: Clean the display cabinet.';

  @override
  String get helpTaskAssign =>
      'The staff member who must do this job. Only that person sees it on their phone. If you choose nobody, no staff member will see it.';

  @override
  String get helpTaskFrequency =>
      'How often the job comes back. Daily: every morning. Weekly: once a week. Monthly: once a month. One time: do it once and it is done.';

  @override
  String get helpTaskPriority =>
      'High jobs are shown first and in red. Use High only for jobs that cannot wait.';

  @override
  String get helpTaskDue =>
      'The last day to finish this job. After this day it shows as Late.';

  @override
  String stockOnHand(String count) {
    return '$count on hand';
  }

  @override
  String stockSellingFor(String amount) {
    return 'Selling for ₹$amount';
  }

  @override
  String stockPaidFor(String amount) {
    return 'Paid ₹$amount';
  }

  @override
  String addAsNewCustomer(String value) {
    return 'Add \"$value\" as a new customer';
  }

  @override
  String addAsNewBrand(String value) {
    return 'Add \"$value\" as a new brand';
  }

  @override
  String addAsNewModel(String value) {
    return 'Add \"$value\" as a new model';
  }

  @override
  String addAsNewRam(String value) {
    return 'Add \"$value\" as a new RAM size';
  }

  @override
  String addAsNewRom(String value) {
    return 'Add \"$value\" as a new storage size';
  }

  @override
  String addAsNewColour(String value) {
    return 'Add \"$value\" as a new colour';
  }

  @override
  String addAsNewSupplier(String value) {
    return 'Add \"$value\" as a new supplier';
  }

  @override
  String get sellerSearchLabel => 'Seller';

  @override
  String get sellerSearchHint => 'Type a name or phone number';

  @override
  String get noMatchingRecord => 'Nothing matches';

  @override
  String couldNotAddToList(String error) {
    return 'Could not add it to the shop\'s list: $error';
  }

  @override
  String get signatureLabel => 'Seller\'s signature';

  @override
  String get signatureClear => 'Sign again';

  @override
  String get signatureHint => 'Sign here with a finger';

  @override
  String get signatureOnRecord => 'Signed already';

  @override
  String get imeiScanTitle => 'Scan the IMEI';

  @override
  String get imeiScanPoint =>
      'Point the camera at the IMEI barcode: on the box, under the battery, or on the phone\'s screen after dialling *#06#.';

  @override
  String get imeiScanPointPhone =>
      'Phone switches on? Dial *#06# and scan the barcode on its screen. If not, scan the IMEI sticker on the phone.';

  @override
  String noModelsYet(String brand) {
    return 'No $brand models saved yet. Type it once and it is offered here next time.';
  }

  @override
  String get serialScanTitle => 'Scan the serial number';

  @override
  String get serialScanPoint =>
      'Point the camera at the barcode next to \"Serial No.\" on the box or label.';

  @override
  String get serialScanAgain => 'Scan again';

  @override
  String get serialScanNoCamera =>
      'The camera cannot be used. Type the serial number instead.';

  @override
  String get savingNow => 'Saving…';

  @override
  String get emailNeeded => 'Your email is needed';

  @override
  String get passwordNeeded => 'Your password is needed';

  @override
  String get printingNow => 'Printing…';

  @override
  String get loadingData => 'Getting your data…';

  @override
  String get loadingStill => 'Still working on it…';

  @override
  String get loadingAlmost => 'Almost there…';

  @override
  String get loadingSlow => 'Slow internet? Hang on…';

  @override
  String get loadingRepairs => 'Getting your repairs…';

  @override
  String get loadingPhones => 'Getting your phones…';

  @override
  String get loadingBills => 'Getting your bills…';

  @override
  String get loadingCustomers => 'Getting your customers…';

  @override
  String get loadingProducts => 'Getting your products…';

  @override
  String get loadingEnquiries => 'Getting enquiries…';

  @override
  String get loadingTasks => 'Getting tasks…';

  @override
  String get loadingRecord => 'Opening it…';

  @override
  String get loadingStaff => 'Getting your staff…';

  @override
  String get loadingRatings => 'Getting ratings…';

  @override
  String get loadingSearch => 'Searching…';

  @override
  String get loadingPrinters => 'Looking for printers…';

  @override
  String get loadingOlder => 'Getting older bills and jobs…';

  @override
  String get readNumbersButton => 'Read numbers';

  @override
  String get readingNumbers => 'Reading the numbers…';

  @override
  String get readNoImei =>
      'No IMEI found in the photo. Hold the phone closer, keep it sharp, and try again, or type it.';

  @override
  String get readNoSerial =>
      'No serial number found in the photo. Try again closer, or type it.';

  @override
  String readFailed(String reason) {
    return 'The camera could not read it: $reason';
  }

  @override
  String get tourWelcomeTitle => 'Welcome to your shop app';

  @override
  String get tourWelcomeBody =>
      'A one-minute look at each page and what it is for. Tap Next, or Skip any time. You can watch it again from Settings.';

  @override
  String get tourSearchTitle => 'Find anything';

  @override
  String get tourSearchBody =>
      'Type a name, phone number, IMEI, job number or bill number. The scan button reads a label or an IMEI barcode.';

  @override
  String get tourTodayTitle => 'Today\'s money';

  @override
  String get tourTodayBody =>
      'What came in today, split into UPI, cash and card. The eye hides the amounts. Daybook opens today\'s full figures (owner only).';

  @override
  String get tourActionsTitle => 'Start here';

  @override
  String get tourActionsBody =>
      'The four jobs of the counter: a new sale, a new repair, buying a phone, and noting an enquiry.';

  @override
  String get tourQueueTitle => 'Repairs that need you';

  @override
  String get tourQueueBody =>
      'Late, due today and ready jobs. Tap one to see them; call or WhatsApp the customer from the card.';

  @override
  String get tourNavTitle => 'Move around';

  @override
  String get tourNavBody =>
      'Home, Mobiles, Repairs, Sales and More sit here on every page. Settings is inside More.';

  @override
  String get tourStockTitle => 'Phones in stock';

  @override
  String get tourStockBody =>
      'How many phones you hold, what they would sell for, and the profit in them.';

  @override
  String get tourStockTabsTitle => 'In stock and sold';

  @override
  String get tourStockTabsBody =>
      'Tap to switch. Each phone shows its price, profit and how many days it has waited.';

  @override
  String get tourBuyTitle => 'Buying a phone';

  @override
  String get tourBuyBody =>
      'Five short steps: seller, phone, condition, money, photos. The price label prints at the end.';

  @override
  String get tourRepairsTitle => 'Every repair, by where it is';

  @override
  String get tourRepairsBody =>
      'Open, due today, overdue, ready. Open a job to change its status, charge it and hand it back.';

  @override
  String get tourNewRepairTitle => 'Taking in a repair';

  @override
  String get tourNewRepairBody =>
      'Phone number, brand, model and what is wrong. Save & print gives the customer their job card.';

  @override
  String get tourBillsTitle => 'Bills';

  @override
  String get tourBillsBody =>
      'Completed bills, drafts and cancelled ones. A bill can be finished without internet; it completes itself when the connection is back.';

  @override
  String get tourNewBillTitle => 'A new bill';

  @override
  String get tourNewBillBody =>
      'Add phones from stock, accessories or a typed line, take the payment, and share the bill.';

  @override
  String get tourSettingsTitle => 'Settings';

  @override
  String get tourSettingsBody =>
      'Your shop\'s lists, the label printer and the language. This tour is here too, under Help.';

  @override
  String get tourDoneTitle => 'That\'s the tour';

  @override
  String get tourDoneBody =>
      'The (i) buttons inside boxes explain each one. Start with the button you need most.';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourBack => 'Back';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Done';

  @override
  String get tourOfferTitle => 'New here?';

  @override
  String get tourOfferBody =>
      'Take a one-minute tour of the app: what each page is for and where to tap.';

  @override
  String get tourOfferStart => 'Show me around';

  @override
  String get tourOfferLater => 'Not now';

  @override
  String get setGroupHelp => 'Help';

  @override
  String get settingsTour => 'App tour';

  @override
  String get settingsTourSub => 'See how each page works, step by step';

  @override
  String tourStepOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String get tourChRepairTitle => 'Take in a repair';

  @override
  String get tourChRepairBlurb =>
      'Fill a job card, then follow the job until the phone goes back';

  @override
  String get tourRepair1T => 'Repairs, by where they are';

  @override
  String get tourRepair1B =>
      'Open, due today, overdue and ready. Tap a tab to see those jobs. Swipe a job right to call the customer, left to WhatsApp them.';

  @override
  String get tourRepair2T => 'Taking one in';

  @override
  String get tourRepair2B =>
      'This starts a new repair. Watch: the tour fills one in with practice data.';

  @override
  String get tourRepair3T => 'Find the customer';

  @override
  String get tourRepair3B =>
      'Type a name or number. Someone who came before shows up; tap them. A new person: tap Add.';

  @override
  String get tourRepair4T => 'New customer';

  @override
  String get tourRepair4B =>
      'Only a name and a 10 digit number are needed. Address is optional.';

  @override
  String get tourRepair5T => 'Brand';

  @override
  String get tourRepair5B =>
      'Tap it in the row under the box, or type a new one; it joins your list.';

  @override
  String get tourRepair6T => 'Model';

  @override
  String get tourRepair6B =>
      'Once the brand is picked, its models appear in a row. Tap one.';

  @override
  String get tourRepair7T => 'IMEI';

  @override
  String get tourRepair7B =>
      'Off the phone (dial *#06#), not the box. The camera button scans it.';

  @override
  String get tourRepair8T => 'Lock';

  @override
  String get tourRepair8B =>
      'How it is locked, and the code, so the phone can be tested.';

  @override
  String get tourRepair9T => 'What is wrong';

  @override
  String get tourRepair9B =>
      'Tap one or more; typing finds the rest. The job card and the bill are made from these.';

  @override
  String get tourRepair10T => 'Estimate';

  @override
  String get tourRepair10B =>
      'The price you told them. Advance and parts cost go just below.';

  @override
  String get tourRepair11T => 'Promised date';

  @override
  String get tourRepair11B =>
      'When they get it back. Late jobs come up on Home.';

  @override
  String get tourRepair12T => 'Save';

  @override
  String get tourRepair12B =>
      'Save, or Save & print for their job card. A missing box turns red and the cursor goes to it.';

  @override
  String get tourRepair13T => 'A job\'s page';

  @override
  String get tourRepair13B =>
      'Tap a status as the work moves. Mark ready offers to WhatsApp the customer.';

  @override
  String get tourRepair15T => 'Before hand-over';

  @override
  String get tourRepair15B =>
      'How many checks are done. Tap it, or Hand the phone back, to open the hand-over page.';

  @override
  String get tourRepair16T => 'The hand-over';

  @override
  String get tourRepair16B =>
      'Tick each check, confirm the price and how they paid, then one button hands it back. Miss something and it takes you to it.';

  @override
  String get tourRepair14T => 'Charge, parts, hand back';

  @override
  String get tourRepair14B =>
      'Set what is charged, use parts from stock, print, and hand the phone back after the checklist.';

  @override
  String get tourChBuyTitle => 'Buy a phone';

  @override
  String get tourChBuyBlurb => 'Five steps from the seller to the price label';

  @override
  String get tourBuy1T => 'Buying a phone';

  @override
  String get tourBuy1B =>
      'Six short steps. Watch: the tour fills one in with practice data.';

  @override
  String get tourBuy2T => '1 · Seller';

  @override
  String get tourBuy2B =>
      'Search by name or number and tap them, or add someone new. Their ID goes under More details.';

  @override
  String get tourBuy3T => '2 · Phone';

  @override
  String get tourBuy3B =>
      'Brand, model, RAM and storage are a tap each in the rows.';

  @override
  String get tourBuy4T => 'Picked';

  @override
  String get tourBuy4B =>
      'Navy means chosen. A wrong tap is fixed with one more tap.';

  @override
  String get tourBuy5T => 'IMEI and serial';

  @override
  String get tourBuy5B =>
      'Scan the box, or read the numbers off the screen with the camera. An iPhone needs its serial too.';

  @override
  String get tourBuy6T => '3 · Condition';

  @override
  String get tourBuy6B =>
      'Mark anything that does not work. The grade A to D works itself out; battery health goes here too.';

  @override
  String get tourBuy7T => '4 · Money';

  @override
  String get tourBuy7B =>
      'What you paid and what it will sell for. The profit shows as you type.';

  @override
  String get tourBuy8T => '5 · Photos';

  @override
  String get tourBuy8B =>
      'Front and back photos, the seller\'s ID and signature. Save prints the price label.';

  @override
  String get tourBuy9T => 'A phone\'s page';

  @override
  String get tourBuy9B =>
      'Sell it on a bill, send it to the bench for repair, or reprint its label.';

  @override
  String get tourChBillTitle => 'Make a bill';

  @override
  String get tourChBillBlurb =>
      'Who buys, what they buy, how they pay, and the bill';

  @override
  String get tourBill1T => 'Bills';

  @override
  String get tourBill1B => 'Completed bills, drafts and cancelled ones.';

  @override
  String get tourBill2T => 'Who is buying';

  @override
  String get tourBill2B =>
      'Type a name or number to find them. A new person is added to your customers.';

  @override
  String get tourBill3T => 'What they buy';

  @override
  String get tourBill3B =>
      'Add a phone from stock, an accessory, or type a line.';

  @override
  String get tourBill4T => 'How they paid';

  @override
  String get tourBill4B => 'Cash, UPI or card: a tap.';

  @override
  String get tourBill5T => 'Paid now';

  @override
  String get tourBill5B =>
      'Leave it empty for the full amount. Anything less stays as a due payment.';

  @override
  String get tourBill6T => 'Complete sale';

  @override
  String get tourBill6B =>
      'Gives the bill number and takes the phone out of stock. To finish later, tap the three dots, then Keep as draft.';

  @override
  String get tourBill7T => 'A bill\'s page';

  @override
  String get tourBill7B =>
      'Share or print the bill, take a part payment, or cancel it.';

  @override
  String get tourChCustomersTitle => 'Customers';

  @override
  String get tourChCustomersBlurb =>
      'Everyone who bought, sold or left a phone';

  @override
  String get tourCustomers1T => 'Customers';

  @override
  String get tourCustomers1B =>
      'Search by name or number. A tap opens their page.';

  @override
  String get tourCustomers2T => 'Adding someone';

  @override
  String get tourCustomers2B =>
      'Their number is the one thing needed. ID and address are for when they sell you a phone.';

  @override
  String get tourCustomers3T => 'A customer\'s page';

  @override
  String get tourCustomers3B =>
      'Call or WhatsApp them, their store credit, and every repair, bill and enquiry of theirs.';

  @override
  String get tourChProductsTitle => 'Products and stock';

  @override
  String get tourChProductsBlurb =>
      'Accessories and parts: what is on the shelf and what to order';

  @override
  String get tourProducts1T => 'Products';

  @override
  String get tourProducts1B =>
      'Accessories and parts you keep. Search by name or code.';

  @override
  String get tourProducts2T => 'Running low';

  @override
  String get tourProducts2B =>
      'Send the to-order list to your supplier on WhatsApp.';

  @override
  String get tourProducts3T => 'Adding a product';

  @override
  String get tourProducts3B =>
      'Name, selling price and category. The count on the shelf starts at zero.';

  @override
  String get tourProducts4T => 'A product\'s page';

  @override
  String get tourProducts4B =>
      'Stock in, damaged, a stock count, and its label.';

  @override
  String get tourChEnquiriesTitle => 'Enquiries';

  @override
  String get tourChEnquiriesBlurb =>
      'Note what people asked for and ring them back';

  @override
  String get tourEnquiries1T => 'Enquiries';

  @override
  String get tourEnquiries1B =>
      'People who asked for something you did not have yet. Ring them back when it comes in.';

  @override
  String get tourEnquiries2T => 'Noting one';

  @override
  String get tourEnquiries2B =>
      'Their number, what it is about, and what they asked. A follow-up date reminds you.';

  @override
  String get tourEnquiries3T => 'What came of it';

  @override
  String get tourEnquiries3B =>
      'Mark it won, lost or still open; start a repair straight from it.';

  @override
  String get tourChMoneyTitle => 'Money and reports';

  @override
  String get tourChMoneyBlurb => 'What came in, how, and who still owes';

  @override
  String get tourMoney1T => 'Reports';

  @override
  String get tourMoney1B =>
      'Pick a period: today, this week, this month, or your own dates.';

  @override
  String get tourMoney2T => 'How it came in';

  @override
  String get tourMoney2B =>
      'Cash, UPI and card, to match your drawer and your bank.';

  @override
  String get tourMoney3T => 'Share it';

  @override
  String get tourMoney3B => 'Send the report on WhatsApp, or save it.';

  @override
  String get tourMoney5T => 'Money out';

  @override
  String get tourMoney5B =>
      'Write down what the shop pays for: parts, tea, rent. Today\'s and this month\'s spending are at the top.';

  @override
  String get tourMoney6T => 'Adding one';

  @override
  String get tourMoney6B =>
      'The amount, then what it was for. Cash and today are already picked, so tea is the amount and two taps.';

  @override
  String get tourMoney7T => 'What is left';

  @override
  String get tourMoney7B =>
      'Reports take the expenses off. Cash left in the drawer is what you should count when closing.';

  @override
  String get tourMoney4T => 'Due payments';

  @override
  String get tourMoney4B =>
      'Everyone with money left on a bill. Remind sends them a polite WhatsApp.';

  @override
  String get tourMoneyOutsideT => 'Outside labour';

  @override
  String get tourMoneyOutsideB =>
      'Everyone who did repair work outside the shop: what was agreed, what was paid and what is still owed. Pay one job, or all of a person\'s at once.';

  @override
  String get tourChLabelsTitle => 'Labels, scanner and search';

  @override
  String get tourChLabelsBlurb =>
      'Find anything by its sticker, IMEI or a word';

  @override
  String get tourLabels1T => 'Search everything';

  @override
  String get tourLabels1B =>
      'Name, number, IMEI, job or bill, across repairs, phones, bills and customers.';

  @override
  String get tourLabels2T => 'Scanner';

  @override
  String get tourLabels2B =>
      'Scan a label or an IMEI to open what it belongs to, or to start a repair or a purchase.';

  @override
  String get tourLabels3T => 'Labels';

  @override
  String get tourLabels3B =>
      'Every number printed and what it is on. Reprint one from here.';

  @override
  String get tourChTeamTitle => 'Staff, tasks and ratings';

  @override
  String get tourChTeamBlurb =>
      'Your team, their jobs, and what customers said';

  @override
  String get tourTeam1T => 'Staff';

  @override
  String get tourTeam1B =>
      'Invite people by email as staff or admin. Staff do not see costs unless you allow it.';

  @override
  String get tourTeam2T => 'Tasks';

  @override
  String get tourTeam2B =>
      'Jobs for the team, once or repeating. Each person sees their own.';

  @override
  String get tourTeam3T => 'Ratings';

  @override
  String get tourTeam3B =>
      'What customers said after a repair, from the link sent when it was ready.';

  @override
  String get tourChSettingsTitle => 'Settings';

  @override
  String get tourChSettingsBlurb =>
      'Your lists, the label printer, language and more';

  @override
  String get tourSettings1T => 'Help';

  @override
  String get tourSettings1B => 'Every tour is here, any time.';

  @override
  String get tourSettings2T => 'Your lists';

  @override
  String get tourSettings2B =>
      'Brands, models, RAM, colours, complaints: the rows in the forms come from these.';

  @override
  String get tourSettings3T => 'Label printer';

  @override
  String get tourSettings3B =>
      'Pair the Bluetooth label printer and print a test label.';

  @override
  String get tourSettings4T => 'Public web address';

  @override
  String get tourSettings4B =>
      'Optional. Rating links work without it. Only set your own website here if you have one.';

  @override
  String get tourChAroundTitle => 'Getting around';

  @override
  String get tourChAroundBlurb => 'What each page is for and where to tap';

  @override
  String get tourThisPage => 'Tour of this page';

  @override
  String get tourMenuTitle => 'App tours';

  @override
  String get tourPractice => 'Practice data: nothing here is saved';

  @override
  String get tourFilling => 'The tour is filling this in…';

  @override
  String get shortcutNewBill => 'New bill';

  @override
  String get reminderMorningTitle => 'Today at the shop';

  @override
  String get setGroupReminders => 'Reminders';

  @override
  String get settingsReminders => 'Morning reminder';

  @override
  String get remindersHelp =>
      'At opening time this phone tells you what today holds: repairs due today, late and ready, and enquiries to call back. It uses what this phone last saw, so open the app every day to keep it right.';

  @override
  String get remindersOff => 'Off on this phone';

  @override
  String reminderDue(int n) {
    return '$n due today';
  }

  @override
  String reminderLate(int n) {
    return '$n late';
  }

  @override
  String reminderReady(int n) {
    return '$n ready to hand back';
  }

  @override
  String reminderRingBack(int n) {
    return '$n to ring back';
  }

  @override
  String reminderRingBackTitle(String name) {
    return 'Ring back: $name';
  }

  @override
  String get exportCsv => 'Export';

  @override
  String get exportBills => 'Bills, as a spreadsheet (CSV)';

  @override
  String get exportRepairs => 'Repairs, as a spreadsheet (CSV)';

  @override
  String exportFailed(String reason) {
    return 'Could not export: $reason';
  }

  @override
  String get exportStock => 'Phones in stock today (CSV)';

  @override
  String reminderReorder(int n) {
    return '$n to reorder';
  }

  @override
  String get imeiScanSecond =>
      'A phone can have two IMEIs. Scan the second one too, or tap Done.';

  @override
  String get imeiScanBoth => 'Both IMEIs scanned.';

  @override
  String get imeiScanNoCamera =>
      'The camera cannot be used. Type the IMEI instead.';

  @override
  String get imeiScanDone => 'Done';

  @override
  String get declarationTitle => 'Seller\'s declaration';

  @override
  String get declarationAgreed =>
      'The seller has heard and agreed to all of this';

  @override
  String get idCheckedTitle => 'Government photo ID checked';

  @override
  String get idCheckedHint =>
      'You looked at the seller\'s Aadhaar, PAN, voter ID or licence.';

  @override
  String get helpDeclaration =>
      'This protects the shop if the phone turns out to be stolen. Read each line to the seller. When they agree, tick the box and let them sign with a finger.';

  @override
  String get purchaseTerm1 =>
      'I am the lawful owner of this phone and I have the right to sell it.';

  @override
  String get purchaseTerm2 =>
      'The phone is not stolen or lost, was not got in any illegal way, and is not part of any police complaint, FIR or court case.';

  @override
  String get purchaseTerm3 =>
      'The phone has no loan, EMI, insurance claim or anyone else\'s claim on it.';

  @override
  String get purchaseTerm4 =>
      'I have removed my personal data, signed out of every account (Google, iCloud, Mi, Samsung and others) and removed every screen lock.';

  @override
  String get purchaseTerm5 =>
      'I am selling this phone of my own free will, for the amount written above, and I have received that amount in full.';

  @override
  String get purchaseTerm6 =>
      'The phone belongs to the shop once I am paid. This is a final sale: it will not be returned to me, and there is no buy-back.';

  @override
  String get purchaseTerm7 =>
      'The shop may repair, fix up or sell the phone straight away without asking me, and I will have no claim on it.';

  @override
  String get purchaseTerm8 =>
      'I will make good any loss, claim or legal action against the shop that comes from the phone\'s past ownership or use before this sale.';

  @override
  String get purchaseTerm9 =>
      'I have shown valid government photo ID, and a copy is kept with this form.';

  @override
  String get printNow => 'Print';

  @override
  String get printShare => 'Send (WhatsApp and more)';

  @override
  String printFailed(String error) {
    return 'Could not print: $error';
  }

  @override
  String get printEnglishNote =>
      'Paper is printed in English letters: Tamil or Hindi typed here will not show on paper.';

  @override
  String get printLockCode => 'Print the PIN or pattern';

  @override
  String get printLockCodeHint =>
      'Only if the customer agrees. The card may lie on the counter.';

  @override
  String get printJobCardTitle => 'Job card';

  @override
  String get printFinalBillTitle => 'Final bill';

  @override
  String get printBillTitle => 'Bill';

  @override
  String get printDeclarationTitle => 'Purchase declaration';

  @override
  String get printLabelTitle => 'Label';

  @override
  String get printLabelPdf => 'Print label sticker';

  @override
  String get scanWithCamera => 'Scan with camera';

  @override
  String get scanPoint => 'Point at the code';

  @override
  String get scanTypeNumber => 'Type the number';

  @override
  String get scanPhotoNoCode => 'No code found in this photo. Try another one.';

  @override
  String get scanNoCamera =>
      'The camera cannot be used. Type the number below.';

  @override
  String get scanTorch => 'Torch';

  @override
  String get scanPointAtLabel =>
      'Point the camera at the sticker\'s barcode or the IMEI barcode.';

  @override
  String get scanOrType => 'Or type the number';

  @override
  String get patternDraw => 'Draw the pattern with a finger';

  @override
  String get patternClear => 'Draw again';

  @override
  String get patternTitle => 'The customer\'s unlock pattern';

  @override
  String get contactCall => 'Call';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get contactNoNumber =>
      'There is no mobile number on this record to send to.';

  @override
  String get contactCouldNotOpen => 'Could not open it on this phone.';

  @override
  String get contactRemind => 'Remind on WhatsApp';

  @override
  String waHello(String name, String shop) {
    return 'Hello $name, this is $shop.';
  }

  @override
  String waServiceReceived(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'Hello $name, we have received your $device (order $order). We will keep you updated. - $shop';
  }

  @override
  String waServiceInProgress(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'Hello $name, your $device (order $order) is being repaired now. We will tell you when it is ready. - $shop';
  }

  @override
  String waServiceParts(String name, String device, String order, String shop) {
    return 'Hello $name, we are waiting for parts for your $device (order $order). We will update you when they arrive. - $shop';
  }

  @override
  String waServiceApproval(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'Hello $name, your $device (order $order) needs your approval for extra work. Please call or visit us. - $shop';
  }

  @override
  String waServiceReady(String name, String device, String order, String shop) {
    return 'Hello $name, your $device (order $order) is ready. Please come and collect it. - $shop';
  }

  @override
  String waServiceReturned(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'Hello $name, your $device (order $order) has been handed back. Thank you for choosing $shop.';
  }

  @override
  String owedByCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return 'Owed by $_temp0';
  }

  @override
  String waAllDueReminder(
    String name,
    String amount,
    String bills,
    String jobs,
    String shop,
  ) {
    return 'Hello $name, a gentle reminder that $amount in all is still pending on bill $bills and repair $jobs. - $shop';
  }

  @override
  String waDueReminder(String name, String amount, String bill, String shop) {
    return 'Hello $name, a gentle reminder that $amount is still pending on bill $bill. - $shop';
  }

  @override
  String waEnquiry(String name, String shop, String about) {
    return 'Hello $name, this is $shop about your enquiry: $about';
  }

  @override
  String get reportDayByDay => 'Takings day by day';

  @override
  String get reportDayByDayHint =>
      'Completed bills. A quiet day shows as a gap.';

  @override
  String get reportWhatSold => 'What sold best';

  @override
  String reportSoldCount(String count) {
    return '$count sold';
  }

  @override
  String get reportNoSales => 'No completed bills in this period.';

  @override
  String get shopDetailsTitle => 'Your shop';

  @override
  String get shopDetailsHint =>
      'Printed at the top of every bill, job card and declaration.';

  @override
  String get shopDetailsSaved => 'Shop details saved';

  @override
  String get shopDetailsSave => 'Save shop details';

  @override
  String get navImportContacts => 'Import contacts';

  @override
  String get importHint =>
      'Paste a phone book or a list. Every line with a mobile number becomes a customer.';

  @override
  String get helpImport =>
      'Copy your contacts or a list from Excel or WhatsApp, then tap Paste. Nothing is saved until you tap Add. People already in your customers are skipped.';

  @override
  String get importPaste => 'Paste';

  @override
  String get importRead => 'Read it';

  @override
  String get importNoneFound => 'No mobile numbers found in what was pasted.';

  @override
  String importSummary(String fresh, String skipped) {
    return '$fresh new · $skipped already in your customers';
  }

  @override
  String importAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count customers',
      one: 'Add 1 customer',
    );
    return '$_temp0';
  }

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers added',
      one: '1 customer added',
    );
    return '$_temp0';
  }

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoChoose => 'Choose from gallery';

  @override
  String get navRatings => 'Ratings';

  @override
  String get rateTitle => 'Rate your repair';

  @override
  String get rateHowDidWeDo => 'How did we do?';

  @override
  String get rateCommentHint => 'Anything to add?';

  @override
  String get rateSend => 'Send rating';

  @override
  String get rateThanks => 'Thank you. Your rating has been sent.';

  @override
  String get rateAlreadyAnswered =>
      'This job has already been rated. Thank you.';

  @override
  String get rateNotFound =>
      'This rating link is not valid. Check the link the shop sent you.';

  @override
  String get ratePickStars => 'Tap the stars to choose a rating.';

  @override
  String get rateCommentTooLong => 'Keep the comment under 500 characters.';

  @override
  String get rateCouldNotSend =>
      'Could not send. Check your connection and try again.';

  @override
  String get askForRating => 'Ask for a rating';

  @override
  String get sendRatingAgain => 'Send rating link again';

  @override
  String ratingReceived(int stars) {
    return 'Customer rated $stars of 5';
  }

  @override
  String get ratingNeedsWebAddress =>
      'Set the public web address in Settings to share rating links.';

  @override
  String get ratingLinkCopied =>
      'No WhatsApp number on this order, so the rating link was copied.';

  @override
  String ratingsSummary(int answered, int sent) {
    return '$answered of $sent answered';
  }

  @override
  String get ratingsAverage => 'Average';

  @override
  String get ratingsEmpty =>
      'No ratings yet. Ask for one from a finished repair.';

  @override
  String get ratingWaiting => 'Waiting for the customer';

  @override
  String get publicWebAddress => 'Public web address';

  @override
  String get publicWebAddressTitle => 'Customer links';

  @override
  String get publicWebAddressHint =>
      'Optional. Rating links work without it, on this app\'s own free web address. Set your own website here only if you have one.';

  @override
  String get publicWebAddressSaved => 'Web address saved';

  @override
  String get ratingsNoAnswerYet => 'No answers yet';

  @override
  String ratingJob(String number) {
    return 'Job $number';
  }

  @override
  String get setButton => 'Set';

  @override
  String get setWhatIsCharged => 'Set what is charged';

  @override
  String chargedAmount(String amount) {
    return 'Charged ₹$amount';
  }

  @override
  String get printFinalBill => 'Print final bill';

  @override
  String get printJobCard => 'Print job card';

  @override
  String get handedBackPrintBill => 'Handed back — final bill can be printed';

  @override
  String stillToCheck(String items) {
    return 'Still to check: $items';
  }

  @override
  String stillToCheckMore(String items, int count) {
    return 'Still to check: $items and $count more';
  }

  @override
  String get cannotHandBackYet => 'Cannot hand this back yet';

  @override
  String get markedSold => 'Marked sold';

  @override
  String get alreadySold => 'Already sold';

  @override
  String get onBenchNotReady => 'On the bench — not ready to sell';

  @override
  String get atLeastSixChars => 'At least six characters';

  @override
  String get addACheck => 'Add a check';

  @override
  String get printServerSaved => 'Print server saved';

  @override
  String get printServerHint =>
      'The small server on the counter PC that talks to the label printer. Printing never blocks a save — a printer that is off is reported, not an error.';

  @override
  String get stockCountMatched =>
      'The count already matched — nothing recorded';

  @override
  String stockCorrectedTo(int count) {
    return 'Changed to $count. The change is saved in the history';
  }

  @override
  String historyDisagrees(String ledger, String balance) {
    return 'The history adds up to ₹$ledger, not ₹$balance. This record needs looking at.';
  }

  @override
  String get offlineModeNote =>
      'Offline mode — no account, and nothing is saved beyond this session. Pick a role to walk the app.';

  @override
  String checklistCollisions(String items) {
    return 'These look the same when punctuation and capital letters are ignored: $items. They are kept as separate items, but they will look like repeats on the checklist.';
  }

  @override
  String get enquiryNobodyOnNumber =>
      'Nobody in the book on that number — the enquiry will carry the number typed here.';

  @override
  String get wonAsksWhich =>
      'Marking this Won asks which sale or repair it became.';

  @override
  String get wonOutcomeHelp =>
      'A bill number, a repair number, or a note. A won enquiry with nothing to point to cannot be counted.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get deleteAccountExplain =>
      'This deletes your login and takes you out of this shop. The shop\'s own records — stock, bills, customers — stay with the shop. This cannot be undone.';

  @override
  String get passwordToConfirm => 'Your password, to confirm';

  @override
  String get deleteForever => 'Delete for ever';

  @override
  String get advancePaid => 'Advance paid';

  @override
  String get toCollect => 'To collect at pickup';

  @override
  String get statusReady => 'Ready for pickup';

  @override
  String get tileReadyForPickup => 'Ready for Pickup';

  @override
  String waServiceReadyPay(
    String name,
    String device,
    String order,
    String amount,
    String shop,
  ) {
    return 'Hello $name, your $device (order $order) is ready. Amount to pay: ₹$amount. Please come and collect it. - $shop';
  }

  @override
  String get staffSeeCostsTitle => 'Staff can see cost and profit';

  @override
  String get staffSeeCostsHint =>
      'Off: staff phones hide what the shop paid and what it makes. Admins always see them.';

  @override
  String soldFor(String price) {
    return 'Sold ₹$price';
  }

  @override
  String get reportHowPaid => 'How it was paid';

  @override
  String get reportWalletUsed => 'Customer wallet used';

  @override
  String get reportStillOwed => 'Still owed by customers';

  @override
  String get reportFinanceNote =>
      'Finance amounts are paid by the finance company, not into the drawer.';

  @override
  String reportBillsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get lifeOverdue => 'Overdue';

  @override
  String get lifeInShop => 'In the shop';

  @override
  String get lifeFinished => 'Finished';

  @override
  String get moveReceived => 'Received';

  @override
  String get moveSold => 'Sold';

  @override
  String get moveReturned => 'Returned';

  @override
  String get moveAdjustedUp => 'Stock-take: more than recorded';

  @override
  String get moveAdjustedDown => 'Stock-take: less than recorded';

  @override
  String get moveDamaged => 'Damaged or written off';

  @override
  String get scanModeLabel => 'Shop label';

  @override
  String get scanModeRepair => 'New repair';

  @override
  String get scanModePurchase => 'Buy a handset';

  @override
  String get scanHintLabel =>
      'Scan a sticker to open the record it was printed for.';

  @override
  String get scanHintRepair =>
      'Scan the phone\'s barcode to start a repair with the brand and model filled in.';

  @override
  String get scanHintPurchase =>
      'Scan the phone\'s barcode to start a purchase with the brand and model filled in.';

  @override
  String get enqFollowUpOverdue => 'Overdue';

  @override
  String get enqOpen => 'Open';

  @override
  String get enqDealtWith => 'Dealt with';

  @override
  String get periodToday => 'Today';

  @override
  String get period7 => 'Last 7 days';

  @override
  String get period30 => 'Last 30 days';

  @override
  String get periodMonth => 'This month';

  @override
  String get periodCustom => 'Custom';

  @override
  String get figTakings => 'Takings';

  @override
  String get figTakingsNote =>
      'Completed bills, on the day they were completed — paid or still owed';

  @override
  String get figService => 'Service revenue';

  @override
  String get figServiceNote =>
      'Jobs that went back to the customer, at the price charged';

  @override
  String get figMargin => 'Second-hand margin';

  @override
  String get figMarginNote =>
      'Sale price less purchase, repairs and other costs. Part of takings, not on top of it';

  @override
  String get figOutstanding => 'Still owed';

  @override
  String get figOutstandingNote =>
      'Owed right now, across all unpaid bills — not just this period. Financed sales are not counted';

  @override
  String get repairWarranty => 'Repair warranty';

  @override
  String get repairWarrantyHint =>
      'Printed on the final bill and checked when a phone comes back.';

  @override
  String get warrantyNone => 'None';

  @override
  String warrantyDaysN(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String warrantyUntil(String date) {
    return 'Under warranty until $date';
  }

  @override
  String warrantyEnded(String date) {
    return 'Warranty ended $date';
  }

  @override
  String warrantyReturning(String date, String order, String until) {
    return 'Repaired here on $date ($order) — still under warranty until $until.';
  }

  @override
  String get shareReport => 'Share report';

  @override
  String checksTicked(int done, int total) {
    return '$done of $total ticked';
  }

  @override
  String get beforeItGoesBack => 'Check before it goes back';

  @override
  String get searchEverythingHint => 'Search anything';

  @override
  String get recentlyOpened => 'Recently opened';

  @override
  String get moreSearchHint => 'Find a page';

  @override
  String get searchPages => 'Pages';

  @override
  String get searchEverythingTitle => 'Find anything';

  @override
  String get searchEverythingDetail =>
      'Repairs, phones, bills, customers, products and enquiries, all at once.';

  @override
  String searchMore(int count) {
    return 'and $count more in this list';
  }

  @override
  String get clear => 'Clear';

  @override
  String get collectedLaterTitle => 'Collected later';

  @override
  String get paidAtPickup => 'Paid at pickup';

  @override
  String howPaidAmount(String amount) {
    return '₹$amount to collect — how was it paid?';
  }

  @override
  String get sendOrderList => 'Send order list on WhatsApp';

  @override
  String get sellMakeBill => 'Sell — make a bill';

  @override
  String get soldWithoutBill => 'Sold without a bill (to a dealer, elsewhere)';

  @override
  String get moveUsedOnRepair => 'Used on a repair';

  @override
  String get usePartFromStock => 'Use a part from stock';

  @override
  String get partsUsed => 'Parts used';

  @override
  String partUsedSaved(String part) {
    return '$part taken off stock and added to this job';
  }

  @override
  String get noPartsInStock =>
      'Nothing in stock to use. Add parts on the Products page.';

  @override
  String get gstRateTitle => 'GST on bills';

  @override
  String get gstRateHint =>
      'The GST rate your prices already include. Bills show CGST and SGST when you also have a GSTIN. Used phones are left out (margin scheme). Ask your accountant for the right rate.';

  @override
  String get gstOff => 'Off';

  @override
  String get hintBrands => 'Offered on every intake and purchase form.';

  @override
  String get hintSuppliers => 'Offered when adding a product.';

  @override
  String get hintColours => 'Offered on purchase and product forms.';

  @override
  String get hintCategories => 'Groups the products list.';

  @override
  String get hintComplaintTypes =>
      'The job card and the final bill are both built from these.';

  @override
  String get hintAccessories => 'Ticked at intake, printed on the job card.';

  @override
  String get hintLockTypes => 'How a device was locked when it came in.';

  @override
  String get hintRam => 'Offered on the purchase form.';

  @override
  String get hintExpenseKinds => 'Offered when adding an expense.';

  @override
  String get hintRom => 'Offered on the purchase form.';

  @override
  String get offlineBanner =>
      'Offline — work is saved on this phone and uploads when the internet is back.';

  @override
  String photosWaitingUpload(String count) {
    return 'Photos waiting to upload: $count';
  }

  @override
  String plusFromRepairs(String amount) {
    return '+ $amount from repairs';
  }

  @override
  String enquiryWonAs(String ref) {
    return 'Repair taken in — enquiry marked Won ($ref)';
  }

  @override
  String get tellTheCustomer => 'Tell the customer';

  @override
  String pricePaidBefore(int count, String paid) {
    return 'Bought $count of these before, for $paid';
  }

  @override
  String priceSoldBefore(int count, String avg) {
    return '$count sold, for $avg on average';
  }

  @override
  String get homeBuyPhone => 'Buy phone';

  @override
  String get homeEnquiry => 'Enquiry';

  @override
  String get tabRepairs => 'Repairs';

  @override
  String get homeTodaysSales => 'Today\'s sales';

  @override
  String homeBillsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String get homeNewRepair => 'New repair';

  @override
  String get homeNeedsAction => 'Repairs needing action';

  @override
  String homeAllCount(int count) {
    return 'All $count';
  }

  @override
  String get homeLate => 'Late';

  @override
  String get homeDueToday => 'Due today';

  @override
  String get homeReady => 'Ready';

  @override
  String get homeJob => 'Job';

  @override
  String homeDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
      zero: 'Late today',
    );
    return '$_temp0';
  }

  @override
  String homeDueAt(String time) {
    return 'Due $time';
  }

  @override
  String homeAmountDue(String amount) {
    return '$amount due';
  }

  @override
  String get homeNothingNeedsAction => 'Nothing here right now';

  @override
  String get homeAlsoToday => 'Also on the board';

  @override
  String get homeOpenJob => 'Open';

  @override
  String stockDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get saveFailedTitle => 'Not saved';

  @override
  String get saveNoInternet =>
      'No internet. Nothing you typed is lost — try again when the phone is online.';

  @override
  String get saveNotAllowed =>
      'This account is not allowed to save this. Ask the shop owner.';

  @override
  String get saveTimedOut =>
      'Not confirmed after 20 seconds. Check the internet, then save again.';

  @override
  String saveFailedReason(String reason) {
    return 'Could not save: $reason';
  }

  @override
  String get okButton => 'OK';

  @override
  String get markReady => 'Mark ready';

  @override
  String get lpHint =>
      'Kept on this phone: each phone in the shop chooses its own Bluetooth printer. The sticker itself is the same for everyone (Sticker label design).';

  @override
  String get lpBluetooth => 'Bluetooth printer';

  @override
  String get lpPhoneMenu => 'Phone\'s print menu';

  @override
  String get lpChoose => 'Choose printer';

  @override
  String get lpNone => 'No printer chosen';

  @override
  String get lpPairFirst =>
      'No paired printers. Turn the printer on, pair it in the phone\'s Bluetooth settings, then come back.';

  @override
  String get lpSize => 'Sticker size';

  @override
  String get lpDarkness => 'Darkness';

  @override
  String get lpTest => 'Print test label';

  @override
  String get lpTestSent => 'Test label sent to the printer';

  @override
  String get lpRefresh => 'Refresh';

  @override
  String get btNoPrinter => 'No label printer chosen. Pick one in Settings.';

  @override
  String get btOff => 'Bluetooth is off. Turn it on and print again.';

  @override
  String get btPermission => 'Allow Bluetooth for this app, then print again.';

  @override
  String get btConnect =>
      'Could not reach the printer. Another phone may be using it: try again in a moment. Or is it off, or too far from the phone?';

  @override
  String get btWrite =>
      'The printer did not take the label. Check the sticker roll and try again.';

  @override
  String get btNiimbotChip =>
      'This printer prints only on NIIMBOT rolls with a chip. Put in a NIIMBOT or NIIMBOT-compatible roll and try again.';

  @override
  String get setGroupShop => 'Shop';

  @override
  String get setGroupLists => 'Phones & stock lists';

  @override
  String get setGroupRepairs => 'Repairs';

  @override
  String get setGroupPrinting => 'Printing';

  @override
  String get setGroupStaff => 'Staff & money';

  @override
  String get setGroupOnline => 'Online';

  @override
  String get setBrandsModels => 'Brands & models';

  @override
  String get setMemory => 'RAM & storage';

  @override
  String setBrandsModelsCount(int brands, int models) {
    String _temp0 = intl.Intl.pluralLogic(
      brands,
      locale: localeName,
      other: '$brands brands',
      one: '1 brand',
    );
    String _temp1 = intl.Intl.pluralLogic(
      models,
      locale: localeName,
      other: '$models models',
      one: '1 model',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String setItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get setSearchList => 'Search this list';

  @override
  String get setRename => 'Rename';

  @override
  String setMemoryCount(int ram, int rom) {
    return '$ram RAM sizes · $rom storage sizes';
  }

  @override
  String get setAddNew => 'Type a new one';

  @override
  String get whereIsItNow => 'Where is it now?';

  @override
  String get trackReceived => 'Received';

  @override
  String get trackWorking => 'Working';

  @override
  String get trackHandedBack => 'Handed back';

  @override
  String sellerSoldBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sold you $count phones',
      one: 'Sold you 1 phone',
    );
    return '$_temp0';
  }

  @override
  String get igstTitle => 'Customer in another state (IGST)';

  @override
  String get igstHint => 'The bill shows IGST instead of CGST + SGST.';

  @override
  String get batteryHealthLabel => 'Battery health %';

  @override
  String get batteryHealthHelp =>
      'As the phone shows it. iPhone: Settings > Battery > Battery Health. Android: use a battery or phone-check app. Leave empty if you could not check.';

  @override
  String get batteryHealthHint => 'e.g. 91';

  @override
  String batteryHealthValue(int percent) {
    return 'Battery $percent%';
  }

  @override
  String get billQueuedOffline =>
      'No internet: the bill is kept on this phone and will be completed by itself as soon as the internet is back.';

  @override
  String get pendingInternet => 'Waiting for internet';

  @override
  String get tourRepairAnotherT => 'Two phones, one visit';

  @override
  String get tourRepairAnotherB =>
      'Did the customer bring more than one phone? Tap the three dots, then Save & add another phone. The next job starts with their details filled in, both jobs are linked, and one final bill covers all.';

  @override
  String get tourBuyAnotherT => 'More phones from the same seller';

  @override
  String get tourBuyAnotherB =>
      'Buying several phones from one person? Tap the three dots, then Save, print & buy another. The seller, ID and signature carry over, and one form lists every phone with the total.';

  @override
  String get tourBillStockT => 'Pick a phone from stock';

  @override
  String get tourBillStockB =>
      'Add from stock shows the phones ready to sell. Type a model or IMEI, or tap a brand, then tap + Add. Phones on the bench or already sold are grey, with the reason.';

  @override
  String get tourImportT => 'Bring in your contacts';

  @override
  String get tourImportB =>
      'Paste a list of names and numbers (or read it from the clipboard). Numbers already in the book are skipped, so nobody is added twice.';

  @override
  String get importContactsDenied =>
      'Allow Contacts for this app to import from the phone.';

  @override
  String get importOpenSettings => 'Settings';

  @override
  String get importFileUnreadable =>
      'That file couldn\'t be read. Use a .csv or .vcf file.';

  @override
  String get importTickAll => 'Tick all';

  @override
  String get importUntickAll => 'Untick all';

  @override
  String get homeSaleSub => 'Phones & accessories';

  @override
  String get homeDaybook => 'Daybook';

  @override
  String get homeHideAmounts => 'Hide amounts';

  @override
  String get homeShowAmounts => 'Show amounts';

  @override
  String get homeBenchClear => 'Bench is clear';

  @override
  String get homeNoCredit => 'No pending credit';

  @override
  String get homeLogLeads => 'Log walk-in leads';

  @override
  String homeDueCustomers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers pending',
      one: '1 customer pending',
    );
    return '$_temp0';
  }

  @override
  String widgetOwed(String amount) {
    return 'Customers owe $amount';
  }

  @override
  String get expenseTooMuch =>
      'That\'s more than ₹9,99,99,999 — check the amount';

  @override
  String get expenseFutureDay => 'Can\'t be a day that hasn\'t come yet';

  @override
  String get tourWidgetTitle => 'On your phone\'s home screen too';

  @override
  String get tourWidgetBody =>
      'Press and hold an empty spot on the phone\'s home screen, tap Widgets, find Shop Manager and drag \"Shop today\" out. It shows today\'s sales and the repairs waiting. The green button refreshes it.';

  @override
  String get taskBlockPastDue => 'Pick today or a later day';

  @override
  String get photoTapToView => 'Tap to view';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoNoneYet => 'No photo yet';

  @override
  String get lockShow => 'Show';

  @override
  String get lockHide => 'Hide';

  @override
  String get lockNone => 'No lock';

  @override
  String get lockNotGiven => 'Not given';

  @override
  String get tourTeamInviteT => 'Adding someone';

  @override
  String get tourTeamInviteB =>
      'Tap Invite, type the email they will sign in with, and pick Staff or Admin. When they sign up with that email, they join your shop on their own. There is no code to share.';

  @override
  String get signatureTapToSign => 'Tap to sign';

  @override
  String get signatureFullScreen => 'Sign full screen';

  @override
  String get signaturePageTitle => 'Sign';

  @override
  String get signatureUndo => 'Undo';

  @override
  String get signatureDone => 'Done';

  @override
  String get wizDeclaration => 'Declaration';

  @override
  String get tourBuySignT => '6 · Declaration and signature';

  @override
  String get tourBuySignB =>
      'Read every line to the seller, tick that they agree and that you saw their photo ID, then tap the box. They sign on a full screen. A new purchase cannot be saved without the signature.';

  @override
  String widgetRepairs(String amount, int back, int taken) {
    return 'Repairs $amount · $back handed back · $taken taken in';
  }

  @override
  String widgetNet(String spent, String net) {
    return 'Spent $spent · Net $net';
  }

  @override
  String widgetLateJob(String device, String customer, String late) {
    return 'Most late: $device · $customer · $late';
  }

  @override
  String widgetStock(int phones, int low, int calls) {
    String _temp0 = intl.Intl.pluralLogic(
      phones,
      locale: localeName,
      other: '$phones phones',
      one: '1 phone',
    );
    String _temp1 = intl.Intl.pluralLogic(
      calls,
      locale: localeName,
      other: '$calls calls',
      one: '1 call',
    );
    return '$_temp0 in stock · $low products low · $_temp1 today';
  }

  @override
  String get idPhotosFirst => 'Add both sides of the ID card first, then tick';

  @override
  String idFromEarlier(String date) {
    return 'ID card photos from the $date purchase';
  }

  @override
  String widgetNetOnly(String amount) {
    return 'Net $amount';
  }

  @override
  String widgetSpentOnly(String amount) {
    return 'Spent $amount';
  }

  @override
  String get widgetRepairsLabel => 'Repairs';

  @override
  String widgetJobsTitle(int taken, int back) {
    return 'Repairs · $taken in · $back back';
  }

  @override
  String get widgetNoJobs => 'No repairs waiting';

  @override
  String widgetLeft(String time) {
    return '$time left';
  }

  @override
  String widgetLateBy(String time) {
    return '$time late';
  }

  @override
  String widgetUnitMin(int n) {
    return '${n}m';
  }

  @override
  String widgetUnitHour(int n) {
    return '${n}h';
  }

  @override
  String widgetUnitDay(int n) {
    return '${n}d';
  }

  @override
  String widgetChipLate(int n) {
    return '$n late';
  }

  @override
  String widgetChipDue(int n) {
    return '$n today';
  }

  @override
  String widgetChipReady(int n) {
    return '$n ready';
  }

  @override
  String widgetStockShort(int phones, int low, int calls) {
    return '$phones in stock · $low low · $calls calls';
  }

  @override
  String widgetOwedShort(String amount) {
    return 'Owed $amount';
  }

  @override
  String get moreGroupMoney => 'Money';

  @override
  String get moreGroupStock => 'Stock';

  @override
  String get moreGroupPeople => 'People';

  @override
  String get moreGroupWork => 'Work';

  @override
  String get moreGroupOther => 'Other';

  @override
  String appBuild(String number, String version) {
    return 'Build $number · version $version';
  }

  @override
  String appBuildLocal(String version) {
    return 'Test build (not from GitHub) · version $version';
  }

  @override
  String get updGroup => 'App update';

  @override
  String get updRow => 'Check for update';

  @override
  String updYouHave(String build) {
    return 'You have build $build';
  }

  @override
  String get updRowChecking => 'Looking for a new build';

  @override
  String updRowGetting(String build, String pct) {
    return 'Downloading build $build: $pct%';
  }

  @override
  String updRowReady(String build) {
    return 'Build $build is ready to install';
  }

  @override
  String get updRowProblem => 'Could not update. Tap to try again';

  @override
  String get updRowOff => 'Only builds from GitHub update here';

  @override
  String get updTitle => 'App update';

  @override
  String updNewTitle(String build) {
    return 'New build $build';
  }

  @override
  String get updChecking => 'Looking for a new build...';

  @override
  String updUpToDate(String build) {
    return 'You have the newest build, $build.';
  }

  @override
  String updGettingMb(String done, String total) {
    return '$done of $total MB downloaded';
  }

  @override
  String get updGettingNote =>
      'You can close this. The download goes on while the app is open.';

  @override
  String get updReadyBody =>
      'It is downloaded and checked. Save your work first: the app closes while the phone installs it. Then tap Update on the phone\'s screen.';

  @override
  String get updAllowBody =>
      'The phone asks once. Turn on \"Allow from this source\" for Shop Manager, then come back here.';

  @override
  String get updInstall => 'Install';

  @override
  String get updLater => 'Later';

  @override
  String get updClose => 'Close';

  @override
  String get updTryAgain => 'Try again';

  @override
  String get updOpenSetting => 'Open setting';

  @override
  String get updNoInternet =>
      'No internet. The app tries again when the phone is back online.';

  @override
  String get updCheckFailed =>
      'Could not check for a new build. Try again in a while.';

  @override
  String get updDownloadFailed =>
      'The download stopped. Tap Try again. It goes on from where it stopped.';

  @override
  String get updBadFile =>
      'The downloaded file was broken, so it was deleted. Tap Try again.';

  @override
  String updNoSpace(String mb) {
    return 'The phone needs $mb MB more free space. Free some space, then tap Try again.';
  }

  @override
  String get updInstallFailed =>
      'The phone\'s install screen did not open. Tap Try again.';

  @override
  String get updOff =>
      'This is a test build, not from GitHub, so it does not update here.';

  @override
  String get openSaved => 'Open';

  @override
  String get promiseToday => 'Today';

  @override
  String get promiseTomorrow => 'Tomorrow';

  @override
  String promiseInDays(int n) {
    return '$n days';
  }

  @override
  String get promiseWeek => '1 week';

  @override
  String technicianNotLinked(String name) {
    return '$name (not linked)';
  }

  @override
  String get technicianChange => 'Change';

  @override
  String technicianChanged(String name) {
    return 'Technician: $name';
  }

  @override
  String get technicianPickHint =>
      'Their phone gets this job\'s reminders and alarms.';

  @override
  String get reminderMorningMineTitle => 'Your repairs today';

  @override
  String alarmHourTitle(String device) {
    return 'Due in 1 hour: $device';
  }

  @override
  String alarmDueTitle(String device) {
    return 'Due now, not ready: $device';
  }

  @override
  String assignedTitle(String device) {
    return 'New repair for you: $device';
  }

  @override
  String assignedBody(String customer, String when) {
    return '$customer · due $when';
  }

  @override
  String get settingsRepairAlarms => 'Repair alarms';

  @override
  String get settingsRepairAlarmsHelp =>
      'On each technician\'s phone: an alert when a repair is given to them, an alarm an hour before it is promised, and another when it is due and not ready. A repair with no technician rings on the admins\' phones.';

  @override
  String get notSigned => 'Not signed';

  @override
  String agreedOn(String date) {
    return 'Agreed on $date';
  }

  @override
  String get notAgreed => 'Not agreed';

  @override
  String get idNotChecked => 'ID not checked';

  @override
  String technicianMe(String name) {
    return '$name (me)';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get pickTimeTitle => 'Pick a time';

  @override
  String get pickTimeDone => 'Done';

  @override
  String get pickTimeButton => 'Time';

  @override
  String get historyTitle => 'History';

  @override
  String get historyReceived => 'Taken in';

  @override
  String historyTechnician(String name) {
    return 'Given to $name';
  }

  @override
  String get historyTechnicianNone => 'Technician removed';

  @override
  String historyStatus(String status) {
    return 'Status: $status';
  }

  @override
  String historyPrice(String amount) {
    return 'Final price $amount';
  }

  @override
  String get historyHandedBack => 'Handed back';

  @override
  String historyHandedBackPaid(String amount) {
    return 'Handed back · $amount collected';
  }

  @override
  String get historyReturned => 'Returned unrepaired';

  @override
  String historyBy(String name) {
    return 'by $name';
  }

  @override
  String get tabMyJobs => 'My jobs';

  @override
  String readyTitle(String device) {
    return 'Ready: $device';
  }

  @override
  String readyBody(String customer, String by) {
    return '$customer · made ready by $by';
  }

  @override
  String reportBestDay(String day, String amount) {
    return 'Best day $day · $amount';
  }

  @override
  String get reportTapDay => 'Tap a day to see it';

  @override
  String reportDayLine(String day, String amount, String bills) {
    return '$day · $amount · $bills';
  }

  @override
  String get reportWhatTheyMean => 'What these figures mean';

  @override
  String reportWeekOf(String day) {
    return 'Week of $day';
  }

  @override
  String reportPhonesSoldFor(String sold, String cost) {
    return 'Phones sold for $sold · cost $cost';
  }

  @override
  String get tileFromStock => 'Phone';

  @override
  String get tileProduct => 'Product';

  @override
  String get tileOtherItem => 'Other item';

  @override
  String get tileRepair => 'Repair';

  @override
  String get tileRepairDone => 'Repair done';

  @override
  String get tileLabel => 'Label';

  @override
  String tileLabelNumber(String number) {
    return 'Label $number';
  }

  @override
  String get tileDeclaration => 'Declaration';

  @override
  String get soldElsewhere => 'Sold elsewhere (no bill)';

  @override
  String get repairDoneTitle => 'Repair done: back on the shelf';

  @override
  String get repairDoneCost => 'What the repair cost';

  @override
  String get repairDoneWhat => 'What was done';

  @override
  String repairDoneCostNow(String amount) {
    return 'The phone now costs you $amount';
  }

  @override
  String repairDoneFromJob(String amount) {
    return 'Parts and work on its repair job: $amount, added to its cost';
  }

  @override
  String get repairDoneOtherCost => 'Anything else it cost';

  @override
  String get repairDonePrice => 'Selling price';

  @override
  String get repairDonePriceHint =>
      'Old price plus the repair, so the profit stays the same';

  @override
  String repairDoneProfit(String amount) {
    return 'Profit at this price: $amount';
  }

  @override
  String get repairDoneSave => 'Save and put on the shelf';

  @override
  String get repairDoneWhatNeeded => 'Say what was done';

  @override
  String get repairDonePriceNeeded => 'A selling price is needed';

  @override
  String alarmLateTitle(String device) {
    return 'Late, not ready: $device';
  }

  @override
  String get photoShrinking => 'Making it smaller…';

  @override
  String get photoUploadingStart => 'Uploading…';

  @override
  String photoUploading(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get photoSaved => 'Photo saved';

  @override
  String get photoTitle => 'Photo';

  @override
  String get photoZoomHint => 'Pinch or double-tap to zoom';

  @override
  String get photoDetails => 'Details';

  @override
  String get photoFileSize => 'File size';

  @override
  String get photoPixels => 'Picture size';

  @override
  String get photoTakenAt => 'Taken';

  @override
  String get photoTakenBy => 'Taken by';

  @override
  String get photoFrom => 'From';

  @override
  String get photoFromCamera => 'Camera';

  @override
  String get photoFromGallery => 'Gallery';

  @override
  String get photoOriginalSize => 'Before shrinking';

  @override
  String get photoPrivate => 'Only this shop\'s staff can see it';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoLoadFailed =>
      'This photo could not be loaded. Check the internet and try again.';

  @override
  String get sendToRepairTitle => 'Send to repair';

  @override
  String get sendToRepairWhat => 'What is wrong';

  @override
  String get sendToRepairBy => 'Ready by';

  @override
  String get sendToRepairNeedWhat => 'Pick at least one fault';

  @override
  String get sendToRepairSave => 'Send to Repairs';

  @override
  String get shopStockCustomer => 'Shop stock';

  @override
  String get sentToRepair => 'Sent to Repairs';

  @override
  String get stockRepairNeedsChecks => 'Tick the checklist on its repair first';

  @override
  String get stockChecksDone => 'Checks done';

  @override
  String get stockRepairChecked =>
      'Checks done. Tap Repair done to add the cost and price.';

  @override
  String get stockDoChecks => 'Do the checks';

  @override
  String get stockOpenPhone => 'Open the phone';

  @override
  String get reasonReturned => 'Customer returned it';

  @override
  String get reasonWrongItem => 'Wrong item';

  @override
  String get reasonBillMistake => 'Mistake on the bill';

  @override
  String get refundGivenBack => 'Given back';

  @override
  String get refundNeedAmount => 'Say how much is given back (0 if nothing)';

  @override
  String refundShopKeeps(String amount) {
    return 'The shop keeps $amount';
  }

  @override
  String refundTooMuch(String amount) {
    return 'Not more than was paid: $amount';
  }

  @override
  String get figKept => 'Kept on returns';

  @override
  String get figKeptNote =>
      'Bills taken back where less was given back than was paid';

  @override
  String get paidNowLabel => 'Paid now';

  @override
  String get paidNowHelp =>
      'Leave empty if paid in full. Less is an advance; the rest is paid from the phone\'s page.';

  @override
  String get paySeller => 'Pay seller';

  @override
  String get paySellerTitle => 'Pay the seller';

  @override
  String get paidSeller => 'Paid to the seller';

  @override
  String get reportPhonesBought => 'Phones bought (paid to sellers)';

  @override
  String get reportOwedToSellers => 'Still owed to sellers';

  @override
  String balanceToSeller(String amount) {
    return 'To pay the seller later: $amount';
  }

  @override
  String owedToSellerLine(String amount) {
    return 'Owed to the seller: $amount';
  }

  @override
  String paySellerTooMuch(String amount) {
    return 'Not more than is owed: $amount';
  }

  @override
  String get amountNeeded => 'Type the amount';

  @override
  String get setGroupMoney => 'Money';

  @override
  String get setDiscounts => 'Discounts';

  @override
  String get setDiscountsNone => 'None';

  @override
  String get setDiscountsHint =>
      'Picked on a bill with one tap: the percent comes off every line.';

  @override
  String get setDiscountAdd => 'Add a discount';

  @override
  String get setDiscountName => 'Name (Family, Friends…)';

  @override
  String get setDiscountPercent => 'Percent off';

  @override
  String get setDiscountNeedName => 'A name is needed';

  @override
  String get setDiscountNeedPercent => '1 to 90%';

  @override
  String get setRewards => 'Wallet points';

  @override
  String get setRewardsOff => 'Off';

  @override
  String get setRewardsHint =>
      'A customer who is saved earns points on what they pay. The points go into their wallet as money off a later bill. Leave \'For every\' empty to turn points off.';

  @override
  String get setRewardEvery => 'For every (₹ paid)';

  @override
  String get setRewardPoints => 'Points earned';

  @override
  String get setRewardValue => '1 point = ₹';

  @override
  String get saved => 'Saved';

  @override
  String get discountFor => 'Discount for';

  @override
  String get discountNone => 'None';

  @override
  String setRewardsExample(String amount) {
    return 'A ₹1,000 bill earns $amount on the wallet';
  }

  @override
  String walletEarned(String amount) {
    return '$amount added to the wallet';
  }

  @override
  String setRewardsRule(String every, String points, String value) {
    return '₹$every = $points pt, 1 pt = ₹$value';
  }

  @override
  String get readTapTheRight =>
      'More than one number was read. Tap the right one.';

  @override
  String get changePrice => 'Change price or discount';

  @override
  String get removeLine => 'Remove from the bill';

  @override
  String get priceEach => 'Price each';

  @override
  String get priceNeeded => 'A price is needed';

  @override
  String lineTotalIs(String amount) {
    return 'This line: $amount';
  }

  @override
  String get walletCreditIsFree =>
      'No money is taken here: this is credit the shop gives. Money paid in goes through a bill.';

  @override
  String get walletNothingBack => 'Nothing handed back';

  @override
  String get walletCashBack => 'Cash back';

  @override
  String get walletUpiBack => 'UPI back';

  @override
  String get discardBillTitle => 'Throw this bill away?';

  @override
  String get discardBillBody => 'The customer and the items on it are lost.';

  @override
  String get givenBackLabel => 'Given back';

  @override
  String get wholeNumbersOnly => 'Whole numbers only';

  @override
  String get changeGivenBack => 'Change given back';

  @override
  String financePays(String company) {
    return '$company pays';
  }

  @override
  String get refundSameWays => 'Back the way it came';

  @override
  String get notThisCustomer => 'Not this customer';

  @override
  String get pointsOffHint =>
      'Wallet points are off. The owner can turn them on in Settings > Money.';

  @override
  String get pointsNeedCustomer =>
      'Points go to a customer with a record: pick them by their number.';

  @override
  String pointsThisBill(String amount) {
    return 'This bill puts $amount on their wallet';
  }

  @override
  String get addAnotherModel => 'Add another model';

  @override
  String get maximumBudget => 'Maximum budget';

  @override
  String get thankYouTitle => 'Say thank you on WhatsApp?';

  @override
  String get notNow => 'Not now';

  @override
  String get sendOnWhatsApp => 'Send on WhatsApp';

  @override
  String thankYouSale(String shop, String invoice, String amount) {
    return 'Thank you for shopping at $shop! Bill $invoice: $amount. We are happy to help any time.';
  }

  @override
  String thankYouPurchase(String shop, String phone, String amount) {
    return 'Thank you for selling your $phone to $shop. Paid to you: $amount.';
  }

  @override
  String get navAttendance => 'Attendance';

  @override
  String get attAbsent => 'Absent';

  @override
  String get attAddPunch => 'Add a punch by hand';

  @override
  String get attApprove => 'Approve';

  @override
  String get attApproved => 'approved';

  @override
  String get attAskOwnerTitle => 'Send to the owner';

  @override
  String get attByOwner => 'by the owner';

  @override
  String get attClearHours => 'Clear times';

  @override
  String get attCloses => 'Closes';

  @override
  String get attDaysWorked => 'Days worked';

  @override
  String get attForgot => 'Forgot to punch? Ask the owner';

  @override
  String get attFri => 'Fri';

  @override
  String get attGrace =>
      'Grace time: how many minutes after opening still count as on time?';

  @override
  String get attHalfDay => 'Half day';

  @override
  String get attHalfDayTitle => 'When does a day count as a half day?';

  @override
  String get attHalfDays => 'Half days';

  @override
  String get attHours => 'Hours';

  @override
  String get attHoursHint =>
      'Opening time is used to find who is late. Closing time is used to count overtime. If you leave them empty, nobody is marked late.';

  @override
  String get attHoursTitle => 'Opening and closing time';

  @override
  String get attIn => 'In';

  @override
  String get attLateAmount => 'Cut some money';

  @override
  String get attLateAmountBox => 'Money cut for each late day';

  @override
  String get attLateHalfDay => 'Cut half a day';

  @override
  String get attLateMarks => 'Late marks';

  @override
  String get attLateNone => 'Just note it';

  @override
  String get attLateTitle => 'What happens when someone is late?';

  @override
  String get attLocationCheck => 'Staff must be at the shop to punch';

  @override
  String get attLocationHint =>
      'The app looks at the phone\'s location only at the moment of a punch. It never tracks anyone.';

  @override
  String get attLocationTitle => 'Location';

  @override
  String get attMocked => 'A fake location was found. The punch was not saved.';

  @override
  String get attMon => 'Mon';

  @override
  String get attNextMonth => 'Next month';

  @override
  String get attNoFix =>
      'Could not find where you are. Turn on Location in your phone, then try again.';

  @override
  String get attNoPunches => 'No punches this month';

  @override
  String get attNoRequests => 'Nothing waiting';

  @override
  String get attNotInYet => 'Not in yet';

  @override
  String get attNotSet => 'Not set';

  @override
  String get attOff => 'Attendance is not switched on for this shop.';

  @override
  String get attOff2 => 'Off';

  @override
  String get attOpenDay => 'Open: no punch out';

  @override
  String get attOpenDays => 'Days without a punch out';

  @override
  String get attOpens => 'Opens';

  @override
  String get attOtherTime => 'Other time';

  @override
  String get attOut => 'Out';

  @override
  String get attOvertime => 'Overtime hours';

  @override
  String get attOvertimeBox => 'Money for each hour after closing';

  @override
  String get attOvertimeHint => 'Leave empty if you do not pay overtime.';

  @override
  String get attOvertimeTitle => 'Overtime';

  @override
  String get attPayDays26 => 'Salary ÷ 26';

  @override
  String get attPayDays30 => 'Salary ÷ 30';

  @override
  String get attPayDaysHint =>
      'For a monthly salary, the app divides it to find one day\'s pay (used for absent days and half days).';

  @override
  String get attPayDaysMonth => 'Salary ÷ days in that month';

  @override
  String get attPayDaysTitle => 'How much is one day of salary?';

  @override
  String get attPrevMonth => 'Previous month';

  @override
  String get attPunchIn => 'Punch in';

  @override
  String get attPunchOut => 'Punch out';

  @override
  String get attPunchedIn => 'Punched in';

  @override
  String get attPunchedOut => 'Punched out';

  @override
  String get attRadius => 'How far from the shop can staff punch?';

  @override
  String get attReasonForgot => 'Forgot to punch';

  @override
  String get attReasonNoLocation => 'The location could not be read';

  @override
  String get attReasonOffline => 'No internet: the time could not be checked';

  @override
  String get attReasonOutside => 'Not at the shop';

  @override
  String get attRefuse => 'Refuse';

  @override
  String get attRequests => 'Waiting for you';

  @override
  String get attSat => 'Sat';

  @override
  String get attSendToOwner => 'Send';

  @override
  String get attSentToOwner => 'Sent to the owner';

  @override
  String get attSettingsHint =>
      'Do these in order. Anything you skip stays off, and staff can still punch in and out.';

  @override
  String get attSpotNeeded =>
      'Set the shop spot first. Without it, the distance check cannot work.';

  @override
  String get attSpotSaved => 'Done. This is now the shop spot.';

  @override
  String get attSpotSet => 'Use where I am now as the shop spot';

  @override
  String get attSpotSetAgain => 'Change the shop spot to where I am now';

  @override
  String get attStrayOut => 'Out with no in';

  @override
  String get attSummary => 'This month';

  @override
  String get attSun => 'Sun';

  @override
  String get attThu => 'Thu';

  @override
  String get attTue => 'Tue';

  @override
  String get attVoid => 'Strike out';

  @override
  String get attVoidTitle => 'Strike out this punch?';

  @override
  String get attWed => 'Wed';

  @override
  String get attWeeklyOff => 'Weekly off';

  @override
  String get attWeeklyOffTitle => 'Weekly day off';

  @override
  String get attWhen => 'When';

  @override
  String get attWhoIsIn => 'Today';

  @override
  String get attTapForCalendar =>
      'Tap a name to see their month calendar and pay.';

  @override
  String attEveryNLate(int n) {
    return 'Every $n late marks';
  }

  @override
  String attInSince(String time) {
    return 'In since $time';
  }

  @override
  String attLateBy(int min) {
    return 'Late $min min';
  }

  @override
  String attMinutes(int n) {
    return '$n min';
  }

  @override
  String attOutAt(String time) {
    return 'Out at $time';
  }

  @override
  String attUnderHours(num h) {
    return 'Under $h h';
  }

  @override
  String attVoided(String why) {
    return 'struck out: $why';
  }

  @override
  String attWaitingOwner(int n) {
    return '$n waiting for the owner';
  }

  @override
  String get change => 'Change';

  @override
  String get salAddLine => 'Bonus or deduction';

  @override
  String get salAdvance => 'Advance';

  @override
  String get salAdvances => 'Advances this month';

  @override
  String get salBonus => 'Bonus (+)';

  @override
  String get salDaily => 'Daily';

  @override
  String get salDeduction => 'Deduction (−)';

  @override
  String get salGiveAdvance => 'Give an advance';

  @override
  String get salGross => 'Pay for the days worked';

  @override
  String get salHourly => 'Hourly';

  @override
  String get salLineWhat => 'What it is for';

  @override
  String get salMarkPaid => 'Mark paid';

  @override
  String get salMonthly => 'Monthly';

  @override
  String get salNegative => 'What comes off the pay came to more than the pay.';

  @override
  String get salNet => 'To pay';

  @override
  String get salNoRate => 'No pay set yet';

  @override
  String get salNotYet => 'Not worked out yet';

  @override
  String get salOvertime => 'Overtime';

  @override
  String get salRate => 'Rate';

  @override
  String get salSave => 'Save the month';

  @override
  String get salSetRate => 'Set the pay';

  @override
  String get salTitle => 'Salary';

  @override
  String salLate(int n) {
    return 'Late marks ($n)';
  }

  @override
  String salOpenDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days without a punch out: settle them first',
      one: '1 day without a punch out: settle it first',
    );
    return '$_temp0';
  }

  @override
  String salPaidOn(String day, String method) {
    return 'Paid $day · $method';
  }

  @override
  String salPayTitle(String amount) {
    return 'Pay $amount';
  }

  @override
  String salRateIs(String basis, String amount) {
    return '$basis: $amount';
  }

  @override
  String get patternDrawButton => 'Draw the pattern';

  @override
  String get patternRedraw => 'Draw again';

  @override
  String get patternFourDots => 'A pattern joins at least 4 dots';

  @override
  String get done => 'Done';

  @override
  String get imeiOffPhoneHint => 'Off the phone (*#06#), not the box';

  @override
  String get reasonNoParts => 'Parts not available';

  @override
  String get reasonCustomerDeclined => 'Customer did not want it';

  @override
  String get reasonCannotRepair => 'Cannot be repaired';

  @override
  String get reasonTooCostly => 'Too costly';

  @override
  String get reasonNewStock => 'New stock';

  @override
  String get reasonDamaged => 'Damaged';

  @override
  String get reasonLost => 'Lost';

  @override
  String get reasonCountedAgain => 'Counted again';

  @override
  String get reasonBackToSupplier => 'Back to the supplier';

  @override
  String get reasonGoodwill => 'Goodwill';

  @override
  String get reasonGift => 'Gift';

  @override
  String get reasonRefund => 'Refund';

  @override
  String get reasonCorrection => 'Correction';

  @override
  String get reasonWrongPerson => 'Wrong person';

  @override
  String get reasonWrongTime => 'Wrong time';

  @override
  String get reasonTappedTwice => 'Tapped twice';

  @override
  String get changeHowGiven => 'How was the change given?';

  @override
  String makeRoleQuestion(String name, String role) {
    return 'Make $name $role?';
  }

  @override
  String get makeAdminBody =>
      'They will see costs, profit and reports, and can change settings and staff.';

  @override
  String get makeStaffBody =>
      'They will no longer see reports or change settings and staff.';

  @override
  String get changeRole => 'Change';

  @override
  String memberActionsFor(String name) {
    return 'Options for $name';
  }

  @override
  String get discardChangesTitle => 'Throw away your changes?';

  @override
  String get discardChangesBody => 'What you changed here is not saved.';

  @override
  String get discardChangesYes => 'Throw away';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get reasonReturnedByCustomer => 'Returned by a customer';

  @override
  String rowDue(String date) {
    return 'Due $date';
  }

  @override
  String rowHandedBack(String date) {
    return 'Back $date';
  }

  @override
  String reportRefundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refunds',
      one: '1 refund',
    );
    return '$_temp0';
  }

  @override
  String historyPart(String part) {
    return 'Part used: $part';
  }

  @override
  String historyPartRemoved(String part) {
    return 'Part taken off: $part';
  }

  @override
  String get removePart => 'Take a part off';

  @override
  String get removePartTitle => 'Which part comes off?';

  @override
  String removePartBody(String part) {
    return '$part goes back on the shelf and off this job.';
  }

  @override
  String partRemovedSaved(String part) {
    return '$part put back on the shelf';
  }

  @override
  String belowCost(String amount) {
    return '$amount below cost';
  }

  @override
  String get saveInvite => 'Save invite';

  @override
  String get logoutQuestion => 'Log out of this phone?';

  @override
  String get logoutBody =>
      'You will need your email and password to come back in.';

  @override
  String get stayLoggedIn => 'Stay';

  @override
  String get advanceHowBack => 'How did the advance go back?';

  @override
  String labelSentAgain(String number) {
    return 'Label $number sent to the printer again';
  }

  @override
  String labelAssignedSent(String number) {
    return 'Label $number assigned and sent to the printer';
  }

  @override
  String labelStillIs(String problem, String number) {
    return '$problem — the label is still $number';
  }

  @override
  String withdrawInviteQuestion(String email) {
    return 'Withdraw the invite for $email?';
  }

  @override
  String get reasonAddedByMistake => 'Added by mistake';

  @override
  String get reasonPaidOut => 'Paid out to the customer';

  @override
  String get deleteAloneWarning =>
      'You are the only person in this shop. Nobody will be able to open it again. To keep it, invite somebody and make them admin first.';

  @override
  String deleteOwnerHandover(String name) {
    return 'The shop will belong to $name from now on.';
  }

  @override
  String get passwordNeededToDelete => 'Type your password to confirm';

  @override
  String taskGivenToLeaver(String name) {
    return '$name has left the shop — nobody sees this task now';
  }

  @override
  String removeOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tasks are given to them. They will show as given to somebody who has left until you give them to someone else.',
      one: '1 task is given to them. It will show as given to somebody who has left until you give it to someone else.',
    );
    return '$_temp0';
  }

  @override
  String personLeft(String name) {
    return '$name (left)';
  }

  @override
  String get staffSeeCostsOnHint =>
      'On: staff phones show what the shop paid and what it makes.';

  @override
  String countWithCancelled(int count, int cancelled) {
    return '$count · $cancelled cancelled';
  }

  @override
  String get recDelete => 'Delete';

  @override
  String get recHide => 'Hide';

  @override
  String get recUnhide => 'Show in lists again';

  @override
  String get recHiddenPill => 'Hidden from lists';

  @override
  String recDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get recDeleteBody =>
      'Nothing in the shop uses it, so it goes from every list. This cannot be undone.';

  @override
  String recHideTitle(String name) {
    return 'Hide $name?';
  }

  @override
  String get recHideBody =>
      'It is on bills or repairs, so it cannot be deleted. It is hidden from lists and pickers, and old bills can still open it. You can show it again from its page.';

  @override
  String recDeleted(String name) {
    return '$name deleted';
  }

  @override
  String recHidden(String name) {
    return '$name hidden from lists';
  }

  @override
  String get recChecking => 'Checking where it is used…';

  @override
  String get attUseTitle => 'Use attendance in this shop';

  @override
  String get attUseHint =>
      'Off: the punch card, the Attendance page and salary are hidden for everybody. Nothing recorded is lost.';

  @override
  String get askNameTitle => 'What is your name?';

  @override
  String get askNameBody =>
      'The shop sees it on bills, repairs and attendance, instead of your email.';

  @override
  String get askNameNeeded => 'Type your name';

  @override
  String salTitleFor(String month) {
    return 'Salary · $month';
  }

  @override
  String salCloses(String month, String name) {
    return 'This closes $month for $name: no more advances, bonuses or changes, unless you open it again.';
  }

  @override
  String salNotOver(String month) {
    return '$month is not over yet: the days still to come are not counted.';
  }

  @override
  String salOwesTitle(String name, String amount) {
    return '$name owes $amount';
  }

  @override
  String salOwesBody(String amount) {
    return 'What comes off the pay came to more than the pay. Nothing is paid: $amount is taken off next month\'s pay.';
  }

  @override
  String get salCarry => 'Carry to next month';

  @override
  String salCarriedOn(String date, String amount) {
    return 'Closed $date: $amount carried to next month';
  }

  @override
  String get salReopen => 'Open the month again';

  @override
  String salReopenTitle(String month) {
    return 'Open $month again?';
  }

  @override
  String get salReopenBody =>
      'What closing it wrote is taken back: the salary expense, or the amount carried to next month. You can change the month and close it again.';

  @override
  String get salRemoveAdvance => 'Remove this advance?';

  @override
  String salRemoveAdvanceBody(String amount, String date) {
    return '$amount on $date. It also comes off Expenses.';
  }

  @override
  String get salCarriedLine => 'Carried from last month';

  @override
  String get salSaved => 'Month saved';

  @override
  String get expenseLinked =>
      'This is part of a salary. Change or remove it on the Salary card: More > Attendance > the person.';

  @override
  String timeNotYet(String time) {
    return 'That time has not come yet. Pick $time or earlier.';
  }

  @override
  String get punchFuture =>
      'That time has not come yet: only what already happened is recorded.';

  @override
  String get punchRequestWaiting =>
      'The same request is already waiting for the owner.';

  @override
  String get punchSameAsPunch =>
      'A punch of that kind at that time is already there.';

  @override
  String get punchSameKindTwice =>
      'Already punched that way today: punch the other way first.';

  @override
  String get btTimeout =>
      'The printer did not answer in 30 seconds. Is it on, with paper, and near the phone?';

  @override
  String get printStopped => 'Printing stopped. Print it again from its page.';

  @override
  String get busyCancel => 'Cancel';

  @override
  String thankYouRepairBack(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'Hi $name, your $device (Order: $order) has been handed back to you. Thank you for choosing $shop. - $shop';
  }

  @override
  String thankYouRepairReturned(
    String name,
    String device,
    String order,
    String shop,
  ) {
    return 'Hi $name, your $device (Order: $order) has been returned to you without repair. Thank you for choosing $shop. - $shop';
  }

  @override
  String soldBeforeOn(String date) {
    return 'Sold before on $date: open that record';
  }

  @override
  String get attUseOnHint =>
      'On: staff punch in and out on Home; you see each person\'s month and salary in More > Attendance.';

  @override
  String attMonthOf(String name) {
    return 'Attendance · $name';
  }

  @override
  String get attOwnerForgot => 'Forgot to punch? Add it by hand';

  @override
  String get deleteAccountExplainNoShop =>
      'This deletes your login. It cannot be undone.';

  @override
  String get pickNew => 'New';

  @override
  String get pickNewTitle => 'Add a new one';

  @override
  String get pickNewHint =>
      'Saved to the shop\'s list in Settings and picked here.';

  @override
  String get newCategory => 'New category';

  @override
  String get financeRefLabel => 'Loan / App No';

  @override
  String get billDiscountButton => 'Discount on the whole bill';

  @override
  String billDiscountLine(String amount, String reason) {
    return 'Bill discount − $amount · $reason';
  }

  @override
  String get billDiscountAmount => 'Discount in rupees';

  @override
  String get billDiscountWhy => 'Why';

  @override
  String billDiscountTooMuch(String amount) {
    return 'It cannot be more than the bill ($amount)';
  }

  @override
  String get billDiscountNeedWhy => 'Say why — it goes on the bill\'s record';

  @override
  String get billDiscountRemove => 'Remove the bill discount';

  @override
  String get reasonRegularCustomer => 'Regular customer';

  @override
  String get reasonBargained => 'Bargained';

  @override
  String get reasonRoundOff => 'Round off';

  @override
  String get billDiscountBy => 'Bill discount';

  @override
  String get sellerIdAndPhoto => 'Seller\'s ID card and photo';

  @override
  String get sellerLivePhoto => 'Seller (camera)';

  @override
  String extraIdTitle(int n) {
    return 'ID proof $n';
  }

  @override
  String get extraIdPhoto => 'Photo of this ID';

  @override
  String get addAnotherId => 'Add another ID proof';

  @override
  String get attVoidedNoReason => 'struck out';

  @override
  String get salGrossMonthly => 'Monthly salary';

  @override
  String get salGrossMonthlyLess => 'Monthly salary, less days missed';

  @override
  String get salGrossDaily => 'Days worked × daily pay';

  @override
  String get salGrossHourly => 'Hours worked × hourly pay';

  @override
  String get formerStaff => 'Former staff';

  @override
  String get formerStaffHint =>
      'People who have left. Open one to see their month and pay what is owed.';

  @override
  String get formerUnnamed => 'Former staff member';

  @override
  String formerLeftOn(String date) {
    return 'Left on $date';
  }

  @override
  String get formerLeftUnknown => 'Left before this was kept';

  @override
  String get homeOwedToSellers => 'Owed to sellers';

  @override
  String homeOwedSellersCount(int n) {
    return '$n to pay';
  }

  @override
  String get owedToSellersNone => 'You owe no seller anything.';

  @override
  String get owedSellerUnnamed => 'Seller';

  @override
  String owedPhoneOfPrice(String owed, String price) {
    return '$owed left of $price';
  }

  @override
  String salJoinedOn(String date) {
    return 'Joined on $date. There is no pay for a month before that.';
  }

  @override
  String salLeftOn(String date) {
    return 'Left on $date. There is no pay for a month after that.';
  }

  @override
  String get salNoServiceMonth =>
      'This person was not in the shop this month. There is no pay.';

  @override
  String salBeforeJoining(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Before joining: $n days',
      one: 'Before joining: 1 day',
    );
    return '$_temp0';
  }

  @override
  String salAfterLeaving(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'After leaving: $n days',
      one: 'After leaving: 1 day',
    );
    return '$_temp0';
  }

  @override
  String get attPresent => 'Present';

  @override
  String get attLeave => 'Leave';

  @override
  String get attLeaveDays => 'Leave days';

  @override
  String get attMarkLeave => 'Mark as leave';

  @override
  String get attUnmarkLeave => 'Not on leave';

  @override
  String get attLeaveNeedsPay =>
      'Set this person\'s pay first, then you can mark leave.';

  @override
  String get attNoPunchDay => 'No punch on this day';

  @override
  String get attTapDay => 'Tap a day to see its punches.';

  @override
  String salAbsentCut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n absent days taken off',
      one: '1 absent day taken off',
    );
    return '$_temp0';
  }

  @override
  String salLeaveNotCut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n leave days, not taken off',
      one: '1 leave day, not taken off',
    );
    return '$_temp0';
  }

  @override
  String salLeaveUnpaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n leave days, not paid',
      one: '1 leave day, not paid',
    );
    return '$_temp0';
  }

  @override
  String get cannotReachTitle => 'Cannot reach the server';

  @override
  String cannotReachBody(String email) {
    return 'Signed in as $email. Your shop is safe. The app will try again by itself when the connection is back.';
  }

  @override
  String get cannotReachTrying => 'Trying…';

  @override
  String attRequestLeftOn(String date) {
    return 'Left the shop on $date';
  }

  @override
  String get attRequestLeft => 'Has left the shop';

  @override
  String attApprovedOn(String who) {
    return 'Approved. The punch is on $who\'s page.';
  }

  @override
  String attApprovedLeft(String who) {
    return 'Approved. $who has left, so the punch is on their page under Staff > Former staff.';
  }

  @override
  String attSummaryFor(String month) {
    return 'Summary · $month';
  }

  @override
  String attNoPunchesIn(String month) {
    return 'No punches in $month';
  }

  @override
  String salRemoveAdvanceOf(String amount) {
    return 'Remove the advance of $amount';
  }

  @override
  String salCarriedFromLast(String amount) {
    return '$amount carried from last month is taken off this month.';
  }

  @override
  String get tellCustomerTitle => 'Tell the customer on WhatsApp?';

  @override
  String get attCouldNotLoad => 'Attendance could not be loaded';

  @override
  String get payCouldNotLoad => 'Pay could not be loaded';

  @override
  String get locOffTitle => 'Location is turned off';

  @override
  String get locOffBody =>
      'Turn on location in the phone\'s settings, so the punch can show you are at the shop. Tap the button: we take you there, and punch when you come back.';

  @override
  String get locDeniedTitle => 'Location is not allowed for this app';

  @override
  String get locDeniedBody =>
      'Allow location for this app in the phone\'s settings (Permissions, Location). Tap the button: we take you there, and punch when you come back.';

  @override
  String get locFailedTitle => 'The location could not be read';

  @override
  String get locFailedBody =>
      'Go near a window or outside, make sure location is on, then try again.';

  @override
  String get locOpenSettings => 'Turn on location';

  @override
  String get locSendOwner => 'Send to the owner instead';

  @override
  String get homeFlipTooltip => 'Flip the card';

  @override
  String get homeBackMonth => 'This month';

  @override
  String get homeBackWork => 'Today\'s work';

  @override
  String get homeBackSales => 'Bills';

  @override
  String get homeBackRepairs => 'Repairs delivered';

  @override
  String get homeBackMoneyOut => 'Money out';

  @override
  String get homeBackOwed => 'Owed by customers';

  @override
  String get homeBackReports => 'Open reports';

  @override
  String get stepStart => 'Start the repair';

  @override
  String get stepResumeParts => 'Parts arrived: back to work';

  @override
  String get stepResumeApproval => 'Customer said yes: back to work';

  @override
  String get moreButton => 'More';

  @override
  String get moreRepairTitle => 'More for this repair';

  @override
  String get moreBillTitle => 'More for this bill';

  @override
  String get morePhoneTitle => 'More for this phone';

  @override
  String get moreCustomerTitle => 'More for this customer';

  @override
  String get moreProductTitle => 'More for this product';

  @override
  String get moreEnquiryTitle => 'More for this enquiry';

  @override
  String get busyFindingLocation => 'Finding your location…';

  @override
  String get busySavingPunch => 'Saving your punch…';

  @override
  String get busyCreatingShop => 'Creating your shop…';

  @override
  String get busySigningIn => 'Signing in…';

  @override
  String get busyCreatingAccount => 'Creating your account…';

  @override
  String get busyDeleting => 'Deleting…';

  @override
  String get attLoadingDay => 'Checking your day…';

  @override
  String get photoSavingToRecord => 'Adding it to the record…';

  @override
  String photoStep(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get productStockSection => 'How many you have';

  @override
  String get openingStockLabel => 'Opening stock: how many you have now';

  @override
  String get openingStockHelp =>
      'Recorded as the first delivery, so the history says where the stock started.';

  @override
  String get reasonOpeningStock => 'Opening stock';

  @override
  String get reorderQuantityLabel => 'Order this many';

  @override
  String get reorderQuantityHelp =>
      'How many to ask the supplier for when it runs low. Empty: enough to get back above the reorder level.';

  @override
  String get supplierPhoneLabel => 'Supplier\'s WhatsApp number';

  @override
  String get supplierPhoneHelp =>
      'Saved with the supplier, so a low-stock message goes to them in one tap.';

  @override
  String get enterValidNumber => 'Enter a valid mobile number';

  @override
  String get contactAddSupplier => 'Add supplier';

  @override
  String get contactEditSupplier => 'Edit supplier';

  @override
  String get contactAddOutside => 'Add outside person';

  @override
  String get contactEditOutside => 'Edit outside person';

  @override
  String get contactPhoneOptional => 'Mobile number';

  @override
  String get contactNote => 'Note';

  @override
  String get contactNameNeeded => 'Type a name';

  @override
  String contactNameTaken(String name) {
    return '$name is already on your list. Open their card to change it.';
  }

  @override
  String get contactNameFixed =>
      'The name stays the same, so their old bills and repairs still match.';

  @override
  String contactSaved(String name) {
    return '$name is saved.';
  }

  @override
  String get usualPricesTitle => 'Usual prices';

  @override
  String get usualPricesNone =>
      'No usual prices yet. Add one here, or the app remembers one from a repair.';

  @override
  String get usualPriceHelp => 'Tap a price to change it or take it off.';

  @override
  String get usualPriceAdd => 'Add usual price';

  @override
  String get usualPriceChange => 'Change usual price';

  @override
  String get usualPriceProblem => 'Problem';

  @override
  String get usualPriceProblemHint => 'Like Display change. Join two with +';

  @override
  String get usualPricePrice => 'Price';

  @override
  String get usualPriceNeedsProblem => 'Type the problem';

  @override
  String get usualPriceNeedsPrice => 'Type a price';

  @override
  String usualPriceFor(String person, String price, String problem) {
    return 'Usually $price with $person for $problem.';
  }

  @override
  String usualPriceUse(String price) {
    return 'Use $price';
  }

  @override
  String usualPriceKeep(String price, String person, String problem) {
    return 'Remember $price as $person\'s price for $problem next time';
  }

  @override
  String messageSupplierName(Object supplier) {
    return 'Message $supplier';
  }

  @override
  String lowStockAskLine(int have, String supplier, int qty) {
    return 'Only $have left. Ask $supplier for $qty?';
  }

  @override
  String outOfStockAskLine(String supplier, int qty) {
    return 'Out of stock. Ask $supplier for $qty?';
  }

  @override
  String get messageYourSuppliers => 'Message your suppliers';

  @override
  String supplierItemsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get supplierAddNumber => 'Add their number';

  @override
  String get noSupplierOnProduct =>
      'No supplier on this product yet. Add one when you edit it.';

  @override
  String receivedFromSupplier(String supplier) {
    return 'Received from $supplier';
  }

  @override
  String get fromWhichSupplier => 'From which supplier?';

  @override
  String get noSupplierGroup => 'No supplier saved';

  @override
  String get locAllow => 'Allow location';

  @override
  String get notSentToRepair => 'not sent to repair (use Repair on its page)';

  @override
  String get benchTitle => 'On the bench in Repairs';

  @override
  String get benchNoJob =>
      'Marked as being repaired, but there is no repair job for it.';

  @override
  String get benchOpenJob => 'Open the repair job';

  @override
  String get benchMakeJob => 'Make the repair job';

  @override
  String get benchNoTechnician => 'No technician yet';

  @override
  String get stockPhoneCardTitle => 'The shop\'s own phone';

  @override
  String get stockPhoneCardHint =>
      'When it is repaired it goes back on the shelf.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get busyGoogle => 'Opening Google…';

  @override
  String get orDivider => 'or';

  @override
  String get photoTaken => 'Photo taken';

  @override
  String get photoRetake => 'Retake';

  @override
  String get idProofOnFile => 'ID proof on file';

  @override
  String idProofFrom(String date) {
    return 'From the phone bought on $date';
  }

  @override
  String get handOverCostsHint =>
      'What this job cost the shop (only you see this)';

  @override
  String get editCosts => 'Add or change costs';

  @override
  String get someone => 'Someone';

  @override
  String newsRepairTitle(String device) {
    return 'New repair: $device';
  }

  @override
  String newsRepairBody(String customer, String by) {
    return '$customer · taken in by $by';
  }

  @override
  String newsHandsetTitle(String device) {
    return 'Phone bought: $device';
  }

  @override
  String newsHandsetBody(String seller, String by) {
    return '$seller · bought in by $by';
  }

  @override
  String newsHandsetBodyNoSeller(String by) {
    return 'Bought in by $by';
  }

  @override
  String newsMatchTitle(String customer) {
    return 'A phone came in for $customer';
  }

  @override
  String newsMatchBody(String phone, String asked) {
    return '$phone · they asked about a $asked. Give them a call.';
  }

  @override
  String newsMaybeTitle(String customer) {
    return 'A phone may suit $customer';
  }

  @override
  String newsMaybeBody(String phone, String asked) {
    return '$phone · they asked about a $asked. Have a look first.';
  }

  @override
  String newsBillTitle(String invoice) {
    return 'New bill $invoice';
  }

  @override
  String newsBillBody(String customer, String by) {
    return '$customer · billed by $by';
  }

  @override
  String newsRequestTitle(String name) {
    return '$name sent a punch request';
  }

  @override
  String get newsRequestBody => 'Open Attendance to approve or refuse';

  @override
  String get newsRequestApproved => 'Your punch request was approved';

  @override
  String get newsRequestRefused => 'Your punch request was refused';

  @override
  String get newsRequestAnswerBody => 'Open Attendance to see it';

  @override
  String get notifCheckTitle => 'Check notifications on this phone';

  @override
  String get notifAllowed => 'Notifications are allowed';

  @override
  String get notifBlocked => 'Notifications are blocked — alarms cannot ring';

  @override
  String get notifAllowButton => 'Allow notifications';

  @override
  String get notifOpenSettings => 'Open phone settings';

  @override
  String get notifExactOn => 'Alarms ring at the exact minute';

  @override
  String get notifExactOff => 'Alarms may come a few minutes late';

  @override
  String get notifExactButton => 'Allow exact alarms';

  @override
  String get notifBatteryNote =>
      'On some phones (Realme, Oppo, Xiaomi, Vivo, Samsung) the phone stops alarms to save battery. Open this app\'s battery settings, choose \"Unrestricted\" or \"No restrictions\", and allow auto-start.';

  @override
  String get notifTestNow => 'Send a test notification';

  @override
  String get notifTestAlarm => 'Test the alarm (rings in 1 minute)';

  @override
  String get notifTestTitle => 'Test notification';

  @override
  String get notifTestBody =>
      'If you see and hear this, notifications work on this phone.';

  @override
  String get notifTestAlarmTitle => 'Test alarm';

  @override
  String get notifTestAlarmBody => 'This is how a repair alarm sounds.';

  @override
  String get notifTestAlarmSet =>
      'Alarm set. Lock the phone and wait one minute.';

  @override
  String get notifTestAlarmFail => 'Could not set the alarm on this phone';

  @override
  String get notifUnavailable => 'Notifications are only on the phone app';

  @override
  String get navSuppliers => 'Suppliers';

  @override
  String get suppliersNothingOwed => 'Nothing owed to suppliers';

  @override
  String get suppliersNone =>
      'No supplier purchases yet. Add one here, or receive stock on a product and say what it cost.';

  @override
  String get supplierBought => 'Bought';

  @override
  String get supplierPaid => 'Paid';

  @override
  String get supplierOwed => 'Owed';

  @override
  String supplierOwedSince(String date) {
    return 'Owed since $date';
  }

  @override
  String get supplierPurchaseWord => 'Purchase';

  @override
  String get supplierSettled => 'Settled';

  @override
  String get supplierPaymentsTitle => 'Payments';

  @override
  String get supplierNoPayments => 'Nothing paid yet';

  @override
  String get paySupplier => 'Pay supplier';

  @override
  String supplierStillOwed(String supplier, String amount) {
    return '$supplier: $amount still owed';
  }

  @override
  String get supplierPayAmount => 'Amount paid';

  @override
  String get supplierPaymentSaved => 'Payment saved';

  @override
  String get supplierPurchaseSaved => 'Purchase saved';

  @override
  String get purchaseSupplier => 'Supplier';

  @override
  String get purchaseAmount => 'What it came to';

  @override
  String get purchasePaidNow => 'Paid now';

  @override
  String get purchasePaidNowHelp =>
      'Leave empty if nothing was paid yet — the rest stays owed until you pay it';

  @override
  String get purchaseInvoice => 'Bill number';

  @override
  String get purchaseNeedSupplier => 'Pick the supplier';

  @override
  String get purchasePaidTooMuch => 'More than the purchase came to';

  @override
  String get purchaseSave => 'Save purchase';

  @override
  String get homeOwedSuppliers => 'Owed to suppliers';

  @override
  String get receiveCostTitle => 'What this delivery cost';

  @override
  String get receiveCostHelp => 'Adds it to what you owe the supplier';

  @override
  String get reportCashBookTitle => 'Money in & out';

  @override
  String get cashBookIn => 'Money in';

  @override
  String get cashBookOut => 'Money out';

  @override
  String get cashBookNet => 'Left over';

  @override
  String get cashBookByMethod => 'How it moved';

  @override
  String get cashBookColIn => 'In';

  @override
  String get cashBookColOut => 'Out';

  @override
  String get cashBookColNet => 'Net';

  @override
  String cashBookCheck(String moneyIn, String moneyOut, String net, int count) {
    return '$moneyIn in − $moneyOut out = $net · $count entries';
  }

  @override
  String get cashBookByDay => 'Day by day';

  @override
  String cashBookAllDays(int count) {
    return 'Show all $count days';
  }

  @override
  String get cashBookEveryEntry => 'See every entry';

  @override
  String get cashBookFilterAll => 'All';

  @override
  String get cashBookNone => 'No money moved in this period.';

  @override
  String get cashBookFinanceHint =>
      'The finance company\'s share counts as money in, but it is not in your drawer or bank until they pay you.';

  @override
  String get cashSourceBillPaid => 'Bill paid';

  @override
  String get cashSourceBillBalance => 'Balance collected';

  @override
  String get cashSourceFinanced => 'Finance company\'s share';

  @override
  String get cashSourceRepair => 'Repair payment';

  @override
  String get cashSourceRepairBack => 'Change given back';

  @override
  String get cashSourceBillRefund => 'Bill refund';

  @override
  String get cashSourceExpense => 'Expense';

  @override
  String get cashSourcePhone => 'Phone bought';

  @override
  String get cashSourceSupplier => 'Supplier payment';

  @override
  String get notSettledTitle => 'Not settled yet';

  @override
  String get notSettledOwedToYou => 'Customers owe you';

  @override
  String get notSettledFinance => 'Finance companies owe you (this period)';

  @override
  String get notSettledSellers => 'You owe phone sellers';

  @override
  String get notSettledSuppliers => 'You owe suppliers';

  @override
  String get notSettledAdvances => 'Advances held on repairs in the shop';

  @override
  String get notSettledWallet => 'Wallet credit owed to customers';

  @override
  String get notSettledNothing => 'Everything is settled.';

  @override
  String notSettledRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get costsNoPaymentTitle => 'Costs with no payment record';

  @override
  String get costsNoPaymentHelp =>
      'These are costs written on repairs and phones. Nothing says when or how they were paid, so they are not in Money out. If cash was paid for them, add it as an expense so it shows.';

  @override
  String get costRepairRaw => 'Repair raw material';

  @override
  String get costRepairOutside => 'Repair outside labour';

  @override
  String get costPhoneRepairs => 'Phone repairs & other costs';

  @override
  String get exportLedger => 'Money in & out, as a spreadsheet (CSV)';

  @override
  String get handOverPaidFull => 'Paid in full';

  @override
  String get handOverPartDue => 'Part now, rest due';

  @override
  String get handOverPayingNow => 'They pay now';

  @override
  String handOverLeftDue(String amount) {
    return 'Left due: $amount';
  }

  @override
  String get handOverLeftDueHint =>
      'The rest stays on their account. Collect it later from the repair page or Due payments.';

  @override
  String handOverLeaveDue(String amount) {
    return 'Hand over · $amount left due';
  }

  @override
  String get handOverPaidTooMuch => 'That is more than is owed';

  @override
  String collectDueButton(String amount) {
    return 'Collect $amount due';
  }

  @override
  String get collectDueTitle => 'Collect a due payment';

  @override
  String get collectDueAmount => 'Amount collected';

  @override
  String get collectDueSaved => 'Payment recorded';

  @override
  String get ledgerDueCollected => 'Due collected';

  @override
  String get ledgerStillDue => 'Still due';

  @override
  String get dueRepairsHeading => 'Repair balances';

  @override
  String dueOnRepair(String amount, String job) {
    return '$amount due on $job';
  }

  @override
  String waRepairDueReminder(
    String name,
    String amount,
    String job,
    String shop,
  ) {
    return 'Hello $name, a gentle reminder that $amount is still pending on your repair $job. - $shop';
  }

  @override
  String get customerSearchLabel => 'Find a customer';

  @override
  String get customerSearchHint => 'Type a name or number';

  @override
  String get customerSearchNobody =>
      'Nobody found. Type their number below to add them.';

  @override
  String get notifAskedAtOpen =>
      'These are asked when the app opens. If you missed one, or your phone did not show the question, allow it here.';

  @override
  String get notifWhereNotif =>
      'If the button does nothing: phone Settings > Apps > this app > Notifications > turn on \"Allow notifications\".';

  @override
  String get notifWhereExact =>
      'If the button does nothing (Oppo, Realme and some others hide this page): phone Settings > Apps > this app > look for \"Alarms & reminders\" and turn it on. Or Settings > Apps > Special app access > Alarms & reminders > this app. Without it, alarms come a few minutes late.';

  @override
  String get notifWhereBattery =>
      'Battery (the phone cannot tell the app this one, so check it yourself): phone Settings > Battery > this app > \"Unrestricted\" / \"Allow background activity\". On Oppo/Realme also Settings > Apps > this app > \"Auto-start\" on.';

  @override
  String get setPrintDetails => 'Bill and print details';

  @override
  String get printDetailsSub => 'Logo, hours, terms, warranty wording';

  @override
  String get printDetailsHint =>
      'What your printed bills, job sheets and purchase forms say besides the shop\'s name and address (those are in Shop details). If you leave a box empty, the standard words are printed.';

  @override
  String get printLogoTitle => 'Shop logo';

  @override
  String get printLogoHint =>
      'Printed at the top left of every bill and sheet. A square picture works best.';

  @override
  String get printLogoNone => 'No logo yet';

  @override
  String get printLogoGallery => 'Choose picture';

  @override
  String get printLogoCamera => 'Take photo';

  @override
  String get printLogoRemove => 'Remove logo';

  @override
  String get printLogoSaved => 'Logo saved';

  @override
  String get printLogoRemoved => 'Logo removed';

  @override
  String printLogoFailed(String error) {
    return 'Could not save the logo. $error';
  }

  @override
  String get printHours => 'Business hours';

  @override
  String get printHoursHint =>
      'For example 10:00 AM - 9:00 PM. Left empty: not printed.';

  @override
  String get printWatermarkOn => 'Faint watermark behind the page';

  @override
  String get printWatermark => 'Watermark text';

  @override
  String get printWatermarkHint => 'Left empty: the shop\'s name';

  @override
  String get printFooter => 'Message at the foot of a bill';

  @override
  String get printFooterHint => 'Left empty: Thank you for your business!';

  @override
  String get printTechLabel => 'Technician\'s title on job sheets';

  @override
  String get printTechLabelHint => 'Left empty: Repair Engineer';

  @override
  String get printWarrantyText => 'Warranty wording on the repair bill';

  @override
  String get printInvoiceTerms => 'Terms under a sale bill';

  @override
  String get printServiceTerms => 'Terms on the repair job sheet';

  @override
  String get printPurchaseTerms => 'Seller\'s declaration when you buy a phone';

  @override
  String get printTermsHint => 'One point on each line. Empty prints none.';

  @override
  String get printUseStandard => 'Use the standard wording';

  @override
  String get printSave => 'Save print details';

  @override
  String get printSaved => 'Print details saved';

  @override
  String get printPreview => 'See a sample bill';

  @override
  String get purchaseForWhat => 'Paid for what (adds to stock)';

  @override
  String get purchaseForWhatHint =>
      'Pick a product you already have, or add a new one. What you bought goes into its stock.';

  @override
  String purchaseProductNew(String name) {
    return 'New product: $name';
  }

  @override
  String get purchaseQuantity => 'How many bought';

  @override
  String get purchaseNeedQuantity => 'Enter how many were bought (1 or more)';

  @override
  String get purchaseSellingPrice => 'Selling price of one';

  @override
  String get purchaseNeedSelling => 'A new product needs its selling price';

  @override
  String purchaseStockAdded(int quantity, String name) {
    return 'Purchase saved. $quantity added to $name';
  }

  @override
  String get purchaseStockFailed =>
      'Purchase saved, but the stock was not added. Receive it on the product\'s page.';

  @override
  String get optionOutsideLabour => 'Outside labour people';

  @override
  String get hintOutsideLabour =>
      'Offered when you pay someone for outside work on a repair.';

  @override
  String get cashSourceOutsideLabour => 'Outside labour paid';

  @override
  String get outsideLabourPerson => 'Outside work done by';

  @override
  String get outsideLabourPaidSoFar => 'Paid to them';

  @override
  String get outsideLabourStillOwed => 'Still to pay them';

  @override
  String get outsideLabourPayButton => 'Pay outside labour';

  @override
  String get outsideLabourPayTitle => 'Pay for outside work';

  @override
  String get outsideLabourPayAmount => 'Amount paid now';

  @override
  String get outsideLabourNeedPerson => 'Pick who did the outside work';

  @override
  String outsideLabourOwedHint(String amount) {
    return 'Still owed to them: $amount';
  }

  @override
  String outsideLabourPaidSaved(String name) {
    return 'Payment to $name saved';
  }

  @override
  String get outsideLabourPickOrAdd => 'Pick from the row or add a new name';

  @override
  String get idProofPhotosOnly => 'Card photos added (no number typed)';

  @override
  String get addressLineLabel => 'Address (house, street, area)';

  @override
  String get addressCityLabel => 'City or town';

  @override
  String get addressPincodeLabel => 'Pincode';

  @override
  String get addressPincodeBad => 'A pincode has 6 digits';

  @override
  String get idScanPhoneOnly => 'Reading a card works only on the phone';

  @override
  String get idScanButton => 'Read the card with the camera';

  @override
  String get idScanFront => 'Photograph the FRONT of the Aadhaar card';

  @override
  String get idScanBack => 'Now the BACK of the card';

  @override
  String get idScanSkipBack => 'Skip the back';

  @override
  String get idScanTitle => 'Check what was read';

  @override
  String get idScanHint =>
      'A camera can make mistakes. Fix any line that is wrong.';

  @override
  String get idScanNothing =>
      'Nothing could be read. Try again in good light, or type it.';

  @override
  String get idScanUse => 'Use these details';

  @override
  String get idScanDob => 'Date of birth';

  @override
  String get idScanGender => 'Gender';

  @override
  String get idScanRelative => 'Father / mother / husband';

  @override
  String get idScanAddress => 'Address on the card';

  @override
  String get idDetailsTitle => 'Details from the ID card';

  @override
  String get idDetailsRemove => 'Remove these details';

  @override
  String get idScanSavesPurchase =>
      'When you save the purchase, the ID number is kept on it and these details go on the seller\'s customer record.';

  @override
  String get idScanSavesCustomer =>
      'When you save, these details go on this customer\'s record.';

  @override
  String get idAddressUseTitle => 'Use the address from the ID card?';

  @override
  String idAddressUseBody(String current, String fromCard) {
    return 'The ID card says $fromCard. The saved address is $current.';
  }

  @override
  String get idAddressUseYes => 'Use the card\'s address';

  @override
  String get idAddressUseNo => 'Keep the saved one';

  @override
  String get idScanPincode => 'Pincode';

  @override
  String get idScanDiscardTitle => 'Discard the scanned details?';

  @override
  String get idScanDiscardBody =>
      'What the camera read, and anything you fixed here, will be lost.';

  @override
  String get idScanDiscardYes => 'Discard';

  @override
  String get leaveFormTitle => 'Leave this form?';

  @override
  String get leaveFormBody =>
      'What you typed is kept as a draft. Open the form again to carry on.';

  @override
  String get leaveFormYes => 'Leave';

  @override
  String shotsNext(String number, String total, String name) {
    return 'Photo $number of $total: $name';
  }

  @override
  String get shotsTake => 'Take photo';

  @override
  String get shotsSkip => 'Skip';

  @override
  String shotsSkipped(String name) {
    return 'Skipped: $name';
  }

  @override
  String get outsideLabourPageEmpty =>
      'No repair has outside work yet. When a job sends work outside, pick who did it beside the outside labour amount.';

  @override
  String get outsideLabourNothingOwed => 'Nothing owed for outside work';

  @override
  String get outsideLabourNoPerson => 'No person picked';

  @override
  String get outsideLabourAgreed => 'Agreed';

  @override
  String get outsideLabourPaidLabel => 'Paid';

  @override
  String get outsideLabourOwedLabel => 'Owed';

  @override
  String outsideLabourPayAll(String amount) {
    return 'Pay all ₹$amount';
  }

  @override
  String get outsideLabourJobPaid => 'Paid in full';

  @override
  String get outsideLabourOlderNotLoaded =>
      'Older jobs did not load. Showing recent ones only.';

  @override
  String outsideLabourPayOne(String amount) {
    return 'Pay $amount';
  }

  @override
  String get shotsClose => 'Done';

  @override
  String shotsTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos taken',
      one: '1 photo taken',
    );
    return '$_temp0';
  }

  @override
  String get shotsNoCamera =>
      'The camera did not open. Close this to use the phone\'s own camera.';

  @override
  String get shotGuideFront => 'Show the front of the phone';

  @override
  String get shotGuideTurnOver => 'Turn the phone over';

  @override
  String get shotGuideLeft => 'Turn the phone to show its left side';

  @override
  String get shotGuideRight => 'Turn the phone to show its right side';

  @override
  String get shotGuideEdges => 'Tip the phone to show its top and bottom';

  @override
  String get shotGuideCardFront => 'Show the front of the ID card';

  @override
  String get shotGuideCardTurnOver => 'Turn the ID card over';

  @override
  String get shotGuideFace => 'Point the camera at the seller\'s face';

  @override
  String get shotGuideAny => 'Line up the next photo';

  @override
  String get punchNotReadyTitle => 'Punching is not ready yet';

  @override
  String get punchGapLocation => 'The shop location is not set';

  @override
  String get punchGapHours => 'Opening and closing time are not set';

  @override
  String get punchGapPay => 'Your pay is not set';

  @override
  String get punchAskOwner =>
      'Ask the owner to finish this in Settings. Then you can punch in.';

  @override
  String get punchOpenSetup => 'Set up attendance';

  @override
  String get punchOwnerSetPay =>
      'Set each staff member\'s pay on their attendance page.';

  @override
  String get salOvertimeRate => 'Overtime pay per hour';

  @override
  String get salOvertimeHelp =>
      'Leave empty to use the shop\'s overtime rate. Type 0 for no overtime pay for this person.';

  @override
  String get salBasisHint =>
      'Monthly is for full-time staff. Daily or hourly suits part-time staff.';

  @override
  String get salPrintSlip => 'Print payslip';

  @override
  String get salPrintAllSlips => 'Print all payslips';

  @override
  String get salSlipNothing => 'No one has pay set for this month yet.';

  @override
  String get setPapers => 'Paper designs';

  @override
  String get setPapersSub => 'Choose how bills and forms look';

  @override
  String get setLabelDesign => 'Sticker label design';

  @override
  String get setLabelDesignSub => 'Choose what shows on the sticker and where';

  @override
  String get paperBill => 'Bill';

  @override
  String get paperJobCard => 'Repair job card';

  @override
  String get paperFinalBill => 'Final repair bill';

  @override
  String get paperDeclaration => 'Phone purchase form';

  @override
  String get paperPayslip => 'Pay slip';

  @override
  String get designClassic => 'Classic';

  @override
  String get designModern => 'Modern';

  @override
  String get designCompact => 'Compact';

  @override
  String get designPlain => 'Black and white';

  @override
  String get designPick => 'Pick a design';

  @override
  String get designInUse => 'In use';

  @override
  String get designChanged => 'Changed by you';

  @override
  String get designChange => 'Change this design';

  @override
  String get designColour => 'Main colour';

  @override
  String get designTop => 'Top of the page';

  @override
  String get designTopClassic => 'Standard';

  @override
  String get designTopBand => 'Colour bar';

  @override
  String get designTopCentered => 'In the middle';

  @override
  String get designTopSimple => 'Small';

  @override
  String get designMargin => 'Space at the edge';

  @override
  String get marginTight => 'Small';

  @override
  String get marginNormal => 'Normal';

  @override
  String get marginWide => 'Large';

  @override
  String get designShowLogo => 'Show my logo';

  @override
  String get designShowTerms => 'Show terms and warranty';

  @override
  String get designShowWatermark => 'Show the faint shop name behind';

  @override
  String get designShaded => 'Light colour behind boxes';

  @override
  String get designReset => 'Go back to the original';

  @override
  String get designSample => 'See a sample';

  @override
  String get designThisPhone =>
      'Everyone in this shop prints with what you choose here.';

  @override
  String get designNoPreview => 'No preview';

  @override
  String get labelPartShop => 'Shop name';

  @override
  String get labelPartTitle => 'Phone name';

  @override
  String get labelPartSubtitle => 'Details';

  @override
  String get labelPartBarcode => 'Barcode';

  @override
  String get labelPartNumber => 'Number (always shown)';

  @override
  String get labelPartPrice => 'Price';

  @override
  String get labelDesignStandard => 'Standard';

  @override
  String get labelDesignBigPrice => 'Big price';

  @override
  String get labelDesignBarcode => 'Barcode only';

  @override
  String get labelDesignNamePrice => 'Name and price';

  @override
  String get labelParts => 'What shows, top to bottom';

  @override
  String get labelSizeTitle => 'Sticker size';

  @override
  String get labelBigText => 'Bigger writing';

  @override
  String get labelMoveUp => 'Move up';

  @override
  String get labelMoveDown => 'Move down';

  @override
  String get labelSizeNote =>
      'This size is used when printing from the phone\'s print menu. A Bluetooth printer uses the size set under Label printer.';

  @override
  String get previewButton => 'Preview';

  @override
  String get previewZoomIn => 'Zoom in';

  @override
  String get previewZoomOut => 'Zoom out';

  @override
  String get previewFit => 'Fit to screen';

  @override
  String get previewHint => 'Pinch or double-tap to zoom. Drag to move.';

  @override
  String get previewUnavailable =>
      'The preview cannot be drawn on this phone. You can still print or send it.';

  @override
  String get previewLoading => 'Getting the page ready';

  @override
  String previewPage(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String get pushCheckTitle => 'Messages when the app is closed';

  @override
  String get pushPhoneYes =>
      'This phone is signed up for messages when the app is closed.';

  @override
  String get pushPhoneNo =>
      'This phone is not signed up yet. Open the app with internet on, allow notifications, then look here again.';

  @override
  String get pushServerNever =>
      'The shop\'s server has not sent any message yet. If your team has been working, the server part is not set up or not deployed.';

  @override
  String pushServerLast(String date) {
    return 'The shop\'s server last sent a message on $date.';
  }

  @override
  String get pushNotYours =>
      'You are not sent news about what you did yourself. To test, ask a staff member on another phone to take in a repair or make a bill. The owner phone should buzz even when the app is closed.';

  @override
  String get moreChangeStatus => 'Change status';

  @override
  String get similarTitle => 'Looks like one you already have';

  @override
  String similarBody(String value) {
    return '“$value” is close to one on the list. Use that one, or add yours as a new one?';
  }

  @override
  String similarUse(String value) {
    return 'Use “$value”';
  }

  @override
  String similarAddNew(String value) {
    return 'Add “$value” as new';
  }

  @override
  String addOptionNamed(String value) {
    return 'Add “$value”';
  }

  @override
  String get ledgerNothingYet => 'Nothing paid yet';

  @override
  String get ledgerPaid => 'Paid';

  @override
  String get ledgerPaidTotal => 'Paid in total';

  @override
  String get ledgerAdvance => 'Advance';

  @override
  String get ledgerAtPickup => 'Paid at pickup';

  @override
  String get ledgerGivenBack => 'Given back';

  @override
  String get ledgerStillToCollect => 'Still to collect';

  @override
  String get ledgerAtCounter => 'Paid at the counter';

  @override
  String get ledgerCollectedLater => 'Collected later';

  @override
  String get ledgerRefund => 'Refunded';

  @override
  String get ledgerToSeller => 'Paid to the seller';

  @override
  String get ledgerPurchase => 'Paid for the phone';

  @override
  String get ledgerStillToPay => 'Still to pay the seller';

  @override
  String get ledgerCosts => 'Costs';

  @override
  String get ledgerResult => 'Result';

  @override
  String get imeiTopTitle => 'Scan the IMEI first';

  @override
  String get imeiTopBody => 'Brand, model and IMEI fill in';

  @override
  String get imeiTopButton => 'Scan IMEI';

  @override
  String get imeiTopAgain => 'Scan again';

  @override
  String get imeiTopLooking => 'Looking for the model...';

  @override
  String imeiTopFound(String device) {
    return 'Model found: $device';
  }

  @override
  String get imeiTopNotFound =>
      'This model is not in the list yet. Type the brand and model below.';

  @override
  String get imeiTopCouldNot =>
      'Could not check the model list now. Type the brand and model below.';

  @override
  String imeiTopDiffers(String device) {
    return 'The list says $device. What is typed below is different.';
  }

  @override
  String get imeiTopUse => 'Use the list';

  @override
  String get imeiTopCheckDigit =>
      'The last digit of this IMEI does not add up. Scan again or check the number.';

  @override
  String idScanFrontOf(String card) {
    return 'Photograph the FRONT of the $card';
  }

  @override
  String get idScanCardAadhaar => 'Aadhaar card';

  @override
  String get idScanCardPan => 'PAN card';

  @override
  String get idScanCardVoter => 'Voter ID card';

  @override
  String get idScanCardLicence => 'driving licence';

  @override
  String dateMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get dateOneYear => '1 year';

  @override
  String get reportRangeFrom => 'From which day?';

  @override
  String get reportRangeTo => 'Until which day?';

  @override
  String get settingsSounds => 'Clicks and buzzes';

  @override
  String get settingsSoundsHelp =>
      'A tick on the date wheels, a click and buzz when a scan is read or something is saved, two buzzes when it did not save. Follows this phone\'s touch sounds and vibration settings.';

  @override
  String get attHowTitle => 'How attendance and pay work';

  @override
  String get attHow1 =>
      'Staff tap Punch in when they arrive and Punch out when they leave. The button is on the Home screen.';

  @override
  String get attHow2 =>
      'At the end of the month, open More > Attendance and tap a person. You see days worked, late days and overtime.';

  @override
  String get attHow3 =>
      'On that same page you set the salary, add advances, bonus or cuts, and tap Paid. The money is added to Money out.';

  @override
  String get attSetupTitle => 'Setup progress';

  @override
  String get attCheckSpot => 'Shop spot saved (or the distance check is off)';

  @override
  String get attCheckHours => 'Opening time set';

  @override
  String get attCheckOff => 'Weekly day off chosen';

  @override
  String get attCheckOffStatus => 'Distance check is off';

  @override
  String get attCardWhere => 'Where is your shop?';

  @override
  String get attCardWhereHelp =>
      'If this is on, staff can punch only when they are at the shop. Stand inside your shop, near the counter, and tap the green button once.';

  @override
  String get attSpotIsSet => 'Shop spot is saved';

  @override
  String get attSpotIsMissing => 'Shop spot is not saved yet';

  @override
  String get attSpotHow =>
      'Tip: switch on Location in your phone and wait a few seconds. Do this when you are inside the shop, not outside.';

  @override
  String get attRadiusSmall =>
      '50 m: a small shop, staff must be inside or at the door.';

  @override
  String get attRadiusMedium =>
      '100 m: the shop and the street in front of it. A good choice for most shops.';

  @override
  String get attRadiusLarge =>
      '200 m: a big shop, or a shop inside a market or mall.';

  @override
  String get attRadiusHuge =>
      '500 m: a very large area. Staff can punch from quite far away.';

  @override
  String get attLateHelp =>
      'A person is late if they punch in after opening time plus grace time.';

  @override
  String get attHalfDayHelp =>
      'If someone works fewer hours than this in a day, the day counts as half. Off means every day with a punch counts as a full day.';

  @override
  String get attWeeklyOffHelp =>
      'Pick the day or days the shop is closed for staff. These days are not counted as absent.';

  @override
  String get attPayCardTitle => 'How pay is worked out';

  @override
  String get attPayCardHelp =>
      'These two settings are used when you open a person\'s month to pay their salary.';

  @override
  String get attPayExampleMonth =>
      'Example: in a 31-day month, a day of salary is the salary ÷ 31.';

  @override
  String attPayExample(String salary, String days, String perDay) {
    return 'Example: a salary of ₹$salary ÷ $days = ₹$perDay for one day.';
  }

  @override
  String get staffRolesTitle => 'Who can do what';

  @override
  String get staffRoleAdminLong =>
      'The owner and people you trust. They see costs, profit, reports and salary, and can change settings and staff.';

  @override
  String get staffRoleStaffLong =>
      'Your team. They punch in, make bills, take repairs and sell. They cannot see costs, profit, reports or salary, and cannot change settings.';

  @override
  String get staffRolesHowTo =>
      'To add a person, tap Invite and type their email. They sign in with that email and join. To change a role or remove a person, tap the three-dot (more) button next to their name.';

  @override
  String get staffRoleAdminShort =>
      'Admin: sees costs, profit, reports and salary, and can change settings and staff.';

  @override
  String get staffRoleStaffShort =>
      'Staff: can bill, sell and take repairs. Cannot see costs, profit, reports or salary, and cannot change settings.';

  @override
  String get salStepsTitle => 'How to pay this salary';

  @override
  String get salSteps =>
      '1. Check the days and amounts above.\n2. Add any advance already given, and any bonus or cut.\n3. Tap Save the month to keep it.\n4. Tap Mark paid when you hand over the money. It is added to Money out.';

  @override
  String get salBasisMonthlyHelp =>
      'Monthly: the same salary every month. Money is cut for absent days and half days.';

  @override
  String get salBasisDailyHelp =>
      'Daily: a rate for each day the person worked.';

  @override
  String get salBasisHourlyHelp =>
      'Hourly: a rate for each hour the person worked.';

  @override
  String get setWhatIsThis => 'What is this for?';

  @override
  String get setDiscountsExample =>
      'Example: a ₹1,000 bill with Family (10%) means the customer pays ₹900.';

  @override
  String get repairWarrantyExample =>
      'Example: 30 days. A phone handed back on 1 March is in warranty until 31 March.';

  @override
  String get checklistExample =>
      'Example: Display, Touch, Charging, Speaker. Staff tick each one on the repair page before handing the phone back.';

  @override
  String get shopDetailsExtra =>
      'Fill these once. Every staff phone uses the same details.';

  @override
  String get setPapersSubLong =>
      'Pick how each paper looks: bills, job sheets, purchase forms and payslips. Tap a design to see a sample, then choose it.';

  @override
  String get setLabelDesignSubLong =>
      'Pick what is printed on the small sticker for phones and products (name, price, IMEI, barcode) and where it goes.';

  @override
  String get helpStartTour => 'Start the tour';

  @override
  String get lineCustomers => 'Everyone who bought, sold or repaired here';

  @override
  String get lineDuePayments => 'Money customers still owe you';

  @override
  String get lineEnquiries => 'What customers asked for';

  @override
  String get lineScanner => 'Find a phone, product or repair by its code';

  @override
  String get lineLabels => 'Price stickers for phones and products';

  @override
  String get lineExpenses => 'Money going out of the shop';

  @override
  String get lineSuppliers => 'The shops you buy stock from';

  @override
  String get lineReports => 'How the shop is doing';

  @override
  String get lineRatings => 'Stars your customers gave';

  @override
  String get lineTasksAdmin => 'Jobs you give to staff';

  @override
  String get lineTasksStaff => 'Jobs the owner gave you';

  @override
  String get lineImportContacts =>
      'Bring customers in from this phone\'s contacts';

  @override
  String get lineProducts => 'Things you sell, and how many are left';

  @override
  String get lineOutsideLabour =>
      'People outside the shop who do repairs for you';

  @override
  String get lineOwedToSellers => 'Money you still owe for phones you bought';

  @override
  String get lineStaff => 'People who work in the shop';

  @override
  String get lineAttendance => 'Who came to work, and when';

  @override
  String get introProducts =>
      'Things you sell, like cases, chargers and glass. See how many are left and what to order. A sale takes the stock down by itself.';

  @override
  String get introOutsideLabour =>
      'People outside the shop who do repairs for you. See what each one did, what you paid and what you still owe them.';

  @override
  String get introOwedToSellers =>
      'People who sold a phone to the shop and are not paid in full yet. Tap Pay seller when you give the money.';

  @override
  String get introStaff =>
      'People who work in the shop. Add a person, and choose what each one can see and do.';

  @override
  String get introAttendance =>
      'Who came to work, and when. Staff punch in when they come and punch out when they leave.';

  @override
  String get rateSayFriendly => 'Friendly';

  @override
  String get rateSayExplained => 'Explained well';

  @override
  String get rateSayQuick => 'Quick to help';

  @override
  String get rateSayRude => 'Not polite';

  @override
  String get rateSayUnexplained => 'Did not explain';

  @override
  String get rateSayWaited => 'Made me wait';

  @override
  String get rateSayWorks => 'Works perfectly';

  @override
  String get rateSayNeat => 'Neat work';

  @override
  String get rateSaySafe => 'Data was safe';

  @override
  String get rateSayNotfixed => 'Problem not fixed';

  @override
  String get rateSayNewproblem => 'New problem came';

  @override
  String get rateSayUntidy => 'Not neat';

  @override
  String get rateSayQuality => 'Good quality';

  @override
  String get rateSayWanted => 'Just what I wanted';

  @override
  String get rateSayChoice => 'Many choices';

  @override
  String get rateSayNotastold => 'Not as told';

  @override
  String get rateSayFault => 'Has a problem';

  @override
  String get rateSayFewchoices => 'Few choices';

  @override
  String get rateSayOntime => 'Ready on time';

  @override
  String get rateSayGoodprice => 'Good price';

  @override
  String get rateSaySlow => 'Took too long';

  @override
  String get rateSayCostly => 'Price too high';

  @override
  String get rateSaySurprise => 'Not told about the cost';

  @override
  String get ratePartWho => 'The person who helped you';

  @override
  String get ratePartRepair => 'The repair';

  @override
  String get ratePartSale => 'What you bought';

  @override
  String get ratePartTime => 'Time and price';

  @override
  String get rateStepPick => 'Tap the stars';

  @override
  String get rateLike => 'What did you like?';

  @override
  String get rateBetter => 'What could be better?';

  @override
  String get rateWrong => 'What went wrong?';

  @override
  String get rateMany => 'Pick as many as you want';

  @override
  String get rateNext => 'Next';

  @override
  String get rateSkip => 'Skip';

  @override
  String get rateTitleAny => 'Rate us';

  @override
  String get ratingsWeakTitle => 'Which part is weak';

  @override
  String get ratingsNobody => 'Nobody named';

  @override
  String get ratingsByPerson => 'By person';

  @override
  String get ratingsSells => 'Sales';

  @override
  String get ratingsPartWho => 'The person who helped';

  @override
  String get ratingsPartSale => 'What was bought';

  @override
  String get setRatingAnswers => 'Ready answers';

  @override
  String get setRatingAnswersSub => 'What customers can tap when they rate';

  @override
  String get setRatingAnswersHelp =>
      'After the stars, the customer can tap one of these. High stars and low stars have their own list. A change is used for the next rating you ask for.';

  @override
  String get setRatingHigh => '4 or 5 stars';

  @override
  String get setRatingLow => '1 to 3 stars';

  @override
  String get setRatingAdd => 'Add an answer';

  @override
  String get setRatingReset => 'Put back the usual answers';

  @override
  String get setRatingLong => 'Keep it under 40 letters.';

  @override
  String get setRatingFull =>
      'Up to 8 answers in one list. Take one off first.';

  @override
  String get setRatingHave => 'This answer is already in the list.';

  @override
  String get setRatingNone =>
      'No answers here. The customer sees only the stars.';

  @override
  String ratingBill(String number) {
    return 'Bill $number';
  }

  @override
  String rateStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get introCustomers =>
      'Everyone who bought, sold or repaired a phone with you. Tap a person to see their bills, repairs, wallet and what they owe. You can add a person here, or with Add new while making a bill or taking a repair.';

  @override
  String get introDuePayments =>
      'Money customers still owe the shop, from bills and repairs, one row per customer. Tap a customer to collect. Bills paid by finance are not here, because the finance company pays you.';

  @override
  String get introEnquiries =>
      'Customers who asked for a phone or part you did not have. Save what they want and their number, set a call-back day, and tap Call when it is due.';

  @override
  String get introScanner =>
      'Point the camera at an IMEI or a barcode to find the phone, product or repair it belongs to.';

  @override
  String get introLabels =>
      'Print price stickers for phones and products on your label printer. What the sticker shows is set in Settings > Label design.';

  @override
  String get introExpenses =>
      'Money going out of the shop: rent, tea, parts, salary and more. Every entry is counted in Reports.';

  @override
  String get introSuppliers =>
      'The shops you buy stock from. Record what you bought, what you paid and what you still owe, and pay the rest later.';

  @override
  String get introReports =>
      'How the shop is doing: money in, money out and profit for a day, week, month or any dates you pick. Only admins see this page.';

  @override
  String get introRatings =>
      'Stars customers gave after a repair, with how many people answered the rating link.';

  @override
  String get introTasksAdmin =>
      'Jobs you give to staff, one-time or every day. Staff see their jobs in My Tasks and tick them when done.';

  @override
  String get introTasksStaff =>
      'Jobs the owner gave you. Tick each one when it is done.';

  @override
  String get introImportContacts =>
      'Bring customers in from this phone\'s contacts, so nobody has to type them again.';

  @override
  String get homeAttendance => 'Attendance';

  @override
  String homeLateCount(int count) {
    return 'Late · $count';
  }

  @override
  String homeDueTodayCount(int count) {
    return 'Due today · $count';
  }

  @override
  String homeReadyCount(int count) {
    return 'Ready for pickup · $count';
  }

  @override
  String homeCallBacksCount(int count) {
    return 'Call-backs today · $count';
  }

  @override
  String homeReadySince(String when) {
    return 'ready since $when';
  }

  @override
  String homeReadyMessage(String device) {
    return 'Hello, your $device is ready. Please come and collect it.';
  }

  @override
  String homeWants(String model) {
    return 'Wants $model';
  }

  @override
  String homeCallAt(String time) {
    return 'call at $time';
  }

  @override
  String homeCallSince(String when) {
    return 'call back since $when';
  }

  @override
  String get homeYesterday => 'yesterday';

  @override
  String get homeCall => 'Call';

  @override
  String get homeWhatsApp => 'WhatsApp';

  @override
  String get homeSwipeHint => 'Swipe right to call, left for WhatsApp';

  @override
  String get homeNoNumber => 'No phone number saved for this customer';

  @override
  String get homeCouldNotOpen => 'Could not open the dialler or WhatsApp';

  @override
  String homeMostAsked(String models) {
    return 'Most asked: $models';
  }

  @override
  String get homeOwnerOnly => 'owner only';

  @override
  String get homeBillsNotPaid => 'Bills not paid yet';

  @override
  String get homeStartNew => 'New sale, repair, phone buy or enquiry';

  @override
  String get homeCloseMenu => 'Close';

  @override
  String homeWorkedToday(String time) {
    return '$time today';
  }

  @override
  String homeClock(String h, String m, String s) {
    return '$h h $m min $s s';
  }

  @override
  String tabHeaderOpen(int count) {
    return '$count open';
  }

  @override
  String tabHeaderLate(int count) {
    return '$count late';
  }

  @override
  String tabHeaderDueToday(int count) {
    return '$count due today';
  }

  @override
  String tabHeaderToday(String amount) {
    return 'Today ₹$amount';
  }

  @override
  String tabHeaderOwed(String amount) {
    return '₹$amount owed';
  }

  @override
  String tabHeaderOnHand(int count) {
    return '$count on hand';
  }

  @override
  String tabHeaderPaid(String amount) {
    return 'paid ₹$amount';
  }

  @override
  String get chipLate => 'Late';

  @override
  String get chipReady => 'Ready';

  @override
  String get chipWaitingOk => 'Waiting for OK';

  @override
  String get chipPartsAwaiting => 'Waiting for parts';

  @override
  String get helpRepairTabsTitle => 'What the tabs mean';

  @override
  String get helpRepairTabs =>
      'Open = every job still in the shop. My jobs = the ones given to you. Due today = promised for today. Late = the promised day has passed. Ready = fixed, waiting for the customer. Waiting for OK = the customer has to agree to the price. The rest are the job\'s step. A search looks through every job, finished ones too.';

  @override
  String get helpSaleTabsTitle => 'What the tabs mean';

  @override
  String get helpSaleTabs =>
      'Completed = bills that are done; the stock has gone out. Drafts = bills started and not finished: nothing has moved yet, so finish them or throw them away. Cancelled = bills that were undone. All = every bill.';

  @override
  String get swipeToContactHint => 'Slide right to call, left for WhatsApp';

  @override
  String get pickDateTitle => 'Pick a day';

  @override
  String timeNowAt(String time) {
    return 'Now · $time';
  }

  @override
  String get patternSheetSub =>
      'Draw it the way the customer unlocks the phone';

  @override
  String get patternOrder => 'Order';

  @override
  String get patternSheetHint =>
      'The ringed dot is where the customer starts. Draw it while they watch, then ask them to check.';

  @override
  String get imeiScanWaiting => 'Point at the barcode';

  @override
  String get formDraftSaved => 'draft saved';

  @override
  String get repStepCustomer => 'Customer and phone';

  @override
  String get repStepLock => 'Lock and issues';

  @override
  String get repStepMoney => 'Money and dates';

  @override
  String get repStepCustomerQ => 'Whose phone is it?';

  @override
  String get repStepLockQ => 'How is it locked, and what is wrong?';

  @override
  String wizNextTo(String step) {
    return 'Next: $step';
  }

  @override
  String get ownerOnly => 'Owner only';

  @override
  String get saleStepBill => 'Bill';

  @override
  String get saleStepPayment => 'Payment';

  @override
  String get saleStepBillQ => 'Who is buying, and what?';

  @override
  String get saleStepPaymentQ => 'How are they paying?';

  @override
  String get saleScanTitle => 'Scan a phone or product';

  @override
  String get saleScanBody => 'It goes straight onto the bill';

  @override
  String saleScanAlready(String name) {
    return '$name is already on this bill';
  }

  @override
  String saleScanNothing(String code) {
    return 'Nothing in the shop has the code $code';
  }

  @override
  String saleScanAdded(String name) {
    return '$name is on the bill';
  }

  @override
  String get saleScanNext => 'Scan the next item, or tap Done';

  @override
  String saleScanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added',
      one: '1 item added',
    );
    return '$_temp0';
  }

  @override
  String saleScanNoneLeft(String name) {
    return 'No more $name on the shelf';
  }

  @override
  String saleLinesPieces(int lines, int pieces) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines lines',
      one: '1 line',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pieces,
      locale: localeName,
      other: '$pieces pieces',
      one: '1 piece',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get billDiscountRupees => '₹ amount';

  @override
  String get billDiscountPercent => '% of the bill';

  @override
  String billDiscountNewTotal(String off, String total) {
    return '$off off · new total $total';
  }

  @override
  String get pickSearchBrand => 'Search or type a brand';

  @override
  String pickSearchModels(String brand) {
    return 'Search $brand models';
  }

  @override
  String get salePaidBy => 'Paid by';

  @override
  String get homeRowEnquiries => 'Open enquiries';

  @override
  String get homeRowLowStock => 'Low stock';

  @override
  String get homeRowPendingBills => 'Pending bills';

  @override
  String get homeRowCreditDue => 'Credit due';

  @override
  String homeSpentShort(String amount) {
    return '$amount spent';
  }

  @override
  String rowTodayAt(String time) {
    return 'Today $time';
  }

  @override
  String get stkAcross => 'Across';

  @override
  String get stkAdd => 'Add to the sticker';

  @override
  String get stkAddTitle => 'Add to the sticker';

  @override
  String get stkAlignLeft => 'Left';

  @override
  String get stkAlignMiddle => 'Middle';

  @override
  String get stkAlignRight => 'Right';

  @override
  String get stkBarcode => 'Barcode';

  @override
  String get stkBigger => 'Bigger writing';

  @override
  String get stkBold => 'Bold';

  @override
  String get stkBox => 'Box';

  @override
  String get stkCanvasHint =>
      'Tap a part to pick it. Drag it anywhere; drag a corner to make it bigger or smaller.';

  @override
  String get stkChangeWords => 'Change words';

  @override
  String get stkCodeType => 'Code type';

  @override
  String get stkCodesShapes => 'Codes and shapes';

  @override
  String get stkCopy => 'Copy';

  @override
  String get stkDashed => 'Dashed';

  @override
  String get stkDate => 'Date';

  @override
  String get stkDelete => 'Delete';

  @override
  String get stkDetails => 'Details';

  @override
  String get stkFilledIn => 'Filled in when printing';

  @override
  String get stkForEveryone => 'Every phone in the shop prints this sticker';

  @override
  String get stkGrade => 'Grade';

  @override
  String get stkHolds => 'What the code holds';

  @override
  String get stkImei => 'IMEI';

  @override
  String get stkImeiNote =>
      'Scanning finds the phone by its label number. A code with the IMEI is for the customer or a buyer to read.';

  @override
  String get stkKeepEditing => 'Keep editing';

  @override
  String get stkLabelNumber => 'Label number';

  @override
  String get stkLarge => 'Large';

  @override
  String get stkLeaveBody =>
      'Your changes to the sticker are not saved. Other phones still print the old one.';

  @override
  String get stkLeaveTitle => 'Leave without saving?';

  @override
  String get stkLine => 'Line';

  @override
  String get stkMedium => 'Medium';

  @override
  String get stkNotSaved => 'Not saved';

  @override
  String get stkOnSticker => 'On the sticker';

  @override
  String get stkOther => 'Other';

  @override
  String get stkOtherSize => 'Sticker size in mm';

  @override
  String get stkOwnWords => 'Your own words';

  @override
  String get stkOwnWordsHint => 'For example: No return after 7 days';

  @override
  String get stkPhoneName => 'Phone name';

  @override
  String get stkPrice => 'Price';

  @override
  String get stkPrintTest => 'Print this sticker on my printer';

  @override
  String get stkQr => 'QR code';

  @override
  String get stkRedo => 'Redo';

  @override
  String get stkSave => 'Save for everyone';

  @override
  String get stkSaved => 'Saved. Every phone now prints this sticker.';

  @override
  String get stkShopName => 'Shop name';

  @override
  String get stkShopPhone => 'Shop phone';

  @override
  String get stkSize => 'Sticker size';

  @override
  String get stkSizeRange => 'Width 15 to 72 mm, height 10 to 150 mm.';

  @override
  String get stkSmall => 'Small';

  @override
  String get stkSmaller => 'Smaller writing';

  @override
  String get stkSolid => 'Solid';

  @override
  String get stkStyle => 'Style';

  @override
  String get stkTall => 'Tall (mm)';

  @override
  String get stkThick => 'Thick';

  @override
  String get stkThickness => 'Thickness';

  @override
  String get stkThin => 'Thin';

  @override
  String get stkThrowAway => 'Throw away changes';

  @override
  String get stkTopFirst => 'top layer first';

  @override
  String get stkUndo => 'Undo';

  @override
  String get stkUndoAll => 'Undo all';

  @override
  String get stkUpDown => 'Up and down';

  @override
  String get stkWide => 'Wide (mm)';

  @override
  String stkQrSize(String mm) {
    return 'Size · $mm mm';
  }

  @override
  String stkShowOnSticker(String part) {
    return 'Show $part on the sticker';
  }

  @override
  String get lpLanguage => 'Printer language';

  @override
  String get lpLangEscpos => 'Most printers';

  @override
  String get lpLangTspl => 'TSPL label printer';

  @override
  String get lpLanguageHint =>
      'If the sticker comes out as lines of letters and numbers, pick the other one.';

  @override
  String lpGap(String mm) {
    return 'Gap between stickers: $mm mm';
  }

  @override
  String get lpGapAuto => 'Gap between stickers: the printer finds it';

  @override
  String get payHoursTitle => 'Pay and work hours';

  @override
  String get payHoursOptional =>
      'Leave the pay empty to set it later from their attendance page.';

  @override
  String get payType => 'Pay type';

  @override
  String get payAmountMonthly => 'Salary a month';

  @override
  String get payAmountDaily => 'Pay for one day';

  @override
  String get payAmountHourly => 'Pay for one hour';

  @override
  String get payWorkHoursTitle => 'Work hours';

  @override
  String get payTimesHelp =>
      'Late is counted after the punch-in time. Work after the punch-out time is overtime.';

  @override
  String get payPunchIn => 'Punch-in time';

  @override
  String get payPunchOut => 'Punch-out time';

  @override
  String payShopTime(String time) {
    return '$time, the shop\'s';
  }

  @override
  String get payUseShopTime => 'Use the shop\'s time';

  @override
  String get payHalfDay => 'Half day';

  @override
  String get payHalfDayHelp =>
      'A day worked shorter than this counts as half a day.';

  @override
  String get payHalfDayShop => 'Shop\'s rule (off)';

  @override
  String payHalfDayShopIs(String rule) {
    return 'Shop\'s rule: $rule';
  }

  @override
  String get payNeedAmount =>
      'Enter the pay to keep these hours, or clear them.';

  @override
  String get payEndsBeforeStart =>
      'The punch-out time must be after the punch-in time.';

  @override
  String get payHalfDayTooLong =>
      'A half day must be shorter than the whole working day.';

  @override
  String payHoursFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String payInviteKept(String pay) {
    return 'Pay from their first day: $pay';
  }

  @override
  String get attHoursOrder =>
      'The closing time must be after the opening time.';

  @override
  String get salLineNeeded => 'Write what it is for and the amount.';

  @override
  String get paySaved => 'Pay and work hours saved';

  @override
  String photoChooseMany(int count) {
    return 'Choose photos from gallery (up to $count)';
  }

  @override
  String photoBatch(int number, int count) {
    return '$number of $count';
  }

  @override
  String photosSaved(int count) {
    return '$count photos saved';
  }

  @override
  String photosSavedSome(int saved, int count, String reason) {
    return '$saved of $count photos saved. $reason';
  }

  @override
  String get compatibleModels => 'Compatible models';

  @override
  String get compatibleModelsHelp =>
      'Press space after each model: T12, T67. Search finds the product by these.';

  @override
  String get rateAskHow => 'How should the customer rate?';

  @override
  String get rateHereTitle => 'Customer rates on this phone';

  @override
  String get rateHereHelp =>
      'Hand your phone to the customer. Nothing to set up.';

  @override
  String get rateLinkTitle => 'Send a link on WhatsApp';

  @override
  String get rateLinkHelp => 'They rate later, from their own phone.';

  @override
  String get ratePageNotUp =>
      'Rating links are not set up yet, so nothing was sent. Let the customer rate on this phone instead.';

  @override
  String get ratePageOffline =>
      'No internet, so the link was not sent. Try again, or let the customer rate on this phone.';

  @override
  String get ratingsByTechnician => 'By technician';

  @override
  String get ratingsNoTechnician => 'No technician named';

  @override
  String ratingsShowingFor(String name) {
    return 'Ratings for $name';
  }

  @override
  String get ratingsTapToFilter => 'Tap a name to see only their ratings.';

  @override
  String get importFileIsExcel =>
      'This is an Excel file. In Excel or Google Sheets, save it as CSV, then pick that file.';

  @override
  String get importNoneInFile => 'No mobile numbers found in that file.';

  @override
  String get importNoneOnPhone =>
      'No mobile numbers found in this phone\'s contacts.';

  @override
  String get exportHow => 'Save or send?';

  @override
  String get exportSaveToPhone => 'Save on this phone';

  @override
  String get exportSaveToPhoneHelp => 'Pick a folder, like Downloads.';

  @override
  String get exportSendHelp => 'WhatsApp, Gmail, Drive and more.';

  @override
  String exportSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get notifPushOn =>
      'Team news (new repairs, jobs given to you) comes even when the app is closed.';

  @override
  String get notifPushWaiting =>
      'This phone is ready for team news, but the shop has not sent any from the server yet. Until it does, news shows only while the app is open.';

  @override
  String get notifPushOff =>
      'This phone is not signed up for team news yet, so news shows only while the app is open. Allow notifications, then close and open the app.';

  @override
  String get forgotNeedsEmail =>
      'Type your email above, then tap \"Forgotten password\".';

  @override
  String get cashSourcePhoneSold => 'Phone sold, no bill';

  @override
  String get soldHowPaid => 'How was it paid?';

  @override
  String get setupTitle => 'Get your shop ready';

  @override
  String setupProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get setupHide => 'Hide';

  @override
  String setupSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String get setupShowLess => 'Show less';

  @override
  String get setupHiddenNote => 'Hidden. You can bring it back from Settings.';

  @override
  String get setupSettingsSub => 'Show the setup list on Home again';

  @override
  String get setupShopDetails => 'Add shop phone and address';

  @override
  String get setupShopDetailsWhy => 'They print on every bill';

  @override
  String get setupLogo => 'Add your shop logo';

  @override
  String get setupLogoWhy => 'It prints at the top of your bills';

  @override
  String get setupRewards => 'Turn on wallet points';

  @override
  String get setupRewardsWhy =>
      'Customers earn points on each bill and spend them next time';

  @override
  String get setupDiscounts => 'Check your discounts';

  @override
  String setupDiscountsWhy(String list) {
    return 'Bills offer $list. Make them yours.';
  }

  @override
  String get setupWarranty => 'Set repair warranty days';

  @override
  String get setupWarrantyWhy =>
      'Each finished repair shows until when it is covered';

  @override
  String get setupStaff => 'Invite your staff';

  @override
  String get setupStaffWhy =>
      'Each person gets their own login, punch in and pay slip';

  @override
  String get setupCustomers => 'Bring in your customers';

  @override
  String get setupCustomersWhy => 'From your phone\'s contacts or a file';

  @override
  String get setupProducts => 'Add your products';

  @override
  String get setupProductsWhy => 'Sell from stock and see what is running low';

  @override
  String get deleteConfirmWithGoogle =>
      'Tap Delete for ever, then pick your Google account to confirm.';

  @override
  String get wizIdDetails => 'Seller\'s ID';

  @override
  String get wizMoreMoney => 'More: repair cost, other cost';

  @override
  String get photoIdFront => 'ID front';

  @override
  String get photoIdBack => 'ID back';

  @override
  String get photoSeller => 'Seller';

  @override
  String get wizSign => 'Sign';

  @override
  String get wizPhotosHeading => 'Photos of the phone';

  @override
  String get wizHow => 'How';

  @override
  String get wizSaveBuyAnother => 'Save, print & buy another';

  @override
  String get wizBuyAnother => 'Buy another';

  @override
  String get stkNoLogoTitle => 'No shop logo yet';

  @override
  String get stkNoLogoBody =>
      'Add your logo once in Settings › Bill and print details. It prints on bills and can go on every sticker.';

  @override
  String get stkAddLogo => 'Add the logo';

  @override
  String get stkNotNow => 'Not now';

  @override
  String get stkFromShopDetails =>
      'Filled in from the shop\'s details when the sticker prints.';

  @override
  String get stkShowAs => 'Show as';

  @override
  String get stkShopLogo => 'Shop logo';

  @override
  String get stkLogoFrom =>
      'The logo from Settings › Bill and print details, printed in black and white.';

  @override
  String get stkHowDark => 'How dark';

  @override
  String get stkLighter => 'Lighter';

  @override
  String get stkDarker => 'Darker';

  @override
  String get stkNormal => 'Normal';

  @override
  String get stkColours => 'Colours';

  @override
  String get stkWhiteOnBlack => 'White on black';

  @override
  String get stkBlackOnWhite => 'Black on white';

  @override
  String get stkDragCorner => 'Or drag a corner on the sticker.';

  @override
  String get stkProductName => 'Product name';

  @override
  String get stkJobNumber => 'Job number';

  @override
  String get stkCustomer => 'Customer name';

  @override
  String get stkCustomerPhone => 'Customer phone';

  @override
  String get stkPhoneModel => 'Phone model';

  @override
  String get stkProblem => 'Problem';

  @override
  String get stkDueDate => 'Due date';

  @override
  String get stkKindsHint =>
      'Each sticker has its own design. Tap one to change it.';

  @override
  String get stkUseProduct => 'Product sticker';

  @override
  String get stkUseProductSub => 'Accessories and products';

  @override
  String get stkUseSecondHand => 'Second-hand phone sticker';

  @override
  String get stkUseSecondHandSub => 'Phones you buy and sell';

  @override
  String get stkUseRepair => 'Repair sticker';

  @override
  String get stkUseRepairSub => 'Stuck on the phone left for repair';

  @override
  String stkSavedOn(String date) {
    return 'Saved $date';
  }

  @override
  String get stkReadyDesign => 'Ready design, not changed yet';

  @override
  String get stkMoreDetails => 'More details';

  @override
  String get stkFromRecord =>
      'Filled in from the phone or the repair when the sticker prints. Prints nothing when it is not recorded.';

  @override
  String get stkPrivateNote => 'Anyone who sees the sticker can read this.';

  @override
  String get stkStorage => 'Storage';

  @override
  String get stkMemory => 'RAM + storage';

  @override
  String get stkBattery => 'Battery health';

  @override
  String get stkFaults => 'Faults found';

  @override
  String get stkRepairsDone => 'Repairs done';

  @override
  String get stkWarranty => 'Warranty until';

  @override
  String get stkAccessories => 'Accessories';

  @override
  String get stkFeatures => 'Special features';

  @override
  String get stkSeller => 'Seller name';

  @override
  String get stkSellerPhone => 'Seller phone';

  @override
  String get stkSellerAltPhone => 'Seller phone 2';

  @override
  String get stkSellerAddress => 'Seller address';

  @override
  String get stkSupplier => 'Supplier';

  @override
  String get stkBoughtOn => 'Bought on';

  @override
  String get stkCustomerAddress => 'Customer address';

  @override
  String get stkLock => 'Lock code';

  @override
  String get stkProblemNotes => 'Problem notes';

  @override
  String get stkEstimate => 'Estimate';

  @override
  String get stkBalance => 'Still to pay';

  @override
  String get stkTurnLine => 'Turn this line';

  @override
  String get stkAnotherLine => 'Add another line';

  @override
  String get stkRows => 'Rows of writing';

  @override
  String get stkRowsNote =>
      'Long words go onto the next row. With one row they are made smaller to fit.';

  @override
  String get printRepairSticker => 'Print sticker';

  @override
  String get tourChOwedTitle => 'Money owed to sellers';

  @override
  String get tourChOwedBlurb =>
      'Phones bought with part paid, and paying the rest';

  @override
  String get tourOwed1T => 'What the shop still owes';

  @override
  String get tourOwed1B =>
      'When you buy a phone and pay only part now, the rest is owed to the seller. Each seller is listed here with their phones, and the total is on top.';

  @override
  String get tourOwed2T => 'Paying a seller';

  @override
  String tourOwed2B(String more, String pay) {
    return 'Tap a phone to open it, then $more › $pay. Pay part or all; it counts as money out on the day you pay.';
  }

  @override
  String get tourChAttTitle => 'Attendance';

  @override
  String get tourChAttBlurb => 'Who is in, punching in and out, and requests';

  @override
  String get tourAtt1T => 'Who is in today';

  @override
  String get tourAtt1B =>
      'Each person shows when they came in or left, and if they were late. Tap a person for their month and their pay.';

  @override
  String get tourAtt2T => 'Punching in and out';

  @override
  String get tourAtt2B =>
      'Staff punch in and out on the punch card on Home. The phone first checks they are at the shop.';

  @override
  String get tourAtt3T => 'Forgot to punch?';

  @override
  String tourAtt3B(String waiting) {
    return 'Staff can ask for a punch they missed. It waits here under “$waiting” until you approve or refuse it.';
  }

  @override
  String get tourChPrinterTitle => 'Label printer';

  @override
  String get tourChPrinterBlurb => 'Choose this phone\'s Bluetooth printer';

  @override
  String get tourPrinter1T => 'Each phone, its own printer';

  @override
  String get tourPrinter1B =>
      'Pick this phone\'s Bluetooth printer here. Other phones in the shop choose their own; the sticker design is the same for everyone.';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String settingsSearchNone(String query) {
    return 'No setting has “$query”';
  }

  @override
  String get settingsSearchFound => 'Found';

  @override
  String get supplierPurchasesTitle => 'Purchases';

  @override
  String get lockBackupCode => 'Backup PIN or password';

  @override
  String get fillExactAmount => 'Fill exact amount';

  @override
  String staysOwed(String amount) {
    return '$amount stays to be paid by the customer';
  }

  @override
  String get nothingPaidTitle => 'Nothing paid yet';

  @override
  String nothingPaidBody(String amount) {
    return 'Save $amount as owed by the customer?';
  }

  @override
  String get nothingPaidYes => 'Save as owed';

  @override
  String get nothingPaidNo => 'Go back';

  @override
  String get addACost => 'Add a cost';

  @override
  String get costWhatFor => 'What it was for';

  @override
  String get costWhatExample => 'e.g. Auto fare, cleaning';

  @override
  String get costWhatNeeded => 'Say what it was for';

  @override
  String get phoneCostTitle => 'What this phone cost';

  @override
  String repairNamed(String name) {
    return 'Repair: $name';
  }

  @override
  String seeMoreDetails(int count) {
    return 'See more details ($count more)';
  }

  @override
  String get showLess => 'Show less';

  @override
  String get repWorksQ => 'Does the phone work?';

  @override
  String get repWorks => 'Works';

  @override
  String get repWorksHint => 'Turns on and the display shows';

  @override
  String get repNoDisplay => 'No display';

  @override
  String get repNoDisplayHint => 'Turns on, but nothing to see';

  @override
  String get repDead => 'Dead';

  @override
  String get repDeadHint => 'Does not turn on';

  @override
  String get repAfterPick => 'Brand and model open after you pick one.';

  @override
  String get repNotSure => 'Not sure';

  @override
  String get repModelNotSure => 'model not sure';

  @override
  String get repSee => 'See';

  @override
  String get repEarlierTitle => 'Earlier repairs';

  @override
  String get repDeadReceived => 'Dead when received';

  @override
  String get repNoDisplayReceived => 'No display when received';

  @override
  String get repNotTestedNote =>
      'The job card will say other parts were not tested';

  @override
  String get repWhatWrong => 'What is wrong?';

  @override
  String get repHowLocked => 'How is it locked?';

  @override
  String get buyLockCodeHelp =>
      'The PIN or password the seller gives. Staff use it to open the phone and check it.';

  @override
  String get repCodeIfTold => 'Code, if the customer tells you';

  @override
  String get repPhotosNeeded =>
      'Photos of the front and back help, as the phone cannot be tested. One photo is a must.';

  @override
  String get repPhotoFront => 'Front';

  @override
  String get repPhotoBack => 'Back';

  @override
  String get repToldQ => 'What did you tell the customer?';

  @override
  String get repAdvanceHow => 'How the advance was paid';

  @override
  String get repLeftToPay => 'Left to pay';

  @override
  String get repForShop => 'For the shop';

  @override
  String get repCostsProfit => 'Costs and profit';

  @override
  String get repCosts => 'Costs';

  @override
  String get repCameInDead => 'Came in dead';

  @override
  String get repCameInNoDisplay => 'Came in with no display';

  @override
  String get repAdd => 'Add';

  @override
  String get repFillTitle => 'Fill in the details';

  @override
  String get repBeforeReady => 'Before you mark it Ready';

  @override
  String get repTypeIn => 'Type it in';

  @override
  String get repReadyAnyway => 'Mark it Ready anyway';

  @override
  String get repFoundAfter => 'Found after it turned on';

  @override
  String get repFoundAfterNote =>
      'Another fault? Add it here and ask the customer before the price goes up.';

  @override
  String get repAddFault => 'Add a fault';

  @override
  String get repNewPrice => 'New price, if it changes';

  @override
  String get repPriceWaits =>
      'A new price waits for the customer: the job moves to Awaiting Customer Approval.';

  @override
  String get repPickFault => 'Pick what else is wrong';

  @override
  String get repFaultAdded => 'Added to the job';

  @override
  String get repAskCustomer => 'Ask the customer';

  @override
  String get repCameInAs => 'When it came in';

  @override
  String repLastRepair(String what) {
    return 'Last repair: $what';
  }

  @override
  String repEarlierOnName(int count) {
    return 'Earlier repairs on this name: $count';
  }

  @override
  String get repRepairAgain => 'Repair this phone again';

  @override
  String repEarlierParts(String parts) {
    return 'Parts used: $parts';
  }

  @override
  String repEarlierCharged(String amount) {
    return 'Charged ₹$amount';
  }

  @override
  String repEarlierNotes(String notes) {
    return 'Notes: $notes';
  }

  @override
  String repAgainBanner(String number) {
    return 'Same phone as $number. Its old problems are ticked: untick what is fixed, add anything new and set the price.';
  }

  @override
  String repOldPhotos(String number) {
    return 'These photos are from $number. Take new ones, or keep them if you skip.';
  }

  @override
  String get repReplaceOldPhotos => 'Replace old photos';

  @override
  String get repKeepOldPhotos => 'Skip, keep them';

  @override
  String get calcTitle => 'Calculator';

  @override
  String calcAddUp(String what) {
    return 'Add up: $what';
  }

  @override
  String costRemoved(String what) {
    return '$what removed';
  }

  @override
  String get calcOpen => 'Add up with the calculator';

  @override
  String get calcBack => 'Delete the last key';

  @override
  String get calcClear => 'Clear';

  @override
  String calcTotal(String amount) {
    return 'Total ₹$amount';
  }

  @override
  String calcUse(String amount) {
    return 'Use ₹$amount';
  }

  @override
  String get handOverDiscount => 'Give a discount';

  @override
  String get handOverDiscountTitle => 'Discount on the repair charge';

  @override
  String handOverDiscountLine(String amount, String reason) {
    return 'Discount − $amount · $reason';
  }

  @override
  String get handOverDiscountRemove => 'Remove the discount';

  @override
  String get handOverDiscountTooMuch =>
      'The discount is more than the charge. Remove it or change the charge.';

  @override
  String get repairDiscount => 'Discount';

  @override
  String get chargeBeforeDiscount => 'Charge before discount';

  @override
  String handOverWalletTooMuch(String amount) {
    return 'That is more than is left to pay ($amount)';
  }

  @override
  String get paidFromWallet => 'Paid from wallet';

  @override
  String repStillMissing(String list) {
    return 'Still missing: $list';
  }

  @override
  String repCostsOnly(String amount) {
    return 'Costs $amount';
  }

  @override
  String repCostsAndProfit(String costs, String profit) {
    return 'Costs $costs · profit $profit';
  }

  @override
  String get tourRepairWorksT => 'Does the phone work?';

  @override
  String get tourRepairWorksB =>
      'Works, No display or Dead. A dead phone is asked for less, and the job card says what could not be tested. Works also gives a code: type it on the laptop and the phone\'s details fill in by themselves.';

  @override
  String get repDraftsOnly => 'Only on this phone';

  @override
  String get repDraftFinish => 'Finish';

  @override
  String get repDraftNoPhone => 'Phone not filled in yet';

  @override
  String get repDraftReady => 'Everything is filled. Open it and save.';

  @override
  String get repDraftKept => 'Kept as a draft. Find it on Repairs.';

  @override
  String get repNoDrafts => 'No drafts';

  @override
  String get tourRepairDraftT => 'Finish later';

  @override
  String get tourRepairDraftB =>
      'Busy? Close it here and tap Leave. It is kept as a draft. Drafts wait in one line on Repairs, as many as you need.';

  @override
  String repDraftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drafts',
      one: '1 draft',
    );
    return '$_temp0';
  }

  @override
  String get lapTitle => 'Check with the laptop';

  @override
  String lapCodeEnds(String time) {
    return 'Code ends in $time';
  }

  @override
  String get lapStep1 => '1. Type this code on the laptop';

  @override
  String get lapStep2 => '2. Unlock the phone';

  @override
  String get lapStep3 => '3. Plug it in';

  @override
  String get lapSkip => 'Skip';

  @override
  String get lapCarryOn => 'Carry on with form';

  @override
  String get lapClose => 'Close';

  @override
  String get lapAsking => 'Getting a code…';

  @override
  String get lapChecking => 'Laptop is checking…';

  @override
  String get lapCheckingNote =>
      'Carry on, or keep it as a draft and do other work';

  @override
  String get lapCarryOnNote => 'Carry on with the form';

  @override
  String lapCode(String code) {
    return 'Code $code';
  }

  @override
  String lapTypeIt(String time) {
    return 'Type it on the laptop · $time';
  }

  @override
  String get lapOpen => 'Open';

  @override
  String get lapRead => 'Phone read';

  @override
  String lapFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boxes filled in',
      one: '1 box filled in',
    );
    return '$_temp0';
  }

  @override
  String get lapNotRead => 'Phone not read';

  @override
  String get lapFillBelow => 'Fill in the boxes below';

  @override
  String get lapFillFirst => 'Type the brand and model on the first step';

  @override
  String get lapExpired => 'Code expired';

  @override
  String get lapExpiredNote => 'Your form is kept';

  @override
  String get lapNewCode => 'New code';

  @override
  String get lapNoInternet => 'No answer. Check the internet and try again.';

  @override
  String get lapNoCode =>
      'The laptop check did not work. Try again, or skip it.';

  @override
  String get lapMeasured => 'Measured';

  @override
  String lapSays(String value) {
    return 'The laptop read $value';
  }

  @override
  String get lapUse => 'Use';

  @override
  String get lapStillT => 'The laptop is still checking';

  @override
  String get lapStillB =>
      'Brand and model are not here yet, so the job cannot be saved. Everything you typed is kept.';

  @override
  String get lapTypeMyself => 'Type brand and model myself';

  @override
  String get lapWait => 'Wait here';

  @override
  String get lapPhoneWorks => 'Phone works';

  @override
  String get lapDraftChecking => 'Laptop checking';

  @override
  String get lapNotYet => 'Phone not read yet';

  @override
  String lapIsRead(String name) {
    return '$name’s phone is read';
  }

  @override
  String get lapIsReadNoName => 'The phone is read';

  @override
  String get buyCameIn => 'When bought';

  @override
  String get buyWorksNote =>
      'Works: the laptop reads the phone and its locks while you fill in the rest.';

  @override
  String get buyReadsNote =>
      'Brand, model, RAM, storage, IMEI and serial fill in by themselves.';

  @override
  String get buyFillPhone => 'Fill them in on the Phone step';

  @override
  String get buyStillB =>
      'The phone’s details are not here yet, so the purchase cannot be saved. Everything you typed is kept.';

  @override
  String get buyNoLocks => 'No locks';

  @override
  String get buyLocksUnread => 'Locks not read';

  @override
  String get buyLocksUnreadB => 'Look in Settings on the phone before you pay';

  @override
  String get buyLockedT => 'Locked. Do not pay yet';

  @override
  String get buyLockedWord => 'Locked';

  @override
  String get lockGoogle => 'Google account';

  @override
  String get lockFindMy => 'Find My iPhone';

  @override
  String get lockCompany => 'Company or EMI app';

  @override
  String get lockOther => 'Another lock';

  @override
  String get lockSignedIn => 'Signed in';

  @override
  String get lockOn => 'On';

  @override
  String get lockAfterReset => 'The phone asks for it after a reset';

  @override
  String get lockFromFar => 'It can lock the phone from far away';

  @override
  String get lockTipAccounts =>
      'Ask the seller to open Settings, Accounts and remove them. Then check again.';

  @override
  String get lockTipFindMy =>
      'Ask the seller to open Settings, tap their name, and turn off Find My. Then check again.';

  @override
  String get lockTipCompany =>
      'The company or finance shop has to release this phone first. Ask the seller for that, then check again.';

  @override
  String get lockTipOther => 'Ask the seller to remove it. Then check again.';

  @override
  String get buySeeHow => 'See how';

  @override
  String get buyCheckAgain => 'Check again';

  @override
  String get buyDontBuy => 'Don’t buy this phone';

  @override
  String get buyCarryOnAnyway => 'Carry on anyway';

  @override
  String get buyDraftKept => 'Kept as a draft. Find it on Mobiles.';

  @override
  String get tourBuyWorksT => 'Does the phone work?';

  @override
  String get tourBuyWorksB =>
      'Works gives a code: type it on the laptop, and the phone’s details and locks are read while you go on. If the phone is locked you see a red warning before you pay. No display or Dead asks for less: no IMEI, and Model can be Not sure.';

  @override
  String get draftThrowTitle => 'Throw away this draft?';

  @override
  String get draftThrowBody =>
      'It is deleted from this phone. You cannot get it back.';

  @override
  String get draftThrowNo => 'Keep it';

  @override
  String get tourBuyDraftT => 'Finish later';

  @override
  String get tourBuyDraftB =>
      'Busy? Close it here and tap Leave. It is kept as a draft. Drafts wait in one line on Mobiles, as many as you need.';

  @override
  String lockTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String buyLockedAccounts(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names are signed in. Ask the seller to remove them.',
      one: '$names is signed in. Ask the seller to remove it.',
    );
    return '$_temp0';
  }

  @override
  String buyLockedFound(String names) {
    return 'Found: $names. Tap See how before you pay.';
  }

  @override
  String get shdOpenBill => 'Open the bill';

  @override
  String get shdOpenSupplier => 'Open the supplier';

  @override
  String get shdBoughtInBy => 'Bought in by';

  @override
  String shdLockedWhenBought(String names) {
    return 'Locked when bought: $names';
  }

  @override
  String get customerIdPhotosTitle => 'ID photos';

  @override
  String get customerIdPhotosNote =>
      'Photos of their Aadhaar or other ID cards. Pick several from the gallery at once, or use the camera.';

  @override
  String customerOwesTotal(String amount) {
    return 'Owes the shop $amount';
  }

  @override
  String customerRowDue(String amount) {
    return '$amount due';
  }

  @override
  String get supplierAddPhone => 'Add their number';

  @override
  String get supplierChangePhone => 'Change their number';

  @override
  String get supplierProductsTitle => 'Products from this supplier';

  @override
  String taskDoneBy(String name) {
    return 'Done by $name';
  }

  @override
  String get areaExpenses => 'expenses';

  @override
  String get areaSupplierPurchases => 'supplier purchases';

  @override
  String get idDetailsAddLine => 'Type a detail from the card (one per line)';

  @override
  String technicianOutside(String name) {
    return 'Outside: $name';
  }

  @override
  String get outsideLabourAddPerson => 'Add an outside person';

  @override
  String outsideLabourPhoneOf(String name) {
    return '$name\'s number';
  }

  @override
  String outsideLabourNotCosted(String count) {
    return 'Jobs with no amount typed yet: $count';
  }

  @override
  String get outsideLabourNoAmount => 'No amount yet';

  @override
  String get reportProfitToday => 'Today\'s profit';

  @override
  String get reportProfitTitle => 'Profit for this period';

  @override
  String reportProfitRepairs(String count) {
    return 'Repairs handed back ($count)';
  }

  @override
  String reportProfitPhones(String count) {
    return 'Second-hand phones sold ($count)';
  }

  @override
  String get reportProfitProducts => 'Products sold';

  @override
  String get reportProfitExpenses => 'Expenses taken off';

  @override
  String get reportProfitNote =>
      'What was charged less what it cost, then expenses taken off. Phones bought and supplier bills count when the phone or product is sold.';

  @override
  String get reportProfitEstimate =>
      'Some older bills had no cost price saved, so today\'s cost price was used for them.';

  @override
  String get billsWalkIn => 'Walk-in';

  @override
  String get billsWalkInLeaveEmpty => 'Leave empty for walk-in';

  @override
  String get billsWalkInOwed =>
      'Something is still owed. Take the full amount, or pick a customer.';

  @override
  String get billsWalkInPhone =>
      'A bill with a phone or an IMEI needs a customer.';

  @override
  String get billsWalkInWallet => 'Money from a wallet needs a customer.';

  @override
  String get billsWalkInFinanced => 'A financed bill needs a customer.';

  @override
  String get billsDoneTitle => 'Bill done';

  @override
  String get billsDoneShare => 'Share bill';

  @override
  String get billsDoneThanks => 'Thank on WhatsApp';

  @override
  String get billsCollectOldestFirst =>
      'The oldest bills and repairs are paid first';

  @override
  String get billsCollectTooMuch =>
      'That is more than they owe. Put the extra in their wallet instead.';

  @override
  String get billsDueBills => 'Bills';

  @override
  String get billsNewEnquiry => 'New enquiry';

  @override
  String get billsKeysLetters => 'ABC';

  @override
  String get billsKeysNumbers => '123';

  @override
  String get navDialExpense => 'Expense';

  @override
  String get navStartNew => 'New sale, repair, phone buy, enquiry or expense';

  @override
  String get navTourActionsBody =>
      'The jobs of the counter: a new sale, a new repair, buying a phone, noting an enquiry, and noting an expense. Each one\'s name shows beside it.';

  @override
  String get navNewEnquiry => 'New enquiry';

  @override
  String get navNewProduct => 'New product';

  @override
  String get navNewCustomer => 'New customer';

  @override
  String get phonesIdFromCustomer =>
      'ID card photos from their customer record';

  @override
  String get repairsAfterSaveWhatsApp => 'WhatsApp the customer';

  @override
  String get repairsAfterSaveOpen => 'Open job';

  @override
  String get repairsTakeAdvance => 'Take advance';

  @override
  String get repairsAdvanceAmount => 'Amount taken now';

  @override
  String repairsAdvanceTaken(String amount) {
    return 'Advance of $amount taken';
  }

  @override
  String get repairsHandOverOffline =>
      'No internet. Taking the whole amount needs internet. Taking part now and leaving the rest due works, and is sent when the phone is back online.';

  @override
  String get repairsSearchOlder => 'Search older jobs';

  @override
  String get repairsOlderJobs => 'Older jobs';

  @override
  String get repairsNoOlderJobs => 'No older jobs found for this.';

  @override
  String get phonesCostCheckTitle => 'Is this right?';

  @override
  String phonesCostCheckBody(String cost, String price) {
    return '$cost is as much as or more than the $price paid for this phone. Is the cost typed right?';
  }

  @override
  String get phonesCostCheckYes => 'Yes, it\'s right';

  @override
  String get phonesCostCheckNo => 'Change it';

  @override
  String phonesAddToPrice(String amount) {
    return 'Add $amount to the selling price';
  }

  @override
  String get faultsFindInList => 'Type to find';

  @override
  String get checkThePhone => 'Check the phone';

  @override
  String get allFine => 'All fine';

  @override
  String toCheckCount(int n) {
    return '$n to check';
  }

  @override
  String notWorkingCount(int n) {
    return '$n not working';
  }

  @override
  String get buyWhatPaid => 'What did you pay?';

  @override
  String get buyWhatSell => 'What will you sell it for?';

  @override
  String get walkInSeller => 'None, walk-in seller';

  @override
  String photoNOfM(int n, int total) {
    return 'Photo $n of $total';
  }

  @override
  String get askingPriceLater => 'Empty: it waits for a price';

  @override
  String get noPriceYet => 'No price yet';

  @override
  String get needsPrice => 'Needs price';

  @override
  String get showWord => 'Show';

  @override
  String get showAllPhones => 'Show all';

  @override
  String get waitsForPrice => 'Waiting for a selling price';

  @override
  String phonesWaitForPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phones wait for a price',
      one: '1 phone waits for a price',
    );
    return '$_temp0';
  }

  @override
  String get setThePrice => 'Set the price';

  @override
  String get waitsForOwnersPrice => 'Waits for the owner\'s price';

  @override
  String get waitsForOwnersPriceHelp =>
      'This phone has no selling price yet. The owner or an admin sets it, then it can be sold.';

  @override
  String get stockRepairCheckedStaff =>
      'Checks done. Tap Repair done to add the cost.';

  @override
  String get repHelpEstimate =>
      'The price you told the customer for this repair. The bill and the profit use it.';

  @override
  String get repHelpAdvance =>
      'Money the customer paid today. It comes off the bill when the phone is handed back.';

  @override
  String get repHelpRawMaterial =>
      'What the parts for this repair cost the shop. Example: a new screen ₹800.';

  @override
  String get repHelpOutsideLabour =>
      'What you pay someone outside the shop for this work. Pick who did it below.';

  @override
  String get repHelpProfit =>
      'The estimate minus the raw material and the outside labour. Green is a profit, red is a loss. Only people allowed to see profit see this.';

  @override
  String get setCardCharge => 'Card charge';

  @override
  String setCardChargeRule(String debit, String credit) {
    return 'Debit $debit%, credit $credit%';
  }

  @override
  String get setCardChargeOff => 'No card charge';

  @override
  String get setCardChargeHint =>
      'Added to the bill when a customer pays by card. Only the part paid by card is charged: on a bill, a repair, an advance, a down payment or a balance paid later.';

  @override
  String get setCardChargeExample =>
      'A ₹10,000 bill paid by debit card at 2.5% is ₹10,250. The ₹250 is shown on its own line on the bill.';

  @override
  String get cardDebit => 'Debit card';

  @override
  String get cardCredit => 'Credit card';

  @override
  String setCardChargeSample(String debit, String credit) {
    return '₹10,000 by card: $debit by debit, $credit by credit';
  }

  @override
  String get setCardChargeRefund =>
      'Give the card charge back on a cancel or return';

  @override
  String get setCardChargeRefundOn =>
      'The refund is everything the customer paid.';

  @override
  String get setCardChargeRefundOff => 'The refund leaves out the card charge.';

  @override
  String get setCardChargeTooHigh => 'At most 20%.';

  @override
  String get whichCard => 'Which card?';

  @override
  String cardChip(String card, String pct) {
    return '$card · $pct%';
  }

  @override
  String cardChargeLine(String card, String pct) {
    return 'Card charge ($card $pct%)';
  }

  @override
  String get onCardMachine => 'On the card machine';

  @override
  String advanceBackWithCharge(String amount) {
    return '$amount goes back, card charge included';
  }

  @override
  String get attLatePerMinute => 'Cut by the minute';

  @override
  String get attLateMinuteHelp =>
      'Each minute late, and each minute left early, comes off the day\'s pay. For 10 to 6 at ₹200 a day, 10 minutes late takes about ₹4. Within the grace time nothing is cut. Hourly pay is not cut: it pays only the hours worked.';

  @override
  String get attMinuteAmountBox => 'Own amount a minute (empty: from the pay)';

  @override
  String attLeftEarlyBy(int min) {
    return 'Left $min min early';
  }

  @override
  String get attEarlyMarks => 'Left early';

  @override
  String salMinuteCutLine(int min) {
    return 'Late and left early ($min min)';
  }

  @override
  String salMinuteRate(String amount) {
    return '$amount a minute';
  }

  @override
  String salCutLate(int min) {
    return 'late $min min';
  }

  @override
  String salCutEarly(int min) {
    return 'left early $min min';
  }

  @override
  String get summaryTitle => 'Your shop at a glance';

  @override
  String get summaryTapHint => 'Tap a number to see where it comes from.';

  @override
  String get summaryHelp =>
      'These are the main numbers for the dates picked above. Money in and money out are payments, counted on the day they were paid. Profit is what you earned on what you sold or repaired, after its cost and your expenses. So profit is not money in minus money out. Example: a phone you buy today for ₹15,000 and sell next week for ₹18,000 is ₹15,000 money out today, and ₹3,000 profit next week.';

  @override
  String get helpTooltip => 'What does this mean?';

  @override
  String get summaryHowWorked => 'How it is worked out';

  @override
  String get summaryMoneyIn => 'Money customers paid you';

  @override
  String get summaryMoneyInNote =>
      'Bills, repairs and phones sold, on the day paid';

  @override
  String get summaryMoneyOut => 'Money you paid out';

  @override
  String get summaryMoneyOutNote =>
      'Phones bought, suppliers, expenses and refunds';

  @override
  String get summaryProfit => 'Profit you made';

  @override
  String get summaryProfitNote =>
      'Sales and repairs, minus their cost and expenses';

  @override
  String get summaryLeft => 'Money left';

  @override
  String get summaryLeftNote => 'Money in minus money out';

  @override
  String get summaryCustomersOweNote =>
      'Bills and repairs not paid yet, from any date';

  @override
  String get summarySellersNote =>
      'Phones you bought and have not fully paid for';

  @override
  String get summarySuppliersNote =>
      'Stock you bought and have not fully paid for';

  @override
  String get summaryByHowPaid => 'By how it was paid';

  @override
  String get summaryByWhat => 'By what it was for';

  @override
  String get summaryInMinusOut => 'Money in minus money out';

  @override
  String get summaryMoneyInHow =>
      'Every payment customers made in these dates, counted on the day it was paid: at the counter, a balance paid later, a repair advance or pickup, a phone sold without a bill, and a finance company\'s share of a bill. Example: a ₹10,000 bill paid ₹6,000 today and ₹4,000 next week counts ₹6,000 today and ₹4,000 next week.';

  @override
  String get summaryMoneyOutHow =>
      'Every payment the shop made in these dates: to sellers of phones you bought, to suppliers, to outside workers, expenses like rent, salary and tea, refunds and change given back. Example: rent ₹8,000 and tea ₹200 make ₹8,200 money out.';

  @override
  String get summaryProfitHow =>
      'For each repair handed back: the price charged minus parts, raw material and outside work. For each phone sold: the selling price minus everything it cost (buy price, repairs, other costs). For each product sold: its price minus its cost price. Then the expenses are taken off. Example: a phone bought for ₹15,000 with a ₹500 repair, sold for ₹18,000, makes ₹2,500.';

  @override
  String get summaryProfitWhy =>
      'A phone you buy this month and sell next month is money out this month, but its profit counts only in the month it is sold.';

  @override
  String get summaryEachPhone => 'Each phone sold';

  @override
  String summaryPhoneLine(String sold, String cost) {
    return 'Sold for $sold, cost $cost';
  }

  @override
  String get summaryNoPhones => 'No second-hand phone sold in these dates.';

  @override
  String get summaryCustomersOweHow =>
      'Bills and repairs where the customer has not paid the full amount yet. This is everything owed today, from any date, not only the dates picked. Example: a ₹5,000 repair where the customer paid ₹3,000 leaves ₹2,000 here.';

  @override
  String get summarySellersHow =>
      'Phones you bought where you have not paid the seller in full yet. This is everything you owe today, from any date. Example: you bought a phone for ₹25,000 and paid ₹15,000, so ₹10,000 shows here.';

  @override
  String get summarySuppliersHow =>
      'Stock you bought from suppliers and have not paid in full yet. This is everything you owe today, from any date.';

  @override
  String get summaryOpenList => 'Open the list';

  @override
  String get helpProfitCard =>
      'Profit for these dates, part by part. Each part is what you charged minus what it cost. Expenses are taken off at the end. Example: repairs ₹4,000 + phones ₹2,500 + products ₹1,000 − expenses ₹1,500 = ₹6,000.';

  @override
  String get helpDayByDay =>
      'How much you took on bills each day (each week for long dates). Tap a column to see that day. The tallest column is your best day.';

  @override
  String get helpCashBook =>
      'Every payment in and out, by how it was paid and by day. Left over is money in minus money out. The Cash row is your drawer. Example: ₹20,000 in and ₹8,200 out leaves ₹11,800.';

  @override
  String get helpHowPaid =>
      'How customers paid for bills and repairs: cash, UPI, card or a finance company. Wallet used and money still owed are shown under it.';

  @override
  String get helpActivity =>
      'How many bills, repairs, phones and new customers there were in these dates. These are counts, not money.';

  @override
  String get helpWhatSold =>
      'The items that brought in the most money on bills in these dates, and how many of each were sold.';

  @override
  String get helpMoneyOut =>
      'What the money went on: phones bought, suppliers, outside work, each kind of expense and refunds. Cash left in the drawer is cash in minus cash out, the figure to check at closing.';

  @override
  String get helpNotSettled =>
      'Money not paid yet, from any date: what customers owe you, what you owe sellers and suppliers, advances you are holding and wallet credit. Costs written with no payment are listed so you can check them.';

  @override
  String get rateWhatYouLiked => 'What did you like? Tap any.';

  @override
  String get rateWhatWentWrong => 'What went wrong? Tap any.';

  @override
  String get rateReasonLate => 'Not ready on time';

  @override
  String get rateReasonNotFixed => 'Problem not fixed';

  @override
  String get rateReasonRude => 'Staff were not polite';

  @override
  String get rateReasonTooCostly => 'Price too high';

  @override
  String get rateReasonFast => 'Quick service';

  @override
  String get rateReasonFriendly => 'Friendly staff';

  @override
  String get rateReasonGoodWork => 'Good repair work';

  @override
  String get rateReasonFairPrice => 'Fair price';

  @override
  String rewardPayTitle(String name) {
    return 'Rating reward for $name';
  }

  @override
  String rewardSums(String earned, String paid, String due) {
    return 'Earned $earned from ratings. $paid paid, so $due is still to give.';
  }

  @override
  String rewardSumsAllPaid(String earned) {
    return 'Earned $earned from ratings. All of it is paid.';
  }

  @override
  String get rewardNothingDue => 'Nothing is due now.';

  @override
  String get rewardPaidBefore => 'Paid before';

  @override
  String get rewardUndo => 'Undo';

  @override
  String rewardMoreThanDue(String amount) {
    return 'That is more than is due ($amount).';
  }

  @override
  String get rewardPay => 'Pay';

  @override
  String rewardUndoQuestion(String amount) {
    return 'Take back this payment of $amount?';
  }

  @override
  String get rewardUndoBody =>
      'The payment and its entry in Money out are both removed.';

  @override
  String get rewardUndone => 'Payment taken back.';

  @override
  String rewardPaidSaved(String amount, String name) {
    return 'Paid $amount to $name. It is in Money out as a staff reward.';
  }

  @override
  String get rewardNotPaid => 'Could not pay. Try again.';

  @override
  String get ratingRewardsTitle => 'Rating rewards';

  @override
  String get ratingRewardsOffHint =>
      'Give staff money for good ratings: set an amount for each star.';

  @override
  String get ratingRewardsSetUp => 'Set up';

  @override
  String get ratingRewardsCardHint =>
      'Each rating adds the amount for its stars to the person who did the repair or made the bill. Tap a name to open the wallet.';

  @override
  String get ratingRewardsNoneYet => 'No rewards earned yet.';

  @override
  String ratingRewardOne(String amount) {
    return 'This rating earned $amount.';
  }

  @override
  String get setRatingRewardsOff => 'Off: no reward for any rating';

  @override
  String get setRatingRewardsHint =>
      'Give staff money for good ratings. Each rating adds the amount for its stars to the person who did the repair or made the bill. Leave a box empty or 0 for nothing.';

  @override
  String get setRatingRewardsExtra =>
      'A change counts for ratings given after you save. Older ratings keep what they earned. Pay it on the Ratings page or the Staff page: each payment goes into Money out as a staff reward.';

  @override
  String get setRatingRewardsExample =>
      '5 stars = ₹50, 4 stars = ₹20, 1 to 3 stars = nothing. A 5 star rating for Kumar\'s repair adds ₹50 to what the shop owes Kumar.';

  @override
  String get ratingOneStar => '1 star';

  @override
  String ratingStars(String stars) {
    return '$stars stars';
  }

  @override
  String get expenseKindStaffReward => 'Staff reward';

  @override
  String get expenseLinkedReward =>
      'This is a staff rating reward. Take it back on the Ratings page or the Staff page.';

  @override
  String get staffPayReward => 'Pay rating reward';

  @override
  String get attRowDue => 'due';

  @override
  String get attRowPaid => 'Paid';

  @override
  String get attLegendOpen => 'No punch out';

  @override
  String get attLegendLate => 'Late or left early';

  @override
  String get attLateEarlyMin => 'Late and left early';

  @override
  String attLateCutToday(int min, String amount) {
    return '$min min late today, $amount cut';
  }

  @override
  String attDayLateCut(int min, String amount) {
    return 'Came in $min min late, so $amount is cut.';
  }

  @override
  String attDayEarlyCut(int min, String amount) {
    return 'Left $min min early, so $amount is cut.';
  }

  @override
  String attDayBothCut(int late, int early, String amount) {
    return 'Came in $late min late and left $early min early, so $amount is cut.';
  }

  @override
  String get attDayOpenHint =>
      'There is no punch out yet, so this day is not paid. Add the punch out to count it.';

  @override
  String attMonthCutLine(int min, String amount) {
    return '$min min late or early this month, so $amount is cut from pay.';
  }

  @override
  String get attMonthOnTime => 'No late or early minutes this month.';

  @override
  String get pprShared => 'Shared on every paper';

  @override
  String get pprSharedSub => 'Logo, hours, watermark';

  @override
  String get pprBillSub => 'When they buy';

  @override
  String get pprJobCardSub => 'When a phone comes in';

  @override
  String get pprFinalBillSub => 'When it is handed back';

  @override
  String get pprDeclarationSub => 'Signed by the seller';

  @override
  String get pprPayslipSub => 'Given to staff';

  @override
  String get pprSharedOnly => 'Only the shared parts can be changed';

  @override
  String get pprListHint =>
      'Each paper has its own words. Tap one to see it and change them.';

  @override
  String get pprTapHint =>
      'Tap a green box to change its words. Nothing is kept until you tap Save.';

  @override
  String get pprFilledIn => 'Filled in when you print';

  @override
  String get pprEveryPaper => 'This changes every paper.';

  @override
  String get pprLogoAtOnce => 'The logo is saved as soon as you choose it.';

  @override
  String get pprSeeRealPrint => 'See the real print';

  @override
  String get pprLeaveBody =>
      'Your changes to this paper are not saved. Papers still print the old words.';

  @override
  String get pprNoWatermark => 'No watermark (tap to add)';

  @override
  String get pprAddHours => 'Tap to add business hours';

  @override
  String get pprNothingPrinted => 'Nothing printed here (tap to add)';

  @override
  String get pprSaysShared => 'Your logo is on every paper';

  @override
  String get pprSaysNoLogo => 'No logo yet';

  @override
  String get pprSaysBillOwn => 'Your own words';

  @override
  String get pprSaysBillStd => 'Standard words';

  @override
  String get pprSaysJobOwn => 'Your own terms';

  @override
  String get pprSaysJobStd => 'Standard terms';

  @override
  String get pprSaysFinalOwn => 'Your own warranty words';

  @override
  String get pprSaysFinalStd => 'Standard warranty words';

  @override
  String get pprSaysDeclOwn => 'Your own declaration';

  @override
  String get pprSaysDeclStd => 'Standard declaration';

  @override
  String get pprSaysPayslip => 'Logo, hours, watermark';

  @override
  String get pprSavedNote =>
      'Saved. Every paper you print from now on uses these words.';

  @override
  String talkProfitToday(String amount) {
    return 'You made $amount profit today.';
  }

  @override
  String talkProfitRange(String amount) {
    return 'You made $amount profit in these dates.';
  }

  @override
  String talkLossToday(String amount) {
    return 'You are at a loss of $amount today.';
  }

  @override
  String talkLossRange(String amount) {
    return 'You are at a loss of $amount in these dates.';
  }

  @override
  String get talkNothingToday =>
      'Nothing has been sold or handed back today yet.';

  @override
  String get talkNothingRange =>
      'Nothing was sold or handed back in these dates.';

  @override
  String talkMostlyFrom(String thing) {
    return 'Most of it came from $thing.';
  }

  @override
  String get talkThingRepairs => 'repairs';

  @override
  String get talkThingPhones => 'second-hand phones';

  @override
  String get talkThingProducts => 'products sold on bills';

  @override
  String talkMoney(String moneyIn, String moneyOut) {
    return 'Customers paid you $moneyIn, and you paid out $moneyOut.';
  }

  @override
  String talkCustomersOwe(String amount) {
    return 'Customers still owe you $amount.';
  }

  @override
  String talkSellersOwed(String amount) {
    return 'You still owe phone sellers $amount.';
  }

  @override
  String get myDayRepairsDone => 'Repairs done';

  @override
  String get myDayPhonesSold => 'Phones sold';

  @override
  String get myDayRating => 'Rating';

  @override
  String myDayInCount(int inNow, int total) {
    return '$inNow of $total are in now';
  }

  @override
  String myDayAllIn(int total) {
    return 'All $total are in now';
  }

  @override
  String get myDayNobodyIn => 'Nobody is in yet';

  @override
  String myDayYouAreIn(String time) {
    return 'You\'re in since $time';
  }

  @override
  String myDayYouLeft(String time) {
    return 'You left at $time';
  }

  @override
  String get myDayNotInYet => 'You\'re not in yet';

  @override
  String myDayLateBy(int min) {
    return 'You came in $min min late';
  }

  @override
  String get myDayNoStaff => 'No staff added yet';

  @override
  String get myDayOpenProfile => 'Open my profile';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profileShop => 'Shop';

  @override
  String get profileRole => 'Role';

  @override
  String get profileAccount => 'Account';

  @override
  String get profilePayslips => 'Payslips';

  @override
  String get profilePayslipsStaff => 'Your month, pay and payslips';

  @override
  String get profilePayslipsOwner => 'Everybody\'s month and payslips';

  @override
  String get profileLanguageShop => 'Set for the whole shop by the owner';

  @override
  String get tourMyDayTitle => 'Your day';

  @override
  String get tourMyDayBody =>
      'Staff punch in here and see today\'s repairs, phones sold and rating. The owner sees who is in. Tap the name to open your profile.';

  @override
  String repairsSplitCashError(String amount) {
    return 'How much came in cash? Type more than ₹0 and less than $amount, and the rest goes by UPI.';
  }

  @override
  String get repairsSplitUpiRest => 'The rest by UPI';

  @override
  String repairsSplitSays(String cash, String upi) {
    return '$cash in cash and $upi by UPI.';
  }

  @override
  String get asstButton => 'Assistant';

  @override
  String get asstTitle => 'Today';

  @override
  String get asstNeedsNone => 'Nothing needs you right now.';

  @override
  String get asstNeedsOne => '1 thing needs you.';

  @override
  String asstNeedsMany(String count) {
    return '$count things need you.';
  }

  @override
  String asstBadgeLabel(String count) {
    return 'Assistant, $count things need you';
  }

  @override
  String asstCouldNotRead(String area) {
    return 'I couldn\'t read $area, so it isn\'t counted here.';
  }

  @override
  String asstLateToday(String who, String what) {
    return '$who\'s $what was promised for earlier today.';
  }

  @override
  String asstLateYesterday(String who, String what) {
    return '$who\'s $what was promised yesterday.';
  }

  @override
  String asstLateDays(String who, String what, String days) {
    return '$who\'s $what was promised $days days ago.';
  }

  @override
  String asstLateMany(String count) {
    return '$count repairs are past their promised day.';
  }

  @override
  String asstReady(String who, String what) {
    return '$who\'s $what is ready to hand over.';
  }

  @override
  String asstReadyMany(String count) {
    return '$count repairs are ready to hand over.';
  }

  @override
  String asstApprove(String who, String what, String amount) {
    return '$who hasn\'t said yes to $amount for the $what yet.';
  }

  @override
  String asstApproveNoPrice(String who, String what) {
    return '$who hasn\'t said yes to the repair price for the $what yet.';
  }

  @override
  String asstApproveMany(String count) {
    return '$count customers haven\'t said yes to a repair price yet.';
  }

  @override
  String asstPartsOne(String who, String what) {
    return '$who\'s $what is waiting for parts.';
  }

  @override
  String asstPartsMany(String count) {
    return '$count repairs are waiting for parts.';
  }

  @override
  String asstOutsideOne(String who, String what) {
    return '$who has the $what for outside work.';
  }

  @override
  String asstOutsideMany(String who, String count) {
    return '$who has $count repairs for outside work.';
  }

  @override
  String get asstDueTodayOne => '1 repair is promised for today.';

  @override
  String asstDueTodayMany(String count) {
    return '$count repairs are promised for today.';
  }

  @override
  String asstCallBack(String who, String what) {
    return 'Ring $who back today about the $what.';
  }

  @override
  String asstCallBackPlain(String who) {
    return 'Ring $who back today.';
  }

  @override
  String asstCallBackMany(String count) {
    return '$count people are waiting for a call back today.';
  }

  @override
  String asstMatchSame(String who, String what) {
    return '$who asked for a $what, and one just came in. Give them a call.';
  }

  @override
  String asstMatchNear(String phone, String what, String who) {
    return 'A $phone just came in. It is close to the $what $who asked for, and in their price. Give them a call.';
  }

  @override
  String asstMatchMaybe(String phone, String who, String what) {
    return 'A $phone just came in. $who asked for a $what, so it may suit them.';
  }

  @override
  String asstMatchMany(String count) {
    return '$count phones came in that customers asked for.';
  }

  @override
  String asstMetaMatchPrice(String amount) {
    return 'Price $amount';
  }

  @override
  String get asstMetaMatchNoPrice => 'No price yet';

  @override
  String asstMetaMatchBudget(String amount) {
    return 'They said $amount';
  }

  @override
  String asstMetaMatchLastSold(String amount) {
    return 'Last sold at $amount';
  }

  @override
  String get asstMetaMatchNoCheck => 'Price not checked';

  @override
  String asstOwes(String who, String amount) {
    return '$who still owes $amount.';
  }

  @override
  String asstOwesDays(String who, String amount, String days) {
    return '$who still owes $amount, for $days days now.';
  }

  @override
  String asstOwesMore(String count, String amount) {
    return '$count more customers owe $amount in all.';
  }

  @override
  String asstOwesMoreOne(String amount) {
    return '1 more customer owes $amount.';
  }

  @override
  String asstSellerOne(String who, String amount, String what) {
    return 'You still owe $who $amount for the $what.';
  }

  @override
  String asstSellerMany(String who, String amount, String count) {
    return 'You still owe $who $amount for $count phones.';
  }

  @override
  String asstSellersMore(String count, String amount) {
    return 'You owe $count more sellers $amount in all.';
  }

  @override
  String asstSellersMoreOne(String amount) {
    return 'You owe 1 more seller $amount.';
  }

  @override
  String asstLabour(String who, String amount) {
    return 'You owe $who $amount for outside work.';
  }

  @override
  String asstSupplier(String who, String amount) {
    return 'You owe $who $amount for stock.';
  }

  @override
  String asstPay(String who, String month, String amount) {
    return '$who\'s $month pay of $amount isn\'t marked paid yet.';
  }

  @override
  String asstPayNoAmount(String who, String month) {
    return '$who\'s $month pay isn\'t marked paid yet.';
  }

  @override
  String asstStaffLate(String who, String minutes) {
    return '$who came in $minutes min late today.';
  }

  @override
  String asstStaffLateCut(String who, String minutes, String amount) {
    return '$who came in $minutes min late today, so $amount is cut.';
  }

  @override
  String asstPriceOne(String what) {
    return 'The $what is waiting for a selling price.';
  }

  @override
  String asstPriceMany(String count) {
    return '$count phones are waiting for a selling price.';
  }

  @override
  String get asstLowOne => '1 product is running low.';

  @override
  String asstLowMany(String count) {
    return '$count products are running low.';
  }

  @override
  String get asstDraftOne => '1 bill was started and not finished.';

  @override
  String asstDraftMany(String count) {
    return '$count bills were started and not finished.';
  }

  @override
  String asstProfit(String amount) {
    return 'You made $amount profit today.';
  }

  @override
  String asstProfitFrom(String amount, String what) {
    return 'You made $amount profit today, mostly from the $what.';
  }

  @override
  String asstProfitRepairs(String amount) {
    return 'You made $amount profit today, mostly from repairs.';
  }

  @override
  String asstProfitPhones(String amount) {
    return 'You made $amount profit today, mostly from second-hand phones.';
  }

  @override
  String asstProfitProducts(String amount) {
    return 'You made $amount profit today, mostly from products.';
  }

  @override
  String asstLoss(String amount) {
    return 'You\'re $amount down today so far.';
  }

  @override
  String get asstHandOver => 'Hand over';

  @override
  String get asstPayButton => 'Pay';

  @override
  String get asstSetPrice => 'Set price';

  @override
  String get asstOpen => 'Open';

  @override
  String get asstOpenPage => 'Open their page';

  @override
  String asstOwesYou(String amount) {
    return 'Owes you $amount';
  }

  @override
  String asstYouOwe(String amount) {
    return 'You owe them $amount';
  }

  @override
  String get asstNothingOwed => 'Nothing owed either way.';

  @override
  String get asstMoveHint => 'Drag the round button to move it.';

  @override
  String asstRewards(String who, String amount) {
    return '$who has $amount in rating rewards still to be given.';
  }

  @override
  String get attAutoOutTag => 'Punched out at closing';

  @override
  String get attAutomatic => 'automatic';

  @override
  String attDayAutoOut(String time) {
    return 'No punch out, so the app punched out at $time, closing time. Add a punch out by hand if they left at another time.';
  }

  @override
  String get myDayToCollect => 'To collect';

  @override
  String get reportCollected => 'collected';

  @override
  String get reportStepRepairs => 'Repairs';

  @override
  String get reportStepPhones => 'Phones';

  @override
  String get reportStepProducts => 'Products';

  @override
  String get reportStepExpenses => 'Expenses';

  @override
  String get reportStepProfit => 'Profit';

  @override
  String settleToYou(String amount) {
    return 'Owed to you $amount';
  }

  @override
  String settleYouOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String suppliersOweLabel(int count) {
    return 'You owe suppliers · $count to pay';
  }

  @override
  String outsideOweLabel(int count) {
    return 'You owe for outside work · $count to pay';
  }

  @override
  String sellersOweLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sellers',
      one: '1 seller',
    );
    return 'Still to pay to $_temp0';
  }

  @override
  String get nextLabelTitle => 'Next label';

  @override
  String productsAndUnits(int lines, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines products',
      one: '1 product',
    );
    String _temp1 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units',
      one: '1 unit',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get retailWord => 'Retail';

  @override
  String enquiriesWonOfClosed(int won, int closed) {
    return '$won of $closed closed became business';
  }

  @override
  String enquiriesStillOpen(int count) {
    return '$count open';
  }

  @override
  String get labelPrintAgain => 'Print again';

  @override
  String get labelOpenRecord => 'Open record';

  @override
  String get walletToPay => 'To pay';

  @override
  String get walletPaid => 'Paid';

  @override
  String get walletPayments => 'Payments';

  @override
  String get walletNoPayments => 'No payments yet.';

  @override
  String get navMyWallet => 'My wallet';

  @override
  String get lineMyWallet => 'Money you earned from ratings';

  @override
  String get introMyWallet =>
      'When a customer gives good stars for your repair or your bill, you earn the amount the owner has set. Here you see what you earned, what was paid and what is still to collect.';

  @override
  String get rewardNotUndone => 'Could not take it back. Try again.';

  @override
  String get rewardWalletEarned => 'Earned';

  @override
  String get financeCompany => 'Finance company';

  @override
  String get financeCompanySearch => 'Search company';

  @override
  String get financeCompanyNone => 'No company found';

  @override
  String financeRest(String company, String amount) {
    return '$company pays the rest: $amount. The customer owes nothing.';
  }

  @override
  String financeNothing(String company) {
    return '$company pays ₹0. Did the customer pay it all? Change Paid by to Cash, UPI or Card.';
  }

  @override
  String get discountAdd => 'Add discount';

  @override
  String get discountOwnAmount => 'Your own amount';

  @override
  String get discountRemove => 'Remove the discount';

  @override
  String finalPriceBelow(String amount) {
    return 'Type a price below $amount';
  }

  @override
  String profitLeft(String amount) {
    return '$amount profit left';
  }

  @override
  String get lineSetLanguage => 'The language this shop works in';

  @override
  String get lineSetChecklist =>
      'Every item is ticked before a repair is handed back';

  @override
  String get lineSetRewards => 'A saved customer earns points on what they pay';

  @override
  String get lineSetCardCharge =>
      'Added to the bill when a customer pays by card';

  @override
  String get lineSetRatingRewards => 'Give staff money for good ratings';

  @override
  String get lineSetReminders => 'What this phone tells you, and when';

  @override
  String get lineSetPrinter => 'Each phone in the shop chooses its own printer';

  @override
  String get lineSetWeb => 'Optional. Rating links work without it';

  @override
  String get lineSetAnswers =>
      'After the stars, the customer can tap one of these';

  @override
  String setBillBecomes(String bill) {
    return 'A $bill bill becomes';
  }

  @override
  String setDiscountBecomes(String bill, String amount) {
    return 'A $bill bill becomes $amount';
  }

  @override
  String setPointsEarn(String bill) {
    return 'A $bill bill earns';
  }

  @override
  String get setPointsWhere => 'on the customer\'s wallet';

  @override
  String get setFiveStarGives => 'One 5 star rating gives';

  @override
  String get notifBatteryTitle => 'Alarms and battery saving';

  @override
  String onShelfNowCount(String count) {
    return 'On the shelf now: $count';
  }

  @override
  String get onShelfHelp =>
      'Stock is changed from the product page, with a reason, never from this form.';

  @override
  String get asstGroupNow => 'Needs you now';

  @override
  String get asstGroupMoney => 'Money';

  @override
  String get asstGroupStaff => 'Staff';

  @override
  String get asstGroupShop => 'Stock and bills';

  @override
  String get asstGroupToday => 'Today so far';

  @override
  String asstChipLate(String count) {
    return '$count late';
  }

  @override
  String asstChipReady(String count) {
    return '$count ready';
  }

  @override
  String asstChipCollect(String amount) {
    return '$amount to collect';
  }

  @override
  String asstChipPay(String amount) {
    return '$amount to pay';
  }

  @override
  String asstMetaReadySince(String time) {
    return 'Ready since $time';
  }

  @override
  String asstMetaPromised(String date) {
    return 'Promised $date';
  }

  @override
  String asstMetaSince(String date) {
    return 'Since $date';
  }

  @override
  String asstMetaDue(String date) {
    return 'Due $date';
  }

  @override
  String get asstMetaOwedOnOne => 'On 1 bill or repair';

  @override
  String asstMetaOwedOn(String count) {
    return 'On $count bills and repairs';
  }

  @override
  String get asstProfitLabel => 'Profit today';

  @override
  String get asstLossLabel => 'Down today so far';

  @override
  String asstMostlyFrom(String what) {
    return 'Mostly from the $what.';
  }

  @override
  String get asstMostlyRepairs => 'Mostly from repairs.';

  @override
  String get asstMostlyPhones => 'Mostly from second-hand phones.';

  @override
  String get asstMostlyProducts => 'Mostly from products.';

  @override
  String get asstKindCustomer => 'Customer';

  @override
  String get asstKindSeller => 'Sold you a phone';

  @override
  String get asstKindLabour => 'Outside labour';

  @override
  String get asstKindSupplier => 'Supplier';

  @override
  String get asstKindStaff => 'Staff';

  @override
  String get asstOwesYouLabel => 'Owes you';

  @override
  String get asstYouOweLabel => 'You owe them';

  @override
  String asstForDays(String days) {
    return 'For $days days';
  }

  @override
  String get asstTheirPage => 'Their page';

  @override
  String get asstOpenThings => 'Open things';

  @override
  String get asstHideHint => 'Swipe a message left to hide it until tomorrow.';

  @override
  String get asstHidden => 'Hidden until tomorrow';

  @override
  String get asstUndo => 'Undo';

  @override
  String get ckScan => 'Scan checkup';

  @override
  String get ckScanHint =>
      'Run the checkup in the French Mobiles app, then scan its code.';

  @override
  String get ckPoint => 'Point at the code on the other phone';

  @override
  String get ckNoCamera => 'The camera cannot be used here.';

  @override
  String get ckNotOne => 'This is not a checkup code';

  @override
  String get ckNewer => 'This code is from a newer app. Update Shop Manager.';

  @override
  String get ckAgain => 'Scan again';

  @override
  String ckChecked(String when) {
    return 'Checked $when';
  }

  @override
  String ckTodayAt(String time) {
    return 'today, $time';
  }

  @override
  String ckPassed(int n) {
    return '$n passed';
  }

  @override
  String ckByHandCount(int n) {
    return '$n to check by hand';
  }

  @override
  String get ckFrom => 'From the checkup';

  @override
  String get ckByHand => 'Check by hand';

  @override
  String get ckRightPhone => 'Is this the right phone?';

  @override
  String get ckOtherKind => 'One is an iPhone and the other is not.';

  @override
  String get ckOtherName =>
      'The names are not the same. Some phones give only a code number.';

  @override
  String get ckOld => 'This checkup is more than a day old.';

  @override
  String get ckThisForm => 'Here';

  @override
  String get ckTheCheckup => 'The checkup';

  @override
  String get ckUseIt => 'Yes, use it';

  @override
  String ckLeftTitle(int n) {
    return '$n checks are left';
  }

  @override
  String get ckLeftTitleOne => '1 check is left';

  @override
  String get ckLeftBody =>
      'The checkup could not test these. Please look at them yourself.';

  @override
  String get ckLook => 'Check them';

  @override
  String get ckAllGood => 'They are fine';

  @override
  String ckBroken(String parts) {
    return 'Did not work in the checkup: $parts';
  }

  @override
  String ckNotTested(String parts) {
    return 'Not tested, check by hand: $parts';
  }

  @override
  String ckTicks(String test) {
    return 'Checkup: $test';
  }

  @override
  String ckPickTitle(String line) {
    return 'What ticks “$line”?';
  }

  @override
  String get ckSetHint =>
      'Tap a line to choose which test of a scanned checkup ticks it. By hand means a person always ticks it.';

  @override
  String get ckTestSims => 'Both SIM slots';

  @override
  String get ckTestCameras => 'Both cameras';

  @override
  String get ckTestSound => 'Speaker and earpiece';

  @override
  String get ckTestWifiBt => 'Wi-Fi and Bluetooth';

  @override
  String get ckTestButtons => 'Volume and power buttons';

  @override
  String get ckPartTouch => 'Touch';

  @override
  String get ckPartFrontCamera => 'Front camera';

  @override
  String get ckPartBackCamera => 'Back camera';

  @override
  String get ckPartFlashlight => 'Flashlight';

  @override
  String get ckPartSpeaker => 'Speaker';

  @override
  String get ckPartEarpiece => 'Earpiece';

  @override
  String get ckPartMic => 'Microphone';

  @override
  String get ckPartWifi => 'Wi-Fi';

  @override
  String get ckPartBluetooth => 'Bluetooth';

  @override
  String get ckPartData => 'Mobile data';

  @override
  String get ckPartSim1 => 'SIM slot 1';

  @override
  String get ckPartSim2 => 'SIM slot 2';

  @override
  String get ckPartPort => 'Charging';

  @override
  String get ckPartUnlock => 'Fingerprint or face';

  @override
  String get ckPartVolume => 'Volume buttons';

  @override
  String get ckPartPower => 'Power button';

  @override
  String get ckPartMute => 'Mute switch';

  @override
  String get ckPartProximity => 'Proximity sensor';

  @override
  String saleGroupGone(String name) {
    return 'The discount group $name is no longer in Settings, so it was taken off this bill.';
  }

  @override
  String get zeroBillTitle => 'This bill comes to ₹0';

  @override
  String get zeroBillBody =>
      'Nothing is paid for what is on it. Complete it anyway?';

  @override
  String get zeroBillYes => 'Complete at ₹0';

  @override
  String get saleKeptAfterTry =>
      'Kept as a draft: Complete was tried once, so part of it may have gone through. Open it from Sales to finish it or cancel it.';

  @override
  String saleDiscountUnderPrice(String price) {
    return 'The bill is now below the price agreed ($price), so its discount was taken off.';
  }

  @override
  String saleDiscountCapped(String amount) {
    return 'The discount was more than the bill now comes to, so it is $amount now.';
  }

  @override
  String saleScanCannotSell(String name, String why) {
    return '$name cannot go on the bill: $why';
  }

  @override
  String get billNotFinishedPill => 'Not finished';

  @override
  String billNotFinishedWhy(String reason) {
    return 'This bill waited for the internet but could not finish by itself: $reason Open it, fix it and press Complete.';
  }

  @override
  String buyPriceBelowPaid(String amount) {
    return '$amount was already paid to the seller, so the price cannot be less.';
  }

  @override
  String thankYouPurchaseOwed(String shop, String phone, String amount) {
    return 'Thank you for selling your $phone to $shop. We will pay you $amount.';
  }

  @override
  String thankYouPurchasePart(
    String shop,
    String phone,
    String paid,
    String owed,
  ) {
    return 'Thank you for selling your $phone to $shop. Paid to you: $paid. Still to pay you: $owed.';
  }

  @override
  String repAdvanceBackHow(String amount) {
    return '$amount goes back to the customer. How?';
  }

  @override
  String get repEditDraftBack =>
      'Your changes from last time are back. Save to keep them, or close with X to throw them away.';

  @override
  String outsideLabourPayOnlyJobs(String name) {
    return 'This job\'s outside work is $name\'s. To pay someone else, first change the person in Add or change costs.';
  }

  @override
  String openingStockNotAdded(String what) {
    return '$what is saved, but the opening stock was not added. Add it with Receive on its page.';
  }

  @override
  String pickKnownCustomer(String name) {
    return 'Pick $name instead';
  }

  @override
  String importSomeFailed(int added, int failed) {
    return '$added added. $failed could not be saved. Tap Add to try them again.';
  }

  @override
  String setDiscountNameTaken(String name) {
    return 'There is already a discount called $name. Pick another name.';
  }

  @override
  String get handOverMakeBill => 'Make the bill';

  @override
  String get handOverTicksFirst => 'Tick every check to make the bill';

  @override
  String get handOverBillHint =>
      'The price, discount, wallet and payment are set on the bill. Phones and products can go on the same bill.';

  @override
  String get handOverBillWaiting =>
      'The bill waits for the internet. The phone shows as handed back once it goes through.';

  @override
  String get repairAdvancePaid => 'Advance paid on the repair';

  @override
  String repairOnBill(String number) {
    return 'Handed back on bill $number';
  }

  @override
  String get handOverNextCosts => 'Next: costs';

  @override
  String get handOverCostsAll =>
      'What this job cost the shop. Tap No cost when there was none.';

  @override
  String get handOverNoCost => 'No cost';

  @override
  String get handOverCostNeeded => 'Type the cost, or tap No cost';

  @override
  String get pickHowPaid => 'Pick how it was paid';

  @override
  String get pickWhichCard => 'Pick which card';

  @override
  String fillAllAmount(String amount) {
    return 'All $amount';
  }

  @override
  String get paidNowQuestion => 'Paid now?';

  @override
  String get paidNowNothing => 'Nothing';

  @override
  String get paidNowAll => 'All of it';

  @override
  String get paidNowPart => 'Part';

  @override
  String get pickPaidNow => 'Pick how much was paid now';

  @override
  String get paidNowPartLabel => 'Amount paid now';

  @override
  String useEstimateAmount(String amount) {
    return 'Estimate $amount';
  }

  @override
  String get pickAdvanceBackOrKept =>
      'Pick whether the advance was given back or kept';

  @override
  String get costNoneTap => 'No cost';

  @override
  String get costNeededOrNone => 'Type what it cost, or tap No cost';

  @override
  String get soldPriceNeeded => 'Type what it was sold for';

  @override
  String get sellerHasNoId => 'Seller has no ID';

  @override
  String get paidNowPartHelp =>
      'What was handed over now. The rest stays owed and is paid from the phone\'s page.';

  @override
  String get sellerNoIdBadge => 'No ID';

  @override
  String get sellerNoIdLine => 'The seller had no ID';

  @override
  String buyExtraPaidTitle(String amount) {
    return 'The price went up by $amount. Was it paid to the seller?';
  }

  @override
  String get buyExtraPaidYes => 'Paid now';

  @override
  String get buyExtraStillOwed => 'Still owed';

  @override
  String partOwedTitle(String amount) {
    return '$amount stays owed';
  }

  @override
  String partOwedBody(String amount) {
    return 'The customer paid less than the bill. Save $amount as owed by the customer?';
  }

  @override
  String financeToReceiveTitle(String amount) {
    return 'Finance to receive: $amount';
  }

  @override
  String get financeToReceiveHint =>
      'What finance companies still owe the shop on financed bills. The customers owe nothing on these.';

  @override
  String financeLoanNumber(String number) {
    return 'Loan $number';
  }

  @override
  String get financeNoLoanNumber => 'No loan number';

  @override
  String get financeReceived => 'Received';

  @override
  String financeReceivedQuestion(String amount, String company) {
    return 'Did $amount from $company reach the shop?';
  }

  @override
  String get financeRefNeeded => 'Type the loan number, or tick No number yet';

  @override
  String get financeNoRefYet => 'No number yet';

  @override
  String financeWaitingSince(String date) {
    return 'since $date';
  }

  @override
  String productCostQuestion(String product) {
    return 'What did one $product cost the shop?';
  }

  @override
  String get productCostWhy =>
      'It has no cost price, so its profit is not known.';

  @override
  String get productCostLabel => 'Cost of one';

  @override
  String get productCostUnknown => 'Unknown';

  @override
  String get productCostSet => 'Set cost';

  @override
  String productsMissingCost(int count) {
    return 'Products with no cost price: $count';
  }

  @override
  String get productsMissingCostHint =>
      'Their whole selling price counts as profit until the cost is set.';

  @override
  String get outsideCostNotKnownYet => 'Not known yet';

  @override
  String get imeiCannotRead => 'Can\'t read the IMEI';

  @override
  String get lockCustomerWontSay => 'No code, or the customer won\'t say';

  @override
  String get pickRepairTitle => 'Pick a repair';

  @override
  String get pickRepairNone => 'No repairs here';

  @override
  String get pickRepairHandOver => 'Hand over';

  @override
  String get pickRepairMakeReady => 'Make ready';

  @override
  String get pickRepairCannot => 'Can\'t go on this bill';

  @override
  String repairScanNothing(String code) {
    return 'No repair has the code $code';
  }

  @override
  String repairScanClosed(String number) {
    return '$number was already handed back';
  }

  @override
  String repairScanOnBill(String number) {
    return '$number is already on another bill';
  }

  @override
  String get repairOnWaitingBill => 'On a bill waiting for the internet';

  @override
  String get repairShopPhoneNoBill => 'The shop\'s own phone is not billed';

  @override
  String repairAddedToBill(String number) {
    return '$number is on the bill';
  }

  @override
  String get handOverAddToBill => 'Add to the bill';

  @override
  String get handOverAddHint =>
      'It goes on the sale you are making. The price, discount and payment are set there.';

  @override
  String get repairForBillTitle => 'Get it ready for the bill';

  @override
  String get repairForBillNote =>
      'Your sale is kept as you left it. Make this repair ready, then tap Hand the phone back. After the checks and costs it goes on the sale.';

  @override
  String get backToSale => 'Back to the sale';

  @override
  String stkDesignN(String n) {
    return 'Design $n';
  }

  @override
  String get stkPrimary => 'Primary';

  @override
  String get stkDesigns => 'Designs';

  @override
  String get stkMakePrimary => 'Make this the primary';

  @override
  String get stkPrimaryNote =>
      'Every sticker prints with this design unless you pick another when printing.';

  @override
  String stkNotPrimaryNote(String n) {
    return 'This one prints only when you pick it. Design $n is the primary.';
  }

  @override
  String stkMadePrimary(String n) {
    return 'Design $n is now the primary. Every phone prints it.';
  }

  @override
  String stkPrintsWith(String n) {
    return 'Prints design $n of 4';
  }

  @override
  String get stkPrintSheetTitle => 'Print sticker';

  @override
  String get stkCopies => 'Copies';

  @override
  String get stkOneCopy => '1 sticker';

  @override
  String stkManyCopies(String n) {
    return '$n stickers, all with the same number';
  }

  @override
  String get stkPrintButton => 'Print';

  @override
  String get stkOneLess => 'One less';

  @override
  String get stkOneMore => 'One more';

  @override
  String get stkNotPrinted => 'sticker not printed';

  @override
  String get stkForEveryoneToPick =>
      'Every phone in the shop can pick this design';

  @override
  String get stkSavedPick => 'Saved. Every phone can now pick this design.';

  @override
  String get stkSwitchTitle => 'Open another design without saving?';

  @override
  String get lpSheetNoPrinter => 'No printer on this phone yet';

  @override
  String get lpSheetPick => 'Pick';

  @override
  String get lpSheetBtOff => 'Bluetooth is off';

  @override
  String get lpSheetTurnOn => 'Turn on';

  @override
  String get stkNudgeLeft => 'Move left';

  @override
  String get stkNudgeRight => 'Move right';

  @override
  String get stkNudgeUp => 'Move up';

  @override
  String get stkNudgeDown => 'Move down';

  @override
  String get roleTechnician => 'Technician';

  @override
  String get staffRoleTechnicianShort =>
      'Technician: takes and updates repairs, adds expenses and reprints stickers.';

  @override
  String get makeTechnicianBody =>
      'They will work on repairs only. You choose what else they can do under Who can do what.';

  @override
  String get rolesOwnerLine => 'Can do everything. This can\'t be changed.';

  @override
  String rolesCountOn(String count, String total) {
    return '$count of $total on';
  }

  @override
  String rolesPageTitle(String role) {
    return '$role can';
  }

  @override
  String get rolesOnlyOwner => 'Only the owner can change these.';

  @override
  String get rolesReset => 'Reset to start';

  @override
  String rolesResetAsk(String role) {
    return 'Put every switch for $role back to how it started?';
  }

  @override
  String get permNotForYou => 'Your role can\'t do this. Ask the owner.';

  @override
  String get permGroupSales => 'Sales & bills';

  @override
  String get permGroupRepairs => 'Repairs';

  @override
  String get permGroupMobiles => 'Mobiles';

  @override
  String get permGroupStock => 'Stock';

  @override
  String get permGroupMoney => 'Money';

  @override
  String get permGroupStaff => 'Staff';

  @override
  String get permGroupSettings => 'Settings';

  @override
  String get permBillMake => 'Make bills';

  @override
  String get permBillMakeHelp => 'Make a new bill and finish it.';

  @override
  String get permBillDiscount => 'Give a discount';

  @override
  String get permBillDiscountHelp => 'Take money off a bill or a line.';

  @override
  String get permBillCancel => 'Cancel a finished bill';

  @override
  String get permBillCancelHelp =>
      'Gives money back, and phones go back to stock.';

  @override
  String get permCollectDue => 'Collect due money';

  @override
  String get permCollectDueHelp =>
      'Take the money still owed on a bill or a repair.';

  @override
  String get permFinanceReceived => 'Mark finance money received';

  @override
  String get permFinanceReceivedHelp =>
      'Say the finance company has paid its share.';

  @override
  String get permWallet => 'Add and spend wallet money';

  @override
  String get permWalletHelp =>
      'Add credit or spend from a customer\'s wallet, on the customer page.';

  @override
  String get permRepairTake => 'Take and update repairs';

  @override
  String get permRepairTakeHelp =>
      'Make repair jobs, change their status and hand them back.';

  @override
  String get permRepairTechnician => 'Change who does a job';

  @override
  String get permRepairTechnicianHelp =>
      'Pick another person or outside labour for a repair.';

  @override
  String get permRepairBack => 'Move a job back to Received';

  @override
  String get permRepairBackHelp => 'Put a repair back to the first step.';

  @override
  String get permRepairCosts => 'Change costs after hand-over';

  @override
  String get permRepairCostsHelp =>
      'Fix a repair\'s parts and labour costs at any time.';

  @override
  String get permPhoneBuy => 'Buy phones';

  @override
  String get permPhoneBuyHelp => 'Buy a second-hand phone from a customer.';

  @override
  String get permPhonePrice => 'Set a phone\'s selling price';

  @override
  String get permPhonePriceHelp => 'Decide what a second-hand phone sells for.';

  @override
  String get permSellersPay => 'See and pay what sellers are owed';

  @override
  String get permSellersPayHelp =>
      'Owed to sellers, and paying a seller from a phone\'s page.';

  @override
  String get permProductEdit => 'Add and edit products';

  @override
  String get permProductEditHelp => 'Add a product and change its details.';

  @override
  String get permStockInCost => 'Stock in with cost';

  @override
  String get permStockInCostHelp =>
      'Add stock with what it cost and what was paid to the supplier.';

  @override
  String get permSuppliersHelp =>
      'Open Suppliers: what was bought and what is owed to them.';

  @override
  String get permDeleteRecords => 'Delete or hide products and customers';

  @override
  String get permDeleteRecordsHelp =>
      'Take a product or a customer off the lists.';

  @override
  String get permImportContactsHelp =>
      'Bring customers in from the phone\'s contacts.';

  @override
  String get permSeeCosts => 'See cost and profit';

  @override
  String get permSeeCostsHelp => 'Show what the shop paid and what it makes.';

  @override
  String get permExpenseAdd => 'Add expenses';

  @override
  String get permExpenseAddHelp => 'Write down money spent.';

  @override
  String get permExpenseEdit => 'Change or delete expenses';

  @override
  String get permExpenseEditHelp =>
      'Change or delete an expense after it is saved.';

  @override
  String get permOutsideLabourHelp =>
      'Open Outside labour and pay outside workers.';

  @override
  String get permReportsHelp => 'Open Reports: takings, profit and exports.';

  @override
  String get permHomeMoney => 'Money on Home';

  @override
  String get permHomeMoneyHelp =>
      'Due payments, pending bills and what the shop owes, on Home and in the helper.';

  @override
  String get permAttendanceAll => 'Everyone\'s attendance';

  @override
  String get permAttendanceAllHelp =>
      'See everyone\'s attendance, mark leave and add punches.';

  @override
  String get permSalary => 'Pay salary';

  @override
  String get permSalaryHelp => 'Set pay, give an advance and pay a month.';

  @override
  String get permRatings => 'Ratings and rewards';

  @override
  String get permRatingsHelp => 'Open Ratings and pay rating rewards.';

  @override
  String get permTasksGive => 'Give tasks';

  @override
  String get permTasksGiveHelp => 'Write tasks and give them to people.';

  @override
  String get permStaffManage => 'Add or remove people';

  @override
  String get permStaffManageHelp =>
      'Open Staff: invite people, remove them and change their role. Only the owner or an admin makes someone an admin.';

  @override
  String get permSettingsHelp =>
      'Open Settings: shop details, language, discounts, points, card charge, printer.';

  @override
  String get permLabelsHelp => 'Open Labels and reprint stickers.';

  @override
  String repairReopenLater(String numbers) {
    return 'Repair $numbers is not open again yet. The app will try again by itself.';
  }

  @override
  String repairNotHandedBack(String numbers) {
    return 'Bill saved, but repair $numbers is not marked handed back. Open the repair to check.';
  }

  @override
  String get changeBackPickWay => 'Tap Cash or UPI for the change';

  @override
  String get enquiryCameIn => 'Came in';

  @override
  String enquiryCameInSticker(String number) {
    return 'Sticker $number · tap to open';
  }

  @override
  String get enquiryCameInOpen => 'Tap to open';

  @override
  String repairImeiIsShopPhone(String phone) {
    return 'This IMEI is the shop\'s own phone ($phone). Do not make a customer job: open it in Mobiles and send it to repair from there.';
  }

  @override
  String saleScanRepairFound(String number) {
    return 'Repair $number found. Its checks come next.';
  }

  @override
  String get supplierPhonesTitle => 'Phones from them, still to pay';

  @override
  String supplierPhonesPart(String amount) {
    return '$amount of it is for phones';
  }

  @override
  String get customersInBook => 'Customers in the book';

  @override
  String removeOpenRepairs(String count) {
    return 'Repairs still on them: $count. Give each one to someone else from the repair page.';
  }

  @override
  String rewardSumsUnknown(String earned) {
    return 'Earned $earned from ratings. Paid and still to give: –';
  }

  @override
  String salRewardPaidMonth(String amount) {
    return 'Rating reward paid this month: $amount. It is paid apart from the salary above.';
  }

  @override
  String get saleResumed => 'Carried on from an unfinished bill';

  @override
  String get homeSalesCounts => 'All bills made today, paid or not';

  @override
  String get reportTakingsCounts =>
      'Bills made, paid or not. Repairs are in Service revenue.';

  @override
  String get cashBookCounts =>
      'Only money that really came in or went out, on the day it moved';

  @override
  String get pickFinanceCompany => 'Pick the finance company';

  @override
  String shopStillOwes(String name, String amount) {
    return 'We still owe $name $amount';
  }

  @override
  String shopStillOwesThem(String amount) {
    return 'We still owe them $amount';
  }

  @override
  String splitStaysDue(String amount) {
    return '$amount stays due.';
  }

  @override
  String splitStillToPay(String amount) {
    return '$amount is still to pay.';
  }

  @override
  String get handOverVisitReadyOne => '1 more phone from this visit is ready.';

  @override
  String handOverVisitReady(String count) {
    return '$count more phones from this visit are ready.';
  }

  @override
  String get handOverVisitAddIt => 'Add it to the bill';

  @override
  String get handOverVisitAddThem => 'Add them to the bill';

  @override
  String get walletCreditHowCame => 'How did it come in?';

  @override
  String get walletCreditFree => 'Free, no money';

  @override
  String get cashSourceWalletIn => 'Paid into wallet';

  @override
  String repairOtherCustomer(String owner, String bill) {
    return 'This repair is $owner\'s. Put it on $bill\'s bill?';
  }

  @override
  String get repairOtherCustomerYes => 'Yes, add it';

  @override
  String get handOverReadyFirst => 'Mark it Ready first, with its price';

  @override
  String get othersFine => 'The rest are fine';

  @override
  String splitAllPaid(String amount) {
    return 'Total $amount. Nothing left to pay the seller.';
  }

  @override
  String get sellerMoreHint => 'Another number, address';

  @override
  String get lockMayStayEmpty => 'It can stay empty if the seller does not say';

  @override
  String get codeNotTyped => 'Not typed yet';

  @override
  String get idDetailsFix => 'Fix a wrong letter here';

  @override
  String get usualPayTitle => 'Usual way to pay';

  @override
  String get usualPayEachTime => 'Pick each time';

  @override
  String get lineSetUsualPay => 'Every pay box starts on this';

  @override
  String get usualPayNote =>
      'Anyone can still tap another way. Split and Finance are never picked for you.';

  @override
  String get usualPayMore =>
      'The amount boxes still start empty. Credit card means paid by credit card. Money not paid stays due, as before.';

  @override
  String get priceTooLowAskOwner => 'This price is too low. Ask the owner.';

  @override
  String get imeiScanOneRead => 'IMEI 1 read. Now scan IMEI 2';

  @override
  String get photoNext => 'Next photo';

  @override
  String readAllPoints(int count) {
    return 'Read all $count points';
  }

  @override
  String get extraIdWhich => 'Which ID?';

  @override
  String get photoAdded => 'photo added';

  @override
  String get photoMissing => 'no photo yet';

  @override
  String faultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faults found',
      one: '$count fault found',
    );
    return '$_temp0';
  }

  @override
  String get gradeMeansA => 'Everything works';

  @override
  String get gradeMeansB => '1 to 3 things do not work';

  @override
  String get gradeMeansC => '4 or more do not work, or the screen was changed';

  @override
  String get gradeMeansD => 'Damaged, bent or iCloud locked';

  @override
  String get customerIdLine => 'ID card';

  @override
  String get lossWord => 'Loss';

  @override
  String get profitWord => 'profit';

  @override
  String get lastFewThings => 'Last few things';

  @override
  String get findOrAddSupplier => 'Find or add a supplier';

  @override
  String get imeiCheckDigit =>
      'The last digit does not match. Check the number.';

  @override
  String get exchangeAdd => 'Exchange a phone';

  @override
  String exchangeNamed(String phone) {
    return 'Exchange: $phone';
  }

  @override
  String get exchangeRemove => 'Take the old phone off';

  @override
  String get exchangeCustomerPays => 'Customer pays';

  @override
  String exchangeExtraHow(String amount) {
    return '$amount goes to the customer. How?';
  }

  @override
  String exchangeTakenOff(String phone) {
    return '$phone is off this bill. It stays in Mobiles, not paid for yet.';
  }

  @override
  String get exchangeOffBill => 'Comes off their bill';

  @override
  String get exchangeWhich => 'Which phone are they giving?';

  @override
  String get exchangeAnother => 'Add another phone';

  @override
  String exchangeOldPhone(String phone) {
    return 'Their old phone: $phone';
  }

  @override
  String get exchangeGiveBack => 'Give it back';

  @override
  String get exchangeKeep => 'Shop keeps it';

  @override
  String exchangeKeepOwes(String amount) {
    return 'The shop then owes them $amount for it.';
  }

  @override
  String exchangeBackTakes(String amount) {
    return 'They give back $amount.';
  }

  @override
  String get exchangePickCancel => 'Pick what happens to the old phone';

  @override
  String exchangeWalletShort(String amount) {
    return '$amount could not be taken back from their wallet: they have used it.';
  }

  @override
  String get exchangePaidPart => 'Old phone given in exchange';

  @override
  String get exchangeOpenPhone => 'Open the old phone';

  @override
  String get exchangeStateBack => 'Given back';

  @override
  String get exchangeReport => 'Paid with old phones';

  @override
  String get payNote => 'Payment note';

  @override
  String get settingsBuzz => 'Vibrate on every tap';

  @override
  String get settingsBuzzHelp =>
      'A light buzz when a button is tapped and a firmer one when the next page opens. If nothing is felt, switch on touch vibration in this phone\'s own settings.';

  @override
  String get formMoreSaves => 'Other ways to save';

  @override
  String get formSaveNoPrint => 'Save without printing';

  @override
  String get rawBoughtFrom => 'Bought from which supplier?';

  @override
  String get rawAddAnother => 'Add another supplier';

  @override
  String get rawDoneAnother => 'Done, add another';

  @override
  String get rawPickSupplier => 'Pick the supplier';

  @override
  String get rawFromHelp =>
      'This only remembers where the raw material came from and what it cost. It adds nothing to what the shop owes them.';

  @override
  String get supplierRawTitle => 'Raw material for repairs';

  @override
  String supplierRawTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get supplierRawFailed =>
      'Older repairs could not be read. Only the ones on this phone are shown.';

  @override
  String waStatusLink(String link) {
    return 'See its status any time: $link';
  }

  @override
  String get afterSaveWhatsAppLink => 'WhatsApp with status link';

  @override
  String get sendStatusLink => 'Send status link';

  @override
  String get statusPageNotUp =>
      'The status page is not set up yet, so nothing was sent.';

  @override
  String get statusPageOffline =>
      'No internet, so the link was not sent. Try again.';

  @override
  String get statusNoWhatsApp =>
      'No WhatsApp number on this repair, so the message was copied.';

  @override
  String get callNumbers => 'Call numbers';

  @override
  String get lineSetCallNumbers =>
      'Who the customer calls from the status page';

  @override
  String get callNumbersHelp =>
      'The customer\'s status page has a Call button. It rings the technician on the repair. For outside labour, when nobody is picked, or when the technician has no number here, it rings the owner.';

  @override
  String get callOwner => 'Owner';

  @override
  String get callOwnerNone => 'No number: the shop\'s number is called';

  @override
  String get callStaffNone => 'No number: owner is called';

  @override
  String get callStaffTitle => 'Technicians';

  @override
  String callNumberOf(String name) {
    return 'Number for $name';
  }

  @override
  String get callNumberSaved => 'Number saved';

  @override
  String get scanLookingUp => 'Looking it up…';

  @override
  String payMoreThanBill(String amount) {
    return '$amount more than the bill. Is the amount right?';
  }

  @override
  String thankYouSaleOwed(
    String shop,
    String invoice,
    String amount,
    String owed,
  ) {
    return 'Thank you for shopping at $shop! Bill $invoice: $amount. Still to pay: $owed. We are happy to help any time.';
  }

  @override
  String get goToHome => 'Go to Home';

  @override
  String get partUndoFailed =>
      'Could not undo. Take it off from More > Take a part off.';

  @override
  String get repairOnKeptBill => 'On a kept bill, not finished';

  @override
  String get searchTitle => 'Search';

  @override
  String get pickHowBack => 'Pick how the money went back';

  @override
  String get priceWhy => 'Why the price changed';

  @override
  String get priceWhyHelp =>
      'The price is not the estimate you gave. What you write here goes to the customer: in the WhatsApp message and on their repair page. Leave it empty and nothing is said.';

  @override
  String waPriceChanged(String was, String now, String why) {
    return 'The price changed from ₹$was to ₹$now: $why';
  }

  @override
  String waPhoneCameIn(
    String name,
    String shop,
    String asked,
    String phone,
    String price,
  ) {
    return 'Hello $name, this is $shop. You asked for a $asked. A $phone has come in, price $price. Would you like to see it?';
  }

  @override
  String waPhoneCameInNoPrice(
    String name,
    String shop,
    String asked,
    String phone,
  ) {
    return 'Hello $name, this is $shop. You asked for a $asked. A $phone has come in. Would you like to see it?';
  }

  @override
  String get moreForJob => 'This job';

  @override
  String get moreForMoney => 'Money and parts';

  @override
  String get moreForPrint => 'Print';

  @override
  String get moreTilePart => 'Use a part';

  @override
  String get moreTileSticker => 'Sticker';

  @override
  String get periodMonthShort => 'Month';

  @override
  String get periodDatesShort => 'Dates';

  @override
  String get reportShareShort => 'Share';

  @override
  String get reportTabSummary => 'Summary';

  @override
  String get reportTabOwed => 'Owed';

  @override
  String get reportOwedToYou => 'Owed to you';

  @override
  String get reportYouOwe => 'You owe';

  @override
  String get reportOpenExpenses => 'Open Expenses';

  @override
  String get reportPhonesSoldTitle => 'Second-hand phones sold';

  @override
  String get reportCostLabel => 'What they cost';

  @override
  String get attPlaceTitle => 'Staff can punch';

  @override
  String attPlaceBoth(String m) {
    return 'On the shop Wi-Fi, or within $m m';
  }

  @override
  String get attPlaceWifi => 'On the shop Wi-Fi';

  @override
  String attPlaceSpot(String m) {
    return 'Within $m m of the shop';
  }

  @override
  String get attPlaceNone => 'Not yet. Save the shop Wi-Fi or the location.';

  @override
  String get attWifiTitle => 'Shop Wi-Fi';

  @override
  String get attWifiHelp =>
      'A person on the shop Wi-Fi can punch, even where the location is weak inside the shop. The app knows your router, not only its name, so a hotspot with the same name does not work.\n\nIf the shop has two routers, stand near each one and save both.\n\nAndroid tells the app the Wi-Fi only while Location is on, so it must stay on.';

  @override
  String get attWifiUse => 'Use the Wi-Fi I am on now';

  @override
  String get attWifiMissing => 'No Wi-Fi saved yet';

  @override
  String attWifiSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String attWifiHave(String name) {
    return '$name is already saved';
  }

  @override
  String attWifiRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get attWifiNotRead => 'The Wi-Fi name could not be read. Try again.';

  @override
  String get attSpotHere => 'I am at the shop now';

  @override
  String get attReasonWifi => 'Not on the shop Wi-Fi';

  @override
  String get wifiHelpTitle => 'Not on the shop Wi-Fi';

  @override
  String wifiHelpBody(String name) {
    return 'Connect this phone to $name, then punch when you come back.';
  }

  @override
  String get wifiOpenSettings => 'Open Wi-Fi settings';

  @override
  String get punchGapPlace => 'The shop Wi-Fi or location is not set';

  @override
  String get attRowLate => 'Late';

  @override
  String get attRowOff => 'Days off';

  @override
  String get attRowPay => 'Pay';

  @override
  String get attWifiNotOn => 'This phone is not on Wi-Fi';

  @override
  String get attOpenSettings => 'Open settings';

  @override
  String get setTileLists => 'Lists';

  @override
  String get setTileCustomers => 'Customers';

  @override
  String get setTileApp => 'App';

  @override
  String setTileListsN(String n) {
    return '$n lists';
  }

  @override
  String setTileWarranty(String days) {
    return 'Warranty: $days';
  }

  @override
  String get setTileCustomersSub => 'Links, calls, answers';

  @override
  String setTileBuild(String n) {
    return 'Build $n';
  }

  @override
  String get setTileWifi => 'Shop Wi-Fi';

  @override
  String searchTry(String a, String b) {
    return 'Try \"$a\" or \"$b\"';
  }

  @override
  String get searchTrySet1 => 'warranty';

  @override
  String get searchTrySet2 => 'printer';

  @override
  String get searchTryMore1 => 'salary';

  @override
  String get searchTryMore2 => 'stock';

  @override
  String get moreGroupMoneyStock => 'Money and stock';

  @override
  String get moreGroupPeopleWork => 'People and work';

  @override
  String moreTileDue(String amount) {
    return '$amount to get';
  }

  @override
  String get moreTileDueNone => 'Nothing due';

  @override
  String moreTileToday(String amount) {
    return 'Today $amount';
  }

  @override
  String get moreTileSettings => 'Shop, money, printing';

  @override
  String get voiceTitle => 'Voice announcements';

  @override
  String get voiceHear => 'You will hear';

  @override
  String get voicePlay => 'Play it';

  @override
  String get voiceNewJobs => 'New jobs';

  @override
  String get voiceDueReminders => 'Delivery reminders';

  @override
  String get voiceBefore => 'Remind me before';

  @override
  String voiceMinutes(String n) {
    return '$n min';
  }

  @override
  String get voiceSpeed => 'Speed';

  @override
  String get voiceSlow => 'Slow';

  @override
  String get voiceNormal => 'Normal';

  @override
  String get voiceFast => 'Fast';

  @override
  String voiceJob(String number) {
    return 'Job $number';
  }

  @override
  String voiceNewJob(String number) {
    return 'New job $number';
  }

  @override
  String voiceDueIn(String n) {
    return 'Delivery due in $n minutes';
  }

  @override
  String get voiceDueInOne => 'Delivery due in 1 minute';

  @override
  String voiceMissing(String language) {
    return 'This phone has no $language voice yet. Get it, then play again.';
  }

  @override
  String get voiceFailed => 'This phone could not say it. Check its voice.';

  @override
  String get voiceGet => 'Get the voice';

  @override
  String get voiceLine => 'This phone says new jobs and jobs soon due aloud.';

  @override
  String get voiceHelp =>
      'Only this phone, and only while the app is open on it. Turn the phone\'s sound up. New jobs are repairs somebody else took in or gave to you. Delivery reminders are for your own jobs; for the owner, also jobs given to nobody. It uses the phone\'s own voice, so Tamil or Hindi needs that voice on the phone.';

  @override
  String get alarmTitle => 'Repair alarm';

  @override
  String get alarmMinutesLeft => 'minutes left';

  @override
  String get alarmHoursLeft => 'hours left';

  @override
  String get alarmNow => 'Now';

  @override
  String get alarmNowDue => 'It is due';

  @override
  String get alarmMinutesLate => 'minutes late';

  @override
  String get alarmHoursLate => 'hours late';

  @override
  String get alarmDaysLate => 'days late';

  @override
  String get alarmJobsLate => 'jobs late';

  @override
  String alarmLateCount(String n) {
    return '$n jobs are late';
  }

  @override
  String alarmJobDue(String number, String when) {
    return '$number · due $when';
  }

  @override
  String alarmDueAt(String device, String time) {
    return '$device: due $time';
  }

  @override
  String get alarmItIsReady => 'It is ready';

  @override
  String get alarmTenMinutes => '10 minutes';

  @override
  String get alarmCallCustomer => 'Call';

  @override
  String get alarmStop => 'Stop the sound';

  @override
  String get alarmSeeThem => 'See them';

  @override
  String get alarmAgainSet => 'Rings again in 10 minutes';

  @override
  String get alarmAgainFail => 'The phone could not set it. Try again.';

  @override
  String get alarmDone => 'Nothing left to do for this alarm.';

  @override
  String get notifFullOn => 'Alarms open full screen on a locked phone';

  @override
  String get notifFullOff => 'The phone does not let alarms open full screen';

  @override
  String get notifFullButton => 'Allow full screen';

  @override
  String dtlPhotoCount(String n) {
    return '$n photos';
  }

  @override
  String get dtlImeiCopied => 'IMEI copied';

  @override
  String get dtlCopyImei => 'Copy the IMEI';

  @override
  String get stockKeptLong => 'Kept long';

  @override
  String get afterTitle => 'After saving';

  @override
  String get afterTabRepair => 'Repair';

  @override
  String get afterTabBill => 'Bill';

  @override
  String get afterTabBought => 'Phone bought';

  @override
  String get afterTabBack => 'Given back';

  @override
  String get afterAsk => 'Ask me';

  @override
  String get afterAuto => 'By itself';

  @override
  String get afterOn => 'On';

  @override
  String get afterLink => 'Status link in the message';

  @override
  String get afterTerms => 'Repair terms in the message';

  @override
  String get afterLabel => 'Print the label';

  @override
  String get afterSeller => 'WhatsApp the seller';

  @override
  String get afterLine => 'What the app does once you save';

  @override
  String get afterHelp =>
      'Off: no button for it after saving. You can still do it from the page of that repair, bill or phone.\n\nAsk me: a button for it after saving.\n\nBy itself: it starts without a tap. A paper opens the phone\'s print page. WhatsApp opens with the message ready, and you press send: WhatsApp does not let an app send by itself.\n\nA repair given back prints as Given back says. Every other bill prints as Bill says.\n\nThis is for every phone in the shop.';

  @override
  String get afterPrintPaper => 'Print the declaration?';

  @override
  String get voiceGettingReady => 'Getting the voice ready…';

  @override
  String get voicePlaying => 'Playing';

  @override
  String get dtlCopyNumber => 'Copy the number';

  @override
  String get dtlNumberCopied => 'Number copied';

  @override
  String get stkTestPrint => 'Test print';

  @override
  String get stkSizeTab => 'Size';

  @override
  String get taskThisWeek => 'This week';

  @override
  String get taskAllDone => 'All done';

  @override
  String supplierBuys(String n) {
    return 'Purchases: $n';
  }

  @override
  String customersCountLine(String n) {
    return '$n in the book';
  }

  @override
  String get dueOver30 => 'Over 30 days';

  @override
  String get due8to30 => '8 to 30 days';

  @override
  String get dueUpTo7 => 'Up to 7 days';

  @override
  String get customersNoName => 'No name';

  @override
  String outsidePeopleCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String enquiriesNotWon(String count) {
    return 'Not won $count';
  }

  @override
  String get enquiryNoDate => 'No date';

  @override
  String get staffJobsWord => 'Open repairs';

  @override
  String get staffRewardWord => 'Reward due';

  @override
  String get ratingsSaidTitle => 'What they said';

  @override
  String labelsPrintedCount(String count) {
    return '$count printed';
  }

  @override
  String get labelsPrintedTitle => 'Printed';

  @override
  String get attInShopNow => 'In the shop now';

  @override
  String attCountOf(String some, String all) {
    return '$some of $all';
  }

  @override
  String get attPayDueTitle => 'Pay due this month';

  @override
  String get attAllPayslips => 'All payslips';

  @override
  String get attStillIn => 'Still in';

  @override
  String get importPhoneTile => 'Phone contacts';

  @override
  String get importPhoneTileLine => 'Pick from this phone';

  @override
  String get importFileTile => 'From a file';

  @override
  String get importFileTileLine => 'CSV or VCF';

  @override
  String get importOrPasteList => 'Or paste a list';

  @override
  String get setWarEvery => 'on every repair';

  @override
  String get setWebOpens => 'Your customers open';

  @override
  String get setRulesHead => 'Rules';

  @override
  String get setEveryMorning => 'Every morning';

  @override
  String get setTestHead => 'Test it';

  @override
  String setCallHave(String n, String all) {
    return '$n of $all have a number';
  }

  @override
  String setMemoryLine(String ram, String rom) {
    return '$ram RAM · $rom storage';
  }

  @override
  String get newsTitle => 'What\'s new';

  @override
  String newsUpdated(String day) {
    return 'Updated · $day';
  }

  @override
  String get newsRow => 'See what the last update brought';

  @override
  String get newsSizeT => 'One text size';

  @override
  String get newsSizeS => 'The same on every page';

  @override
  String get newsPayT => 'Icons on Cash, UPI and Card';

  @override
  String get newsPayS => 'And on the note below';

  @override
  String get newsPhotoT => 'Google photos';

  @override
  String get newsPhotoS => 'Your team, not letters';

  @override
  String get newsSetT => 'New Settings pages';

  @override
  String get newsSetS => 'Easier to read';

  @override
  String fitsModels(String models) {
    return 'Fits $models';
  }

  @override
  String get newsFitsT => 'Which phones a product fits';

  @override
  String get newsFitsS =>
      'It is on every product card now, like \"Fits iPhone 13\".';

  @override
  String get newsFindT => 'Products are easier to find';

  @override
  String get newsFindS => 'Type \"sam a12\", \"rlm 5\" or a wrong spelling.';

  @override
  String get chatOpen => 'Ask or tell me anything';

  @override
  String get chatHello =>
      'Tell me what came in, or ask me anything about the shop.';

  @override
  String get chatBuy => 'Buy a phone';

  @override
  String get chatPhonesToday => 'Mobiles in today';

  @override
  String get chatRepairsToday => 'Repairs today';

  @override
  String get chatFind => 'Find a mobile';

  @override
  String get chatHelp =>
      'Say it as you would to a person: \"Samsung A12 is coming in, 4GB 64GB, black\", \"Redmi Note 12 display broken, 1500\", \"tea 60 cash\". I ask for what is missing, by the same rules as the form, and save it here. To change something, say \"change the IMEI\". Say \"undo\" to take the last answer back, \"cancel\" to stop.\n\nAsk \"how much did we sell today?\", \"who owes money?\", \"how many mobiles in stock?\". Say \"find iPhone 13\" to search, \"open customers\" to go to a page.\n\nNothing is sent to any outside service.';

  @override
  String get chatNotClear => 'I did not get that.';

  @override
  String get chatNotKnown => 'I did not get that. I can do these:';

  @override
  String get chatGotIt => 'Got it.';

  @override
  String chatWas(String old) {
    return 'was $old';
  }

  @override
  String chatChange(String what) {
    return 'Change $what';
  }

  @override
  String chatQAny(String what) {
    return '$what?';
  }

  @override
  String get chatQBrand => 'Which brand is it?';

  @override
  String get chatQModel => 'Which model?';

  @override
  String get chatQRam => 'How much RAM?';

  @override
  String get chatQRom => 'How much storage?';

  @override
  String get chatQWorks => 'Does it switch on and work?';

  @override
  String get chatQColour => 'What colour?';

  @override
  String get chatQImei => 'Scan the IMEI, or type it.';

  @override
  String get chatQSerial => 'Scan the serial number, or type it.';

  @override
  String get chatQBattery => 'What is the battery health, in %?';

  @override
  String get chatQWarranty => 'How many months of warranty are left?';

  @override
  String get chatQPhotos =>
      'Now the photos of the mobile. The front is a must.';

  @override
  String get chatQPrice => 'How much are you buying it for?';

  @override
  String get chatQPaid => 'How much did you pay now?';

  @override
  String get chatQMethod => 'How did you pay?';

  @override
  String get chatQSell => 'What will you sell it for?';

  @override
  String get chatQSellerPhone => 'Who is selling? Their mobile number.';

  @override
  String get chatQSellerName => 'What is their name?';

  @override
  String get chatQId => 'What is their ID number?';

  @override
  String get chatQSellerPhoto => 'Take a photo of the seller.';

  @override
  String get chatQIdPhotos => 'Now their ID card, both sides.';

  @override
  String get chatQBench => 'Shall I send it to Repairs too?';

  @override
  String chatSoldFor(String amount) {
    return 'One like it sold for $amount.';
  }

  @override
  String get chatPaidAll => 'All of it';

  @override
  String get chatPaidNone => 'Nothing yet';

  @override
  String chatMean(String value) {
    return 'Did you mean $value?';
  }

  @override
  String chatMeanAs(String value, String what) {
    return '$value: is that the $what?';
  }

  @override
  String chatOdd(String value) {
    return '$value is not usual for this phone. Is it right?';
  }

  @override
  String chatLoss(String value) {
    return '$value is not more than what you pay for it. Is it right?';
  }

  @override
  String chatSamePerson(String name) {
    return 'Is this $name? They are in your customers.';
  }

  @override
  String get chatSamePhone =>
      'This phone was here before. Use what you wrote then?';

  @override
  String get chatBadSize => 'No phone has that size. Which one is it?';

  @override
  String get chatBadPrice => 'The price must be more than 0.';

  @override
  String get chatPaidOver => 'That is more than the price.';

  @override
  String get chatBadImei =>
      'That IMEI is not right. Scan it, or type it again.';

  @override
  String get chatStillHere =>
      'That phone is in your stock now. Check the IMEI.';

  @override
  String get chatSameNumber => 'That number is already in. Give the other one.';

  @override
  String get chatReady => 'That is everything. Check it, then sign and save.';

  @override
  String get chatOpenForm => 'Sign and save';

  @override
  String chatSaved(String phone) {
    return 'Saved: $phone.';
  }

  @override
  String get chatPhotosDone => 'Done';

  @override
  String chatMonths(String n) {
    return '$n months';
  }

  @override
  String chatPhotosN(String n) {
    return '$n taken';
  }

  @override
  String chatPhonesIn(String n) {
    return 'Mobiles in today: $n.';
  }

  @override
  String chatPhonesInY(String n) {
    return 'Mobiles in yesterday: $n.';
  }

  @override
  String chatPhonesSold(String n) {
    return 'Mobiles sold today: $n.';
  }

  @override
  String chatPhonesSoldY(String n) {
    return 'Mobiles sold yesterday: $n.';
  }

  @override
  String chatPaidSum(String amount) {
    return 'They cost $amount.';
  }

  @override
  String get chatRepairsY => 'Repairs yesterday';

  @override
  String get chatCameIn => 'came in';

  @override
  String get chatReadyNow => 'ready now';

  @override
  String get chatHandedOver => 'handed over';

  @override
  String chatFrom(String name) {
    return 'from $name';
  }

  @override
  String get chatOpenMobiles => 'Open Mobiles';

  @override
  String get chatOpenRepairs => 'Open Repairs';

  @override
  String get chatOpenSearch => 'See all in Search';

  @override
  String get chatFindWhat => 'What shall I look for?';

  @override
  String chatFound(String n, String what) {
    return '$n found for \"$what\".';
  }

  @override
  String chatFoundNone(String what) {
    return 'Nothing here for \"$what\".';
  }

  @override
  String chatBuyThis(String what) {
    return 'Buy one: $what';
  }

  @override
  String get chatIdCard => 'ID card';

  @override
  String get chatTitle => 'Assistant';

  @override
  String get chatWarranty => 'Warranty';

  @override
  String get newsChatT => 'Buy, repair and expenses by chat';

  @override
  String get newsChatS =>
      'The assistant asks what the form needs, and saves it for you. Open it from the round green button.';

  @override
  String get tourChatT => 'Talk to the assistant';

  @override
  String get tourChatB =>
      'Tell it what came in and it fills the form, or ask it to find something.';

  @override
  String get chatRepair => 'Take in a repair';

  @override
  String get chatExpense => 'Write an expense';

  @override
  String get chatMoneyToday => 'Today\'s sales';

  @override
  String get chatWhoOwes => 'Who owes money';

  @override
  String get chatStockNow => 'Mobiles in stock';

  @override
  String get chatReadyList => 'Ready to give back';

  @override
  String get chatWorkLeft => 'Repairs not finished';

  @override
  String get chatQIssues => 'What is wrong with it?';

  @override
  String get chatQLock => 'Is there a PIN or a password? Type it.';

  @override
  String get chatQOnePhoto => 'Now a photo of the mobile. One is a must.';

  @override
  String get chatQEstimate => 'What price did you tell the customer?';

  @override
  String chatUsual(String amount) {
    return 'Last time it was $amount.';
  }

  @override
  String get chatQAdvance => 'Did they pay an advance? How much?';

  @override
  String get chatQAdvanceHow => 'How did they pay it?';

  @override
  String get chatQCard => 'Debit card or credit card?';

  @override
  String get chatQReady => 'When will it be ready?';

  @override
  String get chatQCustomer => 'What is the customer\'s mobile number?';

  @override
  String get chatQCustomerName => 'What is the customer\'s name?';

  @override
  String get chatQAmount => 'How much was it?';

  @override
  String get chatQWhatFor => 'What was it for?';

  @override
  String get chatQNote => 'Any note to keep with it?';

  @override
  String get chatQIdNow =>
      'Now the seller\'s ID: type the number, or take photos of both sides.';

  @override
  String get chatIdPhotosPick => 'Photos of the ID';

  @override
  String get chatNoId => 'Seller has no ID';

  @override
  String get chatUnread => 'It can\'t be read';

  @override
  String get chatNoLock => 'No lock';

  @override
  String get chatNoAdvance => 'No advance';

  @override
  String get chatQSign => 'Last, read this to the seller and let them sign.';

  @override
  String get chatNeedFront => 'The front photo is a must. Take it to go on.';

  @override
  String get chatNeedBoth => 'Both sides of the ID are needed.';

  @override
  String get chatNeedPhoto => 'One photo is a must. Take it to go on.';

  @override
  String get chatMust => 'This one is a must.';

  @override
  String get chatCheckSave => 'That is everything. Check it and save.';

  @override
  String get chatSoFar => 'This is what I have so far.';

  @override
  String get chatSeeForm => 'Open the form';

  @override
  String get chatStopped => 'Stopped. It is kept in your drafts.';

  @override
  String get chatThanks => 'Happy to help. What next?';

  @override
  String get chatWhich => 'Are you buying it, or is it for repair?';

  @override
  String chatOpening(String page) {
    return 'Opening $page.';
  }

  @override
  String chatLearned(String short, String full) {
    return 'Learned: $short means $full.';
  }

  @override
  String chatPhonesInR(String when, String n) {
    return 'Mobiles in, $when: $n.';
  }

  @override
  String chatPhonesSoldR(String when, String n) {
    return 'Mobiles sold, $when: $n.';
  }

  @override
  String chatRepairsR(String when) {
    return 'Repairs, $when';
  }

  @override
  String get chatWhenToday => 'today';

  @override
  String get chatWhenYesterday => 'yesterday';

  @override
  String get chatWhenWeek => 'last 7 days';

  @override
  String get chatWhenMonth => 'this month';

  @override
  String chatSalesR(String when, String amount) {
    return 'Sales, $when: $amount.';
  }

  @override
  String chatProfitR(String when, String amount) {
    return 'Profit, $when: $amount.';
  }

  @override
  String get chatMoneyCame => 'Money that came in';

  @override
  String get chatMoneyWent => 'Money that went out';

  @override
  String get chatOpenReports => 'Open Reports';

  @override
  String get chatOpenDues => 'Open Due payments';

  @override
  String chatOwing(String n, String amount) {
    return '$n people owe $amount in all.';
  }

  @override
  String get chatOwesNone => 'Nobody owes the shop money.';

  @override
  String chatOwesThey(String name, String amount) {
    return '$name owes $amount.';
  }

  @override
  String chatOwesNot(String name) {
    return 'Nothing is owed by \"$name\".';
  }

  @override
  String chatStockN(String n) {
    return 'Mobiles in stock: $n.';
  }

  @override
  String chatReadyN(String n) {
    return 'Ready to give back: $n.';
  }

  @override
  String chatWorkN(String n) {
    return 'Repairs not finished: $n.';
  }

  @override
  String get chatSetTitle => 'Assistant';

  @override
  String get chatSetLine =>
      'Its quick buttons, your own short words and its voice.';

  @override
  String get chatSetHelp =>
      'The quick buttons and the voice are for this phone only. The short words are for the whole shop: write \"sam\" for Samsung and the assistant reads it so everywhere. You can also teach it in the chat: say \"sam means Samsung\". It speaks with the phone\'s own voice.';

  @override
  String get chatSetButtons => 'Quick buttons';

  @override
  String get chatSetWords => 'Your short words';

  @override
  String get chatSetAddWord => 'Add a short word';

  @override
  String get chatSetShort => 'Short word';

  @override
  String get chatSetFull => 'What it means';

  @override
  String get chatSetSpeak => 'Say its answers aloud';

  @override
  String get chatSpentSaved => 'The expense is saved.';

  @override
  String get chatReadyBy => 'Ready by';

  @override
  String get chatCustomerPhone => 'Customer\'s number';

  @override
  String get chatCustomerName => 'Customer\'s name';

  @override
  String get chatWhichOne => 'Is it one of these? Or type the number.';

  @override
  String get chatSaveNow => 'Save';

  @override
  String get chatRememberWord => 'A manager can teach me words. You cannot.';

  @override
  String get earSpeak => 'Speak';

  @override
  String get earListening => 'Listening…';

  @override
  String get earThinking => 'Writing it down…';

  @override
  String get earFinish => 'I have finished speaking';

  @override
  String get earNothing =>
      'I did not hear anything. Tap the microphone and speak close to the phone.';

  @override
  String get earNoMic =>
      'The microphone is not allowed for this app. Allow it in the phone settings.';

  @override
  String get earFailed => 'Listening did not work. Try again, or type it.';

  @override
  String get earLanguages => 'Languages I can listen in';

  @override
  String get earHelp =>
      'Each language is downloaded once and works without internet after that. What you say never leaves this phone.';

  @override
  String earSize(String mb) {
    return '$mb MB';
  }

  @override
  String earUsed(String mb) {
    return '$mb MB, listening in this';
  }

  @override
  String earHave(String mb) {
    return '$mb MB, tap to listen in this';
  }

  @override
  String earAsk(String language) {
    return 'Download $language?';
  }

  @override
  String earAskBody(String mb) {
    return 'It is a big file: $mb MB. Use Wi-Fi if you can. The first time you speak, it takes a few seconds to start.';
  }

  @override
  String get earDownload => 'Download';

  @override
  String earGoing(String percent, String mb) {
    return '$percent% of $mb MB';
  }

  @override
  String earRemove(String language) {
    return 'Take $language off this phone?';
  }

  @override
  String earRemoveBody(String mb) {
    return 'It frees $mb MB. You can download it again.';
  }

  @override
  String get earNoNet =>
      'The download stopped. Check the internet and tap Download: it goes on from there.';

  @override
  String get earNoSpace => 'There is not enough space on this phone.';

  @override
  String get earBroken =>
      'The file did not arrive whole. Tap Download to get it again.';
}
