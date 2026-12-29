/// THE OLD PHONE GIVEN IN EXCHANGE, ONCE ITS BILL IS DONE
///
/// A finished bill pays for the old phone; a cancelled one takes that back
/// (exchange.dart says how much). Run by the bill form when the bill
/// completes, by the bill page when it is cancelled, and by the
/// waiting-bills step for any bill whose old phone does not say so yet, as
/// the repairs on a bill are (bill_repairs.dart).
library;

import '../domain/customers/wallet.dart';
import '../domain/inventory/second_hand_device.dart' show kWalletWay;
import '../domain/sales/exchange.dart';
import '../domain/sales/sale.dart';
import 'customer_repository.dart';
import 'offline_write.dart' show NeedsInternet;
import 'second_hand_repository.dart';

/// Answers what could not be taken back from the customer's wallet (they
/// spent it); 0 when everything went through.
Future<num> settleExchange(
  SecondHandRepository stock,
  CustomerRepository customers,
  Sale sale,
) async {
  final old = sale.exchange;
  if (old == null) return 0;
  num short = 0;
  final customerId = sale.customerId ?? '';
  if (old.extraWay == kWalletWay &&
      sale.exchangeExtra > 0 &&
      customerId.isNotEmpty) {
    // One line for the bill: asked again, only the difference moves.
    final moved = await customers.moveWallet(
      customerId,
      WalletMove(
        kind: WalletMoveKind.credit,
        amount: exchangeOnWallet(sale),
        reason: 'Exchange on bill ${sale.invoiceNumber}',
        reference: sale.id,
        onceKey: walletExchangeKey(sale.id),
        at: DateTime.now(),
      ),
    );
    if (moved.refusal == WalletRefusal.needsInternet) {
      throw NeedsInternet(moved.refusalMessage!);
    }
    if (!moved.allowed) short = sale.exchangeExtra;
  }
  await stock.settleExchange(sale);
  return short;
}
