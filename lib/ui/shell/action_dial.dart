import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import '../screens/dashboard/dashboard_screen.dart' show startQuickAction;
import '../screens/enquiries/enquiry_form_sheet.dart';
import '../../domain/dashboard/board.dart' show QuickAction;
import '../theme/green_white.dart';
import '../widgets/press_dip.dart';

/// THE + ABOVE THE BAR, AT THE RIGHT (owner's own drawing, 2026-12-15)
///
/// Tap it and the five counter jobs spring out on a quarter circle, up and
/// to the left:
/// Enquiry, New repair, New sale (the main one, in the middle), Buy phone and
/// Expense. Each has its name beside it, on the outside of the arc, the whole
/// time the menu is open (owner, 2026-12-20: icons alone were guesswork).
/// Tap a job or its name. Or press and slide straight onto one: it grows, its
/// name turns dark, and letting go opens it. Letting go anywhere else closes
/// the menu. The + turns into an x while it is open.
///
/// On a list page the + skips the menu and opens that page's own form
/// straight away ([direct]): Mobiles buys a phone, Repairs starts a job,
/// Sales starts a bill (owner, 2026-12-12); Expenses, Enquiries, Products,
/// Customers and Suppliers open their own Add (owner, 2026-12-20). Home
/// keeps the menu.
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

  /// Where on the quarter circle, 90 = straight up, 180 = left.
  final double deg;
  final void Function(BuildContext) run;
  final bool main;

  /// From the middle of the + towards this job, one long.
  Offset get _way {
    final a = deg * math.pi / 180;
    return Offset(math.cos(a), -math.sin(a));
  }

  Offset get offset => _way * _radius;

  /// Where its name is pinned: just past the button, on the outside of the
  /// arc, so the names fan out and never sit on another button.
  Offset get labelOffset => _way * (_radius + _button / 2 + 6);

  /// Which point of the name sits on [labelOffset], as a share of its size:
  /// straight up is its bottom middle, straight left its right middle.
  Offset get labelPull => Offset((1 - _way.dx) / 2, (1 - _way.dy) / 2);
}

/// Five buttons on the quarter circle stand 68 apart at this size.
const double _radius = 176;
const double _button = 50;

/// A name is at most this wide; a longer one (Tamil, big letters) shrinks.
/// Any wider and the two top names could touch.
const double _labelWidth = 84;

/// The + is this big, and the shell leaves this much room for it.
const double kActionButtonSize = 56;
const double _fab = kActionButtonSize;
const _fabShape = BorderRadius.all(Radius.circular(16));
const _fabShadow = [
  BoxShadow(color: Color(0x24000000), blurRadius: 16, offset: Offset(0, 6)),
];

final List<_DialAction> _actions = [
  _DialAction('home-enquiry', SolarIconsOutline.chatRoundDots, 180, (c) {
    openEnquirySheet(c);
  }),
  _DialAction('home-new-repair', SolarIconsOutline.sledgehammer, 157.5, (c) {
    startQuickAction(c, QuickAction.serviceOrder);
  }),
  _DialAction('home-new-sale', SolarIconsOutline.bag4, 135, (c) {
    startQuickAction(c, QuickAction.sale);
  }, main: true),
  _DialAction('home-buy-phone', SolarIconsOutline.handMoney, 112.5, (c) {
    startQuickAction(c, QuickAction.purchase);
  }),
  // Anyone can add an expense (the Expenses page's own Add has no role
  // check), so no role check here either.
  _DialAction('home-expense', SolarIconsOutline.banknote, 90, (c) {
    startQuickAction(c, QuickAction.expense);
  }),
];

String _label(BuildContext context, _DialAction a) {
  final l10n = context.l10n;
  return switch (a.key) {
    'home-enquiry' => l10n.homeEnquiry,
    'home-new-repair' => l10n.homeNewRepair,
    'home-new-sale' => l10n.newSale,
    'home-expense' => l10n.navDialExpense,
    _ => l10n.homeBuyPhone,
  };
}

