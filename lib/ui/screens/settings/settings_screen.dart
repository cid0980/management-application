import '../../widgets/contact_person_form.dart';
import '../../widgets/shop_sound.dart';
import '../../widgets/typed_count.dart';
import '../../widgets/busy_button.dart';
import '../../../data/firestore_errors.dart';

import '../../widgets/big_box.dart';
import '../../widgets/page_top.dart';
import '../../widgets/search_box.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';
import '../../theme/form_look.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../../domain/settings/similar_options.dart';
import '../../widgets/new_option.dart';

import '../../../data/attendance/attendance_repository.dart';
import '../attendance/attendance_settings.dart';

import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart';

import 'package:provider/provider.dart';

import '../../widgets/next_when_full.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/empty_state.dart';
import '../../theme/app_theme.dart';

import 'package:go_router/go_router.dart';

import '../../../app/auth_state.dart';
import '../dashboard/setup_card.dart' show SetupPrefs;
import '../../../data/settings_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/shops/shop.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/checkup/checkup_code.dart';
import '../../../domain/service/checklist.dart';
import '../../widgets/checkup_scan.dart' show handOverTestLabel;
import '../../../domain/settings/option_set.dart';
import '../../../domain/settings/languages.dart';
import '../../../domain/sales/card_charge.dart' show pctText;
import '../../../domain/sales/usual_pay.dart' show kUsualPays;
import '../../../domain/settings/rating_reward_rates.dart'
    show kMaxRatingReward;
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/language_picker.dart';
import '../../widgets/print_errors.dart';
import '../../widgets/printer_picker.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/print_server.dart';
import '../../../data/printing/label_printer_prefs.dart';
import '../../../domain/printing/sticker_commands.dart';
import '../../../domain/printing/tspl.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/value_labels.dart' show shopValue;
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/loading.dart';
import '../../tour/app_tour.dart';
import 'after_saving_settings.dart';
import 'print_designs.dart';
import 'sticker_kinds.dart';
import 'paper_kinds.dart';
import 'call_numbers_section.dart';
import 'rating_answers_section.dart';
import '../../../data/reminders/reminder_prefs.dart';
import '../../../data/reminders/phone_reminders.dart';
import '../../../data/reminders/voice.dart';
import 'voice_settings.dart';
import '../../../data/push/push_messaging.dart';
import '../../widgets/field_help.dart';
import '../../widgets/total_box.dart';
import 'settings_rows.dart';
import '../../shell/plus_room.dart';
import '../../shell/app_update_watch.dart';
import '../../../data/app_update.dart';
import '../../widgets/page_buttons.dart';

/// THE SHOP'S OWN VOCABULARY
///
/// Admin only. Every list the forms offer, plus the pre-delivery checklist and
/// the print server address.
///
/// The thing this page has to make obvious is that **these lists grow by
/// themselves**. Staff do not come here to add a brand — they type it into the
/// intake form and it lands here. This page is for tidying up: removing a
/// supplier the shop stopped using, fixing a spelling that got in, putting the
/// checklist in the right order.
///
/// So every section says what the list is for and where its values come from,
/// and removing something says plainly that records already using it are
/// untouched.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.group});

  /// Null: the menu, a tile for each group. Else that group's own rows.
  final SettingsGroup? group;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

/// The words a row of the menu says (its title and the line under it), for
/// the search box.
String _rowWords(Widget row) => switch (row) {
  SettingsRow(:final words) => words,
  HelpSwitchRow(:final title, :final help) => '$title $help',
  _ => '',
};

class _SettingsScreenState extends State<SettingsScreen> {
  String _query = '';

  /// The "Check for update" row says how the update stands as it goes.
  final _updater = AppUpdater.instance;

  @override
  void initState() {
    super.initState();
    _updater.addListener(_updated);
  }

  @override
  void dispose() {
    _updater.removeListener(_updated);
    super.dispose();
  }

  void _updated() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SettingsRepository>();
    final settings = repo.settings;
    final l10n = context.l10n;

    if (repo.error != null) {
      return ErrorState(
        title: l10n.settingsCouldNotLoad,
        detail: repo.error!,
        onRetry: repo.load,
      );
    }

    LabelPrinterPrefs? printer;
    try {
      printer = context.watch<LabelPrinterPrefs>();
    } on ProviderNotFoundException {
      printer = null;
    }
    ReminderPrefs? reminders;
    try {
      reminders = context.watch<ReminderPrefs>();
    } on ProviderNotFoundException {
      reminders = null;
    }
    VoicePrefs? voice;
    try {
      voice = context.watch<VoicePrefs>();
    } on ProviderNotFoundException {
      voice = null;
    }
    final brands = settings.list(OptionKind.brands).length;
    int count(OptionKind k) => settings.list(k).length;
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final language = resolveLanguage(
      stored: settings.language,
      device: device.languageCode,
    );

    final q = _query.trim().toLowerCase();
    String shopName = '';
    try {
      shopName = context.watch<AuthState>().shopName ?? '';
    } on ProviderNotFoundException {
      shopName = '';
    }

    Widget item(
      SettingsPage page,
      IconData icon,
      String title, {
      String? sub,
      String? value,
      bool off = false,
    }) => SettingsRow(
      key: Key('settings-${page.name}'),
      icon: icon,
      title: title,
      subtitle: sub,
      value: off ? l10n.gstOff : value,
      off: off,
      mark: q,
      // Over its group's page, so Back returns to the group.
      onTap: () => widget.group == null
          ? context.go('/admin/settings/${page.name}')
          : context.push('/admin/settings/${page.name}'),
    );

    final attendance = _attendanceNow(context);
    final groups = <_Group>[
      _Group(
        SettingsGroup.money,
        cards: const [1, 3, 1],
        title: l10n.setGroupMoney,
        icon: SolarIconsBold.walletMoney,
        now: usualPayName(context, settings.usualPay),
        children: [
          // First (owner, 2026-12-29): where every pay box starts.
          item(
            SettingsPage.usualPay,
            SolarIconsOutline.walletMoney,
            l10n.usualPayTitle,
            sub: usualPayName(context, settings.usualPay),
          ),
          item(
            SettingsPage.discounts,
            SolarIconsOutline.sale,
            l10n.setDiscounts,
            sub: settings.discountTypes.isEmpty
                ? l10n.setDiscountsNone
                : settings.discountTypes.entries
                      .map((e) => '${e.key} ${e.value}%')
                      .join(', '),
          ),
          item(
            SettingsPage.rewards,
            SolarIconsOutline.wallet,
            l10n.setRewards,
            off: settings.rewardEvery <= 0,
            sub: settings.rewardEvery <= 0
                ? null
                : l10n.setRewardsRule(
                    formatIndianNumber(settings.rewardEvery),
                    '${settings.rewardPoints}',
                    formatIndianNumber(settings.pointValue),
                  ),
          ),
          item(
            SettingsPage.cardCharge,
            SolarIconsOutline.card,
            l10n.setCardCharge,
            off: !settings.chargesForCards,
            sub: settings.chargesForCards
                ? l10n.setCardChargeRule(
                    pctText(settings.cardDebitPct),
                    pctText(settings.cardCreditPct),
                  )
                : null,
          ),
          item(
            SettingsPage.ratingRewards,
            SolarIconsOutline.star,
            l10n.ratingRewardsTitle,
            off: !settings.rewardsRatings,
            sub: settings.rewardsRatings
                ? ratingRewardsSummary(l10n, settings.ratingRewardAmounts)
                : null,
          ),
        ],
      ),
      _Group(
        SettingsGroup.lists,
        cards: const [3, 3, 2],
        title: l10n.setTileLists,
        icon: SolarIconsBold.layersMinimalistic,
        now: l10n.setTileListsN(
          '${SettingsPage.values.where((p) => p.group == SettingsGroup.lists).length}',
        ),
        children: [
          item(
            SettingsPage.brands,
            SolarIconsOutline.smartphone,
            l10n.setBrandsModels,
            sub: l10n.setBrandsModelsCount(brands, settings.modelCount),
          ),
          item(
            SettingsPage.memory,
            SolarIconsOutline.cpu,
            l10n.setMemory,
            sub: l10n.setMemoryCount(
              count(OptionKind.ram),
              count(OptionKind.rom),
            ),
          ),
          for (final (kind, icon) in const [
            (OptionKind.colours, SolarIconsOutline.palette),
            (OptionKind.accessories, SolarIconsOutline.plugCircle),
            (OptionKind.categories, SolarIconsOutline.widget),
            (OptionKind.suppliers, SolarIconsOutline.delivery),
            (OptionKind.expenseKinds, SolarIconsOutline.banknote),
            (OptionKind.outsideLabour, SolarIconsOutline.handShake),
          ])
            item(
              SettingsPage.forKind(kind)!,
              icon,
              optionKindLabel(context, kind),
              value: '${count(kind)}',
            ),
        ],
      ),
      _Group(
        SettingsGroup.repairs,
        cards: const [2, 1],
        title: l10n.setGroupRepairs,
        icon: SolarIconsBold.sledgehammer,
        now: l10n.setTileWarranty(
          settings.repairWarrantyDays == 0
              ? l10n.warrantyNone
              : l10n.warrantyDaysN(settings.repairWarrantyDays),
        ),
        children: [
          item(
            SettingsPage.problems,
            SolarIconsOutline.dangerTriangle,
            optionKindLabel(context, OptionKind.complaintTypes),
            value: '${count(OptionKind.complaintTypes)}',
          ),
          item(
            SettingsPage.checklist,
            SolarIconsOutline.checklist,
            l10n.preDeliveryChecklist,
            value: '${settings.preDeliveryChecklist.length}',
          ),
          item(
            SettingsPage.warranty,
            SolarIconsOutline.verifiedCheck,
            l10n.repairWarranty,
            value: settings.repairWarrantyDays == 0
                ? l10n.warrantyNone
                : l10n.warrantyDaysN(settings.repairWarrantyDays),
          ),
        ],
      ),
      _Group(
        SettingsGroup.printing,
        cards: const [3, 1],
        title: l10n.setGroupPrinting,
        icon: SolarIconsBold.printer,
        now: printer != null && printer.usesBluetooth
            ? printer.name
            : l10n.lpNone,
        children: [
          item(
            SettingsPage.printing,
            SolarIconsOutline.billList,
            l10n.setPrintDetails,
            sub: l10n.printDetailsSub,
          ),
          item(
            SettingsPage.papers,
            SolarIconsOutline.documentText,
            l10n.setPapers,
            sub: l10n.setPapersSub,
          ),
          item(
            SettingsPage.labelDesign,
            SolarIconsOutline.tag,
            l10n.setLabelDesign,
            sub: l10n.setLabelDesignSub,
          ),
          item(
            SettingsPage.printer,
            SolarIconsOutline.printer,
            l10n.labelPrinter,
            value: printer != null && printer.usesBluetooth
                ? printer.name
                : null,
            sub: printer != null && !printer.usesBluetooth ? l10n.lpNone : null,
          ),
        ],
      ),
      if (_hasAttendance(context))
        _Group(
          SettingsGroup.attendance,
          title: l10n.navAttendance,
          icon: SolarIconsBold.userCheckRounded,
          now: attendance,
          children: [
            // "Staff can see cost and profit" moved to the role switches on
            // the Staff page, with the rest of who can do what (owner,
            // 2026-12-28): its value is Staff's start value there.
            // Always here: on by default, the owner switches it off or on
            // on its own page (owner's choice, 1 Dec).
            if (_hasAttendance(context))
              item(
                SettingsPage.attendance,
                SolarIconsOutline.userCheckRounded,
                l10n.navAttendance,
              ),
          ],
        ),
      _Group(
        SettingsGroup.reminders,
        cards: const [1, 1],
        title: l10n.setGroupReminders,
        icon: SolarIconsBold.bellBing,
        now: reminders == null
            ? null
            : reminders.on
            ? MaterialLocalizations.of(context).formatTimeOfDay(
                TimeOfDay(hour: reminders.hour, minute: reminders.minute),
              )
            : l10n.gstOff,
        children: [
          item(
            SettingsPage.reminders,
            SolarIconsOutline.bellBing,
            l10n.settingsReminders,
            off: reminders != null && !reminders.on,
            value: reminders != null && reminders.on
                ? MaterialLocalizations.of(context).formatTimeOfDay(
                    TimeOfDay(hour: reminders.hour, minute: reminders.minute),
                  )
                : null,
          ),
          item(
            SettingsPage.voice,
            SolarIconsOutline.volumeLoud,
            l10n.voiceTitle,
            off: voice != null && !voice.on,
            value: voice == null || !voice.on
                ? null
                : [
                    if (voice.newJobs) l10n.voiceNewJobs,
                    if (voice.dueSoon) l10n.voiceMinutes('${voice.before}'),
                  ].join(', '),
          ),
        ],
      ),
      _Group(
        SettingsGroup.customers,
        cards: const [2, 1],
        title: l10n.setTileCustomers,
        icon: SolarIconsBold.chatRoundCall,
        now: l10n.setTileCustomersSub,
        children: [
          item(
            SettingsPage.web,
            SolarIconsOutline.globus,
            l10n.publicWebAddressTitle,
            sub: settings.publicWebAddress.isEmpty
                ? null
                : settings.publicWebAddress,
          ),
          item(
            SettingsPage.callNumbers,
            SolarIconsOutline.phoneCalling,
            l10n.callNumbers,
            sub: l10n.lineSetCallNumbers,
          ),
          item(
            SettingsPage.ratingAnswers,
            SolarIconsOutline.star,
            l10n.setRatingAnswers,
            sub: l10n.setRatingAnswersSub,
          ),
        ],
      ),
      _Group(
        SettingsGroup.app,
        cards: const [2, 2, 1],
        title: l10n.setTileApp,
        icon: SolarIconsBold.settings,
        now: appBuildShort(l10n),
        children: [
          item(
            SettingsPage.afterSaving,
            SolarIconsOutline.checkCircle,
            l10n.afterTitle,
            sub: l10n.afterLine,
          ),
          item(
            SettingsPage.language,
            SolarIconsOutline.globus,
            l10n.language,
            value: kLanguageNames[language],
          ),
          SettingsRow(
            key: const Key('settings-tour'),
            icon: SolarIconsOutline.signpost,
            title: l10n.settingsTour,
            subtitle: l10n.settingsTourSub,
            end: SolarIconsOutline.playCircle,
            mark: q,
            // Every tour, to pick one.
            onTap: () => showTourMenu(context),
          ),
          SettingsRow(
            key: const Key('settings-setup'),
            icon: SolarIconsOutline.checklistMinimalistic,
            title: l10n.setupTitle,
            subtitle: l10n.setupSettingsSub,
            mark: q,
            onTap: () async {
              final shop = context.read<AuthState>().shopId;
              if (shop != null && shop.isNotEmpty) {
                await const SetupPrefs().setHidden(shop, false);
              }
              if (context.mounted) context.go('/dashboard');
            },
          ),
          SettingsRow(
            key: const Key('settings-update'),
            icon: SolarIconsOutline.refreshCircle,
            title: l10n.updRow,
            subtitle: updateRowLine(l10n, _updater),
            mark: q,
            onTap: () => showAppUpdateSheet(context, updater: _updater),
          ),
        ],
      ),
    ];
    // Searching: every row, from every group, that has the words, each
    // with its group's name under it; a tap opens its page as before.
    final found = [
      // The shop's own details: the black box on the menu, a row here.
      if ('${l10n.shopDetailsTitle} $shopName ${l10n.setGroupShop}'
          .toLowerCase()
          .contains(q))
        item(
          SettingsPage.shop,
          SolarIconsOutline.shop_2,
          l10n.shopDetailsTitle,
          sub: shopName,
        ),
      for (final g in groups)
        for (final row in g.children)
          if ('${_rowWords(row)} ${g.title}'.toLowerCase().contains(q)) row,
    ];

