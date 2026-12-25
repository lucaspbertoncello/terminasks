import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';

/// The button that goes one week back or forth, written with its glyph.
class WeekArrow extends StatelessWidget {
  /// Creates the button of the week before.
  const WeekArrow.previous({required this.onPressed, super.key})
    : glyph = '«',
      semanticLabel = 'semana anterior';

  /// Creates the button of the week after.
  const WeekArrow.next({required this.onPressed, super.key})
    : glyph = '»',
      semanticLabel = 'próxima semana';

  /// What is written on it.
  final String glyph;

  /// What the screen reader says in place of [glyph].
  final String semanticLabel;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ArrowButton(
      glyph,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
    );
  }
}
