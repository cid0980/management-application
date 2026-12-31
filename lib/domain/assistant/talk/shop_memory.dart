/// WHAT THE SHOP'S OWN RECORDS KNOW ABOUT PHONES
///
/// "There is already many data stored in the app that can be useful to the
/// algorithm" (owner, 30 Dec 2026). The lists in Settings say which brands,
/// models, colours and sizes there are; the phones bought and repaired say
/// what each model really comes in, what it cost, and whether this very phone
/// was here before. Read from what is already on the phone; nothing is sent.
library;

import '../../inventory/imei.dart';
import '../../inventory/second_hand_device.dart';
import '../../service/service_order.dart';
import '../../settings/option_set.dart';
import '../../settings/shop_settings.dart';

/// A phone the shop had in its hands before.
class PhoneBefore {
  const PhoneBefore({
    required this.id,
    required this.facts,
    required this.stillHere,
    this.repaired = false,
  });

  final String id;

  /// Brand, model, RAM… by the form's field names; only what was known.
  final Map<String, String> facts;

  /// Bought and not sold: buying it again is a mistake.
  final bool stillHere;

  /// Known from a repair, not from stock.
  final bool repaired;
}

class ShopMemory {
  ShopMemory({
    required this.settings,
    this.stock = const [],
    this.repairs = const [],
  });

  final ShopSettings settings;
  final Iterable<SecondHandDevice> stock;
  final Iterable<ServiceOrder> repairs;

  static String _k(String v) => normalizeOption(v);

  /// The Settings lists, with every model the records hold added under its
  /// brand. A copy: nothing is saved into Settings.
  late final ShopSettings lists = () {
    final models = {
      for (final e in settings.modelsByBrand.entries)
        e.key: [...e.value.values],
    };
    void add(String brand, String model) {
      if (brand.trim().isEmpty || model.trim().isEmpty) return;
      final own = models.putIfAbsent(_k(brand), () => []);
      if (!own.any((m) => _k(m) == _k(model))) own.add(model.trim());
    }

    for (final d in stock) {
      add(d.brand, d.model);
    }
    for (final r in repairs) {
      if (!r.modelNotSure) add(r.brand, r.model);
    }
    return settings.copyWith(
      modelsByBrand: {
        for (final e in models.entries) e.key: OptionSet(e.value),
      },
    );
  }();

  /// The sizes this model came in before, the most seen first. [field] is
  /// `ram` or `rom`; with the other one known, only what went with it.
  List<String> sizesOf(
    String brand,
    String model,
    String field, {
    String ram = '',
    String rom = '',
  }) {
    final seen = <String, int>{};
    for (final d in stock) {
      if (_k(d.brand) != _k(brand) || _k(d.model) != _k(model)) continue;
      if (field == 'rom' && ram.isNotEmpty && _k(d.ram) != _k(ram)) continue;
      if (field == 'ram' && rom.isNotEmpty && _k(d.rom) != _k(rom)) continue;
      final v = field == 'ram' ? d.ram : d.rom;
      if (v.isNotEmpty) seen[v] = (seen[v] ?? 0) + 1;
    }
    // A repair keeps only the RAM.
    if (field == 'ram' && rom.isEmpty) {
      for (final r in repairs) {
        if (r.ram.isEmpty ||
            _k(r.brand) != _k(brand) ||
            _k(r.model) != _k(model)) {
          continue;
        }
        seen[r.ram] = (seen[r.ram] ?? 0) + 1;
      }
    }
    return seen.keys.toList()..sort((a, b) => seen[b]!.compareTo(seen[a]!));
  }

  /// [value] never came with this model though the shop has seen at least
  /// three: more likely a slip than a new version, so it is asked.
  bool oddSize(String brand, String model, String field, String value) {
    var seen = 0;
    for (final d in stock) {
      if (_k(d.brand) != _k(brand) || _k(d.model) != _k(model)) continue;
      final v = field == 'ram' ? d.ram : d.rom;
      if (v.isEmpty) continue;
      if (_k(v) == _k(value)) return false;
      seen++;
    }
    return seen >= 3;
  }

