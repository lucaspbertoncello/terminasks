import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/notes_message.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the list says when nothing was written yet.
class NotesEmpty extends StatelessWidget {
  /// Creates the words.
  const NotesEmpty({super.key});

  static const String _start = 'nenhuma nota ainda.\ncrie a primeira com ';
  static const String _button = '+ nota';
  static const String _end = '.';

  @override
  Widget build(BuildContext context) {
    final color = TerminalTheme.of(context).colors.fg2;
    return NotesMessage([
      const TextSpan(text: _start),
      TextSpan(
        text: _button,
        style: TextStyle(fontWeight: FontWeight.w600, color: color),
      ),
      const TextSpan(text: _end),
    ]);
  }
}
