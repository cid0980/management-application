import 'package:solar_icons/solar_icons.dart';

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../../data/signatures.dart';
import 'shop_photo_image.dart';
import '../theme/form_look.dart';
import '../theme/green_white.dart';

/// A SIGNATURE
///
/// A second-hand purchase is a legal declaration, so the seller signs it with
/// a finger. The strokes are kept as a list and painted with a CustomPainter,
/// which is what lets the last one be taken back and the whole turned into a
/// PNG for the record and the printed form.

/// A pan that wins as soon as the finger touches down, so nothing around the
/// paper ever takes the stroke.
class _InkPanRecognizer extends PanGestureRecognizer {
  _InkPanRecognizer() {
    dragStartBehavior = DragStartBehavior.down;
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.strokes);

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 1.6, Paint()..color = Colors.black);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokePainter oldDelegate) => true;
}

/// The signature as a transparent PNG data URL, or null when it could not be
/// drawn.
///
/// Twice the screen size: sharp enough to print. Drawn smaller when it would
/// weigh more than storage takes ([kMaxSignatureBytes]).
Future<String?> _toDataUrl(List<List<Offset>> strokes, Size size) async {
  Uint8List? png;
  for (final ratio in const [2.0, 1.0]) {
    final recorder = ui.PictureRecorder();
    _StrokePainter(strokes).paint(Canvas(recorder)..scale(ratio), size);
    final image = await recorder.endRecording().toImage(
      (size.width * ratio).round(),
      (size.height * ratio).round(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    png = data?.buffer.asUint8List();
    if (png == null || png.length <= kMaxSignatureBytes) break;
  }
  return png == null ? null : 'data:image/png;base64,${base64Encode(png)}';
}

/// THE SIGNATURE ON A FORM: A PREVIEW, SIGNED FULL SCREEN
///
/// Signing on a pad inside a long scrolling form put the line away from the
/// finger: the page moved under it — the keyboard closing as the pad was
/// touched, the form scrolling to a field — and the stroke landed where the
/// pad used to be. So the form only shows the signature (or "Tap to sign"),
/// and signing happens on a page of its own: nothing scrolls, no keyboard,
/// a big paper, undo and Done.
class SignatureField extends StatelessWidget {
  const SignatureField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.heading,
    this.required = false,
    this.error,
  });

  /// A PNG data URL, a marker that a signature is on record, or null.
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;

  /// The form's own heading in place of the plain name over the box.
  final Widget? heading;
  final bool required;
  final String? error;

  /// Tests only: signs without drawing.
  @visibleForTesting
  static Future<String?> Function(BuildContext context)? debugSigner;

  Future<void> _sign(BuildContext context) async {
    final signer = debugSigner;
    final title = label ?? context.l10n.signatureLabel;
    final signed = signer != null
        ? await signer(context)
        : await signFullScreen(context, title: title);
    if (signed != null) onChanged(signed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final v = value ?? '';
    final signed = v.isNotEmpty;
    final png = signatureFromDataUrl(v);
    final bad = error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child:
                  heading ??
                  Text.rich(
                    TextSpan(
                      text: label ?? l10n.signatureLabel,
                      children: [
                        if (required)
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                      ],
                    ),
                    style: theme.textTheme.titleSmall,
                  ),
            ),
            if (signed)
              TextButton.icon(
                key: const Key('signature-clear'),
                onPressed: () => onChanged(null),
                icon: const Icon(SolarIconsOutline.refresh),
                label: Text(l10n.signatureClear),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Material(
          color: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: bad
                  ? theme.colorScheme.error
                  : signed
                  // Black once signed: green is the main button's (owner,
                  // 2026-12-29).
                  ? context.look.greenWhite
                        ? context.look.ink
                        : context.look.brand
                  : context.look.greenWhite
                  ? context.look.line
                  : AppTheme.border,
              width: bad || signed ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('signature-pad'),
            onTap: () => _sign(context),
            child: SizedBox(
              height: 140,
              child: png != null
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.memory(png, fit: BoxFit.contain),
                    )
                  : v.startsWith('fs://')
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: ShopPhotoImage(v, fit: BoxFit.contain),
                    )
                  : _OnTheLine(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              signed
                                  ? SolarIconsBold.checkCircle
                                  : SolarIconsOutline.pen2,
                              color: signed
                                  ? context.shopColors.good
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            // Wraps in a narrow box: Hindi's words are long.
                            Flexible(
                              child: Text(
                                signed
                                    ? l10n.signatureOnRecord
                                    : l10n.signatureTapToSign,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
        // Board "Sign A" (owner, 2026-12-21): the box is the one way in;
        // the "Sign full screen" button under it did the same and is gone.
        if (bad)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

/// The words in an unsigned box, over a line to sign on, as on paper
/// (owner's drawing, 2026-12-29).
class _OnTheLine extends StatelessWidget {
  const _OnTheLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PositionedDirectional(
        start: 24,
        end: 24,
        bottom: 30,
        child: Container(height: 1.5, color: context.look.stepOff),
      ),
      Center(child: child),
    ],
  );
}

/// A page of its own for signing: paper that does not move, Cancel, undo
/// and Done. Returns the signature as a PNG data URL, or null if left unsigned.
Future<String?> signFullScreen(BuildContext context, {required String title}) {
  // No keyboard up while signing: it closing mid-stroke moves the page.
  FocusManager.instance.primaryFocus?.unfocus();
  // Opened from a green and white form, the page is green and white too.
  final green = context.look.greenWhite;
  final calm = context.look.calm;
  return Navigator.of(context, rootNavigator: true).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => green
          ? GreenWhiteForm(
              calm: calm,
              child: _SignPage(title: title),
            )
          : _SignPage(title: title),
    ),
  );
}

class _SignPage extends StatefulWidget {
  const _SignPage({required this.title});

  final String title;

  @override
  State<_SignPage> createState() => _SignPageState();
}

/// Cancel on top, white paper, and undo and Done at the bottom where a thumb
/// reaches them (owner, 2026-12-22; Undo and Done moved down 29 Dec, one-hand
/// review: "All as you suggest").
class _SignPageState extends State<_SignPage> {
  final List<List<Offset>> _strokes = [];
  Size _paper = Size.zero;
  bool _saving = false;

  Future<void> _done() async {
    setState(() => _saving = true);
    String? signature;
    try {
      signature = await _toDataUrl(_strokes, _paper);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted && signature != null) Navigator.of(context).pop(signature);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _top(context),
            Expanded(child: _paperView(context)),
            _bottom(context),
          ],
        ),
      ),
    );
  }

  /// The words' look: from the theme, so they keep the app's own letters.
  TextStyle _letters(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!;

  ButtonStyle _word(BuildContext context) => TextButton.styleFrom(
    backgroundColor: GreenWhite.soft,
    disabledBackgroundColor: GreenWhite.surfaceMuted,
    foregroundColor: const Color(0xFF1F7A10),
    side: const BorderSide(color: GreenWhite.edge),
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.symmetric(horizontal: 18),
    textStyle: _letters(context)
        .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
  );

  /// Cancel and the page's name.
  Widget _top(BuildContext context) {
    final l10n = context.l10n;
    final cancel = TextButton(
      key: const Key('signature-close'),
      style: _word(context),
      onPressed: () => Navigator.of(context).pop(),
      child: Text(l10n.cancel),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          cancel,
          Expanded(
            child: Text(
              l10n.signaturePageTitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          // As wide as Cancel, so the name stays in the middle.
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: ExcludeSemantics(
              child: TextButton(
                style: _word(context),
                onPressed: null,
                child: Text(l10n.cancel),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Undo and Done, low on the page for the thumb.
  Widget _bottom(BuildContext context) {
    final l10n = context.l10n;
    final round = IconButton.styleFrom(
      backgroundColor: GreenWhite.surfaceMuted,
      disabledBackgroundColor: GreenWhite.surfaceMuted,
      foregroundColor: AppTheme.text,
      side: const BorderSide(color: GreenWhite.edge),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        children: [
          IconButton(
            key: const Key('signature-undo'),
            tooltip: l10n.signatureUndo,
            style: round,
            onPressed: _strokes.isEmpty || _saving
                ? null
                : () => setState(_strokes.removeLast),
            icon: const Icon(SolarIconsOutline.undoLeftRound, size: 26),
          ),
          const Spacer(),
          TextButton(
            key: const Key('signature-done'),
            style: _word(context).copyWith(
              textStyle: WidgetStatePropertyAll(
                _letters(context)
                    .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            onPressed: _strokes.isEmpty || _saving ? null : _done,
            child: Text(l10n.signatureDone),
          ),
        ],
      ),
    );
  }

  Widget _paperView(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return LayoutBuilder(
      key: const Key('signature-full-pad'),
      builder: (context, box) {
        _paper = box.biggest;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 32,
                right: 32,
                bottom: 20,
                child: Column(
                  children: [
                    Divider(
                      height: 1,
                      thickness: 1.5,
                      color: context.look.line,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: muted),
                    ),
                  ],
                ),
              ),
              if (_strokes.isEmpty)
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(SolarIconsOutline.pen2, color: muted),
                      const SizedBox(width: 8),
                      Flexible(child: Text(l10n.signatureHint)),
                    ],
                  ),
                ),
              // Claims the finger the moment it lands.
              RawGestureDetector(
                key: const Key('signature-pad'),
                behavior: HitTestBehavior.opaque,
                gestures: {
                  _InkPanRecognizer:
                      GestureRecognizerFactoryWithHandlers<_InkPanRecognizer>(
                        _InkPanRecognizer.new,
                        (r) {
                          r.onStart = (d) {
                            if (_saving) return;
                            setState(() => _strokes.add([d.localPosition]));
                          };
                          r.onUpdate = (d) {
                            if (_saving || _strokes.isEmpty) return;
                            setState(() => _strokes.last.add(d.localPosition));
                          };
                        },
                      ),
                },
                child: CustomPaint(painter: _StrokePainter(_strokes)),
              ),
            ],
          ),
        );
      },
    );
  }
}
