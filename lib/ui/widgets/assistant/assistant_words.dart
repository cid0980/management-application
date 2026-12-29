import '../../../domain/assistant/shop_messages.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/enquiries/stock_match.dart' show MatchBasis;
import '../../../l10n/app_localizations.dart';

/// THE ASSISTANT'S SENTENCES
///
/// Each message ([ShopMessage]) becomes one sentence in the shop's
/// language. The person and the record in it stay tappable: the sentence is
/// written with a mark where each goes, then cut at the marks, so the name
/// lands wherever the language puts it ("Ravi's Redmi" in English, "Ravi
/// அவர்களின் Redmi" in Tamil).
const String _who = '\u0001';
const String _what = '\u0002';

/// One piece of a sentence: plain words, or a name or record to tap.
sealed class Part {
  const Part();
}

class Words extends Part {
  const Words(this.text);
  final String text;
}

class Tap extends Part {
  const Tap(this.mention);
  final Mention mention;
}

/// The sentence for [m], in pieces.
List<Part> sentenceOf(
  AppLocalizations l10n,
  ShopMessage m, {
  String Function(DateTime month)? monthName,
}) {
  final money = rupees(m.amount);
  final count = '${m.count}';
  final String text = switch (m.need) {
    Need.couldNotRead => l10n.asstCouldNotRead(m.area),
    Need.lateRepair => switch (m.days) {
      0 => l10n.asstLateToday(_who, _what),
      1 => l10n.asstLateYesterday(_who, _what),
      _ => l10n.asstLateDays(_who, _what, '${m.days}'),
    },
    Need.lateRepairs => l10n.asstLateMany(count),
    Need.readyRepair => l10n.asstReady(_who, _what),
    Need.readyRepairs => l10n.asstReadyMany(count),
    Need.awaitingApproval =>
      m.amount > 0
          ? l10n.asstApprove(_who, _what, money)
          : l10n.asstApproveNoPrice(_who, _what),
    Need.awaitingApprovals => l10n.asstApproveMany(count),
    Need.partsAwaiting =>
      m.count == 1 && m.who != null && m.what != null
          ? l10n.asstPartsOne(_who, _what)
          : l10n.asstPartsMany(count),
    Need.withOutside =>
      m.what != null
          ? l10n.asstOutsideOne(_who, _what)
          : l10n.asstOutsideMany(_who, count),
    Need.dueToday =>
      m.count == 1 ? l10n.asstDueTodayOne : l10n.asstDueTodayMany(count),
    Need.callBack =>
      (m.what?.label ?? '').isNotEmpty
          ? l10n.asstCallBack(_who, _what)
          : l10n.asstCallBackPlain(_who),
    Need.callBacks => l10n.asstCallBackMany(count),
    Need.stockMatch =>
      m.match?.sameModel ?? false
          ? l10n.asstMatchSame(_who, _what)
          : l10n.asstMatchNear(m.match?.device.title ?? '', _what, _who),
    Need.stockMaybe =>
      l10n.asstMatchMaybe(m.match?.device.title ?? '', _who, _what),
    Need.stockMatches => l10n.asstMatchMany(count),
    Need.customerOwes =>
      m.days >= 2
          ? l10n.asstOwesDays(_who, money, '${m.days}')
          : l10n.asstOwes(_who, money),
    Need.moreCustomersOwe =>
      m.count == 1
          ? l10n.asstOwesMoreOne(money)
          : l10n.asstOwesMore(count, money),
    Need.sellerOwed =>
      m.what != null
          ? l10n.asstSellerOne(_who, money, _what)
          : l10n.asstSellerMany(_who, money, count),
    Need.moreSellersOwed =>
      m.count == 1
          ? l10n.asstSellersMoreOne(money)
          : l10n.asstSellersMore(count, money),
    Need.labourOwed => l10n.asstLabour(_who, money),
    Need.supplierOwed => l10n.asstSupplier(_who, money),
    Need.payDue => () {
      final at = m.month;
      final month = at == null
          ? ''
          : (monthName?.call(at) ?? '${at.month}/${at.year}');
      return m.amount > 0
          ? l10n.asstPay(_who, month, money)
          : l10n.asstPayNoAmount(_who, month);
    }(),
    Need.rewardDue => l10n.asstRewards(_who, money),
    Need.staffLate =>
      m.amount > 0
          ? l10n.asstStaffLateCut(_who, '${m.minutes}', money)
          : l10n.asstStaffLate(_who, '${m.minutes}'),
    Need.needsPrice => l10n.asstPriceOne(_what),
    Need.needsPrices => l10n.asstPriceMany(count),
    Need.lowStock =>
      m.count == 1 ? l10n.asstLowOne : l10n.asstLowMany(count),
    Need.pendingBills =>
      m.count == 1 ? l10n.asstDraftOne : l10n.asstDraftMany(count),
    Need.profitToday => switch (m.mostly?.kind) {
      ProfitSourceKind.phone => l10n.asstProfitFrom(money, _what),
      ProfitSourceKind.phones => l10n.asstProfitPhones(money),
      ProfitSourceKind.repairs => l10n.asstProfitRepairs(money),
      ProfitSourceKind.products => l10n.asstProfitProducts(money),
      null => l10n.asstProfit(money),
    },
    Need.lossToday => l10n.asstLoss(money),
  };
  final what = m.need == Need.profitToday ? m.mostly?.phone : m.what;
  return splitAtMarks(text, who: m.who, what: what);
}

