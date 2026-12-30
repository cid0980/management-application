import '../../../domain/shops/permissions.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/assistant/shop_messages.dart';
import '../../../domain/shops/membership.dart';
import '../../../l10n/l10n.dart';
import '../../theme/green_white.dart';
import 'assistant_data.dart';
import 'assistant_hidden.dart';
import 'assistant_sheet.dart';
import 'assistant_words.dart';
import '../shop_sound.dart';

/// THE ASSISTANT BUTTON
///
/// A round green button that floats over every page with the bottom bar
/// (owner, 2026-12-22: "bottom left? And floating movable?"), with a number
/// on it: how many things need you today. A tap opens today's messages
/// ([AssistantSheet]).
///
/// - **Where it starts:** bottom left, in line with the + (which is bottom
///   right), just above the bar.
/// - **It moves:** drag it anywhere up the page; let go and it goes to the
///   nearer side. Where it was put is kept on this phone.
/// - **It never covers** the bar, the + (on the right it stays above it),
///   a message at the foot of the page ("Saved · Open", it goes up over it)
///   or the keyboard (while typing it is not there at all).
/// - **It speaks up:** when something new needs you (and once when the app
///   opens), the message shows in one line just above it for about 5
///   seconds; a tap on the line opens the sheet (the owner's yes to the new
///   look, 2026-12-23).
class AssistantBubble extends StatefulWidget {
  const AssistantBubble({
    super.key,
    required this.barRoom,
    required this.plusRoom,
    this.messageHeight,
  });

  /// The bar's height, the phone's own buttons included: the button stays
  /// above it.
  final double barRoom;

  /// How much higher than the bar the + reaches, its gap included: on the
  /// right side the button stays above that.
  final double plusRoom;

  /// The height of a message at the foot of the page, 0 with none.
  final ValueListenable<double>? messageHeight;

  /// Off in widget tests that are not about it, so a page's taps land where
  /// they always did (see `test/flutter_test_config.dart`).
  static bool enabled = true;

  /// The line above the button when something new needs you. Off in tests
  /// that are not about it, so nothing appears over a page by itself.
  static bool peek = true;

  /// How long the line stays.
  static const Duration peekFor = Duration(seconds: 5);

  /// As if the app had just been opened: the top message speaks up again.
  @visibleForTesting
  static void resetPeek() => _AssistantBubbleState._spokeAtStart = false;

  static const double size = 56;

  /// Between the button and the screen's edge, and above the bar.
  static const double margin = 16;
  static const double gap = 12;

  /// Below this from the top the page's own title and search sit.
  static const double topRoom = 72;

  @visibleForTesting
  static const String sideKey = 'assistant_bubble_side';
  @visibleForTesting
  static const String upKey = 'assistant_bubble_up';

  @override
  State<AssistantBubble> createState() => _AssistantBubbleState();
}

class _AssistantBubbleState extends State<AssistantBubble> {
  /// Which side it sits on; it starts on the left.
  bool _right = false;

  /// How far above its lowest place it was put.
  double _up = 0;

  /// While a finger moves it: where its top-left corner is.
  Offset? _drag;

  Stream<List<ShopMember>>? _members;
  String? _membersFor;

  /// The line shown above the button now, and which message it is.
  String? _peekText;
  Timer? _peekTimer;

  /// The messages already seen while the app is open, so only a new one
  /// speaks up.
  final Set<String> _seen = {};
  bool _seeded = false;

