import '../../../domain/shops/permissions.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/pay_fields.dart';
import '../../widgets/pay_row.dart';

import 'package:go_router/go_router.dart';

import '../../widgets/remove_record.dart';
import '../../widgets/more_sheet.dart';
import '../sales/sale_form_sheet.dart' show openSaleSheet;
import '../sales/collect_dues.dart' show collectOldestFirst;
import '../service/service_form_sheet.dart' show openServiceSheet;
import '../enquiries/enquiry_form_sheet.dart' show openEnquirySheet;
import '../../../domain/labels/intake_prefill.dart';
import '../../../l10n/value_labels.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../widgets/record_refs.dart';

import '../../../app/nav.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../data/live_window.dart' show mergedById;
import '../../../domain/customers/id_proof.dart'
    show idDetailFacts, joinIdProof;

import '../../../data/customer_repository.dart';
import '../../../data/expense_repository.dart';
import '../../../domain/expenses/expense.dart';
import '../../../app/auth_state.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/empty_state.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/customers/customer_history.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/dates.dart';
import '../../../l10n/display_labels.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/customers/wallet.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/stock_list.dart';
import '../../../domain/enquiries/enquiry.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/rule_messages.dart';
import 'customer_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/detail_layout.dart';
import '../../widgets/margins.dart';
import '../../widgets/page_buttons.dart';
import '../second_hand/pay_seller.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/loading.dart';

