import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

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
import '../../../l10n/l10n.dart';
import '../../screens/sales/collect_dues.dart' show collectOldestFirst;
import '../../screens/service/service_detail_screen.dart'
    show handOverFromAssistant;
import '../../theme/green_white.dart';
import '../contact_buttons.dart';
import '../input_sheet.dart';
import '../page_buttons.dart';
import 'assistant_data.dart';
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

/// TODAY'S MESSAGES
///
/// A greeting and how many things need you, then one card a message, most
/// urgent first: the sentence, with each name and record in it tappable,
/// and its own small button at the card's right end, just under it (the
/// page-button rules, `page_buttons.dart`).
class AssistantSheet extends StatelessWidget {
  const AssistantSheet({super.key, required this.host, this.members = const []});

  final BuildContext host;
  final List<ShopMember> members;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = readAssistant(context, members: members);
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
    final theme = Theme.of(context);
    return InputSheet(
      key: const Key('assistant-sheet'),
      title: Text(l10n.asstTitle),
      closable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${first.isEmpty ? greeting : l10n.greetingNamed(greeting, first)}. '
            '${needsLine(l10n, data.badge)}',
            key: const Key('assistant-hello'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          for (final m in data.messages)
            _MessageCard(
              key: Key('assistant-msg-${m.key}'),
              message: m,
              data: data,
              host: host,
            ),
          const SizedBox(height: 4),
          Text(
            l10n.asstMoveHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: GreenWhite.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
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

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    super.key,
    required this.message,
    required this.data,
    required this.host,
  });

  final ShopMessage message;
  final AssistantData data;
  final BuildContext host;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = message;
    final parts = sentenceOf(
      l10n,
      m,
      monthName: (d) => MaterialLocalizations.of(context).formatMonthYear(d),
    );
    final alert = m.need == Need.couldNotRead || m.need == Need.lateRepair ||
        m.need == Need.lateRepairs || m.need == Need.lossToday;
    final base = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: GreenWhite.ink,
      height: 1.35,
    );
    final link = base?.copyWith(
      color: GreenWhite.greenInk,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: GreenWhite.greenInk.withValues(alpha: 0.4),
    );
    final sentence = Text.rich(
      TextSpan(
        style: base,
        children: [
          for (final p in parts)
            switch (p) {
              Words(:final text) => TextSpan(text: text),
              Tap(:final mention) => WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Semantics(
                  button: true,
                  child: InkWell(
                    key: Key('assistant-tap-${m.key}-${mention.kind.name}'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => _openMention(context, mention, data, host),
                    child: Text(mention.label, style: link),
                  ),
                ),
              ),
            },
        ],
      ),
    );
    final act = m.need == Need.couldNotRead
        ? null
        : BoxAction(
            key: Key('assistant-act-${m.key}'),
            label: actLabel(l10n, m.act),
            icon: _actIcon(m.act),
            onPressed: () => _run(context, m, host),
          );
    return UnderBox(
      after: 12,
      action: act,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: GreenWhite.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GreenWhite.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: alert
                    ? GreenWhite.lossInk.withValues(alpha: 0.08)
                    : GreenWhite.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconFor(m.need),
                size: 20,
                color: alert ? GreenWhite.lossInk : GreenWhite.greenInk,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: sentence),
          ],
        ),
      ),
    );
  }
}

IconData _actIcon(NextAct act) => switch (act) {
  NextAct.handOver => SolarIconsOutline.handShake,
  NextAct.collect => SolarIconsOutline.walletMoney,
  NextAct.pay => SolarIconsOutline.handMoney,
  NextAct.call => SolarIconsOutline.phone,
  NextAct.setPrice => SolarIconsOutline.tagPrice,
  NextAct.open => SolarIconsOutline.altArrowRight,
};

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
/// opens their small sheet.
void _openMention(
  BuildContext sheet,
  Mention mention,
  AssistantData data,
  BuildContext host,
) {
  if (!mention.isPerson) {
    Navigator.of(sheet).pop();
    if (host.mounted) openPage(host, mention.route);
    return;
  }
  showInputSheet<void>(
    context: sheet,
    builder: (_) => PersonSheet(mention: mention, data: data, host: host),
  );
}

/// ONE PERSON, AT A GLANCE
///
/// Their name and number, what they owe the shop (with Collect) or what the
/// shop owes them, Call and WhatsApp, and their page.
class PersonSheet extends StatelessWidget {
  const PersonSheet({
    super.key,
    required this.mention,
    required this.data,
    required this.host,
  });

  final Mention mention;
  final AssistantData data;
  final BuildContext host;

  void _closeAll(BuildContext context) =>
      Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final owed = data.owedBy(mention);
    final owesThem = data.owedTo(mention);
    final phone = mention.phone.trim();
    final lines = <Widget>[
      if (phone.isNotEmpty)
        Text(
          formatPhone(phone),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: GreenWhite.inkMuted,
          ),
        ),
      const SizedBox(height: 12),
      if (owed != null && owed.outstanding > 0)
        UnderBox(
          action: BoxAction(
            key: const Key('assistant-person-collect'),
            label: l10n.collect,
            icon: SolarIconsOutline.walletMoney,
            onPressed: () async {
              _closeAll(context);
              if (host.mounted) {
                await collectOldestFirst(
                  host,
                  bills: owed.sales,
                  repairs: owed.orders,
                );
              }
            },
          ),
          child: _Line(
            key: const Key('assistant-person-owes'),
            text: l10n.asstOwesYou(rupees(owed.outstanding)),
            red: true,
          ),
        )
      else if (owesThem > 0)
        UnderBox(
          child: _Line(
            key: const Key('assistant-person-owed'),
            text: l10n.asstYouOwe(rupees(owesThem)),
            red: false,
          ),
        )
      else if (mention.kind != MentionKind.staff)
        UnderBox(child: _Line(text: l10n.asstNothingOwed, red: false)),
      if (mention.kind != MentionKind.staff &&
          mention.kind != MentionKind.supplier) ...[
        ContactButtons(phone: phone, message: ''),
        const SizedBox(height: ButtonGap.between),
      ],
      WideButton(
        key: const Key('assistant-person-open'),
        label: l10n.asstOpenPage,
        icon: SolarIconsOutline.squareArrowRightUp,
        onPressed: () {
          _closeAll(context);
          if (host.mounted) openPage(host, mention.route);
        },
      ),
    ];
    return InputSheet(
      key: const Key('assistant-person'),
      title: Text(mention.label),
      closable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: lines,
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({super.key, required this.text, required this.red});

  final String text;
  final bool red;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: red ? GreenWhite.lossInk.withValues(alpha: 0.06) : GreenWhite.soft,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: red ? GreenWhite.lossInk : GreenWhite.greenInk,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
