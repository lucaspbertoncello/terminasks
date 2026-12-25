import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// What the head of the panel says of the saving, in one line that is cut when
/// it does not fit, with the whole of it in the tooltip.
///
/// It only draws: whoever changes the status announces it, once, through
/// `announceProvider`.
class NotesStatusText extends StatelessWidget {
  /// Creates what is said of [status].
  const NotesStatusText(this.status, {super.key});

  /// How the saving goes.
  final NoteSaveStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == NoteSaveStatus.none) {
      return const SizedBox.shrink();
    }
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final colors = theme.colors;
    const line = TerminalTypography.smallLine;
    const height = TerminalTypography.bodyLine;
    return Semantics(
      container: true,
      child: TerminalTooltip(
        text: status.text,
        child: SizedBox(
          height: metrics.snap(height),
          child: Padding(
            padding: EdgeInsets.only(top: metrics.snap((height - line) / 2)),
            // The line keeps its own height, at the top of the room.
            child: Align(
              alignment: Alignment.topLeft,
              widthFactor: 1,
              child: WholeWidth(
                child: Text(
                  status.text,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.small.copyWith(
                    color: status == NoteSaveStatus.failed
                        ? colors.red
                        : colors.fg3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
