import '../domain/customers/wallet.dart';
import '../domain/sales/sale.dart';
import '../domain/sales/sale_item.dart';
import 'customer_repository.dart';
import 'product_repository.dart';
import 'second_hand_repository.dart';

/// What a Complete that stopped half way took for [sale], put back: the
/// phones marked sold to it, the pieces off the shelf and the money out of
/// the wallet (R-99, R-100).
///
/// Asked of the records themselves, not of what this phone remembers, so it
/// also works after the app was closed, and moves nothing for a bill that
/// never took anything. [phones], [pieces] and [walletOf] are what this
/// phone does remember of lines no longer on the bill.
Future<void> giveBackHalfDone(
  Sale sale, {
  required SecondHandRepository stock,
  required ProductRepository products,
  required CustomerRepository customers,
  Iterable<String> phones = const [],
  Iterable<String> pieces = const [],
  String? walletOf,
}) async {
  for (final id in {
    ...phones,
    for (final l in sale.stockLines)
      if (l.source == LineSource.secondHand) ?l.recordId,
  }) {
    final device = stock.byId(id);
    if (device == null || !device.isSold || device.saleId != sale.id) continue;
    await stock.returnToStock(id, reason: 'the bill was not finished');
  }
  for (final id in {...pieces, ...productQuantities(sale).keys}) {
    if (products.byId(id) == null) continue;
    if (await products.soldOn(id, sale.id) <= 0) continue;
    await products.sell(id, quantity: 0, saleId: sale.id);
  }
  for (final id in {?walletOf, if (sale.walletUsed > 0) ?sale.customerId}) {
    // Nothing moves when nothing was taken for this bill.
    final back = await customers.moveWallet(
      id,
      WalletMove(
        kind: WalletMoveKind.debit,
        amount: 0,
        reason: 'Not used on this bill',
        reference: sale.id,
        onceKey: walletPaidKey(sale.id),
      ),
    );
    if (!back.allowed) throw back.refusalMessage!;
  }
}
