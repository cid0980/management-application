/// WHERE SECOND-HAND RECORDS COME FROM
///
/// The screens talk to this and never to Firestore. Two reasons, and the
/// second is the one that matters: the rules about stock can be driven from a
/// test with no emulator, and the shop can walk the whole flow on a machine
/// that has no Firebase config yet — which is every machine today, since
/// `firebase_options.dart` is not in the project.
///
/// [InMemorySecondHandStore] is that walkable implementation, seeded with a
/// few records of the shapes that caused trouble: one on the bench, one sold,
/// one with a status nobody recognises.
///
/// The state transitions live HERE rather than in the screens, so the detail
/// page, the sale and a scan cannot each have their own idea of what selling a
/// handset does.
library;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import 'firestore_errors.dart' show kErrClash;
import '../domain/common/money.dart' show rupees;
import '../domain/common/phone.dart';
import '../domain/common/money_months.dart' show hasMoneyBetween, kMoneyMonths;
import '../domain/inventory/purchase_costing.dart';
import '../domain/inventory/second_hand_device.dart';
import '../domain/service/repair_history.dart' show HistoryActor;
import '../domain/inventory/stock_state.dart';
import '../domain/labels/label_entry.dart';
import '../domain/sales/exchange.dart';
import '../domain/sales/sale.dart';

abstract class SecondHandRepository extends ChangeNotifier {
  /// Everything loaded, sellable or not. The list filters in the hand.
  List<SecondHandDevice> get devices;

  bool get loading;

  /// The error from the last load, or null. Shown as itself — a failed load
  /// must say so rather than render an empty shelf, which reads as "no stock".
  String? get error;

  Future<void> load();

  SecondHandDevice? byId(String id);

  /// Where the live list starts: every phone still in the shop, plus
  /// everything touched since this. Null when every record is loaded (the
  /// in-memory store).
  DateTime? get liveSince;

  /// [byId], going to the server for a record outside the live list. Kept
  /// for the session once fetched, so [byId] finds it after.
  Future<SecondHandDevice?> fetchById(String id);

  /// Records outside the live list, from the server: a seller's (by
  /// customer id or phone), or one IMEI. Loaded records may come back too.
  Future<List<SecondHandDevice>> fetchOlder({
    String? sellerCustomerId,
    String? sellerPhone,
    String? imei,
  });

  /// Phones bought or sold between [from] and [to], for a report over an
  /// older range.
  Future<List<SecondHandDevice>> fetchActiveBetween(DateTime from, DateTime to);

  /// Phones whose seller was paid in the months from [from] to [to]: the
  /// rest paid later on a phone bought before them (money_months.dart).
  Future<List<SecondHandDevice>> fetchMoneyBetween(DateTime from, DateTime to);

  /// Save a new record or an existing one. Returns what was stored, which is
  /// not always what was passed: [statusForSave] may hold a sold device sold.
  ///
  /// An edit passes [opened], the record as its form or page had it: then
  /// only what was changed there is written, on the record as it is now, so
  /// a sale, a payment or a tick from another phone stays (B-6, B-7).
  Future<SecondHandDevice> save(
    SecondHandDevice device, {
    SecondHandDevice? opened,
  });

  /// Put a handset on the bench, or take it off.
  ///
  /// Refused on a sold device: it is not in the shop to repair.
  Future<SecondHandDevice> setRepairing(String id, {required bool repairing});

  /// Pay the seller part or all of what is owed. Added to the record AS IT
  /// STANDS on the server, not to the copy a screen holds: a payment saved
  /// from another phone a moment earlier is never overwritten (fix prompt
  /// 113, backend hunt). Refused when it is more than what is still owed.
  Future<SecondHandDevice> addSellerPayment(String id, SellerPayment payment);

  /// Puts the old phone given in exchange on [sale] in line with that bill:
  /// paid by it once it is finished, owed again or given back once it is
  /// cancelled (exchange.dart). Safe to ask again; nothing then changes.
  Future<SecondHandDevice> settleExchange(Sale sale);

