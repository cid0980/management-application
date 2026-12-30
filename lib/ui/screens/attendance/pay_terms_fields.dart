import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/attendance/salary.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';

/// ONE PERSON'S PAY AND WORK HOURS, as the owner types them.
///
/// The same fields in three places: inviting somebody (Staff), a person's
/// "Pay and work hours" (Staff), and "Set the pay" on their month (Attendance).
/// One widget, so the three can never ask different questions or save
/// different things.
///
/// Pay type and amount, punch-in time, punch-out time, what counts as a half
/// day, and their own overtime rate. Every time left empty is the shop's
/// (Settings > Attendance), shown beside the box so the owner sees what
/// applies without going to look.
class PayTermsDraft {
  PayTermsDraft([PayRate? from])
    : basis = from?.basis ?? PayBasis.monthly,
      amount = TextEditingController(
        text: from == null || from.rate <= 0
            ? ''
            : formatIndianNumber(from.rate),
      ),
      overtime = TextEditingController(
        text: from?.overtimePerHour == null
            ? ''
            : formatIndianNumber(from!.overtimePerHour!),
      ),
      startsAt = from?.startsAt ?? '',
      endsAt = from?.endsAt ?? '',
      halfDayHours = from?.halfDayHours;

  PayBasis basis;
  final TextEditingController amount;
  final TextEditingController overtime;

  /// "HH:mm", or empty for the shop's.
  String startsAt;
  String endsAt;

  /// Null: the shop's rule.
  num? halfDayHours;

  /// Nothing typed or picked: no pay is saved (it can be set later).
  bool get isEmpty =>
      amount.text.trim().isEmpty &&
      overtime.text.trim().isEmpty &&
      startsAt.isEmpty &&
      endsAt.isEmpty &&
      halfDayHours == null;

  /// What is typed, as [uid]'s pay.
  PayRate toRate(String uid) => PayRate(
    uid: uid,
    basis: basis,
    rate: asAmount(amount.text),
    from: DateTime.now(),
    // Empty: the shop's rate. Typed (even 0): this person's own.
    overtimePerHour: overtime.text.trim().isEmpty
        ? null
        : asAmount(overtime.text),
    startsAt: startsAt,
    endsAt: endsAt,
    halfDayHours: halfDayHours,
  );
}

/// What is wrong with [draft] for a shop run by [shop], said in the shop's
/// language; null when it can be saved. [optional]: an empty draft is fine
/// (an invite may leave the pay for later).
String? payTermsError(
  AppLocalizations l10n,
  PayTermsDraft draft,
  AttendanceRules shop, {
  bool optional = false,
}) {
  if (optional && draft.isEmpty) return null;
  final problem = payTermsProblem(draft.toRate(''), shop);
  return switch (problem) {
    null => null,
    PayTermsProblem.noAmount =>
      draft.amount.text.trim().isEmpty && optional
          ? l10n.payNeedAmount
          : l10n.amountNeeded,
    PayTermsProblem.endsBeforeStart => l10n.payEndsBeforeStart,
    PayTermsProblem.halfDayTooLong => l10n.payHalfDayTooLong,
  };
}

/// "10:00 AM", or null for an empty or unreadable time.
String? shownTime(String hhmm) {
  final m = AttendanceRules.minutesOf(hhmm);
  if (m == null) return null;
  return formatTime12(DateTime(2026, 1, 1, m ~/ 60, m % 60));
}

/// What [basis] is called.
String basisName(AppLocalizations l10n, PayBasis basis) => switch (basis) {
  PayBasis.monthly => l10n.salMonthly,
  PayBasis.daily => l10n.salDaily,
  PayBasis.hourly => l10n.salHourly,
};

/// One line for a list: "Monthly: ₹15,000 · 10:00 AM to 8:00 PM".
String payTermsLine(AppLocalizations l10n, PayRate rate, AttendanceRules shop) {
  final r = rate.rulesFor(shop);
  final from = shownTime(r.opensAt), to = shownTime(r.closesAt);
  return [
    l10n.salRateIs(basisName(l10n, rate.basis), rupees(rate.rate)),
    if (from != null && to != null) l10n.payHoursFromTo(from, to),
  ].join(' · ');
}

class PayTermsFields extends StatelessWidget {
  const PayTermsFields({
    super.key,
    required this.draft,
    required this.shop,
    required this.onChanged,
    this.error,
    this.amountRequired = true,
  });

  final PayTermsDraft draft;

  /// The shop's rules: what an empty time or half day means.
  final AttendanceRules shop;

  /// Something was picked or typed: the sheet redraws (and clears [error]).
  final VoidCallback onChanged;

  /// Said under the amount.
  final String? error;

  /// Whether the amount must be filled. Inviting somebody, pay is optional
  /// (set it later), so no star there.
  final bool amountRequired;

  static const _halfDayShop = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;

    Future<void> pickTime(String current, String fallback, bool start) async {
      final m =
          AttendanceRules.minutesOf(current) ??
          AttendanceRules.minutesOf(fallback) ??
          (start ? 10 * 60 : 20 * 60);
      final t = await pickTimeSheet(
        context,
        initial: TimeOfDay(hour: m ~/ 60, minute: m % 60),
        title: start ? l10n.payPunchIn : l10n.payPunchOut,
      );
      if (t == null) return;
      final v =
          '${t.hour.toString().padLeft(2, '0')}:'
          '${t.minute.toString().padLeft(2, '0')}';
      if (start) {
        draft.startsAt = v;
      } else {
        draft.endsAt = v;
      }
      onChanged();
    }

