import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is said in the place of a text that could not be read.
class NoteUnread extends StatelessWidget {
  /// Creates the notice.
  const NoteUnread({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final style = NoteTextStyle(theme);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: style.sideRoom,
        vertical: style.endRoom,
      ),
      child: Text(
        notesReadFailureText,
        style: style.text.copyWith(color: theme.colors.fg3),
      ),
    );
  }
}
