import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/green_white.dart';

/// ONE ICON PER KIND OF FACT, THE SAME ON EVERY PAGE
///
/// Two kinds of row. **Icon only** where the value explains itself once the
/// icon says what it is: a phone number, a name, a brand, a model, an IMEI.
/// **Icon and words** wherever an icon alone could be misread: money (an
/// estimate and a charge are both ₹ amounts), dates (came in or promised?),
/// warranty, supplier, ID ([factLabelIcon]).
///
/// A record page reads "📞 98765 43210", not "Phone: 98765 43210": the icon
/// says what the value is, so the words go. The same thing has the same icon
/// everywhere (the phone number on a customer, a seller, an enquiry). Rows
/// whose meaning an icon cannot carry — a breakdown of money (paid to the
/// seller, repairs, other costs) — keep their words.
///
/// Matched on the row's label in the app's language, so every page gets its
/// icons from this one table. A long press on an icon says what it means.
IconData? factIcon(AppLocalizations l, String label) {
  if (label.trim().isEmpty) return null;
  if (label == 'IMEI' || label == l.imei2) return SolarIconsOutline.hashtag;
  if (label == 'SKU') return SolarIconsOutline.qrCode;
  final table = <String, IconData>{
    // People and how to reach them.
    l.name: SolarIconsOutline.user,
    l.shopPhone: SolarIconsOutline.phone,
    l.phoneNumber: SolarIconsOutline.phone,
    l.secondNumber: SolarIconsOutline.outgoingCall,
    l.fieldAltPhone: SolarIconsOutline.outgoingCall,
    l.email: SolarIconsOutline.letter,
    l.address: SolarIconsOutline.mapPoint,
    l.technician: SolarIconsOutline.userHands,
    // The phone itself.
    l.brand: SolarIconsOutline.tagPrice,
    l.model: SolarIconsOutline.smartphone,
    l.variant: SolarIconsOutline.cpu,
    l.fieldVariant: SolarIconsOutline.cpu,
    l.optionRam: SolarIconsOutline.cpu,
    l.optionRom: SolarIconsOutline.sdCard,
    l.colour: SolarIconsOutline.palette,
    l.serial: SolarIconsOutline.qrCode,
    l.category: SolarIconsOutline.widget,
    // What was said.
    l.inTheirWords: SolarIconsOutline.chatRoundLine,
    l.notes: SolarIconsOutline.document,
  };
  return table[label];
}

/// The icon in its soft square, with what it means on a long press.
class FactIcon extends StatelessWidget {
  const FactIcon(this.icon, {super.key, required this.meaning, this.size = 34});

  final IconData icon;
  final String meaning;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: meaning,
      triggerMode: TooltipTriggerMode.longPress,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: GreenWhite.soft,
          border: Border.all(color: GreenWhite.edge),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Icon(icon, size: size * 0.55, color: scheme.primary),
      ),
    );
  }
}

/// The icon at the left of a form's box, by the box's name: the same as on
/// the record page, so the form and the page look alike. Money boxes show ₹,
/// and free-text boxes nothing.
IconData? fieldIcon(String key) => switch (key) {
  'customerPhone' ||
  'sellerPhone' ||
  'supplierPhone' ||
  'phone' => SolarIconsOutline.phone,
  'altPhone' ||
  'sellerAltPhone' ||
  'secondPhone' => SolarIconsOutline.outgoingCall,
  'customerName' || 'sellerName' || 'name' => SolarIconsOutline.user,
  'email' => SolarIconsOutline.letter,
  'address' => SolarIconsOutline.mapPoint,
  'brand' => SolarIconsOutline.tagPrice,
  'model' => SolarIconsOutline.smartphone,
  'imei' || 'imei2' => SolarIconsOutline.hashtag,
  'serial' || 'serialNumber' || 'sku' => SolarIconsOutline.qrCode,
  'colour' || 'color' => SolarIconsOutline.palette,
  'storage' || 'ram' || 'variant' => SolarIconsOutline.cpu,
  'batteryHealth' => SolarIconsOutline.batteryHalf,
  'lockValue' => SolarIconsOutline.lock,
  'technician' => SolarIconsOutline.userHands,
  'supplier' => SolarIconsOutline.delivery,
  'sellerIdProof' || 'idProof' => SolarIconsOutline.userId,
  'category' => SolarIconsOutline.widget,
  'quantity' ||
  'stockCount' ||
  'stock' ||
  'openingStock' => SolarIconsOutline.boxMinimalistic,
  'reorderLevel' => SolarIconsOutline.sortFromTopToBottom,
  'reorderQuantity' => SolarIconsOutline.cartLarge2,
  'handledBy' => SolarIconsOutline.userSpeakRounded,
  // Money: the ₹ shows even before anything is typed, so an empty box
  // still says it wants an amount.
  'estimatedPrice' ||
  'advancePaid' ||
  'rawMaterialCost' ||
  'outsideLabourCost' ||
  'finalPrice' ||
  'amountCharged' ||
  'price' ||
  'costPrice' ||
  'sellingPrice' ||
  'mrp' ||
  'purchasePrice' ||
  'askingPrice' ||
  'amount' ||
  'budget' ||
  'maxBudget' ||
  'otherCost' ||
  'paidNow' ||
  'quotedPrice' => Icons.currency_rupee,
  'question' => SolarIconsOutline.questionCircle,
  'complaintNotes' || 'notes' => SolarIconsOutline.document,
  _ => null,
};

