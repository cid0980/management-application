import '../expenses/expense.dart';
import 'cash_book.dart';
import '../inventory/second_hand_device.dart';
import '../inventory/stock_state.dart';
import '../sales/sale.dart';
import '../service/service_order.dart';

/// THE SHOP'S RECORDS AS A SPREADSHEET
///
/// Reports › Export gives the period's bills and repairs as CSV files: they
/// open in Excel or Google Sheets and are what an accountant asks for. One
/// row per bill or repair, money as plain numbers (no ₹, no commas), dates as
/// 2026-11-23 so a spreadsheet sorts them.

/// A cell, quoted when it holds a comma, a quote or a line break.
///
/// Words that start with `=`, `+`, `-` or `@` get a `'` in front. Excel and
/// Google Sheets read such a cell as a sum to work out: a complaint typed as
/// "- display broken" showed as an error, and a name typed as a formula could
/// run one. Numbers (money, a refund of -500) stay numbers.
String csvCell(Object? value) {
  var s = value == null ? '' : '$value';
  if (value is String &&
      s.startsWith(RegExp(r'[=+\-@]')) &&
      num.tryParse(s.trim()) == null) {
    s = "'$s";
  }
  if (s.contains(RegExp(r'[",\r\n]'))) return '"${s.replaceAll('"', '""')}"';
  return s;
}

String _row(List<Object?> cells) => cells.map(csvCell).join(',');

String _date(DateTime? d) => d == null
    ? ''
    : '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

bool _within(DateTime? d, DateTime from, DateTime to) =>
    d != null && !d.isBefore(from) && d.isBefore(to);

/// Completed bills from [from] up to (not including) [to].
String billsCsv(Iterable<Sale> sales, DateTime from, DateTime to) {
  final rows =
      sales
          .where((s) => s.completed && _within(s.completedAt, from, to))
          .toList()
        ..sort((a, b) => a.completedAt!.compareTo(b.completedAt!));
  return [
    _row([
      'Date',
      'Invoice',
      'Customer',
      'Phone',
      'Items',
      'Total',
      'Paid',
      'Due',
      'Paid by',
    ]),
    for (final s in rows)
      _row([
        _date(s.completedAt),
        s.invoiceNumber,
        s.customerName,
        s.customerPhone,
        s.items.map((i) => i.description).join('; '),
        s.total,
        s.amountPaid,
        s.balanceDue,
        // "Credit" when nothing was paid, as on the printed bill.
        s.paymentLabel,
      ]),
  ].join('\r\n');
}

/// Repairs taken in from [from] up to (not including) [to].
String repairsCsv(Iterable<ServiceOrder> orders, DateTime from, DateTime to) {
  final rows = orders.where((o) => _within(o.receivedAt, from, to)).toList()
    ..sort((a, b) => a.receivedAt!.compareTo(b.receivedAt!));
  return [
    _row([
      'Received',
      'Job',
      'Customer',
      'Phone',
      'Brand',
      'Model',
      'IMEI',
      'Complaints',
      'Status',
      'Estimate',
      'Charged',
      'Advance',
      'Completed',
    ]),
    for (final o in rows)
      _row([
        _date(o.receivedAt),
        o.orderNumber,
        o.customerName,
        o.customerPhone,
        o.brand,
        o.model,
        o.imei,
        o.complaints.join('; '),
        o.status,
        o.estimatedPrice,
        o.finalPrice ?? '',
        o.advancePaid,
        _date(o.completedAt),
      ]),
  ].join('\r\n');
}

/// Every phone in stock now — for a stock count, or the bank.
String stockCsv(Iterable<SecondHandDevice> devices) {
  final rows = devices.where((d) => d.stockState == kAvailable).toList()
    ..sort(
      (a, b) => (a.purchasedAt ?? DateTime(2000)).compareTo(
        b.purchasedAt ?? DateTime(2000),
      ),
    );
  return [
    _row([
      'Bought',
      'Label',
      'Brand',
      'Model',
      'RAM',
      'Storage',
      'IMEI',
      'Paid',
      'Selling price',
    ]),
    for (final d in rows)
      _row([
        _date(d.purchasedAt),
        d.labelNumber ?? '',
        d.brand,
        d.model,
        d.ram,
        d.rom,
        d.imei,
        d.purchasePrice,
        d.askingPrice,
      ]),
  ].join('\r\n');
}

/// Expenses from [from] up to (not including) [to], oldest first.
String expensesCsv(Iterable<Expense> expenses, DateTime from, DateTime to) {
  final rows = expenses.where((e) => _within(e.spentAt, from, to)).toList()
    ..sort((a, b) => a.spentAt.compareTo(b.spentAt));
  return [
    _row(['Date', 'What for', 'Amount', 'Paid by', 'Note', 'Written by']),
    for (final e in rows)
      _row([
        _date(e.spentAt),
        e.kind,
        e.amount,
        e.method,
        e.note,
        e.paidByName,
      ]),
  ].join('\r\n');
}

/// The cash book, one row per movement of money, oldest first: what came in
/// (plus) and went out (minus), how, when, and for what. The last rows are the
/// totals, so the sheet can be checked against the Reports page.
String cashBookCsv(CashBook book) {
  final rows = [...book.entries]..sort((a, b) => a.at.compareTo(b.at));
  return [
    _row(['Date', 'In / out', 'Kind', 'Detail', 'How', 'Amount']),
    for (final e in rows)
      _row([
        _date(e.at),
        e.isIn ? 'In' : 'Out',
        e.kindName,
        e.title,
        e.method,
        e.amount,
      ]),
    _row(['', '', '', '', 'Money in', book.moneyIn]),
    _row(['', '', '', '', 'Money out', -book.moneyOut]),
    _row(['', '', '', '', 'Left over', book.net]),
  ].join('\r\n');
}
