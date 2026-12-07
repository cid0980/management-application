import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'floating_art.dart';
import 'loading.dart';

/// What a list shows when there is nothing in it.
///
/// One shape everywhere — icon, one line, an optional hint — so an empty list
/// looks deliberate rather than broken, and looks the same on every page. A
/// search that found nothing gets the search-off icon, so "nothing here" and
/// "nothing matches what you typed" are told apart at a glance.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.detail,
    this.action,
    this.around,
  });

  final IconData icon;

  /// Small icons that float around [icon]. Left out, they are picked to
  /// suit [icon], so every empty screen gets its own moving picture.
  final List<IconData>? around;

  /// The small icons that go with each big one.
  static List<IconData> companionsFor(IconData icon) => switch (icon) {
    Icons.build_outlined => const [
      Icons.smartphone,
      Icons.schedule,
      Icons.check_circle_outline,
    ],
    Icons.smartphone_outlined => const [
      Icons.currency_rupee,
      Icons.battery_charging_full,
      Icons.qr_code_2,
    ],
    Icons.receipt_long_outlined => const [
      Icons.currency_rupee,
      Icons.shopping_bag_outlined,
      Icons.print_outlined,
    ],
    Icons.people_outline => const [
      Icons.call_outlined,
      Icons.favorite_border,
      Icons.chat_outlined,
    ],
    Icons.chat_bubble_outline => const [
      Icons.call_outlined,
      Icons.smartphone,
      Icons.schedule,
    ],
    Icons.payments_outlined => const [
      Icons.currency_rupee,
      Icons.storefront_outlined,
      Icons.receipt_outlined,
    ],
    Icons.sell_outlined => const [
      Icons.print_outlined,
      Icons.qr_code_2,
      Icons.currency_rupee,
    ],
    Icons.checklist => const [
      Icons.check,
      Icons.schedule,
      Icons.person_outline,
    ],
    Icons.check_circle_outline => const [
      Icons.currency_rupee,
      Icons.thumb_up_outlined,
      Icons.celebration_outlined,
    ],
    Icons.star_outline => const [
      Icons.favorite_border,
      Icons.thumb_up_outlined,
      Icons.chat_outlined,
    ],
    Icons.local_shipping_outlined => const [
      Icons.inventory_2_outlined,
      Icons.currency_rupee,
      Icons.storefront_outlined,
    ],
    Icons.search_off || Icons.search => const [
      Icons.text_fields,
      Icons.qr_code_scanner,
      Icons.filter_alt_outlined,
    ],
    _ => const [
      Icons.inventory_2_outlined,
      Icons.add_circle_outline,
      Icons.auto_awesome_outlined,
    ],
  };
  final String title;
  final String? detail;

  /// A button that gets out of the empty state: "Buy phone", "Try again".
  final Widget? action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // In a fixed space (a page's lower half) it centres when there is room
    // and scrolls when there is not, so a short phone or an open help box
    // never cuts it off. Inside a list it is just its own height.
    builder: (context, box) => box.hasBoundedHeight
        ? SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: _content(context),
            ),
          )
        : _content(context),
  );

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingArt(icon: icon, around: around ?? companionsFor(icon)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (detail != null) ...[
              const SizedBox(height: 6),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// What a page shows when its records could not be read: the reason as the
/// server gave it, and a way to try again. Never an empty list — an empty
/// shelf and a failed read look the same otherwise, and staff read both as
/// "nothing here".
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.title,
    required this.detail,
    this.onRetry,
  });

  final String title;
  final String detail;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.tryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A record page whose record is not in the live list (it is older than the
/// list keeps): asks the server once, with a spinner meanwhile. If it is
/// found, the store notifies and the page draws it; if not, [notFound].
class FetchingRecord extends StatefulWidget {
  const FetchingRecord({
    super.key,
    required this.fetch,
    required this.notFound,
  });

  final Future<Object?> Function() fetch;
  final Widget notFound;

  @override
  State<FetchingRecord> createState() => _FetchingRecordState();
}

class _FetchingRecordState extends State<FetchingRecord> {
  late final Future<Object?> _future = widget.fetch().catchError(
    (Object _) => null,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<Object?>(
    future: _future,
    builder: (context, snap) => snap.connectionState == ConnectionState.done
        ? widget.notFound
        : LoadingWords(first: context.l10n.loadingRecord, record: true),
  );
}
