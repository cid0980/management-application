import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:solar_icons/solar_icons.dart';

import '../../data/photo_uploader.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../theme/form_look.dart';
import '../theme/green_white.dart';
import 'photo_source.dart';
import 'scan_camera.dart' show CameraHelp, CameraRound;
import 'shop_ui.dart' show DashedOutline;
import 'shop_sound.dart';

/// SEVERAL PHOTOS IN A ROW (owner, 17 Dec 2026)
///
/// The phone's own camera (image_picker) opens and closes for every photo.
/// For front, back and the sides of a phone that is one trip out of the app
/// per photo. This camera stays open: it names the next shot ("Photo 2 of
/// 6: Back view"), one round button takes it and goes straight on to the
/// next, and Skip leaves a shot out. Before each shot a short picture shows
/// what to do (the phone turning over, the ID card turning, the phone
/// tilting to show a side). Closing it (Done or Back) keeps every photo
/// taken.
///
/// Skip is on the left and Done on the right (owner, 2026-12-19). The
/// gallery button above them fills this shot and the ones after it from
/// photos already on the phone, several at once, and they go the same way
/// as photos taken here. A live-only shot (the seller's face) is never
/// filled from the gallery.

/// What to do before a shot, shown as a short moving picture.
enum ShotGuide {
  phoneFront,
  phoneTurnOver,
  phoneLeft,
  phoneRight,
  phoneEdges,
  cardFront,
  cardTurnOver,
  face,
  any,
}

/// The guide for a photo slot of the Buy phone form, by its key.
ShotGuide guideForSlot(String key, {bool idCard = false}) {
  if (idCard) {
    return switch (key) {
      'front' => ShotGuide.cardFront,
      'back' => ShotGuide.cardTurnOver,
      'face' => ShotGuide.face,
      _ => ShotGuide.any,
    };
  }
  return switch (key) {
    'front' => ShotGuide.phoneFront,
    'back' => ShotGuide.phoneTurnOver,
    'left' => ShotGuide.phoneLeft,
    'right' => ShotGuide.phoneRight,
    'topBottom' => ShotGuide.phoneEdges,
    _ => ShotGuide.any,
  };
}

String shotGuideWords(AppLocalizations l10n, ShotGuide guide) =>
    switch (guide) {
      ShotGuide.phoneFront => l10n.shotGuideFront,
      ShotGuide.phoneTurnOver => l10n.shotGuideTurnOver,
      ShotGuide.phoneLeft => l10n.shotGuideLeft,
      ShotGuide.phoneRight => l10n.shotGuideRight,
      ShotGuide.phoneEdges => l10n.shotGuideEdges,
      ShotGuide.cardFront => l10n.shotGuideCardFront,
      ShotGuide.cardTurnOver => l10n.shotGuideCardTurnOver,
      ShotGuide.face => l10n.shotGuideFace,
      ShotGuide.any => l10n.shotGuideAny,
    };

/// The camera itself, behind a seam so a test can stand in for it.
abstract class ShotCamera {
  /// Opens the back camera. Throws when there is none or it is refused.
  Future<void> start();

  /// What the camera sees.
  Widget preview();

  /// Takes one photo.
  Future<XFile> shoot();

  /// Lets the camera go.
  Future<void> stop();
}

/// A camera with a torch: the light for a dark counter or the back of a
/// phone (flow review G). A camera without one has no torch button.
abstract class ShotTorch {
  /// Turns the torch on or off. Throws when this camera has none.
  Future<void> setTorch(bool on);
}

/// The phone's camera, through the camera package.
class PluginShotCamera implements ShotCamera, ShotTorch {
  cam.CameraController? _c;

  @override
  Future<void> start() async {
    final all = await cam.availableCameras();
    if (all.isEmpty) throw StateError('no camera');
    final back = all.firstWhere(
      (c) => c.lensDirection == cam.CameraLensDirection.back,
      orElse: () => all.first,
    );
    final c = cam.CameraController(
      back,
      cam.ResolutionPreset.high,
      enableAudio: false,
    );
    _c = c;
    await c.initialize();
  }

