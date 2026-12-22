import '../../domain/sales/card_charge.dart';
import '../../l10n/app_localizations.dart';

/// A card kind in the phone's language: 'Debit' → "Debit card".
String cardKindName(AppLocalizations l10n, String kind) =>
    kind == 'Credit' ? l10n.cardCredit : l10n.cardDebit;

/// The card charge line's words: "Card charge (Debit card 2.5%)".
String cardChargeWords(AppLocalizations l10n, String kind, num pct) =>
    l10n.cardChargeLine(cardKindName(l10n, kind), pctText(pct));
