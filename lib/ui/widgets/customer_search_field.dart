import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../data/customer_repository.dart';
import '../../domain/customers/customer.dart';
import '../../l10n/l10n.dart';
import 'smart_autocomplete.dart';
import '../theme/label_above_border.dart' show boxIcon;

/// FIND A CUSTOMER BY NAME OR NUMBER — THE SAME BOX ON EVERY FORM
///
/// The look the Buy phone form's seller search has: type, and the matching
/// customers appear as tall rows under the box (name, number); tap one to
/// choose them. Used on the bill and the repair form so a person is found by
/// their name there as well as by their number.
///
/// It only finds. A customer who is not in the book is added by typing their
/// number in the form's own number box, as before; nothing is created here.
/// After a pick the box empties, ready for another search.
class CustomerSearchField extends StatefulWidget {
  const CustomerSearchField({
    super.key,
    required this.fieldKey,
    required this.onPicked,
  });

  /// The key on the text box.
  final Key fieldKey;

  /// The customer tapped.
  final ValueChanged<Customer> onPicked;

  @override
  State<CustomerSearchField> createState() => _CustomerSearchFieldState();
}

class _CustomerSearchFieldState extends State<CustomerSearchField> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<CustomerRepository>();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SmartAutocomplete<Customer>(
      fieldKey: widget.fieldKey,
      controller: _query,
      loading: customers.loading,
      keyboardType: TextInputType.text,
      search: (q) => suggestCustomers(customers.customers, q, limit: 5),
      titleOf: (c) => c.name.isEmpty ? c.phone : c.name,
      subtitleOf: (c) => c.name.isEmpty ? null : c.phone,
      leadingOf: (c) => CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        child: Text(c.initials),
      ),
      optionKey: (c) => Key('customer-${c.id}'),
      onSelected: (c) {
        _query.clear();
        widget.onPicked(c);
      },
      emptyText: l10n.customerSearchNobody,
      decoration: InputDecoration(
        label: Text(l10n.customerSearchLabel),
        hintText: l10n.customerSearchHint,
        prefixIcon: boxIcon(const Icon(SolarIconsOutline.magnifier, size: 20)),
      ),
    );
  }
}
