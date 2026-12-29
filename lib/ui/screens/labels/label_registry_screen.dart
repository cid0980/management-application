import 'dart:async';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../app/auth_state.dart';
import '../../../domain/shops/permissions.dart';
import '../../../data/label_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../app/nav.dart' show openPage;
import '../../../domain/printing/sticker_layout.dart';
import '../../../domain/labels/label_target.dart';
import '../../../data/print_server.dart';
import '../../../domain/labels/label_entry.dart';
import '../../../domain/common/money.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/print_errors.dart';
import '../../widgets/busy.dart';
import '../../widgets/label_print_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import '../../widgets/contact_buttons.dart';
import '../../theme/green_white.dart';
import '../../shell/plus_room.dart';

/// THE LABEL REGISTRY
///
/// Every label the shop has printed, and what it points at. The page people
/// open when someone reads a number down the phone.
///
/// The number at the top is the **next** label, shown without consuming it.
/// Reading it must not take it: a page that burns a number every time somebody
/// opens it leaves gaps nobody can account for, and the shop counts its
/// stickers.
class LabelRegistryScreen extends StatefulWidget {
  const LabelRegistryScreen({super.key});

  @override
  State<LabelRegistryScreen> createState() => _LabelRegistryScreenState();
}

class _LabelRegistryScreenState extends State<LabelRegistryScreen> {
  // Open a record from a label and come back: the number is still here.
  String _query = SearchMemory.read('labels');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<LabelRepository>();

    if (repo.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.registryCouldNotLoad),
              const SizedBox(height: 8),
              Text(repo.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: repo.load,
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        ),
      );
    }

    final rows = [
      for (final e in repo.entries)
        if (_matches(e)) e,
    ]..sort((a, b) => b.number.compareTo(a.number));

    return Column(
      children: [
        // Stays put while the list scrolls, as on every page.
        NavySearchBlock(
          fieldKey: const Key('label-search'),
          memoryKey: 'labels',
          hint: context.l10n.searchLabels,
          onChanged: (v) {
            setState(() => _query = v);
            // Only the latest labels are on the phone; a typed number is
            // looked up on the server so an old sticker is still found.
            final n = int.tryParse(v.trim());
            if (n != null && v.trim().length >= 5) {
              repo.fetch(n).catchError((Object _) => null);
            }
          },
        ),
        Expanded(
          child: ListView.separated(
            padding: PlusRoom.under(context, const EdgeInsets.fromLTRB(16, 4, 16, 24)),
            itemCount: 1 + (rows.isEmpty ? 1 : rows.length),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => i == 0
                ? TotalBox(
                    key: const Key('label-next'),
                    parts: [
                      TotalPart(
                        context.l10n.nextLabelTitle,
                        value: '${repo.nextNumber}',
                      ),
                    ],
                    // The rule that stops two staff getting the same sticker.
                    helpKey: const Key('label-next-help'),
                    helpTitle: context.l10n.nextLabelTitle,
                    helpBody: context.l10n.oneCounterExplainer,
                  )
                : rows.isEmpty
                ? EmptyState(
                    icon: _query.isEmpty
                        ? SolarIconsOutline.tagPrice
                        : SolarIconsOutline.magnifier,
                    title: _query.isEmpty
                        ? context.l10n.nothingPrintedYet
                        : context.l10n.noLabelMatching(_query),
                  )
                : rise(_LabelRow(entry: rows[i - 1])),
          ),
        ),
      ],
    );
  }

  bool _matches(LabelEntry entry) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = [
      entry.number.toString(),
      entry.recordId,
      if (entry.kind != null) labelKindLabel(context, entry.kind),
      ...entry.snapshot.values.map((v) => v?.toString() ?? ''),
    ].join(' ').toLowerCase();
    return haystack.contains(q);
  }
}

class _LabelRow extends StatelessWidget {
  const _LabelRow({required this.entry});

  final LabelEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = context.read<LabelRepository>();
    // Resolved, so the row shows the current price rather than the printed
    // one — the same overlay the scanner uses.
    final view = repo.resolve(entry.number);
    // Staff open Labels to print a sticker again, and see no prices on it
    // (flow review #29, owner's H). Printing is the same for everyone.
    final showsPrice = _isOwner(context);

