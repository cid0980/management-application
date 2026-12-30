import '../../../domain/shops/permissions.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/expense_repository.dart';
import '../../../data/offline_write.dart' show NeedsInternet;
import '../../../data/rating_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/ratings/rating_rewards.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart' show ruleTextIn;
import '../../../l10n/value_labels.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/pay_note.dart';
import '../../widgets/card_charge_picker.dart' show howPaidError;
import '../../widgets/pay_row.dart' show usualPayHere;
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';

/// What a staff member earned, was paid and is still owed, said as a
/// sentence: "Earned ₹120 from ratings. ₹50 paid, so ₹70 is still to give."
String rewardSentence(
  AppLocalizations l10n,
  RewardWallet w, {
  bool known = true,
}) => !known
    ? l10n.rewardSumsUnknown(rupees(w.earned))
    : w.due > 0
    ? l10n.rewardSums(rupees(w.earned), rupees(w.paid), rupees(w.due))
    : l10n.rewardSumsAllPaid(rupees(w.earned));

/// PAY A STAFF MEMBER THEIR RATING REWARD (owner only)
///
/// What they earned, what was paid and what is due, then an amount (the
/// whole due to start with), how it is paid, and Pay. The payout is also a
/// "Staff reward" expense, so it shows once in Money out and Reports.
/// Payments made before are listed under it, each with Undo, which takes
/// back the payment and its expense together.
Future<void> showRewardPaySheet(
  BuildContext context, {
  required RewardWallet wallet,
  required String name,
}) async {
  final repo = context.read<RatingRepository>();
  final expenses = context.read<ExpenseRepository>();
  final auth = context.read<AuthState>();
  final actor = ExpenseActor(
    uid: auth.user?.uid ?? '',
    isAdmin: auth.can(Perm.ratings),
    name: auth.user?.label ?? '',
  );
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  // Empty, with "All ₹X" under it, and nothing picked (owner, 2026-12-24),
  // but the way starts on the shop's usual way to pay (owner, 2026-12-29).
  final amount = TextEditingController();
  final note = TextEditingController();
  String? method = usualPayHere(context, ways: kExpenseMethods)?.method;
  String? err;
  String? methodErr;
  final paid = payoutsTo(wallet.key, repo.payouts);
  final result = await showInputSheet<Object>(
    context: context,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, set) => InputSheet(
        title: Text(sheet.l10n.rewardPayTitle(name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              rewardSentence(sheet.l10n, wallet),
              key: const Key('reward-sheet-sums'),
            ),
            const SizedBox(height: 12),
            if (wallet.due > 0) ...[
              AmountWithAll(
                amount: wallet.due,
                controller: amount,
                allKey: const Key('reward-fill'),
                onFilled: () => set(() => err = null),
                field: BigBox(
                  controller: amount,
                  child: TextField(
                    key: const Key('reward-amount'),
                    controller: amount,
                    keyboardType: moneyKeyboard,
                    inputFormatters: moneyInput(),
                    decoration: InputDecoration(
                      label: FieldLabel(sheet.l10n.amount, required: true),
                      prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                      errorText: err,
                    ),
                    onChanged: (_) => set(() => err = null),
                  ),
                ),
              ),
              ChoiceRow<String>(
                values: kExpenseMethods,
                selected: method,
                labelOf: (m) => shopValue(sheet, m),
                keyOf: (m) => Key('reward-method-$m'),
                onPicked: (m) => set(() {
                  method = m;
                  methodErr = null;
                }),
              ),
              PickError(methodErr),
              if (method != null) PayNoteBox(name: 'reward', controller: note),
            ] else
              Text(sheet.l10n.rewardNothingDue),
            if (paid.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                sheet.l10n.rewardPaidBefore,
                style: Theme.of(sheet).textTheme.titleSmall,
              ),
              for (final p in paid)
                ListTile(
                  key: Key('reward-payout-${p.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(SolarIconsOutline.banknote),
                  title: Text(rupees(p.amount)),
                  subtitle: Text(
                    '${formatDay(p.at)} · ${shopValue(sheet, p.method)}'
                    '${p.note.isEmpty ? '' : '\n${p.note}'}',
                  ),
                  trailing: TextButton(
                    key: Key('reward-undo-${p.id}'),
                    onPressed: () => Navigator.of(sheet).pop(p),
                    child: Text(sheet.l10n.rewardUndo),
                  ),
                ),
            ],
          ],
        ),
        actions: [
          if (wallet.due > 0)
            FilledButton(
              key: const Key('reward-pay'),
              onPressed: () {
                final a = asAmount(amount.text);
                final block = payoutBlock(a, wallet);
                if (block != null) {
                  set(
                    () => err = block == PayoutBlock.noAmount
                        ? sheet.l10n.amountNeeded
                        : sheet.l10n.rewardMoreThanDue(rupees(wallet.due)),
                  );
                  return;
                }
                final howPaid = howPaidError(sheet, method: method);
                if (howPaid != null) {
                  set(() => methodErr = howPaid);
                  return;
                }
                Navigator.of(sheet).pop(true);
              },
              child: Text(sheet.l10n.rewardPay),
            ),
        ],
      ),
    ),
  );
  if (result is RewardPayout) {
    if (!context.mounted) return;
    final sure = await confirmSheet(
      context,
      title: l10n.rewardUndoQuestion(rupees(result.amount)),
      body: l10n.rewardUndoBody,
      yes: l10n.rewardUndo,
      no: l10n.keep,
      yesKey: const Key('reward-undo-yes'),
    );
    if (!sure) return;
    try {
      await repo.undoPayout(result, expenses: expenses, actor: actor);
      messenger.showSnackBar(SnackBar(content: Text(l10n.rewardUndone)));
    } on NeedsInternet catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, e.message))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.rewardNotUndone)));
    }
    return;
  }
  if (result != true) return;
  try {
    await repo.payReward(
      RewardPayout(
        id: '',
        staffKey: wallet.key,
        staffName: name,
        amount: asAmount(amount.text),
        at: DateTime.now(),
        method: method!,
        by: actor.name,
        note: note.text.trim(),
      ),
      earned: wallet.earned,
      expenses: expenses,
      actor: actor,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.rewardPaidSaved(rupees(asAmount(amount.text)), name),
        ),
      ),
    );
  } on NeedsInternet catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ruleTextIn(lang, e.message))),
    );
  } on RewardMoreThanDue catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.rewardMoreThanDue(rupees(e.due)))),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.rewardNotPaid)));
  }
}
