import 'domain/shops/permissions.dart';
import 'ui/widgets/shop_sound.dart';

import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/chat_prefs.dart';
import 'data/listening/ear.dart';
import 'data/listening/listen_store.dart';
import 'data/attendance/attendance_repository.dart';
import 'domain/attendance/attendance_rules.dart';
import 'data/attendance/salary_repository.dart';
import 'data/attendance/firestore_attendance_repository.dart';

import 'package:flutter/semantics.dart' show SemanticsBinding;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app/auth_state.dart';
import 'app/checkup_watch.dart';
import 'app/router.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'data/checkup_client.dart';
import 'data/customer_repository.dart';
import 'data/firestore_paths.dart';
import 'data/firestore_customer_repository.dart';
import 'data/firestore_enquiry_repository.dart';
import 'data/firestore_label_repository.dart';
import 'data/firestore_product_repository.dart';
import 'data/firestore_rating_repository.dart';
import 'data/firestore_sales_repository.dart';
import 'data/firestore_second_hand_repository.dart';
import 'data/firestore_service_repository.dart';
import 'data/firestore_settings_repository.dart';
import 'data/firestore_task_repository.dart';
import 'data/firestore_expense_repository.dart';
import 'data/expense_repository.dart';
import 'data/firestore_supplier_repository.dart';
import 'data/supplier_repository.dart';
import 'data/shop_repository.dart';
import 'data/enquiry_repository.dart';
import 'data/label_repository.dart';
import 'data/logo_picker.dart';
import 'data/offline_write.dart';
import 'data/photo_queue.dart';
import 'data/photo_uploader.dart';
import 'data/shop_photos.dart' show FirebasePhotoUploader;
import 'data/print_server.dart';
import 'data/printing/print_fonts.dart';
import 'data/pending_bills.dart';
import 'data/printing/label_printer_prefs.dart';
import 'data/printing/print_look_store.dart';
import 'data/printing/system_print_server.dart';
import 'data/product_repository.dart';
import 'data/rating_repository.dart';
import 'data/sales_repository.dart';
import 'data/second_hand_repository.dart';
import 'data/settings_repository.dart';
import 'data/service_repository.dart';
import 'data/shared_prefs_draft_store.dart';
import 'data/signatures.dart';
import 'data/task_repository.dart';
import 'domain/common/form_draft.dart';
import 'domain/settings/languages.dart';
import 'l10n/app_localizations.dart';
import 'data/shop_widget.dart';
import 'firebase_options.dart';
import 'domain/devices/tac_registry.dart';
import 'domain/labels/label_target.dart';
import 'ui/shell/keyboard_release.dart';
import 'ui/shell/app_update_watch.dart';
import 'ui/shell/whats_new.dart';
import 'ui/shell/phone_read_notice.dart';
import 'ui/shell/system_bars.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/form_look.dart';
import 'ui/tour/app_tour.dart';
import 'data/demo_stores.dart';
import 'data/firestore_tac_registry.dart';
import 'data/recent_records.dart';
import 'data/push/push_messaging.dart';
import 'data/reminders/phone_reminders.dart';
import 'data/reminders/voice.dart';
import 'data/reminders/reminder_prefs.dart';
import 'ui/widgets/root_messenger.dart';
import 'data/language_memory.dart';

/// Firebase is initialized before the app runs, and a failure to reach it does
/// NOT stop the app starting.
///
/// The shop's connection drops, and a till that refuses to open because it
/// could not reach Google is worse than one that opens and says so. The app
/// starts, the failure is recorded rather than swallowed so a screen can show
/// it, and the repositories fall back to empty in-memory stores — empty on
/// purpose, because a till showing invented stock is worse than one showing
/// none. See `_ShopRepositories`.
///
/// This is only about Firebase being unreachable at startup. A connection that
/// drops while the shop is working is not this: Firestore keeps a local cache
/// and queues writes, so the till carries on.
String? firebaseStartupError;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Only in the practice web build: Flutter paints the page as one picture,
  // so the preview's picker could only select all of it. With semantics on,
  // each row and button is an element of its own.
  if (kIsWeb && const bool.fromEnvironment('SAMPLE_HOME')) {
    SemanticsBinding.instance.ensureSemantics();
  }
  // One upright view: the app never turns sideways (owner's call, 2026-12-09).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await ShopSound.load();
  await ShopBuzz.load();
  // The phone's own navigation bar, in the app's colours rather than black.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: AppTheme.surface,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  try {
    // The try-out app on a phone, with sample records: no sign-in, and no way
    // to the shop's real ones. No other build sets it.
    if (const bool.fromEnvironment('NO_SERVER')) {
      throw 'This try-out app works without the server.';
    }
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // The phone keeps its whole copy of the shop's records, so the app
    // works without internet: the default (100 MB) lets older records drop
    // out of the copy. Set before anything reads the database.
    if (!kIsWeb) {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    }
  } catch (e) {
    firebaseStartupError = '$e';
  }
  await _appCheck();
  await _crashReports();
  // Before the first screen, so the first bill of the day has its ₹ sign.
  await loadPrintFonts();
  // The language this phone last showed, for the first frames before the
  // shop's settings arrive (language_memory.dart).
  await LanguageMemory.load();
  runApp(const FmShopApp());
}

