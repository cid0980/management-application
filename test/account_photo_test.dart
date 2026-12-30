import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/shops/account_photo.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/ui/widgets/person_photo.dart';

void main() {
  const google = 'https://lh3.googleusercontent.com/a/abc=s96-c';

  test('a Google picture is taken, in a larger copy', () {
    expect(
      accountPhoto(google),
      'https://lh3.googleusercontent.com/a/abc=s256-c',
    );
  });

  test('no other address is', () {
    for (final bad in [
      null,
      '',
      'http://lh3.googleusercontent.com/a/abc',
      'https://evil.example/lh3.googleusercontent.com/a',
      'https://googleusercontent.com.evil.example/a',
    ]) {
      expect(accountPhoto(bad), '', reason: '$bad');
    }
  });

  test('a member keeps it, and an old record opens without one', () {
    final m = ShopMember.fromMap('u', {'name': 'Suresh', 'photoUrl': google});
    expect(m.photo, endsWith('=s256-c'));
    expect(ShopMember.fromMap('u', m.toMap()).photo, m.photo);
    final old = ShopMember.fromMap('u', {'name': 'Suresh'});
    expect(old.photo, '');
    expect(old.toMap().containsKey('photoUrl'), isFalse);
  });

  testWidgets('the letters show when there is no picture, or it cannot load', (
    tester,
  ) async {
    for (final photo in ['', google]) {
      await tester.pumpWidget(
        MaterialApp(
          home: PersonPhoto(photo: photo, size: 48, child: const Text('S')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('S'), findsOneWidget, reason: photo);
    }
  });
}
