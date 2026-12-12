// THE LANGUAGE PICKED WHEN THE SHOP IS MADE GOES WITH THE SHOP (owner:
// "selecting Tamil or Hindi, when I open the app it still works in
// English"). It used to be saved into the stand-in settings that exist
// before a shop does, and was thrown away with them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/language_memory.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/shops/shop.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/shops/create_shop_screen.dart';
import 'package:provider/provider.dart';

class _Shops extends ShopRepository {
  final created = <({String name, String language})>[];

  @override
  Future<ShopResult> createShop({
    required Shop shop,
    required String ownerUid,
    required String ownerEmail,
    String ownerName = '',
    String language = '',
  }) async {
    created.add((name: shop.name, language: language));
    return ShopResult.ok(
      Shop(id: 'new-shop', name: shop.name, ownerUid: ownerUid),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(LanguageMemory.forget);

  testWidgets('Tamil picked on the form is filed with the new shop, and '
      'kept on this phone', (tester) async {
    tester.view.physicalSize = const Size(480, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = AuthState();
    await auth.signInLocally(email: 'owner@shop.com', role: Role.admin);
    final shops = _Shops();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<ShopRepository>.value(value: shops),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CreateShopScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.enterText(find.byKey(const Key('shop-name')), 'Sri Mobiles');
    await tester.ensureVisible(find.byKey(const Key('language-ta')));
    await tester.tap(find.byKey(const Key('language-ta')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.ensureVisible(find.byKey(const Key('shop-create')));
    await tester.tap(find.byKey(const Key('shop-create')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(shops.created, [(name: 'Sri Mobiles', language: 'ta')]);
    expect(LanguageMemory.code, 'ta');
  });
}
