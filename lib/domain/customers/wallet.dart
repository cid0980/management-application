/// THE CUSTOMER WALLET
///
/// Shop credit: a part-exchange that came out in the shop's favour, a refund
/// the customer chose to leave on account, a deposit against a repair. It is
/// money the shop owes, so the rules are strict in one direction only.
///
/// **A move that would take the balance below zero is refused.** Not clamped
/// to zero — refused, and the till says so. Clamping is how 300 rupees of
/// credit paid for a 500 rupee accessory and the shop never found the other
/// 200. If the wallet cannot cover it, the rest is taken another way, and that
/// decision belongs to the person at the counter.
///
/// **Every move stamps `updatedAt`.** That stamp is how the other till learns
/// this customer changed: the collection cache refreshes on it. A balance
/// written without it is a balance the second till keeps showing the old
/// value of, which is how one credit got spent twice.
///
/// The move itself runs in a transaction — read the balance, check it, write
/// the new one — because two tills spending the same credit at the same moment
/// is exactly the race this is for. The transaction is the repository's job;
/// what is ALLOWED is this module's.
library;

import '../common/dates.dart';
import '../common/money.dart';

/// Which way the money went.
enum WalletMoveKind {
  /// Into the wallet: part-exchange difference, refund left on account,
  /// deposit.
  credit,

  /// Out of the wallet: spent against a bill.
  debit,
}

/// One line of the wallet's history.
class WalletMove {
  const WalletMove({
    required this.kind,
    required this.amount,
    required this.reason,
    this.reference,
    this.at,
    this.by,
    this.onceKey,
    this.paidIn = '',
    this.note = '',
  });

  /// What to remember about how it was paid in (owner, 2026-12-29).
  final String note;

  /// Credit the customer paid for, and how ('Cash', 'UPI', 'Card'): real
  /// money in, counted in the cash book on the day (flow review #2). Empty:
  /// free credit (a gift, a goodwill, points) with no money behind it.
  final String paidIn;

  final WalletMoveKind kind;

  /// Always positive. The direction is [kind], never a sign — a negative
  /// credit and a positive debit are the same thing written two ways, and the
  /// ledger could not be added up.
  final num amount;

  final String reason;

  /// The sale, service order or purchase this move belongs to, so a line in
  /// the history can be opened.
  final String? reference;

  final DateTime? at;
  final String? by;

  /// A move a bill makes ONCE (its wallet payment, its points, its refund):
  /// the name of its line in the history, made from the bill. Asked again
  /// after a lost answer or by another phone, the line is found and only the
  /// difference moves (B-5, B-9, B-12). Null: every move is its own line.
  /// Not written on the record.
  final String? onceKey;

  /// What this move does to a balance.
  num get signed => kind == WalletMoveKind.credit ? amount : -amount;

  /// Read back out of storage.
  ///
  /// The stored balance is what the till reads, so a history line is for
  /// showing and for the mismatch check in [balanceFromHistory] — which is
  /// why a `kind` this build does not recognise reads as a credit rather than
  /// throwing. A line nobody can parse still has to appear: a wallet history
  /// with a gap in it is how an argument at the counter becomes unwinnable.
  static WalletMove fromMap(Map<String, Object?> map) => WalletMove(
    kind: map['kind'] == WalletMoveKind.debit.name
        ? WalletMoveKind.debit
        : WalletMoveKind.credit,
    // Always positive on the way in, whatever was written: the direction
    // is the kind, never the sign.
    amount: _amount(map['amount']),
    reason: (map['reason'] ?? '').toString(),
    reference: (map['reference'] as String?)?.trim().isEmpty ?? true
        ? null
        : (map['reference'] as String).trim(),
    at: normalizeDate(map['at']),
    by: (map['by'] as String?),
    paidIn: (map['paidIn'] ?? '').toString(),
    note: (map['note'] ?? '').toString(),
  );

  static num _amount(Object? value) {
    final parsed = switch (value) {
      num n => n,
      String s => num.tryParse(s.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0,
      _ => 0,
    };
    return roundMoney(parsed < 0 ? -parsed : parsed);
  }

  Map<String, Object?> toMap() => {
    'kind': kind.name,
    'amount': amount,
    'reason': reason,
    'reference': reference,
    'at': at?.toIso8601String(),
    'by': by,
    if (paidIn.isNotEmpty) 'paidIn': paidIn,
    if (note.isNotEmpty) 'note': note,
  };
}

/// Money a customer paid into their wallet: kept on the customer as a list,
/// added to only by the wallet move (never by a form's save), so the cash
/// book can count it (flow review #2).
class WalletPaidIn {
  const WalletPaidIn({
    required this.amount,
    required this.method,
    required this.at,
  });

  final num amount;
  final String method;
  final DateTime? at;

  static WalletPaidIn fromMap(Map<String, Object?> map) => WalletPaidIn(
    amount: map['amount'] is num ? map['amount'] as num : 0,
    method: (map['method'] ?? '').toString(),
    at: normalizeDate(map['at']),
  );

  Map<String, Object?> toMap() => {
    'amount': amount,
    'method': method,
    'at': at?.toIso8601String(),
  };
}

/// Reads the customer's `walletPaidIn` list; anything unreadable is skipped.
List<WalletPaidIn> walletPaidInFrom(Object? value) => value is Iterable
    ? [
        for (final e in value)
          if (e is Map) WalletPaidIn.fromMap(Map<String, Object?>.from(e)),
      ]
    : const [];

/// Why a move was refused. The till shows this; it is not a log line.
enum WalletRefusal {
  /// Zero or negative. A move of nothing is a mistake, not a no-op: it would
  /// sit in the history looking like something happened.
  notAnAmount,

