import '../domain/products/product.dart';
import '../domain/products/stock_movement.dart';
import '../domain/service/service_order.dart';
import 'product_repository.dart';
import 'service_repository.dart';

/// A part from the shop's stock fitted on a repair: off the shelf with a
/// "used on a repair" movement that names the job, then onto the job at
/// today's cost price. Stock first — if the shelf is empty the job is left
/// as it was, and the refusal comes back for the page to say. If the job
/// cannot take the part, the part goes back on the shelf and the error is
/// thrown on, so the two never disagree.
Future<StockMoveResult> fitPartFromStock({
  required ProductRepository products,
  required ServiceRepository repairs,
  required ServiceOrder order,
  required Product part,
}) async {
  final moved = await products.move(
    part.id,
    StockMovement(
      kind: StockMoveKind.usedOnRepair,
      quantity: 1,
      reason: 'Used on ${order.orderNumber}',
      reference: order.id,
      at: DateTime.now(),
    ),
  );
  if (!moved.allowed) return moved;
  try {
    await repairs.addPart(
      order.id,
      PartUse(
        productId: part.id,
        name: part.title,
        quantity: 1,
        unitCost: part.costPrice,
        at: DateTime.now(),
      ),
    );
  } catch (_) {
    // The job did not take it, so the part is still in the drawer: back on
    // the shelf, or the count is one short with nothing to say where it went.
    await products.returnStock(
      part.id,
      quantity: 1,
      reason: 'Not fitted on ${order.orderNumber}',
      reference: order.id,
    );
    rethrow;
  }
  return moved;
}
