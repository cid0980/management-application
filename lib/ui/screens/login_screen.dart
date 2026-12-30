import 'package:solar_icons/solar_icons.dart';

import '../widgets/busy_button.dart';
import '../widgets/google_mark.dart';
import '../widgets/shop_picture.dart';
import '../../domain/shops/membership.dart';

import '../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../theme/green_white.dart';

import 'package:provider/provider.dart';

import '../../l10n/rule_messages.dart';
import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';

import '../../app/auth_state.dart';
import '../widgets/form_jump.dart';
import '../widgets/shop_ui.dart';
import '../theme/label_above_border.dart' show boxIcon;
import '../widgets/page_buttons.dart';

/// THE GATE
///
/// The app is sold to many shops, so signing in is a real account — an email
/// and a password against Firebase Auth. One screen does both sign-in and
/// sign-up, because the difference matters to us and not to the person
/// standing at the counter: they either have an account or they are making
/// one, and a separate screen for each is a decision they should not have to
/// take before they have read anything.
///
/// Where they land afterwards is not this screen's business. A new owner goes
/// to create a shop, somebody invited by a shop owner goes straight into that
/// shop, and the router decides which from what `AuthState` resolved.
///
/// **Local mode** keeps the old behaviour: with no Firebase behind it, the
/// screen offers a role picker so every admin-only rule can still be walked
/// offline and in tests.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  bool _signingUp = false;
  bool _busy = false;
  bool _googleBusy = false;

  /// The eye on the password box: shows what was typed, to check it.
  bool _showPassword = false;
  Role _role = Role.admin;

  /// Boxes left empty when Sign in was tapped, with what to say under each.
  Map<String, String> _missing = const {};

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthState auth) async {
    // An empty box is said under that box, with the cursor put in it —
    // not sent off to come back as a server error.
    final missing = {
      if (_email.text.trim().isEmpty)
        'email': context.l10n.emailNeeded
      // Said under the Email box, not under Password (report 2 #15).
      else if (!looksLikeEmail(_email.text))
        'email': ruleText(context, 'That is not an email address'),
      if (_password.text.isEmpty) 'password': context.l10n.passwordNeeded,
    };
    setState(() => _missing = missing);
    if (missing.isNotEmpty) {
      await jumpToFirstError(context, missing.keys.map((k) => Key('login-$k')));
      return;
    }
    setState(() => _busy = true);
    if (_signingUp) {
      await auth.signUp(
        email: _email.text,
        password: _password.text,
        name: _name.text,
      );
    } else {
      await auth.signInWithPassword(
        email: _email.text,
        password: _password.text,
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _google(AuthState auth) async {
    setState(() => _googleBusy = true);
    await auth.signInWithGoogle();
    if (mounted) setState(() => _googleBusy = false);
  }

  Future<void> _forgot(AuthState auth) async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _missing = {'email': context.l10n.forgotNeedsEmail});
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    // Read before the await: the widget may be gone by the time Firebase
    // answers.
    final sent = context.l10n.resetLinkSent(email);
    await auth.sendPasswordReset(email);
    messenger.showSnackBar(SnackBar(content: Text(sent)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The app's name on the green of Mobiles, Repairs and Sales, so
          // the first thing anyone sees is the app they will be using.
          ColoredBox(
            color: GreenWhite.green,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: GreenWhite.onGreen,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        SolarIconsOutline.shop_2,
                        color: GreenWhite.greenInk,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.appTitle,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _signingUp
                                ? context.l10n.signUpSubtitle
                                : context.l10n.signInSubtitle,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: GreenWhite.onGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            // From the top, under the name: centred, it left an empty band
            // above the form on a tall phone.
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(24),
                  children: [
                    // The shop's welcome picture, on a phone tall enough to
                    // keep the form in view under it, and not while typing,
                    // when the keyboard needs the room.
                    if (MediaQuery.sizeOf(context).height >= 720 &&
                        MediaQuery.viewInsetsOf(context).bottom == 0) ...[
                      const Center(child: ShopPicture(Picture.welcome)),
                      const SizedBox(height: 8),
                    ],
                    if (auth.isLocal)
                      ..._localFields(auth, theme)
                    else
                      ..._accountFields(auth, theme),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _accountFields(AuthState auth, ThemeData theme) => [
    if (_signingUp) ...[
      BigBox(
        controller: _name,
        child: TextField(
          textInputAction: TextInputAction.next,
          key: const Key('login-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: context.l10n.yourName),
        ),
      ),
      const SizedBox(height: 12),
    ],
    BigBox(
      controller: _email,
      child: TextField(
        textInputAction: TextInputAction.next,
        key: const Key('login-email'),
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        decoration: InputDecoration(
          label: FieldLabel(context.l10n.email, required: true),
          errorText: _missing['email'],
        ),
        onChanged: (_) {
          auth.clearError();
          if (_missing.isNotEmpty) setState(() => _missing = const {});
        },
      ),
    ),
    const SizedBox(height: 12),
    BigBox(
      controller: _password,
      child: TextField(
        key: const Key('login-password'),
        controller: _password,
        obscureText: !_showPassword,
        enableSuggestions: false,
        autocorrect: false,
        decoration: InputDecoration(
          label: FieldLabel(context.l10n.password, required: true),
          suffixIcon: boxIcon(
            IconButton(
              key: const Key('login-password-show'),
              tooltip: _showPassword
                  ? context.l10n.hidePassword
                  : context.l10n.showPassword,
              icon: Icon(
                _showPassword
                    ? SolarIconsOutline.eyeClosed
                    : SolarIconsOutline.eye,
              ),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
          helperText: _signingUp ? context.l10n.atLeastSixChars : null,
          errorText: _missing['password'],
        ),
        onChanged: (_) {
          auth.clearError();
          if (_missing.isNotEmpty) setState(() => _missing = const {});
        },
        onSubmitted: (_) => _submit(auth),
      ),
    ),
    if (!_signingUp)
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          key: const Key('login-forgot'),
          // Always tappable: greyed out until an email was typed, it looked
          // broken. Without one it says what to do.
          onPressed: () => _forgot(auth),
          // A link, not a third big button.
          style: BoxAction.look(context),
          child: Text(context.l10n.forgottenPassword),
        ),
      ),

    if (auth.error != null) ...[
      const SizedBox(height: 12),
      Text(
        // Firebase's own wording is for developers. This is the shop's,
        // in the shop's language.
        ruleText(context, auth.error!),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    ],

    const SizedBox(height: 20),
    BusyButton(
      key: const Key('login-submit'),
      busy: _busy || auth.loading,
      busyLabel: _signingUp
          ? context.l10n.busyCreatingAccount
          : context.l10n.busySigningIn,
      onPressed: () => _submit(auth),
      label: _signingUp ? context.l10n.createAccount : context.l10n.signIn,
    ),
    const SizedBox(height: 16),
    Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(context.l10n.orDivider, style: theme.textTheme.bodySmall),
        ),
        const Expanded(child: Divider()),
      ],
    ),
    const SizedBox(height: 16),
    BusyButton(
      key: const Key('login-google'),
      outlined: true,
      busy: _googleBusy,
      busyLabel: context.l10n.busyGoogle,
      onPressed: () => _google(auth),
      label: context.l10n.continueWithGoogle,
      // White, with Google's own "G": how Google's sign-in buttons look in
      // every other app.
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: AppTheme.surface,
      ),
      mark: const GoogleMark(),
    ),
    const SizedBox(height: 8),
    TextButton(
      key: const Key('login-toggle'),
      onPressed: _busy
          ? null
          : () {
              auth.clearError();
              setState(() => _signingUp = !_signingUp);
            },
      child: Text(
        _signingUp ? context.l10n.haveAccount : context.l10n.setUpNewShop,
      ),
    ),
  ];

  /// No Firebase behind this — tests, and a device that could not reach it.
  /// The role is picked here so both sides of every admin-only rule can still
  /// be walked.
  List<Widget> _localFields(AuthState auth, ThemeData theme) => [
    Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(context.l10n.offlineModeNote),
      ),
    ),
    const SizedBox(height: 16),
    BigBox(
      controller: _email,
      child: TextField(
        textInputAction: TextInputAction.next,
        key: const Key('login-email'),
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          labelText: context.l10n.email,
          isDense: true,
        ),
      ),
    ),
    const SizedBox(height: 16),
    SegmentedButton<Role>(
      segments: [
        ButtonSegment(value: Role.admin, label: Text(context.l10n.roleAdmin)),
        ButtonSegment(value: Role.staff, label: Text(context.l10n.roleStaff)),
      ],
      selected: {_role},
      onSelectionChanged: (s) => setState(() => _role = s.first),
    ),
    const SizedBox(height: 20),
    FilledButton(
      key: const Key('login-submit'),
      onPressed: () => auth.signInLocally(
        email: _email.text.trim().isEmpty
            ? 'you@frenchmobiles.local'
            : _email.text,
        role: _role,
      ),
      child: Text(context.l10n.continueLabel),
    ),
  ];
}
