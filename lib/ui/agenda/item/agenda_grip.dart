import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/tap_inside.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The strip at the foot of a block by which it is stretched. A click on it
/// does nothing.
class AgendaGrip extends StatelessWidget {
  /// Creates the grip of a block of the color [ink].
  const AgendaGrip({required this.ink, required this.isShown, super.key});

  /// How high the strip that takes the mouse is.
  static const double height = 7;

  static const Size _line = Size(16, 2);
  static const double _fromFoot = 2;
  static const double _radius = 1;

  /// The color of the block.
  final Color ink;

  /// Whether the line can be seen: with the mouse, or while the block moves.
  final bool isShown;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :motion, :tints) = TerminalTheme.of(
      context,
    );
    return MouseRegion(
      cursor: SystemMouseCursors.resizeUpDown,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        // Takes the click, which would open the task behind it, however far
        // the mouse slips from here.
        gestures: {TapGestureRecognizer: tapInside(context, (_) {})},
        child: LayoutBuilder(
          builder: (_, constraints) => Stack(
            children: [
              Positioned(
                // On a whole pixel: the middle of an odd width is half of one.
                // In a block that is narrower than the line, it starts before
                // the block, which cuts it.
                left: metrics.snap((constraints.maxWidth - _line.width) / 2),
                bottom: metrics.snap(_fromFoot),
                child: AnimatedOpacity(
                  opacity: isShown ? 1 : 0,
                  duration: motion.gripIn,
                  curve: motion.soft,
                  child: Container(
                    width: metrics.snap(_line.width),
                    height: metrics.snap(_line.height),
                    decoration: BoxDecoration(
                      color: tints.agenda.grip(ink),
                      borderRadius: BorderRadius.circular(_radius),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
