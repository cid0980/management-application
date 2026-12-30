/// WHERE CUSTOMERS COME FROM
///
/// The wallet is why this interface is shaped the way it is. A wallet move is
/// not "write a new balance" — it is read, check, write, as one step, because
/// two tills spending the same credit at the same moment is the race the rule
/// exists for. So the repository owns [moveWallet] and no screen is given a
/// way to write `walletBalance` directly.
///
/// [applyMove] decides whether a move is allowed; this runs it.
library;

import '../domain/service/repair_history.dart';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/phone.dart';
import '../domain/customers/customer.dart';
import '../domain/customers/id_card_address.dart';
import '../domain/customers/wallet.dart';

abstract class CustomerRepository extends ChangeNotifier {
  List<Customer> get customers;

  /// Every customer not deleted, the hidden ones included. Hiding takes a
  /// customer off the lists, not off the books: credit on a hidden
  /// customer's wallet is still owed to them, and Reports counts it.
  List<Customer> get withHidden;
  bool get loading;
  String? get error;

  Future<void> load();

  Customer? byId(String id);

  /// The customer with this number, or null. The sale form asks this before
  /// adding anyone, which is how nobody gets added twice.
  Customer? byPhone(String? phone);

  Future<Customer> save(Customer customer);

  /// The wallet's history, newest first.
  List<WalletMove> walletHistory(String id);

  /// The points a bill put on this customer's wallet, read fresh (not from
  /// a listener that may not have filled yet).
  Future<num> pointsEarnedOn(String id, String saleId);

  /// Read, check, write, as one step.
  ///
  /// Returns the result rather than throwing on a refusal: a wallet that
  /// cannot cover a bill is an ordinary thing the counter handles, not an
  /// error. A refusal leaves the balance exactly as it was.
  Future<WalletMoveResult> moveWallet(String id, WalletMove move);
}

class NoSuchCustomer implements Exception {
  const NoSuchCustomer(this.id);
  final String id;
  @override
  String toString() => 'No customer $id';
}

