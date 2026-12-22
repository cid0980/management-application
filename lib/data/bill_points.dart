/// WALLET POINTS ON A COMPLETED BILL
///
/// What a bill earns goes on the customer's wallet once the bill is
/// complete: at the counter, or later by itself for a bill kept on the phone
/// while the internet was down (pending_bills.dart). The bill form says
/// "this bill earns ₹X" either way, so both give it the same way.
library;

import '../domain/customers/wallet.dart';
import '../domain/sales/sale.dart';
import '../domain/settings/shop_settings.dart';
import 'customer_repository.dart';

/// Puts [done]'s points on its customer's wallet: on what was paid at the
/// counter, for a customer with a record, when the shop gives points.
/// Returns what was given (0 when nothing was).
Future<num> givePoints({
  required CustomerRepository customers,
  required ShopSettings? settings,
  required Sale done,
}) async {
  final reward = settings?.rewardFor(done.counterPaid) ?? 0;
  final customerId = done.customerId;
  if (reward <= 0 || customerId == null || customerId.isEmpty) return 0;
  await customers.moveWallet(
    customerId,
    WalletMove(
      kind: WalletMoveKind.credit,
      amount: reward,
      reason: '$kPointsReason ${done.invoiceNumber}',
      reference: done.id,
      // Once a bill, whoever asks: the counter, or a bill that waited (B-12).
      onceKey: walletPointsKey(done.id),
      at: DateTime.now(),
    ),
  );
  return reward;
}
