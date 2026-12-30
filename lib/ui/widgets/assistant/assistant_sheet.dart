import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../field_help.dart';
import '../../../app/auth_state.dart';
import '../../../app/nav.dart';
import '../../../data/service_repository.dart';
import '../../../domain/assistant/shop_messages.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/dashboard/board.dart' show DayPart, dayPartFor;
import '../../../domain/service/service_order.dart';
import '../../../domain/shops/membership.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../screens/sales/collect_dues.dart' show collectOldestFirst;
import '../../screens/service/service_detail_screen.dart'
    show handOverFromAssistant;
import '../../theme/green_white.dart';
import '../came_in_message.dart';
import '../contact_buttons.dart';
import '../input_sheet.dart';
import '../page_buttons.dart';
import '../../theme/shop_icons.dart';
import 'assistant_data.dart';
import 'assistant_hidden.dart';
import 'assistant_words.dart';

/// Opens today's messages. [host] is the page the button floats over: a
/// button's act (a page, Collect, a call) runs there once the sheet is
/// closed, so it lands where the person is.
Future<void> openAssistantSheet(
  BuildContext host, {
  List<ShopMember> members = const [],
}) => showInputSheet<void>(
  context: host,
  builder: (_) => AssistantSheet(host: host, members: members),
);

/// TODAY'S MESSAGES (the owner's yes to the new look, 2026-12-23)
///
/// The assistant's mark, a greeting and how many things need you, small
/// chips with the day's sums, then the messages in groups: Needs you now,
/// Money, Staff, Stock and bills, and Today so far (the profit, on black).
/// Each message is a chat bubble from the assistant: its sentence (names
/// and records tappable), a small line with the record's number and date,
/// and its button inside the card. Swiped left, a message hides until
/// tomorrow on this phone.
///
/// A name opens that person INSIDE this sheet, with a back arrow, never a
/// second sheet on top (NN/g's and eBay's bottom sheet guides: one sheet at
/// a time).
class AssistantSheet extends StatefulWidget {
  const AssistantSheet({
    super.key,
    required this.host,
    this.members = const [],
  });

  final BuildContext host;
  final List<ShopMember> members;

  @override
  State<AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends State<AssistantSheet> {
  /// The person open inside the sheet, or null for the list.
  Mention? _person;

  void _openPerson(Mention m) => setState(() => _person = m);

  void _back() => setState(() => _person = null);

  /// The message swiped away last, for Undo.
  String? _lastHidden;

  void _hidden(String key) => setState(() => _lastHidden = key);

  void _undo() {
    final key = _lastHidden;
    if (key == null) return;
    AssistantHidden.instance.show(key);
    setState(() => _lastHidden = null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AssistantHidden.instance,
      builder: (context, _) {
        final data = readAssistant(context, members: widget.members);
        final person = _person;
        return PopScope(
          // The phone's Back goes from a person to the list first.
          canPop: person == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: AnimatedSwitcher(
            duration: MediaQuery.of(context).disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: person == null
                ? _TodayView(
                    key: const ValueKey('today'),
                    data: data,
                    host: widget.host,
                    onPerson: _openPerson,
                    onHidden: _hidden,
                    onUndo: _lastHidden == null ? null : _undo,
                  )
                : _PersonView(
                    key: ValueKey('person-${person.kind.name}-${person.label}'),
                    mention: person,
                    data: data,
                    host: widget.host,
                    onBack: _back,
                  ),
          ),
        );
      },
    );
  }
}

/// The sheet's padding, and room for the keyboard.
Widget _sheetBody(BuildContext context, Key key, List<Widget> children) =>
    Padding(
      key: key,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );

/// A round × at the end of the sheet's top row.
class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('assistant-close'),
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    style: IconButton.styleFrom(
      minimumSize: const Size(44, 44),
      side: const BorderSide(color: GreenWhite.line),
    ),
    onPressed: () => Navigator.of(context).pop(),
    icon: const Icon(SolarIconsOutline.closeCircle, size: 20),
  );
}

/// The assistant's own mark: the round green button's face.
class AssistantMark extends StatelessWidget {
  const AssistantMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: GreenWhite.green,
      shape: BoxShape.circle,
    ),
    child: Icon(
      SolarIconsOutline.chatRoundDots,
      color: GreenWhite.onGreen,
      size: size * 0.52,
    ),
  );
}

