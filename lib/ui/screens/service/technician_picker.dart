import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/settings_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/settings/shop_settings.dart' show OptionKind;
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
///
/// For a repair, the shop's outside labour people come after the staff
/// ("Outside: Raju") when [onOutsidePicked] is given: a job done outside has
/// the outside person as the one on it. "+ New" adds an outside person.
class TechnicianPicker extends StatefulWidget {
  const TechnicianPicker({
    super.key,
    required this.uid,
    required this.name,
    required this.onPicked,
    this.outsideBy = '',
    this.onOutsidePicked,
  });

  final String uid;
  final String name;
  final void Function(String uid, String name) onPicked;

  /// The outside labour person on the job ('' for none).
  final String outsideBy;

  /// Given only where outside labour can do the job (a repair). Called with
  /// the outside person's name, or '' when "Nobody" takes them off.
  final ValueChanged<String>? onOutsidePicked;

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
    // Read here, in build: the outside people come from the shop's lists.
    final settings = _settings();
    final stream = _members;
    if (stream == null) return _row(_fallback(), settings);
    return StreamBuilder<List<ShopMember>>(
      stream: stream,
      builder: (_, snap) => _row(
        snap.data == null || snap.data!.isEmpty ? _fallback() : snap.data!,
        settings,
      ),
    );
  }

  static const _nobody = '';
  static const _typed = '\u0000typed';
  static const _outside = '\u0000out:';

  SettingsRepository? _settings() {
    try {
      return context.watch<SettingsRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The shop's outside labour people, the one on the job first if the list
  /// no longer has them. Empty when outside labour is not offered.
  List<String> _outsideNames(SettingsRepository? settings) {
    if (widget.onOutsidePicked == null) return const [];
    final names = settings?.settings.list(OptionKind.outsideLabour).sorted ??
        const <String>[];
    final on = widget.outsideBy.trim();
    return [if (on.isNotEmpty && !names.contains(on)) on, ...names];
  }

  Widget _row(List<ShopMember> members, SettingsRepository? settings) {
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
    final outsideNames = _outsideNames(settings);
    final outsideOn = widget.onOutsidePicked != null &&
        !linked &&
        !typed &&
        widget.outsideBy.trim().isNotEmpty;
    final values = [
      _nobody,
      for (final m in members) m.uid,
      if (typed) _typed,
      for (final n in outsideNames) '$_outside$n',
    ];
    final onOutside = widget.onOutsidePicked;
    return ChoiceRow<String>(
      // Staff and outside people grow with the shop: a find box over the
      // row once it is long.
      findBox: true,
      findKey: const Key('technician-find'),
      values: values,
      selected: linked
          ? widget.uid
          : typed
          ? _typed
          : outsideOn
          ? '$_outside${widget.outsideBy.trim()}'
          : _nobody,
      keyOf: (v) => Key(
        v == _nobody
            ? 'technician-none'
            : v == _typed
            ? 'technician-typed'
            : v.startsWith(_outside)
            ? 'technician-outside-${v.substring(_outside.length)}'
            : 'technician-$v',
      ),
      labelOf: (v) => v == _nobody
          ? l10n.technicianNobody
          : v == _typed
          ? l10n.technicianNotLinked(widget.name.trim())
          : v.startsWith(_outside)
          ? l10n.technicianOutside(v.substring(_outside.length))
          : v == _auth?.user?.uid
          ? l10n.technicianMe(byUid[v]!.label)
          : byUid[v]!.label,
      // "+ New" (at the front of the row) adds an outside labour person and
      // puts them on the job; staff come from the staff page.
      onAdd: onOutside == null
          ? null
          : (name) async {
              final n = name.trim();
              if (n.isEmpty) return;
              await settings?.addOption(OptionKind.outsideLabour, n);
              widget.onPicked('', '');
              onOutside(n);
            },
      addKey: onOutside == null ? null : const Key('add-outside-person'),
      onPicked: (v) {
        if (v == _typed) return;
        if (v.startsWith(_outside)) {
          // The outside person is the one on the job: nobody from the shop.
          widget.onPicked('', '');
          onOutside?.call(v.substring(_outside.length));
        } else if (v == _nobody) {
          widget.onPicked('', '');
          // "Nobody" over an outside person takes them off the job too.
          if (outsideOn) onOutside?.call('');
        } else {
          widget.onPicked(v, byUid[v]!.label);
        }
      },
    );
  }
}
