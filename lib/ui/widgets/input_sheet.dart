import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'field_help.dart';
import '../theme/green_white.dart';

/// FILLING SOMETHING IN: A SHEET FROM THE BOTTOM, NOT A BOX IN THE MIDDLE
///
/// A price, a reason, a quantity, a payment: each used to open a small box
/// in the middle of the screen, the way old desktop software asks. On a phone
/// the thumb is at the bottom, the keyboard comes up from the bottom, and the
/// app's own forms already open there — so these do too. The box keeps clear
/// of the keyboard, and the buttons sit side by side at full width like the
/// forms' own Save buttons (stacked when there are three or more).
///
/// "Are you sure?" and "that did not save" come up the same way
/// ([confirmSheet], [showMessageSheet]): nothing in the app pops up in the
/// middle of the screen.
///
/// [askBeforeClose]: a sheet full of boxes (a money sheet) is not closed by
/// pulling it down; Back, the × and a tap outside ask first when something
/// was typed. Its content is then wrapped in [AskBeforeClose], which says
/// what counts as typed (flow review 47, as the supplier's New purchase).
Future<T?> showInputSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool askBeforeClose = false,
}) => showModalBottomSheet<T>(
  context: context,
  // Over the bottom bar, like every form in the app.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  // Pulled while scrolling, it closed with what was typed lost.
  enableDrag: !askBeforeClose,
  // The sheet ends above the phone's own back / home buttons: without this
  // Done and Add sat behind them on gesture-less phones (seen on the
  // owner's Samsung, 2026-12-07). SafeArea drops to 0 when the keyboard is up.
  builder: (context) => SafeArea(top: false, child: builder(context)),
);

/// ASK BEFORE A SHEET FULL OF BOXES CLOSES (flow review 47)
///
/// Back, the × and a tap outside close the sheet at once when nothing was
/// typed ([typed] false), and otherwise ask the forms' own question first:
/// the same as the supplier's New purchase (bug review 40). Its own buttons
/// (Cancel, Save) close it as before. Open it with
/// `showInputSheet(askBeforeClose: true)`, so the sheet does not close on
/// a pull either.
class AskBeforeClose extends StatefulWidget {
  const AskBeforeClose({super.key, required this.typed, required this.child});

  /// Something was typed or picked: closing would lose it.
  final bool Function() typed;
  final Widget child;

  @override
  State<AskBeforeClose> createState() => _AskBeforeCloseState();
}

class _AskBeforeCloseState extends State<AskBeforeClose> {
  bool _asking = false;

  Future<void> _askToClose() async {
    final navigator = Navigator.of(context);
    if (!widget.typed()) {
      navigator.pop();
      return;
    }
    if (_asking) return;
    _asking = true;
    final l10n = context.l10n;
    final sure = await confirmSheet(
      context,
      title: l10n.discardChangesTitle,
      body: l10n.discardChangesBody,
      yes: l10n.discardChangesYes,
      no: l10n.keepEditing,
      yesKey: const Key('discard-confirm'),
    );
    _asking = false;
    if (sure && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _askToClose();
    },
    child: widget.child,
  );
}

/// The inside of an input sheet: a title, the fields, the buttons.
///
/// Takes the same three things an AlertDialog did, so moving a dialog here is
/// a rename. A TextButton among [actions] (the usual Cancel) is drawn with a
/// border, so the two buttons read as a pair.
class InputSheet extends StatelessWidget {
  const InputSheet({
    super.key,
    this.title,
    this.subtitle,
    this.help,
    this.closable = false,
    this.content,
    this.actions = const [],
    this.picture,
  });

  final Widget? title;

  /// A picture above the title, centred: the sale-done drawing on the
  /// thank-you sheet. Left out, the sheet starts with its title as before.
  final Widget? picture;

  /// One grey line under the title: a fact (a name, an amount), never a note
  /// that explains. That is [help].
  final String? subtitle;

  /// What the sheet is for, behind the (i) beside the title. No explaining
  /// note sits on a page (owner, 2026-12-29).
  final String? help;

