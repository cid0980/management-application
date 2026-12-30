/// ONE SERVICE ORDER
///
/// A phone on the bench, from the moment it is handed over to the moment it is
/// handed back. The record is what the job card and the final bill are both
/// built from — one record, two documents, so a job taken in as "charging
/// port" cannot go out billed as something else.
///
/// The rules about it live next door and are already tested: `order_state.dart`
/// owns what status may follow what and what overdue means, and
/// `checklist.dart` owns the pre-delivery keys. This is the record they read.
library;

import '../common/form_edit.dart';

import 'dart:math' as math;

import 'repair_history.dart';
import '../common/dates.dart';
import '../common/money.dart';
import '../common/money_months.dart';
import '../common/phone.dart';
import '../common/search.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import '../sales/card_charge.dart';
import '../sales/sale.dart' show Collection;
import '../sales/payment_methods.dart';
import 'order_state.dart';
import 'raw_buy.dart';

class ServiceOrder {
  const ServiceOrder({
    required this.id,
    this.orderNumber = '',
    this.customerId,
    this.customerName = '',
    this.customerPhone = '',
    this.customerAddress = '',
    this.brand = '',
    this.model = '',
    this.imei = '',
    this.ram = '',
    this.storage = '',
    this.serial = '',
    this.checkupId = '',
    this.condition = '',
    this.modelNotSure = false,
    this.frontPhoto = '',
    this.backPhoto = '',
    this.lockType = 'None',
    this.lockValue = '',
    this.lockCodeNotGiven = false,
    this.imeiNotRead = false,
    this.accessories = const [],
    this.photos = const [],
    this.complaints = const [],
    this.complaintNotes = '',
    this.estimatedPrice = 0,
    this.rawMaterialCost = 0,
    this.outsideLabourCost = 0,
    this.outsideLabourBy = '',
    this.rawMaterialFrom = const [],
    this.rawCostNone = false,
    this.outsideCostNone = false,
    this.outsideLabourPayments = const [],
    this.finalPrice,
    this.priceNote = '',
    this.advancePaid = 0,
    this.advanceMethod = 'Cash',
    this.pickupPayment,
    this.pickupParts = const [],
    this.cardCharge = 0,
    this.cardKind = '',
    this.cardChargePct = 0,
    this.partsUsed = const [],
    this.warrantyDays = 0,
    this.status = 'Received',
    this.technician = '',
    this.technicianUid = '',
    this.assignedAt,
    this.assignedBy = '',
    this.history = const [],
    this.checklist = const {},
    this.receivedAt,
    this.expectedCompletionAt,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
    this.visitId = '',
    this.stockDeviceId = '',
    this.previousOrderId = '',
    this.statusToken = '',
    this.payments = const [],
    this.creditLeft = 0,
    this.duePayments = const [],
    this.discount = 0,
    this.discountReason = '',
    this.discountBy = '',
    this.walletUsed = 0,
    this.saleId = '',
    this.saleNumber = '',
  });

  /// THE BILL THIS JOB WAS HANDED BACK ON (owner, 2026-12-24)
  ///
  /// Repairs are paid through the bill now: the job is a line on a bill
  /// with anything else the customer takes, and completing the bill hands
  /// the phone back. [saleId] is that bill and [saleNumber] its invoice
  /// number. The money is on the bill (what was paid, what is still owed);
  /// the job keeps its charge, discount and costs, so its profit is counted
  /// with repairs. Empty on jobs handed back the old way, which keep their
  /// pickup payment.
  final String saleId;
  final String saleNumber;

  /// Handed back on a bill, which holds its money.
  bool get onBill => saleId.isNotEmpty;

  /// MONEY TAKEN OR GIVEN BACK ON THIS JOB, EACH ON ITS OWN DAY
  ///
  /// The advance when it was taken, any change to it later (an edit from
  /// ₹120 to ₹20 is a ₹100 refund, not ₹100 vanishing), the change given
  /// back when the advance was more than the charge, the advance refunded on
  /// a phone returned unrepaired. Negative amounts went back to the
  /// customer. The pickup payment is [pickupPayment]. Empty on jobs written
  /// before this existed, which Reports read the old way.
  final List<Collection> payments;

  final String id;

  /// SEVERAL PHONES, ONE VISIT
  ///
  /// A customer who brings two phones gets one job per phone — each keeps its
  /// own status, checklist, price and warranty — and the jobs share this id
  /// (the first job's id). The job card and the final bill print every phone
  /// in the visit together. Empty for a phone that came in alone, which is
  /// every record written before this existed.
  final String visitId;

  bool get inVisit => visitId.isNotEmpty;

  /// The shop's own second-hand phone this job repairs, or empty for a
  /// customer's phone. Such a job has no customer and no charge: it is
  /// finished from the phone's page ("Repair done"), where its cost goes on
  /// the phone and the selling price moves.
  final String stockDeviceId;

  bool get isShopStock => stockDeviceId.isNotEmpty;

  /// The earlier job on this same phone when it came back for repair again
  /// ("Repair this phone again" on the intake form). A link only: the earlier
  /// job, its bill and its payments are never touched. Empty otherwise.
  final String previousOrderId;

  /// The unguessable code in the link the customer opens to see where their
  /// repair is (status_link.dart). Given once, when the job is first saved;
  /// empty on jobs from before until a link is sent.
  final String statusToken;

  /// `SO-20260304-007`, from the atomic counter. Empty until the order is
  /// saved for the first time.
  final String orderNumber;

  /// The customer record this belongs to. The name and number are copied onto
  /// the order as well, because the job card is printed from the order and has
  /// to be printable without a second read.
  final String? customerId;
  final String customerName;
  final String customerPhone;

  /// Where the customer lives, as it was when the job was taken in (printed on
  /// the job card and the final bill). Optional.
  final String customerAddress;

  final String brand;
  final String model;

  /// Taken off the phone, not the box. A warranty claim against the wrong IMEI
  /// is the shop's problem, not the customer's.
  final String imei;

  /// Read off the phone by the laptop (domain/checkup). Empty when it was
  /// not used.
  final String ram;
  final String storage;
  final String serial;

  /// The laptop check these came from. The result itself stays on the
  /// checkup server.
  final String checkupId;

  /// Whether it worked when it came in (intake_condition.dart): works,
  /// noDisplay or dead. Empty on a job from before this was asked.
  final String condition;

  /// Nobody could tell the model when it came in: [model] is empty on
  /// purpose, not forgotten.
  final bool modelNotSure;

  /// Ticked when the job was taken in (flow review 45): the phone is
  /// locked and the customer gave no code ([lockValue] empty on purpose),
  /// and the IMEI could not be read ([imei] empty on purpose). False on
  /// jobs from before, and once a code or an IMEI is typed.
  final bool lockCodeNotGiven;
  final bool imeiNotRead;

  /// Which of [photos] show the front and the back, for a phone that could
  /// not be tested. Both are in [photos] too.
  final String frontPhoto;
  final String backPhoto;

  final String lockType;

  /// The PIN, password, or the pattern as `1-2-3-6-9`. A phone that cannot be
  /// unlocked cannot be tested, and a job handed back untested comes straight
  /// back.
  final String lockValue;

  /// What the customer left with it. On the job card, because what came in is
  /// the only answer to "where is my charger".
  final List<String> accessories;

  /// Photos of the phone as it came in — cracks, dents, a missing back —
  /// uploaded addresses. What it looked like settles "it wasn't like that".
  final List<String> photos;

  /// From the shop's shared vocabulary. The job card and the final bill are
  /// both built from these.
  final List<String> complaints;

