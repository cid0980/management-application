/// THE SHOP'S LISTS, OUT OF FIRESTORE
///
/// The same `SettingsRepository` the screens already talk to, backed by the
/// single document `shops/{shopId}/settings/options`. One document rather than
/// a collection, because the shop's vocabulary is one thing that is read
/// whole.
///
/// **Union-append, never a whole-document write.** Two staff adding a brand in
/// the same minute both succeed. A whole-document write means the second one
/// read the list before the first one's brand was on it and wrote it back
/// without — so one of the two brands silently vanished, and the person who
/// typed it could not work out why their dropdown was wrong. Every append here
/// is `FieldValue.arrayUnion` on one field, which the in-memory store models
/// exactly.
///
/// `arrayUnion` matches values exactly, while the shop's lists treat case and
/// space as the same value. So two staff adding `Infinix` and `infinix` in the
/// same minute do both land in the array — and `OptionSet` folds them back
/// into one on read, keeping the first spelling. Both brands surviving as one
/// entry is the outcome that matters; neither person loses their typing.
///
/// **A write here must never fail the thing that caused it.** Adding "Infinix"
/// to a dropdown is not what the customer is standing at the counter for, so
/// [append] returns a result and swallows its own errors.
///
/// **A shop that has never had a settings document gets the defaults.** [load]
/// writes `ShopSettings.initial()` the first time it finds nothing there,
/// which is what gives a shop signed up five minutes ago a usable dropdown on
/// day one. It is written rather than held in memory so the other till sees
/// the same list.
///
/// Removals and reorders are different: deliberate edits made on the settings
/// page by one admin, with nobody waiting, so they are ordinary writes and
/// they report failure.
library;

import '../domain/shops/shop.dart';

import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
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
import 'firestore_errors.dart';
import 'offline_write.dart';
import 'firestore_paths.dart';
import 'settings_repository.dart';