String _directLabel(BuildContext context, QuickAction a) {
  final l10n = context.l10n;
  return switch (a) {
    QuickAction.serviceOrder => l10n.homeNewRepair,
    QuickAction.purchase => l10n.homeBuyPhone,
    QuickAction.expense => l10n.expenseNew,
    QuickAction.enquiry => l10n.navNewEnquiry,
    QuickAction.product => l10n.navNewProduct,
    QuickAction.customer => l10n.navNewCustomer,
    QuickAction.supplierPurchase => l10n.newPurchase,
    QuickAction.task => l10n.taskAdd,
    QuickAction.supplier => l10n.contactAddSupplier,
    QuickAction.outsidePerson => l10n.contactAddOutside,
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
    // Nothing overlaps: the buttons stand 68 apart on the arc ([_radius]).
    for (final (i, a) in _actions.indexed) {
      if ((global - (c + a.offset)).distance < 34) return i;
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
                  color: GreenWhite.ink.withValues(alpha: 0.45 * t),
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
                        color: GreenWhite.surface,
                        shape: CircleBorder(
                          side: _hover == i
                              ? const BorderSide(
                                  color: GreenWhite.ink,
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
                              color: GreenWhite.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Every job's name, beside it, the whole time the menu is open;
            // the one under a sliding finger turns dark. Kept on the screen
            // on a narrow phone.
            for (final (i, a) in _actions.indexed)
              Positioned.fill(
                child: CustomSingleChildLayout(
                  delegate: _LabelSpot(
                    anchor: c + a.labelOffset * spring,
                    pull: a.labelPull,
                  ),
                  child: Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: ExcludeSemantics(
                      child: GestureDetector(
                        key: Key('${a.key}-label'),
                        onTap: () => _pick(a),
                        child: _DialLabel(
                          text: _label(context, a),
                          dark: _hover == i,
                        ),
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
          child: KeyedSubtree(
            // The guided tour points at this one by name: the key the page's
            // own Add had, where the page had one.
            key: switch (direct) {
              QuickAction.purchase => const Key('mobiles-buy'),
              QuickAction.serviceOrder => const Key('repairs-new'),
              QuickAction.sale => const Key('sales-new'),
              QuickAction.expense => const Key('expenses-new'),
              QuickAction.enquiry => const Key('enquiries-new'),
              QuickAction.product => const Key('products-new'),
              QuickAction.customer => const Key('customers-new'),
              QuickAction.supplierPurchase => const Key('suppliers-new'),
              QuickAction.task => const Key('tasks-new'),
              QuickAction.supplier => const Key('suppliers-add'),
              QuickAction.outsidePerson => const Key('outside-add-person'),
              _ => null,
            },
            child: _FabFace(turn: 0, tooltip: _directLabel(context, direct)),
          ),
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
        label: l10n.navStartNew,
        onTap: _open ? _hide : _show,
        excludeSemantics: true,
        child: KeyedSubtree(
          key: const Key('home-actions'),
          child: _FabFace(turn: 0, tooltip: l10n.navStartNew),
        ),
      ),
    );
  }
}

/// Where a job's name goes: [pull] of its size on [anchor], then moved in
/// just enough to stay on the screen.
class _LabelSpot extends SingleChildLayoutDelegate {
  _LabelSpot({required this.anchor, required this.pull});

  final Offset anchor;
  final Offset pull;

  static const double _edge = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.min(_labelWidth, constraints.maxWidth),
        maxHeight: math.min(40.0, constraints.maxHeight),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = anchor.dx - childSize.width * pull.dx;
    final y = anchor.dy - childSize.height * pull.dy;
    return Offset(
      x.clamp(_edge, math.max(_edge, size.width - _edge - childSize.width)),
      y.clamp(_edge, math.max(_edge, size.height - _edge - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_LabelSpot oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.pull != pull;
}

/// A job's name on the open menu: a small white tag, dark while a sliding
/// finger is on its button.
class _DialLabel extends StatelessWidget {
  const _DialLabel({required this.text, required this.dark});

  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: dark ? GreenWhite.ink : GreenWhite.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      // One line; a long name shrinks rather than running off the phone.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          // The app's own letters: the menu is drawn over the page, where
          // there is no text style to take them from.
          style: TextStyle(
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: dark ? GreenWhite.onNight : GreenWhite.ink,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

/// The green button with a + that turns into an x.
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
      decoration: const BoxDecoration(
        // The owner's green (pick D, 2026-12-15) on every page.
        color: GreenWhite.green,
        borderRadius: _fabShape,
        boxShadow: _fabShadow,
      ),
      child: Transform.rotate(
        angle: Curves.easeOutBack.transform(turn) * math.pi / 4,
        // Not Solar's `plus`: in solar_icons 0.2.0 that name draws a
        // plus-minus square (seen on the phone, 2026-12-07).
        child: const Icon(
          SolarIconsOutline.addCircle,
          size: 26,
          color: GreenWhite.onGreen,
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
    // Dots along the quarter circle, from the left up to the top.
    const steps = 30;
    for (var i = 0; i <= steps; i++) {
      final a = math.pi + math.pi / 2 * i / steps;
      final p = rect.center + Offset(math.cos(a), math.sin(a)) * _radius;
      canvas.drawCircle(p, 0.9, paint..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
