import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The two-cell switch of the tone: the lit cell crosses to the right in the
/// light.
class ToneSwitch extends StatelessWidget {
  /// Creates the switch as it stands in [tone].
  const ToneSwitch({required this.tone, super.key});

  /// The size of the switch.
  static const Size size = Size(30, 16);

  static const double _cell = 8;

  // From the outer edges of the box to each cell.
  static const double _left = 4;
  static const double _right = 18;
  static const double _top = 4;

  /// The tone whose cell is lit.
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final metrics = theme.metrics;
    final isLight = tone == Tone.light;
    final cell = metrics.snap(_cell);
    final top = metrics.snap(_top);
    final cellRadius = BorderRadius.circular(TerminalCorners.tag);
    return SizedBox(
      key: const ValueKey('toneSwitch'),
      width: metrics.snap(size.width),
      height: metrics.snap(size.height),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bg,
          border: Border.all(color: colors.line2, width: metrics.hairline),
          borderRadius: BorderRadius.circular(TerminalCorners.control),
        ),
        child: Stack(
          children: [
            for (final left in const [_left, _right])
              Positioned(
                left: metrics.snap(left),
                top: top,
                width: cell,
                height: cell,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.line2,
                    borderRadius: cellRadius,
                  ),
                ),
              ),
            AnimatedPositioned(
              duration: theme.motion.toneKnob,
              curve: theme.motion.glide,
              left: metrics.snap(isLight ? _right : _left),
              top: top,
              width: cell,
              height: cell,
              child: AnimatedContainer(
                key: const ValueKey('toneKnob'),
                duration: theme.motion.toneGround,
                curve: theme.motion.soft,
                decoration: BoxDecoration(
                  color: isLight ? colors.accent : colors.fg2,
                  borderRadius: cellRadius,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
