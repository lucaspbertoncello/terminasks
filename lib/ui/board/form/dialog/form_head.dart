import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/dialog/close_cross.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The top of the form: its title and the button that closes it.
class FormHead extends StatelessWidget {
  /// Creates the top of the form of a new task or of one that exists.
  const FormHead({
    required this.isNew,
    required this.isRoutine,
    required this.onClose,
    super.key,
  });

  static const double _vertical = 10;

  /// Whether the task does not exist yet.
  final bool isNew;

  /// Whether the task is of a routine, a `tarefa fixa`.
  final bool isRoutine;

  /// What the cross does.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final vertical = metrics.snap(_vertical);
    final character = metrics.bodyCharacter;
    final style = typography.body.copyWith(
      color: colors.fg,
      fontWeight: FontWeight.w600,
    );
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
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '─ ',
                      style: TextStyle(
                        color: colors.line2,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    TextSpan(
                      text: isNew
                          ? 'nova tarefa'
                          : isRoutine
                          ? 'editar tarefa fixa'
                          : 'editar tarefa',
                    ),
                  ],
                ),
                softWrap: false,
                style: style,
                // The dash may come from another font, which would make the
                // line higher.
                strutStyle: StrutStyle.fromTextStyle(
                  style,
                  forceStrutHeight: true,
                ),
              ),
            ),
          ),
          CloseCross(key: const ValueKey('close'), onPressed: onClose),
        ],
      ),
    );
  }
}
