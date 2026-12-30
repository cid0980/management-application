import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/green_white.dart';
import '../theme/form_look.dart';

import 'package:solar_icons/solar_icons.dart';

import '../theme/app_theme.dart';
import '../theme/forest.dart';
import '../../data/shop_photos.dart';
import '../../l10n/l10n.dart';
import '../../domain/common/phone.dart';
import 'contact_buttons.dart';
import 'photo_viewer.dart';
import 'shop_photo_image.dart';
import 'opened_part.dart';
import 'total_box.dart';

/// THE DETAILS PAGE LAYOUT (owner's pick B, 2026-12-13; every details page
/// since the owner's "do the same design pattern for all other details page
/// just like in handset", same day)
///
/// Look F1 with colour (owner, 30 Dec 2026): a big photo on top, the name
/// under it, the facts people look for first on pale green ([FactBoxes]), one
/// black card with the money ([NightAmount]), who to ring ([PersonCard]),
/// the other facts in view ([FactGrid]) and the rest folded to lines in one
/// card ([FoldGroup] of [FoldRow]s).
///
/// [DetailHero] is the top: the record's photos, swiped sideways, over the
/// name; with no photo, a small mark (icon or initials) beside the name.
class DetailHero extends StatefulWidget {
  const DetailHero({
    super.key,
    required this.summary,
    this.photos = const [],
    this.icon = SolarIconsOutline.smartphone,
    this.initials,
    this.photosKey,
    this.summaryKey,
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

  @override
  State<DetailHero> createState() => _DetailHeroState();
}

class _DetailHeroState extends State<DetailHero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final summary = KeyedSubtree(key: widget.summaryKey, child: widget.summary);
    // No photo: a small mark beside the name, never a big empty panel.
    if (photos.isEmpty) {
      return Row(
        children: [
          _mark(),
          const SizedBox(width: 14),
          Expanded(child: summary),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 250,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              color: GreenWhite.soft,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: GreenWhite.edge),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView(
                    key: widget.photosKey,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final (i, p) in photos.indexed)
                        _HeroPhoto(p, load: i == 0),
                    ],
                  ),
                  if (photos.length > 1) ...[
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: GreenWhite.night,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            context.l10n.dtlPhotoCount('${photos.length}'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: GreenWhite.onNight,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      bottom: 16,
                      child: IgnorePointer(child: _dots(photos.length)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        summary,
      ],
    );
  }

  Widget _mark() {
    final initials = widget.initials;
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: GreenWhite.soft,
        borderRadius: BorderRadius.circular(20),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: initials != null && initials.isNotEmpty
          ? Text(
              initials,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: GreenWhite.greenInk,
              ),
            )
          : Icon(widget.icon, size: 34, color: GreenWhite.greenInk),
    );
  }

  Widget _dots(int count) => Row(
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 5),
          width: i == _page ? 16 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == _page ? GreenWhite.green : GreenWhite.onNightMuted,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
    ],
  );
}

/// One photo on top. The first one loads by itself (owner, 30 Dec 2026) and
/// is kept on the phone, so it is downloaded once. The others, like every
/// photo in the app (photo_strip.dart), wait for a tap: pulling every picture
/// spends mobile data and the storage quota.
class _HeroPhoto extends StatefulWidget {
  const _HeroPhoto(this.ref, {this.load = false});

  final String ref;
  final bool load;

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
      child: here || widget.load
          ? ShopPhotoImage(widget.ref)
          : Align(
              alignment: Alignment.center,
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
    this.icon,
    this.danger = false,
  }) : super(key: key ?? ValueKey(('FoldRow', keyName)));

  /// The section's icon, on a pale green square.
  final IconData? icon;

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
    // Alone on the page: a card of its own.
    if (!_Grouped.of(context)) return LinedCard(children: [_row()]);
    return _row();
  }

  Widget _row() {
    // Open, the line stays on top with its arrow turned up, and the card
    // sits under it: nothing is laid over the card, so a button at its
    // corner (the lock's Show) stays free.
    if (_open) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _line(open: true),
          OpenedPart(child: widget.child),
        ],
      );
    }
    return _line(open: false);
  }

  Widget _line({required bool open}) {
    final c = context.shopColors;
    final tone = widget.danger && !open ? c.stop : GreenWhite.inkMuted;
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
            padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
            // A long title (Tamil, Hindi) takes up to 62% of the line and
            // wraps to two lines, so it never pushes past the edge.
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  if (widget.icon case final icon?) ...[
                    SoftIcon(icon),
                    const SizedBox(width: 12),
                  ],
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth:
                          (box.maxWidth - (widget.icon == null ? 0 : 48)) *
                          0.62,
                      minHeight: 36,
                    ),
                    child: Align(
                      widthFactor: 1,
                      alignment: AlignmentDirectional.centerStart,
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

/// The folded sections of a page in one card with thin lines between them.
class FoldGroup extends StatelessWidget {
  const FoldGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _Grouped(
    child: LinedCard(
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0) LinedCard.line,
          w,
        ],
      ],
    ),
  );
}

