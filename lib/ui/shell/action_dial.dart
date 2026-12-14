import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import '../screens/dashboard/dashboard_screen.dart' show startQuickAction;
import '../screens/enquiries/enquiry_form_sheet.dart';
import '../../domain/dashboard/board.dart' show QuickAction;
import '../theme/forest.dart';
import '../widgets/press_dip.dart';

/// THE + IN THE MIDDLE OF THE BAR (owner's pick, 2026-12-07)
///
/// Tap it and the four counter jobs spring out on a half circle round it:
/// Enquiry, New repair, New sale (lime, the main one) and Buy phone. Or press
/// and slide straight onto one: it grows, its name shows above, and letting
/// go opens it. Letting go anywhere else closes the menu. The + turns into
/// an x while it is open.
///
/// On a list page the + skips the menu and opens that page's own form
/// straight away ([direct]): Mobiles buys a phone, Repairs starts a job,
/// Sales starts a bill (owner, 2026-12-12). Home keeps the menu.
class ActionDial extends StatefulWidget {
  const ActionDial({super.key, this.direct});

  /// What a tap opens at once; null shows the menu.
  final QuickAction? direct;

  @override
  State<ActionDial> createState() => _ActionDialState();
}

class _DialAction {
  const _DialAction(
    this.key,
    this.icon,
    this.deg,
    this.run, {
    this.main = false,
  });

  final String key;
  final IconData icon;

  /// Where on the half circle, 0 = right, 180 = left.
  final double deg;
  final void Function(BuildContext) run;
  final bool main;

  Offset get offset {
    final a = deg * math.pi / 180;
    return Offset(_radius * math.cos(a), -_radius * math.sin(a));
  }
}

const double _radius = 108;
const double _button = 50;
const double _fab = 58;

final List<_DialAction> _actions = [
  _DialAction('home-enquiry', SolarIconsOutline.chatRoundDots, 170, (c) {
    openEnquirySheet(c);
  }),
  _DialAction('home-new-repair', SolarIconsOutline.sledgehammer, 123, (c) {
    startQuickAction(c, QuickAction.serviceOrder);
  }),
  _DialAction('home-new-sale', SolarIconsOutline.bag4, 57, (c) {
    startQuickAction(c, QuickAction.sale);
  }, main: true),
  _DialAction('home-buy-phone', SolarIconsOutline.handMoney, 10, (c) {
    startQuickAction(c, QuickAction.purchase);
  }),
];

String _label(BuildContext context, _DialAction a) {
  final l10n = context.l10n;
  return switch (a.key) {
    'home-enquiry' => l10n.homeEnquiry,
    'home-new-repair' => l10n.homeNewRepair,
    'home-new-sale' => l10n.newSale,
    _ => l10n.homeBuyPhone,
  };
}

String _directLabel(BuildContext context, QuickAction a) {
  final l10n = context.l10n;
  return switch (a) {
    QuickAction.serviceOrder => l10n.homeNewRepair,
    QuickAction.purchase => l10n.homeBuyPhone,
    _ => l10n.newSale,
  };
}