    final digits = entry.number.toString();
    // Right prints it again, left opens its record on top of this list, so
    // Back comes back here, to the same search (owner, 2026-12-22).
    return SwipeCard(
      id: 'label-${entry.number}',
      outline: GreenWhite.line,
      right: SwipeAction(
        icon: SolarIconsOutline.printer,
        label: context.l10n.labelPrintAgain,
        run: () => _reprint(context, view),
      ),
      left: view?.canOpen == true
          ? SwipeAction(
              icon: SolarIconsOutline.squareArrowRightUp,
              label: context.l10n.labelOpenRecord,
              run: () => openPage(context, view!.route!),
            )
          : null,
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          leading: SoftNumber(
            digits.substring(digits.length > 3 ? digits.length - 3 : 0),
          ),
          title: Text(
            '${entry.number} · ${view?.title ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  // An unreadable kind still lists: the number is real and stuck
                  // to something.
                  entry.kind == null
                      ? context.l10n.unreadableKind
                      : labelKindLabel(context, entry.kind),
                  if (showsPrice && view?.price != null)
                    rupees(view!.price),
                  if (entry.reprints > 0)
                    context.l10n.reprintedTimes('${entry.reprints}'),
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
              if (view != null && view.isStale)
                Text(
                  context.l10n.stickerOutOfDate(view.staleFields.join(', ')),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              if (view != null && !view.recordExists)
                Text(
                  context.l10n.recordGoneShowingPrinted,
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          trailing: const SwipeGrip(),
          titleAlignment: ListTileTitleAlignment.center,
        ),
      ),
    );
  }

  /// The owner sees the prices; staff do not. With no sign-in above the
  /// page (a test pumping it bare), it is the owner's view, as before.
  static bool _isOwner(BuildContext context) {
    try {
      return context.watch<AuthState>().can(Perm.seeCosts);
    } on ProviderNotFoundException {
      return true;
    }
  }

  /// "Printing…" over the screen while the label goes out.
  /// Which design and how many copies are asked first; closing that sheet
  /// prints nothing and counts no reprint.
  Future<void> _reprint(BuildContext context, LabelView? view) async {
    final choice = await pickLabelPrint(context, _use);
    if (choice == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final stopped = context.l10n.printStopped;
    await whileBusy(
      context,
      _sendReprint(context, view, choice),
      label: context.l10n.printingNow,
      // Cancel always says so: the sticker can be printed again from here.
      onCancel: () {
        messenger.showSnackBar(
          SnackBar(
            content: Text(stopped),
            persist: true,
            showCloseIcon: true,
            duration: const Duration(minutes: 10),
          ),
        );
      },
    );
  }

  /// Which of the shop's stickers this label prints with.
  StickerUse get _use => switch (entry.kind) {
    LabelTargetKind.secondHand => StickerUse.secondHand,
    LabelTargetKind.service => StickerUse.repair,
    _ => StickerUse.product,
  };

  Future<void> _sendReprint(
    BuildContext context,
    LabelView? view,
    LabelPrintChoice choice,
  ) async {
    final repo = context.read<LabelRepository>();
    final printer = context.read<PrintServer>();
    final messenger = ScaffoldMessenger.of(context);

    // The number is kept. A new number for the same record is a second sticker
    // that resolves somewhere the first one did not.
    final phones = context.read<SecondHandRepository?>();
    final repairs = context.read<ServiceRepository?>();
    // The reprint count is bookkeeping: sent alongside, and a refusal never
    // stops the sticker (record_label.dart).
    unawaited(
      repo
          .markReprinted(entry.number)
          .then<void>(
            (_) {},
            onError: (Object e) =>
                debugPrint('label ${entry.number} reprint count: $e'),
          ),
    );
    // The same sticker as from the record's own page, with its IMEI, RAM,
    // customer and the rest; a record that cannot be read prints what the
    // label itself kept.
    final job =
        await _fullJob(entry.number, view, phones, repairs) ??
        LabelPrintJob(
          number: entry.number,
          title: view?.title ?? '',
          subtitle: view?.subtitle ?? '',
          price: view?.price,
          use: _use,
        );
    if (!context.mounted) return;
    final printL10n = context.l10n;
    final result = await printer.printLabel(job.withChoice(choice));
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.sent
              ? context.l10n.labelSentToPrinter('${entry.number}')
              // A failed print is not a failed anything else.
              : printErrorText(printL10n, result.error!),
        ),
        // A sticker that did not print is said until it is closed.
        persist: !result.sent,
        showCloseIcon: !result.sent,
        duration: result.sent
            ? const Duration(seconds: 4)
            : const Duration(minutes: 10),
      ),
    );
  }

  Future<LabelPrintJob?> _fullJob(
    int number,
    LabelView? view,
    SecondHandRepository? phones,
    ServiceRepository? repairs,
  ) async {
    try {
      switch (entry.kind) {
        case LabelTargetKind.secondHand:
          final d = await phones
              ?.fetchById(entry.recordId)
              .timeout(const Duration(seconds: 5));
          return d == null
              ? null
              : LabelPrintJob.phone(
                  d,
                  number: number,
                  title: view?.title,
                  subtitle: view?.subtitle ?? '',
                  price: view?.price,
                );
        case LabelTargetKind.service:
          final o = await repairs
              ?.fetchById(entry.recordId)
              .timeout(const Duration(seconds: 5));
          return o == null ? null : LabelPrintJob.repair(o, number: number);
        case _:
          return null;
      }
    } catch (_) {
      return null;
    }
  }
}