/// Marks the rows inside a [FoldGroup]: the card draws the edge.
class _Grouped extends InheritedWidget {
  const _Grouped({required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Grouped>() != null;

  @override
  bool updateShouldNotify(_Grouped old) => false;
}

/// The two or three facts a person looks for first, big on pale green (RAM,
/// storage, colour; the problem of a repair). An empty one is left out.
class FactBoxes extends StatelessWidget {
  const FactBoxes(this.facts, {super.key});

  /// Label to value; a value in red says something is wrong.
  final List<(String label, String value, {bool danger})> facts;

  @override
  Widget build(BuildContext context) {
    final shown = facts.where((f) => f.$2.trim().isNotEmpty).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, f) in shown.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 9, 10, 10),
                decoration: BoxDecoration(
                  color: f.danger
                      ? context.shopColors.stopSoft
                      : GreenWhite.soft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: f.danger ? context.shopColors.stop : GreenWhite.edge,
                  ),
                ),
                child: _LabelValue(
                  f.$1,
                  f.$2,
                  size: 17,
                  ink: f.danger ? context.shopColors.stop : GreenWhite.ink,
                  labelInk: f.danger
                      ? context.shopColors.stop
                      : GreenWhite.greenInk,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LabelValue extends StatelessWidget {
  const _LabelValue(
    this.label,
    this.value, {
    this.size = 15,
    this.ink = GreenWhite.ink,
    this.labelInk = GreenWhite.inkMuted,
  });

  final String label;
  final String value;
  final double size;
  final Color ink;
  final Color labelInk;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: labelInk),
      ),
      const SizedBox(height: 1),
      Text(
        value,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: size,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
    ],
  );
}

/// The page's one black card: the amount that matters, with up to three
/// short lines beside it. With a [child], a tap opens all of the money under
/// it, with the same keys as a [FoldRow].
class NightAmount extends StatefulWidget {
  const NightAmount({
    super.key,
    required this.label,
    required this.amount,
    this.side = const [],
    this.keyName,
    this.child,
  });

  final String label;
  final String amount;

  /// Text in white, or a pill.
  final List<Widget> side;
  final String? keyName;
  final Widget? child;

  @override
  State<NightAmount> createState() => _NightAmountState();
}

class _NightAmountState extends State<NightAmount> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final folds = widget.child != null;
    final card = Material(
      color: GreenWhite.night,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: !folds
            ? null
            : Key(
                _open
                    ? 'fold-${widget.keyName}-close'
                    : 'fold-${widget.keyName}',
              ),
        onTap: folds ? () => setState(() => _open = !_open) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: GreenWhite.onNightMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        widget.amount,
                        style: const TextStyle(
                          fontSize: 29,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: GreenWhite.onNight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.side.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: DefaultTextStyle.merge(
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: GreenWhite.onNight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: widget.side,
                    ),
                  ),
                ),
              ],
              if (folds) ...[
                const SizedBox(width: 6),
                Icon(
                  _open
                      ? SolarIconsOutline.altArrowUp
                      : SolarIconsOutline.altArrowRight,
                  size: 18,
                  color: GreenWhite.onNight,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(button: folds, expanded: folds ? _open : null, child: card),
        if (folds && _open) ...[const SizedBox(height: 6), widget.child!],
      ],
    );
  }
}

