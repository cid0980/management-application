/// ONE SECOND-HAND PURCHASE RECORD
///
/// Written by the purchase form, read by the stock list, the sale picker, the
/// scanner and the seller's declaration. It is a plain Dart object with no
/// Firestore in it, so the rules about it can be stated in a test.
///
/// Every read normalizes. Dates arrive as a Firestore `Timestamp` on documents
/// the web app wrote and as an ISO string on documents this one wrote; amounts
/// arrive as numbers or as the strings a text field held. [fromMap] is the one
/// place that has to know, and nothing downstream carries a `dynamic`.
library;

import '../common/form_edit.dart';
import '../common/dates.dart';
import '../common/money_months.dart';
import '../common/phone.dart';
import '../common/search.dart';
import '../customers/customer.dart' show kIdTypes;
import '../customers/id_proof.dart' show splitIdProof;
import 'condition_grade.dart';
import 'imei.dart';
import 'purchase_costing.dart';
import 'stock_state.dart' as stock;
import '../sales/payment_methods.dart';

/// How the device was locked when it came in — the same vocabulary the service
/// intake uses, because it is the same question.
const List<String> kLockTypes = ['None', 'PIN', 'Password', 'Pattern', 'Other'];

/// Lock types nobody picks any more (owner, 2026-12-29): a finger or a face
/// cannot be written down, and a phone with one always has a code behind it.
/// A shop's saved list may still hold them, so they are skipped when it is
/// read. A repair saved with one keeps it and still shows it.
const Set<String> kRetiredLockTypes = {'Fingerprint', 'Face Unlock'};

bool isRetiredLock(String? type) =>
    kRetiredLockTypes.any((t) => t.toLowerCase() == type?.trim().toLowerCase());

/// The screen locks the second-hand form asks about (owner, 2026-12-28: "pin,
/// pattern, password and none"). The repair form keeps the shop's longer
/// list; these four are fixed, so a staff member has four taps, not a menu.
const String kScreenLockNone = 'None';
const List<String> kScreenLocks = [
  kScreenLockNone,
  'PIN',
  'Pattern',
  'Password',
];

/// What the repair form offers (owner, 2026-12-29: "only three"). Nothing
/// picked is no lock, and is saved as [kScreenLockNone].
const List<String> kRepairLocks = ['PIN', 'Pattern', 'Password'];

/// A stored lock as one of [kScreenLocks]: empty or missing is None. Any
/// other word (from a newer app) is kept as it is, so it is not lost.
String screenLockOf(Object? raw) {
  final s = raw is String ? raw.trim() : '';
  return s.isEmpty ? kScreenLockNone : s;
}

/// The photo slots, in the order they are taken and stored. Only the front is
/// required.
const List<String> kPhotoSlots = [
  'front',
  'back',
  'left',
  'right',
  'topBottom',
  'extra',
];

/// What [SecondHandDevice.gradeDetails] holds.
const String kWarrantyExpiry = 'warrantyExpiry';
const String kAccessories = 'accessories';
const String kConditionDescription = 'description';

