import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/app_localizations.dart';
import 'shop_icons.dart';

/// EVERY BUTTON WITH WORDS HAS AN ICON, THE SAME WORD THE SAME ICON
///
/// (Owner, 2026-12-30: "don't leave buttons without icons".) The theme draws
/// every Material button's inside through [withButtonIcon]: a button that is
/// only words gets the icon of those words from the table below, in whatever
/// language the phone is in. A button that brings its own icon keeps it. A
/// new word on a button gets a line here (test/ui/button_icons_test.dart
/// fails until it has one). Answers to pick from (a number, a language) are
/// not in the table and stay words.
Widget? withButtonIcon(BuildContext context, Widget? child) {
  if (child is! Text) return child;
  final words = child.data;
  if (words == null) return child;
  final icon = buttonIconOf(context, words);
  if (icon == null) return child;
  return Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [Icon(icon, size: 18), const SizedBox(width: 7), child],
  );
}

/// The icon for a button that says [words], or null.
IconData? buttonIconOf(BuildContext context, String words) {
  final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
  if (l == null) return null;
  final table = _tables[l] ??= _Table(
    l,
    Localizations.of(context, MaterialLocalizations) as MaterialLocalizations?,
  );
  return table.of(words);
}

final Expando<_Table> _tables = Expando();

/// Stands where a name or an amount goes in "Pay {amount}".
const _x = '\u0001';

/// [_x], or the 7 given where only a count can go.
final _gap = RegExp('[\u00017]');

