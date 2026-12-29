import 'dart:async';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../data/app_update.dart';
import '../../data/offline_write.dart' show ShopOnline;
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../theme/green_white.dart';
import '../widgets/input_sheet.dart';

/// THE NEW BUILD, WHEREVER THE PERSON IS (owner, 28 Dec 2026)
///
/// Over every page, for the owner and for staff (staff never see Settings):
/// looks for a new build a few seconds after the app opens, each time it
/// comes back to the front (at most every 30 minutes) and when the phone is
/// back online. A new build is downloaded by itself; once it is whole and
/// checked, the same sheet as Settings' "Check for update" asks to install
/// it. Nothing happens on a build that cannot update (a test build, a test
/// run on a computer).
class AppUpdateWatch extends StatefulWidget {
  const AppUpdateWatch({
    super.key,
    required this.child,
    required this.page,
    this.updater,
  });

  final Widget child;

  /// A place to open the sheet from: this sits above the app's pages.
  final BuildContext? Function() page;

  /// [AppUpdater.instance] when left out.
  final AppUpdater? updater;

  @override
  State<AppUpdateWatch> createState() => _AppUpdateWatchState();
}

class _AppUpdateWatchState extends State<AppUpdateWatch>
    with WidgetsBindingObserver {
  late final AppUpdater _updater = widget.updater ?? AppUpdater.instance;
  Timer? _first;
  bool _wasOffline = ShopOnline.isOffline;

  @override
  void initState() {
    super.initState();
    if (!_updater.enabled) return;
    WidgetsBinding.instance.addObserver(this);
    ShopOnline.offline.addListener(_online);
    _updater.readyToAsk.addListener(_ask);
    // Old and half files go first, then a look once the app has settled.
    unawaited(_updater.clean());
    _first = Timer(const Duration(seconds: 8), _updater.autoCheck);
  }

  @override
  void dispose() {
    _first?.cancel();
    if (_updater.enabled) {
      WidgetsBinding.instance.removeObserver(this);
      ShopOnline.offline.removeListener(_online);
      _updater.readyToAsk.removeListener(_ask);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Back from the "Install unknown apps" switch: on with the install.
    unawaited(_updater.backInFront());
    unawaited(_updater.autoCheck());
  }

  void _online() {
    final offline = ShopOnline.isOffline;
    if (_wasOffline && !offline) {
      if (_updater.waitsForInternet) _updater.lookAgainSoon();
      unawaited(_updater.autoCheck());
    }
    _wasOffline = offline;
  }

  void _ask() {
    if (_updater.readyToAsk.value == null) return;
    final page = widget.page();
    if (page == null || !page.mounted) return;
    unawaited(showAppUpdateSheet(page, updater: _updater, look: false));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

bool _sheetOpen = false;

/// The one update sheet: from the Settings row ([look] starts a check), and
/// by itself when a downloaded build is ready. It follows the update as it
/// goes: looking, downloading, ready, a problem. Never two at once.
Future<void> showAppUpdateSheet(
  BuildContext context, {
  AppUpdater? updater,
  bool look = true,
}) async {
  final u = updater ?? AppUpdater.instance;
  if (_sheetOpen) return;
  _sheetOpen = true;
  if (look && u.enabled && !u.busy && u.stage != UpdateStage.ready) {
    unawaited(u.run(byHand: true));
  }
  try {
    final later = await showInputSheet<bool>(
      context: context,
      builder: (_) => ListenableBuilder(
        listenable: u,
        builder: (_, _) => _UpdateSheet(updater: u),
      ),
    );
    if (later == true) await u.putOff();
  } finally {
    _sheetOpen = false;
  }
}

/// "12.4" from bytes, in MB.
String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

/// The line under "Check for update" on Settings.
String updateRowLine(AppLocalizations l10n, AppUpdater u) {
  if (!u.enabled) return l10n.updRowOff;
  final b = '${u.latest?.build ?? ''}';
  return switch (u.stage) {
    UpdateStage.checking => l10n.updRowChecking,
    UpdateStage.downloading => l10n.updRowGetting(
      b,
      '${u.latest == null || u.latest!.size == 0 ? 0 : (u.got * 100 ~/ u.latest!.size).clamp(0, 100)}',
    ),
    UpdateStage.ready || UpdateStage.needsPermission => l10n.updRowReady(b),
    UpdateStage.failed => l10n.updRowProblem,
    _ => l10n.updYouHave('${u.installed}'),
  };
}

String _problemText(AppLocalizations l10n, AppUpdater u) => switch (u.problem) {
  UpdateProblem.offline => l10n.updNoInternet,
  UpdateProblem.downloadFailed => l10n.updDownloadFailed,
  UpdateProblem.badFile => l10n.updBadFile,
  UpdateProblem.noSpace => l10n.updNoSpace(_mb(u.need)),
  UpdateProblem.installFailed => l10n.updInstallFailed,
  _ => l10n.updCheckFailed,
};

class _UpdateSheet extends StatelessWidget {
  const _UpdateSheet({required this.updater});

  final AppUpdater updater;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final u = updater;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: GreenWhite.inkMuted,
    );
    final info = u.latest;
    final newer = info != null && info.build > u.installed;
    final title = newer ? l10n.updNewTitle('${info.build}') : l10n.updTitle;

    Widget close(String label, {bool later = false}) => TextButton(
      key: Key(later ? 'update-later' : 'update-close'),
      style: TextButton.styleFrom(
        side: BorderSide.none,
        backgroundColor: GreenWhite.surfaceMuted,
      ),
      onPressed: () => Navigator.of(context).pop(later),
      child: Text(label),
    );

    Widget? content;
    var actions = <Widget>[close(l10n.updClose)];
    var icon = SolarIconsOutline.refreshCircle;
    var problem = false;

    if (!u.enabled) {
      content = Text(l10n.updOff);
    } else {
      switch (u.stage) {
        case UpdateStage.idle:
        case UpdateStage.checking:
          content = Row(
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.updChecking)),
            ],
          );
        case UpdateStage.upToDate:
          icon = SolarIconsOutline.checkCircle;
          content = Text(l10n.updUpToDate('${u.installed}'));
        case UpdateStage.downloading:
          final total = info?.size ?? 0;
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  key: const Key('update-progress'),
                  minHeight: 8,
                  value: total == 0 ? null : (u.got / total).clamp(0.0, 1.0),
                ),
              ),
              const SizedBox(height: 10),
              Text(l10n.updGettingMb(_mb(u.got), _mb(total))),
              const SizedBox(height: 4),
              Text(l10n.updGettingNote, style: quiet),
            ],
          );
        case UpdateStage.ready:
          icon = SolarIconsOutline.downloadMinimalistic;
          content = Text(l10n.updReadyBody);
          actions = [
            close(l10n.updLater, later: true),
            FilledButton(
              key: const Key('update-install'),
              onPressed: () => unawaited(u.install()),
              child: Text(l10n.updInstall),
            ),
          ];
        case UpdateStage.needsPermission:
          icon = SolarIconsOutline.shieldCheck;
          content = Text(l10n.updAllowBody);
          actions = [
            close(l10n.updLater, later: true),
            FilledButton(
              key: const Key('update-allow'),
              onPressed: () => unawaited(u.openPermission()),
              child: Text(l10n.updOpenSetting),
            ),
          ];
        case UpdateStage.failed:
          problem = true;
          icon = SolarIconsOutline.dangerCircle;
          content = Text(_problemText(l10n, u));
          actions = [
            close(l10n.updClose),
            FilledButton(
              key: const Key('update-again'),
              onPressed: () => unawaited(u.run(byHand: true)),
              child: Text(l10n.updTryAgain),
            ),
          ];
      }
    }

    return InputSheet(
      key: const Key('update-sheet'),
      title: Row(
        children: [
          Icon(
            icon,
            color: problem ? theme.colorScheme.error : GreenWhite.greenInk,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
        ],
      ),
      content: content,
      actions: actions,
    );
  }
}
