import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';

/// What has to be seen whole for [focus], which came inside, or null to scroll
/// nothing. The [path] is where the focus is and what is around it, from the
/// inside out, and [isByKey] says whether the last input was a key.
typedef RevealedPlace = BuildContext? Function(
  FocusNode focus,
  List<BuildContext> path, {
  required bool isByKey,
});

/// Scrolls, at once, until what takes the focus inside of [child] is seen
/// whole: on its own, Flutter scrolls only in the way of the Tab.
///
/// The root has the focus while the window does not, and then gives it back:
/// that scrolls nothing, and what is seen stays where the person left it.
class RevealFocused extends StatefulWidget {
  /// Creates it around [child], which [placeOf] knows.
  const RevealFocused({
    required this.placeOf,
    required this.child,
    this.isLent,
    this.margin = EdgeInsets.zero,
    super.key,
  });

  /// Says what of the focus has to be seen.
  final RevealedPlace placeOf;

  /// What is inside, with what scrolls it.
  final Widget child;

  /// Whether the focus is away only for a while, and comes back to who had it:
  /// nothing is done, and nothing is remembered.
  final bool Function()? isLent;

  /// What must be in sight around it.
  final EdgeInsets margin;

  @override
  State<RevealFocused> createState() => _RevealFocusedState();
}

class _RevealFocusedState extends State<RevealFocused> {
  // Who had the focus last, here or not.
  FocusNode? _last;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_showFocused);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_showFocused);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _showFocused() {
    final FocusManager(:primaryFocus, :rootScope, :highlightMode) =
        FocusManager.instance;
    if (primaryFocus == rootScope ||
        primaryFocus == _last ||
        (widget.isLent?.call() ?? false)) {
      return;
    }
    _last = primaryFocus;
    final path = _pathTo(primaryFocus?.context);
    if (primaryFocus == null || path == null) {
      return;
    }
    final isByKey = highlightMode == FocusHighlightMode.traditional;
    final place = widget.placeOf(primaryFocus, path, isByKey: isByKey);
    if (place != null) {
      unawaited(
        scrollToShow(place, duration: Duration.zero, margin: widget.margin),
      );
    }
  }

  /// [focused] and what is around it, up to here; null when it is not inside.
  List<BuildContext>? _pathTo(BuildContext? focused) {
    if (focused == null) {
      return null;
    }
    final path = [focused];
    var isHere = false;
    focused.visitAncestorElements((above) {
      isHere = above == context;
      if (!isHere) {
        path.add(above);
      }
      return !isHere;
    });
    return isHere ? path : null;
  }
}
