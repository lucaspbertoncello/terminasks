import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/dialog/delete_zone.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The bottom of the form: a line, the delete zone at the left and the two
/// buttons at the right.
class FormFoot extends StatelessWidget {
  /// Creates the bottom of the form of a new task or of one that exists.
  const FormFoot({
    required this.isNew,
    required this.onClose,
    required this.onSave,
    required this.onDelete,
    super.key,
  });

  static const double _top = 12;
  static const double _bottom = 14;
  static const double _gap = 8;

  /// Whether the task does not exist yet, so there is nothing to delete.
  final bool isNew;

  /// What `cancelar` does.
  final VoidCallback onClose;

  /// What the button that saves does.
  final VoidCallback onSave;

  /// Deletes the task, once the question was answered.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final side = metrics.snap(2 * metrics.bodyCharacter);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: metrics.hairline,
          child: ColoredBox(color: colors.line),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            side,
            metrics.snap(_top),
            side,
            metrics.snap(_bottom),
          ),
          child: Row(
            children: [
              Expanded(
                child: isNew
                    ? const SizedBox.shrink()
                    : DeleteZone(onDelete: onDelete),
              ),
              TerminalButton(
                key: const ValueKey('cancel'),
                label: 'cancelar',
                onPressed: onClose,
              ),
              SizedBox(width: metrics.snap(_gap)),
              TerminalButton(
                key: const ValueKey('submit'),
                label: isNew ? 'criar tarefa' : 'salvar',
                kind: TerminalButtonKind.primary,
                onPressed: onSave,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