/// "Ask or tell me anything": opens the chat.
class _AskBar extends StatelessWidget {
  const _AskBar({required this.host});

  final BuildContext host;

  @override
  Widget build(BuildContext context) => WideButton(
    key: const Key('assistant-ask'),
    filled: true,
    icon: SolarIconsOutline.chatRoundLine,
    label: context.l10n.chatOpen,
    onPressed: () {
      Navigator.of(context).pop();
      if (host.mounted) openPage(host, kChatPath);
    },
  );
}

class _TodayView extends StatelessWidget {
  const _TodayView({
    super.key,
    required this.data,
    required this.host,
    required this.onPerson,
    required this.onHidden,
    this.onUndo,
  });

  final AssistantData data;
  final BuildContext host;
  final ValueChanged<Mention> onPerson;

  /// A message was swiped away.
  final ValueChanged<String> onHidden;

  /// Brings the last one back; null when there is nothing to bring back.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    String? name;
    try {
      name = context.watch<AuthState>().user?.label;
    } on ProviderNotFoundException {
      name = null;
    }
    final first = (name ?? '').trim().split(' ').first;
    final greeting = switch (dayPartFor(DateTime.now())) {
      DayPart.morning => l10n.goodMorning,
      DayPart.afternoon => l10n.goodAfternoon,
      DayPart.evening => l10n.goodEvening,
    };
    final messages = data.messages;
    final chips = chipsOf(l10n, messages);
    final byGroup = <MessageGroup, List<ShopMessage>>{};
    for (final m in messages) {
      byGroup.putIfAbsent(m.group, () => []).add(m);
    }
    final today = byGroup[MessageGroup.today] ?? const <ShopMessage>[];
    final swipeable = messages.any(
      (m) => m.group != MessageGroup.notice && m.group != MessageGroup.today,
    );

    Widget card(ShopMessage m) => _MessageCard(
      key: Key('assistant-msg-${m.key}'),
      message: m,
      host: host,
      onPerson: onPerson,
      onHidden: onHidden,
    );

    return _sheetBody(context, const Key('assistant-sheet'), [
      Row(
        children: [
          const AssistantMark(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  first.isEmpty
                      ? greeting
                      : l10n.greetingNamed(greeting, first),
                  key: const Key('assistant-hello'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: GreenWhite.ink,
                  ),
                ),
                Text(
                  needsLine(l10n, data.badge),
                  key: const Key('assistant-needs'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: GreenWhite.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          // How it is used, behind the mark (owner, 2026-12-30).
          HelpButton(
            title: l10n.asstButton,
            body: swipeable
                ? '${l10n.asstHideHint} ${l10n.asstMoveHint}'
                : l10n.asstMoveHint,
          ),
          const _CloseButton(),
        ],
      ),
      const SizedBox(height: 14),
      _AskBar(host: host),
      if (chips.isNotEmpty) ...[
        const SizedBox(height: 14),
        Wrap(
          key: const Key('assistant-chips'),
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in chips) _Chip(text: c.text, alert: c.alert),
          ],
        ),
      ],
      if (onUndo case final undo?)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Container(
            key: const Key('assistant-hidden-note'),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
            decoration: BoxDecoration(
              color: GreenWhite.night,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  SolarIconsOutline.eyeClosed,
                  size: 18,
                  color: GreenWhite.onNightMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.asstHidden,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: GreenWhite.onNight,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('assistant-undo'),
                  onPressed: undo,
                  style: TextButton.styleFrom(
                    foregroundColor: GreenWhite.nightGreen,
                    minimumSize: const Size(48, 40),
                  ),
                  child: Text(l10n.asstUndo),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 8),
      if (messages.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              const Icon(
                SolarIconsOutline.checkCircle,
                size: 44,
                color: GreenWhite.greenInk,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.asstNeedsNone,
                key: const Key('assistant-all-clear'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      for (final m in byGroup[MessageGroup.notice] ?? const <ShopMessage>[])
        card(m),
      for (final g in const [
        MessageGroup.now,
        MessageGroup.money,
        MessageGroup.staff,
        MessageGroup.shop,
      ])
        if (byGroup[g] case final list? when list.isNotEmpty) ...[
          _GroupTitle(text: _groupName(l10n, g)),
          for (final m in list) card(m),
        ],
      if (today.isNotEmpty) ...[
        _GroupTitle(text: l10n.asstGroupToday),
        for (final m in today) _ProfitCard(message: m, host: host),
      ],
    ]);
  }
}

String _groupName(AppLocalizations l10n, MessageGroup g) => switch (g) {
  MessageGroup.now => l10n.asstGroupNow,
  MessageGroup.money => l10n.asstGroupMoney,
  MessageGroup.staff => l10n.asstGroupStaff,
  MessageGroup.shop => l10n.asstGroupShop,
  MessageGroup.today => l10n.asstGroupToday,
  MessageGroup.notice => '',
};

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: GreenWhite.inkMuted,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.alert});

