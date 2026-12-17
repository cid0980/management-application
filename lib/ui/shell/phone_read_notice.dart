import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/checkup_watch.dart';
import '../../domain/common/form_draft.dart';
import '../../domain/common/laptop_draft.dart';
import '../../domain/inventory/purchase_draft.dart';
import '../../domain/service/repair_draft.dart';
import '../../l10n/l10n.dart';
import '../screens/second_hand/purchase_drafts.dart';
import '../screens/service/repair_drafts.dart';

/// "PRIYA S'S PHONE IS READ", WHEREVER STAFF ARE (owner's board, 2026-12-17)
///
/// A repair or a purchase kept as a draft while the laptop checks: when the phone is read,
/// this comes up over any page or open form, with Open to go on with it. It
/// leaves by itself; the draft on Repairs or Mobiles says "Phone read" as well.
class PhoneReadNotice extends StatefulWidget {
  const PhoneReadNotice({super.key, required this.child, required this.page});

  final Widget child;

  /// A place to open the form from: this sits above the app's pages.
  final BuildContext? Function() page;

  static const stays = Duration(seconds: 12);

  @override
  State<PhoneReadNotice> createState() => _PhoneReadNoticeState();
}

class _PhoneReadNoticeState extends State<PhoneReadNotice> {
  CheckupWatch? _watch;
  LaptopDraft? _draft;
  Timer? _leaves;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    CheckupWatch? watch;
    try {
      watch = Provider.of<CheckupWatch>(context);
    } on ProviderNotFoundException {
      watch = null;
    }
    if (identical(watch, _watch)) return;
    _watch?.notice.removeListener(_changed);
    _watch = watch?..notice.addListener(_changed);
  }

  @override
  void dispose() {
    _leaves?.cancel();
    _watch?.notice.removeListener(_changed);
    super.dispose();
  }

  Future<void> _changed() async {
    final key = _watch?.notice.value;
    _leaves?.cancel();
    if (key == null) {
      if (_draft != null) setState(() => _draft = null);
      return;
    }
    // Read now, not when it was started: the name may have come since.
    final kept = await context.read<DraftStore>().read(key);
    if (!mounted || _watch?.notice.value != key) return;
    if (kept == null) return;
    setState(
      () => _draft = key.startsWith(kRepairDraftPrefix)
          ? RepairDraft(kept)
          : PurchaseDraft(kept),
    );
    _leaves = Timer(PhoneReadNotice.stays, _away);
  }

  void _away() {
    _watch?.notice.value = null;
  }

  void _open(LaptopDraft d) {
    _away();
    final page = widget.page();
    if (page == null || !page.mounted) return;
    switch (d) {
      case final RepairDraft d:
        finishRepairDraft(page, d);
      case final PurchaseDraft d:
        finishPurchaseDraft(page, d);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kept = _draft;
    return Stack(
      children: [widget.child, if (kept != null) _card(context, kept)],
    );
  }

  Widget _card(BuildContext context, LaptopDraft kept) {
    final l10n = context.l10n;
    final check = _watch?.of(kept.key);
    final (LaptopDraft d, locked) = switch (kept) {
      final PurchaseDraft p => (
        p.withReadings(purchaseDrafts.readings(context, check)),
        purchaseDrafts.locked!(p, check),
      ),
      final RepairDraft r => (
        r.withReadings(waitingReadings(context, check)),
        false,
      ),
      _ => (kept, false),
    };
    final media = MediaQuery.of(context);
    return Positioned(
      left: 12,
      right: 12,
      // Above a form's own buttons, and above the keyboard.
      bottom: 92 + media.padding.bottom + media.viewInsets.bottom,
      child: Semantics(
        liveRegion: true,
        child: Material(
          key: const Key('phone-read-notice'),
          color: const Color(0xFF111111),
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                const Icon(
                  SolarIconsOutline.checkCircle,
                  size: 22,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.name.isEmpty
                            ? l10n.lapIsReadNoName
                            : l10n.lapIsRead(d.name),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if (d.device.isNotEmpty || locked)
                        Text(
                          [
                            if (d.device.isNotEmpty) d.device,
                            if (locked) l10n.buyLockedT,
                          ].join(' · '),
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: Color(0xFFD9DCD9),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  key: const Key('phone-read-open'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF111111),
                  ),
                  onPressed: () => _open(d),
                  child: Text(l10n.lapOpen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