  @override
  Widget preview() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    final size = c.value.previewSize;
    if (size == null) return cam.CameraPreview(c);
    // The whole place for the picture is filled, no black at its sides; the
    // photo itself keeps everything the camera saw.
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        // The size is told lying down; the phone is held upright.
        child: SizedBox(
          width: size.shortestSide,
          height: size.longestSide,
          child: cam.CameraPreview(c),
        ),
      ),
    );
  }

  @override
  Future<void> setTorch(bool on) async {
    final c = _c;
    if (c == null || !c.value.isInitialized) throw StateError('no camera');
    await c.setFlashMode(on ? cam.FlashMode.torch : cam.FlashMode.off);
  }

  @override
  Future<XFile> shoot() async {
    final shot = await _c!.takePicture();
    return XFile(shot.path, name: shot.name, mimeType: 'image/jpeg');
  }

  @override
  Future<void> stop() async {
    final c = _c;
    _c = null;
    await c?.dispose();
  }
}

/// Which camera [openShotsCamera] uses. A test puts its own here.
@visibleForTesting
ShotCamera Function() makeShotCamera = PluginShotCamera.new;

/// How the camera's gallery button picks up to `limit` photos. A test puts
/// its own here.
@visibleForTesting
Future<List<XFile>> Function(int limit) pickShotsFromGallery = (limit) =>
    pickGalleryPhotos(limit: limit);

/// Opens the camera for [labels] in order. Each photo goes to [onShot] with
/// its place in [labels] as soon as it is taken, so the caller can send it
/// while the next one is lined up.
///
/// Photos chosen with the camera's gallery button go to [onShot] the same
/// way, each with the place it fills. [liveOnly] are places in [labels]
/// that must be taken live (the seller's face): the gallery never fills
/// them.
///
/// Returns how many were taken, or null when the camera could not open
/// (no camera, or permission refused) and nothing was chosen from the
/// gallery: the caller then falls back to the phone's own camera.
Future<int?> openShotsCamera(
  BuildContext context, {
  required List<String> labels,
  List<ShotGuide>? guides,
  bool numbered = true,
  Set<int> liveOnly = const {},
  required void Function(int index, XFile file) onShot,
}) {
  return Navigator.of(context, rootNavigator: true).push<int?>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => GreenWhitePage(
        child: ShotsCameraPage(
          labels: labels,
          guides: guides,
          numbered: numbered,
          liveOnly: liveOnly,
          onShot: onShot,
        ),
      ),
    ),
  );
}

/// Opens the camera for [labels] and sends each photo as soon as it is
/// taken, one after another, while the next is lined up. Each address goes
/// to [onEach] with the photo's place in [labels]; [onStart] is told which
/// one is on its way. Photos chosen with the camera's gallery button are
/// sent the same way (never into a [liveOnly] place).
///
/// Returns how many were sent, or null when the camera could not open. The
/// photos already sent are kept even when a later one fails (that error is
/// then thrown).
Future<int?> shootAndSend(
  BuildContext context,
  PhotoUploader uploader, {
  required List<String> labels,
  List<ShotGuide>? guides,
  bool numbered = true,
  Set<int> liveOnly = const {},
  PhotoProgress? onProgress,
  void Function(int index)? onStart,
  required FutureOr<void> Function(int index, String url) onEach,
}) async {
  var queue = Future<void>.value();
  Object? failure;
  var sent = 0;
  final taken = await openShotsCamera(
    context,
    labels: labels,
    guides: guides,
    numbered: numbered,
    liveOnly: liveOnly,
    onShot: (i, file) {
      queue = queue.then((_) async {
        onStart?.call(i);
        try {
          final url = await uploader.uploadTaken(file, onProgress: onProgress);
          if (url != null) {
            await onEach(i, url);
            sent++;
          }
        } catch (e) {
          failure ??= e;
        }
      });
    },
  );
  await queue;
  if (taken == null) return null;
  final f = failure;
  if (f != null) throw f;
  return sent;
}

