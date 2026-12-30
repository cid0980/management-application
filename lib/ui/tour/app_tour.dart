import 'package:solar_icons/solar_icons.dart';

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/form_look.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/nav.dart';
import '../../data/demo_stores.dart';
import '../../data/service_repository.dart';
import '../../domain/service/order_state.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../shell/keyboard_release.dart';
import '../widgets/input_sheet.dart';
import '../theme/green_white.dart';
import '../theme/shop_icons.dart';

/// THE APP TOURS
///
/// One tour per part of the shop — getting around, taking in a repair,
/// buying a phone, making a bill, customers, products, enquiries, money,
/// labels and search, the team, settings. A tour dims the screen except the
/// real button or box it is talking about and says what it is for, with
/// Next, Back and Skip.
///
/// The tours that show a form fill it in themselves, with practice data:
/// the tour taps the buttons and types into the boxes while you watch. For
/// the whole of a tour the app runs on practice records (demo_stores.dart),
/// so whatever it types or saves never reaches the shop's database, and the
/// shop's own records are back the moment it ends.
///
/// Every page's ? button runs the tour for that page; Settings › Help › App
/// tour lists them all; the first time anyone signs in on a phone, Getting
/// around is offered once.

/// Something a tour does before showing a step: open a form, type into it.
typedef TourAct = Future<void> Function(TourDriver d);

/// One thing to point at, and what to say about it.
class TourStep {
  const TourStep(
    this.target,
    this.title,
    this.body, {
    this.route,
    this.act,
    this.showWhenMissing = false,
  });

  /// The key of the widget to light up; null for a card in the middle.
  final String? target;
  final String title;
  final String body;

  /// The page to be on for this step, gone to first.
  final String? route;

  /// Done before the step is shown, while the screen is not dimmed.
  final TourAct? act;

  /// Shown as a card in the middle when [target] is not on the page, rather
  /// than passed over: for a step that still has something to say there
  /// (Settings, to staff, who have no Settings row).
  final bool showWhenMissing;
}

/// One tour: a part of the shop, start to end.
class TourChapter {
  const TourChapter({
    required this.id,
    required this.icon,
    required this.title,
    required this.blurb,
    required this.steps,
    this.pages = const [],
  });

  final String id;
  final IconData icon;
  final String title;
  final String blurb;
  final List<TourStep> steps;

  /// The pages whose ? button runs this tour (the path starts with one).
  final List<String> pages;
}

/// Getting around: what each page is for. Offered on first sign-in.
TourChapter gettingAround(AppLocalizations l) => TourChapter(
  id: 'around',
  icon: SolarIconsOutline.compass,
  title: l.tourChAroundTitle,
  blurb: l.tourChAroundBlurb,
  // The profile is opened from the My day card, which this tour shows.
  pages: const ['/dashboard', '/more', '/profile'],
  steps: [
    TourStep(null, l.tourWelcomeTitle, l.tourWelcomeBody, route: '/dashboard'),
    TourStep('home-search', l.tourSearchTitle, l.tourSearchBody),
    TourStep('home-today', l.tourTodayTitle, l.tourTodayBody),
    // The phone's home-screen widget shows this card's figures without
    // opening the app — told here, or nobody finds it.
    TourStep('home-today', l.tourWidgetTitle, l.tourWidgetBody),
    TourStep('home-actions', l.tourActionsTitle, l.navTourActionsBody),
    TourStep('home-queue', l.tourQueueTitle, l.tourQueueBody),
    TourStep('nav-bar', l.tourNavTitle, l.tourNavBody),
    TourStep(
      'mobiles-tabs',
      l.tourStockTabsTitle,
      l.tourStockTabsBody,
      route: '/inventory/second-hand',
    ),
    TourStep('mobiles-buy', l.tourBuyTitle, l.tourBuyBody),
    TourStep(
      'repairs-tabs',
      l.tourRepairsTitle,
      l.tourRepairsBody,
      route: '/service',
    ),
    TourStep('repairs-new', l.tourNewRepairTitle, l.tourNewRepairBody),
    TourStep('sales-tabs', l.tourBillsTitle, l.tourBillsBody, route: '/sales'),
    TourStep('sales-new', l.tourNewBillTitle, l.tourNewBillBody),
    TourStep('my-day-card', l.tourMyDayTitle, l.tourMyDayBody, route: '/more'),
    TourStep(
      'more-/admin/settings',
      l.tourSettingsTitle,
      l.tourSettingsBody,
      route: '/more',
      // Staff have no Settings row: they are still told it is there.
      showWhenMissing: true,
    ),
    TourStep(null, l.tourDoneTitle, l.tourDoneBody),
  ],
);