/// ONE CUSTOMER, AND EVERYTHING THE SHOP HAS DONE WITH THEM
///
/// The history is the point of the page. It is assembled from the other areas
/// by this person's number rather than by a stored list of ids, because the
/// number is the identity and a stored list goes stale the moment a record is
/// edited.
///
/// The wallet sits here too, and its moves go through the repository, which
/// does the read-check-write as one step. The page cannot write a balance.
class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<CustomerRepository>();
    final customer = repo.byId(id);

    if (customer == null) {
      if (repo.loading) {
        return LoadingWords(first: context.l10n.loadingRecord, record: true);
      }
      return EmptyState(
        icon: SolarIconsOutline.magnifier,
        title: context.l10n.noCustomer(id),
      );
    }

    final history = repo.walletHistory(id);
    final ledger = balanceFromHistory(history);

    // Their repairs, bills and enquiries, read once for the whole page: what
    // they owe sits near the top, the lists further down.
    return _CustomerRecords(
      customer: customer,
      builder: (context, records) => _page(
        context,
        repo: repo,
        customer: customer,
        history: history,
        ledger: ledger,
        records: records,
      ),
    );
  }

  Widget _page(
    BuildContext context, {
    required CustomerRepository repo,
    required Customer customer,
    required List<WalletMove> history,
    required num ledger,
    required _Records records,
  }) {
    final owed = records.history.totalOwed;
    return Scaffold(
      body: DetailList(
        padding: const EdgeInsets.all(16),
        children: [
          // Layout B, as on the handset page (owner, 2026-12-13): a person
          // has no photo, so their initials on top and the summary over
          // the panel's edge; the wallet open, the rest folded.
          DetailHero(
            initials: customer.name.trim().isEmpty ? null : customer.initials,
            icon: SolarIconsOutline.user,
            summaryKey: const Key('customer-summary'),
            summary: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryTitle(
                  customer.name.isEmpty
                      ? context.l10n.noNameGiven
                      : customer.name,
                ),
                if (customer.hidden)
                  Text(
                    context.l10n.recHiddenPill,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
              ],
            ),
          ),
          PersonCard(
            role: '',
            name: '',
            phone: customer.phone,
            message: context.l10n.waHello(customer.name, shopNameOf(context)),
          ),
          // What they still owe on bills and handed-back repairs (C5).
          if (owed > 0)
            Card(
              key: const Key('customer-owed'),
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.customerOwesTotal(rupees(owed)),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                      ),
                    ),
                    // One amount for all of it, oldest bills and repairs
                    // first. The owner's only, as on each bill and repair:
                    // staff see what is owed with no button that says no
                    // (flow review 46).
                    if (canDo(context, Perm.collectDue, listen: false)) ...[
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        key: const Key('customer-collect'),
                        onPressed: () => collectOldestFirst(
                          context,
                          bills: records.history.bills,
                          repairs: records.history.repairs,
                        ),
                        icon: const Icon(Icons.currency_rupee),
                        label: Text(context.l10n.collect),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          _Wallet(customer: customer, history: history, ledger: ledger),
          if (customer.altPhone.isNotEmpty ||
              customer.email.isNotEmpty ||
              customer.address.isNotEmpty ||
              customer.idNumber.isNotEmpty ||
              customer.idType.isNotEmpty ||
              customer.notes.isNotEmpty)
            FoldRow(
              keyName: 'details',
              icon: SolarIconsOutline.user,
              title: context.l10n.details,
              summary: [
                customer.address,
                customer.email,
                formatPhone(customer.altPhone),
              ].firstWhere((v) => v.trim().isNotEmpty, orElse: () => ''),
              child: FactBlock(context.l10n.details, {
                if (customer.altPhone.isNotEmpty)
                  context.l10n.secondNumber: formatPhone(customer.altPhone),
                if (customer.email.isNotEmpty)
                  context.l10n.email: customer.email,
                if (customer.address.isNotEmpty)
                  context.l10n.address: customer.address,
                if (customer.idNumber.isNotEmpty || customer.idType.isNotEmpty)
                  context.l10n.idProof: joinIdProof(
                    customer.idType,
                    customer.idNumber,
                  ),
                if (customer.notes.isNotEmpty)
                  context.l10n.notes: customer.notes,
              }),
            ),
          if (customer.idDetails.isNotEmpty)
            FoldRow(
              keyName: 'id',
              icon: SolarIconsOutline.card,
              title: context.l10n.idDetailsTitle,
              summary: customer.idDetails.split('\n').first,
              child: FactBlock(
                context.l10n.idDetailsTitle,
                idDetailFacts(customer.idDetails, context.l10n.idDetailsTitle),
              ),
            ),
          _SoldToShop(customer: customer),
          // Repairs, bills and enquiries, matched by id or by number — see
          // customer_history.dart.
          _History(records: records),
        ],
      ),
      bottomNavigationBar: StepBar(
        key: const Key('customer-actions'),
        moreKey: const Key('customer-more'),
        moreTitle: context.l10n.moreCustomerTitle,
        // The usual reason to open a customer: sell them something.
        main: StepAction(
          key: 'customer-new-bill',
          icon: SolarIconsOutline.billList,
          label: context.l10n.makeABill,
          onTap: () => openSaleSheet(
            context,
            initialPhone: customer.phone,
            initialName: customer.name,
          ),
        ),
        more: [
          // A repair or an enquiry for this person, filled with them.
          MoreAction(
            key: 'customer-new-repair',
            icon: SolarIconsOutline.sledgehammer,
            label: context.l10n.homeNewRepair,
            onTap: () => openServiceSheet(
              context,
              prefill: IntakePrefill(
                customerPhone: customer.phone,
                customerName: customer.name,
              ),
            ),
          ),
          MoreAction(
            key: 'customer-new-enquiry',
            icon: SolarIconsOutline.chatRoundDots,
            label: context.l10n.billsNewEnquiry,
            onTap: () => openEnquirySheet(
              context,
              initialPhone: customer.phone,
              initialName: customer.name,
            ),
          ),
          if (canDo(context, Perm.wallet))
            MoreAction(
              key: 'wallet-add',
              icon: SolarIconsOutline.card,
              label: context.l10n.addCredit,
              onTap: () =>
                  _Wallet.move(context, customer, WalletMoveKind.credit),
            ),
          if (canDo(context, Perm.wallet))
            MoreAction(
              key: 'wallet-spend',
              icon: SolarIconsOutline.wallet,
              label: context.l10n.spend,
              onTap: () =>
                  _Wallet.move(context, customer, WalletMoveKind.debit),
            ),
          MoreAction(
            key: 'customer-edit',
            icon: SolarIconsOutline.pen,
            label: context.l10n.edit,
            onTap: () => openCustomerSheet(context, existing: customer),
          ),
          // Owner only: deleted when nothing points at them, hidden once
          // they are on a bill, a repair or a purchase (owner's choice).
          if (_isAdmin(context))
            removeRecordAction(
              context,
              name: customer.name.isEmpty
                  ? formatPhone(customer.phone)
                  : customer.name,
              hidden: customer.hidden,
              inUse: () => _inUse(context, customer, history),
              onDelete: () async {
                final router = GoRouter.maybeOf(context);
                await repo.save(customer.copyWith(deleted: true));
                router?.go('/customers');
              },
              onHide: () => repo.save(customer.copyWith(hidden: true)),
              onUnhide: () => repo.save(customer.copyWith(hidden: false)),
            ),
        ],
      ),
    );
  }
}

bool _isAdmin(BuildContext context) {
  try {
    return context.read<AuthState>().can(Perm.deleteRecords);
  } on ProviderNotFoundException {
    return false;
  }
}