  /// The wallet does not hold enough. The balance is left alone and the rest
  /// is taken another way.
  insufficientBalance,

  /// No reason given. An unexplained line in someone's wallet history is how
  /// an argument at the counter becomes unwinnable.
  noReason,

  /// Taking money out without internet. Two phones offline could both spend
  /// the same balance, so it waits until the phone is online (owner's
  /// choice, 2026-12-19). Adding to the wallet works offline.
  needsInternet,
}

const Map<WalletRefusal, String> kWalletRefusalMessages = {
  WalletRefusal.notAnAmount:
      'A wallet move needs an amount above zero and below ₹10 crore',
  WalletRefusal.insufficientBalance:
      'The wallet does not hold that much — take the rest another way',
  WalletRefusal.noReason: 'Say what this wallet move is for',
  WalletRefusal.needsInternet:
      "Money from the customer's wallet needs internet. "
      'Try again when the phone is back online.',
};

class WalletMoveResult {
  const WalletMoveResult.allowed(this.newBalance)
    : refusal = null,
      refusalMessage = null;

  WalletMoveResult.refused(WalletRefusal this.refusal, this.newBalance)
    : refusalMessage = kWalletRefusalMessages[refusal];

  final WalletRefusal? refusal;
  final String? refusalMessage;

  /// The balance after the move, or the balance left untouched on a refusal.
  final num newBalance;

  bool get allowed => refusal == null;
}

/// Whether a move may be applied to [balance], and what the balance becomes.
///
/// Pure. The repository does the transaction around it; this decides.
WalletMoveResult applyMove(num balance, WalletMove move) {
  if (move.amount <= 0 || move.amount > kMaxMoney) {
    return WalletMoveResult.refused(WalletRefusal.notAnAmount, balance);
  }
  if (move.reason.trim().isEmpty) {
    return WalletMoveResult.refused(WalletRefusal.noReason, balance);
  }
  // In paise: 10.10 + 20.20 is 30.30, and 30.30 can then be spent.
  final next = roundMoney(balance + move.signed);
  if (next < 0) {
    // Refused, not clamped. See the library note.
    return WalletMoveResult.refused(WalletRefusal.insufficientBalance, balance);
  }
  return WalletMoveResult.allowed(next);
}

/// [move] made again over [previous], the line it wrote the first time: the
/// balance as if only the new one had been made. The same amount twice
/// changes nothing; an amount of 0 takes the first one back.
WalletMoveResult applyOnce(num balance, WalletMove? previous, WalletMove move) {
  if (previous == null) return applyMove(balance, move);
  final before = roundMoney(balance - previous.signed);
  if (move.amount == 0) {
    // Taking back money that has been spent since is refused, as any other.
    return before < 0
        ? WalletMoveResult.refused(WalletRefusal.insufficientBalance, balance)
        : WalletMoveResult.allowed(before);
  }
  // The same as last time: done already, whatever the balance is now.
  if (previous.signed == move.signed) return WalletMoveResult.allowed(balance);
  final result = applyMove(before, move);
  return result.allowed
      ? result
      : WalletMoveResult.refused(result.refusal!, balance);
}

/// The balance the history adds up to.
///
/// Used to check the stored balance rather than to replace it: the stored
/// value is what the till reads, and recomputing it on every open would mean
/// loading a year of history to sell a screen guard. When the two disagree,
/// the record is broken and the detail page says so instead of picking one.
num balanceFromHistory(Iterable<WalletMove> moves) =>
    roundMoney(moves.fold<num>(0, (sum, m) => sum + m.signed));

/// How much of [total] this wallet can cover.
///
/// The counter asks this before offering "pay from wallet": a wallet with 300
/// against a 500 bill covers 300, and the remaining 200 is taken another way.
/// Offering all-or-nothing is how staff stopped using the wallet at all.
num walletCoverage(num balance, num total) {
  if (balance <= 0 || total <= 0) return 0;
  return balance < total ? balance : total;
}

/// How a points credit starts its reason, so a cancelled bill takes back
/// exactly the points it gave.
const kPointsReason = 'Points on bill';

/// How a repair's points credit starts its reason (flow review 39).
const kRepairPointsReason = 'Points on repair';

/// What [saleId] earned in points among [moves].
num pointsIn(Iterable<WalletMove> moves, String saleId) => moves
    .where(
      (m) =>
          m.reference == saleId &&
          m.kind == WalletMoveKind.credit &&
          m.reason.startsWith(kPointsReason),
    )
    .fold<num>(0, (t, m) => t + m.amount);

/// The names of the wallet lines a bill writes once each
/// ([WalletMove.onceKey]).
String walletPaidKey(String saleId) => 'paid_$saleId';
String walletPointsKey(String saleId) => 'points_$saleId';
String walletRefundKey(String saleId) => 'refund_$saleId';
String walletExchangeKey(String saleId) => 'exchange_$saleId';
String walletPointsBackKey(String saleId) => 'pointsback_$saleId';

/// The two wallet lines of a repair's own money (flow review 39): its
/// points, and the points of money given back on it.
String walletRepairPointsKey(String orderId) => 'repairpoints_$orderId';
String walletRepairPointsBackKey(String orderId) => 'repairpointsback_$orderId';