/// APP CHECK: only the real app talks to the shop's data
///
/// Every request to Firestore and Storage carries a token that says it came
/// from this app, installed from Google Play (Play Integrity) — so a script
/// with the project's keys cannot run up the bill. **Watch only until the
/// app is on the Play Store**: the Firebase console shows which requests
/// carry a valid token, and enforcement is switched on there afterwards. A
/// phone with an APK from GitHub has no Play Integrity, so enforcing now
/// would lock it out. Debug builds use the debug provider.
Future<void> _appCheck() async {
  if (kIsWeb || firebaseStartupError != null) return;
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
    );
  } catch (_) {
    // No App Check on this phone: nothing is enforced yet, the app works.
  }
}

/// CRASH REPORTS (Firebase Crashlytics)
///
/// When the app breaks on any phone in the shop, the crash — where in the
/// code, which build, which phone model — reaches the Firebase console, so
/// it can be fixed instead of guessed at. Only from installed release
/// builds: not while developing, not on the web preview, not when Firebase
/// did not start. Nothing the shop typed is sent; only the account id, so
/// several crashes from one phone are seen as one person's.
Future<void> _crashReports() async {
  if (kIsWeb || kDebugMode || firebaseStartupError != null) return;
  try {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(true);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
    FirebaseAuth.instance.authStateChanges().listen(
      (user) => crashlytics.setUserIdentifier(user?.uid ?? ''),
    );
  } catch (_) {
    // No crash reports on this phone: the app works without them.
  }
}

/// The app, and the one thing above every shop: who is signed in.
///
/// Everything else — stock, customers, sales, settings — belongs to a shop, so
/// it is built by [_ShopRepositories] below and rebuilt from scratch when the
/// shop changes. Keeping the repositories up here instead would mean one
/// shop's till still holding another shop's stock in memory after a switch.
class FmShopApp extends StatefulWidget {
  const FmShopApp({super.key});

  @override
  State<FmShopApp> createState() => _FmShopAppState();
}

class _FmShopAppState extends State<FmShopApp> {
  /// Local mode when Firebase could not be reached at startup, so the app is
  /// still walkable offline. See AuthState's class note.
  late final _auth = firebaseStartupError == null
      ? AuthState(
          auth: FirebaseAuth.instance,
          firestore: FirebaseFirestore.instance,
        )
      : AuthState();

  late final _shops = firebaseStartupError == null
      ? FirestoreShopStore()
      : null;

  final _drafts = SharedPrefsDraftStore();

  /// The customer's side of ratings: one document by its token, no shop. Up
  /// here because the person opening a rating link is not signed in.
  late final PublicRatings _publicRatings = firebaseStartupError == null
      ? FirestorePublicRatings(firestore: FirebaseFirestore.instance)
      : InMemoryRatingStore().public;
  late final _router = buildRouter(_auth);

  bool _wasSignedIn = false;

  @override
  void initState() {
    super.initState();
    // Signing out empties the home-screen widget (data/shop_widget.dart):
    // the last shop's takings must not stay on the phone for the next
    // person. Only a real sign-out — not the moment at start-up when the
    // session is still being restored.
    _auth.addListener(() {
      if (_auth.loading) return;
      if (_wasSignedIn && !_auth.signedIn) {
        unawaited(const ShopWidget().clear());
      }
      _wasSignedIn = _auth.signedIn;
    });
  }

