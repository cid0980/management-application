/// WHERE THE SHOP'S LISTS LIVE
///
/// Two rules shape every write in this file.
///
/// **Union-append, never a whole-document write.** Two staff adding a brand in
/// the same minute both succeed. A whole-document write means the second one
/// read the list before the first one's brand was on it, and wrote it back
/// without — so one of the two brands silently vanished, and the person who
/// typed it could not work out why their dropdown was wrong. Every append here
/// touches only the values being added, which is `FieldValue.arrayUnion` once
/// Firestore is wired and is modelled exactly that way in memory.
///
/// **A write here must never fail the thing that caused it.** Adding "Infinix"
/// to a dropdown is not what the customer is standing at the counter for. So
/// [append] returns a result and swallows its own errors, callers do not await
/// it on the save path, and nothing it does can roll a sale back.
///
/// Removals and reorders are different: they are deliberate edits made on the
/// settings page by one admin, with nobody waiting, so they are ordinary
/// writes and they report failure.
library;

import '../domain/shops/shop.dart';
import 'firestore_errors.dart';

import 'package:flutter/foundation.dart';

import '../domain/settings/option_learning.dart';
import '../domain/settings/option_set.dart';
import '../domain/settings/print_details.dart';
import '../domain/settings/rating_reward_rates.dart';
import '../domain/sales/usual_pay.dart' show usualPayFrom;
import '../domain/settings/after_saving.dart';
import '../domain/settings/shop_settings.dart';
import '../domain/settings/usual_prices.dart';
import '../domain/common/money.dart' show roundMoney;

/// What came of an append.
class OptionWriteResult {
  const OptionWriteResult.written(this.added) : error = null;

  const OptionWriteResult.nothingToDo() : added = 0, error = null;

  const OptionWriteResult.failed(this.error) : added = 0;

  final int added;

  /// Null when it went. Never thrown — see the library note.
  final String? error;

  bool get ok => error == null;
  bool get wroteSomething => ok && added > 0;
}

abstract class SettingsRepository extends ChangeNotifier {
  ShopSettings get settings;
  bool get loading;
  String? get error;

  /// True while this phone cannot reach the server. Work still saves — on the
  /// phone — and uploads when the connection is back; the shell says so, so
  /// nobody thinks a bill was lost or keeps re-entering it.
  bool get offline;

  Future<void> load();

  /// Append whatever is new in [additions]. Never throws.
  ///
  /// Callers on a save path do not await this: the record is already saved and
  /// a failed filing is a dropdown that is briefly out of date, not a lost
  /// sale.
  Future<OptionWriteResult> append(OptionAdditions additions);

  /// Decide and append in one call, for a form that has just saved.
  ///
  /// Still two steps underneath — `pendingAdditions` decides, this writes —
  /// because the deciding has to be testable without a repository at all.
  Future<OptionWriteResult> learn(TypedValues typed);

  /// Add one value from the settings page.
  Future<OptionWriteResult> addOption(OptionKind kind, String value);

  /// Add a model under a brand from the settings page.
  Future<OptionWriteResult> addModel(String brand, String model);

  /// Take a value off a list.
  ///
  /// Records already using it are untouched: a brand removed from the list is
  /// still the brand on two hundred handsets, and rewriting those is not a
  /// settings change.
  Future<OptionWriteResult> removeOption(OptionKind kind, String value);

  Future<OptionWriteResult> removeModel(String brand, String model);

  /// Replace the pre-delivery checklist, in order.
  ///
  /// Order matters here in a way it does not for the other lists: it is the
  /// order somebody works through a phone before handing it back.
  Future<OptionWriteResult> setChecklist(List<String> items);

  /// Which test of a scanned checkup ticks this checklist line: the name of a
  /// HandOverTest.
  Future<OptionWriteResult> setChecklistTest(String item, String test);

  /// Replace the ready answers a customer can tap when rating, all of them.
  Future<OptionWriteResult> setRatingChoices(List<String> choices);

  /// Move one checklist item, for the arrows on the settings page.
  Future<OptionWriteResult> moveChecklistItem(String item, int toIndex);

  /// Where the public pages (rating links) are served.
  Future<OptionWriteResult> setPublicWebAddress(String url);

  /// Whether staff see cost prices and profit.
  Future<OptionWriteResult> setStaffSeeCosts(bool value);

  /// The repair warranty given on handed-back jobs, in days (0 = none).
  /// Discount types by who is buying: name to percent.
  Future<OptionWriteResult> setDiscountTypes(Map<String, num> types);

  /// Wallet points: every [every] rupees paid earns [points] points worth
  /// [value] rupees each. [every] 0 turns points off.
  Future<OptionWriteResult> setRewards({
    required num every,
    required num points,
    required num value,
  });

