import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_field_painter.dart';
import 'package:terminasks/ui/notes/text/note_link_lights.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/notes/text/note_typing.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The text of a note that is being written, as tall as its lines, with the
/// room around it, its hint and what is painted by its letters.
class NoteFieldText extends StatelessWidget {
  /// Creates the text of [controller], reached through [editableKey].
  const NoteFieldText({
    required this.controller,
    required this.focusNode,
    required this.editableKey,
    required this.typing,
    required this.lights,
    required this.onChanged,
    super.key,
  });

  /// The text of the note.
  final NoteTextController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// See [TerminalTextField.editableKey].
  final GlobalKey<EditableTextState> editableKey;

  /// What all that is typed goes through.
  final NoteTyping typing;

  /// How much each link is lit.
  final NoteLinkLights lights;

  /// Called at each change that the person makes in the text.
  final VoidCallback onChanged;

  static const String _name = 'Texto da nota';

  static const String _hint =
      '\$ um tópico\n'
      '- um item\n'
      '[ ] algo a fazer\n'
      '# um comentário\n'
      '[uma palavra](https://link)';

  // What Flutter leaves between the text and the cursor at the end of a line.
  static const double _cursorGap = 1;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final style = NoteTextStyle(theme);
    final corner = Offset(style.sideRoom, style.endRoom);
    NoteFieldPainter painterOf(NoteFieldLayer layer) => NoteFieldPainter(
      theme,
      controller,
      editableKey,
      lights,
      layer: layer,
      corner: corner,
    );
    return CustomPaint(
      painter: painterOf(NoteFieldLayer.underLetters),
      foregroundPainter: painterOf(NoteFieldLayer.overLetters),
      child: TerminalTextField(
        controller: controller,
        focusNode: focusNode,
        editableKey: editableKey,
        semanticLabel: _name,
        style: style.text,
        strut: style.strut,
        hint: _hint,
        isMultiline: true,
        padding: EdgeInsets.symmetric(vertical: style.endRoom).copyWith(
          left: style.sideRoom,
          // The lines break where the ones of the reading do.
          right: style.sideRoom - _cursorGap - theme.metrics.hairline,
        ),
        inputFormatters: [typing],
        // It is of who hears the mouse on the links.
        mouseCursor: MouseCursor.defer,
        onChanged: (_) => onChanged(),
      ),
    );
  }
}
