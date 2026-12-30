import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/reminders/voice.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/voice_settings.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';

class _Voice extends PhoneVoice {
  _Voice(this.answer);
  final VoiceResult answer;
  final said = <(String, String, double)>[];

  /// Set to hold the sound back, as a slow voice does.
  Completer<void>? sound, end;
  final warmed = <String>[];

  @override
  Future<void> warm(String language) async => warmed.add(language);

  @override
  Future<void> finished() async => end?.future;

  @override
  Future<VoiceResult> say(
    String text, {
    required String language,
    double rate = 1,
    bool now = false,
    bool heard = false,
  }) async {
    said.add((text, language, rate));
    expect(heard, isTrue);
    await sound?.future;
    return answer;
  }
}

Future<(VoicePrefs, _Voice)> pump(
  WidgetTester tester, {
  VoiceResult answer = VoiceResult.ok,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(360, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final prefs = VoicePrefs();
  final voice = _Voice(answer);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<VoicePrefs>.value(value: prefs),
        Provider<PhoneVoice>.value(value: voice),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const [VoiceSection()],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (prefs, voice);
}

void main() {
  testWidgets('off at first; what is picked is kept and is what is said', (
    tester,
  ) async {
    final (prefs, voice) = await pump(tester);
    expect(prefs.on, isFalse);
    expect(find.byKey(const Key('voice-before')), findsNothing);
    await tester.tap(find.byKey(const Key('voice-new-jobs')));
    await tester.tap(find.byKey(const Key('voice-due')));
    await tester.pumpAndSettle();
    expect(prefs.newJobs && prefs.dueSoon, isTrue);
    await tester.tap(find.byKey(const Key('voice-before-30')));
    await tester.tap(find.byKey(const Key('voice-speed-slow')));
    await tester.pumpAndSettle();
    expect(prefs.before, 30);
    await tester.tap(find.byKey(const Key('voice-play')));
    await tester.pumpAndSettle();
    expect(voice.said.single, (
      'Job 1234. Samsung A50. Delivery due in 30 minutes.',
      'en',
      0.75,
    ));
    await tester.tap(find.byKey(const Key('voice-language-ta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('voice-play')));
    await tester.pumpAndSettle();
    expect(voice.said.last.$2, 'ta');
    expect(voice.said.last.$1, startsWith('வேலை 1234.'));
    expect(find.byKey(const Key('voice-problem')), findsNothing);
  });

  testWidgets('Play turns until the sound comes, then says it is playing', (
    tester,
  ) async {
    final (_, voice) = await pump(tester);
    expect(voice.warmed, ['en']);
    voice.sound = Completer();
    voice.end = Completer();
    await tester.tap(find.byKey(const Key('voice-play')));
    await tester.pump();
    expect(find.text('Getting the voice ready…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Tapped again while it waits: not said twice.
    await tester.tap(find.byKey(const Key('voice-play')));
    await tester.pump();
    expect(voice.said, hasLength(1));

    voice.sound!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Playing'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    voice.end!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Play it'), findsOneWidget);
  });

  testWidgets('a phone with no such voice says so, with a way to get it', (
    tester,
  ) async {
    await pump(tester, answer: VoiceResult.noVoice);
    await tester.tap(find.byKey(const Key('voice-play')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('voice-problem')), findsOneWidget);
    expect(find.byKey(const Key('voice-get')), findsOneWidget);
  });

  for (final code in ['ta', 'hi']) {
    testWidgets('fits a narrow phone in $code', (tester) async {
      final (prefs, _) = await pump(tester, locale: Locale(code));
      await prefs.setDueSoon(true);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
