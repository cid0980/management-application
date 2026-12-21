import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/auth_state.dart';
import '../../app/checkup_watch.dart';
import '../../domain/common/form_draft.dart';
import '../../domain/common/laptop_draft.dart';
import '../../l10n/l10n.dart';
import '../screens/service/laptop_check.dart' show checkupWatchOf;
import '../screens/service/service_list_screen.dart' show spacedPhone;
import '../theme/form_look.dart' show GreenWhitePage;
import '../theme/green_white.dart';
import 'contact_buttons.dart';
import 'input_sheet.dart';
import 'shop_ui.dart';

/// FORMS NOT FINISHED YET (the owner's pick 2B, 2026-12-17)
///
/// One line on the list they belong to (Repairs, Mobiles), there only while
/// something waits, opening the page that lists them. The same two for a
/// repair and for a phone being bought.

/// What is different between the two.
class DraftKind<T extends LaptopDraft> {
  const DraftKind({
    required this.name,
    required this.tick,
    required this.load,
    required this.readings,
    required this.withReadings,
    required this.finish,
    required this.left,
    this.about,
    this.unsure,
    this.locked,
  });

  /// Starts every widget key here: 'repair', 'buy'.
  final String name;

  /// Goes up when one of these forms closes: the drafts are read again.
  final ValueNotifier<int> tick;
  final Future<List<T>> Function(DraftStore store, {String? shopId}) load;

  /// What the laptop read for a draft whose form has not taken it yet.
  final Map<String, String> Function(BuildContext context, LaptopCheck? check)
  readings;
  final T Function(T draft, Map<String, String> read) withReadings;

  /// Opens it to go on with; true when it was saved.
  final Future<bool> Function(BuildContext context, T draft) finish;

  /// The steps with something missing, by their names.
  final List<String> Function(BuildContext context, T draft) left;

  /// One more line about it, or empty.
  final String Function(BuildContext context, T draft)? about;

  /// Its model was answered "Not sure".
  final bool Function(T draft)? unsure;

  /// A lock was found on it.
  final bool Function(T draft, LaptopCheck? check)? locked;
}

/// Keeps the list of drafts read: at the start, and whenever a form closes.
mixin _ReadsDrafts<D extends LaptopDraft, W extends StatefulWidget>
    on State<W> {
  DraftKind<D> get kind;
  List<D> drafts = const [];
  bool read = false;

  @override
  void initState() {
    super.initState();
    kind.tick.addListener(_read);
    _read();
  }

  @override
  void dispose() {
    kind.tick.removeListener(_read);
    super.dispose();
  }

  Future<void> _read() async {
    final laptop = checkupWatchOf(context);
    final DraftStore store;
    try {
      store = context.read<DraftStore>();
    } on ProviderNotFoundException {
      return;
    }
    final found = await kind.load(
      store,
      shopId: context.read<AuthState>().shopId,
    );
    if (!mounted) return;
    // The app was closed while the laptop was at it: asked about again.
    for (final d in found) {
      if (d.laptop == LaptopStand.waiting.name) {
        laptop?.resume(d.key, d.checkupId);
      }
    }
    setState(() {
      drafts = found;
      read = true;
    });
  }
}

class DraftsLine<T extends LaptopDraft> extends StatefulWidget {
  const DraftsLine({super.key, required this.kind});

  final DraftKind<T> kind;

  @override
  State<DraftsLine<T>> createState() => _DraftsLineState<T>();
}

