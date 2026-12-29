import 'package:solar_icons/solar_icons.dart';

import '../../widgets/rise_in.dart';
import '../../../l10n/value_labels.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/enquiry_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/enquiries/enquiry.dart';
import '../../../domain/enquiries/enquiry_list.dart';
import '../../../domain/enquiries/enquiry_state.dart';
import 'enquiry_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import '../../../domain/common/contact_links.dart';
import '../../theme/app_theme.dart';
import '../../widgets/loading.dart';
import '../../widgets/contact_buttons.dart';
import '../../shell/shell_plus_scope.dart';
import '../../shell/plus_room.dart';

/// THE ENQUIRIES LIST
///
/// A call list. The first two tabs are the reason anybody opens it: what
/// should have been rung back already, and what needs ringing today.
///
/// Follow-up soonest first, with the unscheduled ones last — an enquiry with
/// no follow-up date is not urgent, it is just not scheduled, and letting it
/// sit at the top would imply otherwise.
class EnquiryListScreen extends StatefulWidget {
  const EnquiryListScreen({super.key});

  @override
  State<EnquiryListScreen> createState() => _EnquiryListScreenState();
}

class _EnquiryListScreenState extends State<EnquiryListScreen> {
  EnquiryTab _tab = SearchMemory.filter(
    'enquiries',
    EnquiryTab.values,
    EnquiryTab.open,
  );
  String _query = SearchMemory.read('enquiries');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<EnquiryRepository>();

    if (repo.error != null) {
      return ErrorState(
        title: context.l10n.enquiriesCouldNotLoad,
        detail: repo.error!,
        onRetry: repo.load,
      );
    }

    // Read once per build, so every tab, count and row in this frame agrees
    // about what day it is.
    final now = DateTime.now();
    final all = repo.enquiries;
    final counts = enquiryTabCounts(all, query: _query, now: now);
    final rows = enquiryRows(all, tab: _tab, query: _query, now: now);
    final conversion = enquiryConversion(all);

    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChipRow(
          greenWhite: true,
          children: [
            // All first in every filter bar (owner, 2026-12-12).
            for (final tab in [
              EnquiryTab.all,
              ...EnquiryTab.values.where((t) => t != EnquiryTab.all),
            ])
              CountChip(
                greenWhite: true,
                label: enquiryTabLabel(context, tab),
                count: counts[tab],
                selected: _tab == tab,
                onTap: () => setState(() {
                  SearchMemory.keepFilter('enquiries', tab.name);
                  _tab = tab;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TotalBox(
          key: const Key('enquiries-total'),
          parts: [
            // Words, not zero: nothing closed yet does not mean the shop wins
            // nothing.
            conversion.rate == null
                ? TotalPart(
                    context.l10n.openNothingClosed('${conversion.open}'),
                  )
                : TotalPart(
                    context.l10n.enquiriesWonOfClosed(
                      conversion.won,
                      conversion.closed,
                    ),
                    value: '${(conversion.rate! * 100).toStringAsFixed(0)}%',
                    note: context.l10n.enquiriesStillOpen(conversion.open),
                  ),
          ],
        ),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          NavySearchBlock(
            fieldKey: const Key('enquiry-search'),
            memoryKey: 'enquiries',
            hint: context.l10n.searchEnquiries,
            onChanged: (v) => setState(() => _query = v),
          ),
          Expanded(
            child: repo.loading && all.isEmpty
                ? LoadingWords(first: context.l10n.loadingEnquiries)
                : ListView.separated(
                    padding: PlusRoom.under(
                      context,
                      const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    ),
                    // The tabs and the black box scroll away with the list.
                    itemCount: 1 + (rows.isEmpty ? 1 : rows.length),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      if (i == 0) return head;
                      if (rows.isEmpty) {
                        return EmptyState(
                          icon: _query.isEmpty
                              ? SolarIconsOutline.chatRoundDots
                              : SolarIconsOutline.magnifier,
                          title: _query.isEmpty
                              ? context.l10n.nothingInTab(
                                  enquiryTabLabel(context, _tab),
                                )
                              : context.l10n.noMatchFor(_query),
                        );
                      }
                      final e = rows[i - 1];
                      return rise(
                        SwipeToContact(
                          id: e.id,
                          outline: GreenWhite.line,
                          phone: e.customerPhone,
                          message: () => context.l10n.waEnquiry(
                            e.customerName,
                            shopNameOf(context),
                            e.headline,
                          ),
                          child: _EnquiryRow(enquiry: e, now: now),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // In the frame the + above the bar is this page's Add (ShellPlusScope).
      floatingActionButton: ShellPlusScope.covers(context)
          ? null
          : FloatingActionButton.extended(
              key: const Key('enquiries-new'),
              heroTag: 'enquiry-new',
              onPressed: () => openEnquirySheet(context),
              icon: const Icon(SolarIconsOutline.addCircle),
              label: Text(context.l10n.record),
            ),
    );
  }
}

class _EnquiryRow extends StatelessWidget {
  const _EnquiryRow({required this.enquiry, required this.now});

  final Enquiry enquiry;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lifecycle = enquiry.lifecycleAt(now);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        visualDensity: VisualDensity.compact,
        onTap: () => context.go('/enquiries/${enquiry.id}'),
        // The question leads, because it is what somebody scanning the list is
        // looking for.
        title: Text(
          enquiry.headline,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                if (enquiry.customerName.isNotEmpty) enquiry.customerName,
                formatPhone(enquiry.customerPhone),
                if (enquiry.handledBy.isNotEmpty) enquiry.handledBy,
              ].where((p) => p.isNotEmpty).join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              enquiry.followUpAt == null
                  ? context.l10n.noFollowUpSet
                  : context.l10n.ringBackNamed(
                      formatDayAndTimeIfSet(enquiry.followUpAt!),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: lifecycle == EnquiryLifecycle.overdue
                    ? theme.colorScheme.error
                    : null,
              ),
            ),
          ],
        ),
        // At most a third of the row: a long Tamil status took the whole
        // width and the row could not be laid out (overflow sweep).
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _LifecycleChip(lifecycle: lifecycle),
                  // The raw status too, but only when it says something the
                  // pill does not ("Open / Open" said it twice — FM #55).
                  if (shopValue(context, enquiry.status).toLowerCase() !=
                      enquiryLifecycleLabel(context, lifecycle).toLowerCase())
                    Text(
                      shopValue(context, enquiry.status),
                      style: theme.textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                ],
              ),
            ),
            // It slides only when there is a number to ring.
            if (callUri(enquiry.customerPhone) != null) ...[
              const SizedBox(width: 10),
              const SwipeGrip(),
            ],
          ],
        ),
        titleAlignment: ListTileTitleAlignment.center,
      ),
    );
  }
}

class _LifecycleChip extends StatelessWidget {
  const _LifecycleChip({required this.lifecycle});

  final EnquiryLifecycle lifecycle;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final (Color bg, Color fg) = switch (lifecycle) {
      EnquiryLifecycle.overdue => (c.stopSoft, c.stop),
      EnquiryLifecycle.open => (GreenWhite.soft, GreenWhite.greenInk),
      EnquiryLifecycle.closed => (c.doneSoft, c.done),
    };
    return StatusPill(
      enquiryLifecycleLabel(context, lifecycle),
      color: fg,
      soft: bg,
    );
  }
}