class ShotsCameraPage extends StatefulWidget {
  const ShotsCameraPage({
    super.key,
    required this.labels,
    this.guides,
    this.numbered = true,
    this.liveOnly = const {},
    required this.onShot,
  });

  final List<String> labels;

  /// Places in [labels] taken live only: no gallery for them.
  final Set<int> liveOnly;

  /// "Photo 2 of 6: Back view"; false shows the label alone, for a strip
  /// of photos that has no set number.
  final bool numbered;

  /// One per label; none shows no moving picture.
  final List<ShotGuide>? guides;
  final void Function(int index, XFile file) onShot;

  @override
  State<ShotsCameraPage> createState() => _ShotsCameraPageState();
}

class _ShotsCameraPageState extends State<ShotsCameraPage> {
  late final ShotCamera _camera = makeShotCamera();
  bool _ready = false;
  bool _failed = false;
  bool _busy = false;
  bool _closed = false;

  /// The gallery is open: the camera is let go meanwhile.
  bool _picking = false;
  int _at = 0;
  int _taken = 0;

  /// The places that have their photo: ticked in the row of small boxes.
  final Set<int> _got = {};

  /// The shot just left out, said on screen so a press of Skip is seen.
  String? _skipped;

  /// The torch is on. Off again whenever the camera opens.
  bool _torchOn = false;

  /// This camera's torch could not be used: its button goes away.
  bool _noTorch = false;

  bool get _hasTorch => _camera is ShotTorch && !_noTorch;

  Future<void> _toggleTorch() async {
    final camera = _camera;
    if (camera is! ShotTorch || !_ready || _closed) return;
    final on = !_torchOn;
    try {
      await (camera as ShotTorch).setTorch(on);
      if (mounted) setState(() => _torchOn = on);
    } catch (_) {
      // No torch on this camera.
      if (mounted) setState(() => _noTorch = true);
    }
  }