  @override
  void dispose() {
    _auth.dispose();
    _shops?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: _auth),
        Provider<DraftStore>.value(value: _drafts),
        Provider<PublicRatings>.value(value: _publicRatings),
        if (_shops != null)
          ChangeNotifierProvider<ShopRepository>.value(value: _shops),
      ],
      // Rebuilt whenever the signed-in person's shop changes, which also
      // covers signing out: shopId becomes null and every store is thrown
      // away with it.
      child: Consumer<AuthState>(
        builder: (context, auth, _) => _ShopRepositories(
          // The key is what forces a fresh set of stores on a shop change.
          // Without it Flutter would reuse the State and the old shop's data
          // would still be sitting in it.
          // The role too: after a role change every live view (punches,
          // salary, requests) starts again with what the new role may read
          // (fix prompt 108, A5), not only the menus.
          key: ValueKey('${auth.shopId ?? 'no-shop'}|${auth.accessKey}'),
          shopId: auth.shopId,
          shopName: auth.shopName ?? '',
          // Inside _ShopRepositories, so the shop's own settings — and with
          // them its language — are above the app rather than below it.
          child: _LocalizedApp(router: _router),
        ),
      ),
    );
  }
}

/// THE APP, IN THE SHOP'S OWN LANGUAGE
///
/// The language is the shop's setting, not the phone's: two staff on two
/// phones set to two languages work the same till and must see the same
/// words. So the locale comes from `SettingsRepository`, and the whole app
/// rebuilds when it changes — no restart, because a shop owner trying a
/// language wants to see it, not to be told to close the app.
///
/// Before anybody has signed in there is no shop and nothing stored, and the
/// device's own language is the better guess than English. `resolveLanguage`
/// decides; see `languages.dart`.
class _LocalizedApp extends StatelessWidget {
  const _LocalizedApp({required this.router});

  /// Built once, in the state above, so changing the language does not throw
  /// away the navigation stack somebody is standing in.
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsRepository>();
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    // The shop's own setting once it is here; until then (opening, signed
    // out, no connection yet) the one this phone last showed, not English.
    final shopLanguage = settings.settings.language;
    if (shopLanguage.isNotEmpty) LanguageMemory.remember(shopLanguage);
    final language = appLanguage(
      shop: shopLanguage,
      lastOnThisPhone: LanguageMemory.code,
      device: device.languageCode,
    );