/// On a bill, a repair, an enquiry, a purchase, or with wallet history:
/// asked of the live lists and of the older records fetched on demand.
Future<bool> _inUse(
  BuildContext context,
  Customer c,
  List<WalletMove> wallet,
) async {
  if (wallet.isNotEmpty || c.walletBalance != 0) return true;
  T? maybe<T>() {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  final sales = maybe<SalesRepository>();
  final service = maybe<ServiceRepository>();
  final enquiries = maybe<EnquiryRepository>();
  final stock = maybe<SecondHandRepository>();
  bool samePerson(String? id, String phone) =>
      id == c.id ||
      (c.phone.isNotEmpty && normalizePhone(phone) == normalizePhone(c.phone));
  if ((sales?.sales ?? const []).any(
        (s) => samePerson(s.customerId, s.customerPhone),
      ) ||
      (service?.orders ?? const []).any(
        (o) => samePerson(o.customerId, o.customerPhone),
      ) ||
      (enquiries?.enquiries ?? const []).any(
        (e) => samePerson(e.customerId, e.customerPhone),
      ) ||
      (stock?.devices ?? const []).any(
        (d) => samePerson(d.sellerCustomerId, d.sellerPhone),
      )) {
    return true;
  }
  try {
    final older = await Future.wait<List<Object>>([
      if (sales != null) sales.fetchOlder(customerId: c.id, phone: c.phone),
      if (service != null) service.fetchOlder(customerId: c.id, phone: c.phone),
      if (enquiries != null)
        enquiries.fetchOlder(customerId: c.id, phone: c.phone),
      if (stock != null)
        stock.fetchOlder(sellerCustomerId: c.id, sellerPhone: c.phone),
    ]);
    return older.any((l) => l.isNotEmpty);
  } catch (_) {
    // Could not ask: hide rather than delete, to be safe.
    return true;
  }
}

class _Wallet extends StatelessWidget {
  const _Wallet({
    required this.customer,
    required this.history,
    required this.ledger,
  });

  final Customer customer;
  final List<WalletMove> history;
  final num ledger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The stored balance is what the till reads; the history is what it should
    // add up to. When they disagree the record is broken, and saying so is
    // more use than picking one of them to believe.
    final disagrees = history.isNotEmpty && ledger != customer.walletBalance;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The balance on its own line, the buttons under it: a long
            // amount never runs into them (FM #33).
            Text(
              context.l10n.wallet(formatIndianNumber(customer.walletBalance)),
              key: const Key('wallet-balance'),
              style: theme.textTheme.titleMedium,
            ),
            if (disagrees)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  context.l10n.historyDisagrees(
                    formatIndianNumber(ledger),
                    formatIndianNumber(customer.walletBalance),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            if (history.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.l10n.noWalletMoves,
                  style: theme.textTheme.bodySmall,
                ),
              )
            else
              for (final m in history)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    m.kind == WalletMoveKind.credit
                        ? SolarIconsOutline.arrowDown
                        : SolarIconsOutline.arrowUp,
                  ),
                  title: Text(
                    m.note.isEmpty
                        ? ruleText(context, m.reason)
                        : '${ruleText(context, m.reason)}\n${m.note}',
                  ),
                  // The bill's invoice number, not its internal id (FM #32),
                  // then when and by whom, as the stock history says it.
                  subtitle: Text(
                    [
                      if (m.reference != null)
                        recordNumber(context, m.reference!),
                      if (m.at != null) formatDayTime(m.at!),
                      if ((m.by ?? '').isNotEmpty)
                        context.l10n.historyBy(m.by!),
                    ].join(' · '),
                  ),
                  trailing: Text(
                    '${m.kind == WalletMoveKind.credit ? '+' : '−'}${rupees(m.amount)}',
                  ),
                ),
          ],
        ),
      ),
    );
  }

  static Future<void> move(
    BuildContext context,
    Customer customer,
    WalletMoveKind kind,
  ) async {
    final repo = context.read<CustomerRepository>();
    final messenger = ScaffoldMessenger.of(context);

    ExpenseRepository? expenses;
    try {
      expenses = context.read<ExpenseRepository>();
    } on ProviderNotFoundException {
      expenses = null;
    }
    AuthState? auth;
    try {
      auth = context.read<AuthState>();
    } on ProviderNotFoundException {
      auth = null;
    }
    final l10n = context.l10n;
    final picked = await showInputSheet<(List<WalletMove>, String)>(
      context: context,
      askBeforeClose: true,
      builder: (_) =>
          _WalletMoveDialog(kind: kind, balance: customer.walletBalance),
    );
    if (picked == null || picked.$1.isEmpty || !context.mounted) return;
    final (moves, how) = picked;
    final move = moves.first;

    // Credit paid part in cash and part by UPI is one line per part, each
    // its own money in (change A); anything else is one line.
    var result = await whileBusy(context, repo.moveWallet(customer.id, move));
    for (final more in moves.skip(1)) {
      if (!result.allowed) break;
      if (!context.mounted) return;
      result = await whileBusy(context, repo.moveWallet(customer.id, more));
    }
    if (!context.mounted) return;
    // Taken off the wallet and handed over in cash or UPI: money out, so the
    // drawer and Reports know where it went (report #7).
    if (result.allowed && kind == WalletMoveKind.debit && how != 'none') {
      await expenses?.save(
        Expense(
          id: expenses.newId(),
          amount: move.amount,
          kind: kWalletRefundKind,
          spentAt: DateTime.now(),
          method: how,
          note: '${customer.name}: ${move.reason}',
        ),
        ExpenseActor(
          uid: auth?.user?.uid ?? '',
          isAdmin: auth?.can(Perm.expenseEdit) ?? false,
          name: auth?.user?.label ?? '',
        ),
      );
    }
    // A refusal is an ordinary thing the counter handles, not an error: the
    // balance is untouched and the message says what to do instead.
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.allowed
              ? l10n.walletIsNow(formatIndianNumber(result.newBalance))
              : result.refusalMessage!,
        ),
      ),
    );
  }
}

