import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/forest.dart';
import '../theme/green_white.dart';

import 'input_sheet.dart';
import 'shop_picture.dart';
import 'shop_sound.dart';

import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/auth_state.dart';

import '../../domain/common/contact_links.dart';
import '../../l10n/l10n.dart';
import '../theme/shop_icons.dart';

/// CALL AND WHATSAPP, SIDE BY SIDE
///
/// Ported from the French Mobiles Flutter port, where every customer, repair
/// and enquiry page had them. Two big buttons, the same everywhere: ring the
/// customer, or open WhatsApp with a message already written in the shop's
/// language and signed with the shop's name.
///
/// A record with no usable mobile number still shows the buttons, and says
/// why when tapped — a button that silently does nothing is the one people
/// stop trusting.
class ContactButtons extends StatelessWidget {
  const ContactButtons({super.key, required this.phone, required this.message})
    : beside = false;

  /// Small, beside a number: WhatsApp as a round icon, then Call.
  const ContactButtons.beside({
    super.key,
    required this.phone,
    required this.message,
  }) : beside = true;

  final bool beside;

  final String phone;
  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (beside) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.outlined(
            key: const Key('contact-whatsapp'),
            tooltip: l10n.contactWhatsApp,
            style: IconButton.styleFrom(
              minimumSize: const Size(46, 46),
              foregroundColor: GreenWhite.greenInk,
              side: const BorderSide(color: GreenWhite.greenInk),
            ),
            onPressed: () =>
                openContactLink(context, whatsAppUri(phone, message)),
            icon: const Icon(ShopIcons.whatsapp, size: 21),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            key: const Key('contact-call'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 46),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: const StadiumBorder(),
            ),
            onPressed: () => openContactLink(context, callUri(phone)),
            icon: const Icon(SolarIconsOutline.phone, size: 19),
            label: Text(l10n.contactCall),
          ),
        ],
      );
    }
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: const StadiumBorder(),
    );
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('contact-call'),
            style: style,
            onPressed: () => openContactLink(context, callUri(phone)),
            icon: const Icon(SolarIconsOutline.phone),
            label: Text(l10n.contactCall),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('contact-whatsapp'),
            style: style.copyWith(
              foregroundColor: const WidgetStatePropertyAll(Color(0xFF128C4A)),
              side: const WidgetStatePropertyAll(
                BorderSide(color: Color(0xFF128C4A)),
              ),
            ),
            onPressed: () =>
                openContactLink(context, whatsAppUri(phone, message)),
            icon: const Icon(ShopIcons.whatsapp),
            label: Text(l10n.contactWhatsApp),
          ),
        ),
      ],
    );
  }
}

/// Opens the dialler or WhatsApp, or says why it could not.
Future<void> openContactLink(BuildContext context, Uri? uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  if (uri == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.contactNoNumber)));
    return;
  }
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.contactCouldNotOpen)));
  }
}

/// The shop's name, to sign a message with. Empty rather than an error where
/// nobody is signed in (a screen shown on its own, as in a test).
String shopNameOf(BuildContext context) {
  try {
    return Provider.of<AuthState>(context, listen: false).shopName ?? '';
  } on ProviderNotFoundException {
    return '';
  }
}

/// The short buzz of a swipe reaching its line (see [ShopSound]).
@visibleForTesting
void swipeBuzz() => ShopSound.done();

/// SWIPE TO CALL OR MESSAGE
///
/// A card in a list of people's records (a repair, an enquiry, a customer)
/// slides the way Home's rows do (owner, 2026-12-09: "like the home page"):
/// right rings the customer on green, left opens WhatsApp with [message]
/// already written on dark forest. The colour fills the card's own shape and
/// fades in as it moves; the card goes at most [_max], buzzes once as it
/// crosses the line, and springs back. Nothing is removed.
///
/// With no usable number the card does not slide at all.
class SwipeToContact extends StatelessWidget {
  const SwipeToContact({
    super.key,
    required this.id,
    required this.phone,
    required this.message,
    required this.child,
    this.radius = 16,
    this.outline,
  });

  /// See [SwipeCard.outline].
  final Color? outline;

  /// The record's id, so each card slides on its own.
  final String id;
  final String phone;
  final String Function() message;
  final Widget child;

  /// The card's corners, so the colour under it has the same shape.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // No number to ring: the card, and nothing under it.
    final reachable = callUri(phone) != null;
    return SwipeCard(
      id: id,
      radius: radius,
      outline: outline,
      right: reachable
          ? SwipeAction(
              icon: SolarIconsOutline.phone,
              label: l10n.contactCall,
              run: () => openContactLink(context, callUri(phone)),
            )
          : null,
      left: reachable
          ? SwipeAction(
              icon: ShopIcons.whatsapp,
              label: l10n.contactWhatsApp,
              run: () =>
                  openContactLink(context, whatsAppUri(phone, message())),
            )
          : null,
      child: child,
    );
  }
}

/// What one side of a [SwipeCard] does, and the words under the card.
class SwipeAction {
  const SwipeAction({
    required this.icon,
    required this.label,
    required this.run,
  });

  final IconData icon;
  final String label;
  final VoidCallback run;
}

