import 'package:solar_icons/solar_icons.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../l10n/l10n.dart';

/// A PAPER ON THE WHOLE SCREEN, TO LOOK AT BEFORE PRINTING
///
/// Opens the page(s) full screen. Pinch or double-tap to zoom in and out,
/// drag to move, or use the buttons. Every page of a long paper is shown, one
/// under the other.
Future<void> showPdfPreview(
  BuildContext context, {
  required String title,
  required Future<Uint8List> pdf,
}) {
  // A paper that fails to build is reported on the page itself ("cannot be
  // drawn"), so the failure is taken here, at once, as "no paper".
  final safe = pdf.then<Uint8List?>((bytes) => bytes, onError: (_) => null);
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PdfPreviewPage(title: title, pdf: safe),
    ),
  );
}

/// How a PDF becomes pictures of its pages: the phone's own drawing in the
/// app; a test puts its own here (the test machine has no PDF drawing).
@visibleForTesting
Future<List<Uint8List>> Function(Uint8List pdf, double dpi) pdfPagesOf =
    _rasterPages;

Future<List<Uint8List>> _rasterPages(Uint8List pdf, double dpi) async {
  final pages = <Uint8List>[];
  await for (final page in Printing.raster(pdf, dpi: dpi)) {
    pages.add(await page.toPng());
  }
  return pages;
}

class PdfPreviewPage extends StatefulWidget {
  const PdfPreviewPage({super.key, required this.title, required this.pdf});

  final String title;
  final Future<Uint8List?> pdf;

  @override
  State<PdfPreviewPage> createState() => _PdfPreviewPageState();
}

class _PdfPreviewPageState extends State<PdfPreviewPage> {
  static const double _maxZoom = 6;

  final _controller = TransformationController();
  late final Future<List<Uint8List>?> _pages = _load();
  Size _viewport = Size.zero;
  Offset _doubleTapAt = Offset.zero;

  Future<List<Uint8List>?> _load() async {
    try {
      final bytes = await widget.pdf;
      if (bytes == null) return null;
      final pages = await pdfPagesOf(bytes, 170);
      return pages.isEmpty ? null : pages;
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _scale => _controller.value.getMaxScaleOnAxis();

  /// Zooms to [next] around the point of the screen at [focus].
  void _zoomTo(double next, Offset focus) {
    final target = next.clamp(1.0, _maxZoom);
    if (target <= 1.001) {
      _controller.value = Matrix4.identity();
      return;
    }
    final scenePoint = _controller.toScene(focus);
    _controller.value = Matrix4.identity()
      ..translateByDouble(focus.dx, focus.dy, 0, 1)
      ..scaleByDouble(target, target, target, 1)
      ..translateByDouble(-scenePoint.dx, -scenePoint.dy, 0, 1);
  }

  void _zoomBy(double factor) => _zoomTo(
    _scale * factor,
    Offset(_viewport.width / 2, _viewport.height / 2),
  );

  void _onDoubleTap() => _zoomTo(_scale > 1.2 ? 1 : 2.5, _doubleTapAt);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFF3A3A3A),
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          key: const Key('preview-close'),
          icon: const Icon(SolarIconsOutline.closeCircle),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<List<Uint8List>?>(
        future: _pages,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    l10n.previewLoading,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }
          final pages = snap.data;
          if (pages == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.previewUnavailable,
                  key: const Key('preview-unavailable'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    _viewport = box.biggest;
                    return GestureDetector(
                      onDoubleTapDown: (d) => _doubleTapAt = d.localPosition,
                      onDoubleTap: _onDoubleTap,
                      child: InteractiveViewer(
                        key: const Key('preview-viewer'),
                        transformationController: _controller,
                        constrained: false,
                        minScale: 1,
                        maxScale: _maxZoom,
                        child: SizedBox(
                          width: box.maxWidth,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < pages.length; i++) ...[
                                  if (pages.length > 1)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        l10n.previewPage(i + 1, pages.length),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  Container(
                                    color: Colors.white,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Image.memory(
                                      pages[i],
                                      fit: BoxFit.fitWidth,
                                      filterQuality: FilterQuality.high,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.previewHint,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            key: const Key('preview-zoom-out'),
                            tooltip: l10n.previewZoomOut,
                            onPressed: () => _zoomBy(1 / 1.5),
                            icon: const Icon(SolarIconsOutline.minusCircle),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            key: const Key('preview-fit'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              // See-through: the shop's look makes it white,
                              // and white words on white cannot be read.
                              backgroundColor: Colors.transparent,
                            ),
                            onPressed: () => _zoomTo(1, Offset.zero),
                            child: Text(l10n.previewFit),
                          ),
                          const SizedBox(width: 12),
                          IconButton.filledTonal(
                            key: const Key('preview-zoom-in'),
                            tooltip: l10n.previewZoomIn,
                            onPressed: () => _zoomBy(1.5),
                            icon: const Icon(SolarIconsOutline.addCircle),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