class _Table {
  _Table(AppLocalizations l, MaterialLocalizations? m) {
    // The first one wins where two words read the same.
    void put(IconData icon, List<String> words) {
      for (final w in words) {
        final cut = w.split(_gap);
        if (cut.length == 1) {
          _whole.putIfAbsent(w, () => icon);
        } else {
          _around.add((cut.first, cut.last, icon));
        }
      }
    }

    put(SolarIconsOutline.pen, [
      l.change,
      l.technicianChange,
      l.edit,
      l.changeRole,
      l.phonesCostCheckNo,
      l.stkKeepEditing,
      l.keepEditing,
      l.repTypeIn,
      l.stkChangeWords,
      l.correctIt,
      l.supplierChangePhone,
      l.lapTypeMyself,
    ]);
    put(SolarIconsOutline.closeCircle, [
      l.cancel,
      l.homeCloseMenu,
      l.lapClose,
      l.answerNo,
      l.tourOfferLater,
      l.notNow,
      l.stkNotNow,
      l.buyDontBuy,
      l.importUntickAll,
      l.clear,
      l.attClearHours,
      l.calcClear,
    ]);
    put(SolarIconsOutline.checkCircle, [
      l.save,
      l.done,
      l.tourDone,
      l.imeiScanDone,
      l.pickTimeDone,
      l.signatureDone,
      l.shotsClose,
      l.salMarkPaid,
      l.markSold,
      l.markWon,
      l.apply,
      l.lapUse,
      l.setButton,
      l.saveAddress,
      l.saveInvite,
      l.stkSave,
      l.purchaseSave,
      l.saveAndSelect,
      l.rawDoneAnother,
      l.ckUseIt,
      l.ckAllGood,
      l.idScanUse,
      l.repReadyAnyway,
      l.keepIt,
      l.keep,
      l.okButton,
      l.financeReceived,
      l.rewardPaidBefore,
      l.imeiTopUse,
      l.repDraftFinish,
      l.zeroBillYes,
      l.repairOtherCustomerYes,
      l.phonesCostCheckYes,
      l.idAddressUseYes,
      l.idAddressUseNo,
      l.nothingPaidYes,
      l.stayLoggedIn,
      l.costNoneTap,
      l.record,
      l.notifAllowButton,
      l.printUseStandard,
      l.repKeepOldPhotos,
      l.importTickAll,
      l.attUnmarkLeave,
      l.notSetTitle,
      l.productCostUnknown,
      l.publicWebAddressSaved,
      l.similarUse(_x),
      l.usualPriceUse(_x),
      l.calcUse(_x),
      l.useEstimateAmount(_x),
      l.fillAllAmount(_x),
      l.enquiryMarkAs(_x),
    ]);
    put(SolarIconsOutline.refresh, [
      l.tryAgain,
      l.updTryAgain,
      l.buyCheckAgain,
      l.lapNewCode,
    ]);
    put(SolarIconsOutline.restart, [
      l.startFresh,
      l.rolesReset,
      l.designReset,
      l.setRatingReset,
      l.salReopen,
    ]);
    put(SolarIconsOutline.undoLeft, [
      l.stkUndoAll,
      l.rewardUndo,
      l.asstUndo,
      l.taskUndo,
    ]);
    put(SolarIconsOutline.addCircle, [
      l.add,
      l.repAdd,
      l.repAddFault,
      l.stkAddLogo,
      l.createTheShop,
      l.createAccount,
      l.setUpNewShop,
      l.similarAddNew(_x),
    ]);
    put(SolarIconsOutline.altArrowRight, [
      l.wizNext,
      l.tourNext,
      l.rateNext,
      l.continueLabel,
      l.lapCarryOn,
      l.buyCarryOnAnyway,
      l.salCarry,
      l.tourSkip,
      l.lapSkip,
      l.rateSkip,
      l.shotsSkip,
      l.idScanSkipBack,
      l.lapOpen,
      l.leaveFormYes,
      l.wizNextTo(_x),
    ]);
    put(SolarIconsOutline.altArrowLeft, [
      l.wizBack,
      l.tourBack,
      l.nothingPaidNo,
    ]);
    put(SolarIconsOutline.altArrowUp, [l.setupShowLess]);
    put(SolarIconsOutline.altArrowDown, [
      l.formMoreSaves,
      l.showAllPhones,
      l.setupSeeAll(7),
    ]);
    put(SolarIconsOutline.handMoney, [
      l.rewardPay,
      l.paySeller,
      l.paySupplier,
      l.salGiveAdvance,
      l.collect,
      l.collectDueTitle,
      l.repairsTakeAdvance,
      l.salSetRate,
      l.outsideLabourPayAll(_x),
      l.outsideLabourPayOne(_x),
      l.owedToSellerLine(_x),
    ]);
    put(SolarIconsOutline.trashBinMinimalistic, [
      l.deleteForever,
      l.remove,
      l.taskDelete,
      l.stkThrowAway,
      l.discardChangesYes,
      l.idScanDiscardYes,
      l.recDelete,
      l.calcBack,
      l.removePart,
      l.cancelTheBill,
      l.attVoid,
      l.withdraw,
    ]);
    put(SolarIconsOutline.logout, [l.signOut, l.navLogout, l.attPunchOut]);
    put(SolarIconsOutline.login, [l.signIn, l.attPunchIn, l.haveAccount]);
    put(ShopIcons.scan, [
      l.tabScan,
      l.ckAgain,
      l.imeiTopAgain,
      l.serialScanAgain,
      l.readNumbersButton,
    ]);
    put(SolarIconsOutline.gallery, [
      l.photoChoose,
      l.repReplaceOldPhotos,
      l.photoChooseMany(7),
    ]);
    put(SolarIconsOutline.settings, [
      l.updOpenSetting,
      l.notifOpenSettings,
      l.importOpenSettings,
      l.punchOpenSetup,
      l.ratingRewardsSetUp,
      l.notifExactButton,
      l.notifFullButton,
    ]);
    put(SolarIconsOutline.playCircle, [l.helpStartTour, l.tourOfferStart]);
    put(SolarIconsOutline.downloadMinimalistic, [l.updInstall]);
    put(SolarIconsOutline.magnifierZoomIn, [l.previewFit]);
    put(SolarIconsOutline.lockKeyhole, [l.forgottenPassword]);
    put(SolarIconsOutline.plain, [
      l.locSendOwner,
      l.attSendToOwner,
      l.rateSend,
      l.notifTestNow,
      l.tellTheCustomer,
      l.repAskCustomer,
    ]);
    put(SolarIconsOutline.calendarMark, [l.attMarkLeave]);
    put(SolarIconsOutline.eye, [
      l.buySeeHow,
      l.designSample,
      l.repSee,
      l.ckLook,
    ]);
    put(SolarIconsOutline.documentText, [
      l.keepAsDraft,
      l.homeDaybook,
      l.readAllPoints(7),
      l.homeSpentShort(_x),
    ]);
    put(SolarIconsOutline.squareArrowRightUp, [
      l.openTheCustomer,
      l.shdOpenBill,
      l.openTheRegistry,
      l.openSaved,
    ]);
    put(SolarIconsOutline.printer, [l.lpChoose, l.printDeclaration]);
    put(SolarIconsOutline.clockCircle, [l.notifTestAlarm, l.pickTimeButton]);
    put(SolarIconsOutline.hourglass, [l.lapWait]);
    put(SolarIconsOutline.phone, [l.supplierAddPhone]);
    put(SolarIconsOutline.inboxOut, [l.returnIt]);
    put(SolarIconsOutline.laptop, [l.lapTitle]);
    put(SolarIconsOutline.eyeClosed, [l.setupHide, l.recHide]);
    put(SolarIconsOutline.shop_2, [l.backOnTheShelf]);
    if (m != null) {
      put(SolarIconsOutline.closeCircle, [
        m.cancelButtonLabel,
        m.closeButtonLabel,
      ]);
      put(SolarIconsOutline.checkCircle, [m.okButtonLabel, m.saveButtonLabel]);
    }
  }

  final Map<String, IconData> _whole = {};
  final List<(String, String, IconData)> _around = [];

  IconData? of(String words) {
    final icon = _whole[words];
    if (icon != null) return icon;
    for (final (before, after, icon) in _around) {
      if (before.length + after.length < 2) continue;
      if (words.length > before.length + after.length &&
          words.startsWith(before) &&
          words.endsWith(after)) {
        return icon;
      }
    }
    return null;
  }
}
