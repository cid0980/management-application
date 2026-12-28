// A saved sticker design must not come back as it was because another
// phone, whose copy was old or not loaded yet, changed something else
// (owner, 28 Dec 2026: "the design reset after updating").
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/printing/print_look.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The shop's settings as a phone sees them just after it opened (or was
/// updated): what it last had, still loading; writes go to the real shop.
class _OldCopy extends InMemorySettingsStore {
  _OldCopy(this.real, this.old);
  final InMemorySettingsStore real;
  final ShopSettings old;

  @override
  ShopSettings get settings => old;

  @override
  bool get loading => true;

  @override
  Future<OptionWriteResult> setPrintLooks(Map<String, Object?> looks) =>
      real.setPrintLooks(looks);

  @override
  Future<OptionWriteResult> setPrintLook(String key, Object? value) =>
      real.setPrintLook(key, value);
}

Future<PrintLookStore> _phone(SettingsRepository shop) async {
  SharedPreferences.setMockInitialValues({});
  return PrintLookStore(await SharedPreferences.getInstance())..attach(shop);
}

void main() {
  test(
    'a phone with an old copy changing one thing keeps the sticker the owner '
    'saved on another phone',
    () async {
      final shop = InMemorySettingsStore();
      final before = shop.settings;
      final owner = await _phone(shop);
      final design = StickerLayout.standard(50, 30);
      await owner.saveSticker(design, use: StickerUse.repair, design: 1);
      expect(
        owner.stickerDesign(StickerUse.repair, 1).encode(),
        design.encode(),
      );

      // The shop's other phone, just updated: its copy is from before.
      final other = await _phone(_OldCopy(shop, before));
      await other.choose(PrintDoc.bill, 2);

      final fresh = await _phone(shop);
      expect(
        fresh.stickerDesign(StickerUse.repair, 1).encode(),
        design.encode(),
        reason: 'the saved design stays',
      );
      expect(fresh.chosen(PrintDoc.bill), 2, reason: 'and the change lands');
    },
  );

  test('a design taken back to ready is taken out of the shop', () async {
    final shop = InMemorySettingsStore();
    final owner = await _phone(shop);
    await owner.choose(PrintDoc.bill, 3);
    await owner.choose(PrintDoc.payslip, 1);
    await owner.reset(PrintDoc.bill, 0);
    await owner.choose(PrintDoc.bill, 0);
    final fresh = await _phone(shop);
    expect(fresh.chosen(PrintDoc.bill), 0);
    expect(fresh.chosen(PrintDoc.payslip), 1);
  });
}
