import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'input_sheet.dart';
import 'small_form.dart';

import '../../l10n/l10n.dart';
import '../../l10n/value_labels.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';

/// THE UNLOCK PATTERN
///
/// Ported from the French Mobiles Flutter port (`ui/widgets/pattern_lock.dart`)
/// into this app's colours, languages and stored format.
///
/// Drawn the way the customer's phone draws it — a 3 × 3 grid of joined dots —
/// because the person at the counter is copying it off the phone in front of
/// them. Typing "1-2-3-6-9" asked them to turn a shape into numbers in their
/// head, which is exactly where it went wrong.
///
/// The value is what this app has always stored for a pattern: the dots
/// numbered 1–9 left to right, top to bottom, joined with dashes — `1-2-3-6-9`
/// — so old orders, the job card and the technician all read it the same way.
class PatternLock extends StatefulWidget {
  const PatternLock({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 240,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final double size;

  /// `1-2-3-6-9` -> dot indices 0, 1, 2, 5, 8. Anything unreadable is dropped
  /// rather than guessed at.
  static List<int> parse(String value) => [
    for (final part in value.split(RegExp(r'[-,\s]+')))
      if (int.tryParse(part) case final n? when n >= 1 && n <= 9) n - 1,
  ];

  static String format(List<int> dots) => dots.map((i) => i + 1).join('-');

  @override
  State<PatternLock> createState() => _PatternLockState();
}

class _PatternLockState extends State<PatternLock> {
  late final List<int> _dots = PatternLock.parse(widget.value);
  Offset? _finger;

  /// Undo was just tapped: the next stroke goes on from the last dot, where
  /// any other stroke starts a new pattern.
  bool _goOn = false;

  Offset _centre(int index, double cell) =>
      Offset(cell * (index % 3 + 0.5), cell * (index ~/ 3 + 0.5));

  void _hit(Offset at, double cell) {
    for (var i = 0; i < 9; i++) {
      if (!_dots.contains(i) &&
          (at - _centre(i, cell)).distance < cell * 0.34) {
        setState(() => _dots.add(i));
        widget.onChanged(PatternLock.format(_dots));
        return;
      }
    }
  }

  void _clear() {
    setState(() {
      _dots.clear();
      _goOn = false;
    });
    widget.onChanged('');
  }

  /// Takes back only the last dot, as Undo on the signature page does.
  void _undo() {
    setState(() {
      _dots.removeLast();
      _goOn = _dots.isNotEmpty;
    });
    widget.onChanged(PatternLock.format(_dots));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final cell = widget.size / 3;
    return Column(
      children: [
        Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          // Claims the finger at once, so drawing never scrolls the form.
          child: RawGestureDetector(
            key: const Key('pattern-lock'),
            gestures: {
              _GridPan: GestureRecognizerFactoryWithHandlers<_GridPan>(
                _GridPan.new,
                (r) {
                  r.onDown = (d) {
                    // A new stroke starts a new pattern, except after Undo.
                    if (_dots.isNotEmpty && !_goOn) _clear();
                    _goOn = false;
                    _hit(d.localPosition, cell);
                  };
                  r.onUpdate = (d) {
                    setState(() => _finger = d.localPosition);
                    _hit(d.localPosition, cell);
                  };
                  r.onEnd = (_) => setState(() => _finger = null);
                },
              ),
            },
            child: CustomPaint(
              painter: _Painter(
                dots: _dots,
                finger: _finger,
                cell: cell,
                line: theme.colorScheme.primary,
                idle: context.look.stepOff,
                ring: context.look.greenWhite
                    ? context.look.ink
                    : AppTheme.lime,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Its room is kept from the start: when the first dot made this line
        // appear, the sheet grew and the pad jumped away under the finger
        // (owner, 2026-12-29).
        SizedBox(
          height: 32,
          child: Center(
            child: _dots.isEmpty
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.patternDraw,
                      style: theme.textTheme.titleSmall,
                    ),
                  )
                // The dots in the order drawn, as the job card prints them.
                : SingleChildScrollView(
                    key: const Key('pattern-order'),
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.patternOrder,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        for (final d in _dots) ...[
                          const SizedBox(width: 6),
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: context.look.greenWhite
                                ? context.look.ink
                                : theme.colorScheme.primary,
                            child: Text(
                              '${d + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        // Both always there, grey until there is something to take back.
        Row(
          children: [
            Expanded(
              child: _PadButton(
                key: const Key('pattern-undo'),
                icon: SolarIconsOutline.undoLeftRound,
                label: l10n.signatureUndo,
                onPressed: _dots.isEmpty ? null : _undo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PadButton(
                key: const Key('pattern-clear'),
                icon: SolarIconsOutline.refresh,
                label: l10n.patternClear,
                onPressed: _dots.isEmpty ? null : _clear,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Undo and Draw again under the pad.
class _PadButton extends StatelessWidget {
  const _PadButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      foregroundColor: context.look.ink,
    ),
    onPressed: onPressed,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
    ),
  );
}

class _GridPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _Painter extends CustomPainter {
  _Painter({
    required this.dots,
    required this.finger,
    required this.cell,
    required this.line,
    required this.idle,
    required this.ring,
  });

  final List<int> dots;
  final Offset? finger;
  final double cell;
  final Color line;
  final Color idle;

  /// Round the first dot.
  final Color ring;

  Offset _c(int i) => Offset(cell * (i % 3 + 0.5), cell * (i ~/ 3 + 0.5));

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    if (dots.length > 1) {
      final path = Path()..moveTo(_c(dots.first).dx, _c(dots.first).dy);
      for (final i in dots.skip(1)) {
        path.lineTo(_c(i).dx, _c(i).dy);
      }
      canvas.drawPath(path, stroke);
    }
    if (finger != null && dots.isNotEmpty) {
      canvas.drawLine(_c(dots.last), finger!, stroke);
    }
    for (var i = 0; i < 9; i++) {
      final on = dots.contains(i);
      canvas.drawCircle(_c(i), on ? 16 : 10, Paint()..color = on ? line : idle);
      // Where the customer starts: ringed in lime (the design).
      if (on && dots.first == i) {
        canvas.drawCircle(
          _c(i),
          22,
          Paint()
            ..color = ring
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      if (on) {
        // The order it was drawn in, so a start point is never ambiguous.
        final text = TextPainter(
          text: TextSpan(
            text: '${dots.indexOf(i) + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(canvas, _c(i) - Offset(text.width / 2, text.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}

/// A pattern drawn, not entered: the nine dots, the lines between them in
/// order, the first dot ringed — what the repair page shows the technician.
class PatternView extends StatelessWidget {
  const PatternView({super.key, required this.value, this.size = 120});

  final String value;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _PatternViewPainter(PatternLock.parse(value), context.look),
    ),
  );
}

class _PatternViewPainter extends CustomPainter {
  _PatternViewPainter(this.dots, this.look);

  final List<int> dots;
  final FormLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 3;
    Offset at(int i) => Offset(cell * (i % 3 + 0.5), cell * (i ~/ 3 + 0.5));
    final line = Paint()
      ..color = look.brand
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var k = 1; k < dots.length; k++) {
      canvas.drawLine(at(dots[k - 1]), at(dots[k]), line);
    }
    for (var i = 0; i < 9; i++) {
      final used = dots.contains(i);
      canvas.drawCircle(
        at(i),
        used ? 7 : 5,
        Paint()..color = used ? look.brand : look.stepOff,
      );
    }
    if (dots.isNotEmpty) {
      canvas.drawCircle(
        at(dots.first),
        12,
        Paint()
          ..color = look.greenWhite ? look.ink : AppTheme.lime
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_PatternViewPainter old) => old.dots.join() != dots.join();
}

/// THE PATTERN IN A FORM: one white line, the picture small at its left, the
/// order under its name, Edit at its end; a tap opens the pad. The same line
/// in every form that asks for a pattern (owner, 2026-12-29).
class PatternLine extends StatelessWidget {
  const PatternLine({
    super.key,
    required this.value,
    required this.onTap,
    this.error,
  });

  /// Empty: nothing drawn yet, and the line offers to draw it.
  final String value;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) => SmallFormLine(
    title: shopValue(context, 'Pattern'),
    error: error,
    leading: value.isEmpty ? null : PatternView(value: value, size: 52),
    value: value.isEmpty
        ? context.l10n.patternDrawButton
        : PatternLock.parse(value).map((d) => d + 1).join(' · '),
    action: value.isEmpty ? context.l10n.add : context.l10n.edit,
    onTap: onTap,
  );
}

/// The pad in a sheet of its own: draw, Clear, Done. Done needs at least 4
/// dots (a real Android pattern). Null when closed without Done.
Future<String?> drawPatternSheet(BuildContext context, {String initial = ''}) =>
    showInputSheet<String>(
      context: context,
      builder: (_) => _PatternSheet(initial: initial),
    );

class _PatternSheet extends StatefulWidget {
  const _PatternSheet({required this.initial});
  final String initial;

  @override
  State<_PatternSheet> createState() => _PatternSheetState();
}

class _PatternSheetState extends State<_PatternSheet> {
  late String _value = widget.initial;
  String? _error;

  int get _count => PatternLock.parse(_value).length;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.patternTitle),
      help: '${l10n.patternSheetSub}.\n\n${l10n.patternSheetHint}',
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The pad says "Draw the pattern with a finger" under itself; once
          // is enough (report 2 #29).
          Center(
            child: PatternLock(
              size: 276,
              value: _value,
              onChanged: (v) => setState(() {
                _value = v;
                _error = null;
              }),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('pattern-done'),
          onPressed: () {
            if (_count < 4) {
              setState(() => _error = l10n.patternFourDots);
              return;
            }
            Navigator.of(context).pop(_value);
          },
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
