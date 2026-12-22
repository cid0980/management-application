import 'package:flutter/material.dart';

import 'shop_ui.dart' show SearchMemory;

/// A PAGE OPENS WHERE IT WAS LEFT
///
/// The owner, 2026-12-22: scroll Repairs, look at another page, come back,
/// and the list is where it was. The page's own list is given a controller
/// that remembers how far down it is, by the page's address, for as long as
/// the app is open (with the search words, [SearchMemory]).
///
/// Put round every page once, in the router. Nothing in a page changes: a
/// list with no controller of its own takes this one, as it took the route's.
class KeepPlace extends StatefulWidget {
  const KeepPlace({super.key, required this.name, required this.child});

  /// The page's address, with what it was opened on (`?tab=Overdue`), so a
  /// Home tile does not open halfway down.
  final String name;
  final Widget child;

  @override
  State<KeepPlace> createState() => _KeepPlaceState();
}

class _KeepPlaceState extends State<KeepPlace> {
  late final _controller = _PlaceController(() => widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PrimaryScrollController(
    controller: _controller,
    automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
    child: widget.child,
  );
}

class _PlaceController extends ScrollController {
  _PlaceController(this._name) : super(keepScrollOffset: false) {
    addListener(_remember);
  }

  final String Function() _name;

  @override
  double get initialScrollOffset => SearchMemory.placeOf(_name());

  void _remember() {
    if (positions.length != 1) return;
    SearchMemory.keepPlace(_name(), position.pixels);
  }

  @override
  void attach(ScrollPosition position) {
    super.attach(position);
    // The list may be shorter now (a search, a job closed): its end, then.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!positions.contains(position) || !position.hasContentDimensions) {
        return;
      }
      if (position.pixels > position.maxScrollExtent) {
        position.jumpTo(position.maxScrollExtent);
      }
    });
  }
}