class FirestoreSettingsStore extends ChangeNotifier
    implements SettingsRepository {
  FirestoreSettingsStore({required this.scope});

  /// This shop, and only this shop.
  final ShopScope scope;

  /// The defaults until the document arrives — which is also what a new shop's
  /// document is written with, so the dropdowns do not change under somebody
  /// mid-form.
  ShopSettings _settings = ShopSettings.initial();
  bool _loading = true;
  String? _error;
  bool _listening = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  DocumentReference<Map<String, dynamic>> get _ref => scope.settings;

  @override
  ShopSettings get settings => _settings;

  @override
  bool get loading => _loading;

  bool _offline = false;

  @override
  bool get offline => _offline;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    _loading = true;
    _error = null;
    notifyListeners();

    // With metadata changes, so going offline and coming back are events
    // too: from the cache means the server has not confirmed it.
    _subscription = _ref
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            final offline = snapshot.metadata.isFromCache;
            // For the repositories, which pick the offline way first while
            // it is (offline_write.dart).
            ShopOnline.offline.value = offline;
            if (offline != _offline) {
              _offline = offline;
              notifyListeners();
            }
            final data = snapshot.data();
            if (!snapshot.exists || data == null) {
              // A shop with no settings document yet. See the class note.
              _seedDefaults();
              return;
            }
            _settings = ShopSettings.fromMap(data).mutableCopy();
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            _loading = false;
            _error = describeFirestoreError(e, 'settings');
            notifyListeners();
          },
        );
  }

  @override
  Future<OptionWriteResult> append(OptionAdditions additions) async {
    if (additions.isEmpty) return const OptionWriteResult.nothingToDo();

    try {
      final updates = <String, Object?>{};
      final models = <String, Object?>{};
      var added = 0;

      // Each of these touches only the values being added. Nothing reads a
      // whole list and writes it back, which is the mistake that lost one of
      // two brands.
      additions.values.forEach((kind, values) {
        final fresh = _notAlreadyThere(_settings.list(kind), values);
        if (fresh.isEmpty) return;
        updates[kind.name] = FieldValue.arrayUnion(fresh);
        added += fresh.length;
      });

      additions.modelsByBrand.forEach((brandKey, values) {
        final existing = _settings.modelsByBrand[brandKey];
        final fresh = _notAlreadyThere(existing, values);
        if (fresh.isEmpty) return;
        models[brandKey] = FieldValue.arrayUnion(fresh);
        added += fresh.length;
      });
      if (models.isNotEmpty) updates['modelsByBrand'] = models;

      final checklist = _notAlreadyThere(
        _settings.preDeliveryChecklist,
        additions.checklistItems,
      );
      if (checklist.isNotEmpty) {
        updates['preDeliveryChecklist'] = FieldValue.arrayUnion(checklist);
        added += checklist.length;
      }

      if (added == 0) return const OptionWriteResult.nothingToDo();

      updates['updatedAt'] = DateTime.now().toIso8601String();
      // Merged, so the fields nobody is adding to are not touched at all —
      // and so a shop whose document has somehow gone missing gets one.
      await localWrite(_ref.set(updates, SetOptions(merge: true)));
      return OptionWriteResult.written(added);
    } catch (e) {
      // Swallowed, always. The record this came from is already saved.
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
    // Every spelling of it, because `arrayUnion` matches exactly and two
    // staff may have added `Infinix` and `infinix`. Removing one spelling and
    // leaving the other is a value that comes back on the next read.
    final spellings = _spellingsOf(_settings.list(kind), value);
    if (spellings.isEmpty) return const OptionWriteResult.nothingToDo();

    try {
      await localWrite(
        _ref.set({
          kind.name: FieldValue.arrayRemove(spellings),
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      // Records already using it are untouched: a brand removed from the list
      // is still the brand on two hundred handsets, and rewriting those is not
      // a settings change.
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not remove. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> removeModel(String brand, String model) async {
    final key = normalizeOption(brand);
    final spellings = _spellingsOf(_settings.modelsByBrand[key], model);
    if (key.isEmpty || spellings.isEmpty) {
      return const OptionWriteResult.nothingToDo();
    }

    try {
      await localWrite(
        _ref.set({
          'modelsByBrand': {key: FieldValue.arrayRemove(spellings)},
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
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
      // a reorder. One admin on the settings page, with nobody waiting.
      await localWrite(
        _ref.set({
          'preDeliveryChecklist': OptionSet(items).values,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return OptionWriteResult.written(items.length);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the checklist. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setChecklistTest(String item, String test) async {
    try {
      // This line only: merged into the others.
      await localWrite(
        _ref.set({
          'checklistTests': {normalizeOption(item): test},
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the checklist. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setRatingChoices(List<String> choices) async {
    try {
      // Written whole, like the checklist: an answer taken off has to go.
      await localWrite(
        _ref.set({
          'ratingChoices': choices,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return OptionWriteResult.written(choices.length);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the ready answers. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> moveChecklistItem(String item, int toIndex) async {
    // Worked out on a copy of the list as it stands, then written whole — for
    // the same reason as [setChecklist].
    final reordered = _settings.preDeliveryChecklist.copy();
    if (!reordered.moveTo(item, toIndex)) {
      return const OptionWriteResult.nothingToDo();
    }

    try {
      await localWrite(
        _ref.set({
          'preDeliveryChecklist': reordered.values,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not reorder. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setDiscountTypes(Map<String, num> types) async {
    try {
      // The whole map replaces the old one: a removed type has to go.
      await localWrite(
        _ref.update({
          'discountTypes': Map.of(types),
          'updatedAt': DateTime.now().toIso8601String(),
        }),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setRatingRewards(List<int> amounts) async {
    final now = DateTime.now();
    final history = withRewardAmounts(_settings.ratingRewards, amounts, now);
    if (identical(history, _settings.ratingRewards)) {
      return const OptionWriteResult.nothingToDo();
    }
    try {
      await localWrite(
        _ref.set({
          'ratingRewards': [for (final r in history) r.toMap()],
          'updatedAt': now.toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setAfterSaving(
    AfterStep step,
    AfterDo value,
  ) async {
    try {
      // Only this step: a merge keeps the others.
      await localWrite(
        _ref.set({
          'afterSaving': {step.name: value.name},
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setUsualPay(String value) async {
    try {
      await localWrite(
        _ref.set({
          'usualPay': usualPayFrom(value),
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setCardCharges({
    required num debitPct,
    required num creditPct,
    required bool refundOnCancel,
  }) async {
    try {
      await localWrite(
        _ref.set({
          'cardDebitPct': debitPct.clamp(0, 20),
          'cardCreditPct': creditPct.clamp(0, 20),
          'cardChargeRefund': refundOnCancel,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setRewards({
    required num every,
    required num points,
    required num value,
  }) async {
    try {
      await localWrite(
        _ref.set({
          'rewardEvery': every < 0 ? 0 : every,
          'rewardPoints': points < 0 ? 0 : points,
          'pointValue': value < 0 ? 0 : value,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setRepairWarrantyDays(int days) async {
    try {
      await localWrite(
        _ref.set({
          'repairWarrantyDays': days < 0 ? 0 : days,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setStaffSeeCosts(bool value) async {
    try {
      await localWrite(
        _ref.set({
          'staffSeeCosts': value,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setPublicWebAddress(String url) async {
    final problem = webAddressProblem(url);
    if (problem != null) return OptionWriteResult.failed(problem);
    try {
      await localWrite(
        _ref.set({
          'publicWebAddress': url.trim(),
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the address. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setLanguage(String code) async {
    try {
      // One field, merged: changing the language must not touch the shop's
      // lists, and the other till picks it up through the same snapshot
      // listener everything else uses.
      await localWrite(
        _ref.set({
          'language': code.trim(),
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the language. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setSupplierPhone(
    String supplier,
    String phone,
  ) async {
    final key = normalizeOption(supplier);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    try {
      // The one key, merged: a number saved on one phone must not undo a
      // number another phone saved a second ago for a different supplier.
      await localWrite(
        _ref.set({
          'supplierPhones': {
            key: phone.trim().isEmpty ? FieldValue.delete() : phone.trim(),
          },
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the number. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setCallPhone(String who, String phone) async {
    if (who.isEmpty) return const OptionWriteResult.written(0);
    try {
      // The one key, merged, as for a supplier's number.
      await localWrite(
        _ref.set({
          'callPhones': {
            who: phone.trim().isEmpty ? FieldValue.delete() : phone.trim(),
          },
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the number. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setChatWord(String short, String full) async {
    final key = short.trim().toLowerCase();
    if (key.isEmpty) return const OptionWriteResult.written(0);
    try {
      // The one key, merged, as for a supplier's number.
      await localWrite(
        _ref.set({
          'chatWords': {
            key: full.trim().isEmpty ? FieldValue.delete() : full.trim(),
          },
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the word. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setLabourPhone(String name, String phone) async {
    final key = normalizeOption(name);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    try {
      // The one key, merged, as for a supplier's number.
      await localWrite(
        _ref.set({
          'labourPhones': {
            key: phone.trim().isEmpty ? FieldValue.delete() : phone.trim(),
          },
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the number. ${plainError(e)}',
      );
    }
  }

  /// One name's note under [field], merged as for a number.
  Future<OptionWriteResult> _setNote(
    String field,
    String name,
    String note,
  ) async {
    final key = normalizeOption(name);
    if (key.isEmpty) return const OptionWriteResult.written(0);
    try {
      await localWrite(
        _ref.set({
          field: {key: note.trim().isEmpty ? FieldValue.delete() : note.trim()},
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the note. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setSupplierNote(String supplier, String note) =>
      _setNote('supplierNotes', supplier, note);

  @override
  Future<OptionWriteResult> setLabourNote(String name, String note) =>
      _setNote('labourNotes', name, note);

  @override
  Future<OptionWriteResult> setLabourPrice(
    String name,
    String problem,
    num? price,
  ) async {
    final who = normalizeOption(name);
    final what = problemKeyOf(problemsTyped(problem));
    if (who.isEmpty || what.isEmpty) return const OptionWriteResult.written(0);
    try {
      // Only this person's one problem, merged: a price kept on another
      // phone for another problem stays.
      await localWrite(
        _ref.set({
          'labourPrices': {
            who: {
              what: price == null || price <= 0
                  ? FieldValue.delete()
                  : UsualPrice(
                      problem: problemLabelOf(problemsTyped(problem)),
                      price: roundMoney(price),
                    ).toMap(),
            },
          },
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the price. ${plainError(e)}',
      );
    }
  }

  @override
  Future<OptionWriteResult> setPrintDetails(PrintDetails details) async {
    try {
      // mergeFields replaces the whole `printDetails` field: a list taken
      // back to "standard" (left out of the map) must not survive from an
      // earlier save, which an ordinary merge would keep.
      await localWrite(
        _ref.set({
          'printDetails': details.toMap(),
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(mergeFields: ['printDetails', 'updatedAt'])),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setPrintLooks(Map<String, Object?> looks) async {
    try {
      // The whole field is replaced, so a design taken back to "ready"
      // (left out of the map) does not survive from an earlier save.
      await localWrite(
        _ref.set({
          'printLooks': looks,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(mergeFields: ['printLooks', 'updatedAt'])),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  @override
  Future<OptionWriteResult> setPrintLook(String key, Object? value) async {
    try {
      // Only this entry: the rest of printLooks stays as the server has it,
      // so a phone with an old copy cannot undo another phone's design.
      await localWrite(
        _ref.set({
          'printLooks': {key: value ?? FieldValue.delete()},
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true)),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed('Could not save. ${plainError(e)}');
    }
  }

  /// The logo lives in its own document (`settings/printLogo`), so the
  /// settings every phone listens to do not carry a picture.
  DocumentReference<Map<String, dynamic>> get _logoRef =>
      scope.doc(kSettings, 'printLogo');

  @override
  Future<Uint8List?> loadLogo() async {
    try {
      final snap = await _logoRef.get();
      final data = snap.data()?['logoData'];
      if (data is! String || data.isEmpty) return null;
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool?> hasLogo() async {
    try {
      final data = (await _logoRef.get()).data()?['logoData'];
      return data is String && data.isNotEmpty;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<OptionWriteResult> setLogo(Uint8List? jpeg) async {
    try {
      await localWrite(
        _logoRef.set({
          'logoData': jpeg == null ? '' : base64Encode(jpeg),
          'updatedAt': DateTime.now().toIso8601String(),
        }),
      );
      return const OptionWriteResult.written(1);
    } catch (e) {
      return OptionWriteResult.failed(
        'Could not save the logo. ${plainError(e)}',
      );
    }
  }

  /// The defaults, written once, for a shop that has no settings document.
  ///
  /// `set` without merge, and only when nothing is there: a failure here is
  /// not fatal — the in-memory copy already holds the same defaults, so the
  /// dropdowns work and the next write will create the document.
  Future<void> _seedDefaults() async {
    _settings = ShopSettings.initial().mutableCopy();
    _loading = false;
    _error = null;
    notifyListeners();
    try {
      await localWrite(_ref.set(_settings.toMap()));
    } catch (_) {
      // Left alone deliberately. See above.
    }
  }

  /// The values from [candidates] this device does not already have.
  ///
  /// Only the count depends on this — `arrayUnion` is what makes a concurrent
  /// add safe, whatever this device knew.
  List<String> _notAlreadyThere(OptionSet? set, Iterable<String> candidates) {
    final fresh = <String>[];
    for (final value in candidates) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) continue;
      if (set != null && set.contains(trimmed)) continue;
      if (fresh.any((v) => normalizeOption(v) == normalizeOption(trimmed))) {
        continue;
      }
      fresh.add(trimmed);
    }
    return fresh;
  }

  /// Every stored spelling of [value], ignoring case and space.
  List<String> _spellingsOf(OptionSet? set, String value) {
    final key = normalizeOption(value);
    if (set == null || key.isEmpty) return const [];
    return [
      for (final stored in set.values)
        if (normalizeOption(stored) == key) stored,
    ];
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