  Future<OptionWriteResult> setRepairWarrantyDays(int days);

  /// The card charge: per cent for debit and credit cards (0 is none, at
  /// most 20), and whether a cancelled bill gives it back.
  Future<OptionWriteResult> setCardCharges({
    required num debitPct,
    required num creditPct,
    required bool refundOnCancel,
  });

  /// The usual way to pay, where every pay box starts: '' (pick each
  /// time), 'Cash', 'UPI', 'Debit' or 'Credit' (usual_pay.dart). Anything
  /// else is saved as ''. Owner only (firestore.rules).
  Future<OptionWriteResult> setUsualPay(String value);

  /// What the app does after a save, one step at a time (after_saving.dart).
  /// Owner only (firestore.rules).
  Future<OptionWriteResult> setAfterSaving(AfterStep step, AfterDo value);

  /// Rating rewards: rupees per star count (index 0 = one star), counted
  /// for ratings answered from now on. Owner only (firestore.rules).
  Future<OptionWriteResult> setRatingRewards(List<int> amounts);

  /// The language this shop works in, as a code. Everyone in the shop sees
  /// the same one, which is why it lives here and not on the device.
  Future<OptionWriteResult> setLanguage(String code);

  /// Save [phone] as [supplier]'s WhatsApp number (empty clears it).
  Future<OptionWriteResult> setSupplierPhone(String supplier, String phone);

  /// Save [phone] as outside labour person [name]'s number (empty clears it).
  Future<OptionWriteResult> setLabourPhone(String name, String phone);

  /// The assistant's short word [short] stands for [full] (empty takes it
  /// away), for the whole shop.
  Future<OptionWriteResult> setChatWord(String short, String full);

  /// The number a customer's Call button rings for [who]: `owner`
  /// (kOwnerCallKey) or a staff member's uid. Empty takes it off.
  Future<OptionWriteResult> setCallPhone(String who, String phone);

  /// Save [note] with [supplier] (empty clears it).
  Future<OptionWriteResult> setSupplierNote(String supplier, String note);

  /// Save [note] with outside labour person [name] (empty clears it).
  Future<OptionWriteResult> setLabourNote(String name, String note);

  /// Keep [price] as what outside labour person [name] usually charges for
  /// [problem] ("Display change", or several joined with "+"). A price of
  /// null or 0 takes it off. Only that one price is written, so two phones
  /// keeping prices for different problems do not undo each other.
  Future<OptionWriteResult> setLabourPrice(
    String name,
    String problem,
    num? price,
  );

  /// What the shop's paper says besides its name: hours, terms, warranty
  /// wording, watermark, footer (see print_details.dart).
  Future<OptionWriteResult> setPrintDetails(PrintDetails details);

  /// The shop's chosen paper designs and the owner's changes to them, for
  /// every member to print with (see [ShopSettings.printLooks]).
  Future<OptionWriteResult> setPrintLooks(Map<String, Object?> looks);

  /// One entry of [ShopSettings.printLooks] ([value] null takes it out),
  /// leaving every other entry as the server has it: a phone whose copy is
  /// old, or not loaded yet, cannot put back what another phone changed
  /// (owner, 28 Dec 2026: a saved sticker design came back as it was).
  Future<OptionWriteResult> setPrintLook(String key, Object? value);

  /// The shop's logo for its paper: a small picture, kept in its own
  /// document so the settings every phone listens to stay small. Null when
  /// there is none or it cannot be read.
  Future<Uint8List?> loadLogo();

  /// Whether the shop has a logo: null when that cannot be read (no
  /// internet), so a checklist never says "add a logo" to a shop that has
  /// one.
  Future<bool?> hasLogo();

  /// Save the logo ([jpeg] null removes it).
  Future<OptionWriteResult> setLogo(Uint8List? jpeg);
}