  /// Record the handset going out. [soldPrice] is what it actually went for,
  /// which is the only figure Reports may use.
  ///
  /// [method]: how it was paid, for a phone sold WITHOUT a bill ("Sold
  /// elsewhere"), so Reports count the money in. A bill leaves it empty:
  /// the bill counts its own money.
  ///
  /// [saleId], [buyerName], [buyerPhone] and [buyerCustomerId]: the bill it
  /// went out on and who bought it, so the phone's page can say so and open
  /// both. Left as they are when not given.
  ///
  /// [soldAt]: the day it went out, when that was not now: a bill that
  /// waited for the internet (flow review 21). A phone already sold keeps
  /// its first date either way.
  Future<SecondHandDevice> markSold(
    String id, {
    required num soldPrice,
    String method = '',
    String note = '',
    String saleId = '',
    String buyerName = '',
    String buyerPhone = '',
    String buyerCustomerId = '',
    DateTime? soldAt,
  });

  /// Link the phone to its seller's customer record, filed after the
  /// purchase was saved. A phone already linked keeps its link.
  Future<SecondHandDevice> linkSeller(String id, String customerId);

  /// Put a label number that the registry has already minted onto a record.
  ///
  /// This store does NOT choose the number, and that is deliberate. It used to:
  /// it kept a counter of its own, and so would every other area that prints
  /// labels — four counters over one number space, and label 26042 ending up
  /// on two different phones. `LabelRepository` is the only thing that mints,
  /// and it calls this to attach what it minted.
  ///
  /// A record that already has a label keeps it: a second number for one
  /// handset is a second sticker that resolves somewhere the first did not.
  Future<SecondHandDevice> attachLabel(String id, int number);

  /// The label fields for this record, for the registry's snapshot and for the
  /// live values laid over it on a scan. Null when the record is gone.
  Map<String, Object?>? labelSnapshot(String id);

  /// Put a sold handset back on the shelf. **The only way back from sold.**
  ///
  /// `statusForSave` exists so that nothing ordinary can do this: an edit, a
  /// form, a scan and the bench switch all leave a sold device sold, because
  /// the shop's problem was records being quietly un-sold by someone editing
  /// them.
  ///
  /// But a cancelled bill is real. A customer changes their mind at the
  /// counter, a payment fails, the wrong handset was scanned onto the bill —
  /// and the phone is still in the cabinet. Without this, the only way to sell
  /// it again was to re-enter it as a new purchase, which double-counted the
  /// stock and the margin.
  ///
  /// So there is exactly one door, it is named after what it is for, and it is
  /// called by the sales repository when a completed bill is cancelled. It
  /// clears the sold price and date along with the status: a handset back on
  /// the shelf has not been sold for anything.
  Future<SecondHandDevice> returnToStock(String id, {required String reason});
}

/// A device already out of the shop cannot be changed back into stock.
class SoldDeviceLocked implements Exception {
  const SoldDeviceLocked(this.id);
  final String id;
  @override
  String toString() =>
      'Device $id is sold. A sold handset cannot be put back into stock.';
}