/// The small grey bar at a card's end that says it can be swiped.
class SwipeGrip extends StatelessWidget {
  const SwipeGrip({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 5,
    height: 22,
    decoration: BoxDecoration(
      color: const Color(0xFFCDE6C4),
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

/// A LIST CARD THAT SLIDES (the owner's swipe, 2026-12-09)
///
/// Right does one thing, left another; the card springs back and stays in the
/// list. Repairs, customers and enquiries ring or write to the person
/// ([SwipeToContact]), as Mobiles does; a bill is printed or sent.
/// With no action on either side it is a still card.
class SwipeCard extends StatefulWidget {
  const SwipeCard({
    super.key,
    required this.id,
    required this.child,
    this.right,
    this.left,
    this.radius = 16,
    this.outline,
  });

  /// The record's id, so each card slides on its own.
  final String id;
  final Widget child;
  final SwipeAction? right;
  final SwipeAction? left;

  /// The card's corners, so the colour under it has the same shape.
  final double radius;

  /// A thin line round the card, for a page as white as the card. It stays
  /// put while the card slides.
  final Color? outline;

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard>
    with SingleTickerProviderStateMixin {
  /// As on Home: how far the card travels for letting go to do something,
  /// and how far it can go at all.
  static const _trigger = 100.0;
  static const _max = 140.0;

  late final AnimationController _back =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
      )..addListener(
        () => setState(
          () => _dx = _from * (1 - Curves.easeOutBack.transform(_back.value)),
        ),
      );

  double _dx = 0;
  double _from = 0;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    _back.stop();
    final before = _dx;
    setState(
      () => _dx = (_dx + d.delta.dx).clamp(
        widget.left == null ? 0.0 : -_max,
        widget.right == null ? 0.0 : _max,
      ),
    );
    // One buzz as the line is crossed on the way out, not on the way back.
    if (before.abs() < _trigger && _dx.abs() >= _trigger) swipeBuzz();
  }

  void _release([DragEndDetails? _]) {
    final dx = _dx;
    _from = dx;
    _back.forward(from: 0);
    if (dx >= _trigger) {
      widget.right?.run();
    } else if (dx <= -_trigger) {
      widget.left?.run();
    }
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.outline;
    if (line == null) return _card(context);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: _card(context),
    );
  }

  Widget _card(BuildContext context) {
    // One surface, as Home's rows are: the card's shape is this clip, and
    // what slides inside it is a flat strip with straight edges, so the
    // colour reads as part of the same card, not a second box under it
    // (owner, 2026-12-09).
    final theme = Theme.of(context);
    final flat = Theme(
      data: theme.copyWith(
        cardTheme: theme.cardTheme.copyWith(
          shape: const RoundedRectangleBorder(),
        ),
      ),
      child: widget.child,
    );
    final toRight = widget.right, toLeft = widget.left;
    if (toRight == null && toLeft == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: flat,
      );
    }
    final right = _dx >= 0;
    const under = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );
    return Semantics(
      key: ValueKey('swipe-${widget.id}'),
      customSemanticsActions: {
        if (toRight != null)
          CustomSemanticsAction(label: toRight.label): toRight.run,
        if (toLeft != null)
          CustomSemanticsAction(label: toLeft.label): toLeft.run,
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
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
                        if (right && toRight != null) ...[
                          Icon(toRight.icon, size: 22, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(toRight.label, style: under),
                        ],
                        const Spacer(),
                        if (!right && toLeft != null) ...[
                          Text(toLeft.label, style: under),
                          const SizedBox(width: 8),
                          Icon(toLeft.icon, size: 22, color: Colors.white),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(_dx, 0),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragUpdate: _drag,
                onHorizontalDragEnd: _release,
                onHorizontalDragCancel: _release,
                child: flat,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// After a sale or a purchase: one tap opens WhatsApp with a thank-you
/// already written; "Not now" closes it. Nothing is sent by itself.
Future<void> offerThankYou(
  BuildContext context, {
  required String phone,
  required String message,
  // A sheet used for a second case gets its own heading: a phone that was
  // not repaired is not "thank you" (fix prompt 113, A6).
  String? title,
  // A drawing above the heading: the sale-done picture after a sale or a
  // purchase (owner, 2026-12-13).
  Picture? picture,
  // One more button beside the message that does not close the sheet:
  // Print declaration after a purchase.
  Widget? extraAction,
  @visibleForTesting
  Future<void> Function(BuildContext context, Uri uri) open = openContactLink,
}) async {
  final uri = whatsAppUri(phone, message);
  if (uri == null || !context.mounted) return;
  final send = await showInputSheet<bool>(
    context: context,
    builder: (sheet) => InputSheet(
      picture: picture == null ? null : ShopPicture(picture, width: 180),
      title: Text(title ?? sheet.l10n.thankYouTitle),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(sheet).pop(false),
          child: Text(sheet.l10n.notNow),
        ),
        ?extraAction,
        FilledButton.icon(
          key: const Key('thank-you-send'),
          onPressed: () => Navigator.of(sheet).pop(true),
          icon: const Icon(ShopIcons.whatsapp),
          label: Text(sheet.l10n.sendOnWhatsApp),
        ),
      ],
    ),
  );
  if (send == true && context.mounted) await open(context, uri);
}