/// The dialog owns its own controllers.
///
/// It has to: the dialog's widgets keep rebuilding while the route animates
/// out, so controllers disposed by the caller the moment it pops are used
/// after being disposed.
class _WalletMoveDialog extends StatefulWidget {
  const _WalletMoveDialog({required this.kind, this.balance = 0});

  final WalletMoveKind kind;

  /// What the wallet holds now, so a refusal is said in the sheet.
  final num balance;

  @override
  State<_WalletMoveDialog> createState() => _WalletMoveDialogState();
}

class _WalletMoveDialogState extends State<_WalletMoveDialog> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();

  /// The wallet rules' answer, said in the sheet with what was typed kept
  /// (FM #52), and against the field it is about.
  String? _amountError;
  String? _reasonError;

  /// Spend: 'none' (used up, nothing handed over), 'Cash' or 'UPI' back.
  /// Add: 'free' (credit the shop gives) or how the money came in.
  /// Nothing picked until tapped (owner, 2026-12-24; flow review #2).
  String? _how;
  String? _howError;

  /// Add: how the money came in, through the one pay row (flow review 40),
  /// with Split for part cash, part UPI (change A). Starts on the shop's
  /// usual way to pay (owner, 2026-12-29), else nothing picked.
  late final PayChoice _pay;

  @override
  void initState() {
    super.initState();
    // Read once here, not on first use: a sheet closed untouched would
    // first read it in dispose, when the settings can no longer be looked up.
    _pay = PayChoice.usualHere(context);
  }

  bool get _credit => widget.kind == WalletMoveKind.credit;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    _pay.dispose();
    super.dispose();
  }

  bool get _typed => [
    _amount,
    _reason,
    _pay.cash,
    _pay.upi,
    _pay.note,
  ].any((c) => c.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) =>
      AskBeforeClose(typed: () => _typed, child: _sheet(context));

  Widget _sheet(BuildContext context) {
    return InputSheet(
      title: Text(
        widget.kind == WalletMoveKind.credit
            ? context.l10n.addCreditToWallet
            : context.l10n.spendFromWallet,
      ),
      // True only of credit the shop gives.
      help: widget.kind == WalletMoveKind.credit && _pay.method == 'free'
          ? context.l10n.walletCreditIsFree
          : null,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        // A gap between boxes, so a label never sits on the line above (#24).
        spacing: 14,
        children: [
          // Spend starts empty, with "All ₹X" for what the wallet holds,
          // as every pay box does (flow review 24). Adding credit has no
          // "all" to fill. Split: the two boxes under the way it came say it
          // instead.
          if (!(_credit && _pay.isSplit))
            AmountWithAll(
              amount: widget.kind == WalletMoveKind.debit ? widget.balance : 0,
              controller: _amount,
              allKey: const Key('wallet-amount-all'),
              onFilled: () => setState(() => _amountError = null),
              field: BigBox(
                controller: _amount,
                child: TextField(
                  textInputAction: TextInputAction.next,
                  key: const Key('wallet-amount'),
                  inputFormatters: moneyInput(),
                  controller: _amount,
                  keyboardType: moneyKeyboard,
                  decoration: InputDecoration(
                    labelText: context.l10n.amount,
                    errorText: _amountError,
                  ),
                  onChanged: (_) => setState(() => _amountError = null),
                ),
              ),
            ),
          BigBox(
            controller: _reason,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('wallet-reason'),
              controller: _reason,
              decoration: InputDecoration(
                prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                label: FieldLabel(context.l10n.whatItIsFor, required: true),
                // An unexplained line in a wallet history is how an argument at
                // the counter becomes unwinnable.
                errorText: _reasonError,
              ),
              onChanged: (_) => setState(() => _reasonError = null),
            ),
          ),
          // The usual reasons, one tap each; anything else can be typed.
          PickRow(
            keyPrefix: 'wallet-why',
            typed: _reason.text,
            // Adding and taking off have their own reasons (like report 2
            // #26): "Gift" is not why credit is taken away.
            values: widget.kind == WalletMoveKind.credit
                ? [
                    context.l10n.reasonGoodwill,
                    context.l10n.reasonGift,
                    context.l10n.reasonRefund,
                    context.l10n.reasonCorrection,
                  ]
                : [
                    context.l10n.reasonPaidOut,
                    context.l10n.reasonAddedByMistake,
                    context.l10n.reasonCorrection,
                  ],
            // A picked reason answers the error too (report 2 #9).
            onPicked: (v) => setState(() {
              _reason.text = v;
              _reasonError = null;
            }),
          ),
          const SizedBox(height: 12),
          if (widget.kind == WalletMoveKind.credit) ...[
            // Money paid in is money in on the cash book; free credit
            // touches nothing (flow review #2).
            Text(
              context.l10n.walletCreditHowCame,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            PayRow(
              name: 'wallet-how',
              choice: _pay,
              amount: _amount,
              values: const ['free', 'Cash', 'UPI', 'Card'],
              labelOf: (m) => m == 'free'
                  ? context.l10n.walletCreditFree
                  : shopValue(context, m),
              keyOf: (m) => Key('wallet-how-$m'),
              rowKey: const Key('wallet-how'),
              // No card charge on credit paid in, as before.
              cardCharge: false,
              error: _howError,
              amountError: _amountError,
              onChanged: () => setState(() {
                _howError = null;
                _amountError = null;
              }),
            ),
          ] else
            ChoiceRow<String>(
              key: const Key('wallet-how'),
              values: const ['none', 'Cash', 'UPI'],
              selected: _how,
              labelOf: (m) => switch (m) {
                'none' => context.l10n.walletNothingBack,
                'Cash' => context.l10n.walletCashBack,
                _ => context.l10n.walletUpiBack,
              },
              iconOf: (m) => m == 'none' ? SolarIconsOutline.wallet : null,
              keyOf: (m) => Key('wallet-how-$m'),
              onPicked: (m) => setState(() {
                _how = m;
                _howError = null;
              }),
            ),
          if (!_credit) PickError(_howError),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const Key('wallet-apply'),
          onPressed: () {
            final how = _credit ? _pay.method : _how;
            final amount = _credit
                ? _pay.amountFrom(_amount)
                : asAmount(_amount.text);
            final move = WalletMove(
              kind: widget.kind,
              amount: amount,
              reason: _reason.text.trim(),
              paidIn:
                  _credit && how != null && how != 'free' && how != kSplitWay
                  ? how
                  : '',
              note: _credit && how != 'free' ? _pay.noteText : '',
            );
            // The same rules the store applies, asked before closing.
            final check = applyMove(widget.balance, move);
            if (!check.allowed) {
              final said = ruleText(context, check.refusalMessage!);
              setState(() {
                if (check.refusal == WalletRefusal.noReason) {
                  _reasonError = said;
                } else {
                  _amountError = said;
                }
              });
              return;
            }
            if (how == null) {
              setState(() => _howError = context.l10n.pickHowPaid);
              return;
            }
            // A split: one line per part, the cash part and the UPI part.
            final moves = _credit && _pay.isSplit
                ? [
                    for (final (part, way) in _pay.parts(amount))
                      WalletMove(
                        kind: widget.kind,
                        amount: part,
                        reason: move.reason,
                        paidIn: way,
                        note: _pay.noteText,
                      ),
                  ]
                : [move];
            Navigator.of(context).pop((moves, how));
          },
          child: Text(context.l10n.apply),
        ),
      ],
    );
  }
}