  final String text;
  final bool alert;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: alert
          ? GreenWhite.lossInk.withValues(alpha: 0.08)
          : GreenWhite.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: alert
            ? GreenWhite.lossInk.withValues(alpha: 0.35)
            : GreenWhite.edge,
      ),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: alert ? GreenWhite.lossInk : GreenWhite.ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

IconData iconFor(Need need) => switch (need) {
  Need.couldNotRead => SolarIconsOutline.dangerTriangle,
  Need.lateRepair || Need.lateRepairs => SolarIconsOutline.clockCircle,
  Need.readyRepair || Need.readyRepairs => SolarIconsOutline.checkCircle,
  Need.awaitingApproval ||
  Need.awaitingApprovals => SolarIconsOutline.userSpeakRounded,
  Need.partsAwaiting => SolarIconsOutline.hourglass,
  Need.withOutside => SolarIconsOutline.routing,
  Need.dueToday => SolarIconsOutline.calendar,
  Need.callBack || Need.callBacks => SolarIconsOutline.phoneCalling,
  Need.stockMatch ||
  Need.stockMaybe ||
  Need.stockMatches => SolarIconsOutline.smartphone,
  Need.customerOwes || Need.moreCustomersOwe => SolarIconsOutline.walletMoney,
  Need.sellerOwed || Need.moreSellersOwed => SolarIconsOutline.handMoney,
  Need.labourOwed => SolarIconsOutline.sledgehammer,
  Need.supplierOwed => SolarIconsOutline.delivery,
  Need.payDue => SolarIconsOutline.banknote,
  Need.rewardDue => SolarIconsOutline.star,
  Need.staffLate => SolarIconsOutline.userRounded,
  Need.needsPrice || Need.needsPrices => SolarIconsOutline.tagPrice,
  Need.lowStock => SolarIconsOutline.boxMinimalistic,
  Need.pendingBills => SolarIconsOutline.bill,
  Need.profitToday => SolarIconsOutline.graphUp,
  Need.lossToday => SolarIconsOutline.graphDown,
};

bool _isAlert(Need need) =>
    need == Need.couldNotRead ||
    need == Need.lateRepair ||
    need == Need.lateRepairs ||
    need == Need.lossToday;

