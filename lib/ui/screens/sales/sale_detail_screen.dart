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
import '../../../data/bill_repairs.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/service/service_order.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/ratings/rating.dart' show canRateSale;
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/sales/due_payments.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/sales/sale_item.dart';
import '../ratings/rating_button.dart';
import 'sale_form_sheet.dart';
import '../../../l10n/l10n.dart';
import 'bill_print.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/pay_fields.dart';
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

    final isAdmin = context.watch<AuthState>().isAdmin;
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
              // Paid by card: the charge on top, and what the card paid.
              if (sale.cardCharge > 0) ...{
                cardChargeWords(
                  context.l10n,
                  sale.cardKind,
                  sale.cardChargePct,
                ): '+ ${rupees(sale.cardCharge)}',
                context.l10n.toPayWithCard: rupees(
                  // Financed: only the down payment is the customer's.
                  (sale.isFinanced ? sale.amountPaid : totals.total) +
                      sale.cardCharge,
                ),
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
    // THE NEXT STEP: finish a draft; collect what is owed; otherwise print.
    // Shown to staff as well as the owner, and refused with a reason: "no way
    // to do this" and "you may not do this" are different answers to give
    // someone standing at a counter.
    final StepAction? main = sale.status == SaleStatus.draft
        ? StepAction(
            key: 'bill-finish',
            icon: SolarIconsOutline.pen,
            label: l10n.finishThisBill,
            onTap: () => openSaleSheet(context, existing: sale),
          )
        : sale.completed && sale.balanceDue > 0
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
          // A finished bill is cancelled by the owner only, like Collect
          // (flow review #1); a draft by anyone.
          if (sale.status != SaleStatus.cancelled &&
              (isAdmin || !sale.completed))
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
    final picked = await showInputSheet<MoneyTaken>(
      context: context,
      builder: (_) => _CollectDialog(owed: sale.balanceDue, settings: settings),
    );
    if (picked == null) {
      return;
    }
    final (:amount, :method, :cardKind, :cardChargePct) = picked;

    if (!context.mounted) return;
    final check = await guardSave(
      context,
      () => repo.collect(
        sale.id,
        amount,
        isAdmin: isAdmin,
        method: method,
        cardKind: cardKind,
        cardChargePct: cardChargePct,
      ),
    );
    if (check == null) {
      return;
    }
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          check.isAllowed
              ? check.remaining > 0
                    ? context.l10n.collectedStillOwed(
                        formatIndianNumber(amount),
                        formatIndianNumber(check.remaining),
                      )
                    : context.l10n.collectedSettled(formatIndianNumber(amount))
              : ruleText(context, check.message!),
        ),
      ),
    );
  }

  Future<void> _cancel(BuildContext context) async {
    final repo = context.read<SalesRepository>();
    ServiceRepository? repairs;
    try {
      repairs = context.read<ServiceRepository>();
    } on ProviderNotFoundException {
      repairs = null;
    }
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showInputSheet<(String, String, num?)>(
      context: context,
      builder: (_) => _CancelDialog(
        completed: sale.completed,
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
    final (reason, refundMethod, refundAmount) = picked;
    if (!context.mounted) return;
    if (!await guardRun(
      context,
      () => repo.cancelSale(
        sale.id,
        reason: reason,
        isAdmin: isAdmin,
        refundMethod: refundMethod,
        refundAmount: refundAmount,
      ),
    )) {
      return;
    }
    // Repairs handed back on this bill are open again, to go on a new one.
    // One that could not be is said, and tried again later (flow review 17).
    final notReopened =
        sale.completed && sale.repairLines.isNotEmpty && repairs != null
        ? await reopenRepairsOnBill(repairs, sale)
        : const <String>[];
    if (!context.mounted) return;
    if (notReopened.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.repairReopenLater(notReopened.join(', ')),
          ),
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

class _CollectDialog extends StatefulWidget {
  const _CollectDialog({required this.owed, this.settings});

  final num owed;

  /// For the card charge.
  final ShopSettings? settings;

  @override
  State<_CollectDialog> createState() => _CollectDialogState();
}

class _CollectDialogState extends State<_CollectDialog> {
  /// Empty: "All ₹X" under it fills the whole balance (owner, 2026-12-24).
  final _controller = TextEditingController();

  /// How it came in, so Reports can count it against the drawer or the bank.
  /// Nothing picked until tapped (owner, 2026-12-24).
  String? _method;
  String? _cardKind;

  /// Said in the sheet, with what was typed kept (FM #52).
  String? _error;
  String? _methodError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.collectFromCustomer),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmountWithAll(
          amount: widget.owed,
          controller: _controller,
          allKey: const Key('collect-fill'),
          onFilled: () => setState(() => _error = null),
          field: TextField(
          textInputAction: TextInputAction.next,
          key: const Key('collect-amount'),
          inputFormatters: moneyInput(),
          controller: _controller,
          keyboardType: moneyKeyboard,
          decoration: InputDecoration(
            labelText: context.l10n.amount,
            // Never more than is owed: the extra would be a credit nobody
            // recorded, which is what the wallet is for.
            helperText: context.l10n.owedPartPaymentsFine(
              formatIndianNumber(widget.owed),
            ),
            errorText: _error,
          ),
          onChanged: (_) {
            setState(() => _error = null);
          },
        ),
        ),
        ChoiceRow(
          values: const ['Cash', 'UPI', 'Card'],
          selected: _method,
          labelOf: (m) => shopValue(context, m),
          keyOf: (m) => Key('collect-method-$m'),
          onPicked: (m) => setState(() {
            _method = m;
            _methodError = null;
          }),
        ),
        PickError(_methodError),
        if (_method == 'Card')
          CardChargePicker(
            name: 'collect',
            settings: widget.settings,
            kind: _cardKind,
            amount: asAmount(_controller.text),
            onKind: (k) => setState(() {
              _cardKind = k;
              _methodError = null;
            }),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('collect-confirm'),
        onPressed: () {
          final amount = asAmount(_controller.text);
          final refusal = amount <= 0
              ? CollectionRefusal.notAnAmount
              : amount > widget.owed
              ? CollectionRefusal.overpayment
              : null;
          if (refusal != null) {
            setState(
              () => _error = ruleText(context, kCollectionMessages[refusal]!),
            );
            return;
          }
          final howPaid = howPaidError(
            context,
            method: _method,
            cardKind: _cardKind,
            settings: widget.settings,
          );
          if (howPaid != null) {
            setState(() => _methodError = howPaid);
            return;
          }
          Navigator.of(context)
              .pop(moneyTaken(amount, _method!, _cardKind, widget.settings));
        },
        child: Text(context.l10n.collect),
      ),
    ],
  );
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog({
    required this.completed,
    this.toRefund = 0,
    this.hasCustomer = false,
    this.movesStock = true,
    this.paidBy = 'Cash',
  });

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
  late String _method =
      const ['Cash', 'UPI', 'Card', 'Split'].contains(widget.paidBy)
      ? widget.paidBy
      : 'Cash';
  String? _error;
  String? _amountError;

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
        TextField(
          textInputAction: TextInputAction.next,
          key: const Key('cancel-reason'),
          controller: _controller,
          decoration: InputDecoration(
            label: FieldLabel(context.l10n.why, required: true),
            helperText: context.l10n.goesOnTheRecord,
            errorText: _error,
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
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
            onPicked: (m) => setState(() => _method = m),
          ),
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
          }
          Navigator.of(context).pop((
            _controller.text.trim(),
            _method,
            widget.toRefund > 0 ? _back : null,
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
          )
      else if (atCounterTotal > 0)
        LedgerEntry(
          what: l10n.ledgerAtCounter,
          amount: atCounterTotal,
          method: sale.paymentLabel,
          at: sale.completedAt,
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
      // Taken on the repair before the bill, on its own day.
      if (sale.repairAdvance > 0)
        LedgerEntry(
          what: l10n.repairAdvancePaid,
          amount: sale.repairAdvance,
        ),
      for (final c in sale.collections) ...[
        LedgerEntry(
          what: l10n.ledgerCollectedLater,
          amount: c.amount,
          method: c.method,
          at: c.at,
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
          child: MoneyLedger(
            title: l10n.ledgerPaid,
            entries: entries,
            totalLabel: l10n.ledgerPaidTotal,
            remainingLabel: l10n.ledgerStillToCollect,
            // A financed bill leaves nothing owed by the customer.
            remaining: sale.isFinanced || sale.cancelled ? 0 : sale.balanceDue,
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
          InkWell(
            key: const Key('sale-customer-open'),
            onTap: (sale.customerId ?? '').isEmpty
                ? null
                : () => openPage(context, '/customers/${sale.customerId}'),
            child: Text(
              // A walk-in sale has nobody on it (no name, no number).
              sale.noCustomer
                  ? l10n.billsWalkIn
                  : sale.customerName.isEmpty
                  ? l10n.noNameGiven
                  : sale.customerName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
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