class _ActionDialState extends State<ActionDial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 200),
  );
  OverlayEntry? _entry;
  int? _hover;
  bool _dragged = false;
  bool _wasOpen = false;
  Offset? _downAt;

  bool get _open => _entry != null;

  @override
  void dispose() {
    _entry?.remove();
    _anim.dispose();
    super.dispose();
  }

  /// The middle of the + on screen.
  Offset _centre() {
    final box = context.findRenderObject() as RenderBox;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _show() {
    if (_open) return;
    HapticFeedback.lightImpact();
    _entry = OverlayEntry(builder: _overlay);
    Overlay.of(context).insert(_entry!);
    _anim.forward(from: 0);
    setState(() {});
  }

  Future<void> _hide() async {
    if (!_open) return;
    _hover = null;
    await _anim.reverse();
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() {});
  }

  void _pick(_DialAction a) {
    _hide();
    a.run(context);
  }

  void _setHover(int? i) {
    if (i == _hover) return;
    if (i != null) HapticFeedback.selectionClick();
    _hover = i;
    _entry?.markNeedsBuild();
  }

  int? _hit(Offset global) {
    final c = _centre();
    for (final (i, a) in _actions.indexed) {
      if ((global - (c + a.offset)).distance < 36) return i;
    }
    return null;
  }

  // Press: open at once. Slide onto an action and let go: it opens. A plain
  // tap leaves the menu open, or closes it if it was open.
  void _down(PointerDownEvent e) {
    _wasOpen = _open;
    _dragged = false;
    _downAt = e.position;
    _show();
  }

  void _move(PointerMoveEvent e) {
    if (_downAt != null && (e.position - _downAt!).distance > 8) {
      _dragged = true;
    }
    if (_dragged) _setHover(_hit(e.position));
  }

  void _up(PointerUpEvent e) {
    final i = _dragged ? _hit(e.position) : null;
    if (i != null) {
      _pick(_actions[i]);
    } else if (_dragged || _wasOpen) {
      _hide();
    }
    _downAt = null;
  }

  Widget _overlay(BuildContext context) {
    final c = _centre();
    final l10n = context.l10n;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final t = _anim.value;
        final spring = Curves.easeOutBack.transform(t);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _hide,
                child: ColoredBox(
                  color: Forest.forest950.withValues(alpha: 0.45 * t),
                ),
              ),
            ),
            // The faint dotted guide the buttons sit on.
            Positioned(
              left: c.dx - _radius - 10,
              top: c.dy - _radius - 10,
              child: IgnorePointer(
                child: Opacity(
                  opacity: t,
                  child: CustomPaint(
                    size: const Size(_radius * 2 + 20, _radius + 20),
                    painter: _ArcPainter(),
                  ),
                ),
              ),
            ),
            for (final (i, a) in _actions.indexed)
              Positioned(
                left: c.dx + a.offset.dx * spring - _button / 2,
                top: c.dy + a.offset.dy * spring - _button / 2,
                child: Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: (0.3 + 0.7 * spring) * (_hover == i ? 1.18 : 1),
                    child: Semantics(
                      button: true,
                      label: _label(context, a),
                      excludeSemantics: true,
                      child: Material(
                        key: Key(a.key),
                        color: Forest.surface,
                        shape: CircleBorder(
                          side: _hover == i
                              ? const BorderSide(
                                  color: Forest.forest900,
                                  width: 3,
                                )
                              : BorderSide.none,
                        ),
                        elevation: 6,
                        shadowColor: Colors.black38,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _pick(a),
                          child: SizedBox(
                            width: _button,
                            height: _button,
                            child: Icon(
                              a.icon,
                              size: 24,
                              color: Forest.forest900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // The name of the one under the finger, above the arc.
            if (_hover != null)
              Positioned(
                left: 0,
                right: 0,
                top: c.dy - _radius - 74,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Forest.forest900,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _label(context, _actions[_hover!]),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Forest.onForest,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            // The + itself, drawn again above the scrim so it can close.
            Positioned(
              left: c.dx - _fab / 2,
              top: c.dy - _fab / 2,
              child: _FabFace(
                turn: t,
                tooltip: l10n.homeCloseMenu,
                onTap: _hide,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The dock is under the keyboard while one is up; the + is not left
    // floating over the keys on its own (seen on Search, 2026-12-08).
    if (MediaQuery.viewInsetsOf(context).bottom > 0 && !_open) {
      return const SizedBox.shrink();
    }
    final direct = widget.direct;
    if (direct != null) {
      return Semantics(
        button: true,
        label: _directLabel(context, direct),
        excludeSemantics: true,
        child: GestureDetector(
          key: Key('dock-plus-${direct.name}'),
          onTap: () {
            HapticFeedback.lightImpact();
            startQuickAction(context, direct);
          },
          child: _FabFace(turn: 0, tooltip: _directLabel(context, direct)),
        ),
      );
    }
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: (_) => _downAt = null,
      child: Semantics(
        button: true,
        expanded: _open,
        label: l10n.homeStartNew,
        onTap: _open ? _hide : _show,
        excludeSemantics: true,
        child: KeyedSubtree(
          key: const Key('home-actions'),
          child: _FabFace(turn: 0, tooltip: l10n.homeStartNew),
        ),
      ),
    );
  }
}

/// The lime round button with a + that turns into an x.
class _FabFace extends StatelessWidget {
  const _FabFace({required this.turn, required this.tooltip, this.onTap});

  final double turn;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: _fab,
      height: _fab,
      decoration: BoxDecoration(
        color: Forest.lime,
        shape: BoxShape.circle,
        border: Border.all(color: Forest.canvas, width: 5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x400C1D13),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Transform.rotate(
        angle: Curves.easeOutBack.transform(turn) * math.pi / 4,
        // Not Solar's `plus`: in solar_icons 0.2.0 that name draws a
        // plus-minus square (seen on the phone, 2026-12-07).
        child: const Icon(
          SolarIconsOutline.addCircle,
          size: 30,
          color: Forest.forest900,
        ),
      ),
    );
    // The press every button has (owner, 2026-12-14).
    final pressed = PressDip(child: face);
    return Tooltip(
      message: tooltip,
      child: onTap == null
          ? pressed
          : GestureDetector(onTap: onTap, child: pressed),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, _radius + 10),
      radius: _radius,
    );
    // Dots along the half circle.
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final a = math.pi + math.pi * i / steps;
      final p = rect.center + Offset(math.cos(a), math.sin(a)) * _radius;
      canvas.drawCircle(p, 0.9, paint..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
