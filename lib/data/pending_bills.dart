import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/sales/exchange.dart';
import '../domain/sales/repair_line.dart';
import '../domain/sales/sale.dart';
import 'bill_enquiries.dart';
import 'bill_exchange.dart';
import 'bill_points.dart';
import 'bill_repairs.dart';
import 'customer_repository.dart';
import 'enquiry_repository.dart';
import 'offline_write.dart';
import 'product_repository.dart';
import 'sales_repository.dart';
import 'second_hand_repository.dart';
import 'service_repository.dart';
import 'settings_repository.dart';

/// BILLS WAITING FOR THE INTERNET
///
/// Completing a bill takes an invoice number and moves stock, both in a
/// server transaction, which cannot run offline. Rather than turn the
/// customer away, the sale form keeps such a bill as a draft marked
/// [Sale.pendingCompletion]; this completes them as soon as the phone is
/// back online.
///
/// If the shop sold the same handset elsewhere meanwhile, completion is
/// refused as it would be at the counter: the bill stays a draft, the mark is
/// cleared, and the reason is kept on it ([Sale.autoCompleteProblem], shown
/// on the bill list and page) and written into its notes for someone to sort
/// out.
/// Nothing is sold twice.
///
/// A bill completed here gets its wallet points as one completed at the
/// counter does: the form already told the customer what it earns.
class PendingBillCompleter {
  PendingBillCompleter({
    required this.sales,
    required this.settings,
    this.customers,
    this.repairs,
    this.enquiries,
    this.stock,
    this.products,
  }) {
    sales.addListener(_check);
    settings.addListener(_check);
    stock?.addListener(_check);
    products?.addListener(_check);
    scheduleMicrotask(_check);
  }

  final SalesRepository sales;
  final SettingsRepository settings;

  /// Where the points go. Absent only in a test that gives none.
  final CustomerRepository? customers;

  /// Where the repairs handed back on a bill are. Absent only in a test
  /// that gives none.
  final ServiceRepository? repairs;

  /// The open enquiries a finished bill answers, and the stock phones on
  /// it (bill_enquiries.dart). Absent only in a test that gives none.
  final EnquiryRepository? enquiries;
  final SecondHandRepository? stock;

  /// The shop's products. While these or [stock] are still loading, a bill
  /// is not tried: its phone or item would read as gone, and the bill would
  /// be marked "record is gone" for good (R-131). Absent only in a test
  /// that gives none.
  final ProductRepository? products;
  bool _running = false;

  /// The bills still waiting.
  static List<Sale> pendingIn(Iterable<Sale> all) => [
    for (final s in all)
      if (s.pendingCompletion && s.status == SaleStatus.draft) s,
  ];

  Future<void> _check() async {
    if (_running || settings.offline || sales.loading) return;
    if (stock?.loading == true || products?.loading == true) return;
    final pending = pendingIn(sales.sales);
    final jobs = repairs;
    // A finished bill whose repair is still open: the phone lost its
    // connection between the bill and the job (bill_repairs.dart).
    final open = jobs == null
        ? const <Sale>[]
        : [
            for (final s in sales.sales)
              if (s.completed && s.repairLines.isNotEmpty)
                if (repairsToHandBack(s, jobs.byId).isNotEmpty) s,
          ];
    // A cancelled bill whose repair still says it went out on it: the
    // bill page could not open it again (flow review 17).
    final reopen = jobs == null
        ? const <Sale>[]
        : [
            for (final s in sales.sales)
              if (s.cancelled && s.repairLines.isNotEmpty)
                if (repairsToReopen(s, jobs.byId).isNotEmpty) s,
          ];
    // A bill whose old phone does not say what the bill did: the phone lost
    // its connection between the two (bill_exchange.dart).
    final phones = stock;
    final book = customers;
    final unsettled = phones == null || book == null
        ? const <Sale>[]
        : [
            for (final s in sales.sales)
              if (phones.byId(s.exchange?.phoneId ?? '') case final old?)
                if (exchangeUnsettled(s, old)) s,
          ];
    if (pending.isEmpty &&
        open.isEmpty &&
        reopen.isEmpty &&
        unsettled.isEmpty) {
      return;
    }
    _running = true;
    try {
      for (final sale in open) {
        await handBackRepairsOnBill(jobs!, sale);
      }
      for (final sale in reopen) {
        await reopenRepairsOnBill(jobs!, sale);
      }
      for (final sale in unsettled) {
        try {
          await settleExchange(phones!, book!, sale);
        } catch (e) {
          debugPrint('Exchange on ${sale.id} not settled: $e');
        }
      }
      for (final sale in pending) {
        final SaleCompletion outcome;
        try {
          outcome = await sales.completeSale(
            sale.copyWith(pendingCompletion: false),
          );
        } catch (e) {
          // Still cannot reach the server: try again on the next change.
          if (isOfflineError(e) || e is NeedsInternet) return;
          // Something wrong with this one bill: it goes on waiting, and the
          // ones behind it are not held up (B-12).
          debugPrint('Waiting bill ${sale.id} not completed: $e');
          continue;
        }
        final done = outcome.sale;
        if (outcome.completed && done != null && book != null) {
          try {
            await givePoints(
              customers: book,
              settings: settings.settings,
              done: done,
            );
          } catch (_) {
            // The bill is complete; points that could not be written are
            // not a reason to stop the others.
          }
        }
        if (outcome.completed && done != null && jobs != null) {
          await handBackRepairsOnBill(jobs, done);
        }
        if (done?.exchange != null && phones != null && book != null) {
          try {
            await settleExchange(phones, book, done!);
          } catch (e) {
            debugPrint('Exchange on ${done!.id} not settled: $e');
          }
        }
        // A phone they asked for, sold to them: their enquiry is Won
        // (flow review #4).
        final asked = enquiries;
        if (outcome.completed &&
            done != null &&
            asked != null &&
            phones != null) {
          await closeEnquiriesOnBill(asked, phones, done);
        }
        if (!outcome.completed) {
          await sales.saveDraft(
            sale.copyWith(
              pendingCompletion: false,
              // Said on the bill list and the bill's page, in the phone's
              // language, not only in the notes (B-12 follow-up).
              autoCompleteProblem:
                  outcome.message ?? 'Cannot complete this bill',
              notes: [
                if (sale.notes.isNotEmpty) sale.notes,
                'Not completed automatically: ${outcome.message ?? ''}',
              ].join('\n'),
            ),
          );
        }
      }
    } finally {
      _running = false;
    }
  }

  void dispose() {
    sales.removeListener(_check);
    settings.removeListener(_check);
    stock?.removeListener(_check);
    products?.removeListener(_check);
  }
}