  final String complaintNotes;

  final num estimatedPrice;
  final num rawMaterialCost;

  /// Which suppliers the raw material was bought from, and what it cost at
  /// each: their sum is the cost above. A record only (owner, 2026-12-29).
  final List<RawBuy> rawMaterialFrom;
  final num outsideLabourCost;

  /// "No cost" on purpose (flow review 16): the cost above is 0 because the
  /// job had none, not because nobody typed it yet. False on jobs from
  /// before, where a 0 still reads as not known yet.
  final bool rawCostNone;
  final bool outsideCostNone;

  /// Raw material for this job was bought from [supplier].
  bool boughtRawFrom(String supplier) => rawMaterialFrom.any(
    (b) => rawSupplierKey(b.supplier) == rawSupplierKey(supplier),
  );

  /// The raw material cost is known: typed, or "No cost" tapped.
  bool get rawCostKnown => rawMaterialCost > 0 || rawCostNone;

  /// What the outside person charges is known: typed, or "No cost" tapped.
  bool get outsideCostKnown => outsideLabourCost > 0 || outsideCostNone;

  /// Who did the outside work (a name from the shop's outside-labour list),
  /// and what the shop has paid them so far, each on its own day by its own
  /// method. The cost above is what was agreed; this is what has gone out.
  final String outsideLabourBy;
  final List<Collection> outsideLabourPayments;

  /// The months this job's money moved in: each advance and refund, the
  /// pickup payment, balances paid later, what went to the outside person
  /// (money_months.dart).
  List<String> get moneyMonths => moneyMonthsOf([
    for (final p in repairPayments(this)) p.at,
    for (final p in outsideLabourPayments) p.at,
  ]);

  num get outsideLabourPaid =>
      roundMoney(outsideLabourPayments.fold<num>(0, (t, p) => t + p.amount));

  /// Still to pay the outside person.
  num get outsideLabourOwed {
    final left = roundMoney(outsideLabourCost - outsideLabourPaid);
    return left > 0 ? left : 0;
  }

  /// What was actually charged, once the job is done. Null while it is open —
  /// not zero, the same reason a handset still in stock has no realised
  /// profit.
  final num? finalPrice;

  /// Why what is charged is not the estimate (owner, 2026-12-30). Told to
  /// the customer in WhatsApp and on their repair page. '' when not given.
  final String priceNote;

  /// The charge is not what was quoted and the shop said why: from, to and
  /// [priceNote] are shown to the customer.
  bool get priceChangeToTell =>
      priceNote.isNotEmpty &&
      status != 'Returned' &&
      finalPrice != null &&
      estimatedPrice > 0 &&
      chargeBeforeDiscount != estimatedPrice;

  /// Paid at the counter when the phone was taken in. Indian repair shops
  /// commonly take one for parts; without a place for it the advance lived in
  /// somebody's memory and the customer was asked for the full amount again.
  final num advancePaid;

  /// How the advance was paid — counted on the day the phone came in.
  final String advanceMethod;

  /// WHAT WAS LEFT DUE WHEN THE PHONE WENT BACK
  ///
  /// A shop gives credit: the customer takes the phone and pays part now and
  /// the rest later. This is the amount that was left owing at hand-over,
  /// fixed then (zero for every job handed back in full, which is every job
  /// written before this existed). What has been paid since is
  /// [duePayments]; what is still owed is [repairBalanceDue].
  final num creditLeft;

  /// Money collected after hand-over against [creditLeft], each on its day.
  final List<Collection> duePayments;

  /// DISCOUNT GIVEN AT HAND-OVER
  ///
  /// Taken off the charge when the phone went back, with why and who gave
  /// it. [finalPrice] is what was charged after it, so the job's profit and
  /// Reports count what the customer was really charged; the bill shows the
  /// charge before it and this line.
  final num discount;
  final String discountReason;
  final String discountBy;

  /// The charge before the discount, as the bill shows it.
  num get chargeBeforeDiscount =>
      roundMoney((finalPrice ?? estimatedPrice) + discount);

  /// PAID FROM THE CUSTOMER'S WALLET AT HAND-OVER
  ///
  /// Part of the balance taken from their shop credit, not at the counter:
  /// no new money, so it is not in [pickupPayment] and not in the day's
  /// cash, as on a sale.
  final num walletUsed;

  /// What was paid when the phone was handed back, how, and when. Null until
  /// then, or when nothing was left to pay.
  final Collection? pickupPayment;

  /// PAID AT PICKUP IN TWO WAYS (owner, 2026-12-22)
  ///
  /// A hand-over paid partly in cash and partly by UPI: one payment per
  /// part, as a split advance is. [pickupPayment] still holds the whole
  /// amount (kept as its bigger part's method), so everything that reads the
  /// total is unchanged; Reports and the drawer read the parts
  /// ([repairPayments]). Empty for one way of paying and on older jobs.
  final List<Collection> pickupParts;

  /// CARD CHARGE (owner, 2026-12-22)
  ///
  /// What the customer paid on top for paying at hand-over by card:
  /// [cardChargePct] per cent of [pickupPayment], by a [cardKind] card
  /// ('Debit' or 'Credit'). Paid with that payment, so it is never owed and
  /// is not in the charge, the profit or what is still to collect. Never on
  /// an advance. 0 and empty when there is none.
  final num cardCharge;
  final String cardKind;
  final num cardChargePct;

  /// Parts taken from the shop's stock for this job. Their cost is part of
  /// [costs], so the job's profit counts the battery that went into it.
  final List<PartUse> partsUsed;

  num get partsCost =>
      partsUsed.fold<num>(0, (s, p) => s + p.unitCost * p.quantity);

  /// The shop's repair warranty on this job, in days, copied from settings
  /// when it was handed back. 0 is none.
  final int warrantyDays;

  final String status;
  final String technician;

  /// The staff member [technician] names, by account: their phone gets the
  /// job's reminders and alarms. Empty on a name typed before technicians
  /// were linked to staff, or when nobody is on it.
  final String technicianUid;

  /// When the job was last given to [technicianUid].
  final DateTime? assignedAt;

  /// Who gave it to them (account id): their own phone does not announce a
  /// job somebody gave to themselves.
  final String assignedBy;

  /// Who did what to this job, and when (repair_history.dart).
  final List<RepairEvent> history;

  /// Pre-delivery ticks, keyed by `checklistKey`. An order is completed by
  /// passing this list, never by a dropdown.
  final Map<String, bool> checklist;

  final DateTime? receivedAt;

  /// What the customer was promised. Both dates are mandatory and validated in
  /// one place — see `requireOrderDates`.
  final DateTime? expectedCompletionAt;

  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get device => [brand, model].where((p) => p.isNotEmpty).join(' ');

  String get title => orderNumber.isEmpty ? device : '$orderNumber · $device';

  /// The slice the state rules read.
  ServiceOrderState get asState => ServiceOrderState(
    status: status,
    expectedCompletionAt: expectedCompletionAt,
  );

  bool get closed => isClosed(status);
  bool isOverdueAt(DateTime now) => isOverdue(asState, now: now);
  bool isDueTodayAt(DateTime now) => isDueToday(asState, now: now);
  OrderLifecycle lifecycleAt(DateTime now) => stateOf(asState, now: now);

  /// What the shop spends on the job.
  num get costs => rawMaterialCost + outsideLabourCost + partsCost;

  /// Profit at the estimate, which is what the counter quotes against. Shown
  /// live on the intake form so a quote below cost is visible before it is
  /// given, not after.
  num get estimatedProfit => estimatedPrice - costs;

