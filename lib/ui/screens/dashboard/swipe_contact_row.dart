import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/common/contact_links.dart';
import '../../../l10n/l10n.dart';
import '../../theme/forest.dart';
import '../../theme/green_white.dart';
import '../../widgets/shop_sound.dart';
import '../../theme/shop_icons.dart';

/// A customer row you swipe: right to call, left to open their WhatsApp chat
/// (the owner's pick on 2026-12-07, "like Samsung Contacts").
///
/// The row has no call button of its own; a small grip bar at its end shows
/// it moves. Let go before the line and it springs back with nothing done.
/// Screen readers get Call and WhatsApp as actions on the row instead.
class SwipeContactRow extends StatefulWidget {
  const SwipeContactRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.phone,
    this.message = '',
    this.onTap,
    this.divider = false,
  });

  final String title;
  final String subtitle;
  final String phone;

  /// Typed into the WhatsApp chat ready to send ("Your phone is ready").
  final String message;

  /// A plain tap: opens the record the row is about.
  final VoidCallback? onTap;

  /// A line under the row, for every row but the last in a card.
  final bool divider;

  @override
  State<SwipeContactRow> createState() => _SwipeContactRowState();
}

class _SwipeContactRowState extends State<SwipeContactRow>
    with SingleTickerProviderStateMixin {
  /// How far the row has to travel for letting go to do something.
  static const _trigger = 100.0;
  static const _max = 140.0;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..addListener(() => setState(() => _dx = _from * (1 - _ease(_back.value))));

  double _dx = 0;
  double _from = 0;

  static double _ease(double t) => Curves.easeOutBack.transform(t);

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    _back.stop();
    final before = _dx;
    setState(() => _dx = (_dx + d.delta.dx).clamp(-_max, _max));
    // One tick as the line is crossed, either way: the hand knows it is set.
    if ((before.abs() < _trigger) != (_dx.abs() < _trigger)) {
      ShopBuzz.pass();
    }
  }

  void _release([DragEndDetails? _]) {
    final dx = _dx;
    _from = dx;
    _back.forward(from: 0);
    if (dx >= _trigger) {
      _call();
    } else if (dx <= -_trigger) {
      _whatsApp();
    }
  }

  Future<void> _open(Uri? uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (uri == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.homeNoNumber)));
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.homeCouldNotOpen)));
    }
  }

  void _call() => _open(callUri(widget.phone));
  void _whatsApp() => _open(whatsAppUri(widget.phone, widget.message));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final right = _dx >= 0;
    const under = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );
    return Semantics(
      label: '${widget.title}, ${widget.subtitle}',
      hint: l10n.homeSwipeHint,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.homeCall): _call,
        CustomSemanticsAction(label: l10n.homeWhatsApp): _whatsApp,
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: widget.divider
              ? const Border(bottom: BorderSide(color: GreenWhite.line))
              : null,
        ),
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: (_dx.abs() / 60).clamp(0.0, 1.0),
                  child: ColoredBox(
                    color: right ? Forest.stepOk : Forest.forest900,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          if (right) ...[
                            const Icon(
                              SolarIconsOutline.phone,
                              size: 22,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(l10n.homeCall, style: under),
                          ],
                          const Spacer(),
                          if (!right) ...[
                            Text(l10n.homeWhatsApp, style: under),
                            const SizedBox(width: 8),
                            const Icon(
                              ShopIcons.whatsapp,
                              size: 22,
                              color: Colors.white,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(_dx, 0),
                child: Material(
                  color: GreenWhite.surface,
                  // Keep the page's text style (Home's board line height).
                  textStyle: DefaultTextStyle.of(context).style,
                  child: InkWell(
                    onTap: widget.onTap,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: _drag,
                      onHorizontalDragEnd: _release,
                      onHorizontalDragCancel: _release,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: GreenWhite.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.subtitle,
                                    // One line, as on the board.
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: GreenWhite.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // The grip: says "this moves" without words.
                            Container(
                              width: 6,
                              height: 24,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCDE6C4),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