/// Who to ring: the name (a tap opens their page), the number, and Call and
/// WhatsApp beside it, never behind a tap.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.role,
    required this.name,
    required this.phone,
    required this.message,
    this.nameKey,
    this.onOpen,
    this.address = '',
    this.addressKey,
  });

  final String role;
  final String name;
  final String phone;
  final String message;
  final Key? nameKey;
  final VoidCallback? onOpen;
  final String address;
  final Key? addressKey;

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (role.isNotEmpty)
          Text(
            role,
            style: const TextStyle(fontSize: 12.5, color: GreenWhite.inkMuted),
          ),
        if (name.isNotEmpty)
          Text(
            name,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: GreenWhite.ink,
            ),
          ),
        if (address.isNotEmpty)
          Text(
            address,
            key: addressKey,
            style: const TextStyle(fontSize: 13, color: GreenWhite.inkMuted),
          ),
      ],
    );
    final who = Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          const SoftIcon(SolarIconsOutline.user),
          const SizedBox(width: 12),
          Expanded(child: words),
          if (onOpen != null)
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 18,
              color: GreenWhite.greenInk,
            ),
        ],
      ),
    );
    // The name over the number, a line between: no pill round the name
    // (owner, 30 Dec 2026). With a page of their own the whole line opens it.
    return LinedCard(
      children: [
        if (role.isNotEmpty || name.isNotEmpty || address.isNotEmpty)
          onOpen == null
              ? KeyedSubtree(key: nameKey, child: who)
              : Semantics(
                  button: true,
                  child: InkWell(key: nameKey, onTap: onOpen, child: who),
                ),
        if (phone.isNotEmpty) ...[
          if (role.isNotEmpty || name.isNotEmpty || address.isNotEmpty)
            LinedCard.line,
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 7, 12, 7),
            // On a narrow phone the buttons go under the number: the number
            // is never squeezed.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        formatPhone(phone),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.ink,
                        ),
                      ),
                    ),
                    CopyButton(
                      key: const Key('copy-phone'),
                      text: phone,
                      tooltip: context.l10n.dtlCopyNumber,
                      said: context.l10n.dtlNumberCopied,
                    ),
                  ],
                ),
                ContactButtons.beside(phone: phone, message: message),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Copies a number: one small box for the IMEI and a person's number on every
/// details page (owner, 30 Dec 2026).
class CopyButton extends StatelessWidget {
  const CopyButton({
    super.key,
    required this.text,
    required this.tooltip,
    required this.said,
  });

  final String text;
  final String tooltip;

  /// Shown once it is copied.
  final String said;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    // The place to tap is bigger than the box.
    icon: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: GreenWhite.edge),
      ),
      child: const Icon(
        SolarIconsOutline.copy,
        size: 17,
        color: GreenWhite.greenInk,
      ),
    ),
    onPressed: () async {
      final messenger = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showSnackBar(SnackBar(content: Text(said)));
    },
  );
}

/// One cell of a [FactGrid]. With a [child] a tap opens all of it under the
/// grid's row.
class FactCell {
  const FactCell(
    this.label,
    this.value, {
    this.keyName,
    this.child,
    this.danger = false,
  });

  final String label;
  final String value;
  final String? keyName;
  final Widget? child;
  final bool danger;
}

/// The other facts in view, two in a row, under the IMEI and its copy button.
class FactGrid extends StatefulWidget {
  const FactGrid({super.key, this.imei = '', required this.cells});

  /// The number alone; empty: no line for it.
  final String imei;
  final List<FactCell> cells;

  @override
  State<FactGrid> createState() => _FactGridState();
}

class _FactGridState extends State<FactGrid> {
  final _open = <String>{};

  Widget _cell(BuildContext context, FactCell c) {
    final name = c.keyName;
    final open = _open.contains(name);
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      child: Row(
        // The two names of a line stand level, however long a value is.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _LabelValue(
              c.label,
              c.value,
              ink: c.danger ? context.shopColors.stop : GreenWhite.ink,
            ),
          ),
          if (c.child != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Icon(
                open
                    ? SolarIconsOutline.altArrowUp
                    : SolarIconsOutline.altArrowDown,
                size: 16,
                color: GreenWhite.greenInk,
              ),
            ),
        ],
      ),
    );
    if (c.child == null || name == null) return body;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        key: Key(open ? 'fold-$name-close' : 'fold-$name'),
        onTap: () =>
            setState(() => open ? _open.remove(name) : _open.add(name)),
        child: body,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cells = widget.cells;
    final imei = widget.imei;
    return LinedCard(
      children: [
        if (imei.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
            child: Row(
              children: [
                Expanded(child: _LabelValue('IMEI', imei, size: 16.5)),
                CopyButton(
                  key: const Key('copy-imei'),
                  text: imei,
                  tooltip: context.l10n.dtlCopyImei,
                  said: context.l10n.dtlImeiCopied,
                ),
              ],
            ),
          ),
        for (var i = 0; i < cells.length; i += 2) ...[
          if (i > 0 || imei.isNotEmpty) LinedCard.line,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _cell(context, cells[i])),
                if (i + 1 < cells.length) ...[
                  const VerticalDivider(width: 1, color: GreenWhite.line),
                  Expanded(child: _cell(context, cells[i + 1])),
                ],
              ],
            ),
          ),
          for (final c in cells.skip(i).take(2))
            if (c.child != null && _open.contains(c.keyName))
              OpenedPart(child: c.child!),
        ],
      ],
    );
  }
}
