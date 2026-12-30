import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../data/demo_stores.dart';
import '../../data/reminders/voice.dart';
import '../../data/service_repository.dart';
import '../../domain/reminders/voice_lines.dart';
import '../../domain/service/service_order.dart';
import '../../l10n/app_localizations.dart';

/// Says new jobs and jobs soon due aloud, while the app is open on this
/// phone (Settings › Reminders › Voice announcements). Draws nothing.
class VoiceAnnouncer extends StatefulWidget {
  const VoiceAnnouncer({super.key});

  @override
  State<VoiceAnnouncer> createState() => _VoiceAnnouncerState();
}

class _VoiceAnnouncerState extends State<VoiceAnnouncer>
    with WidgetsBindingObserver {
  final DateTime _since = DateTime.now();
  Timer? _tick;
  bool _busy = false;
  bool _open = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _open = state == AppLifecycleState.resumed;
    if (_open) unawaited(_look());
  }

  @override
  void dispose() {
    _tick?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  T? _maybe<T>({bool listen = false}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _look() async {
    if (!mounted || !_open || _busy) return;
    final prefs = _maybe<VoicePrefs>();
    final voice = _maybe<PhoneVoice>();
    final service = _maybe<ServiceRepository>();
    final auth = _maybe<AuthState>();
    final uid = auth?.user?.uid ?? '';
    if (prefs == null || voice == null || service == null) return;
    if (!prefs.on || uid.isEmpty || service.loading) return;
    if (_maybe<TourSandbox>()?.active ?? false) return;
    final now = DateTime.now();
    final isAdmin = auth?.isAdmin ?? false;
    final lines = [
      if (prefs.newJobs)
        ...newJobLines(
          service.orders,
          myUid: uid,
          isAdmin: isAdmin,
          since: _since,
          now: now,
          said: prefs.said,
        ),
      if (prefs.dueSoon)
        ...dueSoonLines(
          service.orders,
          myUid: uid,
          isAdmin: isAdmin,
          before: prefs.before,
          now: now,
          said: prefs.said,
        ),
    ];
    if (lines.isEmpty) return;
    _busy = true;
    try {
      final lang = prefs.language.isEmpty
          ? Localizations.localeOf(context).languageCode
          : prefs.language;
      final l10n = lookupAppLocalizations(Locale(lang));
      await prefs.markSaid(lines.map((l) => l.key));
      // Many at once (back after a while): the first few are enough.
      for (final l in lines.take(4)) {
        await voice.say(
          voiceText(l10n, l.order, minutes: l.minutes),
          language: lang,
          rate: prefs.rate,
        );
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = _maybe<VoicePrefs>(listen: true)?.on ?? false;
    if (on) {
      _maybe<ServiceRepository>(listen: true);
      _tick ??= Timer.periodic(const Duration(seconds: 20), (_) => _look());
      WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    } else {
      _tick?.cancel();
      _tick = null;
    }
    return const SizedBox.shrink();
  }
}

/// "Job 2. Samsung A50. Delivery due in 15 minutes."
String voiceText(AppLocalizations l10n, ServiceOrder o, {int? minutes}) =>
    voiceSentence(
      l10n,
      number: spokenJobNumber(o.orderNumber),
      device: o.device,
      minutes: minutes,
    );

String voiceSentence(
  AppLocalizations l10n, {
  required String number,
  required String device,
  int? minutes,
}) => [
  minutes == null ? l10n.voiceNewJob(number) : l10n.voiceJob(number),
  if (device.trim().isNotEmpty) device.trim(),
  if (minutes != null)
    minutes == 1 ? l10n.voiceDueInOne : l10n.voiceDueIn('$minutes'),
].map((p) => p.endsWith('.') ? p : '$p.').join(' ');