/// Every tour, Getting around first.
List<TourChapter> tourChapters(AppLocalizations l) => [
  gettingAround(l),
  TourChapter(
    id: 'repair',
    icon: SolarIconsOutline.sledgehammer,
    title: l.tourChRepairTitle,
    blurb: l.tourChRepairBlurb,
    pages: const ['/service'],
    steps: [
      TourStep(
        'repairs-tabs',
        l.tourRepair1T,
        l.tourRepair1B,
        route: '/service',
      ),
      TourStep('repairs-new', l.tourRepair2T, l.tourRepair2B),
      TourStep(
        'service-customerSearch',
        l.tourRepair3T,
        l.tourRepair3B,
        act: (d) async {
          await d.tap('repairs-new');
          await d.type('service-customerSearch', '9876500001');
        },
      ),
      TourStep(
        'service-new-name',
        l.tourRepair4T,
        l.tourRepair4B,
        act: (d) async {
          // The list under the search closed with the keyboard, after the
          // step before: typed again to bring back its "+ Add".
          await d.type('service-customerSearch', '9876500001');
          await d.tap('service-add-customer');
          await d.type('service-new-name', 'Karthik');
        },
      ),
      TourStep(
        'service-condition',
        l.tourRepairWorksT,
        l.tourRepairWorksB,
        act: (d) async {
          await d.tap('service-new-save');
        },
      ),
      TourStep(
        'service-brand',
        l.tourRepair5T,
        l.tourRepair5B,
        act: (d) async {
          // Brand and model open once this is answered.
          await d.tap('intake-works');
          await d.tap('option-brand-Samsung');
        },
      ),
      TourStep(
        'service-model',
        l.tourRepair6T,
        l.tourRepair6B,
        act: (d) async {
          await d.tap('option-model-Galaxy A54');
        },
      ),
      TourStep(
        'service-imei',
        l.tourRepair7T,
        l.tourRepair7B,
        act: (d) async {
          await d.type('service-imei', '354879104523682');
        },
      ),
      TourStep(
        'service-lockType',
        l.tourRepair8T,
        l.tourRepair8B,
        act: (d) async {
          // The form's second step: lock and issues.
          await d.tap('step-1');
          await d.tap('option-lock-PIN');
          // The code is in a small form over the form: Done, or the steps
          // after this one point at what is behind it.
          await d.type('service-lockValue', '4417');
          await d.tap('lock-done');
        },
      ),
      TourStep(
        'service-complaintFind',
        l.tourRepair9T,
        l.tourRepair9B,
        act: (d) async {
          await d.tap('option-complaint-Not charging');
        },
      ),
      TourStep('form-close', l.tourRepairDraftT, l.tourRepairDraftB),
      TourStep(
        'service-estimatedPrice',
        l.tourRepair10T,
        l.tourRepair10B,
        act: (d) async {
          // The third step: money and dates.
          await d.tap('step-2');
          await d.type('service-estimatedPrice', '1500');
        },
      ),
      TourStep('service-expectedAt', l.tourRepair11T, l.tourRepair11B),
      TourStep('form-more', l.tourRepairAnotherT, l.tourRepairAnotherB),
      TourStep('service-save', l.tourRepair12T, l.tourRepair12B),
      TourStep(
        'repair-status',
        l.tourRepair13T,
        l.tourRepair13B,
        act: (d) async {
          await d.close();
          await d.go('/service/so-1');
        },
      ),
      TourStep('repair-actions', l.tourRepair14T, l.tourRepair14B),
      TourStep('handover-card', l.tourRepair15T, l.tourRepair15B),
      TourStep(
        'handover-count',
        l.tourRepair16T,
        l.tourRepair16B,
        act: (d) async {
          // The checklist card opens the hand-over page once the job is
          // Ready (flow review #13), so the practice job is made Ready first.
          await d.practiceReady('so-1');
          await d.tap('handover-card');
        },
      ),
    ],
  ),
  TourChapter(
    id: 'buy',
    icon: SolarIconsOutline.cameraAdd,
    title: l.tourChBuyTitle,
    blurb: l.tourChBuyBlurb,
    pages: const ['/inventory/second-hand'],
    steps: [
      TourStep(
        'mobiles-buy',
        l.tourBuy1T,
        l.tourBuy1B,
        route: '/inventory/second-hand',
      ),
      TourStep(
        'purchase-cameIn',
        l.tourBuyWorksT,
        l.tourBuyWorksB,
        act: (d) async {
          await d.tap('mobiles-buy');
        },
      ),
      TourStep(
        'purchase-sellerSearch',
        l.tourBuy2T,
        l.tourBuy2B,
        act: (d) async {
          await d.tap('intake-works');
          await d.type('purchase-sellerSearch', 'Ramesh');
        },
      ),
      TourStep(
        'purchase-brand',
        l.tourBuy3T,
        l.tourBuy3B,
        act: (d) async {
          await d.tap('step-1');
          await d.tap('option-brand-Samsung');
        },
      ),
      TourStep(
        'purchase-rom',
        l.tourBuy4T,
        l.tourBuy4B,
        act: (d) async {
          await d.tap('option-model-Galaxy A54');
          await d.tap('option-ram-8GB');
          await d.tap('option-rom-128GB');
        },
      ),
      TourStep(
        'purchase-imei',
        l.tourBuy5T,
        l.tourBuy5B,
        act: (d) async {
          await d.type('purchase-imei', '354879104523682');
        },
      ),
      TourStep('form-close', l.tourBuyDraftT, l.tourBuyDraftB),
      TourStep(
        'purchase-grade',
        l.tourBuy6T,
        l.tourBuy6B,
        act: (d) async {
          await d.tap('step-2');
        },
      ),
      TourStep(
        'purchase-profit',
        l.tourBuy7T,
        l.tourBuy7B,
        act: (d) async {
          await d.tap('step-3');
          await d.type('purchase-purchasePrice', '12000');
          await d.type('purchase-askingPrice', '15500');
        },
      ),
      TourStep(
        'photo-front',
        l.tourBuy8T,
        l.tourBuy8B,
        act: (d) async {
          await d.tap('step-4');
        },
      ),
      TourStep(
        'signature-pad',
        l.tourBuySignT,
        l.tourBuySignB,
        act: (d) async {
          await d.tap('step-5');
        },
      ),
      TourStep('form-more', l.tourBuyAnotherT, l.tourBuyAnotherB),
      TourStep(
        'sell-make-bill',
        l.tourBuy9T,
        l.tourBuy9B,
        act: (d) async {
          await d.close();
          await d.go('/inventory/second-hand/sh-1');
        },
      ),
    ],
  ),
  TourChapter(
    id: 'bill',
    icon: SolarIconsOutline.billList,
    title: l.tourChBillTitle,
    blurb: l.tourChBillBlurb,
    pages: const ['/sales'],
    steps: [
      TourStep('sales-tabs', l.tourBill1T, l.tourBill1B, route: '/sales'),
      TourStep(
        'sale-customerSearch',
        l.tourBill2T,
        l.tourBill2B,
        act: (d) async {
          await d.tap('sales-new');
          await d.type('sale-customerSearch', '9876543210');
          await d.tap('sale-add-customer');
          await d.type('sale-new-name', 'Ravi');
          await d.tap('sale-new-save');
        },
      ),
      TourStep(
        'pick-stock-search',
        l.tourBillStockT,
        l.tourBillStockB,
        act: (d) async {
          await d.tap('sale-add-stock');
        },
      ),
      TourStep(
        'sale-add-product',
        l.tourBill3T,
        l.tourBill3B,
        act: (d) async {
          // A phone from the practice stock goes on the bill.
          await d.tap('pick-sh-1');
        },
      ),
      TourStep(
        'sale-method',
        l.tourBill4T,
        l.tourBill4B,
        act: (d) async {
          // The bill's second step: the payment.
          await d.tap('step-1');
          await d.tap('sale-method-UPI');
        },
      ),
      TourStep('sale-paid', l.tourBill5T, l.tourBill5B),
      TourStep('sale-complete', l.tourBill6T, l.tourBill6B),
      TourStep(
        'bill-actions',
        l.tourBill7T,
        l.tourBill7B,
        act: (d) async {
          await d.close();
          await d.go('/sales/demo-s3');
        },
      ),
    ],
  ),
  TourChapter(
    id: 'customers',
    icon: SolarIconsOutline.usersGroupRounded,
    title: l.tourChCustomersTitle,
    blurb: l.tourChCustomersBlurb,
    pages: const ['/customers', '/admin/import-contacts'],
    steps: [
      TourStep(
        'customer-search',
        l.tourCustomers1T,
        l.tourCustomers1B,
        route: '/customers',
      ),
      TourStep(
        'customer-phone',
        l.tourCustomers2T,
        l.tourCustomers2B,
        act: (d) async {
          await d.tap('customers-new');
          await d.type('customer-phone', '9000012345');
          await d.type('customer-name', 'Meena');
        },
      ),
      TourStep(
        null,
        l.tourCustomers3T,
        l.tourCustomers3B,
        act: (d) async {
          await d.close();
          await d.go('/customers/c-1');
        },
      ),
      TourStep(
        'import-paste',
        l.tourImportT,
        l.tourImportB,
        route: '/admin/import-contacts',
      ),
    ],
  ),
  TourChapter(
    id: 'products',
    icon: SolarIconsOutline.boxMinimalistic,
    title: l.tourChProductsTitle,
    blurb: l.tourChProductsBlurb,
    pages: const ['/products'],
    steps: [
      TourStep(
        'product-search',
        l.tourProducts1T,
        l.tourProducts1B,
        route: '/products',
      ),
      TourStep(
        'send-order-list',
        l.tourProducts2T,
        l.tourProducts2B,
        // The button is on the "To order" tab only.
        act: (d) async {
          await d.tap('products-tab-toOrder');
        },
      ),
      TourStep(
        'product-name',
        l.tourProducts3T,
        l.tourProducts3B,
        act: (d) async {
          await d.tap('products-new');
          await d.type('product-name', 'Tempered glass');
          await d.type('product-sellingPrice', '250');
        },
      ),
      TourStep(
        'product-actions',
        l.tourProducts4T,
        l.tourProducts4B,
        act: (d) async {
          await d.close();
          await d.go('/products/p-1');
        },
      ),
    ],
  ),
  TourChapter(
    id: 'enquiries',
    icon: SolarIconsOutline.chatRoundDots,
    title: l.tourChEnquiriesTitle,
    blurb: l.tourChEnquiriesBlurb,
    pages: const ['/enquiries'],
    steps: [
      TourStep(
        'enquiry-search',
        l.tourEnquiries1T,
        l.tourEnquiries1B,
        route: '/enquiries',
      ),
      TourStep(
        'enquiry-question',
        l.tourEnquiries2T,
        l.tourEnquiries2B,
        act: (d) async {
          await d.tap('enquiries-new');
          await d.type('enquiry-customerSearch', '9123400000');
          await d.tap('enquiry-add-customer');
          await d.type('enquiry-new-name', 'Suresh');
          await d.tap('enquiry-new-save');
          await d.tap('about-Second-hand handset');
          await d.type('enquiry-question', 'iPhone 13 under 30,000');
        },
      ),
      TourStep(
        'enquiry-actions',
        l.tourEnquiries3T,
        l.tourEnquiries3B,
        act: (d) async {
          await d.close();
          await d.go('/enquiries/enq-1');
        },
      ),
    ],
  ),
  TourChapter(
    id: 'money',
    icon: SolarIconsOutline.chart,
    title: l.tourChMoneyTitle,
    blurb: l.tourChMoneyBlurb,
    pages: const [
      '/reports',
      '/due-payments',
      '/expenses',
      '/suppliers',
      '/outside-labour',
    ],
    steps: [
      TourStep(
        'report-periods',
        l.tourMoney1T,
        l.tourMoney1B,
        route: '/reports',
      ),
      TourStep(
        'report-how-paid',
        l.tourMoney2T,
        l.tourMoney2B,
        act: (d) async {
          await d.tap('report-tab-money');
          await _sweepFor('report-how-paid');
        },
      ),
      TourStep('share-report', l.tourMoney3T, l.tourMoney3B),
      TourStep(null, l.tourMoney4T, l.tourMoney4B, route: '/due-payments'),
      TourStep(
        null,
        l.tourMoneyOutsideT,
        l.tourMoneyOutsideB,
        route: '/outside-labour',
      ),
      TourStep(
        'expenses-totals',
        l.tourMoney5T,
        l.tourMoney5B,
        route: '/expenses',
      ),
      TourStep(
        'expense-kind',
        l.tourMoney6T,
        l.tourMoney6B,
        act: (d) async {
          await d.tap('expenses-new');
          await d.type('expense-amount', '60');
          await d.tap('expense-kind-Tea & food');
        },
      ),
      TourStep(
        'report-money-out',
        l.tourMoney7T,
        l.tourMoney7B,
        act: (d) async {
          await d.close();
          await d.go('/reports');
          await d.tap('report-tab-money');
          await _sweepFor('report-money-out');
        },
      ),
    ],
  ),
  TourChapter(
    id: 'labels',
    icon: ShopIcons.scan,
    title: l.tourChLabelsTitle,
    blurb: l.tourChLabelsBlurb,
    pages: const ['/scanner', '/admin/labels', '/search', '/assistant'],
    steps: [
      TourStep(
        'global-search',
        l.tourLabels1T,
        l.tourLabels1B,
        route: '/search',
      ),
      TourStep('chat-box', l.tourChatT, l.tourChatB, route: '/assistant'),
      TourStep(
        'scan-camera',
        l.tourLabels2T,
        l.tourLabels2B,
        route: '/scanner',
      ),
      TourStep(
        'label-search',
        l.tourLabels3T,
        l.tourLabels3B,
        route: '/admin/labels',
      ),
    ],
  ),
  TourChapter(
    id: 'team',
    icon: SolarIconsOutline.usersGroupRounded,
    title: l.tourChTeamTitle,
    blurb: l.tourChTeamBlurb,
    pages: const [
      '/admin/staff',
      '/admin/tasks',
      '/tasks',
      '/admin/ratings',
      '/my-wallet',
    ],
    steps: [
      TourStep(null, l.tourTeam1T, l.tourTeam1B, route: '/admin/staff'),
      TourStep('staff-invite', l.tourTeamInviteT, l.tourTeamInviteB),
      TourStep('tasks-new', l.tourTeam2T, l.tourTeam2B, route: '/admin/tasks'),
      TourStep(
        'ratings-average',
        l.tourTeam3T,
        l.tourTeam3B,
        route: '/admin/ratings',
      ),
    ],
  ),
  TourChapter(
    id: 'owed',
    icon: SolarIconsOutline.banknote,
    title: l.tourChOwedTitle,
    blurb: l.tourChOwedBlurb,
    pages: const ['/owed-to-sellers'],
    steps: [
      TourStep(null, l.tourOwed1T, l.tourOwed1B, route: '/owed-to-sellers'),
      TourStep(null, l.tourOwed2T, l.tourOwed2B(l.moreButton, l.paySeller)),
    ],
  ),
  TourChapter(
    id: 'attendance',
    icon: SolarIconsOutline.calendarMark,
    title: l.tourChAttTitle,
    blurb: l.tourChAttBlurb,
    pages: const ['/attendance'],
    steps: [
      TourStep(null, l.tourAtt1T, l.tourAtt1B, route: '/attendance'),
      TourStep(null, l.tourAtt2T, l.tourAtt2B),
      TourStep(null, l.tourAtt3T, l.tourAtt3B(l.attRequests)),
    ],
  ),
  TourChapter(
    id: 'printer',
    icon: SolarIconsOutline.printer,
    title: l.tourChPrinterTitle,
    blurb: l.tourChPrinterBlurb,
    pages: const ['/label-printer'],
    steps: [
      TourStep(
        'choose-printer',
        l.tourPrinter1T,
        l.tourPrinter1B,
        route: '/label-printer',
      ),
    ],
  ),
  TourChapter(
    id: 'settings',
    icon: SolarIconsOutline.settings,
    title: l.tourChSettingsTitle,
    blurb: l.tourChSettingsBlurb,
    pages: const ['/admin/settings'],
    steps: [
      TourStep(
        'settings-tour',
        l.tourSettings1T,
        l.tourSettings1B,
        route: '/admin/settings/group/app',
      ),
      TourStep(
        'settings-brands',
        l.tourSettings2T,
        l.tourSettings2B,
        route: '/admin/settings/group/lists',
      ),
      TourStep(
        'settings-printer',
        l.tourSettings3T,
        l.tourSettings3B,
        route: '/admin/settings/group/printing',
      ),
      TourStep(
        'settings-web',
        l.tourSettings4T,
        l.tourSettings4B,
        route: '/admin/settings/group/customers',
      ),
    ],
  ),
];

