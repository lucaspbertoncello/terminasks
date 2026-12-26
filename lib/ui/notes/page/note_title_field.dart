import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/note_name.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/shared/keys/answer_enter_and_escape.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The field of the title of the open note. It has no box: only a line under
/// it, with the mouse over it or with the focus.
class NoteTitleField extends StatefulWidget {
  /// Creates the field with [title] written in it.
  const NoteTitleField({
    required this.title,
    required this.onChanged,
    required this.onWrite,
    required this.onRead,
    super.key,
  });

  /// How high it is, with its line.
  static const double height = 30;

  /// What is written at the start. Another one changes nothing: who writes here
  /// is the person.
  final String title;

  /// Hears each change that the person makes.
  final ValueChanged<String> onChanged;

  /// Hears Enter.
  final VoidCallback onWrite;

  /// Hears Escape.
  final VoidCallback onRead;

  @override
  State<NoteTitleField> createState() => _NoteTitleFieldState();
}

class _NoteTitleFieldState extends State<NoteTitleField> {
  static const String _hint = 'título';
  static const String _label = 'Título da nota';

  late final TextEditingController _controller = TextEditingController(
    text: widget.title,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    // Not `onSubmitted`, which takes the focus away from the field.
    return HearKeys(
      onKey: (event) => answerEnterAndEscape(
        event,
        onEnter: widget.onWrite,
        onEscape: widget.onRead,
      ),
      child: NotesFocusSpot(
        place: (spot: NotesSpot.title, id: null),
        builder: (_, focus) => FieldTapArea(
          focusNode: focus,
          child: _Underline(
            key: const ValueKey('title'),
            focusNode: focus,
            child: TerminalTextField(
              controller: _controller,
              focusNode: focus,
              semanticLabel: _label,
              style: theme.typography.title.copyWith(color: theme.colors.fg),
              hint: _hint,
              hintWeight: FontWeight.w400,
              maxLength: maxNoteNameLength,
              onChanged: widget.onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

/// The room of the title, with the line that shows under it.
class _Underline extends StatefulWidget {
  const _Underline({required this.focusNode, required this.child, super.key});

  final FocusNode focusNode;
  final Widget child;

  @override
  State<_Underline> createState() => _UnderlineState();
}

class _UnderlineState extends State<_Underline> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    final inset = metrics.insetIn(
      NoteTitleField.height,
      size: TerminalTypography.bodyLine,
    );
    // The line under it leaves an odd room, and a browser puts what is left of
    // one above the letters: in every font, a pixel below the middle.
    final lower = metrics.hairline;
    // Clear and not absent, so that it fades in and out.
    final atRest = colors.line2.withValues(alpha: _isHovered ? 1 : 0);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: ListenableBuilder(
        listenable: widget.focusNode,
        builder: (_, child) => AnimatedContainer(
          duration: motion.hover,
          curve: motion.soft,
          height: metrics.snap(NoteTitleField.height),
          padding: EdgeInsets.only(top: inset + lower, bottom: inset - lower),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.focusNode.hasFocus ? colors.accent : atRest,
                width: metrics.hairline,
              ),
            ),
          ),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