/// A payment to the seller that cannot be recorded: nothing is owed, or it is
/// more than is owed. Said in the shop's words ([message] is English; the
/// screen translates it).
class SellerPaymentRefused implements Exception {
  const SellerPaymentRefused(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Why [amount] cannot be paid to the seller now, or null if it can.
String? sellerPaymentProblem(SecondHandDevice device, num amount) {
  if (amount <= 0) return 'Type the amount paid';
  final owed = device.owedToSeller;
  if (owed <= 0) return 'Nothing is owed to the seller on this phone';
  if (amount > owed) {
    return 'That is more than the ${rupees(owed)} still owed to the seller';
  }
  return null;
}

class NoSuchDevice implements Exception {
  const NoSuchDevice(this.id);
  final String id;
  @override
  String toString() => 'No second-hand device $id';
}

/// The phone was sold meanwhile, on another bill or without one (R-99).
class PhoneAlreadySold implements Exception {
  const PhoneAlreadySold();

  /// Shown as it is where nobody catches it (guardSave).
  @override
  String toString() => kErrClash;
}

class InMemorySecondHandStore extends ChangeNotifier
    implements SecondHandRepository {
  InMemorySecondHandStore({List<SecondHandDevice>? seed}) {
    _devices = [...(seed ?? _seedRecords())];
  }

  late List<SecondHandDevice> _devices;
  bool _loading = false;
  String? _error;

  @override
  List<SecondHandDevice> get devices => List.unmodifiable(_devices);

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    _loading = false;
    notifyListeners();
  }

  @override
  SecondHandDevice? byId(String id) =>
      _devices.where((d) => d.id == id).firstOrNull;

  /// Everything is in memory: there is no window.
  @override
  DateTime? get liveSince => null;

  @override
  Future<SecondHandDevice?> fetchById(String id) async => byId(id);

  @override
  Future<List<SecondHandDevice>> fetchOlder({
    String? sellerCustomerId,
    String? sellerPhone,
    String? imei,
  }) async => [
    for (final d in _devices)
      if ((sellerCustomerId != null &&
              sellerCustomerId.isNotEmpty &&
              d.sellerCustomerId == sellerCustomerId) ||
          samePhone(d.sellerPhone, sellerPhone) ||
          (imei != null && imei.isNotEmpty && d.imei == imei))
        d,
  ];

  @override
  Future<List<SecondHandDevice>> fetchMoneyBetween(
    DateTime from,
    DateTime to,
  ) async => [
    for (final d in _devices)
      if (hasMoneyBetween(d.moneyMonths, from, to)) d,
  ];

  @override
  Future<List<SecondHandDevice>> fetchActiveBetween(
    DateTime from,
    DateTime to,
  ) async {
    bool inRange(DateTime? at) =>
        at != null && !at.isBefore(from) && !at.isAfter(to);
    return [
      for (final d in _devices)
        if (inRange(d.purchasedAt ?? d.createdAt) || inRange(d.soldAt)) d,
    ];
  }

  @override
  Future<SecondHandDevice> save(
    SecondHandDevice device, {
    SecondHandDevice? opened,
  }) async {
    final existing = byId(device.id);
    if (opened != null && existing != null) {
      final edit = phoneEdit(opened: opened, edited: device, current: existing);
      return _replace(
        SecondHandDevice.fromMap(existing.id, {
          ...edit.on(existing.toMap()),
          'updatedAt': DateTime.now().toIso8601String(),
        }),
      );
    }
    // The form's answer to "is this ready to sell" goes through the one
    // function that knows sold wins.
    final status = statusForSave(
      current: existing?.status,
      stillBeingRepaired: device.isBeingRepaired,
    );
    final stored = device.copyWith(
      status: status,
      updatedAt: DateTime.now(),
      purchasedAt:
          device.purchasedAt ?? existing?.purchasedAt ?? DateTime.now(),
      // Who bought it in, kept from the first save.
      addedByUid: existing?.addedByUid.isNotEmpty == true
          ? existing!.addedByUid
          : (device.addedByUid.isNotEmpty
                ? device.addedByUid
                : HistoryActor.uid),
      addedByName: existing?.addedByName.isNotEmpty == true
          ? existing!.addedByName
          : (device.addedByName.isNotEmpty
                ? device.addedByName
                : HistoryActor.name),
    );

    final index = _devices.indexWhere((d) => d.id == stored.id);
    if (index >= 0) {
      _devices[index] = stored;
    } else {
      _devices.add(stored);
    }
    notifyListeners();
    return stored;
  }

  @override
  Future<SecondHandDevice> setRepairing(
    String id, {
    required bool repairing,
  }) async {
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    if (device.isSold) throw SoldDeviceLocked(id);
    return _replace(
      device.copyWith(
        status: repairing ? kRepairing : kAvailable,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<SecondHandDevice> addSellerPayment(
    String id,
    SellerPayment payment,
  ) async {
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    final problem = sellerPaymentProblem(device, payment.amount);
    if (problem != null) throw SellerPaymentRefused(problem);
    return _replace(
      device.copyWith(
        sellerPayments: [...device.paymentsToSeller, payment],
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<SecondHandDevice> settleExchange(Sale sale) async {
    final id = sale.exchange?.phoneId ?? '';
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    final payments = withExchangePayments(device, sale);
    if (payments == null) return device;
    return _replace(
      device.copyWith(
        sellerPayments: payments,
        status: exchangeGivenBack(sale) ? kSold : null,
        givenBackAt: exchangeGivenBack(sale)
            ? sale.cancelledAt ?? DateTime.now()
            : null,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<SecondHandDevice> markSold(
    String id, {
    required num soldPrice,
    String method = '',
    String note = '',
    String saleId = '',
    String buyerName = '',
    String buyerPhone = '',
    String buyerCustomerId = '',
    DateTime? soldAt,
  }) async {
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    // Sold on another bill, or without one, since this page read it: a phone
    // is one of a kind (R-99). The same sale again is only a repeat.
    if (device.isSold && device.saleId != saleId.trim()) {
      throw const PhoneAlreadySold();
    }
    final now = DateTime.now();
    String? given(String v) => v.trim().isEmpty ? null : v.trim();
    return _replace(
      device.copyWith(
        status: kSold,
        soldPrice: asAmount(soldPrice),
        soldMethod: method.trim(),
        soldNote: note.trim(),
        saleId: given(saleId),
        buyerName: given(buyerName),
        buyerPhone: given(normalizePhone(buyerPhone)),
        buyerCustomerId: given(buyerCustomerId),
        // Kept, so a handset sold twice by mistake shows the first date rather
        // than quietly moving.
        soldAt: device.soldAt ?? soldAt ?? now,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<SecondHandDevice> linkSeller(String id, String customerId) async {
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    if (customerId.trim().isEmpty ||
        (device.sellerCustomerId ?? '').isNotEmpty) {
      return device;
    }
    return _replace(
      device.copyWith(
        sellerCustomerId: customerId.trim(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<SecondHandDevice> attachLabel(String id, int number) async {
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    if (device.labelNumber != null) return device;
    return _replace(
      device.copyWith(labelNumber: number, updatedAt: DateTime.now()),
    );
  }

  @override
  Map<String, Object?>? labelSnapshot(String id) {
    final device = byId(id);
    if (device == null) return null;
    return {
      kLabelTitle: device.title,
      kLabelSubtitle: [
        if (device.grade != null) 'Grade ${device.grade}',
        if (device.imei.isNotEmpty) 'IMEI ${device.imei}',
      ].join(' · '),
      // The asking price, because that is what a sticker on a shelf is for.
      kLabelPrice: device.askingPrice,
      kLabelStatus: kStockLabels[device.stockState] ?? device.stockState,
    };
  }

  @override
  Future<SecondHandDevice> returnToStock(
    String id, {
    required String reason,
  }) async {
    final device = byId(id);
    if (device == null) throw NoSuchDevice(id);
    if (!device.isSold) return device;

    // Only the sale comes off, as in the Firestore store, which deletes these
    // keys: copyWith cannot set soldPrice and soldAt back to null, and a
    // record rebuilt field by field dropped what it did not list (the batch,
    // the seller's payments, their other number, the ID photos; R-114).
    final restored = SecondHandDevice.fromMap(device.id, {
      ...device.toMap()
        ..remove('soldPrice')
        ..remove('soldAt')
        ..remove('soldMethod')
        ..remove('soldNote')
        ..remove('saleId')
        ..remove('buyerName')
        ..remove('buyerPhone')
        ..remove('buyerCustomerId')
        ..remove(kMoneyMonths),
      'status': kAvailable,
      // Why it came back goes on the record. A handset that has been sold and
      // returned is worth knowing about when it is sold again.
      'notes': [
        device.notes,
        if (reason.trim().isNotEmpty) 'Back in stock: ${reason.trim()}',
      ].where((p) => p.isNotEmpty).join('\n'),
      'updatedAt': DateTime.now().toIso8601String(),
    });
    return _replace(restored);
  }

  SecondHandDevice _replace(SecondHandDevice device) {
    final index = _devices.indexWhere((d) => d.id == device.id);
    if (index < 0) throw NoSuchDevice(device.id);
    _devices[index] = device;
    notifyListeners();
    return device;
  }
}

/// Seed records, each one a shape that has gone wrong before.
List<SecondHandDevice> _seedRecords() {
  final now = DateTime.now();
  return [
    SecondHandDevice(
      id: 'sh-1',
      brand: 'Samsung',
      model: 'Galaxy A54',
      variant: '8/128',
      colour: 'Awesome Violet',
      imei: '354879104523681',
      status: kAvailable,
      grade: 'A',
      // Nothing marked: every check passed.
      conditionAnswers: const {},
      purchasePrice: 14500,
      askingPrice: 18500,
      photos: const ['seed://a54-front', 'seed://a54-back'],
      sellerName: 'Ramesh K',
      sellerPhone: '9876543210',
      sellerIdProof: 'Aadhaar ••• 4412',
      labelNumber: 26001,
      purchasedAt: now.subtract(const Duration(days: 3)),
      createdAt: now.subtract(const Duration(days: 3)),
    ),
    // On the bench: bought with a broken display, repair costed here so the
    // margin is honest, and kept out of the sale picker meanwhile.
    SecondHandDevice(
      id: 'sh-2',
      brand: 'Xiaomi',
      model: 'Redmi Note 12',
      variant: '6/128',
      colour: 'Ice Blue',
      imei: '861234509876543',
      status: kRepairing,
      grade: 'C',
      // Bought with a bad, already-replaced display: a C, whatever else works.
      conditionAnswers: const {
        'display_clarity': false,
        'display_replaced': false,
      },
      repairs: const [
        RepairCost(description: 'Display assembly', amount: 2400),
        RepairCost(description: 'Battery', amount: 650),
      ],
      purchasePrice: 6200,
      otherCost: 150,
      askingPrice: 11500,
      photos: const ['seed://note12-front'],
      sellerName: 'Priya S',
      sellerPhone: '9123456780',
      purchasedAt: now.subtract(const Duration(days: 6)),
      createdAt: now.subtract(const Duration(days: 6)),
    ),
    SecondHandDevice(
      id: 'sh-3',
      brand: 'Apple',
      model: 'iPhone 11',
      variant: '64GB',
      colour: 'Black',
      imei: '353012104567894',
      status: kSold,
      grade: 'B',
      purchasePrice: 19000,
      askingPrice: 25000,
      soldPrice: 24000,
      photos: const ['seed://iphone11-front'],
      sellerName: 'Anand M',
      sellerPhone: '9988776655',
      labelNumber: 26002,
      purchasedAt: now.subtract(const Duration(days: 21)),
      soldAt: now.subtract(const Duration(days: 4)),
      createdAt: now.subtract(const Duration(days: 21)),
    ),
    // Written by an older build with a status this one has never heard of. It
    // reads as plain stock and still shows up, rather than vanishing.
    SecondHandDevice.fromMap('sh-4', {
      'brand': 'Vivo',
      'model': 'Y21',
      'status': 'in_stock_old',
      'purchasePrice': '7,500',
      'askingPrice': 9500,
      'photos': ['seed://y21-front'],
      'sellerName': 'Kavitha R',
      'sellerPhone': '+91 90000 11111',
      'purchasedAt': now.subtract(const Duration(days: 11)).toIso8601String(),
    }),
  ];
}
