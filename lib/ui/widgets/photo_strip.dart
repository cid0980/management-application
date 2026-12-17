import 'package:solar_icons/solar_icons.dart';

import 'photo_progress.dart';
import '../../data/firestore_errors.dart';
import '../../l10n/rule_messages.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/photo_uploader.dart';
import '../../data/shop_photos.dart';
import 'photo_viewer.dart';
import 'shop_photo_image.dart';
import 'shots_camera.dart';
import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';
import 'shop_ui.dart' show DashedOutline;

/// A RECORD'S PHOTOS, LOADED ONLY WHEN ASKED FOR
///
/// The same strip on every record page (a phone in stock, a product, a
/// repair) and on the repair form: the photos it has, and empty dashed slots
/// for the ones it does not have yet — so the page shows where pictures go,
/// and one can be added there and then. Two big boxes to a row, as the Buy
/// phone form has them (owner, 2026-12-15: every photo section the same).
///
/// **A photo is not downloaded until someone taps it.** A record page is
/// opened many times a day on shop data; pulling every picture each time
/// spends mobile data and the storage quota for pictures nobody looked at. A
/// tile says "Tap to view"; a tap opens it full screen (photo_viewer.dart),
/// and the tile shows it from then on.
///
/// **An upload says what it is doing.** Taking a photo, shrinking it and
/// sending it take a few seconds on shop wifi; the slot shows each step and
/// how far the upload has got, then "Photo saved".
///
/// **Several at once from the gallery.** "Choose photos from gallery" lets
/// the person tick up to [kMaxPhotosAtOnce]; they go up one after another,
/// the tile saying which one ("2 of 5"), and each is on the record as soon
/// as it is up — a dropped connection keeps the ones already sent.
class PhotoStrip extends StatefulWidget {
  const PhotoStrip({
    super.key,
    required this.photos,
    this.onAdd,
    this.onRemove,
    this.slots = 4,
    this.keyPrefix = 'photo',
    this.title,
    this.named = const [],
    this.note,
    this.required = false,
  });

  /// Places of their own before the rest, each for one photo (Front, Back).
  final List<NamedPhoto> named;

  /// A line under the heading: why the photos are asked for.
  final String? note;

  /// A red * after the heading.
  final bool required;

  /// The strip's heading; "Photos" when not given.
  final String? title;

  /// Uploaded photos (`fs://` addresses). Anything else is ignored: a tile
  /// cannot show a photo it has no address for.
  final List<String> photos;

  /// Saves a newly uploaded photo's address on the record. Null: no
  /// adding here (staff, or a record that cannot change).
  final Future<void> Function(String url)? onAdd;

  /// Takes a photo off (the repair form, before it is saved). Null: photos
  /// cannot be removed here.
  final void Function(String url)? onRemove;

  /// How many places the strip shows at least, filled or empty.
  final int slots;
  final String keyPrefix;

  @override
  State<PhotoStrip> createState() => _PhotoStripState();
}

/// A place for one particular photo: the phone's front, its back.
class NamedPhoto {
  const NamedPhoto({
    required this.name,
    required this.label,
    required this.url,
    required this.onAdd,
    this.error,
  });

  /// For its key: `<keyPrefix>-<name>`.
  final String name;
  final String label;

  /// Empty until there is one.
  final String url;
  final Future<void> Function(String url) onAdd;

  /// Said in the place when a save was refused for it.
  final String? error;
}

class _PhotoStripState extends State<PhotoStrip> {
  /// The upload under way, if any: its step and how far it has got.
  PhotoStage? _stage;
  double? _fraction;

  /// The [NamedPhoto] being filled; null for an ordinary place.
  String? _into;