  /// What was paid for this model, from the phones with the same RAM and
  /// storage where there are any, else from all of them.
  ({num low, num high, int count})? paidFor(
    String brand,
    String model, {
    String ram = '',
    String rom = '',
  }) {
    final prices = _same(brand, model, ram, rom, (d) => d.purchasePrice);
    if (prices.isEmpty) return null;
    return (low: prices.first, high: prices.last, count: prices.length);
  }

  /// What this model sold for on average (whole rupees).
  num? soldFor(String brand, String model, {String ram = '', String rom = ''}) {
    final prices = _same(
      brand,
      model,
      ram,
      rom,
      (d) => d.isSold ? d.soldPrice ?? 0 : 0,
    );
    if (prices.isEmpty) return null;
    return (prices.fold<num>(0, (a, b) => a + b) / prices.length).round();
  }

  /// What a repair like this one was charged here before, the middle price:
  /// this model with [issues] first, then this brand.
  num? usualRepair(String brand, String model, List<String> issues) {
    if (issues.isEmpty || brand.isEmpty) return null;
    final want = {for (final i in issues) _k(i)};
    for (final own in [true, false]) {
      if (own && model.isEmpty) continue;
      final prices = [
        for (final r in repairs)
          if (r.estimatedPrice > 0 &&
              _k(r.brand) == _k(brand) &&
              (!own || _k(r.model) == _k(model)) &&
              {for (final c in r.complaints) _k(c)}.containsAll(want) &&
              r.complaints.length == want.length)
            r.estimatedPrice,
      ]..sort();
      if (prices.isNotEmpty) return prices[prices.length ~/ 2];
    }
    return null;
  }

  List<num> _same(
    String brand,
    String model,
    String ram,
    String rom,
    num Function(SecondHandDevice) price,
  ) {
    final all = [
      for (final d in stock)
        if (_k(d.brand) == _k(brand) &&
            _k(d.model) == _k(model) &&
            price(d) > 0)
          d,
    ];
    final own = [
      for (final d in all)
        if (ram.isNotEmpty && _k(d.ram) == _k(ram) && _k(d.rom) == _k(rom)) d,
    ];
    return [for (final d in own.isEmpty ? all : own) price(d)]..sort();
  }

  /// The phone with this IMEI, if it was here before: still in the shop
  /// first, then the newest purchase, then the newest repair.
  PhoneBefore? before(String imei) {
    final key = imeiKey(imei);
    if (key.isEmpty) return null;
    bool same(String other) => other.isNotEmpty && imeiKey(other) == key;
    int newest(DateTime? a, DateTime? b) =>
        (b ?? DateTime(0)).compareTo(a ?? DateTime(0));

    final bought =
        [
          for (final d in stock)
            if (same(d.imei) || same(d.imei2)) d,
        ]..sort((a, b) {
          if (a.isSold != b.isSold) return a.isSold ? 1 : -1;
          return newest(a.purchasedAt, b.purchasedAt);
        });
    if (bought.firstOrNull case final d?) {
      return PhoneBefore(
        id: d.id,
        stillHere: !d.isSold,
        facts: _known({
          'brand': d.brand,
          'model': d.model,
          'ram': d.ram,
          'rom': d.rom,
          'colour': d.colour,
          'serial': d.serial,
        }),
      );
    }
    final mended = [
      for (final r in repairs)
        if (same(r.imei) && !r.modelNotSure) r,
    ]..sort((a, b) => newest(a.createdAt, b.createdAt));
    final r = mended.firstOrNull;
    if (r == null) return null;
    return PhoneBefore(
      id: r.id,
      stillHere: false,
      repaired: true,
      facts: _known({
        'brand': r.brand,
        'model': r.model,
        'ram': r.ram,
        'serial': r.serial,
      }),
    );
  }

  static Map<String, String> _known(Map<String, String> facts) => {
    for (final e in facts.entries)
      if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
  };
}
