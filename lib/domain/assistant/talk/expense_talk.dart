/// MONEY OUT BY TALKING (owner, 31 December 2026): "tea 60 rupees cash".
library;

import '../../expenses/expense.dart';
import '../../settings/shop_settings.dart';
import 'buy_phone_talk.dart' show kNoPrice;
import 'form_talk.dart';
import 'heard.dart';
import 'said.dart';

class ExpenseTalk extends TalkForm {
  ExpenseTalk({required this.settings, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ShopSettings settings;
  final DateTime Function() _now;

  List<String> get _kinds => [
    for (final k in settings.list(OptionKind.expenseKinds).values)
      if (!kWrittenElsewhereKinds.contains(k.trim())) k,
  ];

  @override
  List<TalkField> fields(Map<String, String> have) => [
    const TalkField('amount', words: ['amount', 'price', 'money', 'cost']),
    TalkField(
      'kind',
      words: const ['kind', 'what for', 'type', 'reason'],
      choices: _kinds,
    ),
    const TalkField(
      'method',
      words: ['method', 'paid by', 'payment method'],
      choices: kExpenseMethods,
    ),
    const TalkField('note', words: ['note', 'notes'], canSkip: true),
  ];

  static const _ways = {'cash': 'Cash', 'upi': 'UPI', 'card': 'Card'};

  /// The shop's own word for it, or nearly.
  String? _kindIn(List<String> words) {
    for (final near in [false, true]) {
      for (final k in _kinds) {
        for (final part in plainWords(k)) {
          if (part.length < 3) continue;
          if (words.any(
            (w) =>
                w == part ||
                near && w.length > 3 && lettersApart(w, part, cap: 1) == 1,
          )) {
            return k;
          }
        }
      }
    }
    return null;
  }

  @override
  List<Heard> read(String text, Map<String, String> have) {
    final words = plainWords(text);
    final amount = words
        .where((w) => RegExp(r'^\d+(\.\d+)?$').hasMatch(w))
        .firstOrNull;
    return [
      if (amount != null) Heard('amount', amount, said: amount),
      if (_kindIn(words) case final kind?) Heard('kind', kind),
      for (final w in words)
        if (_ways[w] case final way?) Heard('method', way),
    ];
  }

  @override
  Heard? answer(String field, String text, Map<String, String> have) {
    if (field == 'note') return Heard(field, text.trim());
    final found = read(text, have).where((h) => h.field == field).firstOrNull;
    if (found != null || field != 'kind') return found;
    // Not on the shop's list: the nearest is "Other", with the words kept.
    final own = text.trim();
    return own.isEmpty || own.split(' ').length > 4
        ? null
        : Heard(field, '${own[0].toUpperCase()}${own.substring(1)}');
  }

  @override
  String problem(String field, String value, Map<String, String> have) =>
      field == 'amount' && (num.tryParse(value) ?? 0) <= 0 ? kNoPrice : '';

  @override
  Map<String, Object?> draft(Map<String, String> have) => {
    for (final f in const ['amount', 'kind', 'method', 'note'])
      f: have[f] ?? '',
    'day': _now().toIso8601String(),
  };
}