    // One group's page: its rows and nothing else; the top bar has its name.
    if (widget.group case final open?) {
      final here = groups.where((g) => g.group == open).firstOrNull;
      return ListView(
        key: ValueKey(open),
        padding: PlusRoom.under(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          if (here != null)
            for (final part in here.parts) _RowsCard(children: part),
        ],
      );
    }

    return Column(
      children: [
        // Stays put while the menu scrolls, as on More.
        Material(
          type: MaterialType.transparency,
          child: NavySearchBlock(
            fieldKey: const Key('settings-search'),
            clearable: true,
            hint: l10n.searchTry(l10n.searchTrySet1, l10n.searchTrySet2),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView(
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 8, 16, 32),
            ),
            children: [
              if (q.isEmpty) ...[
                ShopNameBox(
                  key: const Key('settings-shop'),
                  title: l10n.shopDetailsTitle,
                  name: shopName,
                  onTap: () => context.go('/admin/settings/shop'),
                ),
                const SizedBox(height: 12),
                SettingsTiles(
                  tiles: [
                    for (final g in groups)
                      SettingsTile(
                        key: Key('settings-group-${g.group.name}'),
                        icon: g.icon,
                        title: g.title,
                        now: g.now,
                        tone: g.group.tone,
                        onTap: () => context.go(g.address),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
              ] else if (found.isEmpty)
                Padding(
                  key: const Key('settings-search-none'),
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.settingsSearchNone(_query.trim()),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                _RowsCard(title: l10n.settingsSearchFound, children: found),
              // Which APK this phone has: the GitHub build number.
              Text(
                appBuildLine(l10n),
                key: const Key('settings-build'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Build 65 · version 1.0.0": set by the GitHub build
/// (.github/workflows/build-apk.yml). A build made anywhere else says so.
String appBuildLine(AppLocalizations l10n) {
  const build = String.fromEnvironment('BUILD_NUMBER');
  const version = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');
  return build.isEmpty
      ? l10n.appBuildLocal(version)
      : l10n.appBuild(build, version);
}

/// "Build 432", for the App tile.
String appBuildShort(AppLocalizations l10n) {
  const build = String.fromEnvironment('BUILD_NUMBER');
  return build.isEmpty ? l10n.language : l10n.setTileBuild(build);
}

/// THE EIGHT TILES OF SETTINGS (look A3, owner, 30 Dec 2026)
///
/// The menu had 30 rows down one page. Each group is a tile now, and its
/// rows are on its own page: /admin/settings/group/money.
enum SettingsGroup {
  money(TileTone.green),
  lists(TileTone.soft),
  repairs(TileTone.soft),
  printing(TileTone.black),
  attendance(TileTone.black),
  reminders(TileTone.soft),
  customers(TileTone.soft),
  app(TileTone.green);

  const SettingsGroup(this.tone);

  final TileTone tone;

  static SettingsGroup? fromName(String? name) =>
      SettingsGroup.values.where((g) => g.name == name).firstOrNull;
}

/// The pages Settings opens, one per thing to set. The name is the last
/// part of the address: /admin/settings/brands.
enum SettingsPage {
  shop,
  printing,
  language,
  brands,
  memory,
  colours,
  accessories,
  categories,
  suppliers,
  problems,
  checklist,
  warranty,
  printer,
  reminders,
  voice,
  expenses,
  outsideLabour,
  attendance,
  discounts,
  rewards,
  cardCharge,
  usualPay,
  ratingRewards,
  papers,
  labelDesign,
  web,
  callNumbers,
  ratingAnswers,
  afterSaving;

  /// The page for a simple list, or null for lists with their own page. Lock
  /// types have none: every form offers a fixed few (owner, 2026-12-29).
  static SettingsPage? forKind(OptionKind kind) => switch (kind) {
    OptionKind.colours => colours,
    OptionKind.accessories => accessories,
    OptionKind.categories => categories,
    OptionKind.suppliers => suppliers,
    OptionKind.complaintTypes => problems,
    OptionKind.expenseKinds => expenses,
    OptionKind.outsideLabour => outsideLabour,
    _ => null,
  };

  /// The tile it is under; the shop's details are the black box over them.
  SettingsGroup? get group => switch (this) {
    shop => null,
    usualPay ||
    discounts ||
    rewards ||
    cardCharge ||
    ratingRewards => SettingsGroup.money,
    brands ||
    memory ||
    colours ||
    accessories ||
    categories ||
    suppliers ||
    expenses ||
    outsideLabour => SettingsGroup.lists,
    problems || checklist || warranty => SettingsGroup.repairs,
    printing || papers || labelDesign || printer => SettingsGroup.printing,
    attendance => SettingsGroup.attendance,
    reminders || voice => SettingsGroup.reminders,
    web || callNumbers || ratingAnswers => SettingsGroup.customers,
    language || afterSaving => SettingsGroup.app,
  };

  OptionKind? get kind => switch (this) {
    colours => OptionKind.colours,
    accessories => OptionKind.accessories,
    categories => OptionKind.categories,
    suppliers => OptionKind.suppliers,
    problems => OptionKind.complaintTypes,
    expenses => OptionKind.expenseKinds,
    outsideLabour => OptionKind.outsideLabour,
    _ => null,
  };

  static SettingsPage? fromName(String? name) =>
      SettingsPage.values.where((p) => p.name == name).firstOrNull;
}

/// The top-bar title for a Settings address, or null when it is not one.
/// A page that is one plain list (Colours, Suppliers, Problems): it draws its
/// own name in big letters, and its Add stands at the foot of the page.
bool isListSettingPage(String location) {
  const root = '/admin/settings/';
  if (!location.startsWith(root)) return false;
  final page = SettingsPage.fromName(location.substring(root.length));
  return page?.kind != null;
}

String? settingsTitleFor(BuildContext context, String location) {
  const root = '/admin/settings/';
  if (!location.startsWith(root)) return null;
  final rest = Uri.decodeComponent(location.substring(root.length));
  if (rest.startsWith('models/')) return rest.substring('models/'.length);
  if (rest.startsWith('sticker/')) {
    final use = stickerUseFromName(rest.substring('sticker/'.length));
    return use == null ? null : stickerUseName(context.l10n, use);
  }
  final l10n = context.l10n;
  if (rest.startsWith('group/')) {
    return switch (SettingsGroup.fromName(rest.substring('group/'.length))) {
      null => null,
      SettingsGroup.money => l10n.setGroupMoney,
      SettingsGroup.lists => l10n.setGroupLists,
      SettingsGroup.repairs => l10n.setGroupRepairs,
      SettingsGroup.printing => l10n.setGroupPrinting,
      SettingsGroup.attendance => l10n.navAttendance,
      SettingsGroup.reminders => l10n.setGroupReminders,
      SettingsGroup.customers => l10n.setTileCustomers,
      SettingsGroup.app => l10n.setTileApp,
    };
  }
  final page = SettingsPage.fromName(rest);
  if (page == null) return null;
  return switch (page) {
    SettingsPage.shop => l10n.shopDetailsTitle,
    SettingsPage.printing => l10n.setPrintDetails,
    SettingsPage.language => l10n.language,
    SettingsPage.afterSaving => l10n.afterTitle,
    SettingsPage.brands => l10n.setBrandsModels,
    SettingsPage.memory => l10n.setMemory,
    SettingsPage.checklist => l10n.preDeliveryChecklist,
    SettingsPage.warranty => l10n.repairWarranty,
    SettingsPage.printer => l10n.labelPrinter,
    SettingsPage.papers => l10n.setPapers,
    SettingsPage.labelDesign => l10n.setLabelDesign,
    SettingsPage.reminders => l10n.settingsReminders,
    SettingsPage.voice => l10n.voiceTitle,
    SettingsPage.web => l10n.publicWebAddressTitle,
    SettingsPage.callNumbers => l10n.callNumbers,
    SettingsPage.ratingAnswers => l10n.setRatingAnswers,
    SettingsPage.discounts => l10n.setDiscounts,
    SettingsPage.attendance => l10n.navAttendance,
    SettingsPage.rewards => l10n.setRewards,
    SettingsPage.cardCharge => l10n.setCardCharge,
    SettingsPage.usualPay => l10n.usualPayTitle,
    SettingsPage.ratingRewards => l10n.ratingRewardsTitle,
    _ => optionKindLabel(context, page.kind!),
  };
}

/// One tile of the menu, and the rows its page holds.
class _Group {
  const _Group(
    this.group, {
    required this.title,
    required this.icon,
    required this.children,
    this.now,
    this.cards = const [],
  });

  final SettingsGroup group;
  final String title;
  final IconData icon;

  /// What is set now, under the name.
  final String? now;
  final List<Widget> children;

  /// How many rows each card of the page holds, from the top, like the
  /// phone's own settings: what belongs together in one card, room between
  /// the cards (owner, 2026-12-30). Rows not counted here share a last card.
  final List<int> cards;

  List<List<Widget>> get parts {
    final parts = <List<Widget>>[];
    var from = 0;
    for (final n in [...cards, children.length]) {
      final to = (from + n).clamp(0, children.length);
      if (to > from) parts.add(children.sublist(from, to));
      from = to;
    }
    return parts;
  }

  /// The group's page; a group of one opens that one setting at once.
  String get address {
    final only = SettingsPage.values.where((p) => p.group == group).toList();
    return children.length == 1 && only.length == 1
        ? '/admin/settings/${only.single.name}'
        : '/admin/settings/group/${group.name}';
  }
}

/// How staff can punch now, for the Attendance tile.
String? _attendanceNow(BuildContext context) {
  final l10n = context.l10n;
  try {
    final repo = context.watch<AttendanceRepository>();
    if (!repo.enabled) return l10n.gstOff;
    final r = repo.rules;
    if (!r.checksPlace) return l10n.attNotSet;
    return [
      if (r.checksWifi) l10n.setTileWifi,
      if (r.checksLocation) '${r.radiusM} m',
    ].join(', ');
  } on ProviderNotFoundException {
    return null;
  }
}

/// Rows in one card, with a name over them when they need one.
class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: AppTheme.textSecondary),
            ),
          ),
        LinedCard(
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0)
                const Divider(height: 1, indent: 60, color: GreenWhite.line),
              // Each row its own area for screen readers: "Attendance"
              // once claimed the whole card, over the cost switch, and a
              // tap at its reported centre flipped the switch (fix
              // prompt 108, A6).
              Semantics(container: true, child: c),
            ],
          ],
        ),
      ],
    ),
  );
}

/// One Settings page: the setting it is for, and nothing else.
class SettingsPageScreen extends StatelessWidget {
  const SettingsPageScreen({super.key, required this.page});