/// Rows shown with an icon AND their words: the icon helps the eye find
/// the row, the words say exactly which amount or date it is.
IconData? factLabelIcon(AppLocalizations l, String label) {
  final table = <String, IconData>{
    // Money.
    l.estimateQuoted: SolarIconsOutline.documentText,
    l.quoted: SolarIconsOutline.documentText,
    l.advancePaid: SolarIconsOutline.safeSquare,
    l.toCollect: SolarIconsOutline.clockSquare,
    l.rawMaterial: SolarIconsOutline.boxMinimalistic,
    l.outsideLabour: SolarIconsOutline.handShake,
    l.costs: SolarIconsOutline.bill,
    l.profitAtEstimate: SolarIconsOutline.graphUp,
    l.charged: SolarIconsOutline.bag4,
    l.profitMade: SolarIconsOutline.graphUp,
    l.paidAtPickup: SolarIconsOutline.banknote,
    l.sellingPrice: SolarIconsOutline.tagPrice,
    l.costPrice: SolarIconsOutline.bag,
    l.stockAtCost: SolarIconsOutline.boxMinimalistic,
    l.stockAtRetail: SolarIconsOutline.shop_2,
    l.profitPerUnit: SolarIconsOutline.graphUp,
    l.printedMaximum: SolarIconsOutline.tag,
    l.reorderLevel: SolarIconsOutline.sortFromTopToBottom,
    l.suggestedOrder: SolarIconsOutline.cartPlus,
    l.total: SolarIconsOutline.calculator,
    l.gross: SolarIconsOutline.billList,
    l.discount: SolarIconsOutline.sale,
    l.paid: SolarIconsOutline.banknote,
    l.balance: SolarIconsOutline.wallet,
    l.fromTheWallet: SolarIconsOutline.wallet,
    l.refundToWallet: SolarIconsOutline.undoLeft,
    l.customerOwes: SolarIconsOutline.hourglass,
    l.theirBudget: SolarIconsOutline.wallet,
    // Dates.
    l.purchaseDate: SolarIconsOutline.calendar,
    l.cameIn: SolarIconsOutline.inboxIn,
    l.promised: SolarIconsOutline.calendarMark,
    l.handedBack: SolarIconsOutline.inboxOut,
    l.askedOn: SolarIconsOutline.calendar,
    l.ringBack: SolarIconsOutline.incomingCall,
    // Other facts an icon alone would not name.
    l.idProof: SolarIconsOutline.userId,
    l.supplier: SolarIconsOutline.delivery,
    l.fieldSupplier: SolarIconsOutline.delivery,
    l.takenBy: SolarIconsOutline.userSpeakRounded,
    l.dealtWith: SolarIconsOutline.userSpeakRounded,
    l.leftWithIt: SolarIconsOutline.plugCircle,
    l.storedGrade: SolarIconsOutline.star,
    l.repairWarranty: SolarIconsOutline.shieldCheck,
    l.whatItBecame: SolarIconsOutline.flag,
    l.paidToSeller: SolarIconsOutline.handShake,
    l.repairs: SolarIconsOutline.sledgehammer,
    l.otherCosts: SolarIconsOutline.bill,
    l.totalCost: SolarIconsOutline.calculator,
  };
  return table[label];
}
