import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/title_bar.dart';

/// The dark ground between what is on the screen and a box in the middle of the
/// window.
///
/// It darkens the whole window and closes the box with a click, but lets the
/// mouse through on the bar at the top, which still moves the window.
class DarkGround extends StatelessWidget {
  /// Creates the ground, which is there at once unless it [fades].
  const DarkGround({
    required this.fades,
    required this.isLeaving,
    required this.onPressed,
    this.onGone,
    super.key,
  });

  /// Whether it takes time to appear and to go away.
  final bool fades;

  /// Whether it is on its way out.
  final bool isLeaving;

  /// What a click does.
  final VoidCallback onPressed;

  /// Tells that it is not seen anymore.
  final VoidCallback? onGone;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final scrim = theme.colors.scrim;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: TweenAnimationBuilder(
            tween: Tween<double>(begin: fades ? 0 : 1, end: isLeaving ? 0 : 1),
            duration: isLeaving
                ? theme.motion.backdropOut
                : theme.motion.backdropIn,
            onEnd: isLeaving ? onGone : null,
            builder: (_, light, _) => ColoredBox(
              key: const ValueKey('backdrop'),
              color: scrim.withValues(alpha: scrim.a * light),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: TitleBar.heightOf(theme.metrics),
          right: 0,
          bottom: 0,
          // Not a Pressable: the box has its own way to be closed with the
          // keyboard and with the screen reader.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onPressed,
          ),
        ),
      ],
    );
  }
}
