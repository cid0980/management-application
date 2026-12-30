import '../../widgets/field_help.dart';
import '../../widgets/margins.dart';
import '../../../domain/shops/permissions.dart';

import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import '../../widgets/card_charge_picker.dart';
import '../../widgets/card_charge_text.dart';
import '../../widgets/money_ledger.dart';

import '../../../l10n/value_labels.dart';

import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../app/nav.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/more_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/detail_layout.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../../data/bill_exchange.dart';
import '../../../data/bill_repairs.dart';
import '../../../data/customer_repository.dart';
import '../../../data/offline_write.dart' show refuseHalfSplitOffline;
import '../../../data/second_hand_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/service/service_order.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/inventory/second_hand_device.dart' show kExchangeWay;
import '../../../domain/ratings/rating.dart' show canRateSale;
import '../../../domain/sales/due_payments.dart';
import '../../../domain/sales/exchange.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/sales/sale_item.dart';
import '../ratings/rating_button.dart';
import 'sale_form_sheet.dart';
import '../../../l10n/l10n.dart';
import 'bill_print.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/money_sheet.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/pay_row.dart' show usualPayHere;
import '../../widgets/loading.dart';

/// ONE BILL
///
/// Two things happen from here, and both are rules rather than buttons:
///
/// - **collecting a balance is admin only.** A staff member sees what is owed
///   and cannot take it; the button says so rather than being absent, because
///   "there is no way to do this" and "you may not do this" are different
///   answers to give someone standing at a counter with a customer.
/// - **a financed bill shows no balance at all**, because the customer owes
///   nothing. What the financier owes the shop is a different ledger.
class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SalesRepository>();
    final sale = repo.byId(id);

    if (sale == null) {
      if (repo.loading) {
        return LoadingWords(first: context.l10n.loadingRecord, record: true);
      }
      // Older than the live list keeps: ask the server before saying it
      // is gone.
      return FetchingRecord(
        fetch: () => repo.fetchById(id),
        notFound: EmptyState(
          icon: SolarIconsOutline.magnifier,
          title: context.l10n.noSale(id),
        ),
      );
    }

    final isAdmin = context.watch<AuthState>().can(Perm.collectDue);
    final totals = sale.totals;

    return Scaffold(
      body: DetailList(
        gap: 8,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          _SaleHeader(sale: sale),
          const SizedBox(height: 4),
          ListSection(
            title: context.l10n.items,
            empty: context.l10n.nothingYet,
            children: [
              for (final item in sale.items)
                ListTile(
                  // To the product or the phone the line came from (S8).
                  onTap: _lineRoute(item) == null
                      ? null
                      : () => openPage(context, _lineRoute(item)!),
                  title: Text(item.description),
                  subtitle: Text(
                    [
                      '${rupees(item.unitPrice)} × ${item.effectiveQuantity}',
                      if (item.discount > 0) '− ${rupees(item.discount)}',
                      // The IMEI is on the invoice because a warranty claim
                      // is made against it.
                      if ((item.imei ?? '').isNotEmpty) 'IMEI ${item.imei}',
                    ].join(' · '),
                  ),
                  trailing: Text(
                    rupees(item.total),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          FoldRow(
            keyName: 'bill',
            title: context.l10n.bill,
            summary: sale.isFinanced
                ? context.l10n.financePays(sale.paymentMethod)
                : '${context.l10n.balance} ${rupees(sale.stillOwed)}',
            danger: !sale.isFinanced && sale.stillOwed > 0,
            child: FactBlock(context.l10n.bill, {
              context.l10n.gross: rupees(totals.gross),
              context.l10n.discount: rupees(totals.discount),
              context.l10n.total: rupees(totals.total),
              // The advance taken on a repair on this bill, paid before.
              if (sale.repairAdvance > 0)
                context.l10n.repairAdvancePaid:
                    '− ${rupees(sale.repairAdvance)}',
              // The old phone they gave, and what was left to pay.
              if (sale.exchange case final old?) ...{
                context.l10n.exchangeNamed(old.title): [
                  '− ${rupees(old.value)}',
                  if (sale.cancelled && old.onCancel == kExchangeReturned)
                    context.l10n.exchangeStateBack,
                ].join(' · '),
                if (sale.exchangeExtra > 0)
                  context.l10n.changeGiveBack: [
                    rupees(sale.exchangeExtra),
                    if (old.extraWay.isNotEmpty)
                      shopValue(context, old.extraWay),
                  ].join(' · ')
                else
                  context.l10n.exchangeCustomerPays: rupees(
                    roundMoney(
                      sale.total - sale.repairAdvance - sale.exchangePays,
                    ),
                  ),
              },
              // Paid by card: the charge on top, and what the card paid.
              if (sale.cardCharge > 0) ...{
                cardChargeWords(
                  context.l10n,
                  sale.cardKind,
                  sale.cardChargePct,
                ): '+ ${rupees(sale.cardCharge)}',
                // The card's part only, on a split or part-paid bill too
                // (R-98).
                context.l10n.onCardMachine: rupees(sale.onCardMachine),
              },
              if (sale.soldBy.isNotEmpty) context.l10n.takenBy: sale.soldBy,
              // Who gave a discount on the whole bill, and why (B8).
              if (sale.billDiscount > 0)
                context.l10n.billDiscountBy: [
                  '− ${rupees(sale.billDiscount)}',
                  if (sale.billDiscountReason.isNotEmpty)
                    sale.billDiscountReason,
                  if (sale.billDiscountBy.isNotEmpty) sale.billDiscountBy,
                ].join(' · '),
              // Financed sales show this plainly rather than a balance: the
              // customer owes nothing, and they must never reach Due Payments.
              // What the finance company pays, named (#33).
              if (sale.isFinanced && sale.total - sale.amountPaid > 0)
                context.l10n.financePays(sale.paymentMethod): rupees(
                  sale.total - sale.amountPaid,
                ),
              // The loan / application number, as on the printed bill (A6.4).
              if (sale.isFinanced && sale.financeRef.isNotEmpty)
                context.l10n.financeRefLabel: sale.financeRef,
              if (sale.isFinanced)
                context.l10n.customerOwes: context.l10n.nothingFinancedThrough(
                  sale.paymentMethod,
                )
              else
                context.l10n.balance: rupees(sale.stillOwed),
              // Cancelled: what went back, how, and when (#27).
              if (sale.cancelled && sale.refund != null)
                context.l10n.givenBackLabel: [
                  rupees(sale.refund!.amount),
                  sale.refund!.method == 'Wallet'
                      ? context.l10n.refundToWallet
                      : shopValue(context, sale.refund!.method),
                  if (sale.refund!.at != null) formatDayTime(sale.refund!.at!),
                ].join(' · '),
            }),
          ),
          // Every payment with what it was for, how, and the day.
          _BillPayments(sale: sale),
          if (sale.exchange case final old?)
            WideButton(
              key: const Key('bill-open-exchange'),
              icon: SolarIconsOutline.squareArrowRightUp,
              label: context.l10n.exchangeOpenPhone,
              onPressed: () =>
                  openPage(context, '/inventory/second-hand/${old.phoneId}'),
            ),
          if (sale.notes.isNotEmpty)
            FoldRow(
              keyName: 'notes',
              title: context.l10n.notes,
              summary: sale.notes.split('\n').first,
              child: FactBlock(context.l10n.notes, {'': sale.notes}),
            ),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: _Actions(sale: sale, isAdmin: isAdmin),
    );
  }
}

/// The page of the stock record a bill line came from, or null for a line
/// typed in by hand.
String? _lineRoute(SaleItem item) {
  final id = item.recordId ?? '';
  if (id.isEmpty) return null;
  return switch (item.source) {
    LineSource.product => '/products/$id',
    LineSource.secondHand => '/inventory/second-hand/$id',
    // The repair handed back on this bill.
    LineSource.repair => '/service/$id',
    LineSource.manual => null,
  };
}

class _Actions extends StatelessWidget {
  const _Actions({required this.sale, required this.isAdmin});

  final Sale sale;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    // Built afresh when the bill changes state (a draft finished in place):
    // otherwise Android kept the buttons' old places for screen readers and
    // switch access (report 3 #8).
    final l10n = context.l10n;
    // The same paper the "Bill done" sheet prints (bill_print.dart).
    void print() => printBill(context, sale);
    // THE NEXT STEP: finish a draft; collect what is owed (the owner);
    // otherwise print.
    final StepAction? main = sale.status == SaleStatus.draft
        ? StepAction(
            key: 'bill-finish',
            icon: SolarIconsOutline.pen,
            label: l10n.finishThisBill,
            onTap: () => openSaleSheet(context, existing: sale),
          )
        // Collect is the owner's (flow review 46): staff are not shown a
        // button that only says no, as on the repair page.
        : sale.completed && sale.balanceDue > 0 && isAdmin
        ? StepAction(
            key: 'bill-collect',
            icon: Icons.currency_rupee,
            label: l10n.collectAmount(formatIndianNumber(sale.balanceDue)),
            onTap: () => _collect(context),
            positive: true,
          )
        : sale.completed
        ? StepAction(
            key: 'bill-print',
            icon: SolarIconsOutline.printer,
            label: l10n.printInvoice,
            onTap: print,
          )
        : null;
    // Built afresh when the bill changes state (a draft finished in place):
    // otherwise Android kept the buttons' old places for screen readers and
    // switch access (report 3 #8).
    return KeyedSubtree(
      key: ValueKey('bill-actions-${sale.status.name}'),
      child: StepBar(
        key: const Key('bill-actions'),
        main: main,
        moreKey: const Key('bill-more'),
        moreTitle: l10n.moreBillTitle,
        more: [
          if (sale.completed && main?.key != 'bill-print')
            MoreAction(
              key: 'more-print-invoice',
              icon: SolarIconsOutline.printer,
              label: l10n.printInvoice,
              onTap: print,
            ),
          // A finished bill is cancelled only with its role switch; a draft
          // by anyone who makes bills.
          if (sale.status != SaleStatus.cancelled &&
              (!sale.completed || canDo(context, Perm.billCancel)))
            MoreAction(
              key: 'more-cancel-bill',
              icon: SolarIconsOutline.undoLeft,
              label: l10n.cancelThisBill,
              destructive: true,
              onTap: () => _cancel(context),
            ),
        ],
        // A finished bill: ask the customer for a rating, as on a repair.
        // A bill with a repair on it: the repair's one request, with the
        // repair's questions, rewarding the technician, the same as the
        // repair page's button (flow review #12). One visit, one rating.
        extra: [
          if (canRateSale(sale))
            if (_repairOnBill(context, sale) case final job?)
              RatingButton(order: job)
            else
              RatingButton.sale(sale: sale),
        ],
      ),
    );
  }

  Future<void> _collect(BuildContext context) async {
    final repo = context.read<SalesRepository>();
    final messenger = ScaffoldMessenger.of(context);

    if (!isAdmin) {
      // Checked here as well as in `canCollect`, so the message arrives
      // without a dialog that leads nowhere.
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ruleText(context, kCollectionMessages[CollectionRefusal.notAdmin]!),
          ),
        ),
      );
      return;
    }

    final settings = shopSettingsOf(context);
    final owed = sale.balanceDue;
    final picked = await showInputSheet<List<MoneyTaken>>(
      context: context,
      askBeforeClose: true,
      builder: (sheet) => MoneySheet(
        name: 'collect',
        title: sheet.l10n.collectFromCustomer,
        owed: owed,
        amountLabel: sheet.l10n.amount,
        // Never more than is owed: the extra would be a credit nobody
        // recorded, which is what the wallet is for.
        amountHelper: sheet.l10n.owedPartPaymentsFine(formatIndianNumber(owed)),
        check: (amount) {
          final refusal = amount <= 0
              ? CollectionRefusal.notAnAmount
              : amount > owed
              ? CollectionRefusal.overpayment
              : null;
          return refusal == null
              ? null
              : ruleText(sheet, kCollectionMessages[refusal]!);
        },
        confirm: sheet.l10n.collect,
        cancel: true,
        settings: settings,
      ),
    );
    if (picked == null || picked.isEmpty) {
      return;
    }

    if (!context.mounted) return;
    // One payment, or the cash part and then the UPI part of a split, each
    // its own collection on the bill (change A). If a part is refused, what
    // went through before it is said, so nobody takes it twice.
    num collected = 0;
    num? remaining;
    String? refused;
    await guardSave<bool>(context, () async {
      refuseHalfSplitOffline([for (final p in picked) p.amount], owed);
      for (final part in picked) {
        final check = await repo.collect(
          sale.id,
          part.amount,
          isAdmin: isAdmin,
          method: part.method,
          cardKind: part.cardKind,
          cardChargePct: part.cardChargePct,
          note: part.note,
        );
        if (!check.isAllowed) {
          refused = check.message;
          return false;
        }
        collected = roundMoney(collected + part.amount);
        remaining = check.remaining;
      }
      return true;
    });
    if (!context.mounted) return;
    final left = remaining ?? 0;
    final String said;
    if (collected > 0) {
      said = left > 0
          ? context.l10n.collectedStillOwed(
              formatIndianNumber(collected),
              formatIndianNumber(left),
            )
          : context.l10n.collectedSettled(formatIndianNumber(collected));
    } else if (refused != null) {
      said = ruleText(context, refused!);
    } else {
      // Nothing went through; the save guard has said why.
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(said)));
  }

  Future<void> _cancel(BuildContext context) async {
    final repo = context.read<SalesRepository>();
    ServiceRepository? repairs;
    try {
      repairs = context.read<ServiceRepository>();
    } on ProviderNotFoundException {
      repairs = null;
    }
    SecondHandRepository? stock;
    CustomerRepository? customers;
    try {
      stock = context.read<SecondHandRepository>();
      customers = context.read<CustomerRepository>();
    } on ProviderNotFoundException {
      // A test that pumps the page alone.
    }
    final messenger = ScaffoldMessenger.of(context);
    final old = sale.completed ? sale.exchange : null;
    final picked = await showInputSheet<(String, String, num?, String)>(
      context: context,
      builder: (_) => _CancelDialog(
        completed: sale.completed,
        exchange: old,
        exchangeExtra: old == null ? 0 : sale.exchangeExtra,
        exchangePays: old == null ? 0 : sale.exchangePays,
        // Sold on since, it cannot go back.
        oldPhoneHere:
            old != null && !(stock?.byId(old.phoneId)?.isSold ?? true),
        // What was paid at the counter has to go back somehow: asked.
        // The card charge too, when Settings says it goes back.
        toRefund: !sale.completed
            ? 0
            : sale.allCardCharge > 0 &&
                  !context.read<SettingsRepository>().settings.cardChargeRefund
            ? sale.counterPaid
            : sale.paidAtCounterAll,
        // Back the way it came in, until somebody picks otherwise (#26).
        // A finance or credit bill's own method is not how money moved: its
        // one payment's method is (report 2 #11).
        paidBy: switch (sale.paidBy?.keys
            .where((k) => sale.paidBy![k]! > 0)
            .toList()) {
          final keys? when keys.length > 1 => 'Split',
          final keys? when keys.length == 1 => keys.first,
          _ => sale.paymentMethod,
        },
        hasCustomer: sale.customerId != null,
        movesStock: sale.stockLines.isNotEmpty,
      ),
    );
    if (picked == null) {
      return;
    }
    final (reason, refundMethod, refundAmount, oldPhone) = picked;
    if (!context.mounted) return;
    if (!await guardRun(
      context,
      () => repo.cancelSale(
        sale.id,
        reason: reason,
        isAdmin: context.read<AuthState>().can(Perm.billCancel),
        refundMethod: refundMethod,
        refundAmount: refundAmount,
        oldPhone: oldPhone,
      ),
    )) {
      return;
    }
    // The old phone is owed for again, or back with the customer. One that
    // could not be written is done by the waiting-bills step.
    num walletShort = 0;
    if (old != null && stock != null && customers != null) {
      try {
        walletShort = await settleExchange(
          stock,
          customers,
          repo.byId(sale.id) ?? sale,
        );
      } catch (_) {
        // Tried again later.
      }
    }
    // Repairs handed back on this bill are open again, to go on a new one.
    // One that could not be is said, and tried again later (flow review 17).
    final notReopened =
        sale.completed && sale.repairLines.isNotEmpty && repairs != null
        ? await reopenRepairsOnBill(repairs, sale)
        : const <String>[];
    if (!context.mounted) return;
    if (walletShort > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.l10n.exchangeWalletShort(rupees(walletShort))),
        ),
      );
      return;
    }
    if (notReopened.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.l10n.repairReopenLater(notReopened.join(', '))),
        ),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          !sale.completed
              ? context.l10n.draftCancelled
              // Says what actually happened: no handset, no shelf.
              : sale.stockLines.isNotEmpty
              ? context.l10n.cancelledHandsetsBack
              : context.l10n.billCancelledDone,
        ),
      ),
    );
  }
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog({
    required this.completed,
    this.toRefund = 0,
    this.hasCustomer = false,
    this.movesStock = true,
    this.paidBy = 'Cash',
    this.exchange,
    this.exchangeExtra = 0,
    this.exchangePays = 0,
    this.oldPhoneHere = false,
  });

  /// The old phone given on this bill: it goes back, or the shop keeps it.
  final ExchangePhone? exchange;

  /// What was given to the customer above the bill, and what the phone paid.
  final num exchangeExtra;
  final num exchangePays;

  /// Still in the shop, so it can go back.
  final bool oldPhoneHere;

  /// How the bill was paid: where the refund starts.
  final String paidBy;

  final bool completed;

  /// Paid at the counter: has to be given back, and how is asked.
  final num toRefund;
  final bool hasCustomer;

  /// Whether anything goes back on the shelf.
  final bool movesStock;

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _controller = TextEditingController();
  // What goes back, typed or "All ₹X" tapped: the shop may keep some (a
  // returned phone with a scratch, a missing box). Never filled in for them
  // (flow review 24).
  final _amount = TextEditingController();

  /// How the bill was paid, else the shop's usual way to pay (owner,
  /// 2026-12-29), else nothing: tapped (owner, 2026-12-30).
  late String? _method =
      const ['Cash', 'UPI', 'Card', 'Split'].contains(widget.paidBy)
      ? widget.paidBy
      : usualPayHere(context)?.method;
  String? _methodError;
  String? _error;
  String? _amountError;

  /// What happens to the old phone: tapped, unless it is sold on already.
  late String? _oldPhone = widget.exchange != null && !widget.oldPhoneHere
      ? kExchangeKept
      : null;
  bool _oldPhoneMissing = false;

  @override
  void dispose() {
    _controller.dispose();
    _amount.dispose();
    super.dispose();
  }

  num get _back => asAmount(_amount.text);

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.cancelThisBill),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          !widget.completed
              ? context.l10n.nothingToPutBack
              // The record is kept: a bill that was given to a customer and
              // then deleted is how a till comes up short with nothing to
              // explain it.
              : widget.movesStock
              ? context.l10n.handsetsGoBack
              : context.l10n.billCancelKept,
        ),
        const SizedBox(height: 12),
        HelpAbove(
          title: context.l10n.why,
          body: context.l10n.goesOnTheRecord,
          child: TextField(
            textInputAction: TextInputAction.next,
            key: const Key('cancel-reason'),
            controller: _controller,
            decoration: InputDecoration(
              label: FieldLabel(context.l10n.why, required: true),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ),
        // The usual reasons, one tap each.
        PickRow(
          keyPrefix: 'cancel-reason',
          typed: _controller.text,
          values: [
            context.l10n.reasonReturned,
            context.l10n.reasonWrongItem,
            context.l10n.reasonBillMistake,
          ],
          onPicked: (v) => setState(() {
            _controller.text = v;
            _error = null;
          }),
        ),
        if (widget.exchange case final old?) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.exchangeOldPhone(old.title),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          ChoiceRow<String>(
            key: const Key('cancel-exchange'),
            values: [if (widget.oldPhoneHere) kExchangeReturned, kExchangeKept],
            selected: _oldPhone,
            labelOf: (v) => v == kExchangeReturned
                ? context.l10n.exchangeGiveBack
                : context.l10n.exchangeKeep,
            keyOf: (v) => Key('cancel-exchange-$v'),
            onPicked: (v) => setState(() {
              _oldPhone = v;
              _oldPhoneMissing = false;
            }),
          ),
          if (_oldPhone == kExchangeKept && widget.exchangePays > 0)
            Text(context.l10n.exchangeKeepOwes(rupees(widget.exchangePays)))
          else if (_oldPhone == kExchangeReturned && widget.exchangeExtra > 0)
            Text(context.l10n.exchangeBackTakes(rupees(widget.exchangeExtra))),
          if (_oldPhoneMissing)
            Text(
              context.l10n.exchangePickCancel,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
        if (widget.toRefund > 0) ...[
          const SizedBox(height: 8),
          AmountWithAll(
            amount: widget.toRefund,
            controller: _amount,
            allKey: const Key('cancel-refund-all'),
            onFilled: () => setState(() => _amountError = null),
            field: TextField(
              key: const Key('cancel-refund-amount'),
              controller: _amount,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              onChanged: (_) => setState(() => _amountError = null),
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.refundGivenBack, required: true),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                errorText: _amountError,
                // Said once something is typed: an empty box keeps nothing.
                helperText:
                    _amount.text.trim().isNotEmpty && _back < widget.toRefund
                    ? context.l10n.refundShopKeeps(
                        rupees(widget.toRefund - _back),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.refundHow(rupees(widget.toRefund)),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          ChoiceRow<String>(
            key: const Key('cancel-refund'),
            values: [
              if (widget.paidBy == 'Split') 'Split',
              'Cash',
              'UPI',
              'Card',
              if (widget.hasCustomer) 'Wallet',
            ],
            selected: _method,
            labelOf: (m) => switch (m) {
              'Wallet' => context.l10n.refundToWallet,
              'Split' => context.l10n.refundSameWays,
              _ => m,
            },
            keyOf: (m) => Key('refund-$m'),
            onPicked: (m) => setState(() {
              _method = m;
              _methodError = null;
            }),
          ),
          PickError(_methodError),
        ],
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.keepIt),
      ),
      FilledButton(
        key: const Key('cancel-confirm'),
        onPressed: () {
          // A completed bill is not cancelled with one tap and no reason;
          // the sheet stays open with what was typed.
          if (_controller.text.trim().isEmpty) {
            setState(() => _error = context.l10n.cancelNeedReason);
            return;
          }
          if (widget.exchange != null && _oldPhone == null) {
            setState(() => _oldPhoneMissing = true);
            return;
          }
          if (widget.toRefund > 0) {
            if (_amount.text.trim().isEmpty) {
              setState(() => _amountError = context.l10n.refundNeedAmount);
              return;
            }
            if (_back > widget.toRefund) {
              setState(
                () => _amountError = context.l10n.refundTooMuch(
                  rupees(widget.toRefund),
                ),
              );
              return;
            }
            // Nothing given back needs no way.
            if (_method == null && _back > 0) {
              setState(() => _methodError = context.l10n.pickHowBack);
              return;
            }
          }
          Navigator.of(context).pop((
            _controller.text.trim(),
            // None picked only when nothing is given back.
            _method ?? 'Cash',
            widget.toRefund > 0 ? _back : null,
            _oldPhone ?? kExchangeKept,
          ));
        },
        child: Text(context.l10n.cancelTheBill),
      ),
    ],
  );
}