/// The handsets this person has sold the shop: pointing at them by id, or
/// carrying their number or their second number (C4). The live list keeps
/// only phones in the shop and recent ones; the rest are asked for once.
class _SoldToShop extends StatefulWidget {
  const _SoldToShop({required this.customer});

  final Customer customer;

  @override
  State<_SoldToShop> createState() => _SoldToShopState();
}

class _SoldToShopState extends State<_SoldToShop> {
  List<SecondHandDevice> _older = const [];
  bool _fetched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_fetched) return;
    _fetched = true;
    final stock = context.read<SecondHandRepository>();
    if (stock.liveSince == null) return;
    final c = widget.customer;
    Future.wait([
          stock.fetchOlder(sellerCustomerId: c.id, sellerPhone: c.phone),
          if (c.altPhone.isNotEmpty) stock.fetchOlder(sellerPhone: c.altPhone),
        ])
        .then((lists) {
          if (mounted) {
            setState(() => _older = [for (final l in lists) ...l]);
          }
        })
        .catchError((Object _) {});
  }

  bool _soldBy(SecondHandDevice d) {
    final c = widget.customer;
    return (d.sellerCustomerId ?? '') == c.id ||
        samePhone(d.sellerPhone, c.phone) ||
        (c.altPhone.isNotEmpty && samePhone(d.sellerPhone, c.altPhone));
  }

  @override
  Widget build(BuildContext context) {
    final customer = widget.customer;
    final soldToShop = phonesNewestFirst(
      mergedById([
        context.watch<SecondHandRepository>().devices,
        _older,
      ], (d) => d.id).where(_soldBy),
    );
    // The ID taken when they sold a phone, on THEIR page too: the newest
    // purchase that has any ID on it.
    final withId =
        soldToShop
            .where(
              (d) =>
                  d.idCardPhotos.any((p) => p.isNotEmpty) ||
                  d.extraIds.any((e) => e.photo.isNotEmpty) ||
                  d.sellerPhoto.isNotEmpty ||
                  d.sellerIdProof.isNotEmpty,
            )
            .toList()
          ..sort(
            (a, b) => (b.purchasedAt ?? b.createdAt ?? DateTime(2000))
                .compareTo(a.purchasedAt ?? a.createdAt ?? DateTime(2000)),
          );
    // The ID photos added on their own record (customer form), beside the
    // ones from phones they sold.
    final ownPhotos = [
      for (final p in customer.idPhotos)
        if (p.isNotEmpty) p,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Folded like the handset page's ID (layout B): one line until
        // it is opened.
        if (withId.isNotEmpty || ownPhotos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FoldRow(
              keyName: 'id-on-file',
              icon: SolarIconsOutline.card,
              title: context.l10n.idProofOnFile,
              // Their own record first: an ID changed on the customer
              // form is the one on file now, not the one an older
              // purchase was made with.
              summary: customer.idNumber.isNotEmpty
                  ? joinIdProof(customer.idType, customer.idNumber)
                  : withId.isNotEmpty
                  ? _IdOnFile.summaryOf(context, withId.first)
                  : '${context.l10n.customerIdPhotosTitle} · '
                        '${ownPhotos.length}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ownPhotos.isNotEmpty)
                    PhotoStrip(
                      key: const Key('customer-own-id-photos'),
                      keyPrefix: 'customer-own-id',
                      title: context.l10n.customerIdPhotosTitle,
                      photos: ownPhotos,
                      slots: 2,
                    ),
                  if (withId.isNotEmpty) _IdOnFile(device: withId.first),
                ],
              ),
            ),
          ),
        _soldList(context, soldToShop),
        // What the shop still owes them for those phones, with the same
        // Pay seller as the Owed to sellers page. Owner only, like that
        // page (flow review 36, change D).
        if (canDo(context, Perm.sellersPay))
          _ShopOwes(customer: customer, phones: soldToShop),
      ],
    );
  }

  Widget _soldList(
    BuildContext context,
    Iterable<SecondHandDevice> soldToShop,
  ) {
    return ListSection(
      title: context.l10n.soldToTheShop,
      empty: context.l10n.nothingYet,
      children: [
        for (final d in soldToShop)
          ListTile(
            title: Text(d.title),
            // The state in the shop's words, as the stock list says it.
            subtitle: Text(
              canSeeMargins(context)
                  ? '${rupees(d.purchasePrice)} · '
                        '${phoneStateLabel(context, d)}'
                  : phoneStateLabel(context, d),
            ),
            trailing: const Icon(SolarIconsOutline.altArrowRight),
            onTap: () => openPage(context, '/inventory/second-hand/${d.id}'),
          ),
      ],
    );
  }
}

