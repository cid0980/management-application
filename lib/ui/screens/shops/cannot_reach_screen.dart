import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/shop_picture.dart';

/// CANNOT REACH THE SERVER
///
/// Shown when the app could not find out whether this login has a shop (no
/// connection, a timeout). It is not "Set up your shop": that page offers
/// "Create the shop" and "Delete my account" to somebody who may own one. It
/// tries again on its own; "Try again" does it now, "Sign out" leaves.
class CannotReachScreen extends StatefulWidget {
  const CannotReachScreen({super.key});

  @override
  State<CannotReachScreen> createState() => _CannotReachScreenState();
}

class _CannotReachScreenState extends State<CannotReachScreen> {
  bool _trying = false;

  Future<void> _again() async {
    final auth = context.read<AuthState>();
    setState(() => _trying = true);
    await auth.retrySignIn();
    if (mounted) setState(() => _trying = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.watch<AuthState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          // Scrolls on a short screen (phone on its side), now the picture
          // is taller than the old icon.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: ShopPicture(Picture.offline)),
                const SizedBox(height: 16),
                Text(
                  l10n.cannotReachTitle,
                  key: const Key('cannot-reach-title'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.cannotReachBody(auth.user?.email ?? ''),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('cannot-reach-retry'),
                  onPressed: _trying ? null : _again,
                  child: Text(_trying ? l10n.cannotReachTrying : l10n.tryAgain),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('cannot-reach-signout'),
                  onPressed: () => auth.signOut(),
                  child: Text(l10n.signOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
