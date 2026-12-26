import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/shared/text_field/text_cursor.dart';
import 'package:terminasks/ui/shared/text_field/text_length_limit.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The text of a `TerminalTextField` and its cursor. What it takes is what is
/// asked of the field, with the same names.
class FieldEditable extends StatelessWidget {
  /// Creates the text of [controller], written in [style].
  const FieldEditable({
    required this.editableKey,
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.isMultiline,
    required this.isObscured,
    required this.inputFormatters,
    required this.scrollController,
    required this.strut,
    required this.mouseCursor,
    required this.maxLength,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  /// Reaches the text on the screen.
  final GlobalKey<EditableTextState> editableKey;

  /// The text and what is selected in it.
  final TextEditingController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// The style of the text, with everything that it inherits.
  final TextStyle style;

  /// Whether the text goes on in other lines.
  final bool isMultiline;

  /// Whether a dot takes the place of each letter.
  final bool isObscured;

  /// What each change goes through, before [maxLength].
  final List<TextInputFormatter> inputFormatters;

  /// How far the text is scrolled.
  final ScrollController? scrollController;

  /// The height of each line, when it is not left to the letters in it.
  final StrutStyle? strut;

  /// The cursor of the mouse over the text.
  final MouseCursor? mouseCursor;

  /// The most letters that can be written; null has no limit.
  final int? maxLength;

  /// Hears each change that the person makes.
  final ValueChanged<String>? onChanged;

  /// Hears Enter in a field of one line.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:colors, :metrics, :tints) = theme;
    final cursor = textCursor(style, theme);
    return EditableText(
      key: editableKey,
      controller: controller,
      focusNode: focusNode,
      scrollController: scrollController,
      // Flutter follows the middle of the cursor, which may be on half a pixel.
      scrollPhysics: isMultiline ? WholePixelPhysics(metrics) : null,
      style: style,
      strutStyle: strut,
      mouseCursor: mouseCursor,
      cursorColor: colors.accent,
      cursorWidth: metrics.hairline,
      cursorHeight: cursor.height,
      cursorOffset: cursor.offset,
      // Only the phones of Apple use it.
      backgroundCursorColor: colors.fg3,
      selectionColor: focusNode.hasFocus ? tints.selection : null,
      selectAllOnFocus: false,
      maxLines: isMultiline ? null : 1,
      obscureText: isObscured,
      obscuringCharacter: '•',
      inputFormatters: [
        ...inputFormatters,
        if (maxLength case final maxLength?) TextLengthLimit(maxLength),
      ],
      // Flutter would add a bar of its own, with another look.
      scrollBehavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false, overscroll: false),
      // The mouse is heard by the gestures around it.
      rendererIgnoresPointer: true,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
