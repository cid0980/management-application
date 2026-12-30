import '../widgets/person_photo.dart';
import '../../domain/shops/permissions.dart';
import '../screens/shops/staff_screen.dart' show roleLabel;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../screens/ratings/reward_wallets.dart';

import '../../app/auth_state.dart';
import '../../app/nav.dart';
import '../../data/attendance/attendance_repository.dart';
import '../../data/attendance/salary_repository.dart';
import '../../data/rating_repository.dart';
import '../../data/sales_repository.dart';
import '../../data/service_repository.dart';
import '../../domain/attendance/salary.dart' show rulesForPerson;
import '../../domain/common/initials.dart';
import '../../domain/common/money.dart';
import '../../domain/dashboard/my_day.dart';
import '../../domain/ratings/rating_rewards.dart';
import '../../domain/shops/membership.dart';
import '../../l10n/l10n.dart';
import '../screens/attendance/attendance_screens.dart';
import '../theme/forest.dart';
import '../theme/green_white.dart';

/// THE MY DAY CARD AT THE TOP OF MORE (owner, 2026-12-22)
///
/// One card, read top to bottom: who you are, then where your day stands,
/// then what it has come to.
///
/// - **Everybody:** the photo letter, name, shop and role. Tapping that part
///   opens the profile page.
/// - **Staff:** the punch row (the same punch as Home's card) with "You're
///   in since 10:04" and how late, then today's repairs done, phones sold,
///   their rating and, once they have earned some, the rating reward still
///   to collect, as a row of small figures.
/// - **The owner:** who is in now ("2 of 3 in") with each person's letter,
///   green when in. Tapping it opens Attendance. No money here: Home has it.
class MyDayCard extends StatelessWidget {
  const MyDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final user = auth.user;
    final l10n = context.l10n;
    final attendance = attendanceOf(context);
    final header = InkWell(
      key: const Key('my-day-open-profile'),
      onTap: user == null ? null : () => openPage(context, kProfilePath),
      child: Semantics(
        button: true,
        label: l10n.myDayOpenProfile,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
          child: Row(
            children: [
              PersonPhoto(
                photo: user?.photo ?? '',
                size: 48,
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: GreenWhite.green,
                  foregroundColor: GreenWhite.onGreen,
                  child: Text(
                    user?.initials ?? '?',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.label ?? l10n.signedOut,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.onNight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (auth.shopName != null) auth.shopName!,
                        // In the shop's language, not "admin" (#43).
                        if (user != null) roleLabel(context, user.shopRole),
                      ].where((p) => p.isNotEmpty).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: GreenWhite.onNightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                SolarIconsOutline.altArrowRight,
                size: 20,
                color: GreenWhite.onNightMuted,
              ),
            ],
          ),
        ),
      ),
    );
    // Who is signed in, in black, with who is in under it for the owner;
    // staff's punch and figures are a white card below (look M1, 30 Dec 2026).
    const line = Divider(height: 1, thickness: 1, color: GreenWhite.line);
    final staffDay = user != null && !auth.can(Perm.attendanceAll);
    return Column(
      key: const Key('my-day-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: GreenWhite.night,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              if (user != null &&
                  auth.can(Perm.attendanceAll) &&
                  attendance != null) ...[
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: GreenWhite.nightLine,
                ),
                _WhoIsIn(repo: attendance, myUid: user.uid),
              ],
            ],
          ),
        ),
        if (staffDay) ...[
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (attendance != null) ...[
                  const PunchCard(inline: true),
                  line,
                ],
                _StaffFigures(uid: user.uid),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

T? _maybe<T>(BuildContext context) {
  try {
    return Provider.of<T>(context);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Today's repairs done, phones sold and the rating, side by side.
class _StaffFigures extends StatefulWidget {
  const _StaffFigures({required this.uid});

  final String uid;

  @override
  State<_StaffFigures> createState() => _StaffFiguresState();
}

class _StaffFiguresState extends State<_StaffFigures> {
  @override
  void initState() {
    super.initState();
    // Ratings are read when somebody first asks for them.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final ratings = context.read<RatingRepository>();
        ratings.load();
        // Only their own payouts: what is left to collect.
        ratings.loadMyPayouts(widget.uid);
      } on ProviderNotFoundException {
        // No ratings in this build: the figure shows a dash.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final orders = _maybe<ServiceRepository>(context)?.orders ?? const [];
    final sales = _maybe<SalesRepository>(context)?.sales ?? const [];
    final ratings = _maybe<RatingRepository>(context)?.ratings ?? const [];
    final rating = ratingOf(ratings, orders, widget.uid, sales: sales);
    // Rating rewards still to collect: earned less paid, as on the Staff
    // page. Shown only once their payouts are read, and only when they
    // have earned something.
    final ratingStore = _maybe<RatingRepository>(context);
    final rewards = RewardData.of(context);
    final wallet =
        ratingStore == null || !ratingStore.payoutsRead || rewards == null
        ? null
        : walletFor('uid:${widget.uid}', rewards.wallets);
    final cells = <Widget>[
      _Figure(
        key: const Key('my-day-repairs'),
        value: '${repairsDoneToday(orders, widget.uid, now: now)}',
        label: l10n.myDayRepairsDone,
      ),
      _Figure(
        key: const Key('my-day-phones'),
        value: '${phonesSoldToday(sales, widget.uid, now: now)}',
        label: l10n.myDayPhonesSold,
      ),
      _Figure(
        key: const Key('my-day-rating'),
        value: rating.average == null
            ? '–'
            : rating.average!.toStringAsFixed(1),
        star: rating.average != null,
        label: l10n.myDayRating,
      ),
      if (wallet != null && wallet.earned > 0)
        InkWell(
          onTap: () => openPage(context, '/my-wallet'),
          child: _Figure(
            key: const Key('my-day-reward'),
            value: rupees(wallet.due),
            label: l10n.myDayToCollect,
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (i, c) in cells.indexed) ...[
              if (i > 0)
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: GreenWhite.line,
                ),
              Expanded(child: c),
            ],
          ],
        ),
      ),
    );
  }
}