/// THE BILL'S PAYMENTS, ENTRY BY ENTRY
///
/// What was paid at the counter (each way it was split), from the wallet,
/// collected later (each with its day), what went back; what is still owed.
/// The same ledger as on a repair and on a bought phone.
class _BillPayments extends StatelessWidget {
  const _BillPayments({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The counter money at the bill: not the wallet (its own line below)
    // and not what was collected later (S6).
    final atCounter = sale.counterPaid - sale.collectedLater;
    final atCounterTotal = atCounter < 0 ? 0 : atCounter;
    final split = sale.paidBy ?? const <String, num>{};
    final splitSum = split.values.fold<num>(0, (t, v) => t + v);
    final entries = <LedgerEntry>[
      // Each way it was split, or the whole of it under the bill's method.
      if (split.isNotEmpty && (splitSum - atCounterTotal).abs() < 0.01)
        for (final e in split.entries)
          LedgerEntry(
            what: l10n.ledgerAtCounter,
            amount: e.value,
            method: e.key,
            at: sale.completedAt,
            note: sale.paymentNote,
          )
      else if (atCounterTotal > 0)
        LedgerEntry(
          what: l10n.ledgerAtCounter,
          amount: atCounterTotal,
          method: sale.paymentLabel,
          at: sale.completedAt,
          note: sale.paymentNote,
        ),
      // The card charge the customer paid on top: real money taken, so the
      // list adds up to what the card machine took.
      if (sale.cardCharge > 0)
        LedgerEntry(
          what: cardChargeWords(l10n, sale.cardKind, sale.cardChargePct),
          amount: sale.cardCharge,
          method: 'Card',
          at: sale.completedAt,
        ),
      if (sale.walletUsed > 0)
        LedgerEntry(
          what: l10n.fromTheWallet,
          amount: sale.walletUsed,
          at: sale.completedAt,
        ),
      // The old phone, for what it paid of the bill.
      if (sale.exchangePays > 0)
        LedgerEntry(
          what: l10n.exchangePaidPart,
          amount: sale.exchangePays,
          method: kExchangeWay,
          at: sale.completedAt,
        ),
      // Taken on the repair before the bill, on its own day.
      if (sale.repairAdvance > 0)
        LedgerEntry(what: l10n.repairAdvancePaid, amount: sale.repairAdvance),
      for (final c in sale.collections) ...[
        LedgerEntry(
          what: l10n.ledgerCollectedLater,
          amount: c.amount,
          method: c.method,
          at: c.at,
          note: c.note,
        ),
        if (c.charge != 0)
          LedgerEntry(
            what: cardChargeWords(l10n, c.cardKind, c.cardChargePct),
            amount: c.charge,
            method: c.method,
            at: c.at,
          ),
      ],
      if (sale.cancelled && sale.refund != null)
        LedgerEntry(
          what: l10n.ledgerRefund,
          amount: -sale.refund!.amount,
          method: sale.refund!.method == 'Wallet'
              ? l10n.refundToWallet
              : sale.refund!.method,
          at: sale.refund!.at,
        ),
    ];
    return Padding(
      padding: EdgeInsets.zero,
      child: Card(
        key: const Key('bill-payments'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MoneyLedger(
                title: l10n.ledgerPaid,
                entries: entries,
                totalLabel: l10n.ledgerPaidTotal,
                remainingLabel: l10n.ledgerStillToCollect,
                // A financed bill leaves nothing owed by the customer.
                remaining: sale.isFinanced || sale.cancelled
                    ? 0
                    : sale.balanceDue,
              ),
              // Nothing was taken at the counter (all by finance, all left
              // due): the payment note has no line of its own above.
              if (sale.paymentNote.isNotEmpty &&
                  !entries.any((e) => e.note == sale.paymentNote))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${l10n.payNote}: ${sale.paymentNote}',
                    key: const Key('bill-pay-note'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              if (sale.financeReceivedNote.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${sale.paymentMethod} · ${l10n.financeReceived}: '
                    '${sale.financeReceivedNote}',
                    key: const Key('bill-finance-note'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The top of a bill: its number and state, the total and what is still
/// owed, and the customer with Call and WhatsApp.
class _SaleHeader extends StatelessWidget {
  const _SaleHeader({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final c = context.shopColors;
    final (String status, Color fg, Color soft) = switch (sale.status) {
      SaleStatus.draft => (l10n.draftNothingOffShelf, c.wait, c.waitSoft),
      SaleStatus.completed => (l10n.completedStatus, c.good, c.goodSoft),
      SaleStatus.cancelled => (l10n.cancelledStatus, c.done, c.doneSoft),
    };
    // Layout B, as on the handset page (owner, 2026-12-13): a bill has no
    // photo, so its summary stands over a short panel.
    return DetailHero(
      icon: SolarIconsOutline.billList,
      height: 150,
      summaryKey: const Key('sale-summary'),
      summary: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (sale.invoiceNumber.isNotEmpty)
                Text(
                  sale.invoiceNumber,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              StatusPill(status, color: fg, soft: soft),
              if (sale.pendingCompletion)
                StatusPill(
                  l10n.pendingInternet,
                  color: c.wait,
                  soft: c.waitSoft,
                  icon: SolarIconsOutline.cloudCross,
                ),
              if (sale.autoCompleteProblem.isNotEmpty &&
                  sale.status == SaleStatus.draft)
                StatusPill(
                  l10n.billNotFinishedPill,
                  color: c.stop,
                  soft: c.stopSoft,
                  icon: SolarIconsOutline.dangerTriangle,
                ),
              if (sale.paymentMethod.isNotEmpty)
                StatusPill(
                  shopValue(context, sale.paymentLabel),
                  color: GreenWhite.greenInk,
                  soft: GreenWhite.soft,
                ),
            ],
          ),
          // Why it could not finish by itself, in plain words (B-12).
          if (sale.autoCompleteProblem.isNotEmpty &&
              sale.status == SaleStatus.draft) ...[
            const SizedBox(height: 8),
            Text(
              l10n.billNotFinishedWhy(
                ruleText(context, sale.autoCompleteProblem),
              ),
              key: const Key('sale-not-finished-why'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: c.stop,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          SummaryTitle(sale.headline),
          const SizedBox(height: 6),
          SummaryAmount(rupees(sale.total)),
          if (!sale.isFinanced && sale.stillOwed > 0)
            Text(
              l10n.homeAmountDue(rupees(sale.stillOwed)),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: c.stop,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          // To the customer's page when the bill is linked to one (S8).
          TapPill(
            key: const Key('sale-customer-open'),
            onTap: (sale.customerId ?? '').isEmpty
                ? null
                : () => openPage(context, '/customers/${sale.customerId}'),
            // A walk-in sale has nobody on it (no name, no number).
            label: sale.noCustomer
                ? l10n.billsWalkIn
                : sale.customerName.isEmpty
                ? l10n.noNameGiven
                : sale.customerName,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (sale.customerPhone.isNotEmpty) ...[
            Text(
              formatPhone(sale.customerPhone),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            if (sale.customerAddress.isNotEmpty)
              Text(
                sale.customerAddress,
                key: const Key('sale-customer-address'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            const SizedBox(height: 10),
            ContactButtons(
              phone: sale.customerPhone,
              message: l10n.waHello(sale.customerName, shopNameOf(context)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The first repair handed back on [sale], when this phone has it.
ServiceOrder? _repairOnBill(BuildContext context, Sale sale) {
  if (sale.repairLines.isEmpty) return null;
  try {
    final repo = context.read<ServiceRepository>();
    for (final l in sale.repairLines) {
      final job = repo.byId(l.recordId ?? '');
      if (job != null && job.closed) return job;
    }
  } on ProviderNotFoundException {
    return null;
  }
  return null;
}