/// "We still owe Ravi ₹5,000" under the phones they sold the shop, with
/// Pay seller under it. The figure is each phone's
/// [SecondHandDevice.owedToSeller], added up as the Owed to sellers page
/// does (seller_dues.dart). Pay seller pays the phone that has waited
/// longest; the sheet says what that phone is owed.
class _ShopOwes extends StatelessWidget {
  const _ShopOwes({required this.customer, required this.phones});

  final Customer customer;
  final Iterable<SecondHandDevice> phones;

  @override
  Widget build(BuildContext context) {
    final owedPhones = [
      for (final d in phones)
        if (d.owedToSeller > 0) d,
    ];
    if (owedPhones.isEmpty) return const SizedBox.shrink();
    final owed = owedPhones.fold<num>(0, (t, d) => t + d.owedToSeller);
    DateTime at(SecondHandDevice d) =>
        d.purchasedAt ?? d.createdAt ?? DateTime(2000);
    final oldest = owedPhones.reduce((a, b) => at(b).isBefore(at(a)) ? b : a);
    final l10n = context.l10n;
    final name = customer.name.trim();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: UnderBox(
        action: BoxAction(
          key: const Key('customer-pay-seller'),
          icon: SolarIconsOutline.banknote,
          label: l10n.paySeller,
          onPressed: () => paySeller(context, oldest),
        ),
        child: Card(
          key: const Key('customer-shop-owes'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              name.isEmpty
                  ? l10n.shopStillOwesThem(rupees(owed))
                  : l10n.shopStillOwes(name, rupees(owed)),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ID proof kept for a person who sold the shop a phone: its reference
/// and the photos, each opening full screen with a tap.
class _IdOnFile extends StatelessWidget {
  const _IdOnFile({required this.device});

  final SecondHandDevice device;

  static String _day(SecondHandDevice d) {
    final when = d.purchasedAt ?? d.createdAt;
    return when == null ? '' : formatDay(when);
  }

  /// The folded line: the ID's number (shown masked), or where it came from.
  static String summaryOf(BuildContext context, SecondHandDevice d) =>
      d.sellerIdProof.isEmpty
      ? context.l10n.idProofFrom(_day(d))
      : d.sellerIdProof;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final day = _day(device);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        key: const Key('customer-id-on-file'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            device.sellerIdProof.isEmpty
                ? l10n.idProofFrom(day)
                : '${device.sellerIdProof} · ${l10n.idProofFrom(day)}',
            style: theme.textTheme.bodySmall,
          ),
          PhotoStrip(
            keyPrefix: 'customer-idcard',
            title: l10n.idCardPhotosTitle,
            photos: device.idCardPhotos,
            slots: 2,
          ),
          for (final (i, e) in device.extraIds.indexed)
            if (e.photo.isNotEmpty)
              PhotoStrip(
                keyPrefix: 'customer-extra-id-$i',
                title: e.type.isEmpty
                    ? l10n.extraIdTitle(i + 2)
                    : '${l10n.extraIdTitle(i + 2)} · ${shopValue(context, e.type)}',
                photos: [e.photo],
                slots: 1,
              ),
          if (device.sellerPhoto.isNotEmpty)
            PhotoStrip(
              keyPrefix: 'customer-seller-photo',
              title: l10n.sellerLivePhoto,
              photos: [device.sellerPhoto],
              slots: 1,
            ),
        ],
      ),
    );
  }
}

/// What the page knows of this customer's repairs, bills and enquiries,
/// and which areas are above the page at all.
class _Records {
  const _Records({
    required this.history,
    required this.hasService,
    required this.hasSales,
    required this.hasEnquiries,
  });

