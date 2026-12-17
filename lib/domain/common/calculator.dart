/// THE CALCULATOR ON A MONEY BOX (owner, 2026-12-17)
///
/// "Tea 120, snacks 45, auto 30": the items are added up here and the total
/// goes into the box. Plus, minus, times and divide, times and divide first,
/// as on any calculator. Kept apart from the screen so the sums are tested.
library;

import 'money.dart';

const kCalcPlus = '+';
const kCalcMinus = '−';
const kCalcTimes = '×';
const kCalcDivide = '÷';
const kCalcOperators = [kCalcPlus, kCalcMinus, kCalcTimes, kCalcDivide];

/// At most this many digits before the point in one number: a money box
/// takes no more (kMaxMoneyDigits).
const _kMaxWhole = 8;

bool _isOperator(String c) => kCalcOperators.contains(c);

/// The number being typed at the end of [expression] ('' after an operator).
String _lastNumber(String expression) {
  var i = expression.length;
  while (i > 0 && !_isOperator(expression[i - 1])) {
    i--;
  }
  return expression.substring(i);
}

/// [expression] with [key] pressed: a digit, the point, or an operator.
/// What cannot be right is not taken: a second point in one number, a third
/// decimal, an operator first, two operators in a row (the second replaces
/// the first).
String calcPress(String expression, String key) {
  if (_isOperator(key)) {
    if (expression.isEmpty) return expression;
    final last = expression[expression.length - 1];
    if (_isOperator(last)) {
      return expression.substring(0, expression.length - 1) + key;
    }
    // "12." becomes "12" before the operator.
    if (last == '.') return expression.substring(0, expression.length - 1) + key;
    return expression + key;
  }
  final number = _lastNumber(expression);
  if (key == '.') {
    if (number.contains('.')) return expression;
    return expression + (number.isEmpty ? '0.' : '.');
  }
  if (!RegExp(r'^\d$').hasMatch(key)) return expression;
  final point = number.indexOf('.');
  if (point >= 0) {
    if (number.length - point - 1 >= 2) return expression;
    return expression + key;
  }
  if (number == '0') {
    return expression.substring(0, expression.length - 1) + key;
  }
  if (number.length >= _kMaxWhole) return expression;
  return expression + key;
}

/// [expression] with its last character taken off.
String calcBack(String expression) => expression.isEmpty
    ? expression
    : expression.substring(0, expression.length - 1);

/// What [expression] comes to, to the paisa. An operator left at the end is
/// left out. Null when there is nothing to add up, or for a divide by zero.
num? calcTotal(String expression) {
  final tokens = <String>[];
  var number = '';
  for (final c in expression.split('')) {
    if (_isOperator(c)) {
      if (number.isEmpty) return null;
      tokens
        ..add(number)
        ..add(c);
      number = '';
    } else {
      number += c;
    }
  }
  if (number.isNotEmpty) {
    tokens.add(number);
  } else if (tokens.isNotEmpty) {
    tokens.removeLast();
  }
  if (tokens.isEmpty) return null;
  // Times and divide first, into terms that are then added.
  final terms = <num>[];
  final signs = <String>[];
  num? term;
  String? pending;
  for (final t in tokens) {
    if (_isOperator(t)) {
      if (t == kCalcPlus || t == kCalcMinus) {
        terms.add(term!);
        signs.add(t);
        term = null;
      } else {
        pending = t;
      }
      continue;
    }
    final value = num.tryParse(t.endsWith('.') ? t.substring(0, t.length - 1) : t);
    if (value == null) return null;
    if (term == null) {
      term = value;
    } else if (pending == kCalcTimes) {
      term = term * value;
    } else {
      if (value == 0) return null;
      term = term / value;
    }
    pending = null;
  }
  terms.add(term!);
  var total = terms.first;
  for (var i = 1; i < terms.length; i++) {
    total = signs[i - 1] == kCalcPlus ? total + terms[i] : total - terms[i];
  }
  return roundMoney(total);
}

/// [amount] as the calculator starts with it: '' for nothing.
String calcStart(num amount) => amount > 0 ? '${roundMoney(amount)}' : '';