  final SettingsPage page;

  @override
  Widget build(BuildContext context) {
    if (page == SettingsPage.labelDesign) return const StickerKindsPage();
    // A card for each paper, like the stickers (owner, 2026-12-22).
    if (page == SettingsPage.printing) return const PaperKindsPage();
    if (page == SettingsPage.attendance) {
      return _hasAttendance(context)
          ? const AttendanceSettingsPage()
          : Center(child: Text(context.l10n.attOff));
    }
    final repo = context.watch<SettingsRepository>();
    final settings = repo.settings;
    final l10n = context.l10n;
    if (repo.error != null) {
      final error = ErrorState(
        title: l10n.settingsCouldNotLoad,
        detail: repo.error!,
        onRetry: repo.load,
      );
      return page.kind == null ? error : UnderPageTop(child: error);
    }
    // These pages fill their boxes once, from the settings: opened before
    // the settings are read, Save wrote the empty boxes over the real ones
    // and could switch wallet points or card charge off (bug review 53).
    if (repo.loading &&
        const {
          SettingsPage.rewards,
          SettingsPage.cardCharge,
          SettingsPage.usualPay,
          SettingsPage.ratingRewards,
          SettingsPage.afterSaving,
        }.contains(page)) {
      return const LoadingWords();
    }
    final List<Widget> body = switch (page) {
      SettingsPage.shop => [const _ShopDetailsSection()],
      // Its own page (PaperKindsPage, above).
      SettingsPage.printing => const <Widget>[],
      SettingsPage.language => [_LanguageSection(stored: settings.language)],
      SettingsPage.brands => [_BrandsSection(settings: settings)],
      SettingsPage.memory => [
        _OptionSection(
          kind: OptionKind.ram,
          values: settings.list(OptionKind.ram),
          showTitle: true,
        ),
        _OptionSection(
          kind: OptionKind.rom,
          values: settings.list(OptionKind.rom),
          showTitle: true,
        ),
      ],
      SettingsPage.checklist => [
        _ChecklistSection(
          items: settings.preDeliveryChecklist,
          tests: settings.checklistTests,
        ),
      ],
      SettingsPage.warranty => [
        _WarrantySection(days: settings.repairWarrantyDays),
      ],
      SettingsPage.printer => [const _LabelPrinterSection()],
      SettingsPage.papers => [const PapersSection()],
      // Its own page (StickerEditorPage, above).
      SettingsPage.labelDesign => const <Widget>[],
      SettingsPage.discounts => [
        _DiscountsSection(types: settings.discountTypes),
      ],
      SettingsPage.rewards => [_RewardsSection(settings: settings)],
      SettingsPage.cardCharge => [_CardChargeSection(settings: settings)],
      SettingsPage.usualPay => [_UsualPaySection(stored: settings.usualPay)],
      SettingsPage.ratingRewards => [_RatingRewardsSection(settings: settings)],
      // Its own scrolling page (below).
      SettingsPage.attendance => const <Widget>[],
      SettingsPage.reminders => [const _RemindersSection()],
      SettingsPage.voice => [const VoiceSection()],
      SettingsPage.afterSaving => [const AfterSavingSection()],
      SettingsPage.web => [
        _PublicWebAddressSection(url: settings.publicWebAddress),
      ],
      SettingsPage.callNumbers => [
        CallNumbersSection(phones: settings.callPhones),
      ],
      SettingsPage.ratingAnswers => [
        RatingAnswersSection(choices: settings.ratingChoices),
      ],
      _ => [
        PageTop(
          line: l10n.setItemsCount(settings.list(page.kind!).values.length),
        ),
        _OptionSection(
          kind: page.kind!,
          values: settings.list(page.kind!),
          addAtFoot: true,
        ),
      ],
    };
    final plainList = page.kind != null;
    final list = ListView(
      // Its own list: shared, one page's rows were rebuilt as the next's and
      // the screen reader's tree broke.
      key: ValueKey(page),
      padding: PlusRoom.under(
        context,
        plainList
            ? const EdgeInsets.only(bottom: 16)
            : const EdgeInsets.fromLTRB(16, 4, 16, 32),
      ),
      children: body,
    );
    if (!plainList) return list;
    // Near the thumb, and always in view however long the list is.
    return Column(
      children: [
        Expanded(child: list),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 6, 12, 12),
          child: SettingAddField(
            hint: l10n.setAddNew,
            fieldKey: 'add-${page.kind!.name}',
            onSubmit: (v) => _addOption(context, page.kind!, v),
            foot: true,
          ),
        ),
      ],
    );
  }
}

/// The repair warranty: printed on final bills, and checked when a phone
/// comes back.
/// DISCOUNTS BY WHO IS BUYING
///
/// "Family 10%", "Friends 5%": picked on a bill with one tap. The owner
/// adds, changes and removes them here.
class _DiscountsSection extends StatelessWidget {
  const _DiscountsSection({required this.types});

  final Map<String, num> types;

