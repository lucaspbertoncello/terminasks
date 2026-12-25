import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/folder_icon.dart';
import 'package:terminasks/ui/notes/list/folder_name_field.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line of a folder whose name is being written: the drawing and the field.
class FolderNameRow extends StatelessWidget {
  /// Creates the row, with [name] in the field.
  const FolderNameRow({required this.name, required this.actions, super.key});

  static const double _start = 26;
  static const double _gap = 10;
  static const double _end = 6;

  /// What the field starts with; empty for a new folder.
  final String name;

  /// What the field asks for.
  final NotesListActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return NotesRowFrame(
      builder: (_, {required isLit, required isHovered}) => SizedBox(
        height: metrics.snap(NotesRowFrame.height),
        child: Padding(
          padding: EdgeInsets.only(
            left: metrics.snap(_start),
            right: metrics.snap(_end),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NotesMiddle(
                room: NotesRowFrame.height,
                height: TerminalGlyph.iconSide,
                child: FolderIcon(),
              ),
              SizedBox(width: metrics.snap(_gap)),
              Expanded(
                child: NotesMiddle(
                  room: NotesRowFrame.height,
                  height: FolderNameField.height,
                  child: FolderNameField(
                    key: const ValueKey('field'),
                    name: name,
                    onSave: actions.saveFolderName,
                    onCancel: () => actions.ask(null),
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
