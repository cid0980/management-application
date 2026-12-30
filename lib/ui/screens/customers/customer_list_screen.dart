import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../data/customer_repository.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/empty_state.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/customers/customer.dart';
import 'customer_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/loading.dart';
import '../../shell/shell_plus_scope.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/page_top.dart';
import '../../shell/plus_room.dart';
import '../../../domain/common/contact_links.dart';

/// EVERYONE THE SHOP HAS SERVED
///
/// Searchable by name or number, because the person at the counter is found
/// one way or the other and never both. The search runs over the stored digits
/// too, so `98765 43210` typed with spaces still lands.
class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  String _query = SearchMemory.read('customers');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<CustomerRepository>();

    if (repo.error != null) {
      return UnderPageTop(
        child: ErrorState(
          title: context.l10n.customerBookFailed,
          detail: repo.error!,
          onRetry: repo.load,
        ),
      );
    }

    // While searching: best match first, most recently dealt with after. The
    // whole book is A to Z, a heading for each letter (owner, 30 Dec 2026).
    final searching = _query.trim().isNotEmpty;
    final found = searching
        ? suggestCustomers(repo.customers, _query, limit: 500)
        : const <Customer>[];
    // A letter, or a customer.
    final items = <Object>[
      if (searching)
        ...found
      else
        for (final (letter, people) in customersByLetter(repo.customers)) ...[
          letter,
          ...people,
        ],
    ];

    // Every second circle is green, headings not counted.
    final greens = {
      for (final (i, c) in items.whereType<Customer>().indexed)
        if (i.isOdd) c.id,
    };

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageTop(
              key: const Key('customers-total'),
              // A search never changes it.
              line: repo.customers.isEmpty
                  ? ''
                  : context.l10n.customersCountLine('${repo.customers.length}'),
            ),
          ),
          PinnedHeaderSliver(
            child: NavySearchBlock(
              fieldKey: const Key('customer-search'),
              memoryKey: 'customers',
              hint: context.l10n.searchNameOrNumber,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (repo.loading && repo.customers.isEmpty)
            SliverFillRemaining(
              child: LoadingWords(first: context.l10n.loadingCustomers),
            )
          else if (items.isEmpty)
            SliverFillRemaining(child: _NoMatch(query: _query))
          else
            SliverPadding(
              padding: PlusRoom.under(
                context,
                const EdgeInsets.fromLTRB(16, 0, 16, 96),
              ),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  if (item is! Customer) {
                    final letter = item as String;
                    return Padding(
                      key: Key('customers-letter-$letter'),
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        letter.isEmpty ? context.l10n.customersNoName : letter,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.greenInk,
                        ),
                      ),
                    );
                  }
                  return rise(
                    DecoratedBox(
                      decoration: kRowLine,
                      child: SwipeToContact(
                        id: item.id,
                        // A flat row: a round corner would cut its line.
                        radius: 0,
                        phone: item.phone,
                        message: () => context.l10n.waHello(
                          item.name,
                          shopNameOf(context),
                        ),
                        child: _CustomerRow(
                          customer: item,
                          green: greens.contains(item.id),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      // In the frame the + above the bar is this page's Add (ShellPlusScope).
      floatingActionButton: ShellPlusScope.covers(context)
          ? null
          : FloatingActionButton.extended(
              key: const Key('customers-new'),
              heroTag: 'customer-new',
              onPressed: () => openCustomerSheet(context),
              icon: const Icon(SolarIconsOutline.userPlus),
              label: Text(context.l10n.add),
            ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.customer, required this.green});

  final bool green;

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final name = customer.name.trim();
    return Material(
      color: GreenWhite.surface,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        minTileHeight: 62,
        horizontalTitleGap: 12,
        onTap: () => context.go('/customers/${customer.id}'),
        // No name: a person, not the first digit of their number.
        leading: LetterDot(
          name,
          green: green,
          letters: name.isEmpty ? null : customer.initials,
          icon: name.isEmpty ? SolarIconsOutline.user : null,
        ),
        // A walk-in who gave only a number is shown by that number rather than
        // as a blank row.
        title: Text(
          name.isEmpty ? formatPhone(customer.phone) : customer.name,
          style: kRowName,
        ),
        subtitle: Text(
          name.isEmpty ? context.l10n.noNameGiven : formatPhone(customer.phone),
          style: kRowSmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Store credit the customer can still spend.
            if (customer.walletBalance > 0) ...[
              const Icon(
                SolarIconsOutline.wallet,
                size: 16,
                color: GreenWhite.greenInk,
              ),
              const SizedBox(width: 4),
              Text(
                rupees(customer.walletBalance),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GreenWhite.greenInk,
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 18,
              color: GreenWhite.inkMuted,
            ),
            // It slides only when there is a number to ring.
            if (callUri(customer.phone) != null) ...[
              const SizedBox(width: 8),
              const SwipeGrip(),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final looksLikeANumber = isDiallablePhone(query);
    return EmptyState(
      icon: query.isEmpty
          ? SolarIconsOutline.usersGroupRounded
          : SolarIconsOutline.magnifier,
      title: query.isEmpty
          ? context.l10n.nobodyInBookYet
          : context.l10n.noMatchFor(query),
      // A full number searched with no hit is almost always someone standing
      // at the counter. Offer to add them with it filled in, rather than
      // making them read it out again.
      action: looksLikeANumber
          ? FilledButton.icon(
              onPressed: () => openCustomerSheet(context, phone: query),
              icon: const Icon(SolarIconsOutline.userPlus),
              label: Text(context.l10n.addNamed(formatPhone(query))),
            )
          : null,
    );
  }
}
