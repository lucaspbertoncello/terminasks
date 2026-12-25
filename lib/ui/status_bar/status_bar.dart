import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/clock_text.dart';
import 'package:terminasks/ui/status_bar/mode_block.dart';
import 'package:terminasks/ui/status_bar/status_message_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/tone/tone_button.dart';

/// The bar at the bottom of the app: the mode, the clock, the messages and the
/// switch of the tone.
class StatusBar extends StatelessWidget {
  /// Creates a bar as wide as the room it is given, which names [mode].
  const StatusBar({required this.mode, super.key});

  /// The mode of the keys.
  final AppMode mode;

  // The line at the top is part of this.
  static const double _height = 34;
  static const double _side = 16;

  // Between the parts, in characters.
  static const double _gap = 1.6;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final height = metrics.snap(_height);
    final room = height - metrics.hairline;
    final side = metrics.snap(_side);
    final gap = SizedBox(width: metrics.snap(_gap * metrics.smallCharacter));
    // What is left above each part, centered in the room under the line.
    final line = EdgeInsets.only(
      top: metrics.snap((room - ModeBlock.height) / 2),
    );
    final button = EdgeInsets.only(
      top: metrics.snap((room - ToneButton.height) / 2),
    );
    // Only the ground crosses to a new tone; the line changes at once.
    return AnimatedContainer(
      key: const ValueKey('statusBar'),
      duration: theme.motion.toneGround,
      curve: theme.motion.soft,
      color: theme.colors.bg1,
      width: double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colors.line, width: metrics.hairline),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, metrics.hairline, side, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: line, child: ModeBlock(mode)),
              gap,
              Padding(padding: line, child: const ClockText()),
              gap,
              Expanded(
                child: Padding(padding: line, child: const StatusMessageText()),
              ),
              gap,
              Padding(padding: button, child: const ToneButton()),
            ],
          ),
        ),
      ),
    );
  }
}
