import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/floating/popover_box.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The box of a popover, which comes down as it appears.
class PopoverPanel extends StatelessWidget {
  /// Creates the box around [child].
  const PopoverPanel({
    required this.padding,
    required this.child,
    this.entrance,
    this.boxKey,
    this.keepsFocus = false,
    super.key,
  });

  // From how far above a list comes.
  static const double _usualWay = 4;

  /// What stays between the border and [child].
  final EdgeInsets padding;

  /// What is in the box, which scrolls when it is higher than its room.
  final Widget child;

  /// How it appears; without it, as every list does.
  final PopoverEntrance? entrance;

  /// The key of the box with the border.
  final Key? boxKey;

  /// Whether a press on the box, its border included, leaves the focus where it
  /// was.
  final bool keepsFocus;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final snap = theme.metrics.snap;
    final PopoverEntrance(:time, :way, :scale, :from) =
        entrance ??
        PopoverEntrance(time: theme.motion.popover, way: _usualWay, scale: 1);
    final box = Container(
      key: boxKey,
      padding: EdgeInsets.fromLTRB(
        snap(padding.left),
        snap(padding.top),
        snap(padding.right),
        snap(padding.bottom),
      ),
      decoration: popoverBox(theme),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(primary: false, child: child),
      ),
    );
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: time,
      curve: theme.motion.glide,
      builder: (_, shown, box) => Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, (shown - 1) * way),
          child: Transform.scale(
            scale: scale + (1 - scale) * shown,
            alignment: from,
            child: box,
          ),
        ),
      ),
      child: keepsFocus
          ? Listener(onPointerDown: (_) => _keepFocus(), child: box)
          : box,
    );
  }

  /// A press takes the focus from a control that it is not on, as from any
  /// button. One on the box gives it back.
  static void _keepFocus() {
    final focused = FocusManager.instance.primaryFocus;
    if (focused != null) {
      // After the control lets it go, which is in this same press.
      scheduleMicrotask(focused.requestFocus);
    }
  }
}