class _DraftsLineState<T extends LaptopDraft> extends State<DraftsLine<T>>
    with _ReadsDrafts<T, DraftsLine<T>> {
  @override
  DraftKind<T> get kind => widget.kind;

  @override
  Widget build(BuildContext context) {
    if (drafts.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    // Whose they are, so the right one is remembered at a glance.
    final who = [
      for (final d in drafts)
        [
          d.name,
          d.device,
          d.phone,
        ].firstWhere((p) => p.isNotEmpty, orElse: () => ''),
    ].where((p) => p.isNotEmpty).join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: GreenWhite.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('${kind.name}-drafts'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) => GreenWhitePage(child: DraftsPage<T>(kind: kind)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                const Icon(
                  SolarIconsOutline.documentText,
                  size: 20,
                  color: GreenWhite.ink,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.repDraftsCount(drafts.length),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.ink,
                        ),
                      ),
                      Text(
                        who.isEmpty ? l10n.repDraftsOnly : who,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: GreenWhite.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  SolarIconsOutline.altArrowRight,
                  size: 18,
                  color: GreenWhite.ink,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DraftsPage<T extends LaptopDraft> extends StatefulWidget {
  const DraftsPage({super.key, required this.kind});

  final DraftKind<T> kind;

  @override
  State<DraftsPage<T>> createState() => _DraftsPageState<T>();
}

class _DraftsPageState<T extends LaptopDraft> extends State<DraftsPage<T>>
    with _ReadsDrafts<T, DraftsPage<T>> {
  @override
  DraftKind<T> get kind => widget.kind;

  Future<void> _finish(T d) async {
    if (!await kind.finish(context, d)) return;
    // The last one is done: nothing left to look at here.
    if (mounted && drafts.every((x) => x.key == d.key)) {
      // This page, not whatever is on top: a sheet the saved form opened
      // (a new repair's "what next") may be over it.
      final navigator = Navigator.of(context);
      final page = ModalRoute.of(context);
      if (page != null && !page.isCurrent) {
        navigator.removeRoute(page);
      } else {
        navigator.pop();
      }
    }
  }

  Future<void> _throw(T d) async {
    final store = context.read<DraftStore>();
    final laptop = checkupWatchOf(context);
    if (!await confirmThrowDraft(context)) return;
    laptop?.stop(d.key);
    await store.clear(d.key);
    // This page and the line on the list read what is left.
    kind.tick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final laptop = checkupWatchOf(context);
    return Scaffold(
      key: Key('${kind.name}-drafts-page'),
      backgroundColor: GreenWhite.page,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Row(
              children: [
                IconButton.outlined(
                  key: Key('${kind.name}-drafts-back'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  style: IconButton.styleFrom(
                    fixedSize: const Size(44, 44),
                    foregroundColor: GreenWhite.ink,
                    side: const BorderSide(color: GreenWhite.line),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(SolarIconsOutline.altArrowLeft, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.drafts,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.ink,
                        ),
                      ),
                      Text(
                        l10n.repDraftsOnly,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: GreenWhite.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (read && drafts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(
                  l10n.repNoDrafts,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: GreenWhite.inkMuted),
                ),
              ),
            for (final (i, d) in drafts.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              ListenableBuilder(
                listenable: laptop ?? Listenable.merge(const []),
                builder: (context, _) {
                  final check = laptop?.of(d.key);
                  final read = kind.readings(context, check);
                  return _DraftCard<T>(
                    kind: kind,
                    index: i,
                    draft: kind.withReadings(d, read),
                    locked: kind.locked?.call(d, check) ?? false,
                    stand: check != null && check.stage == LaptopStage.read
                        ? read.isEmpty
                              ? LaptopStand.failed
                              : LaptopStand.read
                        : check?.stand ??
                              LaptopStand.values.asNameMap()[d.laptop] ??
                              LaptopStand.none,
                    onTap: () => _finish(d),
                    onThrow: () => _throw(d),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DraftCard<T extends LaptopDraft> extends StatelessWidget {
  const _DraftCard({
    required this.kind,
    required this.locked,
    required this.index,
    required this.draft,
    required this.stand,
    required this.onTap,
    required this.onThrow,
  });

  final DraftKind<T> kind;
  final bool locked;
  final int index;
  final T draft;

  /// Where its laptop check stands.
  final LaptopStand stand;
  final VoidCallback onTap;
  final VoidCallback onThrow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final laptopWord = switch (stand) {
      _ when locked => l10n.buyLockedWord,
      LaptopStand.waiting => l10n.lapDraftChecking,
      LaptopStand.read => l10n.lapRead,
      LaptopStand.expired => l10n.lapExpired,
      LaptopStand.failed => l10n.lapNotRead,
      LaptopStand.none || LaptopStand.skipped => null,
    };
    final left = kind.left(context, draft);
    final about = kind.about?.call(context, draft) ?? '';
    final who = [
      if (draft.name.isNotEmpty) draft.name,
      if (draft.phone.isNotEmpty) spacedPhone(draft.phone),
    ].join(' · ');
    const small = TextStyle(fontSize: 12.5, color: GreenWhite.inkMuted);
    final card = Material(
      color: GreenWhite.surface,
      child: InkWell(
        key: Key('${kind.name}-draft-$index'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 18, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.draftStatus,
                          style: small.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (laptopWord case final word?)
                          Container(
                            key: Key('${kind.name}-draft-laptop-$index'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: locked
                                  ? const Color(0xFFFFE0E0)
                                  : stand == LaptopStand.read
                                  ? const Color(0xFFE9F9E4)
                                  : GreenWhite.surfaceMuted,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              word,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: locked
                                    ? GreenWhite.lossInk
                                    : stand == LaptopStand.read
                                    ? GreenWhite.greenInk
                                    : GreenWhite.ink,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      draft.device.isEmpty
                          ? stand == LaptopStand.waiting
                                ? l10n.lapNotYet
                                : l10n.repDraftNoPhone
                          : (kind.unsure?.call(draft) ?? false)
                          ? '${draft.device} · ${l10n.repModelNotSure}'
                          : draft.device,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: GreenWhite.ink,
                      ),
                    ),
                    if (about.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small.copyWith(fontSize: 13),
                      ),
                    ],
                    if (who.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        who,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    ],
                    const SizedBox(height: 3),
                    Text(
                      left.isEmpty
                          ? l10n.repDraftReady
                          : l10n.repStillMissing(left.join(', ')),
                      style: small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.repDraftFinish,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.greenInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    key: Key('${kind.name}-draft-throw-$index'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: onThrow,
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            SolarIconsOutline.trashBinMinimalistic,
                            size: 16,
                            color: GreenWhite.lossInk,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            l10n.discardChangesYes,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: GreenWhite.lossInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return CustomPaint(
      foregroundPainter: const DashedOutline(GreenWhite.inkMuted, radius: 16),
      child: draft.phone.isEmpty
          ? ClipRRect(borderRadius: BorderRadius.circular(16), child: card)
          : SwipeToContact(
              id: draft.key,
              phone: draft.phone,
              message: () => '',
              child: card,
            ),
    );
  }
}

/// Asked before a draft is thrown away; it cannot be brought back.
Future<bool> confirmThrowDraft(BuildContext context) {
  final l10n = context.l10n;
  return confirmSheet(
    context,
    title: l10n.draftThrowTitle,
    body: l10n.draftThrowBody,
    yes: l10n.discardChangesYes,
    no: l10n.draftThrowNo,
    yesKey: const Key('discard-confirm'),
  );
}
