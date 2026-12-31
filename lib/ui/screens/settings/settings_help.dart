import '../../../l10n/app_localizations.dart';
import 'settings_screen.dart' show SettingsPage;

/// What a page inside Settings is for: one short line under its name, and
/// the fuller words (with the example) behind the question mark at the top.
/// It was a big green box on every page (owner, 2026-12-23: no long
/// paragraphs on a page). Null for a page that is not one of these.
({String line, String more})? settingsIntroFor(
  AppLocalizations l10n,
  String location,
) {
  const root = '/admin/settings/';
  if (!location.startsWith(root)) return null;
  final rest = location.substring(root.length);
  String all(List<String> parts) => parts.join('\n\n');
  if (rest.startsWith('models/')) {
    return (line: l10n.modelsOfferedHint, more: l10n.listsGrowExplainer);
  }
  if (rest == 'group/lists') {
    return (line: l10n.setGroupLists, more: l10n.listsGrowExplainer);
  }
  final page = SettingsPage.fromName(rest);
  if (page == null) return null;
  ({String line, String more}) list(String hint) =>
      (line: hint, more: all([hint, l10n.listsGrowExplainer]));
  return switch (page) {
    SettingsPage.shop => (
      line: l10n.shopDetailsHint,
      more: all([l10n.shopDetailsHint, l10n.shopDetailsExtra]),
    ),
    SettingsPage.language => (
      line: l10n.lineSetLanguage,
      more: l10n.languageHint,
    ),
    SettingsPage.brands => list(l10n.hintBrands),
    SettingsPage.memory => list(l10n.hintRam),
    SettingsPage.colours => list(l10n.hintColours),
    SettingsPage.accessories => list(l10n.hintAccessories),
    SettingsPage.categories => list(l10n.hintCategories),
    SettingsPage.suppliers => list(l10n.hintSuppliers),
    SettingsPage.problems => list(l10n.hintComplaintTypes),
    SettingsPage.expenses => list(l10n.hintExpenseKinds),
    SettingsPage.outsideLabour => list(l10n.hintOutsideLabour),
    SettingsPage.checklist => (
      line: l10n.lineSetChecklist,
      more: all([l10n.checklistHint, l10n.checklistExample, l10n.ckSetHint]),
    ),
    SettingsPage.warranty => (
      line: l10n.repairWarrantyHint,
      more: all([l10n.repairWarrantyHint, l10n.repairWarrantyExample]),
    ),
    SettingsPage.discounts => (
      line: l10n.setDiscountsHint,
      more: all([l10n.setDiscountsHint, l10n.setDiscountsExample]),
    ),
    SettingsPage.rewards => (
      line: l10n.lineSetRewards,
      more: l10n.setRewardsHint,
    ),
    SettingsPage.cardCharge => (
      line: l10n.lineSetCardCharge,
      more: all([l10n.setCardChargeHint, l10n.setCardChargeExample]),
    ),
    SettingsPage.usualPay => (
      line: l10n.lineSetUsualPay,
      more: all([l10n.lineSetUsualPay, l10n.usualPayNote, l10n.usualPayMore]),
    ),
    SettingsPage.ratingRewards => (
      line: l10n.lineSetRatingRewards,
      more: all([
        l10n.setRatingRewardsHint,
        l10n.setRatingRewardsExtra,
        l10n.setRatingRewardsExample,
      ]),
    ),
    SettingsPage.reminders => (
      line: l10n.lineSetReminders,
      more: l10n.remindersHelp,
    ),
    SettingsPage.afterSaving => (line: l10n.afterLine, more: l10n.afterHelp),
    SettingsPage.voice => (line: l10n.voiceLine, more: l10n.voiceHelp),
    SettingsPage.chat => (line: l10n.chatSetLine, more: l10n.chatSetHelp),
    SettingsPage.printer => (line: l10n.lineSetPrinter, more: l10n.lpHint),
    SettingsPage.papers => (
      line: l10n.setPapersSub,
      more: all([
        l10n.setPapersSubLong,
        l10n.pprListHint,
        l10n.printEnglishNote,
        l10n.designThisPhone,
      ]),
    ),
    SettingsPage.web => (
      line: l10n.lineSetWeb,
      more: l10n.publicWebAddressHint,
    ),
    SettingsPage.callNumbers => (
      line: l10n.lineSetCallNumbers,
      more: l10n.callNumbersHelp,
    ),
    SettingsPage.ratingAnswers => (
      line: l10n.lineSetAnswers,
      more: l10n.setRatingAnswersHelp,
    ),
    // Pages with their own cards and words.
    SettingsPage.printing ||
    SettingsPage.labelDesign ||
    SettingsPage.attendance => null,
  };
}
