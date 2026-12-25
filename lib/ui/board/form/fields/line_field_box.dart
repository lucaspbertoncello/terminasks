import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The box of a text field of one line of the form.
class LineFieldBox extends StatelessWidget {
  /// Creates the box around [child], the field of [focusNode].
  const LineFieldBox({required this.focusNode, required this.child, super.key});

  static const double _height = 36;

  /// The focus of the field, which the box shows.
  final FocusNode focusNode;

  /// The field.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final room =
        metrics.snap(_height) - metrics.snap(TerminalTypography.bodyLine);
    final inset = metrics.snap(room / 2) - metrics.hairline;
    // A browser has the letters of its input one pixel below the middle.
    final lower = metrics.hairline;
    return FieldTapArea(
      focusNode: focusNode,
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (_, _) => FieldBox(
          isFocused: focusNode.hasFocus,
          height: _height,
          radius: TerminalCorners.control,
          borderColor: colors.line2,
          padding: EdgeInsets.symmetric(
            horizontal: metrics.snap(metrics.bodyCharacter),
          ),
          child: Padding(
            padding: EdgeInsets.only(top: inset + lower, bottom: inset - lower),
            child: child,
          ),
        ),
      ),
    );
  }
}
