/// A FORM THAT SAVES WITHOUT BEING SHOWN (owner, 31 December 2026: "Why it
/// open form it needs to save the form")
///
/// The assistant's chat asks for everything a form needs, then saves through
/// that very form, filled in from its draft and never seen: the same checks,
/// the same save and the same steps after it. There is no second copy of
/// either.
library;

import 'package:flutter/material.dart';

/// Told what still has to be filled in (field name to rule text), when the
/// form would not save. Empty: the save itself did not go through, and that
/// was said already.
typedef FormNeeds = void Function(Map<String, String> errors);

/// Runs [form] over the page, unseen, until it closes itself.
Future<T?> runUnseenForm<T>(BuildContext context, WidgetBuilder form) =>
    Navigator.of(context, rootNavigator: true).push<T>(
      PageRouteBuilder<T>(
        opaque: false,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, _, _) => Stack(
          children: [
            // Nothing under it is tapped while it saves.
            const ModalBarrier(dismissible: false),
            Offstage(
              // No box of it may bring the keyboard up.
              child: ExcludeFocus(child: form(context)),
            ),
          ],
        ),
      ),
    );

/// The form as it is seen: a sheet over the whole app.
Future<Object?> showFormOverPage(BuildContext context, WidgetBuilder form) =>
    showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      // No swipe-down close: a slip of the thumb lost a half-filled form
      // (owner, 2026-12-17). Back, a tap outside and the X close it, and
      // they ask first once something was typed (DiscardGuard.guardClose).
      showDragHandle: false,
      enableDrag: false,
      useSafeArea: true,
      // Over the whole app, not inside the tab: the title bar and the bottom
      // bar would otherwise take a third of a small phone away from the form.
      useRootNavigator: true,
      builder: form,
    );
