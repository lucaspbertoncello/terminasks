import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/text_areas/text_with_areas.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What an empty note says while it is read. The click on it is heard by who has
/// it, and the screen reader has a button.
class NoteHint extends StatelessWidget {
  /// Creates the hint, drawn in [style].
  const NoteHint({required this.style, required this.onEdit, super.key});

  static const String _text =
      'vazia. clique aqui ou aperte enter para escrever.';

  /// How the note is drawn.
  final NoteTextStyle style;

  /// Goes to the writing.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: _text,
      onTap: onEdit,
      child: ExcludeSemantics(
        child: TextWithAreas(
          TextSpan(
            text: _text,
            style: style.text.copyWith(
              color: TerminalTheme.of(context).colors.fg3,
            ),
          ),
          strut: style.strut,
          sides: style.sideRoom,
          areas: const [],
        ),
      ),
    );
  }
}