class SecondHandDevice {
  const SecondHandDevice({
    required this.id,
    required this.brand,
    required this.model,
    this.variant = '',
    this.ram = '',
    this.rom = '',
    this.colour = '',
    this.imei = '',
    this.imei2 = '',
    this.serial = '',
    this.status = stock.kAvailable,
    this.grade,
    this.gradeOverridden = false,
    this.batteryHealth,
    this.lockType = kScreenLockNone,
    this.lockValue = '',
    this.conditionAnswers = const {},
    this.repairs = const [],
    this.purchasePrice = 0,
    this.otherCost = 0,
    this.otherCosts = const [],
    this.askingPrice = 0,
    this.soldPrice,
    this.soldMethod = '',
    this.soldNote = '',
    this.saleId = '',
    this.buyerName = '',
    this.buyerPhone = '',
    this.buyerCustomerId = '',
    this.locks = const [],
    this.photos = const [],
    this.idCardPhotos = const [],
    this.extraIds = const [],
    this.sellerPhoto = '',
    this.gradeDetails = const {},
    this.supplier = '',
    this.sellerCustomerId,
    this.sellerName = '',
    this.sellerPhone = '',
    this.sellerAltPhone = '',
    this.sellerAddress = '',
    this.sellerIdProof = '',
    this.sellerSignature,
    this.sellerIdVerified = false,
    this.sellerHadNoId = false,
    this.agreementAcceptedAt,
    this.labelNumber,
    this.notes = '',
    this.batchId = '',
    this.addedByUid = '',
    this.addedByName = '',
    this.cameIn = '',
    this.notSure = const [],
    this.checkupId = '',
    this.sellerPayments,
    this.purchasedAt,
    this.soldAt,
    this.givenBackAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String brand;
  final String model;

  /// Kept for records written before RAM and storage were asked for apart.
  /// New records leave it empty and carry [ram] and [rom].
  final String variant;

  /// "6GB", "128GB" — two answers, the way the box prints them and the way
  /// the shop's counter app asks for them.
  final String ram;
  final String rom;

  final String colour;
  final String imei;
  final String imei2;
  final String serial;

  /// `available` / `repairing` / `sold` — see `stock_state.dart`, which owns
  /// what each one means and which one wins.
  final String status;

  final String? grade;

  /// Battery health as the phone reports it, 0–100 (Settings → Battery on
  /// an iPhone; a diagnostics app on Android). Null when not checked.
  final int? batteryHealth;

  /// How the phone's screen is locked, one of [kScreenLocks] (owner,
  /// 2026-12-28): staff need the code to open and test it. 'None' on
  /// records from before it was asked.
  final String lockType;

  /// The PIN or password typed, or a pattern as PatternLock.format keeps
  /// it. Empty for None, and when the seller would not say. Shown behind a
  /// Show tap, never printed and never searched.
  final String lockValue;

  /// A human set the grade rather than the checklist computing it. Kept so the
  /// record shows which, and so reopening the form does not silently
  /// recompute over somebody's judgement.
  final bool gradeOverridden;

  final Map<String, bool?> conditionAnswers;
  final List<RepairCost> repairs;

  final num purchasePrice;

  /// Everything in [otherCosts] together: what every sum reads.
  final num otherCost;

  /// What [otherCost] was spent on, one by one. Empty on a record from
  /// before costs had names.
  final List<RepairCost> otherCosts;

  /// The other costs to show. One with no name stands for an amount nobody
  /// named: an old record, or one changed by an older copy of the app, which
  /// writes only the total. The total is what counts.
  List<RepairCost> get otherCostLines =>
      otherCosts.isNotEmpty && repairTotalOf(otherCosts) == otherCost
      ? otherCosts
      : [if (otherCost != 0) RepairCost(description: '', amount: otherCost)];
  final num askingPrice;
  final num? soldPrice;

  /// How a phone sold WITHOUT a bill ("Sold elsewhere": to a dealer, at a
  /// mela) was paid: 'Cash' or 'UPI'. Reports count that money in on the day
  /// it was sold. Empty for a phone sold on a bill (the bill counts the
  /// money) and for records from before this existed.
  final String soldMethod;

  /// The payment note typed with [soldMethod].
  final String soldNote;

  /// Sold without a bill, with how it was paid on record.
  bool get soldWithoutBill => isSold && soldMethod.isNotEmpty;

  /// The bill it went out on (`sales/<saleId>`), and who bought it, as the
  /// bill named them. Empty for a phone sold without a bill and for records
  /// from before these were kept.
  final String saleId;
  final String buyerName;
  final String buyerPhone;
  final String buyerCustomerId;

  /// The locks the laptop check found when it was bought (Google account,
  /// Find My, a company app), each as `key` or `key: whose`. Empty when none
  /// were found, when there was no check, and on older records.
  final List<String> locks;

  /// One per slot, in [kPhotoSlots] order, empty where none was taken. The
  /// first is the front view, which the form requires — a stock row with no
  /// picture of the front is not a listing.
  final List<String> photos;

  /// The seller's ID card, front then back. Proof of who sold it, for when
  /// the police ask about a phone months later.
  final List<String> idCardPhotos;

  /// Up to [kMaxExtraIds] more ID proofs, each a type and its photo (fix
  /// prompt 108, B5).
  final List<ExtraId> extraIds;

  /// A photo of the seller taken at the counter; optional (B6).
  final String sellerPhoto;

  /// What the grade needs said: for an A, the warranty expiry and the
  /// accessories; for anything less, a description of the wear or damage.
  /// Keyed by [kGradeDetailKeys].
  final Map<String, String> gradeDetails;

  /// Who it was bought from when it is not a walk-in: a dealer, another shop.
  final String supplier;

  /// The customer record of the seller, when one was picked or created.
  final String? sellerCustomerId;

  final String sellerName;
  final String sellerPhone;
  final String sellerAltPhone;

  /// Where the seller lives: on the declaration, for the police and the
  /// shop's own record. Optional.
  final String sellerAddress;
  final String sellerIdProof;

  /// The seller's signature on the declaration, as a data URL or a stored URL.
  final String? sellerSignature;

  /// Somebody at the counter looked at the seller's government photo ID.
  final bool sellerIdVerified;

  /// "Seller has no ID" was tapped on Buy phone (owner, 2026-12-24): the ID
  /// was not skipped by accident, and the phone says so on its page and in
  /// the list. False on older records.
  final bool sellerHadNoId;

  /// When the seller agreed to the purchase declaration (it was read to
  /// them, and they accepted every line). Null when they have not.
  final DateTime? agreementAcceptedAt;

  /// The shop label assigned to this handset, once one has been printed.
  final int? labelNumber;

  final String notes;

  /// SEVERAL PHONES FROM ONE SELLER
  ///
  /// Phones bought from the same person at the same time share this id (the
  /// first phone's id): the seller is typed once and one declaration lists
  /// them all. Empty for a phone bought on its own — every older record.
  final String batchId;

  /// Who bought it in (set once, when the record is first saved): so the
  /// owner's phone can say "Suresh bought a phone". Empty on older records.
  final String addedByUid;
  final String addedByName;

  /// Did the phone work when it was bought: `kIntakeWorks`, `kIntakeNoDisplay`
  /// or `kIntakeDead` (intake_condition.dart, the same question as a repair).
  /// Empty on a record from before it was asked.
  final String cameIn;

  /// Of 'model', 'ram' and 'rom', what nobody could tell on a phone that
  /// could not be looked at.
  final List<String> notSure;

  /// The laptop check its details came from; empty when they were typed.
  final String checkupId;

  bool get inBatch => batchId.isNotEmpty;

  /// Both sides of the seller's ID card were photographed: the first two
  /// places. A third photo is extra and does not stand for a side.
  bool get hasIdCardPhotos =>
      idCardPhotos.take(2).where((p) => p.isNotEmpty).length >= 2;

  /// The seller's ID is on record: its number typed in, or photos of the card
  /// (both sides, or another ID with its photo). One rule for the declaration
  /// check, the details page and the printed form, so they cannot disagree.
  /// Only the card's kind ("Aadhaar", which the box starts on) is no proof:
  /// it needs its number (bug review 2026-12-23, #29).
  bool get hasIdProof =>
      splitIdProof(sellerIdProof, kIdTypes).number.isNotEmpty ||
      hasIdCardPhotos ||
      extraIds.any((e) => e.photo.trim().isNotEmpty);

  /// Somebody looked at the original ID: ticked on the form, or both sides
  /// of the card were photographed while the seller was there.
  bool get idWasChecked => sellerIdVerified || hasIdCardPhotos;

  /// What was handed to the seller, each payment on its day: an advance
  /// now and the rest later. Null on a record written before this existed,
  /// which was paid in full, in cash, on the day it was bought.
  final List<SellerPayment>? sellerPayments;

  /// Every payment to the seller, old records included.
  List<SellerPayment> get paymentsToSeller =>
      sellerPayments ??
      [
        if (purchasePrice > 0)
          SellerPayment(
            amount: purchasePrice,
            method: 'Cash',
            at: purchasedAt ?? createdAt,
          ),
      ];

  num get paidToSeller =>
      paymentsToSeller.fold<num>(0, (sum, p) => sum + p.amount);

  /// The months the seller was paid in (money_months.dart).
  List<String> get moneyMonths => moneyMonthsOf([
    for (final p in paymentsToSeller) p.at,
    if (soldWithoutBill) soldAt,
  ]);

  /// Still to be paid to the seller.
  num get owedToSeller {
    // Back with its owner: nothing is owed for it.
    if (givenBack) return 0;
    final left = purchasePrice - paidToSeller;
    return left > 0 ? left : 0;
  }

  final DateTime? purchasedAt;
  final DateTime? soldAt;

  /// The day it went back to the customer who gave it in exchange, their
  /// bill having been cancelled (exchange.dart). It is out of the shop, so
  /// its status is `sold` and nothing offers it; with no sold date or price
  /// no report counts it as a sale. Null on every other phone.
  final DateTime? givenBackAt;
  bool get givenBack => givenBackAt != null;

  /// The bill it was given in exchange on; empty when it was not, or that
  /// bill was cancelled and the phone kept.
  String get exchangeSaleId =>
      sellerPayments
          ?.where((p) => p.method == kExchangeWay)
          .firstOrNull
          ?.saleId ??
      '';
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// "6GB/128GB" — or the old one-box variant on records from before.
  String get memory => ram.isEmpty && rom.isEmpty
      ? variant
      : [ram, rom].where((p) => p.isNotEmpty).join('/');

  String get title =>
      [brand, model, memory].where((p) => p.isNotEmpty).join(' ');

  String get stockState => stock.stockStateOf(status);

  /// Whether it can go on a bill today: on the shelf, and with a selling
  /// price. Staff buy a phone with no price; it waits until an admin sets
  /// one (owner, 2026-12-21). An old record with no price waits too.
  bool get isSellable => stock.isSellable(status) && askingPrice > 0;

  /// Still the shop's, with no selling price yet: waits for an admin.
  bool get needsPrice => !isSold && askingPrice <= 0;
  bool get isBeingRepaired => stock.isBeingRepaired(status);
  bool get isSold => stockState == stock.kSold;

  Costing get costing => costingOf(
    purchasePrice: purchasePrice,
    repairs: repairs,
    otherCost: otherCost,
    askingPrice: askingPrice,
    soldPrice: soldPrice,
  );

  /// The grade the checklist computes right now, override ignored. The detail
  /// page shows both when they disagree.
  GradeResult get computedGrade =>
      gradeFrom(conditionAnswers, checklist: checklistFor(brand));

  String? get frontPhoto =>
      photos.isEmpty || photos.first.isEmpty ? null : photos.first;

  /// How many photos it really has: the empty slots of [photos] not counted.
  int get photoCount => photos.where((p) => p.isNotEmpty).length;

  /// Whether this row matches what is typed in the list's search box.
  bool matches(String? query) => matchesQuery(query, [
    brand,
    model,
    variant,
    ram,
    rom,
    colour,
    imei,
    imei2,
    serial,
    sellerName,
    sellerPhone,
    sellerAltPhone,
    sellerAddress,
    supplier,
    labelNumber?.toString(),
  ]);

  SecondHandDevice copyWith({
    List<SellerPayment>? sellerPayments,
    String? brand,
    String? model,
    String? variant,
    String? ram,
    String? rom,
    String? colour,
    String? imei,
    String? imei2,
    String? serial,
    String? status,
    String? grade,
    bool? gradeOverridden,
    int? batteryHealth,
    String? lockType,
    String? lockValue,
    Map<String, bool?>? conditionAnswers,
    List<RepairCost>? repairs,
    num? purchasePrice,
    num? otherCost,
    List<RepairCost>? otherCosts,
    num? askingPrice,
    num? soldPrice,
    String? soldMethod,
    String? soldNote,
    String? saleId,
    String? buyerName,
    String? buyerPhone,
    String? buyerCustomerId,
    List<String>? locks,
    List<String>? photos,
    List<String>? idCardPhotos,
    List<ExtraId>? extraIds,
    String? sellerPhoto,
    Map<String, String>? gradeDetails,
    String? supplier,
    String? sellerCustomerId,
    String? sellerName,
    String? sellerPhone,
    String? sellerAltPhone,
    String? sellerAddress,
    String? sellerIdProof,
    String? sellerSignature,
    bool? sellerIdVerified,
    bool? sellerHadNoId,
    DateTime? agreementAcceptedAt,
    int? labelNumber,
    String? notes,
    String? batchId,
    String? addedByUid,
    String? addedByName,
    String? cameIn,
    List<String>? notSure,
    String? checkupId,
    DateTime? purchasedAt,
    DateTime? soldAt,
    DateTime? givenBackAt,
    DateTime? updatedAt,
  }) {
    return SecondHandDevice(
      id: id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      variant: variant ?? this.variant,
      ram: ram ?? this.ram,
      rom: rom ?? this.rom,
      colour: colour ?? this.colour,
      imei: imei ?? this.imei,
      imei2: imei2 ?? this.imei2,
      serial: serial ?? this.serial,
      status: status ?? this.status,
      grade: grade ?? this.grade,
      gradeOverridden: gradeOverridden ?? this.gradeOverridden,
      batteryHealth: batteryHealth ?? this.batteryHealth,
      lockType: lockType ?? this.lockType,
      lockValue: lockValue ?? this.lockValue,
      conditionAnswers: conditionAnswers ?? this.conditionAnswers,
      repairs: repairs ?? this.repairs,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      otherCost: otherCost ?? this.otherCost,
      otherCosts: otherCosts ?? this.otherCosts,
      askingPrice: askingPrice ?? this.askingPrice,
      soldPrice: soldPrice ?? this.soldPrice,
      soldMethod: soldMethod ?? this.soldMethod,
      soldNote: soldNote ?? this.soldNote,
      saleId: saleId ?? this.saleId,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      buyerCustomerId: buyerCustomerId ?? this.buyerCustomerId,
      locks: locks ?? this.locks,
      photos: photos ?? this.photos,
      idCardPhotos: idCardPhotos ?? this.idCardPhotos,
      extraIds: extraIds ?? this.extraIds,
      sellerPhoto: sellerPhoto ?? this.sellerPhoto,
      gradeDetails: gradeDetails ?? this.gradeDetails,
      supplier: supplier ?? this.supplier,
      sellerCustomerId: sellerCustomerId ?? this.sellerCustomerId,
      sellerName: sellerName ?? this.sellerName,
      sellerPhone: sellerPhone ?? this.sellerPhone,
      sellerAltPhone: sellerAltPhone ?? this.sellerAltPhone,
      sellerAddress: sellerAddress ?? this.sellerAddress,
      sellerIdProof: sellerIdProof ?? this.sellerIdProof,
      sellerSignature: sellerSignature ?? this.sellerSignature,
      sellerIdVerified: sellerIdVerified ?? this.sellerIdVerified,
      sellerHadNoId: sellerHadNoId ?? this.sellerHadNoId,
      agreementAcceptedAt: agreementAcceptedAt ?? this.agreementAcceptedAt,
      labelNumber: labelNumber ?? this.labelNumber,
      notes: notes ?? this.notes,
      batchId: batchId ?? this.batchId,
      addedByUid: addedByUid ?? this.addedByUid,
      addedByName: addedByName ?? this.addedByName,
      cameIn: cameIn ?? this.cameIn,
      notSure: notSure ?? this.notSure,
      checkupId: checkupId ?? this.checkupId,
      sellerPayments: sellerPayments ?? this.sellerPayments,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      soldAt: soldAt ?? this.soldAt,
      givenBackAt: givenBackAt ?? this.givenBackAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Read a document, whichever build wrote it.
  static SecondHandDevice fromMap(String id, Map<String, Object?> map) {
    return SecondHandDevice(
      id: id,
      brand: _str(map['brand']),
      model: _str(map['model']),
      variant: _str(map['variant']),
      ram: _str(map['ram']),
      rom: _str(map['rom']),
      colour: _str(map['colour'] ?? map['color']),
      imei: normalizeImei(_str(map['imei'])),
      imei2: normalizeImei(_str(map['imei2'])),
      serial: _str(map['serial']),
      // An unknown status reads as plain stock rather than throwing; the web
      // app has written values this build has never heard of before.
      status: stock.stockStateOf(_str(map['status'])),
      grade: map['grade'] as String?,
      gradeOverridden: map['gradeOverridden'] == true,
      batteryHealth: batteryPercent(map['batteryHealth']),
      lockType: screenLockOf(map['lockType']),
      lockValue: _str(map['lockValue']),
      conditionAnswers: _answers(map['conditionAnswers'] ?? map['condition']),
      repairs: _repairs(map['repairs']),
      purchasePrice: asAmount(map['purchasePrice']),
      otherCost: asAmount(map['otherCost']),
      otherCosts: _repairs(map['otherCosts']),
      askingPrice: asAmount(map['askingPrice'] ?? map['sellingPrice']),
      soldPrice: map['soldPrice'] == null ? null : asAmount(map['soldPrice']),
      soldMethod: canonicalMethod(map['soldMethod'], empty: ''),
      soldNote: _str(map['soldNote']),
      saleId: _str(map['saleId']),
      buyerName: _str(map['buyerName']),
      buyerPhone: normalizePhone(_str(map['buyerPhone'])),
      buyerCustomerId: _str(map['buyerCustomerId']),
      locks: [
        for (final l in _strings(map['locks']))
          if (l.trim().isNotEmpty) l.trim(),
      ],
      photos: _strings(map['photos']),
      idCardPhotos: _strings(map['idCardPhotos']),
      extraIds: [
        if (map['extraIds'] is Iterable)
          for (final e in map['extraIds'] as Iterable)
            if (e is Map) ExtraId.fromMap(Map<String, Object?>.from(e)),
      ],
      sellerPhoto: _str(map['sellerPhoto']),
      gradeDetails: _stringMap(map['gradeDetails']),
      supplier: _str(map['supplier']),
      sellerCustomerId: map['sellerCustomerId'] as String?,
      sellerName: _str(map['sellerName']),
      sellerPhone: normalizePhone(_str(map['sellerPhone'])),
      sellerAltPhone: normalizePhone(_str(map['sellerAltPhone'])),
      sellerAddress: _str(map['sellerAddress']),
      sellerIdProof: _str(map['sellerIdProof']),
      sellerSignature: map['sellerSignature'] as String?,
      // The older app wrote `sellerIdVerified` too, so a record from it reads.
      sellerIdVerified: map['sellerIdVerified'] == true,
      sellerHadNoId: map['sellerHadNoId'] == true,
      agreementAcceptedAt: normalizeDate(map['agreementAcceptedAt']),
      labelNumber: _int(map['labelNumber']),
      notes: _str(map['notes']),
      batchId: _str(map['batchId']),
      addedByUid: _str(map['addedByUid']),
      addedByName: _str(map['addedByName']),
      cameIn: _str(map['cameIn']),
      notSure: _strings(map['notSure']),
      checkupId: _str(map['checkupId']),
      sellerPayments: map['sellerPayments'] is Iterable
          ? [
              for (final e in map['sellerPayments'] as Iterable)
                if (e is Map)
                  SellerPayment.fromMap(Map<String, Object?>.from(e)),
            ]
          : null,
      purchasedAt: normalizeDate(map['purchasedAt']),
      soldAt: normalizeDate(map['soldAt']),
      givenBackAt: normalizeDate(map['givenBackAt']),
      createdAt: normalizeDate(map['createdAt']),
      updatedAt: normalizeDate(map['updatedAt']),
    );
  }

  /// Write a document. Dates go out as ISO strings so a record written here is
  /// readable by anything that can parse one, the web app included.
  Map<String, Object?> toMap() => {
    'brand': brand,
    'model': model,
    'variant': variant,
    'ram': ram,
    'rom': rom,
    'colour': colour,
    'imei': imei,
    'imei2': imei2,
    'serial': serial,
    'status': status,
    'grade': grade,
    'batteryHealth': batteryHealth,
    'lockType': lockType,
    'lockValue': lockType == kScreenLockNone ? '' : lockValue,
    'gradeOverridden': gradeOverridden,
    'conditionAnswers': conditionAnswers,
    'repairs': [for (final r in repairs) r.toMap()],
    'purchasePrice': purchasePrice,
    'otherCost': otherCost,
    'otherCosts': [for (final c in otherCosts) c.toMap()],
    'askingPrice': askingPrice,
    'soldPrice': soldPrice,
    if (soldMethod.isNotEmpty) 'soldMethod': soldMethod,
    if (soldNote.isNotEmpty) 'soldNote': soldNote,
    'saleId': saleId,
    'buyerName': buyerName,
    'buyerPhone': buyerPhone,
    'buyerCustomerId': buyerCustomerId,
    'locks': locks,
    'photos': photos,
    'idCardPhotos': idCardPhotos,
    'extraIds': [for (final e in extraIds) e.toMap()],
    // Stored so the live list can always find a phone the shop still owes a
    // seller for, however old (a query on this; see the Firestore store).
    'owedToSeller': owedToSeller,
    'sellerPhoto': sellerPhoto,
    'gradeDetails': gradeDetails,
    'supplier': supplier,
    'sellerCustomerId': sellerCustomerId,
    'sellerName': sellerName,
    'sellerPhone': sellerPhone,
    'sellerAltPhone': sellerAltPhone,
    'sellerAddress': sellerAddress,
    'sellerIdProof': sellerIdProof,
    'sellerSignature': sellerSignature,
    'sellerIdVerified': sellerIdVerified,
    'sellerHadNoId': sellerHadNoId,
    'agreementAcceptedAt': agreementAcceptedAt?.toIso8601String(),
    'labelNumber': labelNumber,
    'notes': notes,
    if (batchId.isNotEmpty) 'batchId': batchId,
    if (addedByUid.isNotEmpty) 'addedByUid': addedByUid,
    if (addedByName.isNotEmpty) 'addedByName': addedByName,
    if (cameIn.isNotEmpty) ...{'cameIn': cameIn, 'notSure': notSure},
    if (checkupId.isNotEmpty) 'checkupId': checkupId,
    if (sellerPayments != null)
      'sellerPayments': [for (final p in sellerPayments!) p.toMap()],
    kMoneyMonths: moneyMonths,
    'purchasedAt': purchasedAt?.toIso8601String(),
    'soldAt': soldAt?.toIso8601String(),
    if (givenBackAt != null) 'givenBackAt': givenBackAt!.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

/// A phone given in exchange: its price came off its seller's own bill.
const String kExchangeWay = 'Exchange';

/// Put on the seller's wallet instead of being handed over.
const String kWalletWay = 'Wallet';

/// Money handed to a phone's seller.
class SellerPayment {
  const SellerPayment({
    required this.amount,
    required this.method,
    this.at,
    this.saleId = '',
    this.note = '',
  });

  final num amount;
  final String method;
  final DateTime? at;

  /// The bill this phone was given in exchange on, for what that bill paid
  /// (exchange.dart). Empty on every other payment.
  final String saleId;

  /// What to remember about this payment (owner, 2026-12-29).
  final String note;

  /// Money that left the shop. An exchange came off the seller's own bill,
  /// and the wallet is credit: neither is in the cash book.
  bool get movesMoney => method != kExchangeWay && method != kWalletWay;

  factory SellerPayment.fromMap(Map<String, Object?> m) => SellerPayment(
    amount: asAmount(m['amount']),
    method: canonicalMethod(m['method']),
    at: normalizeDate(m['at']),
    saleId: _str(m['saleId']),
    note: _str(m['note']),
  );

  Map<String, Object?> toMap() => {
    'amount': amount,
    'method': method,
    'at': at?.toIso8601String(),
    // Only when there is one: a list written back holds its old entries
    // exactly as they were (offlineUpdates).
    if (saleId.isNotEmpty) 'saleId': saleId,
    if (note.isNotEmpty) 'note': note,
  };
}

String _str(Object? v) => v == null ? '' : v.toString().trim();

int? _int(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim());
  return null;
}

List<String> _strings(Object? v) => v is Iterable
    ? [for (final e in v) e == null ? '' : e.toString()]
    : const [];

Map<String, String> _stringMap(Object? v) => v is Map
    ? {
        for (final e in v.entries)
          if (e.key != null && e.value != null) '${e.key}': '${e.value}',
      }
    : const {};

/// The checklist as stored: a map of key to yes/no. A key present with a null
/// value is "not answered yet", which the grade treats differently from "no".
Map<String, bool?> _answers(Object? v) {
  if (v is! Map) return const {};
  final out = <String, bool?>{};
  v.forEach((key, value) {
    final k = key?.toString();
    if (k == null || k.isEmpty) return;
    out[k] = value is bool ? value : (value == null ? null : value == true);
  });
  return out;
}

List<RepairCost> _repairs(Object? v) => v is Iterable
    ? [
        for (final e in v)
          if (e is Map) RepairCost.fromMap(Map<String, Object?>.from(e)),
      ]
    : const [];

/// A battery-health reading as a whole percentage, or null when there is
/// none or it cannot be one: "91", 91, 91.4 and "91%" read as 91; 0, a
/// negative number or anything over 100 is a typo, not a battery.
int? batteryPercent(Object? value) {
  final n = switch (value) {
    final num n => n,
    final String s => num.tryParse(s.replaceAll('%', '').trim()),
    _ => null,
  };
  if (n == null) return null;
  final r = n.round();
  return r < 1 || r > 100 ? null : r;
}

/// Every phone bought with [device] from the same seller, [device] included,
/// oldest first; just [device] when it was bought on its own.
///
/// Only phones bought the same day as [device]: "Buy another from this
/// seller" on a later day once joined the old batch, and those records keep
/// their batch id. Read this way they print right without being rewritten
/// (R-113). A phone with no date at all is left in, as before.
List<SecondHandDevice> batchOf(
  SecondHandDevice device,
  Iterable<SecondHandDevice> all,
) {
  if (!device.inBatch) return [device];
  final day = device.purchasedAt ?? device.createdAt;
  bool sameDay(SecondHandDevice d) {
    final their = d.purchasedAt ?? d.createdAt;
    return day == null || their == null || isSameDay(day, their);
  }

  final phones = [
    for (final d in all)
      if ((d.batchId == device.batchId || d.id == device.batchId) && sameDay(d))
        d,
  ];
  if (!phones.any((d) => d.id == device.id)) phones.add(device);
  phones.sort(
    (a, b) => (a.createdAt ?? a.purchasedAt ?? DateTime(0)).compareTo(
      b.createdAt ?? b.purchasedAt ?? DateTime(0),
    ),
  );
  return phones;
}

/// At most this many ID proofs besides the first (fix prompt 108, B5).
const int kMaxExtraIds = 2;

/// One more ID proof the seller showed: its type and a photo of it.
class ExtraId {
  const ExtraId({this.type = '', this.photo = ''});

  final String type;
  final String photo;

  bool get complete => type.trim().isNotEmpty && photo.trim().isNotEmpty;

  ExtraId copyWith({String? type, String? photo}) =>
      ExtraId(type: type ?? this.type, photo: photo ?? this.photo);

  Map<String, Object?> toMap() => {'type': type, 'photo': photo};

  static ExtraId fromMap(Map<String, Object?> m) => ExtraId(
    type: (m['type'] ?? '').toString(),
    photo: (m['photo'] ?? '').toString(),
  );
}

/// [photos] with [url] added: into the first empty slot ([kPhotoSlots]
/// order), so the form, which has a place for each slot, still finds it
/// there; after the last when every slot is taken. A photo added from the
/// phone's page used to go after the six slots, and the form dropped it on
/// the next edit.
List<String> withPhotoAdded(List<String> photos, String url) {
  final out = [...photos];
  final empty = out.indexWhere((p) => p.isEmpty);
  if (empty >= 0) {
    out[empty] = url;
  } else {
    out.add(url);
  }
  return out;
}

/// A phone's photos after an edit, or null when the edit changed none. Each
/// photo has its place (front, back, …; '' is an empty one), so they are
/// compared place by place, and a photo put meanwhile by another phone in
/// the same place goes to the next empty one.
List<String>? photosAfterEdit(
  List<String> opened,
  List<String> edited,
  List<String> current,
) {
  String at(List<String> of, int i) => i < of.length ? of[i] : '';
  final places = [
    opened.length,
    edited.length,
    current.length,
  ].reduce((a, b) => a > b ? a : b);
  var out = [for (var i = 0; i < places; i++) at(current, i)];
  final moved = <String>[];
  var changed = false;
  for (var i = 0; i < places; i++) {
    final was = at(opened, i);
    final now = at(edited, i);
    if (was == now) continue;
    changed = true;
    if (out[i] == was || out[i].isEmpty) {
      out[i] = now;
    } else if (now.isNotEmpty) {
      moved.add(now);
    }
  }
  if (!changed) return null;
  for (final photo in moved) {
    if (!out.contains(photo)) out = withPhotoAdded(out, photo);
  }
  while (out.isNotEmpty && out.last.isEmpty) {
    out.removeLast();
  }
  return out;
}

/// [edited], made from [opened] in the form or on the phone's page, saved
/// over the phone as it is now ([current]): only what was changed there
/// (form_edit.dart). Whether it is sold, on the bench, who added it and what
/// the seller is owed are the phone's own, never the form's.
FormEdit phoneEdit({
  required SecondHandDevice opened,
  required SecondHandDevice edited,
  required SecondHandDevice current,
}) {
  final edit = formEdit(
    opened: opened.toMap(),
    edited: edited.toMap(),
    current: current.toMap(),
    skip: {
      'status',
      'owedToSeller',
      'addedByUid',
      'addedByName',
      kMoneyMonths,
      'createdAt',
      'updatedAt',
      if (edited.purchasedAt == null) 'purchasedAt',
      'photos',
    },
  );
  final set = {...edit.set};
  final photos = photosAfterEdit(opened.photos, edited.photos, current.photos);
  if (photos != null) set['photos'] = photos;
  if (set.containsKey('otherCosts')) {
    set['otherCost'] = repairTotalOf(
      SecondHandDevice.fromMap(current.id, edit.on(current.toMap())).otherCosts,
    );
  }
  return FormEdit(set, edit.cleared);
}
