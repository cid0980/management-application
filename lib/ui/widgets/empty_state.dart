import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'floating_art.dart';
import 'loading.dart';
import '../theme/shop_icons.dart';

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
    SolarIconsOutline.sledgehammer => const [
      SolarIconsOutline.smartphone,
      SolarIconsOutline.clockCircle,
      SolarIconsOutline.checkCircle,
    ],
    SolarIconsOutline.smartphone => const [
      Icons.currency_rupee,
      SolarIconsOutline.batteryCharge,
      SolarIconsOutline.qrCode,
    ],
    SolarIconsOutline.billList => const [
      Icons.currency_rupee,
      SolarIconsOutline.bag,
      SolarIconsOutline.printer,
    ],
    SolarIconsOutline.usersGroupRounded => const [
      SolarIconsOutline.phone,
      SolarIconsOutline.heart,
      SolarIconsOutline.chatRoundDots,
    ],
    SolarIconsOutline.chatRoundDots => const [
      SolarIconsOutline.phone,
      SolarIconsOutline.smartphone,
      SolarIconsOutline.clockCircle,
    ],
    SolarIconsOutline.banknote => const [
      Icons.currency_rupee,
      SolarIconsOutline.shop_2,
      SolarIconsOutline.bill,
    ],
    SolarIconsOutline.tagPrice => const [
      SolarIconsOutline.printer,
      SolarIconsOutline.qrCode,
      Icons.currency_rupee,
    ],
    SolarIconsOutline.checklist => const [
      SolarIconsOutline.checkCircle,
      SolarIconsOutline.clockCircle,
      SolarIconsOutline.user,
    ],
    SolarIconsOutline.checkCircle => const [
      Icons.currency_rupee,
      SolarIconsOutline.like,
      SolarIconsOutline.confetti,
    ],
    SolarIconsOutline.star => const [
      SolarIconsOutline.heart,
      SolarIconsOutline.like,
      SolarIconsOutline.chatRoundDots,
    ],
    SolarIconsOutline.delivery => const [
      SolarIconsOutline.boxMinimalistic,
      Icons.currency_rupee,
      SolarIconsOutline.shop_2,
    ],
    SolarIconsOutline.magnifier || SolarIconsOutline.magnifier => const [
      SolarIconsOutline.text,
      ShopIcons.scan,
      SolarIconsOutline.filter,
    ],
    _ => const [
      SolarIconsOutline.boxMinimalistic,
      SolarIconsOutline.addCircle,
      SolarIconsOutline.magicStick_3,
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
            Icon(
              SolarIconsOutline.cloudCross,
              size: 48,
              color: theme.colorScheme.error,
            ),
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
                icon: const Icon(SolarIconsOutline.refresh),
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