/// [text] with its amounts ("₹25,000") in bold.
List<TextSpan> _boldMoney(String text) {
  final out = <TextSpan>[];
  text.splitMapJoin(
    RegExp(r'₹\d[\d,]*(\.\d+)?'),
    onMatch: (m) {
      out.add(
        TextSpan(
          text: m[0],
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      return '';
    },
    onNonMatch: (t) {
      if (t.isNotEmpty) out.add(TextSpan(text: t));
      return '';
    },
  );
  return out;
}

/// The sentence, with its names and records as links.
Widget _sentence(
  BuildContext context,
  List<Part> parts, {
  required String tapKey,
  required void Function(Mention m) onTap,
  TextStyle? style,
  Color link = GreenWhite.greenInk,
}) {
  final base =
      style ??
      Theme.of(context).textTheme.bodyLarge
          ?.copyWith(color: GreenWhite.ink, height: 1.35);
  final linkStyle = base?.copyWith(color: link, fontWeight: FontWeight.w700);
  return Text.rich(
    TextSpan(
      style: base,
      children: [
        for (final p in parts)
          switch (p) {
            Words(:final text) => TextSpan(children: _boldMoney(text)),
            Tap(:final mention) => WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Semantics(
                button: true,
                child: InkWell(
                  key: Key('$tapKey-${mention.kind.name}'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => onTap(mention),
                  child: Text(mention.label, style: linkStyle),
                ),
              ),
            ),
          },
      ],
    ),
  );
}

/// One message on a white card: a round picture of what it is about, its
/// sentence, a small line with the record's number and date, and its button.
class _MessageCard extends StatelessWidget {
  const _MessageCard({
    super.key,
    required this.message,
    required this.host,
    required this.onPerson,
    required this.onHidden,
  });

  final ShopMessage message;
  final BuildContext host;
  final ValueChanged<Mention> onPerson;
  final ValueChanged<String> onHidden;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final m = message;
    final local = MaterialLocalizations.of(context);
    final parts = sentenceOf(
      l10n,
      m,
      monthName: (d) => local.formatMonthYear(d),
    );
    final meta = metaLine(
      l10n,
      m,
      now: DateTime.now(),
      shortDate: (d) => local.formatShortMonthDay(d),
    );
    final alert = _isAlert(m.need);
    final notice = m.need == Need.couldNotRead;
    final sentence = _sentence(
      context,
      parts,
      tapKey: 'assistant-tap-${m.key}',
      onTap: (mention) => _openMention(context, mention, host, onPerson),
    );
    final red = alert || notice;
    // White cards, what it is about in a round picture, and full-width
    // buttons (look A, owner, 2026-12-30).
    final bubble = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notice
            ? GreenWhite.lossInk.withValues(alpha: 0.06)
            : GreenWhite.surface,
        border: notice ? null : Border.all(color: GreenWhite.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: meta.isEmpty
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Container(
                key: alert ? Key('assistant-alert-${m.key}') : null,
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: red
                      ? GreenWhite.lossInk.withValues(alpha: 0.08)
                      : GreenWhite.soft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: red
                        ? GreenWhite.lossInk.withValues(alpha: 0.35)
                        : GreenWhite.edge,
                  ),
                ),
                child: Icon(
                  iconFor(m.need),
                  size: 21,
                  color: red ? GreenWhite.lossInk : GreenWhite.greenInk,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sentence,
                    if (!notice && meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        meta,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: GreenWhite.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (!notice) ...[
            const SizedBox(height: 12),
            // A phone they asked for came in: ring them, or write to them
            // (owner, 2026-12-30).
            if (m.match != null)
              _CameInButtons(message: m, host: host)
            else
              _ActButton(
                key: Key('assistant-act-${m.key}'),
                label: actLabel(l10n, m.act),
                icon: _actIcon(m.act),
                main: m.act == NextAct.handOver,
                onPressed: () => _run(context, m, host),
              ),
          ],
        ],
      ),
    );
    if (notice) return bubble;
    // Swiped left: hidden on this phone until tomorrow.
    return Dismissible(
      key: ValueKey('assistant-hide-${m.key}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        AssistantHidden.instance.hide(m.key);
        onHidden(m.key);
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: AlignmentDirectional.centerEnd,
        decoration: BoxDecoration(
          color: GreenWhite.surface,
          border: Border.all(color: GreenWhite.edge),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.asstHidden,
              style: theme.textTheme.labelLarge?.copyWith(
                color: GreenWhite.inkMuted,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(SolarIconsOutline.eyeClosed, color: GreenWhite.inkMuted),
          ],
        ),
      ),
      child: bubble,
    );
  }
}

/// A message's own button, inside its card: green for handing a phone
/// back, soft green for the rest.
class _ActButton extends StatelessWidget {
  const _ActButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.main = false,
    this.icon,
  });

  final IconData? icon;
  final String label;
  final VoidCallback onPressed;
  final bool main;

  @override
  Widget build(BuildContext context) {
    final words = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w700, fontSize: 13);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: main ? GreenWhite.green : GreenWhite.soft,
        foregroundColor: main ? GreenWhite.onGreen : GreenWhite.greenInk,
        minimumSize: Size(64, icon == null ? 40 : 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        side: main ? BorderSide.none : const BorderSide(color: GreenWhite.edge),
        shape: const StadiumBorder(),
        textStyle: words,
        elevation: 0,
      ),
      child: icon == null
          ? Text(label, maxLines: 1)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  Text(label, maxLines: 1),
                ],
              ),
            ),
    );
  }
}