  /// Once per time the app is opened, the top message speaks up.
  static bool _spokeAtStart = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    AssistantHidden.instance.addListener(_onHidden);
    unawaited(AssistantHidden.instance.load());
  }

  @override
  void dispose() {
    _peekTimer?.cancel();
    AssistantHidden.instance.removeListener(_onHidden);
    super.dispose();
  }

  /// A message was hidden or shown again: the number changes with it.
  void _onHidden() {
    if (mounted) setState(() {});
  }

  /// Whether a new thing needs you since the last look, and if so says it
  /// above the button. Runs after the frame, never in the middle of one.
  void _watchForNew(AssistantData data) {
    final needing = [
      for (final m in data.messages)
        if (m.needsYou && m.need != Need.couldNotRead) m,
    ];
    ShopMessage? say;
    if (!_seeded) {
      _seeded = true;
      _seen.addAll([for (final m in needing) m.key]);
      if (!_spokeAtStart && needing.isNotEmpty) {
        _spokeAtStart = true;
        say = needing.first;
      }
    } else {
      for (final m in needing) {
        if (_seen.add(m.key)) say ??= m;
      }
    }
    if (say == null || !AssistantBubble.peek || _peekText != null) return;
    final l10n = context.l10n;
    final text = plainSentence(sentenceOf(l10n, say));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _peekText = text);
      _peekTimer?.cancel();
      _peekTimer = Timer(AssistantBubble.peekFor, _endPeek);
    });
  }

  void _endPeek() {
    _peekTimer?.cancel();
    _peekTimer = null;
    if (mounted && _peekText != null) setState(() => _peekText = null);
  }

  void _open(List<ShopMember> members) {
    _endPeek();
    openAssistantSheet(context, members: members);
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final right = prefs.getBool(AssistantBubble.sideKey);
      final up = prefs.getDouble(AssistantBubble.upKey);
      if (!mounted) return;
      setState(() {
        _right = right ?? false;
        _up = math.max(0, up ?? 0);
      });
    } catch (_) {
      // Nowhere to keep it (a test): it starts bottom left each time.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AssistantBubble.sideKey, _right);
      await prefs.setDouble(AssistantBubble.upKey, _up);
    } catch (_) {
      // Kept for this session only.
    }
  }

  /// The shop's people, for late arrivals and pay: the owner only.
  Stream<List<ShopMember>>? _membersStream(AuthState? auth) {
    final shopId = auth?.shopId;
    if (auth == null || !auth.can(Perm.homeMoney) || shopId == null) return null;
    if (_membersFor == shopId) return _members;
    ShopRepository? shops;
    try {
      shops = context.read<ShopRepository>();
    } on ProviderNotFoundException {
      shops = null;
    }
    _membersFor = shopId;
    _members = shops?.watchMembers(shopId);
    return _members;
  }

  @override
  Widget build(BuildContext context) {
    if (!AssistantBubble.enabled) return const SizedBox.shrink();
    // Typing: out of the way of the keyboard and the box.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    AuthState? auth;
    try {
      auth = context.watch<AuthState>();
    } on ProviderNotFoundException {
      auth = null;
    }
    if (auth == null || !auth.signedIn || !auth.hasShop) {
      return const SizedBox.shrink();
    }
    final stream = _membersStream(auth);
    if (stream == null) return _placed(const []);
    return StreamBuilder<List<ShopMember>>(
      stream: stream,
      builder: (context, s) => _placed(s.data ?? const []),
    );
  }

  Widget _placed(List<ShopMember> members) {
    // Read here, in build, so the number follows every change to a record.
    final data = readAssistant(context, members: members);
    _watchForNew(data);
    final lift = widget.messageHeight;
    if (lift == null) return _layout(members, data, 0);
    return ValueListenableBuilder<double>(
      valueListenable: lift,
      builder: (context, h, _) => _layout(members, data, h),
    );
  }

  Widget _layout(
    List<ShopMember> members,
    AssistantData data,
    double message,
  ) =>
      LayoutBuilder(
        builder: (context, box) {
          final pad = MediaQuery.paddingOf(context);
          const s = AssistantBubble.size;
          final w = box.maxWidth, h = box.maxHeight;
          final top = pad.top + AssistantBubble.topRoom;
          // Its lowest place on the left: just above the bar (and over a
          // message at the foot of the page). On the right, above the +.
          final lowLeft =
              h - widget.barRoom - AssistantBubble.gap - message - s;
          final lowRight = lowLeft - widget.plusRoom;
          double clampY(double y, {required bool right}) =>
              y.clamp(top, math.max(top, right ? lowRight : lowLeft));
          final left = _right ? w - AssistantBubble.margin - s : AssistantBubble.margin;
          final y = clampY(lowLeft - _up, right: _right);
          final at = _drag ?? Offset(left, y);
          final peek = _peekText;
          return Stack(
            children: [
              // The line above the button: what is new, in one sentence.
              if (peek != null && _drag == null)
                Positioned(
                  left: _right ? null : AssistantBubble.margin,
                  right: _right ? AssistantBubble.margin : null,
                  bottom: h - y + 10,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.min(300, w - 2 * AssistantBubble.margin),
                    ),
                    child: _Peek(
                      text: peek,
                      onTap: () => _open(members),
                      onClose: _endPeek,
                    ),
                  ),
                ),
              AnimatedPositioned(
                duration: _drag == null
                    ? const Duration(milliseconds: 220)
                    : Duration.zero,
                curve: Curves.easeOutCubic,
                left: at.dx,
                top: at.dy,
                width: s,
                height: s,
                child: GestureDetector(
                  key: const Key('assistant-bubble'),
                  onTap: () {
                    ShopBuzz.tap();
                    _open(members);
                  },
                  onPanStart: (_) {
                    _endPeek();
                    setState(() => _drag = Offset(left, y));
                  },
                  onPanUpdate: (d) => setState(() {
                    final p = (_drag ?? Offset(left, y)) + d.delta;
                    _drag = Offset(
                      p.dx.clamp(0, math.max(0, w - s)),
                      p.dy.clamp(top, math.max(top, lowLeft)),
                    );
                  }),
                  onPanEnd: (_) {
                    final p = _drag;
                    if (p == null) return;
                    setState(() {
                      // To the nearer side, kept clear of the + on the right.
                      _right = p.dx + s / 2 > w / 2;
                      _up = math.max(
                        0,
                        lowLeft - clampY(p.dy, right: _right),
                      );
                      _drag = null;
                    });
                    unawaited(_save());
                  },
                  child: _Face(count: data.badge),
                ),
              ),
            ],
          );
        },
      );
}

/// The round button and its number.
class _Face extends StatelessWidget {
  const _Face({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: count > 0 ? l10n.asstBadgeLabel('$count') : l10n.asstButton,
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: GreenWhite.green,
                shape: BoxShape.circle,
                // A white ring, so it stands apart from a green or a busy
                // page under it.
                border: Border.fromBorderSide(
                  BorderSide(color: GreenWhite.surface, width: 3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                SolarIconsOutline.chatRoundDots,
                color: GreenWhite.onGreen,
                size: 28,
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                key: const Key('assistant-badge'),
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: GreenWhite.lossInk,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: GreenWhite.surface, width: 2),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(
                    color: GreenWhite.onGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    // No Material over it: Flutter's yellow lines (R-38).
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The one line above the button: what is new, with a × to put it away.
class _Peek extends StatelessWidget {
  const _Peek({required this.text, required this.onTap, required this.onClose});

  final String text;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const Key('assistant-peek'),
      color: GreenWhite.surface,
      elevation: 6,
      shadowColor: const Color(0x33000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: GreenWhite.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 4, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: GreenWhite.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              IconButton(
                key: const Key('assistant-peek-close'),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                visualDensity: VisualDensity.compact,
                onPressed: onClose,
                icon: const Icon(
                  SolarIconsOutline.closeCircle,
                  size: 18,
                  color: GreenWhite.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
