/// CHANGES MADE WITHOUT INTERNET
///
/// Most buttons on a record page (a repair's status, a tick, a cost, a part,
/// a payment, a phone sent for repair) read the record and write the change
/// as one step on the server, a transaction, so two phones cannot undo each
/// other. A transaction cannot run without internet at all: offline, those
/// buttons failed.
///
/// Offline, the same rule now runs on this phone's own copy of the record
/// and the change is written as an ordinary update, which Firestore keeps on
/// the phone and sends when the connection is back ([localWrite]). Two things
/// keep two offline phones from undoing each other:
///
/// - A list that only grew (a payment, a history line, a part) is written as
///   "add these" ([FieldValue.arrayUnion]), not as the whole list. Two
///   phones each adding a payment both keep theirs.
/// - An amount kept on the record that payments change (what is owed, what
///   was paid: [kRunningAmounts]) is written as the difference
///   ([FieldValue.increment]), so two part payments both come off it.
/// - Anything else is one field at a time, and the later change wins, as it
///   does today for a form saved on two phones.
///
/// **What still needs internet** (the owner's choice, 2026-12-19): a payment
/// that clears what is owed (a bill, a repair, a seller, a supplier, outside
/// labour), money taken from a customer's wallet (WalletRefusal.needsInternet)
/// and selling stock. Offline, two phones could both take the last ₹500 or
/// sell the last unit, and nothing could tell them. A bill is already kept on
/// the phone and completed, stock and all, once it is online
/// (pending_bills.dart). The rest throw [NeedsInternet], which the form says
/// in plain words.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/money.dart';
import '../domain/common/money_months.dart';
import 'firestore_errors.dart';

/// Whether the phone can reach the shop's data right now, as the shop's
/// settings listener last heard (firestore_settings_repository.dart sets
/// it). A hint for choosing the offline way first, never a promise: the
/// online way still falls back when the server cannot be reached.
class ShopOnline {
  ShopOnline._();

  static final ValueNotifier<bool> offline = ValueNotifier(false);

  static bool get isOffline => offline.value;
}

/// A step the shop decided must have internet. Its message is said as it
/// is.
class NeedsInternet implements Exception {
  const NeedsInternet(this.message);
  final String message;
  @override
  String toString() => message;
}

const kNeedsInternetClosingPayment =
    'This payment clears what is owed, so it needs internet. '
    'Take it when the phone is back online, or take part of it now.';
const kNeedsInternetLabel =
    'This phone has no label numbers kept for printing offline. '
    'Try again when the phone is back online.';
const kNeedsInternetReward =
    'Paying a staff reward needs internet, so it is not paid twice. '
    'Try again when the phone is back online.';
const kNeedsInternetSale =
    'Selling stock needs internet, so two phones cannot sell the same item. '
    'Try again when the phone is back online.';

/// A split ([parts]: the cash, then the UPI) that clears the [owed] is
/// refused whole without internet, before its first part is saved. Each part
/// is its own payment, and only the last one clears what is owed: the first
/// was kept and the second refused, half a payment (R-144).
void refuseHalfSplitOffline(Iterable<num> parts, num owed) {
  if (!ShopOnline.isOffline || parts.length < 2) return;
  final total = roundMoney(parts.fold<num>(0, (t, p) => t + p));
  if (total >= owed) throw const NeedsInternet(kNeedsInternetClosingPayment);
}

/// Whether [e] means the server could not be reached, so nothing was
/// written and the offline way may be taken instead.
bool isOfflineError(Object e) =>
    e is FirebaseException &&
    (e.code == 'unavailable' || e.code == 'deadline-exceeded');

/// Runs [online] (a transaction) unless the phone is known to be offline,
/// and [offline] instead when it is, or when the transaction could not reach
/// the server. A transaction that failed that way wrote nothing, so the
/// change is never made twice.
///
/// No time limit on [online]: a transaction cut off by a timer may still
/// land, and the offline copy would then add the same payment again.
Future<T> onlineOrOffline<T>({
  required Future<T> Function() online,
  required Future<T> Function() offline,
}) async {
  if (ShopOnline.isOffline) return offline();
  try {
    return await online();
  } catch (e) {
    if (!isOfflineError(e)) rethrow;
    return offline();
  }
}