/// The picture on a message's button.
IconData _actIcon(NextAct act) => switch (act) {
  NextAct.handOver => SolarIconsOutline.checkCircle,
  NextAct.collect => SolarIconsOutline.walletMoney,
  NextAct.pay => SolarIconsOutline.banknote,
  NextAct.call => SolarIconsOutline.phone,
  NextAct.setPrice => SolarIconsOutline.tagPrice,
  NextAct.open => SolarIconsOutline.squareArrowRightUp,
};

/// WhatsApp and Call for a customer whose phone came in. WhatsApp opens with
/// the message already written.
class _CameInButtons extends StatelessWidget {
  const _CameInButtons({required this.message, required this.host});

  final ShopMessage message;
  final BuildContext host;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _ActButton(
          key: Key('assistant-whatsapp-${message.key}'),
          label: context.l10n.contactWhatsApp,
          icon: ShopIcons.whatsapp,
          main: true,
          onPressed: () {
            final text = _cameInText(context, message);
            Navigator.of(context).pop();
            if (host.mounted) {
              openContactLink(host, whatsAppUri(message.who?.phone, text));
            }
          },
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _ActButton(
          key: Key('assistant-act-${message.key}'),
          label: actLabel(context.l10n, message.act),
          icon: _actIcon(message.act),
          onPressed: () => _run(context, message, host),
        ),
      ),
    ],
  );
}

/// The message about the phone that came in, or '' when [m] is about
/// something else.
String _cameInText(BuildContext context, ShopMessage m) => switch (m.match) {
  final x? => cameInMessage(
    context.l10n,
    enquiry: x.enquiry,
    device: x.device,
    shop: shopNameOf(context),
  ),
  null => '',
};

/// Today's profit (or loss) on black, like Home's sales box.
class _ProfitCard extends StatelessWidget {
  const _ProfitCard({required this.message, required this.host});

