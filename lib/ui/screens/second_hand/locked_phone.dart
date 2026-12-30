import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/checkup/checkup.dart';
import '../../../l10n/l10n.dart';
import '../../theme/form_look.dart';
import '../../widgets/input_sheet.dart';
import '../../theme/green_white.dart';

/// A LOCKED PHONE, BEFORE THE SHOP PAYS FOR IT (boards A then B, owner,
/// 2026-12-17)
///
/// A sheet when the laptop finds a lock, then a red card over every step
/// until a new check finds none. It warns; it never stops a purchase.

const Color _red = Color(0xFF991B1B);
const Color _pink = Color(0xFFFFE0E0);

/// One lock in words: its name, whose it is or what it does, how it stands.
typedef _LockWords = ({String name, String detail, String state});

/// fmcheck puts several brand accounts in one finding ("Samsung account:
/// a***@x.com, vivo account: b***@y.com"): a line each.
List<_LockWords> _wordsOf(BuildContext context, PhoneLock lock) {
  final l10n = context.l10n;
  _LockWords one(String name, String detail, String state) =>
      (name: name, detail: detail, state: state);
  return switch (lock.key) {
    kGoogleLock => [
      one(
        l10n.lockGoogle,
        lock.value.isEmpty ? l10n.lockAfterReset : lock.value,
        l10n.lockSignedIn,
      ),
    ],
    kBrandLock => [
      for (final part in lock.value.split(', '))
        one(
          part.split(': ').first.trim().isEmpty
              ? l10n.lockOther
              : part.split(': ').first.trim(),
          l10n.lockAfterReset,
          l10n.lockSignedIn,
        ),
    ],
    kFindMyLock => [one(l10n.lockFindMy, l10n.lockAfterReset, l10n.lockOn)],
    kCompanyLock ||
    kSupervisedLock => [one(l10n.lockCompany, l10n.lockFromFar, l10n.lockOn)],
    _ => [one(l10n.lockOther, lock.value, l10n.lockOn)],
  };
}

/// [locks] as they are kept on the phone's record (`locks`): `key`, or
/// `key: whose` when the check said whose it is.
List<String> savedLocks(List<PhoneLock> locks) => [
  for (final l in locks) l.value.isEmpty ? l.key : '${l.key}: ${l.value}',
];

/// A lock as [savedLocks] kept it.
PhoneLock _lockFromSaved(String saved) {
  final at = saved.indexOf(': ');
  return at < 0
      ? PhoneLock(saved.trim())
      : PhoneLock(
          saved.substring(0, at).trim(),
          value: saved.substring(at + 2).trim(),
        );
}

/// The names of the locks kept on a phone's record, in words: "Google
/// account, Find My iPhone".
String lockNamesOf(BuildContext context, List<String> saved) {
  final names = {
    for (final s in saved)
      for (final w in _wordsOf(context, _lockFromSaved(s))) w.name,
  }.toList();
  return names.length == 2
      ? context.l10n.lockTwo(names.first, names.last)
      : names.join(', ');
}

bool _account(PhoneLock l) => l.key == kGoogleLock || l.key == kBrandLock;

/// What to ask the seller, each once.
Set<String> _tips(BuildContext context, List<PhoneLock> locks) => {
  for (final l in locks)
    switch (l.key) {
      kGoogleLock || kBrandLock => context.l10n.lockTipAccounts,
      kFindMyLock => context.l10n.lockTipFindMy,
      kCompanyLock || kSupervisedLock => context.l10n.lockTipCompany,
      _ => context.l10n.lockTipOther,
    },
};

enum LockedAnswer { again, dontBuy, carryOn }

/// Null when it was pulled down: the same as carrying on.
Future<LockedAnswer?> showLockedSheet(
  BuildContext context, {
  required List<PhoneLock> locks,
  required String device,
  bool canCheck = true,
}) => showInputSheet<LockedAnswer>(
  context: context,
  builder: (context) {
    final l10n = context.l10n;
    final look = context.look;
    const size = Size.fromHeight(56);
    void done(LockedAnswer a) => Navigator.of(context).pop(a);
    final rows = [for (final l in locks) ..._wordsOf(context, l)];
    return InputSheet(
      title: Row(
        key: const Key('locked-sheet'),
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: _pink,
              shape: BoxShape.circle,
            ),
            child: const Icon(SolarIconsOutline.lock, size: 24, color: _red),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.buyLockedT,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _red,
                  ),
                ),
                if (device.isNotEmpty)
                  Text(
                    device,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: look.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: look.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    SolarIconsOutline.closeCircle,
                    size: 20,
                    color: _red,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: look.ink,
                          ),
                        ),
                        if (r.detail.isNotEmpty)
                          Text(
                            r.detail,
                            style: TextStyle(
                              fontSize: 12,
                              color: look.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    r.state,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _red,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FormLook.green.track,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _tips(context, locks).join('\n\n'),
              style: TextStyle(fontSize: 13, height: 1.4, color: look.ink),
            ),
          ),
          const SizedBox(height: 14),
          // Not while a new check is already under way.
          if (canCheck) ...[
            FilledButton(
              key: const Key('locked-again'),
              style: FilledButton.styleFrom(minimumSize: size),
              onPressed: () => done(LockedAnswer.again),
              child: Text(l10n.buyCheckAgain),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton(
            key: const Key('locked-dont-buy'),
            style: OutlinedButton.styleFrom(minimumSize: size),
            onPressed: () => done(LockedAnswer.dontBuy),
            child: Text(l10n.buyDontBuy),
          ),
          const SizedBox(height: 4),
          TextButton(
            key: const Key('locked-carry-on'),
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: look.ink,
              side: const BorderSide(color: GreenWhite.edge),
              backgroundColor: GreenWhite.surfaceMuted,
            ),
            onPressed: () => done(LockedAnswer.carryOn),
            child: Text(l10n.buyCarryOnAnyway),
          ),
        ],
      ),
    );
  },
);

/// On top of every step while a lock is known.
class LockedCard extends StatelessWidget {
  const LockedCard({
    super.key,
    required this.locks,
    required this.onSee,
    required this.onAgain,
  });

  final List<PhoneLock> locks;
  final VoidCallback onSee;

  /// Null while a new check is already under way.
  final VoidCallback? onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = {
      for (final l in locks)
        for (final w in _wordsOf(context, l)) w.name,
    }.toList();
    final said = names.length == 2
        ? l10n.lockTwo(names.first, names.last)
        : names.join(', ');
    ButtonStyle pill({required bool filled}) => OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      backgroundColor: filled ? _red : Colors.white,
      foregroundColor: filled ? Colors.white : _red,
      side: const BorderSide(color: _red),
    );
    const bold = TextStyle(fontSize: 13, fontWeight: FontWeight.w700);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const Key('locked-card'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: BoxDecoration(
          color: _pink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(SolarIconsOutline.lock, size: 24, color: _red),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.buyLockedT,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _red,
                        ),
                      ),
                      Text(
                        locks.every(_account)
                            ? l10n.buyLockedAccounts(names.length, said)
                            : l10n.buyLockedFound(said),
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: _red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('locked-see'),
                    style: pill(filled: false),
                    onPressed: onSee,
                    child: Text(l10n.buySeeHow, style: bold),
                  ),
                ),
                if (onAgain != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      key: const Key('locked-card-again'),
                      style: pill(filled: true),
                      onPressed: onAgain,
                      child: Text(l10n.buyCheckAgain, style: bold),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