  /// What the customer still pays at pickup: the charge (or, until it is set,
  /// the estimate) less the advance. Never below zero — an advance larger
  /// than the bill is change to give back, which [advanceExceedsCharge] says.
  num get toCollect {
    final due = (finalPrice ?? estimatedPrice) - advancePaid;
    return due < 0 ? 0 : due;
  }

  /// More was taken in advance than the job is charged at.
  bool get advanceExceedsCharge =>
      advancePaid > 0 && advancePaid > (finalPrice ?? estimatedPrice);

  /// The last day of the shop's repair warranty, or null when there is none:
  /// no warranty given, or the job was not completed (a phone returned
  /// unrepaired has no repair to guarantee).
  DateTime? get warrantyUntil {
    final done = completedAt;
    if (warrantyDays <= 0 || done == null || status != 'Completed') return null;
    return DateTime(done.year, done.month, done.day + warrantyDays);
  }

  /// Still covered on [now] — through the end of the last day.
  bool underWarrantyAt(DateTime now) {
    final until = warrantyUntil;
    return until != null && now.isBefore(until.add(const Duration(days: 1)));
  }

  /// What the job actually made. Null until it is charged.
  ///
  /// A phone given back unrepaired with nothing charged still cost what was
  /// spent on it: that is a loss (B-14). The shop's own phone is not: its
  /// job's cost goes on the phone.
  num? get realisedProfit => finalPrice != null
      ? finalPrice! - costs
      : status == 'Returned' && stockDeviceId.isEmpty && costs > 0
      ? -costs
      : null;

  /// Nobody from the shop is on the job, but an outside labour person is: the
  /// outside person is the one doing it.
  bool get outsideOnly =>
      technician.trim().isEmpty && outsideLabourBy.trim().isNotEmpty;

  /// Who is doing the work, for showing: the staff technician, or the outside
  /// labour person when no staff member is on it. Empty when nobody.
  String get workedBy =>
      technician.trim().isNotEmpty ? technician.trim() : outsideLabourBy.trim();

  /// Quoted at or below what the job costs. A warning, not a refusal: a
  /// goodwill repair is a decision.
  bool get quotedAtALoss => estimatedPrice > 0 && estimatedProfit <= 0;

  bool matches(String? query) => matchesQuery(query, [
    orderNumber,
    customerName,
    customerPhone,
    customerAddress,
    brand,
    model,
    imei,
    serial,
    technician,
    outsideLabourBy,
    for (final b in rawMaterialFrom) b.supplier,
    ...complaints,
  ]);

