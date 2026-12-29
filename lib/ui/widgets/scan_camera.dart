import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import '../theme/form_look.dart';
import 'field_help.dart';
import '../theme/green_white.dart';

/// Opens a scanning page over everything, the whole screen for the camera.
Future<T?> openScanCamera<T>(BuildContext context, WidgetBuilder builder) =>
    Navigator.of(context, rootNavigator: true).push<T>(
      PageRouteBuilder<T>(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (context, _, _) => GreenWhitePage(child: builder(context)),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );

/// THE CAMERA EVERY SCAN BUTTON OPENS
///
/// The owner's pick B (2026-12-19): the picture fills the screen, as in the
/// phone's own camera, with white corners where the code goes, green for a
/// moment when one is read. It reads by itself. How to do it is behind the
/// (i) at the top (owner, 2026-12-29). Close, torch, zoom and the gallery are here; what a code means
/// and when the page closes is the caller's, through [onDetect].
class ScanCamera extends StatefulWidget {
  const ScanCamera({
    super.key,
    required this.controller,
    required this.onDetect,
    required this.noCamera,
    this.title,
    this.typed,
    this.panel,
    this.help,
    this.read = 0,
    this.wide = false,
  }) : assert(typed == null || panel == null);

  final MobileScannerController controller;

  /// What the camera read, or a photo from the gallery.
  final ValueChanged<BarcodeCapture> onDetect;

  /// Said where the picture would be, when there is no camera to use.
  final String noCamera;

  /// The words under the frame; "Point at the code" when null.
  final String? title;

  /// Where to point it and what comes next, behind the (i) at the top.
  final String? help;

  /// How many codes were read so far: the frame turns green for a moment
  /// each time it grows.
  final int read;

  /// A low, wide frame, the shape of a printed barcode; a QR code's is taller.
  final bool wide;

  /// A number typed instead of scanned: puts a typing box at the bottom.
  final ValueChanged<String>? typed;

  /// Under the picture, on white, when a scan has more to show than one code.
  final Widget? panel;

  @override
  State<ScanCamera> createState() => _ScanCameraState();
}

class _ScanCameraState extends State<ScanCamera>
    with SingleTickerProviderStateMixin {
  /// Green for as long as this runs.
  late final AnimationController _justRead = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didUpdateWidget(ScanCamera old) {
    super.didUpdateWidget(old);
    if (widget.read > old.read) _justRead.forward(from: 0);
  }

  final _number = TextEditingController();
  bool _near = false;
  bool _picking = false;
  String? _note;

  /// The camera's zoom runs from 0 to 1, not in times. This is twice as near
  /// on a phone whose zoom goes up to 8 or 10 times, as most do.
  static const _twice = 0.56;

  @override
  void dispose() {
    _justRead.dispose();
    _number.dispose();
    super.dispose();
  }

  Future<void> _zoom(bool near) async {
    try {
      await widget.controller.setZoomScale(near ? _twice : 0);
      if (mounted) setState(() => _near = near);
    } catch (_) {
      // This camera cannot zoom: it stays as it is.
    }
  }

  Future<void> _torch() async {
    try {
      await widget.controller.toggleTorch();
    } catch (_) {
      // No torch on this camera.
    }
  }

  /// A photo already on the phone: the code in it is read the same way.
  Future<void> _fromGallery() async {
    if (_picking) return;
    _picking = true;
    final none = context.l10n.scanPhotoNoCode;
    try {
      final photo = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (photo == null) return;
      final found = await widget.controller.analyzeImage(photo.path);
      if (!mounted) return;
      final read = found != null && found.barcodes.isNotEmpty;
      setState(() => _note = read ? null : none);
      if (read) widget.onDetect(found);
    } catch (_) {
      // The gallery did not open, or the photo could not be read.
      if (mounted) setState(() => _note = none);
    } finally {
      _picking = false;
    }
  }

  void _submit() {
    final number = _number.text.trim();
    if (number.isNotEmpty) widget.typed?.call(number);
  }

  @override
  Widget build(BuildContext context) {
    final panel = widget.panel;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        // The picture stays still; only the typing box moves up.
        resizeToAvoidBottomInset: false,
        body: panel == null
            ? _picture(context)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _picture(context)),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                    ),
                    child: Material(
                      color: GreenWhite.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      child: SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: panel,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _picture(BuildContext context) {
    // The camera is beside what listens to it, never inside: it says
    // "starting" while it is being built, and a listener around it would be
    // asked to build again in the middle of its own build.
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: widget.controller,
          onDetect: widget.onDetect,
          placeholderBuilder: (_) => const ColoredBox(color: Colors.black),
          errorBuilder: (context, error) => ColoredBox(
            color: Colors.black,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  widget.noCamera,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ),
          ),
        ),
        _controls(context),
      ],
    );
  }

  Widget _controls(BuildContext context) {
    final l10n = context.l10n;
    final typing = widget.typed != null;
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: widget.controller,
      builder: (context, camera, _) {
        final working = camera.error == null;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (working)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _justRead,
                  builder: (_, _) => CustomPaint(
                    painter: _Corners(
                      wide: widget.wide,
                      color: _justRead.isAnimating
                          ? GreenWhite.green
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            Align(
              alignment: const Alignment(0, 0.45),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _Words(
                  _note ?? (working ? widget.title ?? l10n.scanPoint : null),
                ),
              ),
            ),
            SafeArea(
              bottom: widget.panel == null,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CameraRound(
                          key: const Key('scan-close'),
                          tooltip: l10n.cancel,
                          icon: SolarIconsOutline.closeCircle,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const Spacer(),
                        if (widget.help case final words?) ...[
                          CameraHelp(
                            title: widget.title ?? l10n.scanPoint,
                            body: words,
                          ),
                          const SizedBox(width: 10),
                        ],
                        if (!typing) ...[
                          CameraRound(
                            key: const Key('scan-photos'),
                            tooltip: l10n.photoChoose,
                            icon: SolarIconsOutline.gallery,
                            onTap: _fromGallery,
                          ),
                          const SizedBox(width: 10),
                        ],
                        if (working)
                          CameraRound(
                            key: const Key('scan-torch'),
                            tooltip: l10n.scanTorch,
                            icon: camera.torchState == TorchState.on
                                ? SolarIconsBold.flashlightOn
                                : SolarIconsOutline.flashlight,
                            onTap: _torch,
                          ),
                      ],
                    ),
                    const Spacer(),
                    if (working) _Zoom(near: _near, onPick: _zoom),
                    if (typing)
                      Padding(
                        padding: EdgeInsets.only(
                          top: 14,
                          bottom: MediaQuery.viewInsetsOf(context).bottom,
                        ),
                        child: _typingBox(context),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _typingBox(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: GreenWhite.surface,
      shape: const StadiumBorder(),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            const SizedBox(width: 18),
            const Icon(
              SolarIconsOutline.keyboard,
              size: 20,
              color: GreenWhite.inkMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const Key('scan-type'),
                controller: _number,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.search,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(fontSize: 15, color: GreenWhite.ink),
                decoration: InputDecoration(
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: l10n.scanTypeNumber,
                  hintMaxLines: 1,
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    color: GreenWhite.inkMuted,
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            // The gallery until something is typed, then "look it up".
            ValueListenableBuilder(
              valueListenable: _number,
              builder: (context, number, _) {
                final typed = number.text.trim().isNotEmpty;
                return Padding(
                  padding: const EdgeInsets.all(5),
                  child: CameraRound(
                    key: Key(typed ? 'scan-type-go' : 'scan-photos'),
                    tooltip: typed ? l10n.lookItUp : l10n.photoChoose,
                    icon: typed
                        ? SolarIconsOutline.magnifier
                        : SolarIconsOutline.gallery,
                    color: GreenWhite.green,
                    onTap: typed ? _submit : _fromGallery,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// White words on a dark pill, readable over any picture.
class _Words extends StatelessWidget {
  const _Words(this.text);

  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xCC000000),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              text!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        );
}

/// A round dark button over a camera's picture.
class CameraRound extends StatelessWidget {
  const CameraRound({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.color = const Color(0x99000000),
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 22, color: Colors.white),
        ),
      ),
    ),
  );
}

/// The (i) on a camera: the same round button as the torch, opening the
/// words that used to stand on the picture.
class CameraHelp extends StatelessWidget {
  const CameraHelp({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0x99000000),
    shape: const CircleBorder(),
    child: SizedBox(
      width: 42,
      height: 42,
      child: HelpButton(
        title: title,
        body: body,
        icon: SolarIconsOutline.infoCircle,
        onDark: true,
      ),
    ),
  );
}

class _Zoom extends StatelessWidget {
  const _Zoom({required this.near, required this.onPick});

  final bool near;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0x99000000),
    shape: const StadiumBorder(),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (times, isNear) in const [('1×', false), ('2×', true)])
            Semantics(
              button: true,
              selected: near == isNear,
              child: InkWell(
                key: Key('scan-zoom-$times'),
                customBorder: const CircleBorder(),
                onTap: () => onPick(isNear),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: near == isNear ? Colors.black : null,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    times,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: near == isNear
                          ? const Color(0xFFFFD60A)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Corners round the middle of the picture.
class _Corners extends CustomPainter {
  const _Corners({required this.wide, required this.color});

  final bool wide;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final across = size.width * (wide ? 0.86 : 0.74);
    final r = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: across,
      height: (across * (wide ? 0.38 : 0.66)).clamp(0, size.height * 0.5),
    );
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const k = 28.0;
    for (final (c, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + k * dx, c.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(c.dx, c.dy + k * dy),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Corners old) => old.color != color || old.wide != wide;
}
