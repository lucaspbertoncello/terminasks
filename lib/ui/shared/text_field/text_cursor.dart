import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What the cursor of an [EditableText] is told to be.
typedef TextCursor = ({double height, Offset offset});

// How much Flutter adds to the height of a cursor on the systems of Apple.
const double _appleExtra = 2;

/// The cursor of a field written in [style], one of the styles of [theme]: as
/// high as the letters, as `TerminalTypography.cursorOf` says, and on whole
/// pixels.
TextCursor textCursor(TextStyle style, TerminalThemeData theme) {
  final TerminalThemeData(:metrics, :typography) = theme;
  final (:top, height: letters) = typography.cursorOf(style);
  final start = metrics.snap(top);
  final height = metrics.snap(top + letters) - start;
  final TextStyle(:fontSize, height: times) = style;
  // One without them was already refused.
  final line = ((fontSize ?? 0) * (times ?? 0)).roundToDouble();
  final isApple = switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };
  return (
    height: isApple ? height - _appleExtra : height,
    // Flutter puts it in the middle of the line, and moves it from there.
    offset: Offset(0, start - (line - height) / 2),
  );
}