  ServiceOrder copyWith({
    String? orderNumber,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? brand,
    String? model,
    String? imei,
    String? ram,
    String? storage,
    String? serial,
    String? checkupId,
    String? condition,
    bool? modelNotSure,
    String? frontPhoto,
    String? backPhoto,
    String? lockType,
    String? lockValue,
    bool? lockCodeNotGiven,
    bool? imeiNotRead,
    List<String>? accessories,
    List<String>? photos,
    List<String>? complaints,
    String? complaintNotes,
    num? estimatedPrice,
    num? rawMaterialCost,
    List<RawBuy>? rawMaterialFrom,
    num? outsideLabourCost,
    bool? rawCostNone,
    bool? outsideCostNone,
    String? outsideLabourBy,
    List<Collection>? outsideLabourPayments,
    num? finalPrice,
    String? priceNote,

    /// Takes the charge off (null [finalPrice] keeps it): a phone going back
    /// unrepaired was charged nothing, whatever was set before.
    bool clearFinalPrice = false,
    num? advancePaid,
    String? advanceMethod,
    Collection? pickupPayment,
    List<Collection>? pickupParts,
    num? cardCharge,
    String? cardKind,
    num? cardChargePct,
    List<PartUse>? partsUsed,
    int? warrantyDays,
    String? status,
    String? technician,
    String? technicianUid,
    DateTime? assignedAt,
    String? assignedBy,
    List<RepairEvent>? history,
    Map<String, bool>? checklist,
    DateTime? receivedAt,
    DateTime? expectedCompletionAt,
    DateTime? completedAt,
    DateTime? updatedAt,
    String? visitId,
    String? stockDeviceId,
    String? previousOrderId,
    String? statusToken,
    List<Collection>? payments,
    num? creditLeft,
    List<Collection>? duePayments,
    num? discount,
    String? discountReason,
    String? discountBy,
    num? walletUsed,
    String? saleId,
    String? saleNumber,
  }) => ServiceOrder(
    id: id,
    visitId: visitId ?? this.visitId,
    stockDeviceId: stockDeviceId ?? this.stockDeviceId,
    previousOrderId: previousOrderId ?? this.previousOrderId,
    statusToken: statusToken ?? this.statusToken,
    payments: payments ?? this.payments,
    creditLeft: creditLeft ?? this.creditLeft,
    duePayments: duePayments ?? this.duePayments,
    discount: discount ?? this.discount,
    discountReason: discountReason ?? this.discountReason,
    discountBy: discountBy ?? this.discountBy,
    walletUsed: walletUsed ?? this.walletUsed,
    saleId: saleId ?? this.saleId,
    saleNumber: saleNumber ?? this.saleNumber,
    orderNumber: orderNumber ?? this.orderNumber,
    customerId: customerId ?? this.customerId,
    customerName: customerName ?? this.customerName,
    customerPhone: customerPhone ?? this.customerPhone,
    customerAddress: customerAddress ?? this.customerAddress,
    brand: brand ?? this.brand,
    model: model ?? this.model,
    imei: imei ?? this.imei,
    ram: ram ?? this.ram,
    storage: storage ?? this.storage,
    serial: serial ?? this.serial,
    checkupId: checkupId ?? this.checkupId,
    condition: condition ?? this.condition,
    modelNotSure: modelNotSure ?? this.modelNotSure,
    frontPhoto: frontPhoto ?? this.frontPhoto,
    backPhoto: backPhoto ?? this.backPhoto,
    lockType: lockType ?? this.lockType,
    lockValue: lockValue ?? this.lockValue,
    lockCodeNotGiven: lockCodeNotGiven ?? this.lockCodeNotGiven,
    imeiNotRead: imeiNotRead ?? this.imeiNotRead,
    accessories: accessories ?? this.accessories,
    photos: photos ?? this.photos,
    complaints: complaints ?? this.complaints,
    complaintNotes: complaintNotes ?? this.complaintNotes,
    estimatedPrice: estimatedPrice ?? this.estimatedPrice,
    rawMaterialCost: rawMaterialCost ?? this.rawMaterialCost,
    rawMaterialFrom: rawMaterialFrom ?? this.rawMaterialFrom,
    outsideLabourCost: outsideLabourCost ?? this.outsideLabourCost,
    rawCostNone: rawCostNone ?? this.rawCostNone,
    outsideCostNone: outsideCostNone ?? this.outsideCostNone,
    outsideLabourBy: outsideLabourBy ?? this.outsideLabourBy,
    outsideLabourPayments: outsideLabourPayments ?? this.outsideLabourPayments,
    finalPrice: clearFinalPrice ? null : finalPrice ?? this.finalPrice,
    priceNote: priceNote ?? this.priceNote,
    advancePaid: advancePaid ?? this.advancePaid,
    advanceMethod: advanceMethod ?? this.advanceMethod,
    pickupPayment: pickupPayment ?? this.pickupPayment,
    pickupParts: pickupParts ?? this.pickupParts,
    cardCharge: cardCharge ?? this.cardCharge,
    cardKind: cardKind ?? this.cardKind,
    cardChargePct: cardChargePct ?? this.cardChargePct,
    partsUsed: partsUsed ?? this.partsUsed,
    warrantyDays: warrantyDays ?? this.warrantyDays,
    status: status ?? this.status,
    technician: technician ?? this.technician,
    technicianUid: technicianUid ?? this.technicianUid,
    assignedAt: assignedAt ?? this.assignedAt,
    assignedBy: assignedBy ?? this.assignedBy,
    history: history ?? this.history,
    checklist: checklist ?? this.checklist,
    receivedAt: receivedAt ?? this.receivedAt,
    expectedCompletionAt: expectedCompletionAt ?? this.expectedCompletionAt,
    completedAt: completedAt ?? this.completedAt,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  static ServiceOrder fromMap(
    String id,
    Map<String, Object?> map,
  ) => ServiceOrder(
    id: id,
    orderNumber: _str(map['orderNumber']),
    customerId: map['customerId'] as String?,
    customerName: _str(map['customerName']),
    customerPhone: normalizePhone(_str(map['customerPhone'])),
    customerAddress: _str(map['customerAddress']),
    brand: _str(map['brand']),
    model: _str(map['model']),
    imei: _str(map['imei']).replaceAll(RegExp(r'\D'), ''),
    ram: _str(map['ram']),
    storage: _str(map['storage']),
    serial: _str(map['serial']),
    checkupId: _str(map['checkupId']),
    condition: _str(map['condition']),
    modelNotSure: map['modelNotSure'] == true,
    frontPhoto: _str(map['frontPhoto']),
    backPhoto: _str(map['backPhoto']),
    lockType: _str(map['lockType']).isEmpty ? 'None' : _str(map['lockType']),
    lockValue: _str(map['lockValue']),
    lockCodeNotGiven: map['lockCodeNotGiven'] == true,
    imeiNotRead: map['imeiNotRead'] == true,
    accessories: _strings(map['accessories']),
    photos: _strings(map['photos']),
    complaints: _strings(map['complaints']),
    complaintNotes: _str(map['complaintNotes']),
    estimatedPrice: asAmount(map['estimatedPrice']),
    rawMaterialCost: asAmount(map['rawMaterialCost']),
    rawMaterialFrom: readRawBuys(
      map['rawMaterialFrom'],
      asAmount(map['rawMaterialCost']),
    ),
    outsideLabourCost: asAmount(map['outsideLabourCost']),
    rawCostNone: map['rawCostNone'] == true,
    outsideCostNone: map['outsideCostNone'] == true,
    outsideLabourBy: _str(map['outsideLabourBy']),
    outsideLabourPayments: map['outsideLabourPayments'] is Iterable
        ? [
            for (final e in map['outsideLabourPayments'] as Iterable)
              if (e is Map) Collection.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    finalPrice: map['finalPrice'] == null ? null : asAmount(map['finalPrice']),
    priceNote: _str(map['priceNote']),
    advancePaid: asAmount(map['advancePaid']),
    advanceMethod: canonicalMethod(map['advanceMethod']),
    pickupPayment: map['pickupPayment'] is Map
        ? Collection.fromMap(
            Map<String, Object?>.from(map['pickupPayment'] as Map),
          )
        : null,
    pickupParts: map['pickupParts'] is Iterable
        ? [
            for (final e in map['pickupParts'] as Iterable)
              if (e is Map) Collection.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    cardCharge: asAmount(map['cardCharge']),
    cardKind: (map['cardKind'] ?? '').toString().trim(),
    cardChargePct: asAmount(map['cardChargePct']),
    partsUsed: map['partsUsed'] is Iterable
        ? [
            for (final e in map['partsUsed'] as Iterable)
              if (e is Map) PartUse.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    warrantyDays: _whole(map['warrantyDays']) ?? 0,
    // An order carrying a status this build has never seen keeps it: the
    // list shows it rather than dropping the row.
    status: _status(_str(map['status'])),
    technician: _str(map['technician']),
    technicianUid: _str(map['technicianUid']),
    assignedAt: normalizeDate(map['assignedAt']),
    assignedBy: _str(map['assignedBy']),
    history: map['history'] is Iterable
        ? [
            for (final e in map['history'] as Iterable)
              if (e is Map) ?RepairEvent.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    checklist: _ticks(map['checklist']),
    receivedAt: normalizeDate(map['receivedAt']),
    expectedCompletionAt: normalizeDate(map['expectedCompletionAt']),
    completedAt: normalizeDate(map['completedAt']),
    createdAt: normalizeDate(map['createdAt']),
    updatedAt: normalizeDate(map['updatedAt']),
    visitId: _str(map['visitId']),
    stockDeviceId: _str(map['stockDeviceId']),
    previousOrderId: _str(map['previousOrderId']),
    statusToken: _str(map['statusToken']),
    payments: map['payments'] is Iterable
        ? [
            for (final e in map['payments'] as Iterable)
              if (e is Map) Collection.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    creditLeft: asAmount(map['creditLeft']),
    discount: asAmount(map['discount']),
    discountReason: _str(map['discountReason']),
    discountBy: _str(map['discountBy']),
    walletUsed: asAmount(map['walletUsed']),
    saleId: _str(map['saleId']),
    saleNumber: _str(map['saleNumber']),
    duePayments: map['duePayments'] is Iterable
        ? [
            for (final e in map['duePayments'] as Iterable)
              if (e is Map) Collection.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
  );

  Map<String, Object?> toMap() => {
    'orderNumber': orderNumber,
    if (visitId.isNotEmpty) 'visitId': visitId,
    if (stockDeviceId.isNotEmpty) 'stockDeviceId': stockDeviceId,
    if (previousOrderId.isNotEmpty) 'previousOrderId': previousOrderId,
    if (statusToken.isNotEmpty) 'statusToken': statusToken,
    if (payments.isNotEmpty) 'payments': [for (final p in payments) p.toMap()],
    if (creditLeft > 0) 'creditLeft': creditLeft,
    if (discount > 0) 'discount': discount,
    if (discountReason.isNotEmpty) 'discountReason': discountReason,
    if (discountBy.isNotEmpty) 'discountBy': discountBy,
    if (walletUsed > 0) 'walletUsed': walletUsed,
    if (saleId.isNotEmpty) 'saleId': saleId,
    if (saleNumber.isNotEmpty) 'saleNumber': saleNumber,
    if (duePayments.isNotEmpty)
      'duePayments': [for (final p in duePayments) p.toMap()],
    // Stored, not read back: what is still owed, so the live list can ask
    // for every job with money owed on it however old it is, as it does for
    // bills.
    kBalanceDue: repairBalanceDue(this),
    'customerId': customerId,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'customerAddress': customerAddress,
    'brand': brand,
    'model': model,
    'imei': imei,
    // All four once there was a check, emptied ones too: an edit merges.
    if (checkupId.isNotEmpty) ...{
      'ram': ram,
      'storage': storage,
      'serial': serial,
      'checkupId': checkupId,
    },
    if (condition.isNotEmpty) 'condition': condition,
    // Written when false too once the question was asked: an edit merges.
    if (condition.isNotEmpty) 'modelNotSure': modelNotSure,
    if (condition.isNotEmpty) 'frontPhoto': frontPhoto,
    if (condition.isNotEmpty) 'backPhoto': backPhoto,
    'lockType': lockType,
    'lockValue': lockValue,
    // Written when false too: an edit that types the code clears it.
    'lockCodeNotGiven': lockCodeNotGiven,
    'imeiNotRead': imeiNotRead,
    'accessories': accessories,
    'photos': photos,
    'complaints': complaints,
    'complaintNotes': complaintNotes,
    'estimatedPrice': estimatedPrice,
    'rawMaterialCost': rawMaterialCost,
    ...rawBuysMap(rawMaterialFrom),
    'outsideLabourCost': outsideLabourCost,
    // Written when false too, so a cost typed later clears it.
    'rawCostNone': rawCostNone,
    'outsideCostNone': outsideCostNone,
    if (outsideLabourBy.isNotEmpty) 'outsideLabourBy': outsideLabourBy,
    if (outsideLabourPayments.isNotEmpty)
      'outsideLabourPayments': [
        for (final p in outsideLabourPayments) p.toMap(),
      ],
    'finalPrice': finalPrice,
    if (priceNote.isNotEmpty) 'priceNote': priceNote,
    'advancePaid': advancePaid,
    'advanceMethod': advanceMethod,
    'pickupPayment': pickupPayment?.toMap(),
    if (pickupParts.isNotEmpty)
      'pickupParts': [for (final p in pickupParts) p.toMap()],
    // Always written, 0 and empty too, so a merged save can clear them.
    'cardCharge': cardCharge,
    'cardKind': cardKind,
    'cardChargePct': cardChargePct,
    kMoneyMonths: moneyMonths,
    'partsUsed': [for (final p in partsUsed) p.toMap()],
    'warrantyDays': warrantyDays,
    'status': status,
    'technician': technician,
    'technicianUid': technicianUid,
    'assignedAt': assignedAt?.toIso8601String(),
    'assignedBy': assignedBy,
    if (history.isNotEmpty) 'history': [for (final e in history) e.toMap()],
    'checklist': checklist,
    'receivedAt': receivedAt?.toIso8601String(),
    'expectedCompletionAt': expectedCompletionAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

String _str(Object? v) => v == null ? '' : v.toString().trim();

/// A whole number, also when it was stored as text ("2", " 30 "), as a
/// bill's line reads it. Read as a number only, a part used twice came back
/// as one and a 30-day warranty as none.
int? _whole(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim());
  return null;
}

/// The stored status in this build's spelling: "completed" or "READY" from
/// another app or an older build is "Completed" / "Ready". Read exactly, a
/// handed-back job stayed open and went overdue. One this build does not
/// know is kept as written.
String _status(String raw) {
  if (raw.isEmpty) return 'Received';
  final key = raw.toLowerCase();
  for (final s in kStatuses) {
    if (s.toLowerCase() == key) return s;
  }
  return raw;
}

List<String> _strings(Object? v) => v is Iterable
    ? [
        for (final e in v)
          if (e != null && e.toString().trim().isNotEmpty) e.toString().trim(),
      ]
    : const [];

Map<String, bool> _ticks(Object? v) {
  if (v is! Map) return const {};
  final out = <String, bool>{};
  v.forEach((key, value) {
    final k = key?.toString();
    if (k != null && k.isNotEmpty) out[k] = value == true;
  });
  return out;
}

/// A phone being taken in that this shop repaired before and that is still
/// under the shop's warranty — matched by IMEI, newest job first. Null when
/// there is none. The intake form shows it, so a warranty claim is noticed
/// at the counter instead of being charged again.
ServiceOrder? warrantyMatch(
  Iterable<ServiceOrder> orders,
  String imei, {
  required DateTime now,
  String? excludeId,
}) {
  final digits = imei.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 14) return null;
  final hits =
      orders
          .where(
            (o) =>
                o.id != excludeId && o.imei == digits && o.underWarrantyAt(now),
          )
          .toList()
        ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
  return hits.isEmpty ? null : hits.first;
}

/// The money a repair brought in, each with its day and method: the advance
/// on the day the phone came in, and what was paid at pickup on the day it
/// went back. What Reports adds to the drawer.
List<Collection> repairPayments(ServiceOrder o) => [
  ...advanceLedger(o),
  // Paid at pickup in two ways: each part under its own method.
  if (o.pickupParts.isNotEmpty)
    ...o.pickupParts
  else if (o.pickupPayment != null && o.pickupPayment!.amount > 0)
    o.pickupPayment!,
  ...o.duePayments,
];

/// The two parts of a hand-over paid partly in cash and partly by UPI:
/// [cash] in cash and the rest of [paidNow] by UPI, both at [at]. Empty when
/// it is not really two parts (no cash, or the cash is all of it), and the
/// payment is then one way as before.
List<Collection> pickupSplitParts({
  required num paidNow,
  required num cash,
  DateTime? at,
}) {
  final c = roundMoney(cash);
  final upi = roundMoney(paidNow - c);
  if (paidNow <= 0 || c <= 0 || upi <= 0) return const [];
  return [
    Collection(amount: c, method: 'Cash', at: at),
    Collection(amount: upi, method: 'UPI', at: at),
  ];
}

/// How a split pickup is kept on [ServiceOrder.pickupPayment]: a real way of
/// paying, never "Split", so refunds go back a way that exists. Its bigger
/// part, as for a split advance.
String pickupKeptMethod(List<Collection> parts, String method) {
  if (parts.isEmpty) return method == 'Split' ? 'Cash' : method;
  final bigger = parts.reduce((a, b) => b.amount > a.amount ? b : a);
  return bigger.method;
}

/// The card charge on [paidNow] taken at hand-over by [method] at [pct] per
/// cent: only when it was paid by card (owner, 2026-12-22).
num handOverCardCharge(String method, num paidNow, num pct) =>
    method == 'Card' ? cardChargeFor(paidNow, pct) : 0;

/// The stored copy of [repairBalanceDue] on a job's document.
const String kBalanceDue = 'balanceDue';

/// What the customer still owes on a job handed back with part unpaid: what
/// was left due at hand-over less what they have paid since. Zero for a job
/// that is still open (its balance is [ServiceOrder.toCollect], asked at
/// hand-over) and for every job handed back in full.
num repairBalanceDue(ServiceOrder o) {
  if (o.creditLeft <= 0) return 0;
  final paid = o.duePayments.fold<num>(0, (t, p) => t + p.amount);
  final left = roundMoney(o.creditLeft - paid);
  return left > 0 ? left : 0;
}

/// What the customer still owes on a job, as the bill must say it.
///
/// Once the phone is handed back, what is owed is what was left on their
/// account at hand-over less what has come in since ([repairBalanceDue]) — the
/// money paid at the counter that day is already out of it. Before hand-over
/// it is the charge less the advance ([ServiceOrder.toCollect]). The repair
/// page and every print use this one number, so they cannot disagree.
num billBalanceDue(ServiceOrder o) =>
    o.closed ? repairBalanceDue(o) : o.toCollect;

/// What the customer paid at the counter when they took the phone back.
num paidAtPickup(ServiceOrder o) {
  final p = o.pickupPayment?.amount ?? 0;
  return p > 0 ? p : 0;
}

/// What the customer has paid since taking the phone, against what was left.
num paidAfterPickup(ServiceOrder o) => roundMoney(
  o.duePayments.fold<num>(0, (t, p) => t + (p.amount > 0 ? p.amount : 0)),
);

/// The job's advance payments as dated entries: [ServiceOrder.payments], or
/// for a job written before them, its advance on the day it came in.
List<Collection> advanceLedger(ServiceOrder o) => o.payments.isNotEmpty
    ? o.payments
    : [
        if (o.advancePaid > 0)
          Collection(
            amount: o.advancePaid,
            method: o.advanceMethod,
            at: o.receivedAt ?? o.createdAt,
          ),
      ];

/// [o]'s ledger with one more entry — a correction, a refund, change.
List<Collection> withPayment(ServiceOrder o, Collection entry) => [
  ...advanceLedger(o),
  if (entry.amount != 0) entry,
];

/// The ledger for a job saved from the form with [advance] by [method]:
/// the first advance taken now, or an edit recorded as the difference, on
/// the day it was made — never by rewriting the earlier entry.
///
/// - Only the way of paying changed (Cash to UPI, the same amount): the
///   money moves. Each other way's part comes off and the whole of it goes
///   on under [method]; card money moved away takes its card charge with it.
/// - Brought down: what went back is a line of its own by [refundMethod]
///   (how it was given back, asked on the form), [method] when none.
List<Collection> advanceAfterEdit(
  ServiceOrder? before,
  num advance,
  String method,
  DateTime now, {
  String cardKind = '',
  num cardChargePct = 0,
  String refundMethod = '',
  String? note,
}) {
  Collection taken(num amount, String note) => Collection.taken(
    amount: amount,
    method: method,
    at: now,
    cardKind: cardKind,
    cardChargePct: cardChargePct,
    note: note,
  );
  if (before == null) return [if (advance > 0) taken(advance, note ?? '')];
  final had = lastAdvanceNote(before);
  final delta = roundMoney(advance - before.advancePaid);
  // Only how it was paid changed: the money follows the new way.
  if (delta == 0) {
    return before.advancePaid > 0 && method != before.advanceMethod
        ? [
            ...advanceLedger(before),
            for (final p in advanceMoved(before, method, now))
              p.amount > 0 ? p.withNote(note ?? had) : p,
          ]
        : _advanceRenoted(before, note);
  }
  // More was taken: the card charge is on the extra only.
  // The note goes with it when it is a new one; the old payment keeps its
  // own.
  if (delta > 0) {
    return withPayment(
      before,
      taken(delta, note == null || note == had ? '' : note),
    );
  }
  final back = refundMethod.isEmpty ? method : refundMethod;
  // Less than was written: its card charge comes off too, at the rate it
  // was taken at; all of it when no advance is left.
  final charged = advanceCardCharge(before);
  final last = advanceLedger(before).where((p) => p.charge > 0).lastOrNull;
  final off = charged <= 0 || last == null
      ? 0
      : advance <= 0
      ? charged
      : back != 'Card'
      ? 0
      : math.min(charged, cardChargeFor(-delta, last.cardChargePct));
  return withPayment(
    before,
    Collection(
      amount: delta,
      method: back,
      at: now,
      charge: -off,
      cardKind: off > 0 ? last!.cardKind : '',
      cardChargePct: off > 0 ? last!.cardChargePct : 0,
    ),
  );
}

/// The payment note on the newest advance of [o] that was taken (not given
/// back): what the form opens with.
String lastAdvanceNote(ServiceOrder o) =>
    advanceLedger(o).where((p) => p.amount > 0).lastOrNull?.note ?? '';

/// [o]'s advance payments with [note] on the newest one taken. Null: as they
/// are.
List<Collection> _advanceRenoted(ServiceOrder o, String? note) {
  final ledger = advanceLedger(o);
  final at = ledger.lastIndexWhere((p) => p.amount > 0);
  if (note == null || at < 0 || ledger[at].note == note) return ledger;
  return [for (final (i, p) in ledger.indexed) i == at ? p.withNote(note) : p];
}

/// The lines that move [o]'s advance to [method] on [at]: each other way's
/// part off, the same total on under [method]. A card part takes its card
/// charge off with it (the card was not used after all). Empty when it is
/// all [method] already.
List<Collection> advanceMoved(ServiceOrder o, String method, DateTime at) {
  final out = _advanceTakenOff(o, at, except: method);
  if (out.isEmpty) return const [];
  final moved = roundMoney(out.fold<num>(0, (t, p) => t - p.amount));
  return [...out, Collection(amount: moved, method: method, at: at)];
}

/// What [o]'s advance holds in each way it was paid, less what went back.
Map<String, num> advanceParts(ServiceOrder o) {
  final parts = <String, num>{};
  for (final p in advanceLedger(o)) {
    parts[p.method] = roundMoney((parts[p.method] ?? 0) + p.amount);
  }
  return {
    for (final e in parts.entries)
      if (e.value > 0) e.key: e.value,
  };
}

/// Each way's part of [o]'s advance as money going out on [at], but for
/// [except]; a card part with its card charge when [withCardCharge].
List<Collection> _advanceTakenOff(
  ServiceOrder o,
  DateTime at, {
  String except = '',
  bool withCardCharge = true,
}) {
  final charges = <String, num>{};
  final lastCharged = <String, Collection>{};
  for (final p in advanceLedger(o)) {
    charges[p.method] = (charges[p.method] ?? 0) + p.charge;
    if (p.charge > 0) lastCharged[p.method] = p;
  }
  final out = <Collection>[];
  for (final MapEntry(key: way, value: part) in advanceParts(o).entries) {
    if (way == except) continue;
    final charge = withCardCharge ? roundMoney(charges[way] ?? 0) : 0;
    final last = lastCharged[way];
    final withIt = charge > 0 && last != null;
    out.add(
      Collection(
        amount: -part,
        method: way,
        at: at,
        charge: withIt ? -charge : 0,
        cardKind: withIt ? last.cardKind : '',
        cardChargePct: withIt ? last.cardChargePct : 0,
      ),
    );
  }
  return out;
}

/// The card charge taken with [o]'s advance, less any that went back.
num advanceCardCharge(ServiceOrder o) =>
    roundMoney(advanceLedger(o).fold<num>(0, (t, p) => t + p.charge));

/// The advance goes back each part the way it was paid: ₹300 in cash and
/// ₹200 by UPI (R-104).
const String kSameWay = 'Same way';

/// The advance of [o] going back to the customer by [method], or each part
/// the way it came in ([kSameWay]): with its card charge when
/// [withCardCharge] (Settings says).
List<Collection> advanceGoesBack(
  ServiceOrder o,
  String method,
  DateTime at, {
  bool withCardCharge = true,
}) {
  if (method != kSameWay) {
    return [_advanceBack(o, method, at, withCardCharge: withCardCharge)];
  }
  final parts = _advanceTakenOff(o, at, withCardCharge: withCardCharge);
  // The parts have to come to the advance: an old record's may not.
  final sum = parts.fold<num>(0, (t, p) => t - p.amount);
  return roundMoney(sum) == roundMoney(o.advancePaid)
      ? parts
      : [_advanceBack(o, o.advanceMethod, at, withCardCharge: withCardCharge)];
}

Collection _advanceBack(
  ServiceOrder o,
  String method,
  DateTime at, {
  bool withCardCharge = true,
}) {
  final charge = withCardCharge ? advanceCardCharge(o) : 0;
  final last = advanceLedger(o).where((p) => p.charge > 0).lastOrNull;
  final back = charge > 0 && last != null;
  return Collection(
    amount: -o.advancePaid,
    method: method,
    at: at,
    charge: back ? -charge : 0,
    cardKind: back ? last.cardKind : '',
    cardChargePct: back ? last.cardChargePct : 0,
  );
}

/// The card charge on everything paid by card for [o] — the advance, the
/// pickup and what was collected since — a line for each card and rate.
List<CardChargeLine> repairCardCharges(ServiceOrder o) => addUpCardCharges([
  for (final p in [...advanceLedger(o), ...o.duePayments])
    (kind: p.cardKind, pct: p.cardChargePct, amount: p.charge),
  (kind: o.cardKind, pct: o.cardChargePct, amount: o.cardCharge),
]);

/// Why one more advance of [amount] cannot be taken on [o], or null when it
/// can: the job is still open (once the phone has gone back, money comes in
/// as a due payment) and the amount is above zero.
String? advanceProblem(ServiceOrder o, num amount) {
  if (o.closed) {
    return 'The phone has gone back: take what is left as a due payment';
  }
  if (amount <= 0) return 'Enter an amount above zero';
  return null;
}

/// [o]'s advance and payments with one more advance of [amount] by [method]
/// taken [at]: added to what was paid in advance, and kept as its own entry
/// in the payments, so Reports counts it on the day it came in.
({num advancePaid, String advanceMethod, List<Collection> payments})
withAdvance(
  ServiceOrder o,
  num amount,
  String method,
  DateTime at, {
  String cardKind = '',
  num cardChargePct = 0,
  String note = '',
}) => (
  advancePaid: roundMoney(o.advancePaid + amount),
  // The first advance says how it was paid; one added to an earlier advance
  // leaves that one's method as it is.
  advanceMethod: o.advancePaid > 0 ? o.advanceMethod : method,
  payments: withPayment(
    o,
    Collection.taken(
      amount: amount,
      method: method,
      at: at,
      cardKind: cardKind,
      cardChargePct: cardChargePct,
      note: note,
    ),
  ),
);

/// How a hand-over divides the balance: what the customer pays now and what
/// is left due on their account. [paidNow] null means the whole balance (the
/// usual hand-over). Throws the message the counter shows when it is not an
/// amount between nothing and the balance.
///
/// [wallet] is the part paid from the customer's wallet: it comes off the
/// balance first, and what is left is split.
({num paidNow, num creditLeft}) handOverSplit(
  ServiceOrder o,
  num? paidNow, {
  num wallet = 0,
}) {
  if (wallet < 0 || wallet > o.toCollect) {
    throw 'What is taken from the wallet has to be between ₹0 and what is '
        'owed';
  }
  final owed = roundMoney(o.toCollect - wallet);
  if (paidNow == null) return (paidNow: owed, creditLeft: 0);
  if (paidNow < 0 || paidNow > owed) {
    throw 'What they pay now has to be between ₹0 and what is owed '
        '(₹${owed.round() == owed ? owed.round() : owed})';
  }
  return (paidNow: paidNow, creditLeft: roundMoney(owed - paidNow));
}

/// Whether handing [o] back with [paidNow] (null: all of it) and [wallet]
/// from the customer's wallet takes money that clears what is owed — which
/// needs internet (the owner's rule, data/offline_write.dart). Only the
/// first hand-over takes money. The repository asks this as it hands the
/// phone back, and the hand-over page asks it before writing anything.
bool handOverClears(ServiceOrder o, num? paidNow, {num wallet = 0}) {
  if (o.completedAt != null) return false;
  final split = handOverSplit(o, paidNow, wallet: wallet);
  return split.paidNow > 0 && split.creditLeft <= 0;
}

/// Why [amount] cannot be collected against [o]'s due balance, or null when
/// it can.
String? dueCollectionProblem(ServiceOrder o, num amount) {
  final owed = repairBalanceDue(o);
  if (owed <= 0) return 'Nothing is owed on this job';
  if (amount <= 0) return 'Enter an amount above zero';
  if (amount > owed) {
    return 'That is more than is owed on this job (₹'
        '${owed.round() == owed ? owed.round() : owed})';
  }
  return null;
}

/// What is said when the outside cost is set below what was already paid.
String outsideCostBelowPaid(num paid) =>
    'Already paid ₹${paid.round() == paid ? paid.round() : paid} to the '
    'outside person: the cost cannot be less than that';

/// Why the outside person on [o] cannot be changed to [newBy], or null when
/// it can (R-106). What was already paid on the job is counted for the
/// person on it, so a new name would take that money with it. A name put on
/// a job that had none, or the same name again, is fine. [newBy] null means
/// the person is not being changed.
String? outsidePersonChangeProblem(ServiceOrder o, String? newBy) {
  if (newBy == null || o.outsideLabourPaid <= 0) return null;
  final now = o.outsideLabourBy.trim();
  if (now.isEmpty || newBy.trim() == now) return null;
  return 'Already paid $now on this job, so the outside person cannot be '
      'changed';
}

/// Why [amount] cannot be paid to the outside person on [o], or null when it
/// can: it has to be above zero and no more than is still owed to them.
String? outsideLabourPaymentProblem(ServiceOrder o, num amount) {
  if (o.outsideLabourCost <= 0) {
    return 'Enter the outside labour cost first';
  }
  return outsidePaymentProblem(o.outsideLabourOwed, amount);
}

/// The same for [owed] over one job or several (Pay all).
String? outsidePaymentProblem(num owed, num amount) {
  if (amount <= 0) return 'Enter an amount above zero';
  if (owed <= 0) return 'Nothing is owed for the outside labour';
  if (amount > owed) {
    return 'That is more than is owed for the outside labour (₹'
        '${owed.round() == owed ? owed.round() : owed})';
  }
  return null;
}

/// What a job's bill charges: the charge set on it, or the estimate until
/// one is. A phone returned unrepaired had no work done, so it is charged
/// only what the shop kept of the advance (set as its charge when it went
/// back), never the estimate — the same figure Reports counts as earned.
num billCharge(ServiceOrder o) => o.status == 'Returned'
    ? (o.finalPrice ?? 0)
    : (o.finalPrice ?? o.estimatedPrice);

/// Handed back at pickup when the advance was more than the charge.
num changeOnHandover(ServiceOrder o) {
  final c = o.advancePaid - (o.finalPrice ?? o.estimatedPrice);
  return c > 0 ? roundMoney(c) : 0;
}

/// What goes back to the customer when [o] is handed back: on a bill that
/// says it ([changeBack], flow review 38), only that, never more than the
/// advance above the charge; otherwise all of [changeOnHandover].
num changeOnBillOrHandover(
  ServiceOrder o, {
  required bool billed,
  num? changeBack,
}) {
  final all = changeOnHandover(o);
  if (!billed || changeBack == null) return all;
  if (changeBack <= 0) return 0;
  return roundMoney(changeBack > all ? all : changeBack);
}

/// What went back to the customer when [o] was handed back. A job handed
/// back on a bill gave back only what its bill did not take (flow review
/// 38): the refund written with the hand-over. Others: the advance above
/// the charge.
num changeGivenBackOf(ServiceOrder o) {
  if (!o.onBill) return changeOnHandover(o);
  final at = o.completedAt;
  if (at == null) return 0;
  final back = o.payments
      .where((p) => p.amount < 0 && p.at != null && p.at == at)
      .fold<num>(0, (t, p) => t - p.amount);
  return roundMoney(back);
}

/// One part taken from stock for a job.
class PartUse {
  const PartUse({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitCost,
    this.at,
  });

  final String productId;
  final String name;
  final int quantity;

  /// The product's cost price when it was used, kept so a later price change
  /// does not rewrite what this job cost.
  final num unitCost;
  final DateTime? at;

  factory PartUse.fromMap(Map<String, Object?> m) => PartUse(
    productId: (m['productId'] ?? '').toString(),
    name: (m['name'] ?? '').toString(),
    quantity: _whole(m['quantity']) ?? 1,
    unitCost: asAmount(m['unitCost']),
    at: normalizeDate(m['at']),
  );

  Map<String, Object?> toMap() => {
    'productId': productId,
    'name': name,
    'quantity': quantity,
    'unitCost': unitCost,
    'at': at?.toIso8601String(),
  };
}

/// Said when the part picked to take off is no longer on the job (taken off
/// on another phone meanwhile): nothing goes back on the shelf (R-110).
const String kPartNotOnJob = 'That part is not on this job any more';

/// Where [part] is in [parts]: matched by what it is and when it was fitted,
/// never by its place in a list another phone may have changed (R-110). -1
/// when it is not there.
int partIndexIn(List<PartUse> parts, PartUse part) => parts.indexWhere(
  (p) =>
      p.productId == part.productId &&
      p.name == part.name &&
      p.quantity == part.quantity &&
      p.at == part.at,
);

/// What repairs brought in on [day] — advances taken that day and balances
/// paid at pickup that day. Home shows it beside the bills, which do not
/// include repair money.
num repairTakingsOn(Iterable<ServiceOrder> orders, DateTime day) {
  num sum = 0;
  for (final o in orders) {
    for (final p in repairPayments(o)) {
      final at = p.at;
      if (at != null &&
          at.year == day.year &&
          at.month == day.month &&
          at.day == day.day) {
        sum += p.withCharge;
      }
    }
    // The card charge came in with the pickup payment, as the cash book
    // counts it (owner, 2026-12-22).
    final at = o.pickupPayment?.at;
    if (o.cardCharge > 0 &&
        at != null &&
        at.year == day.year &&
        at.month == day.month &&
        at.day == day.day) {
      sum += o.cardCharge;
    }
  }
  return sum;
}

/// Every job in [order]'s visit, [order] included, oldest first; just
/// [order] when it came in alone.
List<ServiceOrder> visitOf(ServiceOrder order, Iterable<ServiceOrder> all) {
  if (!order.inVisit) return [order];
  final jobs = [
    for (final o in all)
      if (o.visitId == order.visitId || o.id == order.visitId) o,
  ];
  if (!jobs.any((o) => o.id == order.id)) jobs.add(order);
  jobs.sort(
    (a, b) => (a.createdAt ?? a.receivedAt ?? DateTime(0)).compareTo(
      b.createdAt ?? b.receivedAt ?? DateTime(0),
    ),
  );
  return jobs;
}

/// [edited], made from [opened] in a form or a sheet, saved over the job as
/// it is now ([current]): only what was changed there (form_edit.dart).
///
/// - A closed job stays closed. A status asked for on an open job is taken,
///   except Completed and Returned, which have doors of their own. A job
///   closed while the form was open keeps its charge and estimate (R-105).
/// - The ticks, the history and what is still owed are the job's own.
/// - The advance is money: what the form ADDED to it (or took off) is added
///   to the advance as it is now, with its payment line.
FormEdit repairEdit({
  required ServiceOrder opened,
  required ServiceOrder edited,
  required ServiceOrder current,
}) {
  final before = opened.toMap();
  final after = edited.toMap();
  final edit = formEdit(
    opened: before,
    edited: after,
    current: current.toMap(),
    skip: {
      'orderNumber',
      // Given once and kept: the customer has the link already.
      'statusToken',
      'history',
      'checklist',
      'payments',
      'advancePaid',
      kBalanceDue,
      kMoneyMonths,
      'createdAt',
      'updatedAt',
      if (current.closed || isClosed(edited.status)) 'status',
      // Closed on another phone while the form was open: its charge was
      // settled at the hand-over, so the form's old copy does not re-price
      // it (R-105).
      if (current.closed && !opened.closed) ...{'finalPrice', 'estimatedPrice'},
    },
  );
  // The outside person changed in the form, on a job that already paid the
  // one on it now (R-106).
  if (edit.set.containsKey('outsideLabourBy') ||
      edit.cleared.contains('outsideLabourBy')) {
    final problem = outsidePersonChangeProblem(
      current,
      (edit.set['outsideLabourBy'] ?? '').toString(),
    );
    if (problem != null) throw problem;
  }
  final set = {...edit.set};
  final delta = roundMoney(edited.advancePaid - opened.advancePaid);
  // The lines the form added to the ones it opened with: the difference,
  // or the money moved to another way of paying.
  final had = advanceLedger(opened).length;
  final added = edited.payments.length > had
      ? edited.payments.sublist(had)
      : const <Collection>[];
  // A payment note changed on a line it opened with: the same line, as it
  // is on the job now, takes the new note.
  final renoted = [
    for (final (i, was) in advanceLedger(opened).indexed)
      if (i < edited.payments.length && edited.payments[i].note != was.note)
        edited.payments[i],
  ];
  Collection noted(Collection p) {
    for (final r in renoted) {
      if (r.at == p.at && r.amount == p.amount && r.method == p.method) {
        return p.withNote(r.note);
      }
    }
    return p;
  }

  if (renoted.isNotEmpty) {
    set['payments'] = [
      for (final p in advanceLedger(current)) noted(p).toMap(),
    ];
  }
  if (delta != 0 || added.isNotEmpty) {
    // Closed on another phone since: its money is settled there.
    final problem = current.closed && !opened.closed && delta != 0
        ? advanceProblem(current, delta)
        : null;
    if (problem != null) throw problem;
    // Lines this same form already wrote (a save that was "not confirmed"
    // but went through, then Save again): they carry the form's own time,
    // so they are taken out and written once, and the advance is not
    // counted twice (500 -> 700 became 900).
    // A time the opened job already had is not this form's own.
    final openedTimes = {
      for (final p in advanceLedger(opened))
        if (p.at != null) p.at!.microsecondsSinceEpoch,
    };
    final stamps = {
      for (final p in added)
        if (p.at != null && !openedTimes.contains(p.at!.microsecondsSinceEpoch))
          p.at!.microsecondsSinceEpoch,
    };
    bool mine(Collection p) =>
        p.at != null && stamps.contains(p.at!.microsecondsSinceEpoch);
    final ledger = advanceLedger(current);
    final already = roundMoney(
      ledger.where(mine).fold<num>(0, (t, p) => t + p.amount),
    );
    set['advancePaid'] = roundMoney(current.advancePaid - already + delta);
    set['payments'] = [
      for (final p in ledger.where((p) => !mine(p))) noted(p).toMap(),
      for (final p in added) p.toMap(),
    ];
  }
  return FormEdit(set, edit.cleared);
}

/// [o] as it is once the bill it was handed back on is cancelled: open
/// again and ready to hand back, off the bill, with its advance, charge and
/// costs as they were.
ServiceOrder reopenedFromBill(ServiceOrder o, DateTime at) =>
    ServiceOrder.fromMap(o.id, {
      ...o.toMap(),
      'status': kReadyStatus,
      'completedAt': null,
      'saleId': '',
      'saleNumber': '',
      ...reopenedPriceUpdates(o),
      'updatedAt': at.toIso8601String(),
    });

/// What a cancelled bill takes back off its repair (flow review 17): the
/// discount it put on the job, and the price back to what the line was
/// before it ([ServiceOrder.chargeBeforeDiscount], the price the bill had
/// for it), so the next bill does not start with the old bill's discount.
/// Written empty and 0, because saves merge.
Map<String, Object?> reopenedPriceUpdates(ServiceOrder o) => {
  if (o.finalPrice != null) 'finalPrice': o.chargeBeforeDiscount,
  'discount': 0,
  'discountReason': '',
  'discountBy': '',
};
