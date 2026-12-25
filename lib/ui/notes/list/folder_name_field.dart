import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/note_name.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The field of the name of a folder. It is born with the focus and with the
/// name selected; Enter hands it over, and Escape gives it up.
class FolderNameField extends StatefulWidget {
  /// Creates the field with [name] written in it.
  const FolderNameField({
    required this.name,
    required this.focusNode,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  /// How high its box is.
  static const double height = 28;

  /// What is written at the start; empty for a new folder.
  final String name;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Hears Enter, with what is written.
  final ValueChanged<String> onSave;

  /// Hears Escape.
  final VoidCallback onCancel;

  @override
  State<FolderNameField> createState() => _FolderNameFieldState();
}

class _FolderNameFieldState extends State<FolderNameField> {
  static const double _side = 8;
  static const String _hint = 'nome da pasta';
  static const String _label = 'Nome da pasta';

  late final TextEditingController _controller =
      TextEditingController.fromValue(
        TextEditingValue(
          text: widget.name,
          selection: TextSelection(
            baseOffset: 0,
            extentOffset: widget.name.length,
          ),
        ),
      );

  @override
  void initState() {
    super.initState();
    // It is taken as soon as the field is in the tree.
    widget.focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final inset = metrics.insetIn(
      FolderNameField.height,
      size: TerminalTypography.bodyLine,
    );
    // A browser has the letters of its input one pixel below the middle.
    final lower = metrics.hairline;
    // Not `onSubmitted`, which takes the focus away from the field.
    return HearKeys(
      onKey: _hear,
      child: FieldTapArea(
        focusNode: widget.focusNode,
        child: FieldBox(
          // Today's field shows the accent and the ring all along.
          isFocused: true,
          height: FolderNameField.height,
          radius: TerminalCorners.control,
          borderColor: colors.accent,
          padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
          child: Padding(
            padding: EdgeInsets.only(top: inset + lower, bottom: inset - lower),
            child: TerminalTextField(
              controller: _controller,
              focusNode: widget.focusNode,
              semanticLabel: _label,
              style: typography.body.copyWith(color: colors.fg),
              hint: _hint,
              maxLength: maxNoteNameLength,
            ),
          ),
        ),
      ),
    );
  }

  KeyEventResult _hear(KeyEvent event) {
    final isEscape = event.logicalKey == LogicalKeyboardKey.escape;
    if ((!isEnter(event) && !isEscape) || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    // A held key is used and does nothing.
    if (event is KeyDownEvent) {
      isEscape ? widget.onCancel() : widget.onSave(_controller.text);
    }
    return KeyEventResult.handled;
  }
}
