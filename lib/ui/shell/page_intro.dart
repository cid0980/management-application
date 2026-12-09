import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../widgets/info_box.dart';

/// What a page under More is for, in one or two plain sentences, or null for
/// a page that explains itself (Home, the tabs, Settings, Attendance, Staff).
String? pageIntroFor(AppLocalizations l10n, String location) =>
    switch (location) {
      '/customers' => l10n.introCustomers,
      '/due-payments' => l10n.introDuePayments,
      '/enquiries' => l10n.introEnquiries,
      '/scanner' => l10n.introScanner,
      '/admin/labels' => l10n.introLabels,
      '/expenses' => l10n.introExpenses,
      '/suppliers' => l10n.introSuppliers,
      '/reports' => l10n.introReports,
      '/admin/ratings' => l10n.introRatings,
      '/admin/tasks' => l10n.introTasksAdmin,
      '/tasks' => l10n.introTasksStaff,
      '/admin/import-contacts' => l10n.introImportContacts,
      _ => null,
    };

/// Which intros this phone has closed with "Got it". Read once, kept in
/// memory, saved on the phone. It never stops the page from working: if the
/// phone's storage cannot be read, the box simply shows.
class PageIntroMemory {
  PageIntroMemory._();

  static final Set<String> _closed = {};
  static bool _loaded = false;
  static const _key = 'page-intros-closed';

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      _closed.addAll(p.getStringList(_key) ?? const []);
    } catch (_) {}
  }

  static bool isClosed(String location) => _closed.contains(location);

  /// Bumped on every change, so the box and the button stay in step.
  static final changes = ValueNotifier<int>(0);

  static Future<void> setClosed(String location, bool closed) async {
    closed ? _closed.add(location) : _closed.remove(location);
    changes.value++;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_key, _closed.toList());
    } catch (_) {}
  }

  /// For tests.
  static void reset() {
    _closed.clear();
    _loaded = false;
  }
}

/// The "What is this for?" box above a More page, until "Got it".
class PageIntro extends StatefulWidget {
  const PageIntro({super.key, required this.location});

  final String location;

  @override
  State<PageIntro> createState() => _PageIntroState();
}

class _PageIntroState extends State<PageIntro> {
  @override
  void initState() {
    super.initState();
    PageIntroMemory.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: PageIntroMemory.changes,
    builder: (context, _, _) => _box(context),
  );

  Widget _box(BuildContext context) {
    final text = pageIntroFor(context.l10n, widget.location);
    final show = text != null && !PageIntroMemory.isClosed(widget.location);
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: !show
          ? const SizedBox(width: double.infinity)
          : Padding(
              key: Key('page-intro-${widget.location}'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Stack(
                children: [
                  InfoBox(title: context.l10n.setWhatIsThis, body: text),
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: TextButton(
                      key: const Key('page-intro-close'),
                      onPressed: () async {
                        await PageIntroMemory.setClosed(widget.location, true);
                      },
                      child: Text(context.l10n.introGotIt),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The ⓘ button in the top bar that brings a closed intro back.
class PageIntroButton extends StatelessWidget {
  const PageIntroButton({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    if (pageIntroFor(context.l10n, location) == null) {
      return const SizedBox.shrink();
    }
    return IconButton(
      key: const Key('page-intro-open'),
      tooltip: context.l10n.setWhatIsThis,
      icon: const Icon(SolarIconsOutline.infoCircle),
      onPressed: () async {
        await PageIntroMemory.setClosed(location, false);
      },
    );
  }
}
