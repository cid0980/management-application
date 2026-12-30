import 'package:flutter/material.dart';

import '../theme/green_white.dart';
import '../theme/form_look.dart';

import 'package:solar_icons/solar_icons.dart';

import '../theme/app_theme.dart';
import '../theme/forest.dart';
import '../../data/shop_photos.dart';
import '../../l10n/l10n.dart';
import 'photo_viewer.dart';
import 'shop_photo_image.dart';

/// THE DETAILS PAGE LAYOUT (owner's pick B, 2026-12-13; every details page
/// since the owner's "do the same design pattern for all other details page
/// just like in handset", same day)
///
/// The pattern from Android's own design gallery ("media detail"): a big
/// picture on top, a summary card standing over its bottom edge with the
/// answer a person came for (what it is, its state, the amount), then each
/// section folded to one line with a short answer, opened with a tap.
///
/// [DetailHero] is the top: the record's photos, big and swiped sideways
/// with dots under them, or, for a record with no photo, a soft panel with
/// its icon or initials. [FoldRow] is one folded section.
class DetailHero extends StatefulWidget {
  const DetailHero({
    super.key,
    required this.summary,
    this.photos = const [],
    this.icon = SolarIconsOutline.smartphone,
    this.initials,
    this.photosKey,
    this.summaryKey,
    this.height = 230,
  });

  /// What the summary card says: built by the page, in its own words.
  final Widget summary;

  /// The record's photos (fs:// references), swiped through.
  final List<String> photos;

  /// Shown big when there is no photo.
  final IconData icon;

  /// Shown instead of [icon] when there is no photo (a person's initials).
  final String? initials;

  /// The key of the swipeable photos, and of the summary card.
  final Key? photosKey;
  final Key? summaryKey;

  final double height;

  @override
  State<DetailHero> createState() => _DetailHeroState();
}

class _DetailHeroState extends State<DetailHero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final initials = widget.initials;
    // A page whose record has no photo by nature (a bill, a person) passes
    // a shorter height; the handset page keeps its full 230.
    final height = widget.height;
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ColoredBox(
              color: context.look.track,
              child: photos.isEmpty
                  ? Align(
                      // Above the summary card's overlap, so it shows whole.
                      alignment: Alignment(0, -28 / height),
                      child: initials != null && initials.isNotEmpty
                          ? CircleAvatar(
                              radius: 34,
                              backgroundColor: context.look.brand,
                              foregroundColor: Colors.white,
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            )
                          : Icon(
                              widget.icon,
                              size: 64,
                              color: const Color(0xFF6FA862),
                            ),
                    )
                  : Stack(
                      children: [
                        PageView(
                          key: widget.photosKey,
                          onPageChanged: (i) => setState(() => _page = i),
                          children: [for (final p in photos) _HeroPhoto(p)],
                        ),
                        if (photos.length > 1)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 40,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < photos.length; i++)
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2.5,
                                    ),
                                    width: i == _page ? 16 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i == _page
                                          ? context.look.brand
                                          : GreenWhite.onNightMuted,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(10, height - 28, 10, 0),
          child: Material(
            key: widget.summaryKey,
            color: Forest.surface,
            elevation: 2,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: widget.summary,
            ),
          ),
        ),
      ],
    );
  }
}

/// One photo on top. Like every photo in the app (photo_strip.dart), it is
/// not downloaded until someone taps it: a details page is opened many
/// times a day, and pulling every picture each time spends mobile data and
/// the storage quota. Once opened (or taken on this phone) it shows here.
class _HeroPhoto extends StatefulWidget {
  const _HeroPhoto(this.ref);

  final String ref;

  @override
  State<_HeroPhoto> createState() => _HeroPhotoState();
}

class _HeroPhotoState extends State<_HeroPhoto> {
  @override
  Widget build(BuildContext context) {
    final here = PhotoBytes.instance.cached(widget.ref) != null;
    return InkWell(
      onTap: () async {
        await openPhotoViewer(context, widget.ref);
        if (mounted) setState(() {});
      },
      child: here
          ? ShopPhotoImage(widget.ref)
          : Align(
              // Above the summary card's overlap, so it shows whole.
              alignment: const Alignment(0, -0.3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    SolarIconsOutline.gallery,
                    size: 40,
                    color: context.look.accentInk,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.photoTapToView,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The big name on a summary card, with an optional badge at its end (a
/// phone's grade).
class SummaryTitle extends StatelessWidget {
  const SummaryTitle(this.text, {super.key, this.badge});

  final String text;
  final Widget? badge;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
      ),
      if (badge case final badge?) ...[const SizedBox(width: 8), badge],
    ],
  );
}

/// The big amount on a summary card, shrunk to fit, with a pill beside it
/// (profit, what is still owed).
class SummaryAmount extends StatelessWidget {
  const SummaryAmount(this.text, {super.key, this.pill});

  final String text;
  final Widget? pill;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            text,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
        ),
      ),
      if (pill case final pill?) ...[const SizedBox(width: 8), pill],
    ],
  );
}

/// One section folded to a line: its name, a short answer, and an arrow.
/// A tap opens the section's full card under the line; a tap on the line
/// folds it again.
/// Keys: `fold-<keyName>` on the folded line, `fold-<keyName>-close` on the
/// same line while open.
class FoldRow extends StatefulWidget {
  // Keyed by its name, so a section stays open while the rows above it
  // change (a card that comes and goes).
  FoldRow({
    Key? key,
    required this.keyName,
    required this.title,
    required this.summary,
    required this.child,
    this.danger = false,
  }) : super(key: key ?? ValueKey(('FoldRow', keyName)));

  final String keyName;
  final String title;
  final String summary;
  final Widget child;

  /// The answer in red: something is missing (not signed, faults).
  final bool danger;

  @override
  State<FoldRow> createState() => _FoldRowState();
}

class _FoldRowState extends State<FoldRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    // Open, the line stays on top with its arrow turned up, and the card
    // sits under it: nothing is laid over the card, so a button at its
    // corner (the lock's Show) stays free.
    if (_open) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_line(open: true), const SizedBox(height: 6), widget.child],
      );
    }
    return _line(open: false);
  }

  Widget _line({required bool open}) {
    final c = context.shopColors;
    final tone = widget.danger && !open ? c.stop : Forest.ink600;
    // The page's own gap sits between rows; none is added here.
    return Semantics(
      button: true,
      expanded: open,
      child: Material(
        color: Forest.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: Key(
            open ? 'fold-${widget.keyName}-close' : 'fold-${widget.keyName}',
          ),
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _open = !open),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
            // A long title (Tamil, Hindi) takes up to 62% of the line and
            // wraps to two lines, so it never pushes past the edge.
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.62),
                    child: Text(
                      widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    // Open, the card below says it all.
                    child: open
                        ? const SizedBox.shrink()
                        : Text(
                            widget.summary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(fontSize: 13, color: tone),
                          ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    open
                        ? SolarIconsOutline.altArrowUp
                        : SolarIconsOutline.altArrowRight,
                    size: 18,
                    color: tone,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
