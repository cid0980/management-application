import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// THE SHOP'S OWN PICTURES (owner, 2026-12-13)
///
/// Flat drawings in the app's Forest & Lime colours, only where a page had
/// no picture or moving icons of its own: the sign-in page, the
/// cannot-reach page and a finished sale. The owner: "put images where
/// needed only" — the empty pages keep their moving icons. Each is a small
/// vector file in assets/pictures (320 by 240), drawn sharp at any size,
/// made of plain shapes only, so it looks the same on every phone.
///
/// They only decorate: a screen reader skips them, because the words beside
/// each one already say what it shows.
enum Picture {
  /// A shop front: the sign-in page.
  welcome,

  /// A phone with a big tick and confetti: a sale went through (the owner's
  /// favourite of the samples).
  success,

  /// A phone that cannot reach the cloud: no connection.
  offline;

  String get asset => 'assets/pictures/$name.svg';
}

/// One of the shop's [Picture]s, [width] wide (three quarters as tall).
///
/// With [float] it bobs gently up and down a few times and then rests, like
/// the icons on an empty page do, to feel alive without spending battery.
/// It stands still when the phone asks for less motion.
class ShopPicture extends StatefulWidget {
  const ShopPicture(
    this.picture, {
    super.key,
    this.width = 220,
    this.float = true,
  });

  final Picture picture;
  final double width;
  final bool float;

  double get height => width * 0.75;

  @override
  State<ShopPicture> createState() => _ShopPictureState();
}

class _ShopPictureState extends State<ShopPicture>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.float || still) {
      _c.stop();
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.repeat(count: 4);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = SvgPicture.asset(
      widget.picture.asset,
      key: Key('picture-${widget.picture.name}'),
      width: widget.width,
      height: widget.height,
      excludeFromSemantics: true,
      // While the file is read: the same space, empty, so nothing jumps.
      placeholderBuilder: (_) =>
          SizedBox(width: widget.width, height: widget.height),
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -4 * math.sin(_c.value * 2 * math.pi)),
          child: child,
        ),
        child: art,
      ),
    );
  }
}
