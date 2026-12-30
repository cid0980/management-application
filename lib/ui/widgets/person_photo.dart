import 'package:flutter/material.dart';

import '../../domain/shops/account_photo.dart';

/// Somebody's Google picture in a circle. [child], their letters, shows while
/// it loads, without internet, and for anybody with no picture.
class PersonPhoto extends StatelessWidget {
  const PersonPhoto({
    super.key,
    required this.photo,
    required this.size,
    required this.child,
  });

  final String photo;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final address = accountPhoto(photo);
    if (address.isEmpty) return child;
    return ExcludeSemantics(
      child: ClipOval(
        child: Image.network(
          address,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => child,
          frameBuilder: (_, picture, frame, atOnce) =>
              atOnce || frame != null ? picture : child,
        ),
      ),
    );
  }
}