class InMemorySettingsStore extends ChangeNotifier
    implements SettingsRepository {
  InMemorySettingsStore({ShopSettings? seed})
    : _settings = (seed ?? ShopSettings.initial()).mutableCopy();

  ShopSettings _settings;
  bool _loading = false;
  String? _error;

  /// Set in a test to prove a failed filing does not fail the save that caused
  /// it.
  String? failWith;

  @override
  ShopSettings get settings => _settings;

  @override
  bool get loading => _loading;

  @override
  bool get offline => false;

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
  Future<OptionWriteResult> append(OptionAdditions additions) async {
    if (additions.isEmpty) return const OptionWriteResult.nothingToDo();
    // Swallowed, always. The record this came from is already saved.
    if (failWith != null) return OptionWriteResult.failed(failWith!);

    try {
      var added = 0;
      // Each of these touches only the values being added — the in-memory
      // stand-in for arrayUnion. Nothing reads a whole list and writes it
      // back, which is the mistake that lost one of two brands.
      additions.values.forEach((kind, values) {
        for (final value in values) {
          if (_settings.list(kind).add(value)) added++;
        }
      });
      additions.modelsByBrand.forEach((brandKey, models) {
        for (final model in models) {
          if (_addModelByKey(brandKey, model)) added++;
        }
      });
      for (final item in additions.checklistItems) {
        if (_settings.preDeliveryChecklist.add(item)) added++;
      }

      if (added == 0) return const OptionWriteResult.nothingToDo();
      _touch();
      return OptionWriteResult.written(added);
    } catch (e) {
      return OptionWriteResult.failed('Could not file. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> learn(TypedValues typed) =>
      append(pendingAdditions(_settings, typed));

  @override
  Future<OptionWriteResult> addOption(OptionKind kind, String value) => append(
    OptionAdditions(
      values: {
        kind: _settings.list(kind).additionsFrom([value]),
      },
    ),
  );

  @override
  Future<OptionWriteResult> addModel(String brand, String model) {
    final key = normalizeOption(brand);
    if (key.isEmpty) {
      return Future.value(
        const OptionWriteResult.failed('Pick a brand for this model first'),
      );
    }
    return append(
      OptionAdditions(
        // The brand joins the list too if it is new, so a model can never sit
        // under a brand the dropdown does not offer.
        values: {
          OptionKind.brands: _settings.list(OptionKind.brands).additionsFrom([
            brand,
          ]),
        },
        modelsByBrand: {
          key: _settings.modelsFor(brand).additionsFrom([model]),
        },
      ),
    );
  }

  @override
  Future<OptionWriteResult> removeOption(OptionKind kind, String value) async {
    try {
      if (!_settings.list(kind).remove(value)) {
        return const OptionWriteResult.nothingToDo();
      }
      _touch();
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not remove. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> removeModel(String brand, String model) async {
    try {
      final models = _settings.modelsFor(brand);
      if (models.isEmpty || !models.remove(model)) {
        return const OptionWriteResult.nothingToDo();
      }
      _touch();
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not remove. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setChecklist(List<String> items) async {
    try {
      // The one place a whole list is replaced rather than appended to,
      // because the order IS the value being set and an append cannot express
      // a reorder. It is one admin on the settings page, with nobody waiting.
      _settings = _settings.copyWith(
        preDeliveryChecklist: OptionSet(items),
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      return OptionWriteResult.written(items.length);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the checklist. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setChecklistTest(String item, String test) async {
    _settings = _settings.copyWith(
      checklistTests: {
        ..._settings.checklistTests,
        normalizeOption(item): test,
      },
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setRatingChoices(List<String> choices) async {
    _settings = _settings.copyWith(
      ratingChoices: [...choices],
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return OptionWriteResult.written(choices.length);
  }

  @override
  Future<OptionWriteResult> moveChecklistItem(String item, int toIndex) async {
    try {
      if (!_settings.preDeliveryChecklist.moveTo(item, toIndex)) {
        return const OptionWriteResult.nothingToDo();
      }
      _touch();
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not reorder. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setRepairWarrantyDays(int days) async {
    _settings = _settings.copyWith(
      repairWarrantyDays: days < 0 ? 0 : days,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setDiscountTypes(Map<String, num> types) async {
    _settings = _settings.copyWith(
      discountTypes: Map.of(types),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setRatingRewards(List<int> amounts) async {
    final now = DateTime.now();
    _settings = _settings.copyWith(
      ratingRewards: withRewardAmounts(_settings.ratingRewards, amounts, now),
      updatedAt: now,
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setAfterSaving(
    AfterStep step,
    AfterDo value,
  ) async {
    _settings = _settings.copyWith(
      afterSaving: {..._settings.afterSaving, step: value},
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setUsualPay(String value) async {
    _settings = _settings.copyWith(
      usualPay: usualPayFrom(value),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setCardCharges({
    required num debitPct,
    required num creditPct,
    required bool refundOnCancel,
  }) async {
    _settings = _settings.copyWith(
      cardDebitPct: debitPct.clamp(0, 20),
      cardCreditPct: creditPct.clamp(0, 20),
      cardChargeRefund: refundOnCancel,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setRewards({
    required num every,
    required num points,
    required num value,
  }) async {
    _settings = _settings.copyWith(
      rewardEvery: every < 0 ? 0 : every,
      rewardPoints: points < 0 ? 0 : points,
      pointValue: value < 0 ? 0 : value,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setStaffSeeCosts(bool value) async {
    _settings = _settings.copyWith(
      staffSeeCosts: value,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setPublicWebAddress(String url) async {
    final problem = webAddressProblem(url);
    if (problem != null) return OptionWriteResult.failed(problem);
    _settings = _settings.copyWith(
      publicWebAddress: url.trim(),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setLanguage(String code) async {
    _settings = _settings.copyWith(
      language: code.trim(),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setSupplierPhone(
    String supplier,
    String phone,
  ) async {
    final key = normalizeOption(supplier);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    final phones = {..._settings.supplierPhones};
    if (phone.trim().isEmpty) {
      phones.remove(key);
    } else {
      phones[key] = phone.trim();
    }
    _settings = _settings.copyWith(
      supplierPhones: phones,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setCallPhone(String who, String phone) async {
    if (who.isEmpty) return const OptionWriteResult.written(0);
    final phones = {..._settings.callPhones};
    if (phone.trim().isEmpty) {
      phones.remove(who);
    } else {
      phones[who] = phone.trim();
    }
    _settings = _settings.copyWith(
      callPhones: phones,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setChatWord(String short, String full) async {
    final key = short.trim().toLowerCase();
    if (key.isEmpty) return const OptionWriteResult.written(0);
    final words = {..._settings.chatWords};
    if (full.trim().isEmpty) {
      words.remove(key);
    } else {
      words[key] = full.trim();
    }
    _settings = _settings.copyWith(chatWords: words, updatedAt: DateTime.now());
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setLabourPhone(String name, String phone) async {
    final key = normalizeOption(name);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    final phones = {..._settings.labourPhones};
    if (phone.trim().isEmpty) {
      phones.remove(key);
    } else {
      phones[key] = phone.trim();
    }
    _settings = _settings.copyWith(
      labourPhones: phones,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setSupplierNote(
    String supplier,
    String note,
  ) async {
    final key = normalizeOption(supplier);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    final notes = {..._settings.supplierNotes};
    if (note.trim().isEmpty) {
      notes.remove(key);
    } else {
      notes[key] = note.trim();
    }
    _settings = _settings.copyWith(
      supplierNotes: notes,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setLabourNote(String name, String note) async {
    final key = normalizeOption(name);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    final notes = {..._settings.labourNotes};
    if (note.trim().isEmpty) {
      notes.remove(key);
    } else {
      notes[key] = note.trim();
    }
    _settings = _settings.copyWith(
      labourNotes: notes,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setLabourPrice(
    String name,
    String problem,
    num? price,
  ) async {
    if (failWith != null) return OptionWriteResult.failed(failWith!);
    final who = normalizeOption(name);
    final what = problemKeyOf(problemsTyped(problem));
    if (who.isEmpty || what.isEmpty) return const OptionWriteResult.written(0);
    final all = {
      for (final e in _settings.labourPrices.entries) e.key: {...e.value},
    };
    final theirs = all.putIfAbsent(who, () => {});
    if (price == null || price <= 0) {
      theirs.remove(what);
      if (theirs.isEmpty) all.remove(who);
    } else {
      theirs[what] = UsualPrice(
        problem: problemLabelOf(problemsTyped(problem)),
        price: roundMoney(price),
      );
    }
    _settings = _settings.copyWith(
      labourPrices: all,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setPrintLooks(Map<String, Object?> looks) async {
    if (failWith != null) return OptionWriteResult.failed(failWith!);
    _settings = _settings.copyWith(printLooks: looks);
    _touch();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<OptionWriteResult> setPrintLook(String key, Object? value) async {
    if (failWith != null) return OptionWriteResult.failed(failWith!);
    final next = {..._settings.printLooks};
    if (value == null) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    _settings = _settings.copyWith(printLooks: next);
    _touch();
    return const OptionWriteResult.written(1);
  }

  Uint8List? _logo;

  @override
  Future<OptionWriteResult> setPrintDetails(PrintDetails details) async {
    if (failWith != null) return OptionWriteResult.failed(failWith!);
    _settings = _settings.copyWith(printDetails: details);
    _touch();
    return const OptionWriteResult.written(1);
  }

  @override
  Future<Uint8List?> loadLogo() async => _logo;

  @override
  Future<bool?> hasLogo() async => _logo != null;

  @override
  Future<OptionWriteResult> setLogo(Uint8List? jpeg) async {
    if (failWith != null) return OptionWriteResult.failed(failWith!);
    _logo = jpeg;
    _touch();
    return const OptionWriteResult.written(1);
  }

  bool _addModelByKey(String brandKey, String model) {
    final existing = _settings.modelsByBrand[brandKey];
    // A brand with no models yet needs its entry creating, which is the one
    // case that cannot be an append to something already there.
    if (existing == null) {
      final set = OptionSet.empty();
      if (!set.add(model)) return false;
      _settings = _settings.copyWith(
        modelsByBrand: {..._settings.modelsByBrand, brandKey: set},
      );
      return true;
    }
    return existing.add(model);
  }

  void _touch() {
    _settings = _settings.copyWith(updatedAt: DateTime.now());
    notifyListeners();
  }
}
