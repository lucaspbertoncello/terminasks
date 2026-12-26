import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/dialog/close_cross.dart';
import 'package:terminasks/ui/shared/title/dashed_title.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The top of the form: its title and the button that closes it.
class FormHead extends StatelessWidget {
  /// Creates the top of the form called [title].
  const FormHead({required this.title, required this.onClose, super.key});

  static const double _vertical = 10;

  /// The name of the form as it is written, in small letters.
  final String title;

  /// What the cross does.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final vertical = metrics.snap(_vertical);
    final character = metrics.bodyCharacter;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.snap(2 * character),
        vertical,
        metrics.snap(character),
        vertical,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // The dialog already has its name.
          ExcludeSemantics(
            child: WholeWidth(
              key: const ValueKey('title'),
              child: DashedTitle(
                title,
                style: typography.body.copyWith(
                  color: colors.fg,
                  fontWeight: FontWeight.w600,
                ),
                keepsLine: true,
              ),
            ),
          ),
          CloseCross(key: const ValueKey('close'), onPressed: onClose),
        ],
      ),
    );
  }
}