  /// A round × at the title's end (the Sheet 1 style): closes with nothing.
  final bool closable;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final head = [
      if (picture case final picture?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Center(child: picture),
        ),
      if (title != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SheetTitle(
            title: title!,
            subtitle: subtitle,
            help: help,
            closable: closable,
          ),
        ),
      ?content,
    ];
    final buttons = actions.isEmpty
        ? null
        : TextButtonTheme(
            data: TextButtonThemeData(style: theme.outlinedButtonTheme.style),
            // Two buttons sit side by side. Three or more would be
            // crushed into thin strips (and cut in Tamil), so they are
            // stacked at full width, the last one - the main action - on
            // top, the way the Cancel-then-Save order reads upwards.
            child: actions.length <= 2
                ? Row(
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Expanded(child: actions[i]),
                      ],
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = actions.length - 1; i >= 0; i--) ...[
                        if (i < actions.length - 1) const SizedBox(height: 10),
                        actions[i],
                      ],
                    ],
                  ),
          );
    return _TypeAtOnce(
      child: Padding(
        // Clear of the keyboard.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            // ONE HAND (owner, 2026-12-24): one or two buttons stay at the
            // bottom of the sheet, where the thumb is, and only the boxes
            // above them scroll. A long sheet (New purchase, Invite) or one
            // with the keyboard up used to scroll Save out of reach. Three
            // or more stacked buttons are a list of choices: they scroll with
            // the rest, so the boxes keep their room on a small phone.
            final pinned =
                buttons != null && actions.length <= 2 && box.hasBoundedHeight;
            if (!pinned) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...head,
                    if (buttons != null) ...[
                      const SizedBox(height: 24),
                      buttons,
                    ],
                  ],
                ),
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: head,
                    ),
                  ),
                ),
                Padding(
                  key: const Key('sheet-buttons'),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: buttons,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// THE KEYBOARD COMES UP BY ITSELF
///
/// A small form whose first thing is a text box opens ready to type in: the
/// box bigger, the keyboard up (owner, 30 Dec 2026: Add a cost did it, Add a
/// repair did not). One that starts with something to tap (a way to pay, a
/// tick) waits, so the keyboard does not cover it.
class _TypeAtOnce extends StatefulWidget {
  const _TypeAtOnce({required this.child});

  final Widget child;

  @override
  State<_TypeAtOnce> createState() => _TypeAtOnceState();
}

class _TypeAtOnceState extends State<_TypeAtOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus());
  }

  void _focus() {
    if (!mounted) return;
    // A box that asks for the keyboard itself (autofocus) has it already.
    if (FocusScope.of(context).focusedChild != null) return;
    final box = _first(context as Element);
    if (box == null || box.widget.readOnly) return;
    if (box.widget.focusNode.canRequestFocus) {
      box.widget.focusNode.requestFocus();
    }
  }

  /// The first text box, or null when something to tap comes before it. The
  /// marks (?, i, x) do not count.
  static EditableTextState? _first(Element from) {
    EditableTextState? found;
    var stop = false;
    void look(Element e) {
      if (stop) return;
      final w = e.widget;
      if (w is IconButton || w is Offstage && w.offstage) return;
      if (w is EditableText) {
        found = (e as StatefulElement).state as EditableTextState;
        stop = true;
        return;
      }
      if (w is ButtonStyleButton ||
          w is InkResponse && w.onTap != null ||
          w is Checkbox ||
          w is Switch) {
        stop = true;
        return;
      }
      e.visitChildElements(look);
    }

    from.visitChildElements(look);
    return found;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A list to pick one from, as a sheet: a title and full-width rows.
class PickSheet extends StatelessWidget {
  const PickSheet({super.key, required this.title, required this.children});

  final Widget title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.titleLarge,
            child: title,
          ),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    ),
  );
}

/// "Are you sure?" from the bottom: [yes] and [no] side by side. True only
/// for [yes]; swiping it away is a no.
Future<bool> confirmSheet(
  BuildContext context, {
  required String title,
  String? body,
  required String yes,
  required String no,
  Key? yesKey,
  bool destructive = true,
}) async {
  final answer = await showInputSheet<bool>(
    context: context,
    builder: (sheet) {
      final scheme = Theme.of(sheet).colorScheme;
      return InputSheet(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            key: const Key('confirm-no'),
            // No line round it, but a grey ground: a button, not bare words
            // (owner, 2026-12-29).
            style: TextButton.styleFrom(
              side: const BorderSide(color: GreenWhite.edge),
              backgroundColor: GreenWhite.surfaceMuted,
            ),
            onPressed: () => Navigator.of(sheet).pop(false),
            child: Text(no),
          ),
          FilledButton(
            key: yesKey ?? const Key('confirm-yes'),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(sheet).pop(true),
            child: Text(yes),
          ),
        ],
      );
    },
  );
  return answer == true;
}

/// Something to read and close — "that did not save, because…" — from the
/// bottom, with an icon in front of the title.
Future<void> showMessageSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String ok,
  IconData icon = SolarIconsOutline.dangerCircle,
  bool error = true,
}) => showInputSheet<void>(
  context: context,
  builder: (sheet) {
    final scheme = Theme.of(sheet).colorScheme;
    return InputSheet(
      key: const Key('message-sheet'),
      title: Row(
        children: [
          Icon(icon, color: error ? scheme.error : scheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(body),
      actions: [
        FilledButton(
          key: const Key('message-ok'),
          onPressed: () => Navigator.of(sheet).pop(),
          child: Text(ok),
        ),
      ],
    );
  },
);

/// A sheet's title, its question under it in grey, and the round × that
/// closes it (Sheet 1 style, owner's pick 2026-12-08).
class SheetTitle extends StatelessWidget {
  const SheetTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.help,
    this.closable = true,
    this.onClose,
  });

  final Widget title;
  final String? subtitle;

  /// Opened by the (i) beside the title.
  final String? help;
  final bool closable;

  /// What × does; closes the sheet with nothing when not given.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      // A title alone is level with its ×.
      crossAxisAlignment: subtitle == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      child: title,
                    ),
                  ),
                  if (help case final words?)
                    HelpButton(
                      title: switch (title) {
                        Text(:final data?) => data,
                        _ => context.l10n.helpWhatIsThis,
                      },
                      body: words,
                      size: 20,
                    ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        if (closable) ...[
          const SizedBox(width: 12),
          SheetCloseButton(onPressed: onClose),
        ],
      ],
    );
  }
}

/// The round white × at the top right of a sheet.
class SheetCloseButton extends StatelessWidget {
  const SheetCloseButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: MaterialLocalizations.of(context).closeButtonTooltip,
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: const CircleBorder(),
      child: InkWell(
        key: const Key('sheet-close'),
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(SolarIconsOutline.closeCircle, size: 22),
        ),
      ),
    ),
  );
}

/// One of the usual answers at the top of a sheet, as a pill; dark when it
/// is what is picked now.
class QuickPill extends StatelessWidget {
  const QuickPill({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerLowest,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
