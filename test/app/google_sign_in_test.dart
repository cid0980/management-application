// "Continue with Google": the app side. Whether Google works at all also
// needs Google switched on in the Firebase console, which no test can check;
// these cover what the app does with every answer Firebase can give.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/google_in_app.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/login_screen.dart';
import 'package:fm_shop/ui/widgets/google_mark.dart';
import 'package:provider/provider.dart';

class _Auth implements FirebaseAuth {
  final changes = StreamController<User?>.broadcast();
  String? failWith;
  AuthProvider? asked;
  @override
  Stream<User?> authStateChanges() => changes.stream;
  @override
  User? get currentUser => null;
  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    asked = provider;
    final code = failWith;
    if (code != null) throw FirebaseAuthException(code: code);
    throw UnimplementedError('signed in (the real one returns a credential)');
  }

  AuthCredential? credential;
  @override
  Future<UserCredential> signInWithCredential(AuthCredential c) async {
    credential = c;
    throw UnimplementedError('signed in (the real one returns a credential)');
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late _Auth fa;
  late AuthState auth;
  setUp(() {
    fa = _Auth();
    auth = AuthState(auth: fa);
    // Where the in-app sheet is not set up: the browser page, as before.
    inAppGoogleSignIn = () async => const InAppGoogle.unavailable();
    inAppGoogleSignOut = () async {};
  });
  tearDown(() => auth.dispose());

  group('the in-app Google sheet', () {
    test('an account picked there signs in to Firebase with its token, and '
        'no browser page opens', () async {
      inAppGoogleSignIn = () async => const InAppGoogle.token('id-token-1');
      await auth.signInWithGoogle().catchError((_) => false);
      expect(fa.credential, isA<OAuthCredential>());
      expect((fa.credential! as OAuthCredential).idToken, 'id-token-1');
      expect(fa.credential!.providerId, 'google.com');
      expect(fa.asked, isNull);
    });

    test('closing the sheet is not an error and opens nothing else', () async {
      inAppGoogleSignIn = () async => const InAppGoogle.canceled();
      expect(await auth.signInWithGoogle(), isFalse);
      expect(auth.error, isNull);
      expect(auth.loading, isFalse);
      expect(fa.asked, isNull);
      expect(fa.credential, isNull);
    });

    test('not set up on this phone: the browser page opens instead', () async {
      fa.failWith = 'canceled';
      await auth.signInWithGoogle();
      expect(fa.asked, isA<GoogleAuthProvider>());
      expect(fa.credential, isNull);
    });

    test('signing out forgets the Google account picked', () async {
      var forgot = 0;
      inAppGoogleSignOut = () async => forgot++;
      await auth.signOut().catchError((_) {});
      expect(forgot, 1);
    });
  });

  test('it asks Firebase for Google, with the email', () async {
    fa.failWith = 'canceled';
    await auth.signInWithGoogle();
    expect(fa.asked, isA<GoogleAuthProvider>());
    expect((fa.asked! as GoogleAuthProvider).providerId, 'google.com');
  });

  for (final closed in [
    'canceled',
    'popup-closed-by-user',
    'web-context-canceled',
  ]) {
    test('closing the Google page ($closed) is not an error', () async {
      fa.failWith = closed;
      expect(await auth.signInWithGoogle(), isFalse);
      expect(auth.error, isNull);
      expect(auth.loading, isFalse);
    });
  }

  test('Google not switched on is said plainly, not as a code', () async {
    fa.failWith = 'operation-not-allowed';
    await auth.signInWithGoogle();
    expect(auth.error, 'Google sign-in is not switched on for this app yet');
    expect(auth.loading, isFalse);
  });

  test('an email that has a password login says to use the password', () async {
    fa.failWith = 'account-exists-with-different-credential';
    await auth.signInWithGoogle();
    expect(auth.error, contains('sign in with the password'));
  });

  test('no connection and anything unknown have their own words', () async {
    fa.failWith = 'network-request-failed';
    await auth.signInWithGoogle();
    expect(auth.error, contains('Could not reach the server'));
    fa.failWith = 'something-new';
    await auth.signInWithGoogle();
    expect(
      auth.error,
      'Google sign-in did not finish. Try again. (code: something-new)',
    );
  });

  test('without Firebase (local mode) it does nothing', () async {
    final local = AuthState();
    addTearDown(local.dispose);
    expect(await local.signInWithGoogle(), isFalse);
  });

  Future<void> pumpLogin(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('the login screen offers Continue with Google under the '
      'password form', (tester) async {
    fa.changes.add(null);
    await pumpLogin(tester);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('or'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('login-google'))).dy,
      greaterThan(tester.getTopLeft(find.byKey(const Key('login-submit'))).dy),
    );
  });

  testWidgets('tapping it with Google off says so on the screen', (
    tester,
  ) async {
    fa.changes.add(null);
    fa.failWith = 'operation-not-allowed';
    await pumpLogin(tester);
    await tester.tap(find.byKey(const Key('login-google')));
    await tester.pump();
    await tester.pump();
    expect(
      find.text('Google sign-in is not switched on for this app yet'),
      findsOneWidget,
    );
  });

  testWidgets('the button says what it is doing while Google opens', (
    tester,
  ) async {
    fa.changes.add(null);
    await pumpLogin(tester);
    // A never-answering provider stands in for the Google page being open.
    final gate = Completer<void>();
    final slow = _SlowAuth(gate);
    final slowAuth = AuthState(auth: slow);
    addTearDown(slowAuth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: slowAuth,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    slow.changes.add(null);
    await tester.pump();
    await tester.tap(find.byKey(const Key('login-google')));
    await tester.pump();
    expect(find.text('Opening Google…'), findsOneWidget);
    gate.complete();
    await tester.pump();
  });

  testWidgets('Continue with Google shows Google\'s own four-colour G', (
    tester,
  ) async {
    fa.changes.add(null);
    await pumpLogin(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('login-google')),
        matching: find.byType(GoogleMark),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Forgotten password is always tappable; with no email it says '
      'what to do', (tester) async {
    fa.changes.add(null);
    await pumpLogin(tester);
    final forgot = find.byKey(const Key('login-forgot'));
    expect(tester.widget<TextButton>(forgot).onPressed, isNotNull);
    await tester.tap(forgot);
    await tester.pump();
    expect(
      find.text('Type your email above, then tap "Forgotten password".'),
      findsOneWidget,
    );
  });
}

class _SlowAuth extends _Auth {
  _SlowAuth(this.gate);
  final Completer<void> gate;
  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    await gate.future;
    throw FirebaseAuthException(code: 'canceled');
  }
}
