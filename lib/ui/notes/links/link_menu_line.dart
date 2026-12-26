import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/option_line/option_line.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A line of the menu of a link: what it does, and the key that does it.
class LinkMenuLine extends StatelessWidget {
  /// Creates the line called [label], which [letter] also presses.
  const LinkMenuLine({
    required this.label,
    required this.letter,
    required this.focusNode,
    required this.onPressed,
    super.key,
  });

  static const double _height = 32;

  // Between the name and the key, and from the key to the end of the line.
  static const double _gap = 24;
  static const double _end = 6;

  /// What it does.
  final String label;

  /// The name of its key.
  final String letter;

  /// The focus of the line.
  final FocusNode focusNode;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :motion) = TerminalTheme.of(context);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      hasFocusRing: false,
      focusNode: focusNode,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) => OptionLine(
        height: _height,
        isLit:
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused),
        isChosen: false,
        duration: motion.option,
        line: TallSmallText.height,
        end: _end,
        // On its line, and not in the middle of what is left under it.
        child: Align(
          alignment: Alignment.topLeft,
          child: Row(
            children: [
              TallSmallText(
                key: const ValueKey('name'),
                child: Text(label, softWrap: false),
              ),
              const Spacer(),
              SizedBox(width: metrics.snap(_gap)),
              KeyCap(letter, key: const ValueKey('key')),
            ],
          ),
        ),
      ),
    );
  }
}
