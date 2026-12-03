import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/shops/membership.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/shop_ui.dart';

/// The person signed in, as the default for any "who" box: the one who is
/// doing the thing is the answer nine times in ten, so the box starts there
/// and changes only if needed. Empty when nobody is signed in (a test pumped
/// bare).
({String uid, String name}) signedInPerson(BuildContext context) {
  try {
    final me = context.read<AuthState>().user;
    return (uid: me?.uid ?? '', name: me?.label ?? '');
  } on ProviderNotFoundException {
    return (uid: '', name: '');
  }
}

/// WHO IS ON THE JOB: A STAFF MEMBER, NOT A TYPED NAME
///
/// One sideways row: Nobody, then the shop's people. Picking one links the
/// job to their account, so their phone gets its reminders and alarms
/// (ReminderScheduler). A name typed before technicians were linked — or a
/// person since removed from the shop — still shows, marked "not linked",
/// until somebody is picked instead.
class TechnicianPicker extends StatefulWidget {
  const TechnicianPicker({
    super.key,
    required this.uid,
    required this.name,
    required this.onPicked,
  });

  final String uid;
  final String name;
  final void Function(String uid, String name) onPicked;

  @override
  State<TechnicianPicker> createState() => _TechnicianPickerState();
}

class _TechnicianPickerState extends State<TechnicianPicker> {
  /// Who is signed in; null when the picker is pumped without it (tests).
  AuthState? get _auth {
    try {
      return context.read<AuthState>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Stream<List<ShopMember>>? _members;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_members != null) return;
    final shopId = _auth?.shopId;
    ShopRepository? shops;
    try {
      shops = context.read<ShopRepository?>();
    } on ProviderNotFoundException {
      shops = null;
    }
    if (shops != null && shopId != null) {
      _members = shops.watchMembers(shopId);
    }
  }

  /// Without the shop's list (offline start, tests): whoever is signed in.
  List<ShopMember> _fallback() {
    final me = _auth?.user;
    if (me == null) return const [];
    return [
      ShopMember(
        uid: me.uid,
        role: me.isAdmin ? ShopRole.admin : ShopRole.staff,
        email: me.email,
        name: me.name,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final stream = _members;
    if (stream == null) return _row(_fallback());
    return StreamBuilder<List<ShopMember>>(
      stream: stream,
      builder: (_, snap) => _row(
        snap.data == null || snap.data!.isEmpty ? _fallback() : snap.data!,
      ),
    );
  }

  static const _nobody = '';
  static const _typed = '\u0000typed';

  Widget _row(List<ShopMember> members) {
    final l10n = context.l10n;
    // The signed-in person's own name wins over a member record that has
    // only an email (#18): "Asen", not "asencid07@gmail.com".
    final me = _auth?.user;
    final byUid = {
      for (final m in members)
        m.uid: m.uid == me?.uid && m.name.trim().isEmpty && me!.name.isNotEmpty
            ? ShopMember(
                uid: m.uid,
                role: m.role,
                email: m.email,
                name: me.name,
              )
            : m,
    };
    final linked = widget.uid.isNotEmpty && byUid.containsKey(widget.uid);
    final typed = !linked && widget.name.trim().isNotEmpty;
    final values = [_nobody, for (final m in members) m.uid, if (typed) _typed];
    return ChoiceRow<String>(
      values: values,
      selected: linked ? widget.uid : (typed ? _typed : _nobody),
      keyOf: (v) => Key(
        v == _nobody
            ? 'technician-none'
            : v == _typed
            ? 'technician-typed'
            : 'technician-$v',
      ),
      labelOf: (v) => v == _nobody
          ? l10n.technicianNobody
          : v == _typed
          ? l10n.technicianNotLinked(widget.name.trim())
          : v == _auth?.user?.uid
          ? l10n.technicianMe(byUid[v]!.label)
          : byUid[v]!.label,
      onPicked: (v) {
        if (v == _typed) return;
        if (v == _nobody) {
          widget.onPicked('', '');
        } else {
          widget.onPicked(v, byUid[v]!.label);
        }
      },
    );
  }
}