/// How long putting a sticker number on a phone or product waits for the
/// server before it is put on this phone's copy instead (owner, 2026-12-28:
/// a test print came out at once, a page print waited on the server).
const Duration kLabelAttachWait = Duration(seconds: 6);

/// [server]'s answer, or, when it has not come within [wait], what
/// [instead] gives (null: nothing to give, so [server] is waited for after
/// all). A late answer from [server] is then dropped, errors too.
///
/// Only for a step whose late landing costs nothing, such as a label number
/// taken off the counter and never printed.
Future<T> serverWithin<T>(
  Future<T> server, {
  required Duration wait,
  required Future<T?> Function() instead,
}) async {
  try {
    return await server.timeout(wait);
  } on TimeoutException {
    final other = await instead();
    if (other == null) return server;
    server.ignore();
    return other;
  }
}

/// The record as this phone last saw it, from its own copy only (no wait
/// for a server that is not there). Null when the phone has never had it.
Future<Map<String, dynamic>?> cachedData(
  DocumentReference<Map<String, dynamic>> ref,
) async {
  try {
    final snap = await ref.get(const GetOptions(source: Source.cache));
    return snap.exists ? snap.data() : null;
  } on FirebaseException {
    return null;
  }
}

/// The record as stored: from the server, or when it cannot be reached from
/// this phone's own copy. Null when it is in neither, which offline is a
/// record not saved before.
Future<Map<String, dynamic>?> storedData(
  DocumentReference<Map<String, dynamic>> ref,
) async {
  if (ShopOnline.isOffline) return cachedData(ref);
  try {
    final snap = await ref.get();
    return snap.exists ? snap.data() : null;
  } catch (e) {
    if (!isOfflineError(e)) rethrow;
    return cachedData(ref);
  }
}

/// [updates] as written without internet: a list that only had items added
/// to the end becomes "add these items", so another phone's additions made
/// meanwhile are kept. A list that lost or changed an item is written whole.
///
/// A list the record did not have yet is "add these" too (an old repair's
/// first payment line, B-11), and so are the months its money moved in,
/// wherever a new one sorts. A running amount is sent as its change (B-10).
///
/// Dotted keys (`checklist.screen`) are field paths and left as they are.
Map<String, Object?> offlineUpdates(
  Map<String, Object?> before,
  Map<String, Object?> updates,
) {
  final out = <String, Object?>{};
  for (final entry in updates.entries) {
    final now = entry.value;
    final was = entry.key.contains('.') ? null : before[entry.key];
    if (kRunningAmounts.contains(entry.key) && now is num && was is num) {
      final change = roundMoney(now - was);
      if (change != 0) out[entry.key] = FieldValue.increment(change);
      continue;
    }
    if (now is List && (was == null || was is List)) {
      final before = was is List ? was : const [];
      final added = entry.key == kMoneyMonths
          ? (before.every(now.contains)
                ? [
                    for (final m in now)
                      if (!before.contains(m)) m,
                  ]
                : null)
          : (now.length > before.length && _prefix(before, now)
                ? now.sublist(before.length)
                : null);
      if (added != null) {
        if (added.isNotEmpty) out[entry.key] = FieldValue.arrayUnion(added);
        continue;
      }
    }
    out[entry.key] = now;
  }
  return out;
}

/// The amounts on a record that each payment moves.
const kRunningAmounts = {
  'owedToSeller',
  'paid',
  'due',
  'balanceDue',
  'advancePaid',
};

bool _prefix(List was, List now) {
  for (var i = 0; i < was.length; i++) {
    if (!_same(was[i], now[i])) return false;
  }
  return true;
}

bool _same(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !_same(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_same(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

/// Writes [updates] to [ref] the offline way (see [offlineUpdates]) and
/// returns once it is on the phone.
Future<void> writeOffline(
  DocumentReference<Map<String, dynamic>> ref,
  Map<String, Object?> before,
  Map<String, Object?> updates,
) => localWrite(ref.update(offlineUpdates(before, updates)));
