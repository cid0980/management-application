import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/forest.dart';

import 'input_sheet.dart';
import 'shop_picture.dart';
import 'shop_sound.dart';

import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/auth_state.dart';

import '../../domain/common/contact_links.dart';
import '../../l10n/l10n.dart';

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
  const ContactButtons({super.key, required this.phone, required this.message});

  final String phone;
  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
            icon: const Icon(SolarIconsOutline.chatRoundDots),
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
class SwipeToContact extends StatefulWidget {
  const SwipeToContact({
    super.key,
    required this.id,
    required this.phone,
    required this.message,
    required this.child,
    this.radius = 16,
    this.outline,
  });

  /// A thin line round the card, for a page as white as the card. It stays
  /// put while the card slides.
  final Color? outline;

  /// The record's id, so each card slides on its own.
  final String id;
  final String phone;
  final String Function() message;
  final Widget child;

  /// The card's corners, so the colour under it has the same shape.
  final double radius;

  @override
  State<SwipeToContact> createState() => _SwipeToContactState();
}

class _SwipeToContactState extends State<SwipeToContact>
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
    setState(() => _dx = (_dx + d.delta.dx).clamp(-_max, _max));
    // One buzz as the line is crossed on the way out, not on the way back.
    if (before.abs() < _trigger && _dx.abs() >= _trigger) swipeBuzz();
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

  void _call() => openContactLink(context, callUri(widget.phone));
  void _whatsApp() =>
      openContactLink(context, whatsAppUri(widget.phone, widget.message()));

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
    if (callUri(widget.phone) == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: flat,
      );
    }
    final l10n = context.l10n;
    final right = _dx >= 0;
    const under = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );
    return Semantics(
      key: ValueKey('swipe-${widget.id}'),
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.contactCall): _call,
        CustomSemanticsAction(label: l10n.contactWhatsApp): _whatsApp,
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
                        if (right) ...[
                          const Icon(
                            SolarIconsOutline.phone,
                            size: 22,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(l10n.contactCall, style: under),
                        ],
                        const Spacer(),
                        if (!right) ...[
                          Text(l10n.contactWhatsApp, style: under),
                          const SizedBox(width: 8),
                          const Icon(
                            SolarIconsOutline.chatRoundDots,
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
          icon: const Icon(SolarIconsOutline.chatRoundDots),
          label: Text(sheet.l10n.sendOnWhatsApp),
        ),
      ],
    ),
  );
  if (send == true && context.mounted) await open(context, uri);
}
