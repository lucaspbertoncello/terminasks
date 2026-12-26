import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What a text field shows while it is empty; the screen reader does not hear
/// it.
class TextFieldHint extends StatelessWidget {
  /// Creates the hint [text] of the field of [controller].
  const TextFieldHint(
    this.text, {
    required this.style,
    required this.controller,
    required this.isMultiline,
    this.strut,
    super.key,
  });

  /// What is shown.
  final String text;

  /// The style of the field, of which the hint only changes the color.
  final TextStyle style;

  /// The text of the field.
  final TextEditingController controller;

  /// Whether the hint goes on in other lines.
  final bool isMultiline;

  /// The height of each line, when it is not left to the letters in it.
  final StrutStyle? strut;

  @override
  Widget build(BuildContext context) {
    final hint = ExcludeSemantics(
      child: Text(
        text,
        softWrap: isMultiline,
        strutStyle: strut,
        style: style.copyWith(color: TerminalTheme.of(context).colors.fg3),
      ),
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (_, value, _) =>
          value.text.isEmpty ? hint : const SizedBox.shrink(),
    );
  }
}
