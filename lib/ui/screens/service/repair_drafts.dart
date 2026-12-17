import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../app/checkup_watch.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/checkup/checkup.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/service/repair_draft.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/green_white.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/shop_ui.dart';
import '../enquiries/enquiry_won.dart';
import 'service_form_sheet.dart';
import 'service_list_screen.dart' show spacedPhone;

/// REPAIRS NOT FINISHED YET (the owner's pick 2B, 2026-12-17)
///
/// One line on Repairs, there only while something waits, opening the page
/// that lists them.

/// Keeps the list of drafts read: at the start, and whenever a repair form
/// closes.
mixin _ReadsDrafts<T extends StatefulWidget> on State<T> {
  List<RepairDraft> drafts = const [];
  bool read = false;

  @override
  void initState() {
    super.initState();
    repairDraftsTick.addListener(_read);
    _read();
  }

  @override
  void dispose() {
    repairDraftsTick.removeListener(_read);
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
    final found = await readRepairDrafts(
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

class RepairDraftsLine extends StatefulWidget {
  const RepairDraftsLine({super.key});

  @override
  State<RepairDraftsLine> createState() => _RepairDraftsLineState();
}

class _RepairDraftsLineState extends State<RepairDraftsLine> with _ReadsDrafts {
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
          key: const Key('repair-drafts'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(builder: (_) => const RepairDraftsPage()),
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

class RepairDraftsPage extends StatefulWidget {
  const RepairDraftsPage({super.key});

  @override
  State<RepairDraftsPage> createState() => _RepairDraftsPageState();
}

/// Opens [d] to go on with, in its visit and for its enquiry. The saved job,
/// or null.
Future<ServiceOrder?> finishRepairDraft(
  BuildContext context,
  RepairDraft d,
) async {
  final visit = d.visitOf.isEmpty
      ? null
      : context.read<ServiceRepository>().byId(d.visitOf);
  final order = await openServiceSheet(
    context,
    draft: d.key,
    sameVisitAs: visit,
  );
  if (order != null && d.enquiryId.isNotEmpty && context.mounted) {
    await enquiryWonByRepair(context, d.enquiryId, order);
  }
  return order;
}

/// What the laptop read for a draft whose form has not taken it yet.
Map<String, String> waitingReadings(BuildContext context, LaptopCheck? check) {
  final result = check?.result;
  if (result == null) return const {};
  return repairReadings(
    result,
    shopBrands: context
        .read<SettingsRepository>()
        .settings
        .list(OptionKind.brands)
        .values,
  );
}

class _RepairDraftsPageState extends State<RepairDraftsPage> with _ReadsDrafts {
  Future<void> _finish(RepairDraft d) async {
    final order = await finishRepairDraft(context, d);
    if (order == null) return;
    // The last one is done: nothing left to look at here.
    if (mounted && drafts.every((x) => x.key == d.key)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final laptop = checkupWatchOf(context);
    return Scaffold(
      key: const Key('repair-drafts-page'),
      backgroundColor: GreenWhite.page,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Row(
              children: [
                IconButton.outlined(
                  key: const Key('repair-drafts-back'),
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
                  final read = waitingReadings(context, check);
                  return _DraftCard(
                    index: i,
                    draft: d.withReadings(read),
                    stand: check != null && check.stage == LaptopStage.read
                        ? read.isEmpty
                              ? LaptopStand.failed
                              : LaptopStand.read
                        : check?.stand ??
                              LaptopStand.values.asNameMap()[d.laptop] ??
                              LaptopStand.none,
                    onTap: () => _finish(d),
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

class _DraftCard extends StatelessWidget {
  const _DraftCard({
    required this.index,
    required this.draft,
    required this.stand,
    required this.onTap,
  });

  final int index;
  final RepairDraft draft;

  /// Where its laptop check stands.
  final LaptopStand stand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final laptopWord = switch (stand) {
      LaptopStand.waiting => l10n.lapDraftChecking,
      LaptopStand.read => l10n.lapRead,
      LaptopStand.expired => l10n.lapExpired,
      LaptopStand.failed => l10n.lapNotRead,
      LaptopStand.none || LaptopStand.skipped => null,
    };
    final left = [
      for (final s in draft.left)
        switch (s) {
          IntakeStep.customer => l10n.repStepCustomer,
          IntakeStep.issues => l10n.repStepLock,
          IntakeStep.money => l10n.repStepMoney,
        },
    ];
    final who = [
      if (draft.name.isNotEmpty) draft.name,
      if (draft.phone.isNotEmpty) spacedPhone(draft.phone),
    ].join(' · ');
    const small = TextStyle(fontSize: 12.5, color: GreenWhite.inkMuted);
    final card = Material(
      color: GreenWhite.surface,
      child: InkWell(
        key: Key('repair-draft-$index'),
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
                            key: Key('repair-draft-laptop-$index'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: stand == LaptopStand.read
                                  ? const Color(0xFFE9F9E4)
                                  : GreenWhite.surfaceMuted,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              word,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: stand == LaptopStand.read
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
                          : draft.modelNotSure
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
                    if (draft.complaints.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        draft.complaints
                            .map((c) => shopValue(context, c))
                            .join(', '),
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
              Text(
                l10n.repDraftFinish,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: GreenWhite.greenInk,
                ),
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
