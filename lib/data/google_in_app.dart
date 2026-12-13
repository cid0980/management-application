import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// GOOGLE SIGN-IN INSIDE THE APP
///
/// "Continue with Google" used to open Google's page in Chrome. On Android
/// the phone's own Google account sheet (Credential Manager) slides up over
/// the app instead, as in other apps. That sheet needs the app registered
/// with Google: an Android OAuth client with the signing key's SHA-1, and the
/// web client in google-services.json. Until both are there it cannot run,
/// and the old browser page is used, so the button always does something.
enum InAppGoogleOutcome {
  /// Signed in: [InAppGoogle.idToken] goes to Firebase.
  token,

  /// The person closed the sheet.
  canceled,

  /// The sheet cannot run on this phone or build: use the browser page.
  unavailable,
}

class InAppGoogle {
  const InAppGoogle.token(String this.idToken)
    : outcome = InAppGoogleOutcome.token;
  const InAppGoogle.canceled()
    : outcome = InAppGoogleOutcome.canceled,
      idToken = null;
  const InAppGoogle.unavailable()
    : outcome = InAppGoogleOutcome.unavailable,
      idToken = null;

  final InAppGoogleOutcome outcome;
  final String? idToken;
}

/// A "closed" answer quicker than this came before any sheet was on screen:
/// the sign-up with Google is not set up (a missing SHA-1 answers this way),
/// not a person changing their mind.
const kTooQuickToBeAPerson = Duration(milliseconds: 1200);

/// Swapped in tests.
Future<InAppGoogle> Function() inAppGoogleSignIn = _signIn;

/// Forgets the account picked, so the next sign-in asks again. Swapped in
/// tests.
Future<void> Function() inAppGoogleSignOut = _signOut;

bool _ready = false;

/// Set once the sheet failed for want of set-up: this session goes straight
/// to the browser page.
bool _notSetUp = false;

Future<InAppGoogle> _signIn() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android || _notSetUp) {
    return const InAppGoogle.unavailable();
  }
  final started = DateTime.now();
  try {
    final google = GoogleSignIn.instance;
    if (!_ready) {
      // The web client ID comes from google-services.json by itself.
      await google.initialize();
      _ready = true;
    }
    if (!google.supportsAuthenticate()) {
      return const InAppGoogle.unavailable();
    }
    final account = await google.authenticate(scopeHint: const ['email']);
    final token = account.authentication.idToken;
    if (token == null || token.isEmpty) {
      _notSetUp = true;
      return const InAppGoogle.unavailable();
    }
    return InAppGoogle.token(token);
  } on GoogleSignInException catch (e) {
    final quick = DateTime.now().difference(started) < kTooQuickToBeAPerson;
    if (e.code == GoogleSignInExceptionCode.canceled && !quick) {
      return const InAppGoogle.canceled();
    }
    if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
        e.code == GoogleSignInExceptionCode.providerConfigurationError ||
        e.code == GoogleSignInExceptionCode.canceled) {
      _notSetUp = true;
    }
    return const InAppGoogle.unavailable();
  } catch (_) {
    return const InAppGoogle.unavailable();
  }
}

Future<void> _signOut() async {
  if (!_ready) return;
  try {
    await GoogleSignIn.instance.signOut();
  } catch (_) {
    // Nothing to forget.
  }
}