    return MaterialApp.router(
      scaffoldMessengerKey: rootMessengerKey,
      // The name in the phone's task switcher; matches the launcher label
      // (android/app/src/main/res/values/strings.xml).
      title: 'Shop Manager',
      debugShowCheckedModeBanner: false,
      // The green and white look under everything (owner, 2026-12-22): a page
      // opened over the whole app (hand-over, print preview, a rating) wears
      // it too, without having to ask for it.
      theme: GreenWhitePage.theme,
      locale: Locale(codeOf(language)),
      // Material's own widgets — date pickers, dialogs, the text-selection
      // menu — come from the Flutter delegates. Without them a Tamil app
      // still says "CANCEL" in the date picker.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // Plural: it declares the Cupertino localizations too, and Tamil has
        // Material translations where Cupertino has none. Listing the
        // Cupertino delegate on its own makes Flutter complain that the app's
        // own locale is unsupported.
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      // A tap on empty space, or the keyboard closing, lets go of the box.
      // Over every page: a phone the laptop has read while its form waits.
      builder: (context, child) => SystemBars(
        child: KeyboardRelease(
          child: PhoneReadNotice(
            page: () => router.routerDelegate.navigatorKey.currentContext,
            // A new app build: looked for, downloaded and offered by
            // itself, for owner and staff (app_update_watch.dart).
            child: AppUpdateWatch(
              page: () => router.routerDelegate.navigatorKey.currentContext,
              // What the update brought, once after it.
              child: WhatsNewWatch(
                signedIn: () => context.read<AuthState>().shopId != null,
                page: () {
                  final at =
                      router.routerDelegate.currentConfiguration.uri.path;
                  // Not over a ringing alarm, a customer's page or signing in.
                  const shut = ['/alarm', '/login', '/rate', '/scan', '/shop'];
                  return shut.any(at.startsWith)
                      ? null
                      : router.routerDelegate.navigatorKey.currentContext;
                },
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Every repository that belongs to one shop.
///
/// Built for a [shopId] and discarded when it changes. With a shop and a
/// reachable Firebase, every one of these is the Firestore implementation,
/// reading and writing under `shops/{shopId}` — no screen can tell which it
/// is talking to, which is what the repository boundary in `lib/data/` is for.
///
/// **Without a shop, or without Firebase, they are empty in-memory stores.**
/// Not seeded ones: a till that cannot reach Google showing four invented
/// handsets is worse than one showing nothing, because somebody would try to
/// sell one. The sign-in and create-a-shop screens still need a complete
/// provider tree above them, and that is all these are for. The seed records
/// live on in the in-memory stores for the tests, which is where invented
/// data belongs.
class _ShopRepositories extends StatefulWidget {
  const _ShopRepositories({
    super.key,
    required this.shopId,
    required this.child,
    this.shopName = '',
  });

  /// The shop's name, for the sticker label when the shop chose to show it.
  final String shopName;

  /// Null when nobody is signed in, or they have an account but no shop yet.
  final String? shopId;
  final Widget child;

  @override
  State<_ShopRepositories> createState() => _ShopRepositoriesState();
}

class _ShopRepositoriesState extends State<_ShopRepositories> {
  late final SettingsRepository _settings;
  late final SecondHandRepository _secondHand;
  late final CustomerRepository _customers;
  late final ServiceRepository _service;
  late final CheckupWatch _checkups;
  final _noCheckups = CheckupWatch();
  late final ProductRepository _products;
  late final EnquiryRepository _enquiries;
  late final TaskRepository _tasks;

  /// Money out: rent, tea, parts (domain/expenses/expense.dart).
  late final ExpenseRepository _expenses;

  /// What was bought from suppliers and is still owed (owner only).
  late final SupplierRepository _suppliers;
  late final AttendanceRepository _attendance;
  late final SalaryRepository _salary;
  late final SalesRepository _sales;
  late final LabelRepository _labels;
  late final RatingRepository _ratings;

  /// Read-only, and a hint rather than an answer — see tac_registry.dart.
  ///
  /// The ten commonest models are built in; every other one is a single
  /// document read from the `tacs` collection when its IMEI is scanned (see
  /// firestore_tac_registry.dart). With no Firebase, only the built-in ones.
  late final TacRegistry _tacs = firebaseStartupError == null
      ? FirestoreTacRegistry()
      : SeedTacRegistry();

  /// Labels go to the shop PC when its address is in settings, and to the
  /// phone's own print dialog otherwise. See system_print_server.dart.
  late final PrintServer _printer;

  /// Lets go of the Bluetooth printer when the app is put away, so another
  /// phone in the shop can print.
  AppLifecycleListener? _printerLetGo;

  /// Which label printer this phone uses — kept on the phone, see
  /// label_printer_prefs.dart.
  final LabelPrinterPrefs _labelPrinter = LabelPrinterPrefs()..load();

  /// Which design each paper and the label use: this phone only.
  final PrintLookStore _looks = PrintLookStore()..load();
  final TourPrefs _tourPrefs = TourPrefs();

  /// The morning reminder and enquiry call-backs, shown by the phone itself
  /// (data/reminders/). On unless turned off in Settings.
  final ReminderPrefs _reminderPrefs = ReminderPrefs()..load();
  final VoicePrefs _voicePrefs = VoicePrefs()..load();
  final ChatPrefs _chatPrefs = ChatPrefs()..load();
  final ListenStore _listenStore = ListenStore()..load();
  late final Ear _ear = Ear(PhoneTranscriber(_listenStore));
  final PhoneReminders _phoneReminders = PhoneReminders();
  final PushMessaging _push = PushMessaging();

  /// The record pages opened lately, for the Search page (recent_records.dart).
  final RecentRecords _recent = RecentRecords()..load();

  /// Practice data while a tour runs (demo_stores.dart): the screens get
  /// these stores instead of the shop's own, so nothing a tour does is kept.
  final TourSandbox _sandbox = TourSandbox();

  /// Completes bills kept on the phone while offline — see pending_bills.dart.
  late final PendingBillCompleter _pendingBills;

  /// Real photo uploads when this build is configured for them; see
  /// photo_uploader.dart.
  late final PhotoUploader _photos = photoUploaderFor(
    shopId: widget.shopId,
    firebaseUp: firebaseStartupError == null,
  );

  @override
  void initState() {
    super.initState();

    // A look at Home with plenty on it: `flutter build apk --dart-define=
    // SAMPLE_HOME=true` starts in practice data (made-up repairs, bills and
    // call-backs held in memory; nothing reaches the shop). Normal and CI
    // builds do not set it.
    if (const bool.fromEnvironment('SAMPLE_HOME')) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _sandbox.enter(sampleHome: true),
      );
    }

    final shopId = widget.shopId;
    // This shop's data, and no other shop's. Null when there is no shop to
    // scope to — see the class note.
    final scope = shopId == null || firebaseStartupError != null
        ? null
        : ShopScope(shopId: shopId, firestore: FirebaseFirestore.instance);

    // The shop's own vocabulary. Every form's dropdowns read from here, and
    // every form files back into it after a save.
    _settings = scope == null
        ? InMemorySettingsStore()
        : FirestoreSettingsStore(scope: scope);
    // Print designs are the shop's: whatever the owner chose, everyone prints.
    _looks.attach(_settings);

    _printer = ShopPrintServer(
      prefs: _labelPrinter,
      sticker: _looks.sticker,
      stickerDesign: _looks.stickerDesign,
      shopName: () => widget.shopName,
      // The shop's own phone number and logo, for stickers that show them.
      loadShopPhone: () async {
        final id = widget.shopId;
        if (id == null) return '';
        ShopRepository? shops;
        try {
          shops = context.read<ShopRepository>();
        } on ProviderNotFoundException {
          return '';
        }
        return (await shops.load(id))?.phone ?? '';
      },
      loadLogo: () => _settings.loadLogo(),
    );
    _printerLetGo = AppLifecycleListener(
      onHide: () {
        final p = _printer;
        if (p is ShopPrintServer) p.release();
      },
    );

    _secondHand = scope == null
        ? InMemorySecondHandStore(seed: const [])
        : FirestoreSecondHandStore(
            scope: scope,
            // Signatures go to the shop's storage, not the record
            // (signatures.dart).
            saveSignature: firebaseSignatureSaver(scope.shopId),
          );

    _customers = scope == null
        ? InMemoryCustomerStore(seed: const [])
        : FirestoreCustomerStore(scope: scope);

    // The pre-delivery checklist comes from settings, so editing it there
    // changes what has to be ticked before the next phone goes back.
    _service = scope == null
        ? InMemoryServiceStore(
            seed: const [],
            settings: _settings,
            customers: _customers,
          )
        : FirestoreServiceStore(
            scope: scope,
            settings: _settings,
            // A job's own money earns wallet points (flow review 39).
            customers: _customers,
          );

    _products = scope == null
        ? InMemoryProductStore(seed: const [])
        : FirestoreProductStore(scope: scope);

    // The laptop checks of this shop (app/checkup_watch.dart).
    _checkups = CheckupWatch(
      client: scope == null
          ? null
          : CheckupClient(
              idToken: () async =>
                  FirebaseAuth.instance.currentUser?.getIdToken(),
            ),
    );

    _enquiries = scope == null
        ? InMemoryEnquiryStore(seed: const [])
        : FirestoreEnquiryStore(scope: scope);

    _tasks = scope == null
        ? InMemoryTaskStore(seed: const [])
        : FirestoreTaskStore(scope: scope);

    _expenses = scope == null
        ? InMemoryExpenseStore(seed: const [])
        : FirestoreExpenseStore(
            scope: scope,
            // Salary and reward expenses: for whoever may pay salary.
            isAdmin: context.read<AuthState>().can(Perm.salary),
          );

    _suppliers = scope == null
        ? InMemorySupplierStore()
        : FirestoreSupplierStore(
            scope: scope,
            isAdmin: context.read<AuthState>().can(Perm.suppliers),
          );

    // Staff attendance: on unless the shop owner switched it off in Settings
    // (docs/ATTENDANCE_DESIGN.md). Without Firebase it stays off, except in
    // the SAMPLE_HOME look at Home, so its Attendance card can be seen.
    final me = context.read<AuthState>();
    _attendance = scope == null
        ? InMemoryAttendanceStore(
            enabled: const bool.fromEnvironment('SAMPLE_HOME'),
            // Set up, so the look at Home shows the punch card itself.
            initialRules: const bool.fromEnvironment('SAMPLE_HOME')
                ? const AttendanceRules(
                    locationCheck: true,
                    shopLat: 13.0827,
                    shopLng: 80.2707,
                    opensAt: '09:30',
                    closesAt: '20:30',
                  )
                : const AttendanceRules(),
          )
        : FirestoreAttendanceStore(
            scope: scope,
            uid: me.user?.uid ?? '',
            isAdmin: me.can(Perm.attendanceAll),
          );
    _salary = scope == null
        ? InMemorySalaryStore()
        : FirestoreSalaryStore(
            scope: scope,
            uid: me.user?.uid ?? '',
            isAdmin: me.can(Perm.salary),
          );

    // Completing a sale writes to stock, to products and to the wallet, so the
    // sales store holds all three rather than a screen wiring them together.
    _sales = scope == null
        ? InMemorySalesStore(
            seed: const [],
            stock: _secondHand,
            products: _products,
            customers: _customers,
          )
        : FirestoreSalesStore(
            scope: scope,
            stock: _secondHand,
            products: _products,
            customers: _customers,
          );
    _pendingBills = PendingBillCompleter(
      sales: _sales,
      settings: _settings,
      customers: _customers,
      repairs: _service,
      enquiries: _enquiries,
      stock: _secondHand,
      products: _products,
    );

    // Photos taken without internet go up once the phone is back online
    // (photo_queue.dart).
    final photos = _photos;
    if (photos is FirebasePhotoUploader) {
      photos.startQueue();
      ShopOnline.offline.addListener(_sendKeptPhotos);
    }

    /// ONE registry per shop, because a label number is unique within a shop.
    /// Two shops both starting at 26001 is correct and expected; one counter
    /// across all of them would put the same sticker number on two different
    /// phones in two different towns.
    final targets = {
      LabelTargetKind.secondHand: LabelTargetBinding(
        snapshot: _secondHand.labelSnapshot,
        attach: (id, number) async =>
            (await _secondHand.attachLabel(id, number)).labelNumber,
      ),
      LabelTargetKind.service: LabelTargetBinding(
        snapshot: _service.labelSnapshot,
        // Service orders keep no number of their own: the registry is the
        // record of which order a sticker belongs to.
        attach: (_, _) async => null,
      ),
      LabelTargetKind.sale: LabelTargetBinding(
        snapshot: _sales.labelSnapshot,
        attach: (_, _) async => null,
      ),
      LabelTargetKind.product: LabelTargetBinding(
        snapshot: _products.labelSnapshot,
        attach: (id, number) async =>
            (await _products.attachLabel(id, number)).labelNumber,
      ),
    };
    _labels = scope == null
        ? InMemoryLabelStore(targets: targets)
        : FirestoreLabelStore(scope: scope, targets: targets);

    _ratings = scope == null
        ? InMemoryRatingStore()
        : FirestoreRatingStore(scope: scope);

    // Opens every snapshot listener. The in-memory stores' load() is a no-op,
    // so this is safe whichever implementation is in place.
    for (final store in <dynamic>[
      _settings,
      _secondHand,
      _customers,
      _service,
      _products,
      _enquiries,
      _tasks,
      _expenses,
      _suppliers,
      _attendance,
      _sales,
      _labels,
      _ratings,
    ]) {
      store.load();
    }
  }

  /// Back online: the photos kept on the phone are sent now.
  void _sendKeptPhotos() {
    if (!ShopOnline.isOffline) unawaited(PhotoQueue.instance.nudge());
  }

  @override
  void dispose() {
    ShopOnline.offline.removeListener(_sendKeptPhotos);
    PhotoQueue.instance.detach();
    // Before the stores it listens to.
    _printerLetGo?.dispose();
    _pendingBills.dispose();
    _checkups.dispose();
    _noCheckups.dispose();
    _settings.dispose();
    _secondHand.dispose();
    _customers.dispose();
    _service.dispose();
    _products.dispose();
    _enquiries.dispose();
    _tasks.dispose();
    _expenses.dispose();
    _suppliers.dispose();
    _attendance.dispose();
    _salary.dispose();
    _sales.dispose();
    _labels.dispose();
    _ratings.dispose();
    _labelPrinter.dispose();
    _looks.dispose();
    _reminderPrefs.dispose();
    _sandbox.exit();
    _sandbox.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _sandbox,
    builder: (context, _) {
      // During a tour, practice stores; otherwise the shop's own.
      final d = _sandbox.demo;
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsRepository>.value(
            value: d?.settings ?? _settings,
          ),
          ChangeNotifierProvider<SecondHandRepository>.value(
            value: d?.secondHand ?? _secondHand,
          ),
          ChangeNotifierProvider<CustomerRepository>.value(
            value: d?.customers ?? _customers,
          ),
          ChangeNotifierProvider<ServiceRepository>.value(
            value: d?.service ?? _service,
          ),
          ChangeNotifierProvider<ProductRepository>.value(
            value: d?.products ?? _products,
          ),
          ChangeNotifierProvider<EnquiryRepository>.value(
            value: d?.enquiries ?? _enquiries,
          ),
          ChangeNotifierProvider<ExpenseRepository>.value(
            value: d?.expenses ?? _expenses,
          ),
          ChangeNotifierProvider<SupplierRepository>.value(
            value: d?.suppliers ?? _suppliers,
          ),
          ChangeNotifierProvider<AttendanceRepository>.value(
            value: _attendance,
          ),
          ChangeNotifierProvider<SalaryRepository>.value(value: _salary),
          ChangeNotifierProvider<TaskRepository>.value(
            value: d?.tasks ?? _tasks,
          ),
          ChangeNotifierProvider<SalesRepository>.value(
            value: d?.sales ?? _sales,
          ),
          ChangeNotifierProvider<LabelRepository>.value(
            value: d?.labels ?? _labels,
          ),
          ChangeNotifierProvider<RatingRepository>.value(
            value: d?.ratings ?? _ratings,
          ),
          // Practice ratings (the tour, or no server) are answered in the same
          // list they were asked in. Always here, so that starting a tour
          // does not change the shape of this list and rebuild every page.
          Provider<PublicRatings>.value(
            value: switch (d?.ratings ?? _ratings) {
              final InMemoryRatingStore store => store.public,
              _ => context.watch<PublicRatings>(),
            },
          ),
          Provider<TacRegistry>.value(value: _tacs),
          Provider<PrintServer>.value(value: d?.printer ?? _printer),
          ChangeNotifierProvider<LabelPrinterPrefs>.value(value: _labelPrinter),
          ChangeNotifierProvider<PrintLookStore>.value(value: _looks),
          Provider<PhotoUploader>.value(value: d?.photos ?? _photos),
          Provider<LogoPicker>.value(value: const DeviceLogoPicker()),
          // The app tour is offered once per phone (ui/tour/app_tour.dart).
          Provider<TourPrefs>.value(value: _tourPrefs),
          ChangeNotifierProvider<TourSandbox>.value(value: _sandbox),
          ChangeNotifierProvider<ReminderPrefs>.value(value: _reminderPrefs),
          ChangeNotifierProvider<VoicePrefs>.value(value: _voicePrefs),
          ChangeNotifierProvider<ChatPrefs>.value(value: _chatPrefs),
          // The microphone: on the phone only.
          if (!kIsWeb) ...[
            ChangeNotifierProvider<ListenStore>.value(value: _listenStore),
            ChangeNotifierProvider<Ear>.value(value: _ear),
          ],
          Provider<PhoneVoice>.value(value: const PhoneVoice()),
          Provider<PhoneReminders>.value(value: _phoneReminders),
          ChangeNotifierProvider<PushMessaging>.value(value: _push),
          // The phone's home-screen widget (data/shop_widget.dart).
          Provider<ShopWidget>.value(value: const ShopWidget()),
          ChangeNotifierProvider<RecentRecords>.value(value: _recent),
          // A tour must not start a real check.
          ChangeNotifierProvider<CheckupWatch>.value(
            value: d == null ? _checkups : _noCheckups,
          ),
          // A tour's half-typed forms are not kept as drafts.
          if (d != null) Provider<DraftStore>.value(value: d.drafts),
        ],
        child: widget.child,
      );
    },
  );
}
