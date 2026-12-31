/// WHAT THE ASSISTANT SAYS IN THE CHAT
///
/// The engine (`domain/assistant/talk`) only says WHAT to ask; here it gets
/// its words, in the shop's language, and its icons: the same icon a thing
/// has on its own page (owner, 30 Dec 2026).
library;

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/assistant/talk/buy_phone_talk.dart';
import '../../../domain/assistant/talk/form_talk.dart';
import '../../../domain/assistant/talk/heard.dart';
import '../../../domain/assistant/talk/phone_reader.dart';
import '../../../domain/assistant/talk/repair_talk.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/condition_grade.dart';
import '../../../domain/shops/permissions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/date_text.dart';
import '../../widgets/margins.dart';
import '../expenses/expense_labels.dart';
import '../service/intake_parts.dart' show conditionLabel;

/// Kept for the form, never shown in the chat.
const _unsaid = {kCustomerId, kIdText, kWarrantySaid, kAgreed, kIdSeen};

bool chatShows(String field) => !_unsaid.contains(field);

/// What a field is called.
String chatLabel(BuildContext context, String field) {
  final l = context.l10n;
  if (field.startsWith(kCheckField)) {
    final key = field.substring(kCheckField.length);
    return checklistLabel(context, key, key);
  }
  if (field.startsWith(kCostField)) {
    return shopValue(context, field.substring(kCostField.length));
  }
  return switch (field) {
    'brand' => l.brand,
    'model' => l.model,
    'ram' => l.optionRam,
    'rom' => l.stkStorage,
    'cameIn' => l.condition,
    'colour' => l.colour,
    'imei' => 'IMEI',
    'imei2' => l.imei2,
    'serial' => l.serial,
    'batteryHealth' => l.stkBattery,
    kWarranty => l.chatWarranty,
    kPhonePhotos => l.photos,
    'purchasePrice' => l.priceLabel,
    'paidNow' => l.paidNowLabel,
    'payMethod' => l.expensePaidHow,
    'splitCash' => shopValue(context, 'Cash'),
    'splitUpi' => 'UPI',
    'askingPrice' => l.fieldAskingPrice,
    'supplier' => l.supplier,
    'sellerPhone' => l.fieldSellerPhone,
    'sellerName' => l.fieldSellerName,
    'sellerAltPhone' => l.fieldAltPhone,
    'sellerAddress' => l.address,
    'sellerIdProof' => l.idNumberLabel,
    kSellerPhoto => l.sellerLivePhoto,
    kIdPhotos => l.chatIdCard,
    kSendToRepair => l.sendToRepairTitle,
    'accessories' => l.stkAccessories,
    kSignature => l.signatureLabel,
    'condition' => l.condition,
    kIssues => l.complaints,
    'lockValue' => l.lock,
    'estimatedPrice' => l.priceLabel,
    'advancePaid' => l.advancePaid,
    'advanceMethod' || 'method' => l.expensePaidHow,
    'cardKind' => shopValue(context, 'Card'),
    kReadyBy => l.chatReadyBy,
    'customerPhone' => l.chatCustomerPhone,
    'customerName' => l.chatCustomerName,
    'customerAddress' => l.address,
    'amount' => l.amount,
    'kind' => l.expenseWhatFor,
    _ => l.notes,
  };
}

IconData chatIcon(String field) {
  if (field.startsWith(kCheckField)) return SolarIconsOutline.checklist;
  if (field.startsWith(kCostField)) return SolarIconsOutline.sledgehammer;
  return switch (field) {
    'brand' || 'askingPrice' => SolarIconsOutline.tagPrice,
    'model' || 'cameIn' || 'condition' => SolarIconsOutline.smartphone,
    'ram' => SolarIconsOutline.cpu,
    'rom' => SolarIconsOutline.sdCard,
    'colour' => SolarIconsOutline.palette,
    'imei' || 'imei2' => SolarIconsOutline.hashtag,
    'serial' => SolarIconsOutline.qrCode,
    'batteryHealth' => SolarIconsOutline.batteryFull,
    kWarranty => SolarIconsOutline.shieldCheck,
    kPhonePhotos || kSellerPhoto => SolarIconsOutline.camera,
    'purchasePrice' ||
    'estimatedPrice' ||
    'amount' => SolarIconsOutline.handMoney,
    'paidNow' ||
    'payMethod' ||
    'advancePaid' ||
    'advanceMethod' ||
    'method' ||
    'splitCash' ||
    'splitUpi' => SolarIconsOutline.walletMoney,
    'supplier' => SolarIconsOutline.shop,
    'sellerPhone' || 'customerPhone' => SolarIconsOutline.phone,
    'sellerAltPhone' => SolarIconsOutline.outgoingCall,
    'sellerName' || 'customerName' => SolarIconsOutline.user,
    'sellerAddress' || 'customerAddress' => SolarIconsOutline.mapPoint,
    kSignature => SolarIconsOutline.pen,
    kIssues => SolarIconsOutline.dangerTriangle,
    'lockValue' => SolarIconsOutline.lock,
    'cardKind' => SolarIconsOutline.card,
    kReadyBy => SolarIconsOutline.calendar,
    'kind' => SolarIconsOutline.tag,
    'sellerIdProof' || kIdPhotos => SolarIconsOutline.userId,
    kSendToRepair => SolarIconsOutline.sledgehammer,
    'accessories' => SolarIconsOutline.headphonesRound,
    _ => SolarIconsOutline.document,
  };
}

