import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

void main() {
  testWidgets('parts of a details page that draw nothing leave no gap', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetailList(
            gap: 8,
            children: [
              SizedBox(key: Key('a'), height: 50, child: Text('a')),
              KeyedSubtree(child: SizedBox.shrink()),
              KeyedSubtree(child: SizedBox.shrink()),
              KeyedSubtree(child: SizedBox.shrink()),
              SizedBox(key: Key('b'), height: 50, child: Text('b')),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      t.getTopLeft(find.byKey(const Key('b'))).dy -
          t.getBottomLeft(find.byKey(const Key('a'))).dy,
      8,
    );
  });
}