  final CustomerHistory history;
  final bool hasService;
  final bool hasSales;
  final bool hasEnquiries;
}

/// Reads this customer's repairs, bills and enquiries: the live lists, and
/// the older ones asked for once (by id, number and second number). An area
/// whose store is not above this page (a test pumping the page bare) is
/// simply left out.
class _CustomerRecords extends StatefulWidget {
  const _CustomerRecords({required this.customer, required this.builder});

  final Customer customer;
  final Widget Function(BuildContext context, _Records records) builder;

  @override
  State<_CustomerRecords> createState() => _CustomerRecordsState();
}

/// The live lists keep only recent and open repairs, bills and enquiries; a
/// customer's page shows all of theirs, so the older ones are asked for once.
class _CustomerRecordsState extends State<_CustomerRecords> {
  Customer get customer => widget.customer;

  List<ServiceOrder> _olderOrders = const [];
  List<Sale> _olderBills = const [];
  List<Enquiry> _olderEnquiries = const [];
  bool _fetched = false;

  /// Their number, and their second number when they have one (C6).
  List<String> get _phones => [
    customer.phone,
    if (customer.altPhone.isNotEmpty) customer.altPhone,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_fetched) return;
    _fetched = true;
    final service = _maybe<ServiceRepository>(context, listen: false);
    final sales = _maybe<SalesRepository>(context, listen: false);
    final enquiries = _maybe<EnquiryRepository>(context, listen: false);
    if (enquiries?.liveSince != null) {
      Future.wait([
            for (final (i, p) in _phones.indexed)
              enquiries!.fetchOlder(
                customerId: i == 0 ? customer.id : null,
                phone: p,
              ),
          ])
          .then((lists) {
            if (mounted) {
              setState(() => _olderEnquiries = [for (final l in lists) ...l]);
            }
          })
          .catchError((Object _) {});
    }
    if (service?.liveSince != null) {
      Future.wait([
            for (final (i, p) in _phones.indexed)
              service!.fetchOlder(
                customerId: i == 0 ? customer.id : null,
                phone: p,
              ),
          ])
          .then((lists) {
            if (mounted) {
              setState(() => _olderOrders = [for (final l in lists) ...l]);
            }
          })
          .catchError((Object _) {});
    }
    if (sales?.liveSince != null) {
      Future.wait([
            for (final (i, p) in _phones.indexed)
              sales!.fetchOlder(
                customerId: i == 0 ? customer.id : null,
                phone: p,
              ),
          ])
          .then((lists) {
            if (mounted) {
              setState(() => _olderBills = [for (final l in lists) ...l]);
            }
          })
          .catchError((Object _) {});
    }
  }

