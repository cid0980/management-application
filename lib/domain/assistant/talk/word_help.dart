/// THE WORDS OFFERED WHILE TYPING (owner, 31 December 2026)
///
/// "Type sam and it should suggest Samsung": a few words over the box, as a
/// phone's keyboard has them, but the shop's own: brands, the models of the
/// brand already typed, colours, and the words the assistant knows. A word
/// spelt nearly right gets the right one.
library;

import '../../products/compatible_models.dart';
import '../../settings/shop_settings.dart';
import 'said.dart' show lettersApart;

/// [word] is shown; tapped, the box holds [text].
typedef WordOffer = ({String word, String text});

class WordHelp {
  WordHelp(this.lists, {Iterable<String> phones = const []})
    : _phones = {...phones}.toList();

  final ShopSettings lists;

  /// Phones named in full on the products ("Samsung A15"): the shop's lists
  /// may not have them as models.
  final List<String> _phones;

  static const _starts = [
    'search', 'find', 'available', 'change', 'how many', //
    'battery', 'warranty', 'storage', 'price', 'paid', 'selling price',
    'seller', 'working', 'not working', 'no display',
  ];

  late final List<String> _brands = {
    ...lists.list(OptionKind.brands).values,
    ...kMakeNames.values.where((m) => m.length > 2 && m != 'Black'),
  }.toList();

  late final List<String> _others = [
    ...lists.list(OptionKind.colours).values,
    ..._starts,
  ];

  /// The brand already in [words], as the shop writes it.
  String _brandIn(Iterable<String> words) {
    for (final w in words) {
      final full = kMakeNames[w] ?? w;
      for (final b in _brands) {
        if (b.toLowerCase() == full.toLowerCase()) return b;
      }
    }
    return '';
  }

  late final Map<String, List<String>> _models = {};

  /// Every model of [brand] known here, without the brand in front.
  List<String> _modelsOf(String brand) => _models[brand] ??= {
    // An iPhone is written with and without Apple.
    ...lists.modelsFor(brand == 'iPhone' ? 'Apple' : brand).values,
    for (final p in _phones)
      if (p.toLowerCase().startsWith('${brand.toLowerCase()} '))
        p.substring(brand.length + 1),
  }.toList();

  /// Questions answered in the person's own words or in figures: nothing of
  /// the shop's lists belongs in them.
  static const _own = {
    'imei', 'imei2', 'serial', 'batteryHealth', 'purchasePrice', 'paidNow', //
    'askingPrice', 'sellerPhone', 'sellerAltPhone', 'sellerName',
    'sellerAddress', 'sellerIdProof', 'notes', 'customerPhone',
    'customerName', 'customerAddress', 'estimatedPrice', 'advancePaid',
    'lockValue', 'amount', 'note', 'warranty',
  };

  /// Whether [words] name one of [models] already, by the part with a number.
  static bool _modelIn(List<String> words, List<String> models) =>
      models.any((m) {
        final parts = [
          for (final p in m.toLowerCase().split(' '))
            if (RegExp(r'\d').hasMatch(p)) p,
        ];
        return parts.isNotEmpty && parts.every(words.contains);
      });

  /// [asking]: the box the chat is asking for, and [brand] and [model] as
  /// told already. What was told is not offered again (owner, 31 Dec 2026).
  List<WordOffer> offers(
    String text, {
    int most = 4,
    String asking = '',
    String brand = '',
    String model = '',
  }) {
    if (text.trim().isEmpty || _own.contains(asking)) return const [];
    // "Change the model", "find vivo": names are wanted after all.
    final anew = RegExp(
      r'^(change|find|search|edit|correct)\b',
      caseSensitive: false,
    ).hasMatch(text.trimLeft());
    final brandTold = brand.isNotEmpty && asking != 'brand' && !anew;
    final modelTold = model.isNotEmpty && asking != 'model' && !anew;
    final all = text.split(' ');
    final last = all.last.toLowerCase();
    if (last.isEmpty) return const [];
    final before = all.sublist(0, all.length - 1);
    final out = <WordOffer>[];
    void offer(String word, [int replaces = 1]) {
      final kept = all.sublist(0, all.length - replaces);
      final now = [...kept, word].join(' ');
      if (out.length >= most || now.toLowerCase() == text.toLowerCase()) return;
      if (out.any((o) => o.word.toLowerCase() == word.toLowerCase())) return;
      out.add((word: word, text: '$now '));
    }

    // "samsung galaxy a1": the models that begin so, two words back first.
    final said = [for (final w in before) w.toLowerCase()];
    final typed = _brandIn(said);
    final of = typed.isEmpty ? _brandIn(brand.toLowerCase().split(' ')) : typed;
    final models = of.isEmpty ? const <String>[] : _modelsOf(of);
    final named = modelTold || _modelIn(said, models);
    if (of.isNotEmpty && !named) {
      if (before.length > 1) {
        final two = '${before.last.toLowerCase()} $last';
        for (final m in models) {
          if (m.toLowerCase().startsWith(two)) offer(m, 2);
        }
      }
      for (final m in models) {
        final low = m.toLowerCase();
        if (low.startsWith(last) ||
            low.split(' ').skip(1).any((p) => p.startsWith(last))) {
          offer(m);
        }
      }
    }

    // "sam", "rlm": the lists' own short names.
    final full = kMakeNames[last];
    final brands = brandTold || typed.isNotEmpty ? const <String>[] : _brands;
    if (full != null && full != 'Black' && brands.contains(full)) offer(full);
    if (last.length >= 2) {
      for (final w in [...brands, ..._others]) {
        if (w.toLowerCase().startsWith(last)) offer(w);
      }
    }

    // No brand said yet: a model's own name brings its brand along.
    if (of.isEmpty && last.length >= 2 && RegExp(r'\d').hasMatch(last)) {
      for (final b in _brands) {
        for (final m in _modelsOf(b)) {
          final low = m.toLowerCase();
          if (low.split(' ').any((p) => p.startsWith(last))) offer('$b $m');
        }
      }
    }

    // Nearly right: "samsug", "serch". Never for a number.
    if (out.isEmpty && last.length >= 4 && !RegExp(r'\d').hasMatch(last)) {
      final known = [...brands, ..._others];
      if (!known.any((w) => w.toLowerCase() == last)) {
        final far = last.length >= 7 ? 2 : 1;
        for (final apart in [for (var i = 1; i <= far; i++) i]) {
          for (final w in known) {
            if (lettersApart(last, w.toLowerCase()) == apart) offer(w);
          }
        }
      }
    }
    return out;
  }
}