  Future<void> _edit(BuildContext context, [String? name]) async {
    final repo = context.read<SettingsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final picked = await showInputSheet<(String, num)>(
      context: context,
      builder: (_) => _DiscountSheet(
        name: name ?? '',
        percent: name == null ? 0 : types[name]!,
        // Another discount's name is refused on the sheet: saving it used
        // to replace that discount without a word (bug review 52).
        taken: {
          for (final k in types.keys)
            if (k != name) k.trim().toLowerCase(),
        },
      ),
    );
    if (picked == null) return;
    final (newName, percent) = picked;
    final result = await repo.setDiscountTypes({
      for (final e in types.entries)
        if (e.key != name) e.key: e.value,
      newName: percent,
    });
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.ok ? l10n.saved : ruleTextIn(lang, result.error!)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.read<SettingsRepository>();
    return _Section(
      children: [
        if (types.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
            child: Text(l10n.setDiscountsNone),
          ),
        for (final e in types.entries) ...[
          LinedCard(
            children: [
              ListTile(
                key: Key('discount-${e.key}'),
                contentPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                leading: Container(
                  width: 56,
                  height: 48,
                  padding: const EdgeInsets.all(6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: GreenWhite.soft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.fromBorderSide(
                      BorderSide(color: GreenWhite.edge),
                    ),
                  ),
                  child: FittedBox(
                    child: Text(
                      '${e.value}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.greenInk,
                      ),
                    ),
                  ),
                ),
                title: Text(e.key),
                subtitle: Text(
                  l10n.setDiscountBecomes(
                    rupees(1000),
                    rupees(1000 - e.value * 10),
                  ),
                ),
                onTap: () => _edit(context, e.key),
                trailing: IconButton(
                  tooltip: l10n.remove,
                  style: softIconLook(context, danger: true),
                  icon: Icon(
                    SolarIconsOutline.trashBinMinimalistic,
                    size: 20,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () => repo.setDiscountTypes({
                    for (final t in types.entries)
                      if (t.key != e.key) t.key: t.value,
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton.icon(
          key: const Key('discount-add'),
          onPressed: () => _edit(context),
          icon: const Icon(SolarIconsOutline.addCircle),
          label: Text(l10n.setDiscountAdd),
        ),
      ],
    );
  }
}

class _DiscountSheet extends StatefulWidget {
  const _DiscountSheet({
    required this.name,
    required this.percent,
    this.taken = const {},
  });

  final String name;
  final num percent;

  /// The other discounts' names, trimmed and in small letters.
  final Set<String> taken;

  @override
  State<_DiscountSheet> createState() => _DiscountSheetState();
}

class _DiscountSheetState extends State<_DiscountSheet> {
  late final _name = TextEditingController(text: widget.name);
  late final _percent = TextEditingController(
    text: widget.percent > 0 ? '${widget.percent}' : '',
  );
  String? _nameError;
  String? _percentError;

  @override
  void dispose() {
    _name.dispose();
    _percent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(widget.name.isEmpty ? l10n.setDiscountAdd : widget.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigBox(
            controller: _name,
            child: TextField(
              key: const Key('discount-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                label: FieldLabel(l10n.setDiscountName, required: true),
                errorText: _nameError,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
          ),
          const SizedBox(height: 10),
          BigBox(
            controller: _percent,
            child: TextField(
              key: const Key('discount-percent'),
              controller: _percent,
              keyboardType: TextInputType.number,
              inputFormatters: wholeNumberInput(
                maxDigits: 2,
                onRefused: () =>
                    setState(() => _percentError = l10n.wholeNumbersOnly),
              ),
              maxLength: 2,
              decoration: InputDecoration(
                label: FieldLabel(l10n.setDiscountPercent, required: true),
                suffixText: '%',
                errorText: _percentError,
              ),
              // "Whole numbers only" stays until the box is emptied, so 1.5
              // cannot quietly become 15.
              onChanged: (v) {
                if (_percentError != null &&
                    (_percentError != l10n.wholeNumbersOnly || v.isEmpty)) {
                  setState(() => _percentError = null);
                }
              },
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('discount-save'),
          onPressed: () {
            final name = _name.text.trim();
            final percent = int.tryParse(_percent.text.trim()) ?? 0;
            setState(() {
              _nameError = name.isEmpty
                  ? l10n.setDiscountNeedName
                  : widget.taken.contains(name.toLowerCase())
                  ? l10n.setDiscountNameTaken(name)
                  : null;
              _percentError = percent < 1 || percent > 90
                  ? l10n.setDiscountNeedPercent
                  : null;
            });
            if (_nameError != null || _percentError != null) return;
            Navigator.of(context).pop((name, percent));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// WALLET POINTS
///
/// For every ₹X paid on a bill the customer earns Y points, each worth ₹Z
/// off a later bill. Off when "every" is 0.
class _RewardsSection extends StatefulWidget {
  const _RewardsSection({required this.settings});

  final ShopSettings settings;

  @override
  State<_RewardsSection> createState() => _RewardsSectionState();
}

class _RewardsSectionState extends State<_RewardsSection> {
  late final _every = TextEditingController(
    text: widget.settings.rewardEvery > 0
        ? '${widget.settings.rewardEvery}'
        : '',
  );
  late final _points = TextEditingController(
    text: '${widget.settings.rewardPoints}',
  );
  late final _value = TextEditingController(
    text: '${widget.settings.pointValue}',
  );

  @override
  void dispose() {
    _every.dispose();
    _points.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final every = asAmount(_every.text);
    final points = asAmount(_points.text);
    final value = asAmount(_value.text);
    final example = widget.settings
        .copyWith(rewardEvery: every, rewardPoints: points, pointValue: value)
        .rewardFor(1000);
    Widget box(
      Key key,
      TextEditingController c,
      String label, {
      String? prefix,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BigBox(
        controller: c,
        child: TextField(
          key: key,
          controller: c,
          keyboardType: moneyKeyboard,
          inputFormatters: moneyInput(),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label, prefixText: prefix),
        ),
      ),
    );
    return _Section(
      children: [
        TotalBox(
          key: const Key('reward-example'),
          parts: [
            every <= 0
                ? TotalPart(l10n.setRewardsOff)
                : TotalPart(
                    l10n.setPointsEarn(rupees(1000)),
                    value: rupees(example),
                    note: l10n.setPointsWhere,
                  ),
          ],
        ),
        const SizedBox(height: 18),
        box(
          const Key('reward-every'),
          _every,
          l10n.setRewardEvery,
          prefix: '₹ ',
        ),
        box(const Key('reward-points'), _points, l10n.setRewardPoints),
        box(
          const Key('reward-value'),
          _value,
          l10n.setRewardValue,
          prefix: '₹ ',
        ),
        const SizedBox(height: 4),
        FilledButton(
          key: const Key('reward-save'),
          onPressed: () async {
            final lang = Localizations.localeOf(context).languageCode;
            final result = await context.read<SettingsRepository>().setRewards(
              every: every,
              points: points,
              value: value,
            );
            // "Saved" only when it was (bug review 51).
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  result.ok ? l10n.saved : ruleTextIn(lang, result.error!),
                ),
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// "5 stars ₹50, 4 stars ₹20": the star counts that earn something,
/// most stars first.
String ratingRewardsSummary(AppLocalizations l10n, List<int> amounts) => [
  for (var stars = 5; stars >= 1; stars--)
    if (amounts[stars - 1] > 0)
      '${ratingStarsLabel(l10n, stars)} ${rupees(amounts[stars - 1])}',
].join(', ');

/// "5 stars", "1 star".
String ratingStarsLabel(AppLocalizations l10n, int stars) =>
    stars == 1 ? l10n.ratingOneStar : l10n.ratingStars('$stars');

/// RATING REWARDS (owner, 2026-12-22): rupees a rating gives the staff
/// member of the repair, per star count. 0 or empty is nothing. A save
/// counts for ratings given from then on (`rating_reward_rates.dart`).
class _RatingRewardsSection extends StatefulWidget {
  const _RatingRewardsSection({required this.settings});

  final ShopSettings settings;

  @override
  State<_RatingRewardsSection> createState() => _RatingRewardsSectionState();
}

class _RatingRewardsSectionState extends State<_RatingRewardsSection> {
  /// Index 0 = one star.
  late final List<TextEditingController> _boxes = [
    for (final a in widget.settings.ratingRewardAmounts)
      TextEditingController(text: a > 0 ? '$a' : ''),
  ];

  @override
  void dispose() {
    for (final c in _boxes) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final amounts = [
      for (final c in _boxes)
        asAmount(c.text).round().clamp(0, kMaxRatingReward),
    ];
    return _Section(
      children: [
        TotalBox(
          key: const Key('rating-reward-summary'),
          parts: [
            amounts.every((a) => a == 0)
                ? TotalPart(l10n.setRatingRewardsOff)
                : amounts[4] == 0
                ? TotalPart(ratingRewardsSummary(l10n, amounts))
                : TotalPart(
                    l10n.setFiveStarGives,
                    value: rupees(amounts[4]),
                    note: ratingRewardsSummary(l10n, amounts),
                  ),
          ],
        ),
        const SizedBox(height: 18),
        for (var stars = 5; stars >= 1; stars--)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                // Drawn; the box itself says how many.
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        Icon(
                          i <= stars
                              ? SolarIconsBold.star
                              : SolarIconsOutline.star,
                          size: 18,
                          color: i <= stars
                              ? GreenWhite.green
                              : GreenWhite.inkMuted,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BigBox(
                    controller: _boxes[stars - 1],
                    child: TextField(
                      key: Key('rating-reward-$stars'),
                      controller: _boxes[stars - 1],
                      keyboardType: moneyKeyboard,
                      inputFormatters: moneyInput(),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: ratingStarsLabel(l10n, stars),
                        prefixText: '₹ ',
                        hintText: '0',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        FilledButton(
          key: const Key('rating-reward-save'),
          onPressed: () async {
            final result = await context
                .read<SettingsRepository>()
                .setRatingRewards(amounts);
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  result.error == null ? l10n.saved : result.error!,
                ),
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// CARD CHARGE (owner, 2026-12-22): what a customer paying by card pays on
/// top, one rate for debit cards and one for credit cards, and whether a
/// cancelled bill gives it back.
class _CardChargeSection extends StatefulWidget {
  const _CardChargeSection({required this.settings});

  final ShopSettings settings;

  @override
  State<_CardChargeSection> createState() => _CardChargeSectionState();
}

class _CardChargeSectionState extends State<_CardChargeSection> {
  late final _debit = TextEditingController(
    text: widget.settings.cardDebitPct > 0
        ? pctText(widget.settings.cardDebitPct)
        : '',
  );
  late final _credit = TextEditingController(
    text: widget.settings.cardCreditPct > 0
        ? pctText(widget.settings.cardCreditPct)
        : '',
  );
  late bool _refund = widget.settings.cardChargeRefund;
  String? _error;

  @override
  void dispose() {
    _debit.dispose();
    _credit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final debit = asAmount(_debit.text);
    final credit = asAmount(_credit.text);
    Widget box(Key key, TextEditingController c, String label) => Expanded(
      child: BigBox(
        controller: c,
        child: TextField(
          key: key,
          controller: c,
          keyboardType: moneyKeyboard,
          inputFormatters: moneyInput(),
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(labelText: label, suffixText: '%'),
        ),
      ),
    );
    return _Section(
      children: [
        TotalBox(
          key: const Key('card-charge-sample'),
          top: debit <= 0 && credit <= 0
              ? ''
              : l10n.setBillBecomes(rupees(10000)),
          parts: debit <= 0 && credit <= 0
              ? [TotalPart(l10n.setCardChargeOff)]
              : [
                  TotalPart(l10n.cardDebit, value: rupees(10000 + debit * 100)),
                  TotalPart(
                    l10n.cardCredit,
                    value: rupees(10000 + credit * 100),
                  ),
                ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            box(const Key('card-debit-pct'), _debit, l10n.cardDebit),
            const SizedBox(width: 10),
            box(const Key('card-credit-pct'), _credit, l10n.cardCredit),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 14),
        LinedCard(
          children: [
            SwitchListTile(
              key: const Key('card-charge-refund'),
              contentPadding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
              title: Text(l10n.setCardChargeRefund),
              subtitle: Text(
                _refund
                    ? l10n.setCardChargeRefundOn
                    : l10n.setCardChargeRefundOff,
              ),
              value: _refund,
              onChanged: (v) => setState(() => _refund = v),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          key: const Key('card-charge-save'),
          onPressed: () async {
            if (debit > 20 || credit > 20) {
              setState(() => _error = l10n.setCardChargeTooHigh);
              return;
            }
            final lang = Localizations.localeOf(context).languageCode;
            final result = await context
                .read<SettingsRepository>()
                .setCardCharges(
                  debitPct: debit,
                  creditPct: credit,
                  refundOnCancel: _refund,
                );
            // "Saved" only when it was (bug review 51).
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  result.ok ? l10n.saved : ruleTextIn(lang, result.error!),
                ),
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// The words for the shop's usual way to pay ([ShopSettings.usualPay]):
/// "Pick each time" when none is set. Cash and UPI in the words the pay
/// tiles use.
String usualPayName(BuildContext context, String value) => switch (value) {
  'Cash' || 'UPI' => shopValue(context, value),
  'Debit' => context.l10n.cardDebit,
  'Credit' => context.l10n.cardCredit,
  _ => context.l10n.usualPayEachTime,
};

/// THE USUAL WAY TO PAY (owner, 2026-12-29: "Build it")
///
/// One choice, the owner's, for every phone in the shop: every pay box
/// starts on it (usual_pay.dart). "Pick each time" is how every shop
/// starts, and keeps today's way. Saved with Save, as the card charge is.
class _UsualPaySection extends StatefulWidget {
  const _UsualPaySection({required this.stored});

  final String stored;

  @override
  State<_UsualPaySection> createState() => _UsualPaySectionState();
}

class _UsualPaySectionState extends State<_UsualPaySection> {
  late String _picked = widget.stored;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    return _Section(
      children: [
        LinedCard(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChoiceRow<String>(
                    key: const Key('usual-pay'),
                    values: const ['', ...kUsualPays],
                    selected: _picked,
                    labelOf: (v) => usualPayName(context, v),
                    keyOf: (v) => Key('usual-pay-${v.isEmpty ? 'none' : v}'),
                    onPicked: (v) => setState(() => _picked = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          key: const Key('usual-pay-save'),
          onPressed: () async {
            final lang = Localizations.localeOf(context).languageCode;
            final result = await context.read<SettingsRepository>().setUsualPay(
              _picked,
            );
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  result.ok ? l10n.saved : ruleTextIn(lang, result.error!),
                ),
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _WarrantySection extends StatelessWidget {
  const _WarrantySection({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Section(
      children: [
        TotalBox(
          parts: [
            TotalPart(
              l10n.repairWarranty,
              value: days == 0 ? l10n.warrantyNone : l10n.warrantyDaysN(days),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LinedCard(
          children: [
            RadioGroup<int>(
              groupValue: days,
              onChanged: (v) {
                if (v != null) {
                  context.read<SettingsRepository>().setRepairWarrantyDays(v);
                }
              },
              child: Column(
                children: [
                  for (final (i, d) in const [0, 7, 15, 30, 90].indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    RadioListTile<int>(
                      key: Key('warranty-$d'),
                      value: d,
                      title: Text(
                        d == 0 ? l10n.warrantyNone : l10n.warrantyDaysN(d),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// THE BRANDS, AND THE MODELS UNDER EACH
///
/// Nested, because a flat list of four hundred models is unusable and
/// "Galaxy A54" under Apple is a mistake nobody catches. Tapping a brand
/// opens its models, on a page of their own.
class _BrandsSection extends StatelessWidget {
  const _BrandsSection({required this.settings});

  final ShopSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.read<SettingsRepository>();
    return _Section(
      children: [
        _ListEditor(
          kindKey: OptionKind.brands.name,
          values: settings.list(OptionKind.brands).sorted,
          addHint: l10n.setAddNew,
          empty: l10n.noBrandsYet,
          subtitleFor: (b) => l10n.modelCount(settings.modelsFor(b).length),
          onTap: (b) =>
              context.push('/admin/settings/models/${Uri.encodeComponent(b)}'),
          onAdd: (v) => _addOption(context, OptionKind.brands, v),
          onRemove: (v) => _removeOption(context, OptionKind.brands, v),
          onRename: (old, now) async {
            // The models go with the brand.
            final models = settings.modelsFor(old).values.toList();
            await _renameIn(
              old: old,
              now: now,
              add: (v) => repo.addOption(OptionKind.brands, v),
              remove: (v) => repo.removeOption(OptionKind.brands, v),
            );
            for (final m in models) {
              await repo.addModel(now, m);
            }
          },
        ),
      ],
    );
  }
}

/// The models offered under one brand.
class BrandModelsScreen extends StatelessWidget {
  const BrandModelsScreen({super.key, required this.brand});

  final String brand;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SettingsRepository>();
    final l10n = context.l10n;
    final models = repo.settings.modelsFor(brand);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _Section(
          children: [
            _ListEditor(
              kindKey: 'model-$brand',
              values: models.sorted,
              addHint: l10n.addModelUnder(brand),
              fieldKey: 'add-model-$brand',
              empty: l10n.noModelsUnderBrand,
              onAdd: (v) async {
                final messenger = ScaffoldMessenger.of(context);
                final result = await whileBusy(
                  context,
                  repo.addModel(brand, v),
                );
                if (!context.mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      result.wroteSomething
                          ? l10n.addedUnderBrand(v, brand)
                          : result.ok
                          ? l10n.alreadyUnderBrand(v, brand)
                          : ruleText(context, result.error!),
                    ),
                  ),
                );
              },
              onRemove: (v) async {
                final messenger = ScaffoldMessenger.of(context);
                final result = await whileBusy(
                  context,
                  repo.removeModel(brand, v),
                );
                if (!context.mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      result.ok
                          ? l10n.removedModelFrom(v, brand)
                          : ruleText(context, result.error!),
                    ),
                  ),
                );
              },
              onRename: (old, now) => _renameIn(
                old: old,
                now: now,
                add: (v) => repo.addModel(brand, v),
                remove: (v) => repo.removeModel(brand, v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> _addOption(
  BuildContext context,
  OptionKind kind,
  String value,
) async {
  final repo = context.read<SettingsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final l10n = context.l10n;
  // The same question as at the counter: close to one the list has?
  final chosen = await askNewOption(
    context,
    existing: repo.settings.list(kind).values,
    sharedWords: optionKindSharesWords(kind),
    typed: value,
  );
  if (chosen == null || !context.mounted) return;
  if (!chosen.isNew) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.alreadyOnTheList(chosen.value))),
    );
    return;
  }
  value = chosen.value;
  // A supplier or an outside person is added in the one form for them, with
  // the mobile number (owner, 2026-12-29).
  final person = switch (kind) {
    OptionKind.suppliers => ContactKind.supplier,
    OptionKind.outsideLabour => ContactKind.outsidePerson,
    _ => null,
  };
  if (person != null) {
    final name = await addContactPerson(
      context,
      person,
      settings: repo,
      typed: value,
    );
    // Said only when it is really on the list now.
    if (name != null && repo.settings.list(kind).values.contains(name)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.addedValue(name))));
    }
    return;
  }
  final result = await whileBusy(context, repo.addOption(kind, value));
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        result.wroteSomething
            ? l10n.addedValue(value)
            : result.ok
            // Case and space do not make a new value.
            ? l10n.alreadyOnTheList(value)
            : ruleTextIn(lang, result.error!),
      ),
    ),
  );
}

Future<void> _removeOption(
  BuildContext context,
  OptionKind kind,
  String value,
) async {
  final repo = context.read<SettingsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final l10n = context.l10n;
  final result = await whileBusy(context, repo.removeOption(kind, value));
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        result.ok ? l10n.removedValue(value) : ruleTextIn(lang, result.error!),
      ),
    ),
  );
}

/// A LIST, EDITED AS A LIST
///
/// One value per row, in order, each with Rename and Remove; a box at the
/// top to add one; a search box once the list is long. Replaces the cloud
/// of chips, which had no order and no way to fix a typo.
class _ListEditor extends StatefulWidget {
  const _ListEditor({
    required this.kindKey,
    required this.values,
    required this.addHint,
    required this.empty,
    required this.onAdd,
    required this.onRemove,
    required this.onRename,
    this.fieldKey,
    this.subtitleFor,
    this.onTap,
    this.swatches = false,
    this.addAtFoot = false,
  });

  /// Colours: each name beside its real colour.
  final bool swatches;

  /// The page has the Add box and the count, so the list has neither.
  final bool addAtFoot;

  /// Names the row keys: `option-KIND-VALUE`, `remove-KIND-VALUE`.
  final String kindKey;
  final List<String> values;
  final String addHint;
  final String empty;
  final String? fieldKey;
  final Future<void> Function(String value) onAdd;
  final Future<void> Function(String value) onRemove;
  final Future<void> Function(String old, String now) onRename;
  final String Function(String value)? subtitleFor;
  final void Function(String value)? onTap;

  @override
  State<_ListEditor> createState() => _ListEditorState();
}

/// Asks for the new spelling. Owns its text box, so the box lives exactly
/// as long as the dialog does (including its closing animation).
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.setRename),
      content: BigBox(
        controller: _controller,
        child: TextField(
          key: const Key('rename-field'),
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('rename-save'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Replaces [old] with [now] in a list that ignores case. When only the
/// capitals change the two are "the same" to the list, so the old one has
/// to go first or the add would be a no-op and the remove would lose it.
Future<void> _renameIn({
  required String old,
  required String now,
  required Future<void> Function(String) add,
  required Future<void> Function(String) remove,
}) async {
  if (old.toLowerCase() == now.toLowerCase()) {
    await remove(old);
    await add(now);
  } else {
    await add(now);
    await remove(old);
  }
}

class _ListEditorState extends State<_ListEditor> {
  /// Kept while the app is open: open a brand's models and come back, and
  /// the brands are still filtered by what was typed.
  late String _query = SearchMemory.read(_memory);
  late final _search = TextEditingController(text: _query);

  String get _memory => 'settings-${widget.kindKey}';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _searched(String v) {
    SearchMemory.write(_memory, v);
    setState(() => _query = v);
  }

  /// From this many, the list gets a search box.
  static const _searchFrom = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    // Only while the box is there: a remembered search must never hide
    // part of a short list with no box to clear it.
    final q = widget.values.length >= _searchFrom
        ? _query.trim().toLowerCase()
        : '';
    final shown = [
      for (final v in widget.values)
        if (q.isEmpty || v.toLowerCase().contains(q)) v,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.addAtFoot) ...[
          SettingAddField(
            hint: widget.addHint,
            fieldKey: widget.fieldKey ?? 'add-${widget.kindKey}',
            onSubmit: widget.onAdd,
          ),
          const SizedBox(height: 12),
        ],
        if (widget.values.length >= _searchFrom) ...[
          SearchBox(
            fieldKey: Key('search-${widget.kindKey}'),
            controller: _search,
            hint: l10n.setSearchList,
            onChanged: _searched,
            clearKey: Key('search-${widget.kindKey}-clear'),
            onClear: _query.isEmpty
                ? null
                : () {
                    _search.clear();
                    _searched('');
                  },
          ),
          const SizedBox(height: 12),
        ],
        if (widget.values.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(widget.empty, style: theme.textTheme.bodyMedium),
          )
        else ...[
          if (!widget.addAtFoot)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Text(
                l10n.setItemsCount(widget.values.length),
                style: theme.textTheme.bodySmall,
              ),
            ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.noMatchFor(_query)),
            ),
          // No box round the list: a line under each name (owner, 30 Dec).
          for (final v in shown)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: GreenWhite.line)),
              ),
              child: ListTile(
                key: Key('option-${widget.kindKey}-$v'),
                contentPadding: EdgeInsets.zero,
                minTileHeight: 54,
                minVerticalPadding: 6,
                horizontalTitleGap: 12,
                // A colour: the colour itself. A brand: its first letter,
                // to find it by.
                leading: widget.swatches
                    ? ColourBlock(v)
                    : widget.subtitleFor == null
                    ? null
                    : LetterDot(v, size: 36),
                title: Text(
                  v,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: GreenWhite.ink,
                  ),
                ),
                subtitle: widget.subtitleFor == null
                    ? null
                    : Text(widget.subtitleFor!(v)),
                onTap: widget.onTap == null ? null : () => widget.onTap!(v),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: Key('rename-${widget.kindKey}-$v'),
                      style: boxIconLook(),
                      tooltip: l10n.setRename,
                      icon: const Icon(SolarIconsOutline.pen, size: 20),
                      onPressed: () => _rename(context, v),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      key: Key('remove-${widget.kindKey}-$v'),
                      style: boxIconLook(danger: true),
                      tooltip: l10n.remove,
                      icon: const Icon(
                        SolarIconsOutline.trashBinMinimalistic,
                        size: 20,
                      ),
                      onPressed: () => _confirmRemove(context, v),
                    ),
                    if (widget.onTap != null) ...[
                      const SizedBox(width: 6),
                      const Icon(SolarIconsOutline.altArrowRight, size: 20),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _confirmRemove(BuildContext context, String value) async {
    final l10n = context.l10n;
    final confirmed = await confirmSheet(
      context,
      title: l10n.removeValue(value),
      // The thing people actually worry about when they hesitate here.
      body: l10n.stopsBeingOffered,
      yes: l10n.remove,
      no: l10n.keepIt,
    );
    if (confirmed) await widget.onRemove(value);
  }

  Future<void> _rename(BuildContext context, String value) async {
    final now = await showInputSheet<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: value),
    );
    final cleaned = now?.trim() ?? '';
    // Records already saved keep the old spelling; only what is offered
    // from now on changes.
    if (cleaned.isEmpty || cleaned == value) return;
    await widget.onRename(value, cleaned);
  }
}

/// THE SHOP'S OWN DETAILS
///
/// Ported from the French Mobiles Flutter port's "The shop" settings. Until
/// now the name, phone, address and GSTIN could only be typed once, when the
/// shop was created — and they print at the top of every bill.
///
/// Admins only (the whole Settings page is), saved to this shop's record and
/// nobody else's. Hidden where there is no shop record to edit (offline).
class _ShopDetailsSection extends StatefulWidget {
  const _ShopDetailsSection();

  @override
  State<_ShopDetailsSection> createState() => _ShopDetailsSectionState();
}

class _ShopDetailsSectionState extends State<_ShopDetailsSection> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _gstin = TextEditingController();
  Shop? _shop;
  ShopRepository? _shops;

  /// Still asking for the shop's record.
  bool _loading = true;

  /// Why it could not be read, when it could not.
  String? _loadError;
  num _gstRate = 0;
  bool _saving = false;
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    try {
      _shops = context.read<ShopRepository?>();
    } on ProviderNotFoundException {
      _shops = null;
    }
    // After the first frame: _load sets state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  static const _noAccount = '#no-account';
  static const _notFound = '#not-found';

  Future<void> _load() async {
    final shops = _shops;
    String? id;
    try {
      id = context.read<AuthState>().shopId;
    } on ProviderNotFoundException {
      id = null;
    }
    if (shops == null || id == null || id.isEmpty) {
      // Signed in without the shop's account (no internet at sign-in, or
      // the app running on its own): nothing to show or save here.
      setState(() {
        _loading = false;
        _loadError = _noAccount;
      });
      return;
    }
    setState(() {
      _loading = true;
      _loadError = null;
    });
    Shop? shop;
    String? problem;
    try {
      shop = await shops.load(id);
      if (shop == null) problem = _notFound;
    } catch (e) {
      problem = plainError(e);
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _loadError = problem;
      if (shop != null) {
        _shop = shop;
        _name.text = shop.name;
        _phone.text = shop.phone;
        _address.text = shop.address;
        _gstin.text = shop.gstin;
        _gstRate = shop.gstRate;
      }
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _gstin]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final shop = _shop;
    final shops = _shops;
    if (shop == null || shops == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthState>();
    final saved = context.l10n.shopDetailsSaved;
    final updated = shop.copyWith(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      gstin: _gstin.text.trim().toUpperCase(),
      gstRate: _gstRate,
    );
    setState(() => _saving = true);
    final result = await shops.updateShop(updated);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = result.ok
          ? const {}
          : ruleTexts(context, validateShop(updated).errors);
    });
    if (result.ok) {
      _shop = result.shop ?? updated;
      auth.renameShop(_shop!.name);
      messenger.showSnackBar(SnackBar(content: Text(saved)));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ruleText(context, result.message ?? result.error ?? ''),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_shop == null) {
      if (_loading) {
        return LoadingWords(first: context.l10n.loadingShopDetails);
      }
      return ErrorState(
        title: context.l10n.shopDetailsCouldNotLoad,
        detail: switch (_loadError) {
          _noAccount => context.l10n.shopDetailsNoAccount,
          _notFound => context.l10n.shopDetailsNotFound,
          final other => other ?? '',
        },
        onRetry: _load,
      );
    }
    final l10n = context.l10n;
    Widget field(
      TextEditingController c,
      String label,
      String key, {
      TextInputType? keyboard,
      int lines = 1,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CountAbove(
        box: c,
        most: maxDigitsFor(key),
        child: NextWhenFull(
          digits: maxDigitsFor(key),
          controller: c,
          child: BigBox(
            controller: c,
            lines: lines,
            child: TextField(
              textInputAction: lines == 1
                  ? TextInputAction.next
                  : TextInputAction.newline,
              key: Key('shop-$key'),
              controller: c,
              keyboardType: keyboardFor(key) ?? keyboard,
              textCapitalization: capitalizationFor(key),
              maxLines: lines,
              inputFormatters: inputRuleFor(key),
              maxLength: maxDigitsFor(key),
              buildCounter: noCounter,
              decoration: InputDecoration(
                labelText: label,
                errorText: _errors[key],
              ),
            ),
          ),
        ),
      ),
    );
    return _Section(
      children: [
        BillTop(name: _name, address: _address, phone: _phone, gstin: _gstin),
        const SizedBox(height: 18),
        field(_name, l10n.shopName, 'name'),
        field(_phone, l10n.shopPhone, 'phone', keyboard: TextInputType.phone),
        field(_address, l10n.shopAddress, 'address', lines: 2),
        field(_gstin, l10n.shopGstin, 'gstin'),
        // The rate the shop's prices include. Bills show the CGST/SGST split
        // only with a GSTIN as well; used handsets are left out (margin
        // scheme). The accountant decides the rate, not the app.
        HelpTitle(
          text: l10n.gstRateTitle,
          help: l10n.gstRateHint,
          style: Theme.of(context).textTheme.titleSmall,
          size: 20,
          beside: true,
        ),
        const SizedBox(height: 4),
        ChoiceRow(
          values: const [0, 5, 18],
          selected: _gstRate,
          labelOf: (r) => r == 0 ? l10n.gstOff : '$r%',
          keyOf: (r) => Key('gst-$r'),
          onPicked: (r) => setState(() => _gstRate = r),
        ),
        const SizedBox(height: 12),
        BusyButton(
          key: const Key('shop-save'),
          busy: _saving,
          busyLabel: l10n.savingNow,
          onPressed: _save,
          icon: SolarIconsOutline.checkCircle,
          label: l10n.shopDetailsSave,
        ),
      ],
    );
  }
}

class _OptionSection extends StatelessWidget {
  const _OptionSection({
    required this.kind,
    required this.values,
    this.showTitle = false,
    this.addAtFoot = false,
  });

  /// The page has the Add box at its foot, so the list has none.
  final bool addAtFoot;

  final OptionKind kind;
  final OptionSet values;

  /// On a page with two lists (RAM and storage) each says which it is.
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.read<SettingsRepository>();
    return _Section(
      edge: addAtFoot ? const EdgeInsets.symmetric(horizontal: 16) : null,
      title: showTitle ? optionKindLabel(context, kind) : null,
      help: optionKindHint(context, kind),
      children: [
        _ListEditor(
          kindKey: kind.name,
          swatches: kind == OptionKind.colours,
          addAtFoot: addAtFoot,
          values: values.sorted,
          addHint: l10n.setAddNew,
          // An empty list is a real state, not a broken one: a shop may have
          // cleared it, and the next value typed into a form will refill it.
          empty: l10n.emptyWillStartAgain,
          onAdd: (v) => _addOption(context, kind, v),
          onRemove: (v) => _removeOption(context, kind, v),
          onRename: (old, now) => _renameIn(
            old: old,
            now: now,
            add: (v) => repo.addOption(kind, v),
            remove: (v) => repo.removeOption(kind, v),
          ),
        ),
      ],
    );
  }
}

/// THE PRE-DELIVERY CHECKLIST
///
/// The one list here whose **order matters**: it is the order somebody works
/// through a phone before handing it back, so it is moved rather than sorted.
///
/// The warning about two labels sharing a checkbox is shown here because this
/// is the only place the labels can be chosen, and it is the only place the
/// collision can be avoided.
class _ChecklistSection extends StatelessWidget {
  const _ChecklistSection({required this.items, required this.tests});

  final OptionSet items;

  /// The test picked for a line, by the line.
  final Map<String, String> tests;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = items.values;
    final entries = checklistEntries(values);
    const small = BoxConstraints(minWidth: 40, minHeight: 44);
    // Two labels that slug to the same key would have shared a checkbox.
    // `checklistEntries` resolves it, and saying so here is how an admin knows
    // why their two labels look the same.
    final collisions = <String>[
      for (final entry in entries)
        if (entry.key != checklistKey(entry.item)) entry.item,
    ];

    return _Section(
      children: [
        if (values.isEmpty)
          Text(
            // Stated plainly, because it quietly turns the gate off.
            context.l10n.checklistEmptyCharged,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          )
        else
          LinedCard(
            children: [
              for (var i = 0; i < values.length; i++) ...[
                if (i > 0) LinedCard.line,
                ListTile(
                  key: Key('checklist-${values[i]}'),
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 12, right: 4),
                  horizontalTitleGap: 10,
                  minLeadingWidth: 28,
                  leading: SizedBox(
                    width: 28,
                    height: 28,
                    child: FittedBox(child: SoftNumber('${i + 1}')),
                  ),
                  title: Text(values[i], style: theme.textTheme.bodyLarge),
                  subtitle: _testLine(context, values[i]),
                  onTap: () => _pickTest(context, values[i]),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: Key('checklist-up-${values[i]}'),
                        style: softIconLook(context),
                        constraints: small,
                        icon: const Icon(SolarIconsOutline.arrowUp, size: 20),
                        tooltip: context.l10n.moveUp,
                        onPressed: i == 0
                            ? null
                            : () => _move(context, values[i], i - 1),
                      ),
                      IconButton(
                        key: Key('checklist-down-${values[i]}'),
                        style: softIconLook(context),
                        constraints: small,
                        icon: const Icon(SolarIconsOutline.arrowDown, size: 20),
                        tooltip: context.l10n.moveDown,
                        onPressed: i == values.length - 1
                            ? null
                            : () => _move(context, values[i], i + 1),
                      ),
                      IconButton(
                        key: Key('checklist-remove-${values[i]}'),
                        style: softIconLook(context, danger: true),
                        constraints: small,
                        icon: const Icon(
                          SolarIconsOutline.closeCircle,
                          size: 20,
                        ),
                        tooltip: context.l10n.remove,
                        onPressed: () => _remove(context, values[i]),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        if (collisions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context.l10n.checklistCollisions(collisions.join(', ')),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 12),
        SettingAddField(
          hint: context.l10n.addACheck,
          fieldKey: 'add-checklist',
          onSubmit: (value) async {
            final repo = context.read<SettingsRepository>();
            final messenger = ScaffoldMessenger.of(context);
            final lang = Localizations.localeOf(context).languageCode;
            final l10n = context.l10n;
            final result = await whileBusy(
              context,
              repo.setChecklist([...values, value.trim()]),
            );
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  result.ok
                      ? l10n.addedValue(value)
                      : ruleTextIn(lang, result.error!),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// What a scanned checkup does with the line; tapping it changes that.
  Widget _testLine(BuildContext context, String item) {
    final test = handOverTestFor(item, tests);
    final hand = test == HandOverTest.byHand;
    return Padding(
      key: Key('checklist-test-$item'),
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        hand
            ? context.l10n.ckByHand
            : context.l10n.ckTicks(handOverTestLabel(context, test)),
        style: TextStyle(
          fontSize: 12.5,
          color: hand ? context.look.inkMuted : context.look.accentInk,
        ),
      ),
    );
  }

  Future<void> _pickTest(BuildContext context, String item) async {
    final repo = context.read<SettingsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final now = handOverTestFor(item, tests);
    final picked = await showInputSheet<HandOverTest>(
      context: context,
      builder: (sheet) => SingleChildScrollView(
        child: PickSheet(
          title: Text(sheet.l10n.ckPickTitle(item)),
          children: [
            for (final test in HandOverTest.values)
              ListTile(
                key: Key('pick-test-${test.name}'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(handOverTestLabel(sheet, test)),
                trailing: test == now
                    ? Icon(
                        SolarIconsBold.checkCircle,
                        color: sheet.look.accentInk,
                      )
                    : null,
                onTap: () => Navigator.of(sheet).pop(test),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == now || !context.mounted) return;
    final result = await whileBusy(
      context,
      repo.setChecklistTest(item, picked.name),
    );
    if (!result.ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, result.error!))),
      );
    }
  }

  Future<void> _move(BuildContext context, String item, int to) async {
    final repo = context.read<SettingsRepository>();
    await whileBusy(context, repo.moveChecklistItem(item, to));
  }

  Future<void> _remove(BuildContext context, String item) async {
    final repo = context.read<SettingsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final result = await repo.setChecklist([
      for (final v in items.values)
        if (v != item) v,
    ]);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.ok ? l10n.removedValue(item) : ruleTextIn(lang, result.error!),
        ),
      ),
    );
  }
}

/// Which label printer this phone uses. Kept on the phone (see
/// label_printer_prefs.dart): every phone in the shop can have its own.
class _LabelPrinterSection extends StatelessWidget {
  const _LabelPrinterSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    LabelPrinterPrefs? prefs;
    try {
      prefs = context.watch<LabelPrinterPrefs>();
    } on ProviderNotFoundException {
      prefs = null;
    }
    if (prefs == null) return const SizedBox.shrink();
    final p = prefs;
    final tspl = p.language == PrinterLanguage.tspl;

    return _Section(
      children: [
        TotalBox(
          child: Row(
            children: [
              const Icon(SolarIconsOutline.printer, color: GreenWhite.onNight),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name.isEmpty ? l10n.lpNone : p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.onNight,
                      ),
                    ),
                    if (p.address.isNotEmpty)
                      Text(
                        p.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TotalBox.small,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        WideButton(
          key: const Key('choose-printer'),
          compact: true,
          onPressed: () => choosePrinter(context, p),
          label: l10n.lpChoose,
        ),
        const SizedBox(height: 12),
        HelpTitle(
          text: l10n.lpLanguage,
          help: l10n.lpLanguageHint,
          style: Theme.of(context).textTheme.titleSmall,
          size: 20,
          beside: true,
        ),
        const SizedBox(height: 6),
        SegmentedButton<PrinterLanguage>(
          key: const Key('label-print-language'),
          segments: [
            ButtonSegment(
              value: PrinterLanguage.escpos,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.lpLangEscpos, maxLines: 1),
              ),
            ),
            ButtonSegment(
              value: PrinterLanguage.tspl,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.lpLangTspl, maxLines: 1),
              ),
            ),
          ],
          showSelectedIcon: false,
          selected: {p.language},
          onSelectionChanged: (s) => p.setLanguage(s.first),
        ),

        const SizedBox(height: 12),
        // ESC/POS label printers (PSF20) find the next sticker themselves;
        // any extra feed pushed the next print onto the following sticker.
        if (tspl) ...[
          Text(
            l10n.lpGap(p.gapMm.toStringAsFixed(1)),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            key: const Key('label-gap'),
            value: p.gapMm,
            min: 0,
            max: 6,
            divisions: 24,
            label: p.gapMm.toStringAsFixed(1),
            onChanged: (v) => p.setGap(v),
          ),
        ],
        if (tspl) ...[
          Text(
            '${l10n.lpDarkness}: ${p.darkness}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            value: p.darkness.toDouble(),
            min: kMinDarkness.toDouble(),
            max: kMaxDarkness.toDouble(),
            divisions: kMaxDarkness - kMinDarkness,
            label: '${p.darkness}',
            onChanged: (v) => p.setDarkness(v.round()),
          ),
        ],
        const SizedBox(height: 4),
        OutlinedButton.icon(
          key: const Key('print-test-label'),
          onPressed: () => _printTest(context),
          icon: const Icon(SolarIconsOutline.printer),
          label: Text(l10n.lpTest),
        ),
      ],
    );
  }

  /// "Printing…" over the screen while the label goes out.
  Future<void> _printTest(BuildContext context) => whileBusy(
    context,
    _sendTest(context),
    label: context.l10n.printingNow,
    onCancel: () {},
  );

  Future<void> _sendTest(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final printer = context.read<PrintServer>();
    final result = await printer.printLabel(
      const LabelPrintJob(
        number: 26000,
        title: 'Test label',
        subtitle: 'Shop Manager',
        price: 999,
      ),
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.sent ? l10n.lpTestSent : printErrorText(l10n, result.error!),
        ),
      ),
    );
  }
}

class _PublicWebAddressSection extends StatefulWidget {
  const _PublicWebAddressSection({required this.url});

  final String url;

  @override
  State<_PublicWebAddressSection> createState() =>
      _PublicWebAddressSectionState();
}

class _PublicWebAddressSectionState extends State<_PublicWebAddressSection> {
  late final _controller = TextEditingController(text: widget.url);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Section(
      children: [
        BigBox(
          controller: _controller,
          child: TextField(
            textInputAction: TextInputAction.next,
            key: const Key('public-web-address'),
            controller: _controller,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: l10n.publicWebAddress,
              hintText: 'https://your-shop.web.app',
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ),
        const SizedBox(height: 8),
        WideButton(
          key: const Key('save-public-web-address'),
          filled: true,
          onPressed: () async {
            final problem = webAddressProblem(_controller.text);
            setState(
              () =>
                  _error = problem == null ? null : ruleText(context, problem),
            );
            if (problem != null) return;
            final repo = context.read<SettingsRepository>();
            final messenger = ScaffoldMessenger.of(context);
            final lang = Localizations.localeOf(context).languageCode;
            final result = await whileBusy(
              context,
              repo.setPublicWebAddress(_controller.text),
            );
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  result.ok
                      ? l10n.publicWebAddressSaved
                      : ruleTextIn(lang, result.error!),
                ),
              ),
            );
          },
          label: l10n.saveAddress,
        ),
      ],
    );
  }
}

/// One free-text box that adds a value. Submitting clears it, so a second
/// value can go straight in.
class SettingAddField extends StatefulWidget {
  const SettingAddField({
    super.key,
    required this.hint,
    required this.fieldKey,
    required this.onSubmit,
    this.foot = false,
  });

  /// A black bar at the foot of the page, near the thumb.
  final bool foot;

  final String hint;
  final String fieldKey;
  final Future<void> Function(String value) onSubmit;

  @override
  State<SettingAddField> createState() => _AddFieldState();
}

class _AddFieldState extends State<SettingAddField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _controller.text.trim();
    // A blank value is never filed: an empty entry in a dropdown is a trap.
    if (value.isEmpty) return;
    _controller.clear();
    await widget.onSubmit(value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.foot) {
      return Material(
        color: GreenWhite.night,
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 7, 7, 7),
          child: Row(
            children: [
              Expanded(
                child: BigBox(
                  controller: _controller,
                  // Below the BigBox: the words grow while typing.
                  child: Builder(
                    builder: (context) {
                      final theme = Theme.of(context);
                      return TextField(
                        key: Key(widget.fieldKey),
                        controller: _controller,
                        textCapitalization: TextCapitalization.sentences,
                        cursorColor: GreenWhite.green,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: GreenWhite.onNight,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.hint,
                          hintStyle: theme.inputDecorationTheme.hintStyle
                              ?.copyWith(color: GreenWhite.onNightMuted),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (_) => _submit(),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              FilledButton.icon(
                key: Key('${widget.fieldKey}-go'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
                icon: const Icon(SolarIconsOutline.addCircle),
                label: Text(context.l10n.add),
                onPressed: _submit,
              ),
            ],
          ),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: BigBox(
            controller: _controller,
            child: TextField(
              key: Key(widget.fieldKey),
              controller: _controller,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: widget.hint, isDense: true),
              onSubmitted: (_) => _submit(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          key: Key('${widget.fieldKey}-go'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
          icon: const Icon(SolarIconsOutline.addCircle),
          label: Text(context.l10n.add),
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// One setting on its page. What it is for is said by the line under the
/// page's name and the question mark at the top (settings_help.dart).
class _Section extends StatelessWidget {
  const _Section({
    required this.children,
    this.title,
    this.help = '',
    this.edge,
  });

  final EdgeInsets? edge;

  final List<Widget> children;

  /// The page's top bar already names a single setting; a page holding two
  /// shows each one's name.
  final String? title;
  final String help;

  @override
  Widget build(BuildContext context) => Padding(
    padding: edge ?? const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: HelpTitle(text: title!, help: help, beside: true),
          ),
        ...children,
      ],
    ),
  );
}

/// THE LANGUAGE THE SHOP WORKS IN
///
/// Changed here, and it takes effect on the next frame — no restart, because
/// an owner trying Tamil wants to see Tamil, not to be told to close the app.
///
/// It belongs to the shop, not to the phone: the other till is reading the
/// same settings document and changes with it. That is deliberate. A till
/// where two staff see two different words for the same button is a till
/// where they cannot help each other.
class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.stored});

  /// What the shop has stored, which may be empty, and may be a language this
  /// build does not have — see `languages.dart`.
  final String stored;

  @override
  Widget build(BuildContext context) {
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final selected = resolveLanguage(
      stored: stored,
      device: device.languageCode,
    );

    return _Section(
      children: [
        LinedCard(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              child: LanguagePicker(
                selected: selected,
                // The section heading above already explains what this is.
                onChanged: (language) async {
                  final repo = context.read<SettingsRepository>();
                  final messenger = ScaffoldMessenger.of(context);
                  final result = await whileBusy(
                    context,
                    repo.setLanguage(codeOf(language)),
                  );
                  if (!context.mounted) return;
                  // Read after the save, so the confirmation is in the language
                  // that was just chosen rather than the one being left behind.
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        result.ok
                            ? context.l10n.languageSaved
                            : ruleText(context, result.error!),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Settings › Reminders: the morning summary on or off, and when.
class _RemindersSection extends StatelessWidget {
  const _RemindersSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ReminderPrefs? prefs;
    try {
      prefs = context.watch<ReminderPrefs>();
    } on ProviderNotFoundException {
      prefs = null;
    }
    final p = prefs;
    if (p == null) return const SizedBox.shrink();
    final format = MaterialLocalizations.of(context);
    const times = [480, 510, 540, 570, 600, 630, 660];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        LinedCard(
          children: [
            SwitchListTile(
              key: const Key('reminders-on'),
              contentPadding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
              title: Text(l10n.settingsReminders),
              value: p.on,
              onChanged: p.setOn,
            ),
            if (p.on) ...[
              LinedCard.line,
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.remindersAt,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    ChoiceRow<int>(
                      key: const Key('reminders-time'),
                      values: [
                        ...times,
                        if (!times.contains(p.minutes)) p.minutes,
                      ],
                      selected: p.minutes,
                      labelOf: (m) => format.formatTimeOfDay(
                        TimeOfDay(hour: m ~/ 60, minute: m % 60),
                      ),
                      keyOf: (m) => Key('reminders-at-$m'),
                      onPicked: p.setMinutes,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        LinedCard(
          children: [
            HelpSwitchRow(
              switchKey: const Key('reminders-alarms'),
              padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
              title: l10n.settingsRepairAlarms,
              help: l10n.settingsRepairAlarmsHelp,
              value: p.alarms,
              onChanged: p.setAlarms,
            ),
          ],
        ),
        const SizedBox(height: 10),
        const _SoundSwitch(),
        const SizedBox(height: 20),
        const PushCheck(),
        const SizedBox(height: 20),
        const NotificationCheck(),
      ],
    );
  }
}

/// The one switch for every click and buzz the app makes (see [ShopSound]).
class _SoundSwitch extends StatefulWidget {
  const _SoundSwitch();

  @override
  State<_SoundSwitch> createState() => _SoundSwitchState();
}

class _SoundSwitchState extends State<_SoundSwitch> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LinedCard(
      children: [
        HelpSwitchRow(
          switchKey: const Key('sounds-on'),
          padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
          title: l10n.settingsSounds,
          help: l10n.settingsSoundsHelp,
          value: ShopSound.enabled,
          onChanged: (on) {
            ShopSound.setEnabled(on);
            setState(() {});
            // Hear what it is like, right now.
            ShopSound.done();
          },
        ),
        HelpSwitchRow(
          switchKey: const Key('buzz-on'),
          padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
          title: l10n.settingsBuzz,
          help: l10n.settingsBuzzHelp,
          value: ShopBuzz.enabled,
          onChanged: (on) {
            ShopBuzz.setEnabled(on);
            setState(() {});
            // Feel what it is like, right now.
            ShopBuzz.move();
          },
        ),
      ],
    );
  }
}

/// MESSAGES WHEN THE APP IS CLOSED: IS IT WORKING?
///
/// Two things must be true for the owner's phone to buzz with the app closed:
/// this phone has signed up (it has a token on file), and the shop's server
/// has sent messages before (the server part was deployed and fired). This
/// says which of the two is missing, and how to test it properly: a person is
/// never sent news about what they did themselves.
class PushCheck extends StatelessWidget {
  const PushCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PushMessaging? push;
    try {
      push = context.watch<PushMessaging>();
    } on ProviderNotFoundException {
      push = null;
    }
    if (push == null) return const SizedBox.shrink();
    final last = push.serverLastSentAt;
    final theme = Theme.of(context);
    Widget line(bool good, String text, Key key) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            good
                ? SolarIconsOutline.checkCircle
                : SolarIconsOutline.dangerCircle,
            size: 20,
            color: good ? Colors.green.shade700 : Colors.orange.shade800,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, key: key)),
        ],
      ),
    );
    return Column(
      key: const Key('push-check'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HelpTitle(
          text: l10n.pushCheckTitle,
          help: l10n.pushNotYours,
          style: theme.textTheme.titleSmall,
          size: 20,
          beside: true,
        ),
        const SizedBox(height: 4),
        line(
          push.registered,
          push.registered ? l10n.pushPhoneYes : l10n.pushPhoneNo,
          const Key('push-phone'),
        ),
        line(
          last != null,
          last == null
              ? l10n.pushServerNever
              : l10n.pushServerLast(
                  MaterialLocalizations.of(context).formatMediumDate(last),
                ),
          const Key('push-server'),
        ),
      ],
    );
  }
}

/// WHAT THIS PHONE WILL ACTUALLY DO
///
/// Reminders and alarms are only as good as the phone's permission for them:
/// "notifications allowed", "alarms at the exact minute", and (on many
/// phones) the battery saver leaving the app alone. This shows each, with a
/// button to fix it, and two tests — a notification now and an alarm in one
/// minute — so a person can hear that it works instead of finding out when a
/// repair goes late.
class NotificationCheck extends StatefulWidget {
  const NotificationCheck({super.key});

  @override
  State<NotificationCheck> createState() => _NotificationCheckState();
}

class _NotificationCheckState extends State<NotificationCheck>
    with WidgetsBindingObserver {
  PhoneReminders? _phone;
  bool? _allowed;
  bool? _exact;
  bool? _full;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    try {
      _phone = context.read<PhoneReminders>();
    } on ProviderNotFoundException {
      _phone = null;
    }
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the phone's settings: look again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final phone = _phone;
    if (phone == null) return;
    final allowed = await phone.enabled();
    final exact = await phone.exactAllowed();
    final full = await phone.fullScreenAllowed();
    if (!mounted) return;
    setState(() {
      _full = full;
      _allowed = allowed;
      _exact = exact;
    });
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = context.shopColors;
    final phone = _phone;
    Widget row(bool? ok, String text, {Widget? action}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ok == null
                    ? SolarIconsOutline.hourglass
                    : ok
                    ? SolarIconsBold.checkCircle
                    : SolarIconsOutline.dangerCircle,
                color: ok == true ? c.good : (ok == null ? null : c.stop),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
            ],
          ),
          if (action != null)
            Padding(padding: const EdgeInsets.only(top: 8), child: action),
        ],
      ),
    );
    Widget where(String text) => Padding(
      padding: const EdgeInsets.only(left: 34, bottom: 6),
      child: Text(text, style: theme.textTheme.bodySmall),
    );
    return Card(
      key: const Key('notification-check'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HelpTitle(
              text: l10n.notifCheckTitle,
              help: phone == null ? '' : l10n.notifAskedAtOpen,
              beside: true,
            ),
            const SizedBox(height: 4),
            if (phone == null)
              Text(l10n.notifUnavailable)
            else ...[
              row(
                _allowed,
                _allowed == false ? l10n.notifBlocked : l10n.notifAllowed,
                action: _allowed == false
                    ? Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              key: const Key('notif-allow'),
                              onPressed: () async {
                                await phone.askPermission();
                                await _refresh();
                                // Said "Don't allow" before: the phone will
                                // not ask again, so go to its own settings.
                                if (_allowed == false) {
                                  await phone.openPhoneSettings();
                                }
                              },
                              child: Text(l10n.notifAllowButton),
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
              if (_allowed == false) where(l10n.notifWhereNotif),
              row(
                _exact,
                _exact == false ? l10n.notifExactOff : l10n.notifExactOn,
                action: _exact == false
                    ? OutlinedButton(
                        key: const Key('notif-exact'),
                        onPressed: () async {
                          await phone.askExactNow();
                          await _refresh();
                        },
                        child: Text(l10n.notifExactButton),
                      )
                    : null,
              ),
              if (_exact == false) where(l10n.notifWhereExact),
              row(
                _full,
                _full == false ? l10n.notifFullOff : l10n.notifFullOn,
                action: _full == false
                    ? OutlinedButton(
                        key: const Key('notif-full'),
                        onPressed: () async {
                          await phone.askFullScreen();
                          await _refresh();
                        },
                        child: Text(l10n.notifFullButton),
                      )
                    : null,
              ),
              // The phone test below shows a notification made on this phone;
              // it says nothing about the server. This line does.
              if (_push(context) case final push?)
                row(
                  push.active ? true : (push.registered ? null : false),
                  push.active
                      ? l10n.notifPushOn
                      : (push.registered
                            ? l10n.notifPushWaiting
                            : l10n.notifPushOff),
                ),
              const SizedBox(height: 4),
              HelpTitle(
                text: l10n.notifBatteryTitle,
                help: '${l10n.notifBatteryNote}\n\n${l10n.notifWhereBattery}',
                style: theme.textTheme.titleSmall,
                size: 20,
                beside: true,
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('notif-open-settings'),
                onPressed: phone.openPhoneSettings,
                child: Text(l10n.notifOpenSettings),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('notif-test-now'),
                onPressed: () async {
                  await phone.showNow(
                    PlannedReminder(
                      id: 3,
                      at: DateTime.now(),
                      kind: ReminderKind.assigned,
                      title: l10n.notifTestTitle,
                      body: l10n.notifTestBody,
                      route: '/admin/settings',
                    ),
                  );
                },
                child: Text(l10n.notifTestNow),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('notif-test-alarm'),
                onPressed: () async {
                  final title = l10n.notifTestAlarmTitle;
                  final body = l10n.notifTestAlarmBody;
                  final ok = await phone.scheduleTestAlarm(
                    title: title,
                    body: body,
                  );
                  if (!mounted) return;
                  _say(ok ? l10n.notifTestAlarmSet : l10n.notifTestAlarmFail);
                },
                child: Text(l10n.notifTestAlarm),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// This phone's push registration; null where none is provided (tests).
PushMessaging? _push(BuildContext context) {
  try {
    return context.watch<PushMessaging>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Whether this build has attendance at all (its repository is provided).
bool _hasAttendance(BuildContext context) {
  try {
    context.read<AttendanceRepository>();
    return true;
  } on ProviderNotFoundException {
    return false;
  }
}