  ShotGuide get _guide {
    final g = widget.guides;
    return g == null || _at >= g.length ? ShotGuide.any : g[_at];
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _camera.start();
      if (mounted) {
        setState(() {
          _ready = true;
          _torchOn = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    unawaited(_camera.stop());
    super.dispose();
  }

  void _finish() {
    if (!mounted || _closed) return;
    _closed = true;
    // Photos chosen from the gallery count even when the camera never
    // opened: null only when there is nothing at all.
    Navigator.of(context).pop(_failed && _taken == 0 ? null : _taken);
  }

  bool get _canUseGallery => !_closed && !widget.liveOnly.contains(_at);

  /// How many places the gallery would fill from here.
  int get _galleryCount {
    var n = 0;
    for (var i = _at; i < widget.labels.length; i++) {
      if (widget.liveOnly.contains(i)) break;
      n++;
    }
    return n;
  }

  /// Photos already on the phone for this shot and the ones after it. They
  /// go to the caller as taken shots do; the camera then lines up the next
  /// place still to fill, or closes after the last.
  Future<void> _fromGallery() async {
    if (_busy || _picking || !_canUseGallery) return;
    final room = [for (var k = 0; k < _galleryCount; k++) _at + k];
    if (room.isEmpty) return;
    setState(() {
      _picking = true;
      _ready = false;
    });
    // The camera is let go while the gallery is open, so it is not lost
    // when the app goes behind the gallery.
    final hadCamera = !_failed;
    if (hadCamera) await _camera.stop();
    List<XFile> files;
    try {
      files = await pickShotsFromGallery(room.length);
    } catch (_) {
      files = const [];
    }
    if (!mounted || _closed) return;
    final chosen = files.take(room.length).toList();
    for (final (k, file) in chosen.indexed) {
      _taken++;
      _got.add(room[k]);
      widget.onShot(room[k], file);
    }
    final after = chosen.isEmpty ? _at : room[chosen.length - 1] + 1;
    if (after >= widget.labels.length) {
      _picking = false;
      _finish();
      return;
    }
    setState(() {
      _picking = false;
      if (chosen.isNotEmpty) _skipped = null;
      _at = after;
    });
    if (hadCamera) await _start();
  }

  /// On to the next shot, or done after the last.
  void _next() {
    if (_at + 1 >= widget.labels.length) return _finish();
    setState(() => _at++);
  }

  /// Leaves this shot out and lines up the next one.
  void _skip() {
    if (_closed || _at + 1 >= widget.labels.length) return;
    setState(() {
      _skipped = widget.labels[_at];
      _at++;
    });
  }

  Future<void> _shoot() async {
    if (_busy || !_ready || _closed) return;
    // The shot belongs to the place it was taken for, even if Skip moved on
    // while the camera was still saving it.
    final at = _at;
    setState(() => _busy = true);
    try {
      final file = await _camera.shoot();
      if (!mounted) return;
      _taken++;
      _got.add(at);
      if (_at == at) _skipped = null;
      widget.onShot(at, file);
      _busy = false;
      if (_at == at) {
        _next();
      } else {
        setState(() {});
      }
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      // Back keeps the photos already taken, the same as Done.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      // The look of the number scanner (owner, 2026-12-29): the picture on
      // top, the name, the row of small boxes and the buttons on white.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _picture(l10n)),
              Material(
                color: GreenWhite.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                child: SafeArea(top: false, child: _panel(l10n)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _picture(AppLocalizations l10n) => Stack(
    fit: StackFit.expand,
    children: [
      if (_failed)
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.shotsNoCamera,
              key: const Key('shots-failed'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        )
      else ...[
        if (!_ready)
          const Center(child: CircularProgressIndicator(color: Colors.white))
        else
          ClipRect(child: Center(child: _camera.preview())),
        // The moving guide, over the picture for a moment as each shot comes
        // up. It never blocks a tap.
        if (_guide != ShotGuide.any)
          IgnorePointer(
            child: SafeArea(
              bottom: false,
              child: ShotGuideAnimation(
                key: ValueKey('guide-$_at'),
                guide: _guide,
              ),
            ),
          ),
        // What to do and the torch, where the scan camera has them.
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CameraHelp(
                    key: const Key('shots-guide-words'),
                    title: widget.labels[_at],
                    body: shotGuideWords(l10n, _guide),
                  ),
                  if (_ready && _hasTorch) ...[
                    const SizedBox(width: 10),
                    CameraRound(
                      key: const Key('shots-torch'),
                      tooltip: l10n.scanTorch,
                      icon: _torchOn
                          ? SolarIconsBold.flashlightOn
                          : SolarIconsOutline.flashlight,
                      onTap: _toggleTorch,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (_skipped != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xCC000000),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.shotsSkipped(_skipped!),
                    key: const Key('shots-skipped'),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ),
          ),
      ],
    ],
  );

  Widget _panel(AppLocalizations l10n) {
    final total = widget.labels.length;
    final outline = OutlinedButton.styleFrom(
      foregroundColor: GreenWhite.ink,
      backgroundColor: GreenWhite.surface,
      side: const BorderSide(color: Color(0xFFA6DB98)),
      shape: const StadiumBorder(),
      minimumSize: const Size(64, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_failed) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.labels[_at],
                    key: const Key('shots-next'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    semanticsLabel: widget.numbered
                        ? l10n.shotsNext(
                            '${_at + 1}',
                            '$total',
                            widget.labels[_at],
                          )
                        : null,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: GreenWhite.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (widget.numbered)
                  ExcludeSemantics(
                    child: Text(
                      l10n.photoBatch(_at + 1, total),
                      key: const Key('shots-count'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GreenWhite.inkMuted,
                      ),
                    ),
                  )
                // Extra photos have no set number: how many so far.
                else if (_taken > 0)
                  Text(
                    l10n.shotsTaken(_taken),
                    key: const Key('shots-taken'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: GreenWhite.inkMuted,
                    ),
                  ),
              ],
            ),
            if (widget.numbered && total > 1) ...[
              const SizedBox(height: 12),
              Semantics(
                key: const Key('shots-row'),
                label: l10n.shotsTaken(_taken),
                child: Row(
                  children: [
                    for (var i = 0; i < total; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _ShotBox(got: _got.contains(i), now: i == _at),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
          ],
          // Photos already on the phone, for this shot and the ones after it
          // (never for a live-only shot like the seller's face).
          if (_canUseGallery && _galleryCount > 0) ...[
            OutlinedButton(
              key: const Key('shots-gallery'),
              // Taps while a photo is being taken or chosen are ignored by
              // _fromGallery itself (no silent disabled button).
              onPressed: _fromGallery,
              style: outline,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(SolarIconsOutline.gallery, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _galleryCount > 1
                          ? l10n.photoChooseMany(_galleryCount)
                          : l10n.photoChoose,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              // Skip, on the left: leave this shot out and go to the next
              // one. Only shown while a named shot follows; on the last one,
              // or for plain extra photos, Done is the way out.
              Expanded(
                child: !widget.numbered || _failed || _at + 1 >= total
                    ? const SizedBox.shrink()
                    : OutlinedButton(
                        key: const Key('shots-skip'),
                        onPressed: _skip,
                        style: outline,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.shotsSkip,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              // The one round button: takes this shot, and the next is lined
              // up straight away.
              Semantics(
                button: true,
                label: l10n.shotsTake,
                child: GestureDetector(
                  key: const Key('shots-take'),
                  onTap: _failed
                      ? null
                      : () {
                          ShopBuzz.tap();
                          _shoot();
                        },
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: GreenWhite.ink, width: 4),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _busy || !_ready
                            ? const Color(0xFFA6DB98)
                            : GreenWhite.ink,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Done, on the right: close the camera now and keep what was
              // taken.
              Expanded(
                child: OutlinedButton(
                  key: const Key('shots-close'),
                  onPressed: _finish,
                  style: outline,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.shotsClose,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One of the small boxes under the picture: filled with a tick once taken,
/// a black line round the one the camera is on, dashed while still to come.
class _ShotBox extends StatelessWidget {
  const _ShotBox({required this.got, required this.now});

  final bool got;
  final bool now;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: CustomPaint(
      foregroundPainter: got || now
          ? null
          : const DashedOutline(Color(0xFF6FA862), radius: 10, width: 1.5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: got ? const Color(0xFF1F7A12) : null,
          borderRadius: BorderRadius.circular(10),
          border: now && !got
              ? Border.all(color: GreenWhite.ink, width: 2)
              : null,
        ),
        child: got
            ? const Icon(
                SolarIconsBold.checkCircle,
                size: 16,
                color: Colors.white,
              )
            : null,
      ),
    ),
  );
}

/// A phone or an ID card drawn in outline, moving the way the next shot
/// needs: turning over, turning to a side, tipping to show its edges. It
/// plays once as the shot comes up and then fades, so the camera is clear.
class ShotGuideAnimation extends StatefulWidget {
  const ShotGuideAnimation({super.key, required this.guide});

  final ShotGuide guide;

  @override
  State<ShotGuideAnimation> createState() => _ShotGuideAnimationState();
}

class _ShotGuideAnimationState extends State<ShotGuideAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = _c.value;
        // Moves over the first part, holds, then fades away.
        final t = Curves.easeInOut.transform((v / 0.6).clamp(0.0, 1.0));
        final fade = v < 0.8 ? 1.0 : 1 - ((v - 0.8) / 0.2);
        if (fade <= 0) return const SizedBox.shrink();
        return Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Container(
            color: Colors.black54,
            alignment: Alignment.center,
            child: _shape(t),
          ),
        );
      },
    );
  }

  Widget _shape(double t) {
    const quarter = math.pi / 2;
    final g = widget.guide;
    Matrix4 turn() => Matrix4.identity()..setEntry(3, 2, 0.0015);
    switch (g) {
      case ShotGuide.phoneFront:
        return Transform.scale(scale: 0.85 + 0.15 * t, child: _phone(true));
      case ShotGuide.phoneTurnOver:
        final a = math.pi * t;
        return Transform(
          alignment: Alignment.center,
          transform: turn()..rotateY(a),
          child: _phone(math.cos(a) >= 0, mirrored: math.cos(a) < 0),
        );
      case ShotGuide.phoneLeft:
      case ShotGuide.phoneRight:
        final left = g == ShotGuide.phoneLeft;
        final a = (left ? 1 : -1) * quarter * 0.8 * t;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (left) _arrow(Icons.rotate_left, t),
            Transform(
              alignment: Alignment.center,
              transform: turn()..rotateY(a),
              child: _phone(true, edge: left ? _Edge.left : _Edge.right),
            ),
            if (!left) _arrow(Icons.rotate_right, t),
          ],
        );
      case ShotGuide.phoneEdges:
        // Tips back to show the top, then forward to show the bottom.
        final a = quarter * 0.75 * math.sin(2 * math.pi * t);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform(
              alignment: Alignment.center,
              transform: turn()..rotateX(a),
              child: _phone(true, edge: _Edge.ends),
            ),
            _arrow(Icons.swap_vert, t),
          ],
        );
      case ShotGuide.cardFront:
        return Transform.scale(scale: 0.85 + 0.15 * t, child: _card(true));
      case ShotGuide.cardTurnOver:
        final a = math.pi * t;
        return Transform(
          alignment: Alignment.center,
          transform: turn()..rotateY(a),
          child: _card(math.cos(a) >= 0, mirrored: math.cos(a) < 0),
        );
      case ShotGuide.face:
        return Transform.scale(
          scale: 0.85 + 0.15 * t,
          child: Container(
            width: 120,
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(70),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(
              SolarIconsOutline.user,
              color: Colors.white,
              size: 64,
            ),
          ),
        );
      case ShotGuide.any:
        return const SizedBox.shrink();
    }
  }

  Widget _arrow(IconData icon, double t) => Padding(
    padding: const EdgeInsets.all(12),
    child: Opacity(
      opacity: t,
      child: Icon(icon, color: Colors.white, size: 40),
    ),
  );

  /// A phone: the screen side, or the back with its camera. [edge] marks
  /// the side the shot is for.
  Widget _phone(bool screen, {bool mirrored = false, _Edge? edge}) {
    const w = 78.0, h = 150.0;
    const side = BorderSide(color: Colors.white, width: 3);
    const thick = BorderSide(color: Colors.white, width: 7);
    final body = Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: edge == _Edge.left ? thick : side,
          right: edge == _Edge.right ? thick : side,
          top: edge == _Edge.ends ? thick : side,
          bottom: edge == _Edge.ends ? thick : side,
        ),
      ),
      padding: const EdgeInsets.all(6),
      child: screen
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: GreenWhite.nightLine,
                borderRadius: BorderRadius.circular(8),
              ),
            )
          : Align(
              alignment: Alignment.topLeft,
              child: Container(
                width: 28,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [_Lens(), _Lens()],
                ),
              ),
            ),
    );
    // Past half a turn the drawing is seen from behind: flip it back so the
    // camera sits where it would.
    return mirrored
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..rotateY(math.pi),
            child: body,
          )
        : body;
  }

  /// An ID card: the photo and lines on the front, lines on the back.
  Widget _card(bool front, {bool mirrored = false}) {
    Widget line(double w) => Container(
      width: w,
      height: 6,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: GreenWhite.onNightMuted,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    final body = Container(
      width: 170,
      height: 108,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: front
          ? Row(
              children: [
                Container(
                  width: 44,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    SolarIconsOutline.user,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [line(80), line(60), line(70)],
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [line(140), line(120), line(130), line(90)],
            ),
    );
    return mirrored
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..rotateY(math.pi),
            child: body,
          )
        : body;
  }
}

enum _Edge { left, right, ends }

class _Lens extends StatelessWidget {
  const _Lens();

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
  );
}
