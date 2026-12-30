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
import '../../widgets/page_top.dart';
import '../../../domain/common/contact_links.dart';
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
      return UnderPageTop(
        child: ErrorState(
          title: context.l10n.enquiriesCouldNotLoad,
          detail: repo.error!,
          onRetry: repo.load,
        ),
      );
    }

    // Read once per build, so every tab, count and row in this frame agrees
    // about what day it is.
    final now = DateTime.now();
    final all = repo.enquiries;
    final counts = enquiryTabCounts(all, query: _query, now: now);
    final rows = enquiryRows(all, tab: _tab, query: _query, now: now);
    final conversion = enquiryConversion(all);

    final l10n = context.l10n;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              key: const Key('enquiries-total'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageTop(
                  line: conversion.rate == null
                      ? l10n.openNothingClosed('${conversion.open}')
                      : l10n.enquiriesStillOpen(conversion.open),
                ),
                if (conversion.rate case final rate?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.enquiriesWonOfClosed(
                            conversion.won,
                            conversion.closed,
                          ),
                          style: kRowSmall,
                        ),
                        BigFigure('${(rate * 100).toStringAsFixed(0)}%'),
                        const SizedBox(height: 8),
                        SplitBar([
                          (conversion.won, GreenWhite.green),
                          (
                            conversion.closed - conversion.won,
                            GreenWhite.night,
                          ),
                        ]),
                        const SizedBox(height: 6),
                        BarEnds(
                          '${l10n.tabWon} ${conversion.won}',
                          l10n.enquiriesNotWon(
                            '${conversion.closed - conversion.won}',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          PinnedHeaderSliver(
            child: Material(
              color: GreenWhite.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NavySearchBlock(
                    fieldKey: const Key('enquiry-search'),
                    memoryKey: 'enquiries',
                    hint: l10n.searchEnquiries,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  LineTabs(
                    tabs: [
                      // "All" first in every filter bar (owner's rule).
                      for (final tab in [
                        EnquiryTab.all,
                        ...EnquiryTab.values.where((t) => t != EnquiryTab.all),
                      ])
                        (
                          key: Key('enquiries-tab-${tab.name}'),
                          label: enquiryTabLabel(context, tab),
                          count: counts[tab],
                          on: _tab == tab,
                          tap: () => setState(() {
                            SearchMemory.keepFilter('enquiries', tab.name);
                            _tab = tab;
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (repo.loading && all.isEmpty)
            SliverFillRemaining(
              child: LoadingWords(first: l10n.loadingEnquiries),
            )
          else if (rows.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: _query.isEmpty
                    ? SolarIconsOutline.chatRoundDots
                    : SolarIconsOutline.magnifier,
                title: _query.isEmpty
                    ? l10n.nothingInTab(enquiryTabLabel(context, _tab))
                    : l10n.noMatchFor(_query),
              ),
            )
          else
            SliverPadding(
              padding: PlusRoom.under(
                context,
                const EdgeInsets.fromLTRB(16, 0, 16, 96),
              ),
              sliver: SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (_, i) {
                  final e = rows[i];
                  // Swipe: right calls, left opens WhatsApp ([SwipeToContact]).
                  return rise(
                    SwipeToContact(
                      id: e.id,
                      radius: 0,
                      phone: e.customerPhone,
                      message: () => l10n.waEnquiry(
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
    final lifecycle = enquiry.lifecycleAt(now);
    final state = enquiryLifecycleLabel(context, lifecycle);
    final status = shopValue(context, enquiry.status);
    return DecoratedBox(
      key: Key('enquiry-row-${enquiry.id}'),
      decoration: kRowLine,
      child: InkWell(
        onTap: () => context.go('/enquiries/${enquiry.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              _DateBox(
                at: enquiry.followUpAt,
                late: lifecycle == EnquiryLifecycle.overdue,
                now: now,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enquiry.headline,
                      style: kRowName,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      [
                        if (enquiry.customerName.isNotEmpty)
                          enquiry.customerName,
                        formatPhone(enquiry.customerPhone),
                        if (enquiry.handledBy.isNotEmpty) enquiry.handledBy,
                      ].where((p) => p.isNotEmpty).join(' · '),
                      style: kRowSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 84),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      state,
                      style: kRowSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: switch (lifecycle) {
                          EnquiryLifecycle.overdue => GreenWhite.lossInk,
                          EnquiryLifecycle.open => GreenWhite.greenInk,
                          EnquiryLifecycle.closed => GreenWhite.ink,
                        },
                      ),
                    ),
                    // "Open" once, not twice (owner's screenshot, 24 Dec
                    // 2026): the status is said only when it adds
                    // something, like "Quoted".
                    if (status.toLowerCase() != state.toLowerCase())
                      Text(
                        status,
                        style: kRowSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                  ],
                ),
              ),
              // The line that says the row swipes, only with a number to
              // call.
              if (callUri(enquiry.customerPhone) != null) ...[
                const SizedBox(width: 10),
                const SwipeGrip(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The day to ring them back, as a small calendar leaf: red once it is late.
class _DateBox extends StatelessWidget {
  const _DateBox({required this.at, required this.late, required this.now});

  final DateTime? at;
  final bool late;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = at;
    final color = late ? GreenWhite.lossInk : GreenWhite.ink;
    // Month and weekday in the shop's language: "Dec", "Wed".
    final words = MaterialLocalizations.of(context);
    String monthOf(DateTime d) =>
        words.formatShortMonthDay(d).replaceAll(RegExp(r'[0-9,]'), '').trim();
    String weekdayOf(DateTime d) => words.formatMediumDate(d).split(',').first;
    Widget line(String words, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(words, maxLines: 1, style: style),
    );
    final timed = day != null && (day.hour != 0 || day.minute != 0);
    return Semantics(
      label: day == null
          ? l10n.noFollowUpSet
          : l10n.ringBackNamed(formatDayAndTimeIfSet(day)),
      excludeSemantics: true,
      child: Container(
        width: 56,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: late ? GreenWhite.lossInk : GreenWhite.edge,
            width: 1.5,
          ),
        ),
        child: day == null
            ? Padding(
                padding: const EdgeInsets.fromLTRB(4, 9, 4, 8),
                child: Column(
                  children: [
                    const Icon(
                      SolarIconsOutline.calendar,
                      size: 22,
                      color: GreenWhite.greenInk,
                    ),
                    const SizedBox(height: 3),
                    line(
                      l10n.enquiryNoDate,
                      kRowSmall.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),
                  line(
                    '${day.day}',
                    TextStyle(
                      fontSize: 19,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(3, 0, 3, 3),
                    child: line(
                      // The year only when it is another one.
                      day.year == now.year
                          ? monthOf(day)
                          : '${monthOf(day)} ${day.year}',
                      TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                  ColoredBox(
                    color: late ? GreenWhite.lossInk : GreenWhite.night,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 2,
                      ),
                      child: line(
                        timed ? formatTime12(day) : weekdayOf(day),
                        const TextStyle(
                          fontSize: 10.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: GreenWhite.onNight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