/// One figure: the number large, what it is small under it.
class _Figure extends StatelessWidget {
  const _Figure({
    super.key,
    required this.value,
    required this.label,
    this.star = false,
  });

  final String value;
  final String label;

  /// A gold star after the number, for the rating.
  final bool star;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Forest.ink900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (star) ...[
                const SizedBox(width: 3),
                const Icon(SolarIconsBold.star, size: 16, color: Forest.amber),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 11, color: GreenWhite.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// The owner's row: how many are in, each person's letter, to Attendance.
class _WhoIsIn extends StatelessWidget {
  const _WhoIsIn({required this.repo, required this.myUid});

  final AttendanceRepository repo;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Each person's own hours, as on Attendance: somebody the app punched
    // out at closing is out (flow review 42).
    SalaryRepository? salary;
    try {
      salary = context.watch<SalaryRepository>();
    } on ProviderNotFoundException {
      salary = null;
    }
    return ShopMembers(
      builder: (members) {
        final others = [
          for (final m in members)
            if (m.uid != myUid) m,
        ];
        final byUid = {for (final m in others) m.uid: m};
        final split = whoIsIn(
          others.map((m) => m.uid),
          repo.punches,
          now: DateTime.now(),
          rulesOf: (uid) => rulesForPerson(repo.rules, salary?.rates[uid]),
        );
        final ordered = [
          for (final u in split.inNow) (byUid[u]!, true),
          for (final u in split.out) (byUid[u]!, false),
        ];
        return InkWell(
          key: const Key('my-day-who-is-in'),
          onTap: () => openPage(context, '/attendance'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                // One sentence from the punches: "2 of 3 are in now".
                Expanded(
                  child: Text(
                    others.isEmpty
                        ? l10n.myDayNoStaff
                        : split.inNow.isEmpty
                        ? l10n.myDayNobodyIn
                        : split.out.isEmpty
                        ? l10n.myDayAllIn(others.length)
                        : l10n.myDayInCount(split.inNow.length, others.length),
                    key: const Key('my-day-in-count'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: GreenWhite.onNight,
                    ),
                  ),
                ),
                if (ordered.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _Faces(people: ordered),
                ],
                const SizedBox(width: 8),
                const Icon(
                  SolarIconsOutline.altArrowRight,
                  size: 20,
                  color: GreenWhite.onNightMuted,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Each person's letter in a small circle, overlapping: green when in,
/// grey when not. Five at most, then "+2".
class _Faces extends StatelessWidget {
  const _Faces({required this.people});

  final List<(ShopMember, bool)> people;

  static const double _size = 32;
  static const double _step = 22;
  static const int _most = 5;

  @override
  Widget build(BuildContext context) {
    final shown = people.take(_most).toList();
    final more = people.length - shown.length;
    final count = shown.length + (more > 0 ? 1 : 0);
    Widget dot({
      required String text,
      required Color bg,
      required Color ink,
      String photo = '',
      Key? key,
    }) => Container(
      key: key,
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: GreenWhite.night, width: 2),
      ),
      child: PersonPhoto(
        photo: photo,
        size: _size - 4,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
      ),
    );
    return SizedBox(
      width: _size + _step * (count - 1),
      height: _size,
      child: Stack(
        children: [
          // Drawn last-first so the first face sits on top.
          for (var i = count - 1; i >= 0; i--)
            Positioned(
              left: _step * i,
              child: i < shown.length
                  ? dot(
                      key: Key(
                        'my-day-face-${shown[i].$1.uid}-'
                        '${shown[i].$2 ? 'in' : 'out'}',
                      ),
                      text: initialsOf(shown[i].$1.label),
                      photo: shown[i].$1.photo,
                      bg: shown[i].$2
                          ? GreenWhite.green
                          : GreenWhite.nightRaised,
                      ink: shown[i].$2
                          ? GreenWhite.onGreen
                          : GreenWhite.inkMuted,
                    )
                  : dot(
                      text: '+$more',
                      bg: GreenWhite.soft,
                      ink: GreenWhite.greenInk,
                    ),
            ),
        ],
      ),
    );
  }
}