  /// Which photo of a batch is going up (from 1), and how many there are.
  /// Null for a single photo.
  (int, int)? _batch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final shown = [
      for (final p in widget.photos)
        if (isShopPhoto(p) && !widget.named.any((n) => n.url == p)) p,
    ];
    final uploading = _stage != null;
    final here = uploading && _into == null;
    final slots = widget.slots - widget.named.length;
    final empty = (slots - shown.length - (here ? 1 : 0)).clamp(
      widget.onAdd == null || uploading ? 0 : 1,
      slots,
    );
    PhotoUploader? uploader;
    try {
      uploader = context.read<PhotoUploader>();
    } on ProviderNotFoundException {
      uploader = null;
    }
    final canUpload =
        widget.onAdd != null &&
        uploader != null &&
        uploader.isConfigured &&
        !uploading;
    final title = widget.title ?? l10n.photos;
    final count =
        shown.length + widget.named.where((n) => isShopPhoto(n.url)).length;

    final tiles = <Widget>[
      for (final n in widget.named)
        if (isShopPhoto(n.url))
          _PhotoTile(
            key: Key('${widget.keyPrefix}-${n.name}'),
            url: n.url,
            onRemove: widget.onRemove == null
                ? null
                : () => widget.onRemove!(n.url),
          )
        else if (uploading && _into == n.name)
          _UploadingTile(
            key: Key('${widget.keyPrefix}-uploading'),
            stage: _stage!,
            fraction: _fraction,
          )
        else
          _EmptySlot(
            key: Key('${widget.keyPrefix}-${n.name}-empty'),
            label: n.label,
            error: n.error,
            onTap: canUpload ? () => _add(uploader!, into: n) : null,
          ),
      for (final (i, url) in shown.indexed)
        _PhotoTile(
          key: Key('${widget.keyPrefix}-$i'),
          url: url,
          onRemove: widget.onRemove == null
              ? null
              : () => widget.onRemove!(url),
        ),
      if (here)
        _UploadingTile(
          key: Key('${widget.keyPrefix}-uploading'),
          stage: _stage!,
          fraction: _fraction,
          batch: _batch,
        ),
      for (var i = 0; i < empty; i++)
        _EmptySlot(
          key: Key('${widget.keyPrefix}-empty-$i'),
          onTap: canUpload ? () => _add(uploader!) : null,
        ),
    ];
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(SolarIconsOutline.camera, size: 20, color: context.look.ink),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: count == 0 ? title : '$title · $count',
                  children: [
                    if (widget.required)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                  ],
                ),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
        if (widget.note case final note?) ...[
          const SizedBox(height: 4),
          Text(
            note,
            style: TextStyle(fontSize: 13, color: context.look.inkMuted),
          ),
        ],
        const SizedBox(height: 10),
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < tiles.length
                      ? tiles[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    final stripKey = Key('${widget.keyPrefix}-strip');
    // The green and white forms have no card behind their photos.
    if (context.look.greenWhite) {
      return Padding(
        key: stripKey,
        padding: const EdgeInsets.only(top: 4, bottom: 14),
        child: body,
      );
    }
    return Card(
      key: stripKey,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: body,
      ),
    );
  }

  /// [into]: the place this photo is for. One photo, so the gallery gives
  /// one too.
  Future<void> _add(PhotoUploader uploader, {NamedPhoto? into}) async {
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final camera = await pickPhotoSource(
      context,
      many: into == null ? kMaxPhotosAtOnce : 1,
    );
    if (camera == null || !mounted) return;
    if (!camera && into == null) return _addMany(uploader);
    // The app's own camera, kept open: this place and the empty ones after
    // it, one shot after another. Falls back to one photo when it cannot
    // open.
    if (camera && uploader.shootsInARow && await _shootInARow(uploader, into)) {
      return;
    }
    if (!mounted) return;
    _into = into?.name;
    try {
      final url = await uploader.pickAndUpload(
        camera: camera,
        onProgress: (stage, fraction) {
          if (mounted) {
            setState(() {
              _stage = stage;
              _fraction = fraction;
            });
          }
        },
      );
      if (url != null) {
        // The picture is up; now it goes onto the record. Said as a third
        // step, not left at "Uploading 100%".
        if (mounted) {
          setState(() {
            _stage = PhotoStage.saving;
            _fraction = null;
          });
        }
        await (into?.onAdd ?? widget.onAdd!)(url);
        messenger.showSnackBar(SnackBar(content: Text(l10n.photoSaved)));
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
      );
    } finally {
      _into = null;
      if (mounted) {
        setState(() {
          _stage = null;
          _fraction = null;
        });
      }
    }
  }

  /// The camera kept open from [from] (an empty named place) or, without
  /// it, from the first empty named place: each empty named place after it
  /// in turn, then ordinary photos up to [kMaxPhotosAtOnce]. Each photo is
  /// on the record as soon as it is up. False when the camera did not open
  /// or there is only one place to fill.
  Future<bool> _shootInARow(PhotoUploader uploader, NamedPhoto? from) async {
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final named = widget.named;
    final start = from == null
        ? 0
        : named.indexWhere((n) => n.name == from.name).clamp(0, named.length);
    final places = [
      for (var k = start; k < named.length; k++)
        if (!isShopPhoto(named[k].url)) named[k],
    ];
    final shown = widget.photos
        .where((p) => isShopPhoto(p) && !named.any((n) => n.url == p))
        .length;
    final free = widget.onAdd == null
        ? 0
        : (kMaxPhotosAtOnce - places.length).clamp(0, kMaxPhotosAtOnce);
    final labels = [
      for (final p in places) p.label,
      for (var k = 0; k < free; k++) l10n.photoNumbered('${shown + k + 1}'),
    ];
    if (labels.length < 2) return false;
    final guides = [
      for (final p in places) guideForSlot(p.name),
      for (var k = 0; k < free; k++) ShotGuide.any,
    ];
    void show(PhotoStage stage, double? fraction) {
      if (mounted) {
        setState(() {
          _stage = stage;
          _fraction = fraction;
        });
      }
    }

    var saved = 0;
    var count = 0;
    try {
      final sent = await shootAndSend(
        context,
        uploader,
        labels: labels,
        guides: guides,
        numbered: false,
        onProgress: show,
        onStart: (n) {
          count++;
          if (mounted) {
            setState(() {
              _into = n < places.length ? places[n].name : null;
              _stage = PhotoStage.shrinking;
              _fraction = null;
            });
          }
        },
        onEach: (n, url) async {
          show(PhotoStage.saving, null);
          await (n < places.length ? places[n].onAdd : widget.onAdd!)(url);
          saved++;
        },
      );
      if (sent == null) return false;
      if (saved > 0) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              saved == 1 ? l10n.photoSaved : l10n.photosSaved(saved),
            ),
          ),
        );
      }
    } catch (e) {
      final reason = ruleTextIn(lang, plainError(e));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            saved > 0 ? l10n.photosSavedSome(saved, count, reason) : reason,
          ),
        ),
      );
    } finally {
      _into = null;
      if (mounted) {
        setState(() {
          _stage = null;
          _fraction = null;
        });
      }
    }
    return true;
  }

  /// Several photos from the gallery, sent one after another. Each is put
  /// on the record as soon as it is up.
  Future<void> _addMany(PhotoUploader uploader) async {
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    var saved = 0;
    var count = 0;
    void show(PhotoStage stage, double? fraction) {
      if (mounted) {
        setState(() {
          _stage = stage;
          _fraction = fraction;
        });
      }
    }

    try {
      count = await uploader.pickManyAndUpload(
        limit: kMaxPhotosAtOnce,
        onCount: (number, total) {
          count = total;
          if (mounted) setState(() => _batch = (number, total));
        },
        onProgress: show,
        onEach: (url) async {
          show(PhotoStage.saving, null);
          await widget.onAdd!(url);
          saved++;
        },
      );
      if (saved > 0) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              saved == 1 ? l10n.photoSaved : l10n.photosSaved(saved),
            ),
          ),
        );
      }
    } catch (e) {
      final reason = ruleTextIn(lang, plainError(e));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            saved > 0 ? l10n.photosSavedSome(saved, count, reason) : reason,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _stage = null;
          _fraction = null;
          _batch = null;
        });
      }
    }
  }
}

