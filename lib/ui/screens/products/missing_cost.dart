import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart';
import '../../../data/product_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/products/product.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/form_look.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';

/// Products the shop sells with no cost price (owner, 2026-12-24): staff
/// cannot see the cost box, so a product they add saves with cost 0, and its
/// whole selling price counted as profit. Hidden and deleted ones are left
/// out.
List<Product> productsMissingCost(Iterable<Product> products) => [
  for (final p in products)
    if (!p.deleted && !p.hidden && p.costPrice <= 0) p,
];

/// "What did one {product} cost the shop?" The cost typed (above 0, and
/// saved on the product), 0 for Unknown, null when closed.
Future<num?> askProductCost(BuildContext context, Product product) async {
  final repo = context.read<ProductRepository>();
  final cost = await showInputSheet<num>(
    context: context,
    builder: (_) => _CostSheet(product: product),
  );
  if (cost == null || cost <= 0 || !context.mounted) return cost;
  final saved = await guardRun(
    context,
    () =>
        repo.save(product.copyWith(costPrice: cost, updatedAt: DateTime.now())),
  );
  return saved ? cost : null;
}

class _CostSheet extends StatefulWidget {
  const _CostSheet({required this.product});

  final Product product;

  @override
  State<_CostSheet> createState() => _CostSheetState();
}

class _CostSheetState extends State<_CostSheet> {
  final _cost = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.productCostQuestion(widget.product.title)),
      help: l10n.productCostWhy,
      content: BigBox(
        controller: _cost,
        child: TextField(
          key: const Key('product-cost-box'),
          controller: _cost,
          autofocus: true,
          keyboardType: moneyKeyboard,
          inputFormatters: moneyInput(),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          decoration: InputDecoration(
            label: FieldLabel(l10n.productCostLabel),
            prefixIcon: const Icon(Icons.currency_rupee, size: 20),
            errorText: _error,
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('product-cost-unknown'),
          onPressed: () => Navigator.of(context).pop(0),
          child: Text(l10n.productCostUnknown),
        ),
        FilledButton(
          key: const Key('product-cost-save'),
          onPressed: () {
            final cost = asAmount(_cost.text);
            if (cost <= 0) {
              setState(() => _error = l10n.amountNeeded);
              return;
            }
            Navigator.of(context).pop(cost);
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// "3 products have no cost price" on the Products page, for those who may
/// see cost: each one tapped asks its cost.
class MissingCostCard extends StatelessWidget {
  const MissingCostCard({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: const Key('products-missing-cost'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  SolarIconsOutline.tagPrice,
                  size: 18,
                  color: context.shopColors.wait,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.productsMissingCost(products.length),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                HelpButton(
                  title: l10n.productsMissingCost(products.length),
                  body: l10n.productsMissingCostHint,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 2),
            // The first few; each one set makes room for the next.
            for (final p in products.take(5))
              ListTile(
                key: Key('missing-cost-${p.id}'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(p.title),
                subtitle: Text(rupees(p.sellingPrice)),
                trailing: Text(
                  l10n.productCostSet,
                  style: TextStyle(
                    color: context.look.accentInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => askProductCost(context, p),
              ),
          ],
        ),
      ),
    );
  }
}
