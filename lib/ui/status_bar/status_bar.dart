import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/clock_text.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/status_bar/mode_block.dart';
import 'package:terminasks/ui/status_bar/status_bar_layout.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/tone/tone_button.dart';

/// The bar at the bottom of the app: the mode, the clock, what there is to say,
/// the keys most used, the button of a new version, that of the notes and the
/// switch of the tone.
class StatusBar extends StatelessWidget {
  /// Creates a bar as wide as the room it is given, which names [mode] and says
  /// [message].
  const StatusBar({
    required this.mode,
    required this.message,
    this.line,
    this.newVersionButton,
    this.notesButton,
    super.key,
  });

  /// The mode of the keys.
  final AppMode mode;

  /// What there is to say, or null when there is nothing.
  final StatusMessage? message;

  /// The command line while it is open, in place of the clock, of [message] and
  /// of the keys.
  final Widget? line;

  /// The button that downloads a new version, before [notesButton], when there
  /// is one to download.
  final Widget? newVersionButton;

  /// The button of the notes, before the switch of the tone, when there is one.
  final Widget? notesButton;

  // The line at the top is part of this.
  static const double _height = 34;
  static const double _side = 16;

  // The widest bar that has no room for the hints.
  static const double _narrow = 980;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final side = metrics.snap(_side);
    // Only the ground crosses to a new tone; the line changes at once.
    return AnimatedContainer(
      key: const ValueKey('statusBar'),
      duration: theme.motion.toneGround,
      curve: theme.motion.soft,
      color: theme.colors.bg1,
      width: double.infinity,
      height: metrics.snap(_height),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colors.line, width: metrics.hairline),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, metrics.hairline, side, 0),
          child: LayoutBuilder(
            builder: (_, room) => CustomMultiChildLayout(
              delegate: StatusBarLayout(
                metrics,
                modeWidth: ModeBlock.widthOf(metrics, mode),
                toneWidth: ToneButton.widthOf(metrics, theme.tone),
              ),
              children: [
                LayoutId(id: StatusBarPart.mode, child: ModeBlock(mode)),
                if (line case final line?)
                  LayoutId(id: StatusBarPart.line, child: line)
                else ...[
                  LayoutId(id: StatusBarPart.clock, child: const ClockText()),
                  LayoutId(
                    id: StatusBarPart.message,
                    child: StatusMessageText(message),
                  ),
                  if (room.maxWidth + 2 * side > _narrow)
                    LayoutId(id: StatusBarPart.hints, child: const KeyHints()),
                ],
                if (newVersionButton case final button?)
                  LayoutId(id: StatusBarPart.newVersion, child: button),
                if (notesButton case final button?)
                  LayoutId(id: StatusBarPart.notes, child: button),
                LayoutId(id: StatusBarPart.tone, child: const ToneButton()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
