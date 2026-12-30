/// ONE CUSTOMER
///
/// Everyone the shop has served. The record is thin on purpose — a name, a
/// number, where they live if they said — because the value is in the history
/// hanging off it, not in the fields.
///
/// The phone number is the identity. It is normalized on the way in, so the
/// same person is not in the book three times as `98765 43210`,
/// `+919876543210` and `098765-43210`, which is exactly how they were.
library;

import '../common/initials.dart';
import '../common/email.dart';
import '../common/dates.dart';
import '../common/phone.dart';
import '../common/search.dart';
import 'wallet.dart';

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.altPhone = '',
    this.email = '',
    this.address = '',
    this.idType = '',
    this.idNumber = '',
    this.idDetails = '',
    this.idPhotos = const [],
    this.walletBalance = 0,
    this.walletPaidIn = const [],
    this.notes = '',
    this.hidden = false,
    this.deleted = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Off the lists and pickers, still open from the bills and repairs it
  /// is on. Set instead of deleting once something points at it.
  final bool hidden;

  /// Money paid into the wallet (flow review #2). Read only: written by the
  /// wallet move as `arrayUnion`, never by [toMap], so a form open while
  /// money came in cannot take a line off.
  final List<WalletPaidIn> walletPaidIn;

  /// Deleted by the owner: kept as a marker (not removed) so every phone's
  /// sync sees it go; never shown anywhere.
  final bool deleted;

  final String id;
  final String name;

  /// Stored as ten digits, whatever was typed. This is how the same person is
  /// found rather than added again.
  final String phone;

  final String altPhone;
  final String email;
  final String address;

  /// The ID they showed — Aadhaar, PAN, driving licence, voter ID — and its
  /// number. Asked when someone sells the shop a phone.
  final String idType;
  final String idNumber;

  /// The words read off the ID card (name, date of birth, parent, address),
  /// as lines of text. Empty when nobody scanned a card.
  final String idDetails;

  /// Photos of their ID cards (`fs://` addresses in the shop's private
  /// storage), added on the customer form. Empty on older records.
  final List<String> idPhotos;

  /// What the shop owes them in credit. Moved only through the wallet rules,
  /// never written directly from a form.
  final num walletBalance;

  final String notes;
  final DateTime? createdAt;

  /// Stamped by every change, including every wallet move. The other till
  /// refreshes its cache on this.
  final DateTime? updatedAt;

  /// For the avatar, and never empty — a walk-in recorded by number alone
  /// still has a number.
  String get initials {
    return initialsOf(name);
  }

  /// What the list and the autocomplete show.
  String get display => name.trim().isEmpty
      ? formatPhone(phone)
      : '$name · ${formatPhone(phone)}';

  bool matches(String? query) =>
      matchesQuery(query, [name, phone, altPhone, email, address]);

  Customer copyWith({
    String? name,
    String? phone,
    String? altPhone,
    String? email,
    String? address,
    String? idType,
    String? idNumber,
    String? idDetails,
    List<String>? idPhotos,
    num? walletBalance,
    List<WalletPaidIn>? walletPaidIn,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hidden,
    bool? deleted,
  }) => Customer(
    id: id,
    hidden: hidden ?? this.hidden,
    deleted: deleted ?? this.deleted,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    altPhone: altPhone ?? this.altPhone,
    email: email ?? this.email,
    address: address ?? this.address,
    idType: idType ?? this.idType,
    idNumber: idNumber ?? this.idNumber,
    idDetails: idDetails ?? this.idDetails,
    idPhotos: idPhotos ?? this.idPhotos,
    walletBalance: walletBalance ?? this.walletBalance,
    walletPaidIn: walletPaidIn ?? this.walletPaidIn,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  static Customer fromMap(String id, Map<String, Object?> map) => Customer(
    id: id,
    hidden: map['hidden'] == true,
    deleted: map['deleted'] == true,
    name: (map['name'] ?? '').toString().trim(),
    phone: normalizePhone((map['phone'] ?? '').toString()),
    altPhone: normalizePhone((map['altPhone'] ?? '').toString()),
    email: (map['email'] ?? '').toString().trim(),
    address: (map['address'] ?? '').toString().trim(),
    idType: (map['idType'] ?? '').toString().trim(),
    idNumber: (map['idNumber'] ?? '').toString().trim(),
    idDetails: (map['idDetails'] ?? '').toString().trim(),
    idPhotos: map['idPhotos'] is Iterable
        ? [
            for (final p in map['idPhotos'] as Iterable)
              if (p != null && p.toString().trim().isNotEmpty)
                p.toString().trim(),
          ]
        : const [],
    walletBalance: _num(map['walletBalance']),
    walletPaidIn: walletPaidInFrom(map['walletPaidIn']),
    notes: (map['notes'] ?? '').toString().trim(),
    createdAt: normalizeDate(map['createdAt']),
    updatedAt: normalizeDate(map['updatedAt']),
  );

  Map<String, Object?> toMap() => {
    // Written always: a merged save must be able to clear them.
    'hidden': hidden,
    'deleted': deleted,
    'name': name,
    'phone': phone,
    'altPhone': altPhone,
    'email': email,
    'address': address,
    'idType': idType,
    'idNumber': idNumber,
    'idDetails': idDetails,
    // Written always, empty too, so a photo taken off stays off.
    'idPhotos': idPhotos,
    'walletBalance': walletBalance,
    'notes': notes,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static num _num(Object? v) {
    if (v is num) return v;
    if (v is String) {
      return num.tryParse(v.replaceAll(RegExp(r'[^0-9.\-]'), '')) ?? 0;
    }
    return 0;
  }
}

/// The kinds of ID a seller shows, as the counter app offers them.
const List<String> kIdTypes = [
  'Aadhaar',
  'PAN',
  'Driving License',
  'Voter ID',
  'Other',
];

/// NOBODY GETS ADDED TWICE
///
/// The sale form autocompletes over everyone served before, and the question it
/// is really asking is "is this person already in the book". The number
/// answers it: two records with the same ten digits are the same person,
/// however differently the name was spelt.
Customer? findByPhone(Iterable<Customer> all, String? phone) {
  final n = normalizePhone(phone);
  if (n.isEmpty) return null;
  for (final c in all) {
    if (samePhone(c.phone, n) || samePhone(c.altPhone, n)) return c;
  }
  return null;
}

/// EVERYBODY SERVED ENDS UP IN THE BOOK
///
/// A repair, a bill or an enquiry taken for somebody who is not in the book
/// used to leave them out of it — the order carried their number, but the
/// Customers page never heard of them, so the shop's list of customers was
/// only the people somebody remembered to add by hand.
///
/// So after such a record is saved, its number is filed as a customer. Null
/// when there is nothing to file: no diallable number (a walk-in who gave
/// none), or somebody with that number is already in the book — the number
/// is the identity, so nobody is added twice.
Customer? newCustomerFor({
  required Iterable<Customer> book,
  required String name,
  required String phone,
  required String id,
  DateTime? now,
  String address = '',
}) {
  if (!isDiallablePhone(phone)) return null;
  if (findByPhone(book, phone) != null) return null;
  return Customer(
    id: id,
    name: name.trim(),
    phone: normalizePhone(phone),
    address: address.trim(),
    createdAt: now,
  );
}

/// A known customer with [address] written onto them, or null when there is
/// nothing to change: the box was left empty (an address is never blanked by
/// a form that did not ask for it), the person is not in the book, or it is
/// the address they already have.
Customer? withAddress({
  required Iterable<Customer> book,
  required String phone,
  required String address,
  DateTime? now,
}) {
  final a = address.trim();
  if (a.isEmpty) return null;
  final known = findByPhone(book, phone);
  if (known == null || known.address.trim() == a) return null;
  return known.copyWith(address: a, updatedAt: now ?? DateTime.now());
}

/// Suggestions for the autocomplete, best first.
///
/// A number typed in full puts the exact match at the top even when the name
/// would have sorted it elsewhere — someone typing ten digits knows who they
/// mean.
List<Customer> suggestCustomers(
  Iterable<Customer> all,
  String? query, {
  int limit = 8,
}) {
  final rows = all.where((c) => c.matches(query)).toList();
  final exact = findByPhone(rows, query);
  rows.sort((a, b) {
    if (exact != null) {
      if (a.id == exact.id) return -1;
      if (b.id == exact.id) return 1;
    }
    // Then whoever was dealt with most recently: the shop's repeat customers
    // come back, and the person at the counter is usually one of them.
    final x = a.updatedAt ?? a.createdAt;
    final y = b.updatedAt ?? b.createdAt;
    if (x == null && y == null) return a.name.compareTo(b.name);
    if (x == null) return 1;
    if (y == null) return -1;
    return y.compareTo(x);
  });
  return rows.take(limit).toList();
}

/// The whole book as a phone's own contacts: A to Z, each letter with its
/// people, and those who gave no name last under an empty letter.
List<(String letter, List<Customer>)> customersByLetter(
  Iterable<Customer> all,
) {
  final rows = [...all]
    ..sort((a, b) {
      final x = a.name.trim().toLowerCase();
      final y = b.name.trim().toLowerCase();
      if (x.isEmpty != y.isEmpty) return x.isEmpty ? 1 : -1;
      final byName = x.compareTo(y);
      return byName != 0 ? byName : a.phone.compareTo(b.phone);
    });
  final parts = <(String, List<Customer>)>[];
  for (final c in rows) {
    final name = c.name.trim();
    final letter = name.isEmpty
        ? ''
        : String.fromCharCode(name.runes.first).toUpperCase();
    if (parts.isEmpty || parts.last.$1 != letter) parts.add((letter, []));
    parts.last.$2.add(c);
  }
  return parts;
}

/// Is this customer record good to save.
///
/// One place, as everywhere else. A name is not required — a walk-in who gives
/// only a number is a real customer, and refusing the record means the repair
/// goes in under nobody. The NUMBER is required, because it is the identity.
class CustomerValidation {
  const CustomerValidation(this.errors);

  final Map<String, String> errors;

  bool get isValid => errors.isEmpty;
}

CustomerValidation validateCustomer(
  Customer c, {

  /// Everyone already in the book, so a second record for the same number can
  /// be caught here rather than discovered a month later.
  Iterable<Customer> existing = const [],
}) {
  final errors = <String, String>{};

  if (c.phone.trim().isEmpty) {
    errors['phone'] =
        'A phone number is needed — it is how the shop finds them';
  } else if (!isDiallablePhone(c.phone)) {
    errors['phone'] = 'That is not a ten-digit mobile number';
  } else {
    final clash = findByPhone(existing.where((o) => o.id != c.id), c.phone);
    if (clash != null) {
      errors['phone'] = 'Already in the book as ${clash.display}';
    }
  }

  if (c.altPhone.isNotEmpty && !isDiallablePhone(c.altPhone)) {
    errors['altPhone'] = 'That is not a ten-digit mobile number';
  }
  if (c.altPhone.isNotEmpty && samePhone(c.altPhone, c.phone)) {
    errors['altPhone'] = 'Both numbers are the same';
  } else if (c.altPhone.isNotEmpty && isDiallablePhone(c.altPhone)) {
    // The second number is checked against the book too (FM #43).
    final clash = findByPhone(existing.where((o) => o.id != c.id), c.altPhone);
    if (clash != null) {
      errors['altPhone'] = 'Already in the book as ${clash.display}';
    }
  }
  // Something@something.something — "a@b" is not an address (FM #43).
  if (c.email.isNotEmpty && !isEmailAddress(c.email)) {
    errors['email'] = 'That is not an email address';
  }

  return CustomerValidation(errors);
}

/// Where a phone's copy of the customers is caught up from: the newest
/// change it holds (or when it last downloaded them all), less a day, so a
/// change written by a phone whose clock is a little behind is not missed.
DateTime sinceForDelta(Iterable<Customer> held, DateTime syncedAt) {
  var newest = syncedAt;
  for (final c in held) {
    final at = c.updatedAt;
    if (at != null && at.isAfter(newest)) newest = at;
  }
  return newest.subtract(const Duration(days: 1));
}