/// Whether the tour has been offered on this phone. Kept on the phone, not
/// the shop: each person holding a phone is offered it once.
class TourPrefs {
  // v2: v1 could be used up by the offer that showed before login, so a
  // phone that never really saw it is offered it once more.
  static const _key = 'tour.offered.v2';

  Future<bool> offered() async {
    try {
      return await SharedPreferencesAsync().getBool(_key) ?? false;
    } catch (_) {
      // No storage to ask: better not to nag on every start.
      return true;
    }
  }

  Future<void> markOffered() async {
    try {
      await SharedPreferencesAsync().setBool(_key, true);
    } catch (_) {
      // Not stored: it may be offered once more. Harmless.
    }
  }
}

/// The first-run offer: "New here? Take a one-minute tour" — once per phone.
Future<void> offerTourOnce(BuildContext context, TourPrefs prefs) async {
  if (await prefs.offered()) return;
  // Gone already (signed out, page changed): not offered, so not used up.
  if (!context.mounted) return;
  await prefs.markOffered();
  if (!context.mounted) return;
  final l10n = context.l10n;
  final go = await showInputSheet<bool>(
    context: context,
    builder: (sheet) => InputSheet(
      title: Text(l10n.tourOfferTitle),
      content: Text(l10n.tourOfferBody),
      actions: [
        TextButton(
          key: const Key('tour-later'),
          onPressed: () => Navigator.of(sheet).pop(false),
          child: Text(l10n.tourOfferLater),
        ),
        FilledButton(
          key: const Key('tour-start'),
          onPressed: () => Navigator.of(sheet).pop(true),
          child: Text(l10n.tourOfferStart),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) await runAppTour(context);
}

/// Getting around, from the start.
Future<void> runAppTour(BuildContext context) =>
    runTour(context, gettingAround(context.l10n));

/// Settings › Help › App tour, and More › App tours: every tour, to pick
/// one. [canOpen] leaves out a tour of pages this person cannot open
/// (staff have no Settings, Team or Reports).
Future<void> showTourMenu(
  BuildContext context, {
  bool Function(String path)? canOpen,
}) async {
  final chapters = [
    for (final c in tourChapters(context.l10n))
      if (canOpen == null || c.pages.every(canOpen)) c,
  ];
  final id = await showInputSheet<String>(
    context: context,
    builder: (sheet) => PickSheet(
      title: Text(context.l10n.tourMenuTitle),
      children: [
        for (final c in chapters)
          ListTile(
            key: Key('tour-chapter-${c.id}'),
            leading: Icon(c.icon),
            title: Text(c.title),
            subtitle: Text(c.blurb),
            trailing: const Icon(SolarIconsOutline.playCircle),
            onTap: () => Navigator.of(sheet).pop(c.id),
          ),
      ],
    ),
  );
  if (id == null || !context.mounted) return;
  await runTour(context, chapters.firstWhere((c) => c.id == id));
}

/// The tour whose page [path] is: the longest of its page paths that [path]
/// is, or is under. Null when no tour covers it.
TourChapter? tourForPage(AppLocalizations l, String path) {
  TourChapter? best;
  var bestLength = -1;
  for (final c in tourChapters(l)) {
    for (final p in c.pages) {
      if ((path == p || path.startsWith('$p/')) && p.length > bestLength) {
        best = c;
        bestLength = p.length;
      }
    }
  }
  return best;
}

/// The ? button: the tour for the page at [path], or the list of tours when
/// no tour covers it.
Future<void> runTourHere(BuildContext context, String path) async {
  final chapter = tourForPage(context.l10n, path);
  if (chapter == null) return showTourMenu(context);
  await runTour(context, chapter);
}

enum _Move { next, back, skip }

class _View {
  const _View({
    required this.step,
    required this.hole,
    required this.index,
    required this.total,
    required this.canBack,
  });

  final TourStep step;
  final Rect? hole;
  final int index;
  final int total;
  final bool canBack;
}

/// Tests only: told each step as it is shown, and whether its highlight
/// found what it points at. A step with a target and no highlight is a card
/// floating in the middle with nothing lit — what the tour audit test hunts.
@visibleForTesting
void Function(TourChapter chapter, int index, TourStep step, bool lit)?
debugOnTourStep;

/// Runs [chapter] from its first step, on practice data, and goes back to
/// the page it was started from.
Future<void> runTour(BuildContext context, TourChapter chapter) async {
  final router = GoRouter.of(context);
  final overlay = Overlay.of(context, rootOverlay: true);
  final rootNavigator = Navigator.of(context, rootNavigator: true);
  TourSandbox? sandbox;
  try {
    sandbox = context.read<TourSandbox>();
  } on ProviderNotFoundException {
    sandbox = null;
  }
  final start = currentUri(router).toString();
  final steps = chapter.steps;
  final view = ValueNotifier<_View?>(null);
  final driving = ValueNotifier<bool>(false);
  Completer<_Move>? waiting;
  void move(_Move m) {
    final w = waiting;
    if (w != null && !w.isCompleted) w.complete(m);
  }

  final driver = TourDriver._(router, rootNavigator);
  final entry = OverlayEntry(
    // Above every page, so it brings the pages' colours with it.
    builder: (_) => GreenWhitePage(
      child: _TourLayer(
        view: view,
        driving: driving,
        practice: sandbox != null,
        onMove: move,
      ),
    ),
  );
  overlay.insert(entry);
  // Practice records in, before the first page is shown.
  sandbox?.enter();
  await _settle(const Duration(milliseconds: 200));
  var i = 0;
  var cameBack = false;
  var goingBack = false;
  try {
    while (i < steps.length) {
      final step = steps[i];
      if (!cameBack) {
        final route = step.route;
        if (route != null && currentUri(router).path != Uri.parse(route).path) {
          view.value = null;
          driving.value = true;
          await driver.go(route);
        }
        final act = step.act;
        if (act != null) {
          view.value = null;
          driving.value = true;
          try {
            await act(driver);
          } catch (_) {
            // A step that could not be acted out is still explained.
          }
        }
        // Typing opened the keyboard: closed before anything is measured,
        // or it covers the card's buttons and the lit part ends up where
        // the box used to be.
        await _closeKeyboard();
        driving.value = false;
      }
      cameBack = false;
      final hole = await _holeFor(step.target);
      if (debugOnTourStep != null) {
        // Tests only: the tour's own dim layer out of the way, so the check
        // below sees what is really on top of the app.
        view.value = null;
        driving.value = true;
        await WidgetsBinding.instance.endOfFrame;
        final window = WidgetsBinding.instance.platformDispatcher.views.first;
        final screen =
            Offset.zero & (window.physicalSize / window.devicePixelRatio);
        debugOnTourStep!(
          chapter,
          i,
          step,
          step.target == null ||
              (hole != null &&
                  hole.width >= 8 &&
                  hole.height >= 8 &&
                  screen.overlaps(hole) &&
                  _onTop(step.target!, hole, window.viewId)),
        );
        driving.value = false;
      }
      // What this step points at is not on the page (the page changed: a
      // button moved, renamed or folded away). The step is passed over in
      // the direction the person was going, never shown as a card pointing
      // at nothing. The tour audit test still names it, so it gets fixed.
      if (step.target != null && hole == null && !step.showWhenMissing) {
        if (goingBack && i > 0) {
          i -= 1;
          cameBack = true;
        } else {
          goingBack = false;
          i += 1;
        }
        continue;
      }
      waiting = Completer<_Move>();
      view.value = _View(
        step: step,
        hole: hole,
        index: i,
        total: steps.length,
        canBack: i > 0 && step.act == null && step.route == null,
      );
      final m = await waiting.future;
      if (m == _Move.skip) break;
      goingBack = m == _Move.back;
      if (goingBack) {
        i -= 1;
        cameBack = true;
      } else {
        i += 1;
      }
    }
  } finally {
    view.value = null;
    driving.value = true;
    // Anything the tour opened is closed before the real records return:
    // forms and sheets, and pages pushed on top of the app's own (the
    // hand-over page). The app's own pages are the router's, built from a
    // Page; what the tour pushed is not. Leaving the hand-over page open
    // left it covering the screen, and every later tour pointed at things
    // hidden under it.
    rootNavigator.popUntil((r) => r.settings is Page);
    await _settle(const Duration(milliseconds: 250));
    sandbox?.exit();
    entry.remove();
    entry.dispose();
    view.dispose();
    driving.dispose();
  }
  router.go(start);
}

Future<void> _settle(Duration d) async {
  await Future<void>.delayed(d);
  await WidgetsBinding.instance.endOfFrame;
}

/// The keyboard put away, and waited for until it is gone from the screen.
Future<void> _closeKeyboard() async {
  KeyboardRelease.release();
  bool open() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    return views.isNotEmpty && views.first.viewInsets.bottom > 0;
  }

  for (var i = 0; i < 30 && open(); i++) {
    await _settle(const Duration(milliseconds: 50));
  }
}

/// The last widget with [key] in the app — the one on top, when a form
/// sheet covers a page with the same key.
Element? _find(String key) {
  Element? found;
  void visit(Element e) {
    if (e.widget.key == Key(key)) found = e;
    e.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  return found;
}

/// What a tour step does with the app: the same taps and typing a person
/// would do, on practice data.
class TourDriver {
  TourDriver._(this._router, this._rootNavigator);

  final GoRouter _router;
  final NavigatorState _rootNavigator;
  static int _pointer = 900000;

  /// Practice data only: the repair [id] set to Ready, as Mark ready would,
  /// so a step can show what comes after it. Real records are never touched.
  Future<void> practiceReady(String id) async {
    final ServiceRepository repo;
    try {
      repo = _rootNavigator.context.read<ServiceRepository>();
    } on ProviderNotFoundException {
      return;
    }
    if (repo is! InMemoryServiceStore) return;
    final o = repo.byId(id);
    if (o == null || o.closed || isReady(o.status)) return;
    await repo.save(o.copyWith(status: kReadyStatus));
    await _settle(const Duration(milliseconds: 300));
  }

  /// To a page.
  Future<void> go(String route) async {
    _router.go(route);
    await _settle(const Duration(milliseconds: 600));
  }

  /// A tap on the widget with [key], where a finger would tap it.
  Future<void> tap(String key) async {
    final e = _find(key);
    if (e == null) return;
    try {
      await Scrollable.ensureVisible(
        e,
        alignment: 0.4,
        duration: const Duration(milliseconds: 200),
      );
    } catch (_) {
      // Not in a scrolling list.
    }
    await _settle(const Duration(milliseconds: 150));
    final box = e.mounted ? e.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final at = box.localToGlobal(box.size.center(Offset.zero));
    final id = ++_pointer;
    GestureBinding.instance.handlePointerEvent(
      PointerDownEvent(pointer: id, position: at),
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));
    GestureBinding.instance.handlePointerEvent(
      PointerUpEvent(pointer: id, position: at),
    );
    await _settle(const Duration(milliseconds: 550));
  }

  /// [text] typed into the box with [key], a letter at a time.
  Future<void> type(String key, String text) async {
    final e = _find(key);
    if (e == null) return;
    try {
      await Scrollable.ensureVisible(
        e,
        alignment: 0.4,
        duration: const Duration(milliseconds: 200),
      );
    } catch (_) {
      // Not in a scrolling list.
    }
    EditableTextState? box;
    void visit(Element x) {
      if (box != null) return;
      if (x is StatefulElement && x.state is EditableTextState) {
        box = x.state as EditableTextState;
        return;
      }
      x.visitChildren(visit);
    }

    if (e is StatefulElement && e.state is EditableTextState) {
      box = e.state as EditableTextState;
    } else {
      e.visitChildren(visit);
    }
    final editable = box;
    if (editable == null) return;
    // A box with a list under it (the customer search) only shows the list
    // while it has the cursor, as for a finger.
    editable.requestKeyboard();
    await _settle(const Duration(milliseconds: 100));
    for (var n = 1; n <= text.length; n++) {
      if (!editable.mounted) return;
      editable.userUpdateTextEditingValue(
        TextEditingValue(
          text: text.substring(0, n),
          selection: TextSelection.collapsed(offset: n),
        ),
        SelectionChangedCause.keyboard,
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    await _settle(const Duration(milliseconds: 250));
  }

  /// The open form closed, as its × would.
  Future<void> close() async {
    if (_find('form-close') != null) {
      await tap('form-close');
      await _settle(const Duration(milliseconds: 400));
      // A form with something typed asks "Discard this?" before closing.
      // Left unanswered, that sheet sat over the next page of the tour.
      for (final yes in const [
        'discard-confirm',
        'leave-confirm',
        'discard-bill-confirm',
        'confirm-yes',
      ]) {
        if (_find(yes) != null) {
          await tap(yes);
          if (yes == 'leave-confirm' && _rootNavigator.mounted) {
            // "Kept as a draft" would lie over the buttons the next step
            // of the tour points at.
            ScaffoldMessenger.maybeOf(_rootNavigator.context)
                ?.removeCurrentSnackBar();
          }
          break;
        }
      }
    } else {
      await _rootNavigator.maybePop();
    }
    await _settle(const Duration(milliseconds: 400));
  }
}

/// Whether a finger at the middle of [hole] would land on the widget with
/// [key] — not on a sheet or page lying over it.
bool _onTop(String key, Rect hole, int viewId) {
  final target = _find(key)?.findRenderObject();
  if (target == null) return false;
  // A few points across it: the middle of a row of buttons can be the gap
  // between two of them.
  for (final at in [
    hole.center,
    Offset(hole.left + hole.width * 0.2, hole.center.dy),
    Offset(hole.left + hole.width * 0.8, hole.center.dy),
    Offset(hole.center.dx, hole.top + hole.height * 0.25),
  ]) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, at, viewId);
    // The first thing hit holds the target (a gap between its buttons):
    // nothing is lying over it.
    final first = result.path.isEmpty ? null : result.path.first.target;
    if (first is RenderObject) {
      RenderObject? up = target;
      while (up != null) {
        if (identical(up, first)) return true;
        up = up.parent;
      }
    }
    for (final entry in result.path) {
      RenderObject? node = entry.target is RenderObject
          ? entry.target as RenderObject
          : null;
      while (node != null) {
        if (identical(node, target)) return true;
        node = node.parent;
      }
    }
  }
  return false;
}

/// A long page builds only what is on screen, so something far down it (a
/// report's last card) does not exist until scrolled to. The page on top is
/// walked down a screen at a time until [key] turns up; null if it never
/// does, and the page is put back where it was.
Future<Element?> _sweepFor(String key) async {
  StatefulElement? holder;
  void visit(Element e) {
    if (e is StatefulElement && e.state is ScrollableState) {
      final p = (e.state as ScrollableState).position;
      // The last vertical list found is the one on top.
      if (p.axis == Axis.vertical && p.hasContentDimensions) holder = e;
    }
    e.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  final list = holder;
  if (list == null) return null;
  // The list can go away between frames (a page changing, a sheet closing):
  // its scroll position is then disposed and must not be touched again.
  ScrollPosition? live() =>
      list.mounted ? (list.state as ScrollableState).position : null;
  final start = live()?.pixels ?? 0;
  // From the top: what is looked for may be above where the last step left
  // the list (Share, above the figures the step before scrolled to).
  final top = live();
  if (top != null && top.pixels > top.minScrollExtent) {
    top.jumpTo(top.minScrollExtent);
    await WidgetsBinding.instance.endOfFrame;
    final found = _find(key);
    if (found != null) return found;
  }
  for (var i = 0; i < 40; i++) {
    final position = live();
    if (position == null) return _find(key);
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(
      (position.pixels + position.viewportDimension * 0.8).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    await WidgetsBinding.instance.endOfFrame;
    final found = _find(key);
    if (found != null) return found;
  }
  live()?.jumpTo(start);
  await WidgetsBinding.instance.endOfFrame;
  return null;
}

/// Where the widget with [key] is on screen, brought into sight first; null
/// when it is not there.
Future<Rect?> _holeFor(String? key) async {
  if (key == null) return null;
  final element = _find(key) ?? await _sweepFor(key);
  if (element == null) return null;
  try {
    await Scrollable.ensureVisible(
      element,
      alignment: 0.3,
      duration: const Duration(milliseconds: 200),
    );
  } catch (_) {
    // Not in a scrolling list: already where it is.
  }
  // Measured once it has stopped moving: a page still loading a row above
  // it, or still sliding in, would leave the circle where it used to be.
  Rect? last;
  for (var i = 0; i < 30; i++) {
    await WidgetsBinding.instance.endOfFrame;
    final box = element.mounted ? element.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final now = box.localToGlobal(Offset.zero) & box.size;
    if (now == last) return now;
    last = now;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  return last;
}

class _TourLayer extends StatelessWidget {
  const _TourLayer({
    required this.view,
    required this.driving,
    required this.practice,
    required this.onMove,
  });

  final ValueNotifier<_View?> view;
  final ValueNotifier<bool> driving;
  final bool practice;
  final void Function(_Move) onMove;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: driving,
    builder: (context, isDriving, _) {
      if (isDriving) {
        // The tour is tapping and typing: the app shows through, untouched
        // by the dim, and only a small note says what is going on.
        final pad = MediaQuery.paddingOf(context);
        return IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: pad.top + 8),
              child: Material(
                key: const Key('tour-driving'),
                color: Theme.of(context).colorScheme.inverseSurface,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    context.l10n.tourFilling,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
      return ValueListenableBuilder<_View?>(
        valueListenable: view,
        builder: (context, v, _) {
          final size = MediaQuery.sizeOf(context);
          // A keyboard still up counts as the bottom edge: the card's
          // buttons stay above it.
          final keys = MediaQuery.viewInsetsOf(context).bottom;
          final edges = MediaQuery.paddingOf(context);
          final pad = edges.copyWith(
            bottom: keys > edges.bottom ? keys : edges.bottom,
          );
          final hole = v?.hole;
          final Widget card = v == null
              ? const SizedBox.shrink()
              : _TourCard(
                  key: ValueKey(v.index),
                  view: v,
                  practice: practice,
                  onMove: onMove,
                );
          // The card goes on the other side of the lit part from the edge
          // it is nearer, so it never covers what it is talking about.
          // Placed by the card's own measured height, so a long note (or a
          // big text size) can never push its buttons off the screen.
          final Widget placed = Positioned.fill(
            child: CustomSingleChildLayout(
              delegate: _CardPlacement(hole: hole, size: size, pad: pad),
              child: card,
            ),
          );
          return Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                // Takes every tap: the tour is driven from its card.
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: TweenAnimationBuilder<Rect?>(
                      // Nothing to point at: the lit part shrinks away.
                      tween: RectTween(
                        end:
                            hole ??
                            Rect.fromCenter(
                              center: size.center(Offset.zero),
                              width: 0,
                              height: 0,
                            ),
                      ),
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeInOut,
                      builder: (context, r, _) =>
                          CustomPaint(painter: _HolePainter(r)),
                    ),
                  ),
                ),
                placed,
              ],
            ),
          );
        },
      );
    },
  );
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.hole);

  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()..color = const Color(0xA6000000);
    final all = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h == null || h.width < 2 || h.height < 2) {
      canvas.drawPath(all, dim);
      return;
    }
    final lit = RRect.fromRectAndRadius(
      h.inflate(6),
      const Radius.circular(16),
    );
    // Even-odd: the lit part, inside the page, is left out of the fill.
    // Path.combine gave back the whole page in the web preview, so the part
    // the step talks about was as dark as the rest (owner, 2026-12-19).
    canvas.drawPath(
      all
        ..fillType = PathFillType.evenOdd
        ..addRRect(lit),
      dim,
    );
    canvas.drawRRect(
      lit,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole;
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    super.key,
    required this.view,
    required this.practice,
    required this.onMove,
  });

  final _View view;
  final bool practice;
  final void Function(_Move) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final last = view.index == view.total - 1;
    // Skip and Back are quiet grey buttons: only Next is green
    // (owner, 2026-12-29: every button looks like one).
    final plain = TextButton.styleFrom(
      side: const BorderSide(color: GreenWhite.edge),
      backgroundColor: GreenWhite.surfaceMuted,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 10),
          child: child,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Material(
          key: const Key('tour-card'),
          elevation: 8,
          borderRadius: BorderRadius.circular(18),
          color: theme.colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.tourStepOf(view.index + 1, view.total),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  view.step.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(view.step.body, style: theme.textTheme.bodyMedium),
                if (practice) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        SolarIconsOutline.testTube,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.tourPractice,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Takes what the other two leave, so a long word in
                    // Tamil or Hindi gets smaller instead of not fitting.
                    Expanded(
                      child: last
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: TextButton(
                                  key: const Key('tour-skip'),
                                  style: plain,
                                  onPressed: () => onMove(_Move.skip),
                                  child: Text(l10n.tourSkip),
                                ),
                              ),
                            ),
                    ),
                    if (view.canBack)
                      TextButton(
                        key: const Key('tour-back'),
                        style: plain,
                        onPressed: () => onMove(_Move.back),
                        child: Text(l10n.tourBack),
                      ),
                    const SizedBox(width: 4),
                    FilledButton(
                      key: const Key('tour-next'),
                      onPressed: () => onMove(_Move.next),
                      child: Text(last ? l10n.tourDone : l10n.tourNext),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Where the tour card sits: on the far side of the lit part from the edge it
/// is nearer, never covering it, and always fully on the screen.
class _CardPlacement extends SingleChildLayoutDelegate {
  const _CardPlacement({
    required this.hole,
    required this.size,
    required this.pad,
  });

  final Rect? hole;
  final Size size;
  final EdgeInsets pad;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints(
    minWidth: c.maxWidth - 32,
    maxWidth: c.maxWidth - 32,
    maxHeight: c.maxHeight - pad.top - pad.bottom - 16,
  );

  @override
  Offset getPositionForChild(Size area, Size child) {
    final minY = pad.top + 8;
    final maxY = area.height - pad.bottom - 8 - child.height;
    double y;
    final h = hole;
    if (h == null) {
      y = (area.height - child.height) / 2;
    } else if (h.center.dy < area.height * 0.5) {
      y = h.bottom + 14;
    } else {
      y = h.top - 14 - child.height;
    }
    return Offset(16, y.clamp(minY, maxY < minY ? minY : maxY));
  }

  @override
  bool shouldRelayout(_CardPlacement old) =>
      old.hole != hole || old.size != size || old.pad != pad;
}