    Widget timeRow({
      required bool start,
      required String own,
      required String shopTime,
    }) {
      final mine = shownTime(own);
      final theirs = shownTime(shopTime);
      final label = start ? l10n.payPunchIn : l10n.payPunchOut;
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: Key(start ? 'pay-starts' : 'pay-ends'),
                style: OutlinedButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => pickTime(own, shopTime, start),
                icon: Icon(
                  start ? SolarIconsOutline.login : SolarIconsOutline.logout,
                  size: 20,
                ),
                label: Text(
                  '$label: ${mine ?? (theirs == null ? l10n.attNotSet : l10n.payShopTime(theirs))}',
                  maxLines: 2,
                ),
              ),
            ),
            if (mine != null)
              IconButton(
                key: Key(start ? 'pay-starts-clear' : 'pay-ends-clear'),
                tooltip: l10n.payUseShopTime,
                icon: const Icon(SolarIconsOutline.restart),
                onPressed: () {
                  if (start) {
                    draft.startsAt = '';
                  } else {
                    draft.endsAt = '';
                  }
                  onChanged();
                },
              ),
          ],
        ),
      );
    }

    final shopHalf = shop.halfDayHours;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.payType, style: theme.textTheme.titleSmall),
        const SizedBox(height: 6),
        ChoiceRow<PayBasis>(
          key: const Key('salary-basis'),
          values: PayBasis.values,
          selected: draft.basis,
          labelOf: (b) => basisName(l10n, b),
          onPicked: (b) {
            draft.basis = b;
            onChanged();
          },
        ),
        const SizedBox(height: 4),
        Text(
          switch (draft.basis) {
            PayBasis.monthly => l10n.salBasisMonthlyHelp,
            PayBasis.daily => l10n.salBasisDailyHelp,
            PayBasis.hourly => l10n.salBasisHourlyHelp,
          },
          key: const Key('salary-basis-help'),
          style: small,
        ),
        const SizedBox(height: 12),
        BigBox(
          controller: draft.amount,
          child: TextField(
            key: const Key('salary-rate'),
            controller: draft.amount,
            keyboardType: moneyKeyboard,
            inputFormatters: moneyInput(),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              label: FieldLabel(switch (draft.basis) {
                PayBasis.monthly => l10n.payAmountMonthly,
                PayBasis.daily => l10n.payAmountDaily,
                PayBasis.hourly => l10n.payAmountHourly,
              }, required: amountRequired),
              prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              errorText: error,
              errorMaxLines: 3,
            ),
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(height: 16),
        HelpTitle(
          text: l10n.payWorkHoursTitle,
          style: theme.textTheme.titleSmall,
          help: l10n.payTimesHelp,
          size: 18,
          beside: true,
        ),
        timeRow(start: true, own: draft.startsAt, shopTime: shop.opensAt),
        timeRow(start: false, own: draft.endsAt, shopTime: shop.closesAt),
        const SizedBox(height: 16),
        HelpTitle(
          text: l10n.payHalfDay,
          style: theme.textTheme.titleSmall,
          help: l10n.payHalfDayHelp,
          size: 18,
          beside: true,
        ),
        const SizedBox(height: 6),
        ChoiceRow<num>(
          key: const Key('pay-halfday'),
          values: const [_halfDayShop, 0, 3, 4, 5, 6],
          selected: draft.halfDayHours ?? _halfDayShop,
          labelOf: (h) => h == _halfDayShop
              ? (shopHalf > 0
                    ? l10n.payHalfDayShopIs(l10n.attUnderHours(shopHalf))
                    : l10n.payHalfDayShop)
              : h == 0
              ? l10n.attOff2
              : l10n.attUnderHours(h),
          onPicked: (h) {
            draft.halfDayHours = h == _halfDayShop ? null : h;
            onChanged();
          },
        ),
        const SizedBox(height: 16),
        HelpAbove(
          title: l10n.salOvertimeRate,
          body: l10n.salOvertimeHelp,
          child: BigBox(
            controller: draft.overtime,
            child: TextField(
              key: const Key('salary-overtime'),
              controller: draft.overtime,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              decoration: InputDecoration(
                label: FieldLabel(l10n.salOvertimeRate),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              ),
              onChanged: (_) => onChanged(),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Set the pay" / "Pay and work hours" as a sheet of its own: the pay and
/// hours for [uid], starting from [current]. Returns what to save, or null
/// when the owner closed it.
Future<PayRate?> showPayTermsSheet(
  BuildContext context, {
  required String uid,
  required AttendanceRules shop,
  PayRate? current,
  String? title,
}) async {
  final draft = PayTermsDraft(current);
  String? err;
  final ok = await showInputSheet<bool>(
    context: context,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, set) => InputSheet(
        title: Text(title ?? sheet.l10n.salSetRate),
        help: sheet.l10n.salBasisHint,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PayTermsFields(
              draft: draft,
              shop: shop,
              error: err,
              onChanged: () => set(() => err = null),
            ),
          ],
        ),
        actions: [
          FilledButton(
            key: const Key('salary-rate-save'),
            onPressed: () {
              // Said, not refused in silence (sweep after report 2).
              final problem = payTermsError(sheet.l10n, draft, shop);
              if (problem != null) {
                set(() => err = problem);
                return;
              }
              Navigator.of(sheet).pop(true);
            },
            child: Text(sheet.l10n.save),
          ),
        ],
      ),
    ),
  );
  // Not disposed here: the sheet is still sliding away and drawing its
  // boxes (a disposed controller then throws). Left to the garbage
  // collector, as every other sheet in the app does.
  return ok == true ? draft.toRate(uid) : null;
}