/// Cuts [text] at the marks, putting [who] and [what] in their places. A
/// mark with nothing to put there (no name written) gets nothing.
List<Part> splitAtMarks(String text, {Mention? who, Mention? what}) {
  final parts = <Part>[];
  final buf = StringBuffer();
  void flush() {
    if (buf.isNotEmpty) parts.add(Words(buf.toString()));
    buf.clear();
  }

  for (final rune in text.runes) {
    final c = String.fromCharCode(rune);
    final m = c == _who ? who : (c == _what ? what : null);
    if (c == _who || c == _what) {
      flush();
      if (m != null) parts.add(Tap(m));
      continue;
    }
    buf.write(c);
  }
  flush();
  return parts;
}

/// The whole sentence as plain words, for a screen reader and a test.
String plainSentence(List<Part> parts) => parts
    .map(
      (p) => switch (p) {
        Words(:final text) => text,
        Tap(:final mention) => mention.label,
      },
    )
    .join();

/// The words on a message's button.
String actLabel(AppLocalizations l10n, NextAct act) => switch (act) {
  NextAct.handOver => l10n.asstHandOver,
  NextAct.collect => l10n.collect,
  NextAct.pay => l10n.asstPayButton,
  NextAct.call => l10n.contactCall,
  NextAct.setPrice => l10n.asstSetPrice,
  NextAct.open => l10n.asstOpen,
};

/// "1 thing needs you." / "3 things need you."
String needsLine(AppLocalizations l10n, int count) => switch (count) {
  0 => l10n.asstNeedsNone,
  1 => l10n.asstNeedsOne,
  _ => l10n.asstNeedsMany('$count'),
};

/// The small line under a message's sentence: the record's number and the
/// date that matters ("RO-101 · Ready since 9:18 AM"). Empty when there is
/// nothing to add.
String metaLine(
  AppLocalizations l10n,
  ShopMessage m, {
  required DateTime now,
  required String Function(DateTime day) shortDate,
}) {
  final at = m.at?.toLocal();
  String when(DateTime d) =>
      isSameDay(d, now) ? formatTime12(d) : shortDate(d);
  final String date = switch (m.need) {
    _ when at == null && m.need != Need.customerOwes => '',
    Need.readyRepair => l10n.asstMetaReadySince(when(at!)),
    Need.lateRepair => l10n.asstMetaPromised(when(at!)),
    Need.callBack => l10n.asstMetaDue(when(at!)),
    Need.awaitingApproval ||
    Need.partsAwaiting ||
    Need.sellerOwed ||
    Need.supplierOwed ||
    Need.needsPrice => l10n.asstMetaSince(shortDate(at!)),
    Need.stockMatch || Need.stockMaybe => matchMeta(l10n, m),
    Need.customerOwes =>
      m.count == 1 ? l10n.asstMetaOwedOnOne : l10n.asstMetaOwedOn('${m.count}'),
    _ => '',
  };
  return [
    if (m.ref.isNotEmpty) m.ref,
    if (date.isNotEmpty) date,
  ].join(' · ');
}

/// The small line under a phone that came in for an enquiry: its price, and
/// what that was held against ("Price ₹9,500 · They said ₹10,000").
String matchMeta(AppLocalizations l10n, ShopMessage m) {
  final x = m.match;
  if (x == null) return '';
  final price = x.device.askingPrice;
  final basis = switch (x.basis) {
    MatchBasis.budget => l10n.asstMetaMatchBudget(rupees(x.basisPrice)),
    MatchBasis.lastSold => l10n.asstMetaMatchLastSold(rupees(x.basisPrice)),
    MatchBasis.none => x.sameModel ? '' : l10n.asstMetaMatchNoCheck,
  };
  return [
    price > 0
        ? l10n.asstMetaMatchPrice(rupees(price))
        : l10n.asstMetaMatchNoPrice,
    if (basis.isNotEmpty) basis,
  ].join(' · ');
}

/// Where most of today's profit came from, as a line under the amount, the
/// phone tappable.
List<Part> mostlyLine(AppLocalizations l10n, ShopMessage m) =>
    switch (m.mostly?.kind) {
      ProfitSourceKind.phone => splitAtMarks(
        l10n.asstMostlyFrom(_what),
        what: m.mostly!.phone,
      ),
      ProfitSourceKind.phones => [Words(l10n.asstMostlyPhones)],
      ProfitSourceKind.repairs => [Words(l10n.asstMostlyRepairs)],
      ProfitSourceKind.products => [Words(l10n.asstMostlyProducts)],
      null => const [],
    };

/// The chips at the top of the sheet, in order, each with whether it is a
/// warning.
List<({String text, bool alert})> chipsOf(
  AppLocalizations l10n,
  Iterable<ShopMessage> messages,
) {
  final s = summaryOf(messages);
  return [
    if (s.late > 0) (text: l10n.asstChipLate('${s.late}'), alert: true),
    if (s.ready > 0) (text: l10n.asstChipReady('${s.ready}'), alert: false),
    if (s.collect > 0)
      (text: l10n.asstChipCollect(rupees(s.collect)), alert: false),
    if (s.pay > 0) (text: l10n.asstChipPay(rupees(s.pay)), alert: false),
  ];
}