  final ShopMessage message;
  final BuildContext host;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final m = message;
    final loss = m.need == Need.lossToday;
    final mostly = mostlyLine(l10n, m);
    return Material(
      key: Key('assistant-msg-${m.key}'),
      color: GreenWhite.night,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('assistant-act-${m.key}'),
        onTap: () => _run(context, m, host),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loss ? l10n.asstLossLabel : l10n.asstProfitLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: GreenWhite.onNightMuted,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      // A loss is kept as the amount down, so it reads
                      // "₹500" under "Down today so far".
                      rupees(m.amount),
                      key: const Key('assistant-profit'),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: loss
                            ? const Color(0xFFFF8A80)
                            : GreenWhite.onNight,
                        fontWeight: FontWeight.w800,
                        fontSize: 25,
                      ),
                    ),
                  ),
                  Icon(
                    iconFor(m.need),
                    size: 32,
                    color: loss
                        ? const Color(0xFFFF8A80)
                        : GreenWhite.nightGreen,
                  ),
                ],
              ),
              if (mostly.isNotEmpty) ...[
                const SizedBox(height: 6),
                _sentence(
                  context,
                  mostly,
                  tapKey: 'assistant-tap-${m.key}',
                  link: GreenWhite.nightGreen,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: GreenWhite.onNight,
                    height: 1.35,
                  ),
                  onTap: (mention) =>
                      _openMention(context, mention, host, null),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Runs a message's button: the sheet closes first, then the act runs on
/// the page under it. Each act is the app's own: the repair's hand-over,
/// the customer's Collect, the dialler, or the page where the payment or
/// price is set.
Future<void> _run(BuildContext sheet, ShopMessage m, BuildContext host) async {
  Navigator.of(sheet).pop();
  if (!host.mounted) return;
  switch (m.act) {
    case NextAct.handOver:
      final id = m.what?.id ?? '';
      final order = id.isEmpty ? null : _orderById(host, id);
      if (order != null) {
        await handOverFromAssistant(host, order);
      } else if (m.route.isNotEmpty) {
        openPage(host, m.route);
      }
    case NextAct.collect:
      final owed = m.owed;
      if (owed != null) {
        await collectOldestFirst(host, bills: owed.sales, repairs: owed.orders);
      }
    case NextAct.call:
      await openContactLink(host, callUri(m.who?.phone));
    case NextAct.pay:
    case NextAct.setPrice:
    case NextAct.open:
      if (m.route.isNotEmpty) openPage(host, m.route);
  }
}

ServiceOrder? _orderById(BuildContext context, String id) {
  try {
    for (final o in context.read<ServiceRepository>().orders) {
      if (o.id == id) return o;
    }
  } on ProviderNotFoundException {
    return null;
  }
  return null;
}

/// A name or a record in a sentence: a record opens its page; a person
/// opens inside the sheet.
void _openMention(
  BuildContext sheet,
  Mention mention,
  BuildContext host,
  ValueChanged<Mention>? onPerson,
) {
  if (mention.isPerson && onPerson != null) {
    onPerson(mention);
    return;
  }
  Navigator.of(sheet).pop();
  if (host.mounted) openPage(host, mention.route);
}

/// Whether [m] is about the person [who].
bool _samePerson(Mention? m, Mention who) {
  if (m == null || m.kind != who.kind) return false;
  if (who.key.isNotEmpty && m.key.isNotEmpty) return m.key == who.key;
  return m.label == who.label;
}

String _kindName(AppLocalizations l10n, MentionKind k) => switch (k) {
  MentionKind.customer => l10n.asstKindCustomer,
  MentionKind.seller => l10n.asstKindSeller,
  MentionKind.labour => l10n.asstKindLabour,
  MentionKind.supplier => l10n.asstKindSupplier,
  MentionKind.staff => l10n.asstKindStaff,
  MentionKind.repair || MentionKind.phone || MentionKind.enquiry => '',
};

/// ONE PERSON, INSIDE THE SHEET
///
/// Back to Today at the top, their initial, name and number, what they owe
/// the shop (with Collect) or what the shop owes them (with Pay), Call,
/// WhatsApp and their page as three tiles, and the other messages about
/// them, each with its button.
class _PersonView extends StatelessWidget {
  const _PersonView({
    super.key,
    required this.mention,
    required this.data,
    required this.host,
    required this.onBack,
  });

  final Mention mention;
  final AssistantData data;
  final BuildContext host;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final owed = data.owedBy(mention);
    final owesThem = data.owedTo(mention);
    final phone = mention.phone.trim();
    final kind = _kindName(l10n, mention.kind);
    final label = mention.label.trim();
    final initial = label.isEmpty ? '' : label.characters.first.toUpperCase();
    final phoned =
        mention.kind == MentionKind.customer ||
        mention.kind == MentionKind.seller ||
        mention.kind == MentionKind.labour;
    final others = [
      for (final m in data.messages)
        if (_samePerson(m.who, mention) && m.need != Need.customerOwes) m,
    ];
    final since = owed?.since;
    final days = since == null ? 0 : DateTime.now().difference(since).inDays;

    void closeAll() => Navigator.of(context).pop();

    return _sheetBody(context, const Key('assistant-person'), [
      Row(
        children: [
          TextButton.icon(
            key: const Key('assistant-person-back'),
            onPressed: onBack,
            style: TextButton.styleFrom(
              foregroundColor: GreenWhite.ink,
              minimumSize: const Size(44, 44),
            ),
            icon: const Icon(SolarIconsOutline.altArrowLeft),
            label: Text(l10n.asstTitle),
          ),
          const Spacer(),
          const _CloseButton(),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: GreenWhite.soft,
              shape: BoxShape.circle,
              border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
            ),
            child: initial.isEmpty || RegExp(r'[0-9+]').hasMatch(initial)
                ? const Icon(SolarIconsOutline.user, color: GreenWhite.greenInk)
                : Text(
                    initial,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: GreenWhite.greenInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mention.label,
                  key: const Key('assistant-person-name'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: GreenWhite.ink,
                  ),
                ),
                if (phone.isNotEmpty || kind.isNotEmpty)
                  Text(
                    [
                      if (phone.isNotEmpty) formatPhone(phone),
                      if (kind.isNotEmpty) kind,
                    ].join(' · '),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: GreenWhite.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (owed != null && owed.outstanding > 0)
        _MoneyCard(
          key: const Key('assistant-person-owes'),
          label: l10n.asstOwesYouLabel,
          amount: owed.outstanding,
          note: days >= 1 ? l10n.asstForDays('$days') : '',
          red: true,
          action: _ActButton(
            key: const Key('assistant-person-collect'),
            label: l10n.collect,
            main: true,
            onPressed: () async {
              closeAll();
              if (host.mounted) {
                await collectOldestFirst(
                  host,
                  bills: owed.sales,
                  repairs: owed.orders,
                );
              }
            },
          ),
        )
      else if (owesThem > 0)
        _MoneyCard(
          key: const Key('assistant-person-owed'),
          label: l10n.asstYouOweLabel,
          amount: owesThem,
          red: false,
          action: _ActButton(
            key: const Key('assistant-person-pay'),
            label: l10n.asstPayButton,
            onPressed: () {
              closeAll();
              if (host.mounted) openPage(host, mention.route);
            },
          ),
        )
      else if (mention.kind != MentionKind.staff)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: GreenWhite.surfaceMuted,
            borderRadius: BorderRadius.circular(18),
            border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
          ),
          child: Text(
            l10n.asstNothingOwed,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: GreenWhite.inkMuted,
            ),
          ),
        ),
      const SizedBox(height: 12),
      Row(
        children: [
          if (phoned) ...[
            Expanded(
              child: _Tile(
                key: const Key('assistant-person-call'),
                icon: SolarIconsOutline.phone,
                label: l10n.contactCall,
                onTap: () => openContactLink(context, callUri(phone)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Tile(
                key: const Key('assistant-person-whatsapp'),
                icon: ShopIcons.whatsapp,
                label: l10n.contactWhatsApp,
                color: const Color(0xFF128C4A),
                // A phone they asked for came in: the message says so.
                onTap: () => openContactLink(
                  context,
                  whatsAppUri(
                    phone,
                    others
                        .map((m) => _cameInText(context, m))
                        .firstWhere((t) => t.isNotEmpty, orElse: () => ''),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: _Tile(
              key: const Key('assistant-person-open'),
              icon: SolarIconsOutline.squareArrowRightUp,
              label: l10n.asstTheirPage,
              onTap: () {
                closeAll();
                if (host.mounted) openPage(host, mention.route);
              },
            ),
          ),
        ],
      ),
      if (others.isNotEmpty) ...[
        _GroupTitle(text: l10n.asstOpenThings),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: GreenWhite.line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              for (final (i, m) in others.indexed)
                Container(
                  key: Key('assistant-person-msg-${m.key}'),
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  decoration: BoxDecoration(
                    border: i < others.length - 1
                        ? const Border(
                            bottom: BorderSide(color: GreenWhite.line),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          plainSentence(sentenceOf(l10n, m)),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: GreenWhite.ink,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ActButton(
                        key: Key('assistant-person-act-${m.key}'),
                        label: actLabel(l10n, m.act),
                        main: m.act == NextAct.handOver,
                        onPressed: () => _run(context, m, host),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ]);
  }
}

/// What a person owes the shop, or the shop owes them, with its button.
class _MoneyCard extends StatelessWidget {
  const _MoneyCard({
    super.key,
    required this.label,
    required this.amount,
    required this.red,
    required this.action,
    this.note = '',
  });

  final String label;
  final num amount;
  final bool red;
  final String note;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = red ? GreenWhite.lossInk : GreenWhite.greenInk;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: red
            ? GreenWhite.lossInk.withValues(alpha: 0.07)
            : GreenWhite.soft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: red
              ? GreenWhite.lossInk.withValues(alpha: 0.35)
              : GreenWhite.edge,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(color: ink),
                ),
                Text(
                  rupees(amount),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (note.isNotEmpty)
                  Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: GreenWhite.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          action,
        ],
      ),
    );
  }
}

/// One of the person's square buttons: Call, WhatsApp, their page.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = GreenWhite.greenInk,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: GreenWhite.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: GreenWhite.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 76,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: GreenWhite.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