  static T? _maybe<T>(BuildContext context, {bool listen = true}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = _maybe<ServiceRepository>(context);
    final sales = _maybe<SalesRepository>(context);
    final enquiries = _maybe<EnquiryRepository>(context);
    final h = historyOf(
      customer,
      orders: mergedById([
        service?.orders ?? const <ServiceOrder>[],
        _olderOrders,
      ], (o) => o.id),
      sales: mergedById([
        sales?.sales ?? const <Sale>[],
        _olderBills,
      ], (b) => b.id),
      enquiries: mergedById([
        enquiries?.enquiries ?? const <Enquiry>[],
        _olderEnquiries,
      ], (e) => e.id),
    );
    return widget.builder(
      context,
      _Records(
        history: h,
        hasService: service != null,
        hasSales: sales != null,
        hasEnquiries: enquiries != null,
      ),
    );
  }
}

/// Repairs, bills and enquiries for this customer, matched by id or by
/// number (customer_history.dart).
class _History extends StatelessWidget {
  const _History({required this.records});

  final _Records records;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final h = records.history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (records.hasService)
          ListSection(
            title: l10n.navService,
            empty: l10n.nothingYet,
            children: [
              for (final o in h.repairs)
                ListTile(
                  key: Key('history-order-${o.id}'),
                  title: Text(o.title),
                  // The status and the day it came in (report 2 #4, #19),
                  // and what is still owed on it (C5).
                  subtitle: Text(
                    [
                      serviceStatusLabel(context, o.status),
                      if ((o.receivedAt ?? o.createdAt) != null)
                        formatDay((o.receivedAt ?? o.createdAt)!),
                      if (repairOwed(o) > 0)
                        l10n.customerRowDue(rupees(repairOwed(o))),
                    ].join(' · '),
                  ),
                  trailing: const Icon(SolarIconsOutline.altArrowRight),
                  onTap: () => openPage(context, '/service/${o.id}'),
                ),
            ],
          ),
        if (records.hasSales)
          ListSection(
            title: l10n.navSales,
            empty: l10n.nothingYet,
            // The sales that stand, with the cancelled ones said apart.
            countText: switch (h.bills.where((s) => s.cancelled).length) {
              0 => null,
              final c => l10n.countWithCancelled(h.bills.length - c, c),
            },
            children: [
              for (final s in h.bills)
                ListTile(
                  key: Key('history-sale-${s.id}'),
                  title: Text(s.title),
                  // The day, a cancelled bill said so (report 2, #4), and
                  // what is still owed on it (C5).
                  subtitle: Text(
                    [
                      if ((s.completedAt ?? s.createdAt) != null)
                        formatDay((s.completedAt ?? s.createdAt)!),
                      if (s.cancelled) l10n.cancelledStatus,
                      if (billOwed(s) > 0)
                        l10n.customerRowDue(rupees(billOwed(s))),
                    ].join(' · '),
                    style: s.cancelled
                        ? TextStyle(color: Theme.of(context).colorScheme.error)
                        : null,
                  ),
                  trailing: Text(
                    rupees(s.total),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: s.cancelled
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  onTap: () => openPage(context, '/sales/${s.id}'),
                ),
            ],
          ),
        if (records.hasEnquiries)
          ListSection(
            title: l10n.navEnquiries,
            empty: l10n.nothingYet,
            children: [
              for (final e in h.enquiries)
                ListTile(
                  key: Key('history-enquiry-${e.id}'),
                  title: Text(e.headline),
                  // The day they asked (C6), the day it was written when
                  // that is all there is.
                  subtitle: Text(
                    [
                      shopValue(context, e.status),
                      if ((e.askedAt ?? e.createdAt) != null)
                        formatDay((e.askedAt ?? e.createdAt)!),
                    ].join(' · '),
                  ),
                  trailing: const Icon(SolarIconsOutline.altArrowRight),
                  onTap: () => openPage(context, '/enquiries/${e.id}'),
                ),
            ],
          ),
      ],
    );
  }
}