class InMemoryCustomerStore extends ChangeNotifier
    implements CustomerRepository {
  InMemoryCustomerStore({List<Customer>? seed}) {
    _customers = [...(seed ?? _seedRecords())];
  }

  late List<Customer> _customers;
  final Map<String, List<WalletMove>> _history = {};

  /// The lines written under a name of their own (WalletMove.onceKey).
  final Map<String, WalletMove> _once = {};
  bool _loading = false;
  String? _error;

  @override
  // Hidden and deleted ones are off every list and picker (owner's choice,
  // 1 Dec); a hidden one still opens from the bills it is on.
  List<Customer> get customers =>
      List.unmodifiable(_customers.where((c) => !c.hidden && !c.deleted));

  @override
  List<Customer> get withHidden =>
      List.unmodifiable(_customers.where((c) => !c.deleted));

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
  Customer? byId(String id) =>
      _customers.where((c) => c.id == id && !c.deleted).firstOrNull;

  @override
  Customer? byPhone(String? phone) =>
      findByPhone(_customers.where((c) => !c.deleted), phone);

  @override
  Future<Customer> save(Customer customer) async {
    final existing = byId(customer.id);
    final stored = customer.copyWith(
      // Normalized here too, not only on read: a form writes what was typed.
      phone: normalizePhone(customer.phone),
      altPhone: normalizePhone(customer.altPhone),
      // The balance is never taken from a form. Only moveWallet changes it.
      walletBalance: existing?.walletBalance ?? 0,
      // Stamped once, by the store, for whichever form added them: the
      // purchase form's "add new customer" sent none, so a seller added today
      // never counted as New Today and sorted as the oldest customer.
      createdAt: existing?.createdAt ?? customer.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final index = _customers.indexWhere((c) => c.id == stored.id);
    if (index >= 0) {
      _customers[index] = stored;
    } else {
      _customers.add(stored);
    }
    notifyListeners();
    return stored;
  }

  @override
  List<WalletMove> walletHistory(String id) =>
      List.unmodifiable((_history[id] ?? const <WalletMove>[]).reversed);

  @override
  Future<num> pointsEarnedOn(String id, String saleId) async =>
      pointsIn(walletHistory(id), saleId);

  @override
  Future<WalletMoveResult> moveWallet(String id, WalletMove move) async {
    final customer = byId(id);
    if (customer == null) throw NoSuchCustomer(id);

    // Read, check, write. In Firestore this is the body of a transaction; the
    // decision itself is the same function either way.
    final key = move.onceKey == null ? null : '$id/${move.onceKey}';
    final previous = key == null ? null : _once[key];
    if (previous == null && move.amount == 0 && key != null) {
      return WalletMoveResult.allowed(customer.walletBalance);
    }
    final result = applyOnce(customer.walletBalance, previous, move);
    if (!result.allowed) return result;
    if (previous != null && previous.signed == move.signed) return result;

    final index = _customers.indexWhere((c) => c.id == id);
    final at = move.at ?? DateTime.now();
    _customers[index] = customer.copyWith(
      walletBalance: result.newBalance,
      // Money paid in, for the cash book (flow review #2).
      walletPaidIn: move.kind == WalletMoveKind.credit && move.paidIn.isNotEmpty
          ? [
              ...customer.walletPaidIn,
              WalletPaidIn(amount: move.amount, method: move.paidIn, at: at),
            ]
          : null,
      // Every move stamps this. It is how the other till learns.
      updatedAt: DateTime.now(),
    );
    final line = WalletMove(
      kind: move.kind,
      amount: move.amount,
      reason: move.reason,
      paidIn: move.paidIn,
      note: move.note,
      reference: move.reference,
      at: at,
      // Who did it, on every line (report 2 #13): a bill moving points
      // names nobody, so whoever is signed in did it.
      by: (move.by ?? '').isNotEmpty
          ? move.by
          : (HistoryActor.name.isEmpty ? null : HistoryActor.name),
    );
    (_history[id] ??= [])
      ..remove(previous)
      ..add(line);
    if (key != null) _once[key] = line;
    notifyListeners();
    return result;
  }
}

List<Customer> _seedRecords() {
  final now = DateTime.now();
  return [
    Customer(
      id: 'c-1',
      name: 'Ramesh K',
      phone: '9876543210',
      address: 'Gandhi Road',
      createdAt: now.subtract(const Duration(days: 120)),
      updatedAt: now.subtract(const Duration(days: 3)),
    ),
    Customer(
      id: 'c-2',
      name: 'Priya S',
      phone: '9123456780',
      email: 'priya@example.com',
      createdAt: now.subtract(const Duration(days: 60)),
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    // A walk-in recorded by number alone, and nothing else yet. A real
    // customer: refusing the record would have put the repair in under nobody.
    Customer(
      id: 'c-3',
      name: '',
      phone: '9000022222',
      createdAt: now.subtract(const Duration(days: 9)),
      updatedAt: now.subtract(const Duration(days: 9)),
    ),
    // The seller of second-hand record sh-3. In the book under the same number
    // that record carries, so the detail page's history finds it.
    Customer(
      id: 'c-5',
      name: 'Anand M',
      phone: '9988776655',
      createdAt: now.subtract(const Duration(days: 21)),
      updatedAt: now.subtract(const Duration(days: 4)),
    ),
    // The same number written three ways is one person, which is what
    // normalizing on read is for.
    Customer.fromMap('c-4', {
      'name': 'Kavitha R',
      'phone': '+91 90000 11111',
      'walletBalance': '350',
      'createdAt': now.subtract(const Duration(days: 30)).toIso8601String(),
    }),
  ];
}

/// Files the person a repair, bill or enquiry was taken for, when they are not
/// in the book yet. See [newCustomerFor].
///
/// Never throws: it runs after the record it came from has been saved, and
/// nothing waits on it. A customer who failed to file is a list briefly out
/// of date, not a lost repair.
///
/// [idType], [idNumber] and [idDetails], when given (a seller's ID on a
/// purchase), go on their record too, new or already in the book, so the
/// card scanned at the counter is kept with the person and not only on the
/// one phone. The number is kept whole, as typed or scanned.
///
/// [altPhone], when given (a seller's second number), goes on a new record,
/// and on a known one that has no second number yet.
///
/// An empty [idType] / [idNumber] / [idDetails] means "not asked here" and
/// leaves what the record has, because most forms have no ID box at all.
/// A form whose ID box was loaded from the customer and then changed passes
/// [replaceId] (the kind and the number) and/or [replaceIdDetails] (the
/// card's words): the values are then written exactly as given, and an
/// emptied box clears the record's value too. [idPhotos], when not null,
/// replaces the record's ID card photos.
Future<Customer?> fileCustomer(
  CustomerRepository repo, {
  required String name,
  required String phone,
  String address = '',
  String idType = '',
  String idNumber = '',
  String idDetails = '',
  String altPhone = '',
  bool replaceId = false,
  bool replaceIdDetails = false,
  List<String>? idPhotos,
}) async {
  Customer withAlt(Customer c) {
    final alt = normalizePhone(altPhone);
    if (!isDiallablePhone(alt) ||
        c.altPhone.isNotEmpty ||
        samePhone(alt, c.phone)) {
      return c;
    }
    return c.copyWith(altPhone: alt);
  }

  Customer withId(Customer c) {
    final given = idPhotos;
    final photos = given == null
        ? c.idPhotos
        : [
            for (final p in given)
              if (p.trim().isNotEmpty) p.trim(),
          ];
    if (!replaceId &&
        !replaceIdDetails &&
        given == null &&
        idType.trim().isEmpty &&
        idNumber.trim().isEmpty &&
        idDetails.trim().isEmpty) {
      return c;
    }
    final String type;
    final String number;
    if (replaceId) {
      // As typed: an emptied box clears the record's ID too.
      number = idNumber.trim();
      type = idType.trim();
    } else {
      type = idNumber.trim().isEmpty ? c.idType : idType.trim();
      number = idNumber.trim().isEmpty ? c.idNumber : idNumber.trim();
    }
    final details = replaceIdDetails || idDetails.trim().isNotEmpty
        ? idDetails.trim()
        : c.idDetails;
    // A customer with no address gets the one on their ID card, so Address,
    // City and Pincode are not left empty while the card has them (owner,
    // 2026-12-22). An address they have is never replaced here.
    final address = c.address.trim().isEmpty
        ? addressFromIdDetails(details)
        : c.address;
    if (type == c.idType &&
        number == c.idNumber &&
        details == c.idDetails &&
        address == c.address &&
        listEquals(photos, c.idPhotos)) {
      return c;
    }
    return c.copyWith(
      idType: type,
      idNumber: number,
      idDetails: details,
      idPhotos: photos,
      address: address,
    );
  }

  final now = DateTime.now();
  final fresh = newCustomerFor(
    book: repo.withHidden,
    name: name,
    phone: phone,
    address: address,
    id: 'cust-${now.millisecondsSinceEpoch}',
    now: now,
  );
  if (fresh == null) {
    // Already in the book: an address typed in the form is kept on them, so
    // every form that shows the box fills the one record (never blanked).
    final updated = withAddress(
      book: repo.withHidden,
      phone: phone,
      address: address,
      now: now,
    );
    final known = updated ?? repo.byPhone(phone);
    if (known == null) return null;
    final filed = withAlt(withId(known));
    if (updated == null && identical(filed, known)) return null;
    try {
      return await repo.save(filed);
    } catch (_) {
      return null;
    }
  }
  try {
    return await repo.save(withAlt(withId(fresh)));
  } catch (_) {
    return null;
  }
}