/// A stored value as it is read.
String chatValue(BuildContext context, String field, String value) {
  final l = context.l10n;
  if (field.startsWith(kCheckField)) {
    final key = field.substring(kCheckField.length);
    final asked = [
      ...kCommonChecks,
      ...kIphoneChecks,
      ...kAndroidChecks,
    ].where((c) => c.key == key).firstOrNull;
    return asked?.kind == CheckKind.yesNo
        ? (value == 'true' ? l.answerYes : l.answerNo)
        : (value == 'true' ? l.repWorks : l.checkNotWorking);
  }
  if (field.startsWith(kCostField)) return _money(value);
  return switch (field) {
    'cameIn' || 'condition' => conditionLabel(context, value),
    kSignature => l.signed,
    'imei' when value == kUnread => l.chatUnread,
    'sellerIdProof' when value == kNoId => l.chatNoId,
    'sellerIdProof' when value == kIdByPhoto => l.chatIdPhotosPick,
    kIssues => [
      for (final c in splitPhotos(value)) shopValue(context, c),
    ].join(', '),
    kReadyBy => switch (DateTime.tryParse(value)) {
      final day? => _day(context, day),
      null => value,
    },
    'kind' => expenseKindLabel(l, value),
    'advancePaid' when value == '0' => l.chatNoAdvance,
    'estimatedPrice' || 'advancePaid' || 'amount' => _money(value),
    'purchasePrice' ||
    'askingPrice' ||
    'splitCash' ||
    'splitUpi' => _money(value),
    'paidNow' => switch (value) {
      kFull => l.chatPaidAll,
      '0' => l.chatPaidNone,
      _ => _money(value),
    },
    kWarranty => l.chatMonths(value),
    'batteryHealth' => '$value%',
    kSendToRepair => value == 'yes' ? l.answerYes : l.answerNo,
    kPhonePhotos || kSellerPhoto || kIdPhotos => l.chatPhotosN(
      '${splitPhotos(value).where((p) => p.isNotEmpty).length}',
    ),
    'sellerPhone' ||
    'sellerAltPhone' ||
    'imei' ||
    'imei2' ||
    'serial' ||
    'sellerName' ||
    'sellerAddress' ||
    'sellerIdProof' ||
    'customerPhone' ||
    'customerName' ||
    'customerAddress' ||
    'lockValue' ||
    'note' ||
    'notes' => value,
    _ => shopValue(context, value),
  };
}

String _day(BuildContext context, DateTime day) {
  final now = DateTime.now();
  if (isSameDay(day, now)) return context.l10n.today;
  if (isSameDay(day, DateTime(now.year, now.month, now.day + 1))) {
    return context.l10n.dateTomorrow;
  }
  return monthDay(context, day);
}

String _money(String value) => rupees(num.tryParse(value) ?? 0);

/// The question for [field].
String chatQuestion(BuildContext context, String field) {
  final l = context.l10n;
  return switch (field) {
    'brand' => l.chatQBrand,
    'model' => l.chatQModel,
    'ram' => l.chatQRam,
    'rom' => l.chatQRom,
    'cameIn' => l.chatQWorks,
    'colour' => l.chatQColour,
    'imei' => l.chatQImei,
    'serial' => l.chatQSerial,
    'batteryHealth' => l.chatQBattery,
    kWarranty => l.chatQWarranty,
    kPhonePhotos => l.chatQPhotos,
    'purchasePrice' => l.chatQPrice,
    'paidNow' => l.chatQPaid,
    'payMethod' => l.chatQMethod,
    'askingPrice' => l.chatQSell,
    'sellerPhone' => l.chatQSellerPhone,
    'sellerName' => l.chatQSellerName,
    'sellerIdProof' => l.chatQIdNow,
    kSignature => l.chatQSign,
    'condition' => l.chatQWorks,
    kIssues => l.chatQIssues,
    'lockValue' => l.chatQLock,
    'estimatedPrice' => l.chatQEstimate,
    'advancePaid' => l.chatQAdvance,
    'advanceMethod' => l.chatQAdvanceHow,
    'cardKind' => l.chatQCard,
    kReadyBy => l.chatQReady,
    'customerPhone' => l.chatQCustomer,
    'customerName' => l.chatQCustomerName,
    'amount' => l.chatQAmount,
    'kind' => l.chatQWhatFor,
    'method' => l.chatQMethod,
    'note' => l.chatQNote,
    kSellerPhoto => l.chatQSellerPhoto,
    kIdPhotos => l.chatQIdPhotos,
    kSendToRepair => l.chatQBench,
    _ => l.chatQAny(chatLabel(context, field)),
  };
}

