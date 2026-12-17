import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/calculator.dart';

String press(String keys) {
  var e = '';
  for (final k in keys.split('')) {
    e = calcPress(e, k);
  }
  return e;
}

void main() {
  test('items are added up, to the paisa', () {
    expect(calcTotal('120+45+30'), 195);
    expect(calcTotal('10.1+20.2'), 30.3);
    expect(calcTotal('500−120'), 380);
  });

  test('times and divide come before plus and minus', () {
    expect(calcTotal('2×30+15'), 75);
    expect(calcTotal('100+90÷3'), 130);
    expect(calcTotal('7×12.5'), 87.5);
  });

  test('an operator at the end is left out; nothing, or a divide by zero, '
      'gives no total', () {
    expect(calcTotal('120+'), 120);
    expect(calcTotal(''), isNull);
    expect(calcTotal('50÷0'), isNull);
  });

  test('what cannot be right is not taken', () {
    // Nothing before the first number.
    expect(press('+5'), '5');
    // Two operators: the second replaces the first.
    expect(press('5+×2'), '5×2');
    // One point to a number, two decimals.
    expect(press('1.2.34'), '1.23');
    expect(press('.5'), '0.5');
    // A leading zero is replaced.
    expect(press('07'), '7');
    // No more than a money box takes.
    expect(press('123456789'), '12345678');
  });

  test('back takes off one key; the start is the amount already typed', () {
    expect(calcBack('120+4'), '120+');
    expect(calcBack(''), '');
    expect(calcStart(0), '');
    expect(calcStart(250), '250');
    expect(calcStart(99.5), '99.5');
  });
}