/// Camera or gallery: true for the camera, null when the person closed it.
///
/// [many] above 1 says the gallery takes several at once ("Choose photos
/// from gallery (up to 10)"): only pass it where the caller then picks
/// several.
Future<bool?> pickPhotoSource(BuildContext context, {int many = 1}) {
  final l10n = context.l10n;
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              key: const Key('photo-take'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(sheet).pop(true),
              icon: const Icon(SolarIconsOutline.camera),
              label: Text(l10n.photoTake),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('photo-choose'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(sheet).pop(false),
              icon: const Icon(SolarIconsOutline.gallery),
              label: Text(
                many > 1 ? l10n.photoChooseMany(many) : l10n.photoChoose,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The slot of a photo on its way: which step, and how far.
class _UploadingTile extends StatelessWidget {
  const _UploadingTile({
    super.key,
    required this.stage,
    this.fraction,
    this.batch,
  });

  final PhotoStage stage;
  final double? fraction;

  /// Which photo of a batch, and how many: shown as "2 of 5".
  final (int, int)? batch;

  @override
  Widget build(BuildContext context) {
    final batch = this.batch;
    return Container(
      decoration: BoxDecoration(
        color: context.look.greenWhite
            ? context.look.track
            : AppTheme.surfaceCalm,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(8),
      child: Stack(
        children: [
          Center(
            // A new ring for each photo of a batch: it starts from nothing
            // rather than sliding back from the last one's end.
            child: PhotoProgressBody(
              key: ValueKey(batch?.$1),
              stage: stage,
              fraction: fraction,
            ),
          ),
          if (batch != null && batch.$2 > 1)
            Align(
              alignment: Alignment.topCenter,
              child: Text(
                context.l10n.photoBatch(batch.$1, batch.$2),
                key: const Key('photo-batch'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: context.look.accentInk,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One photo: "Tap to view" until opened, the picture after. A tap opens
/// it full screen.
class _PhotoTile extends StatefulWidget {
  const _PhotoTile({super.key, required this.url, this.onRemove});

  final String url;
  final VoidCallback? onRemove;

  @override
  State<_PhotoTile> createState() => _PhotoTileState();
}

class _PhotoTileState extends State<_PhotoTile> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Shown as a picture once it is on the phone (opened, or just taken).
    final here = PhotoBytes.instance.cached(widget.url) != null;
    final stop = Theme.of(context).colorScheme.error;
    return Stack(
      children: [
        Positioned.fill(
          child: Material(
            color: context.look.greenWhite
                ? context.look.track
                : AppTheme.surfaceCalm,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                await openPhotoViewer(context, widget.url);
                if (mounted) setState(() {});
              },
              child: here
                  ? ShopPhotoImage(widget.url)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          SolarIconsOutline.gallery,
                          size: 26,
                          color: context.look.accentInk,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.photoTapToView,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.look.inkMuted,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (widget.onRemove != null)
          Positioned(
            left: 6,
            right: 6,
            bottom: 6,
            child: Tooltip(
              message: l10n.photoRemove,
              child: Material(
                color: Colors.white.withValues(alpha: 0.94),
                shape: StadiumBorder(
                  side: BorderSide(color: context.look.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: Key(
                    '${(widget.key as ValueKey<String>?)?.value}-remove',
                  ),
                  onTap: widget.onRemove,
                  child: SizedBox(
                    height: 34,
                    child: Center(
                      child: Text(
                        l10n.remove,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: stop,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Where a photo can go: dashed, with a camera when one can be added here.
class _EmptySlot extends StatelessWidget {
  const _EmptySlot({super.key, this.onTap, this.label, this.error});

  final VoidCallback? onTap;

  /// What goes here, when it is not just any photo.
  final String? label;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final can = onTap != null;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: CustomPaint(
        painter: DashedOutline(context.look.dash, radius: 16, width: 1.5),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                can ? SolarIconsOutline.cameraAdd : SolarIconsOutline.gallery,
                size: 26,
                color: can ? context.look.ink : context.look.dash,
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label ?? (can ? l10n.photoAdd : l10n.photoNoneYet),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: can ? context.look.ink : context.look.inkMuted,
                  ),
                ),
              ),
              if (error case final error?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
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
