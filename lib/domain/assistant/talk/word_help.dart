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

  List<WordOffer> offers(String text, {int most = 4}) {
    if (text.trim().isEmpty) return const [];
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
    final brand = _brandIn(before.map((w) => w.toLowerCase()));
    if (brand.isNotEmpty) {
      final models = _modelsOf(brand);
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
    if (full != null && full != 'Black') offer(full);
    if (last.length >= 2) {
      for (final w in [..._brands, ..._others]) {
        if (w.toLowerCase().startsWith(last)) offer(w);
      }
    }

    // No brand said yet: a model's own name brings its brand along.
    if (brand.isEmpty && last.length >= 2 && RegExp(r'\d').hasMatch(last)) {
      for (final b in _brands) {
        for (final m in _modelsOf(b)) {
          final low = m.toLowerCase();
          if (low.split(' ').any((p) => p.startsWith(last))) offer('$b $m');
        }
      }
    }

    // Nearly right: "samsug", "serch". Never for a number.
    if (out.isEmpty && last.length >= 4 && !RegExp(r'\d').hasMatch(last)) {
      final known = [..._brands, ..._others];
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