String _problem(BuildContext context, AppLocalizations l, String problem) =>
    switch (problem) {
      kNoSuchSize => l.chatBadSize,
      kNoPrice => l.chatBadPrice,
      kPaidOver => l.chatPaidOver,
      kBadImei => l.chatBadImei,
      kStillInShop => l.chatStillHere,
      kSameNumber => l.chatSameNumber,
      kNeedFront => l.chatNeedFront,
      kNeedBoth => l.chatNeedBoth,
      kNeedPhoto => l.chatNeedPhoto,
      // A rule of the form's own, in its own words.
      _ when problem.contains(' ') => ruleText(context, problem),
      _ => l.chatNotClear,
    };

/// Everything said for [turn], but for the facts just taken in.
///
/// [repair]: the photo question says one is a must, not the front. [must]: a
/// skip was asked for that cannot be.
String chatSays(
  BuildContext context,
  TalkTurn turn, {
  bool repair = false,
  bool must = false,
}) {
  final l = context.l10n;
  final question = repair && turn.field == kPhonePhotos
      ? l.chatQOnePhoto
      : chatQuestion(context, turn.field);
  switch (turn.say) {
    case Say.ask:
      final offer = turn.suggestion;
      return [
        question,
        if (offer != null)
          repair ? l.chatUsual(rupees(offer)) : l.chatSoldFor(rupees(offer)),
      ].join(' ');
    case Say.notClear:
      return '${must ? l.chatMust : l.chatNotClear} $question';
    case Say.problem:
      return _problem(context, l, turn.problem);
    case Say.didYouMean:
      final d = turn.doubt!;
      final value = chatValue(context, d.field, d.value);
      return switch (d.doubt!) {
        Doubt.spelling => l.chatMean(value),
        Doubt.unusual => l.chatOdd(value),
        Doubt.loss => l.chatLoss(value),
        Doubt.size ||
        Doubt.amount ||
        Doubt.otherBox => l.chatMeanAs(value, chatLabel(context, d.field)),
      };
    case Say.sameCustomer:
      return l.chatSamePerson(turn.person!.name);
    case Say.samePhone:
      return l.chatSamePhone;
    case Say.ready:
      return l.chatCheckSave;
  }
}

/// A quick button's words and icon (`kChatButtons`), or null when this
/// person may not use it.
({IconData icon, String label})? chatButtonFor(
  BuildContext context,
  String button,
) {
  final l = context.l10n;
  bool may(Perm p) => canDo(context, p, listen: false);
  return switch (button) {
    'buy' when may(Perm.phoneBuy) => (
      icon: SolarIconsOutline.handMoney,
      label: l.chatBuy,
    ),
    'repair' when may(Perm.repairTake) => (
      icon: SolarIconsOutline.sledgehammer,
      label: l.chatRepair,
    ),
    'expense' when may(Perm.expenseAdd) => (
      icon: SolarIconsOutline.billList,
      label: l.chatExpense,
    ),
    'find' => (icon: SolarIconsOutline.magnifier, label: l.chatFind),
    'money' when may(Perm.reports) => (
      icon: SolarIconsOutline.chartSquare,
      label: l.chatMoneyToday,
    ),
    'owes' when may(Perm.homeMoney) || may(Perm.collectDue) => (
      icon: SolarIconsOutline.walletMoney,
      label: l.chatWhoOwes,
    ),
    'phones' => (icon: SolarIconsOutline.smartphone, label: l.chatPhonesToday),
    'repairs' => (
      icon: SolarIconsOutline.clipboardList,
      label: l.chatRepairsToday,
    ),
    'ready' => (icon: SolarIconsOutline.checkCircle, label: l.chatReadyList),
    'left' => (icon: SolarIconsOutline.clockCircle, label: l.chatWorkLeft),
    'stock' => (icon: SolarIconsOutline.box, label: l.chatStockNow),
    _ => null,
  };
}
