import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The box of a text field of one line.
class LineFieldBox extends StatelessWidget {
  /// Creates the box around [child], the field of [focusNode], in the form. It
  /// is written in [TerminalTypography.field].
  const LineFieldBox({required this.focusNode, required this.child, super.key})
    : _height = _formHeight;

  /// Creates the box of a panel, lower. It is written in
  /// [TerminalTypography.body], with the letters in the middle, or in
  /// [TerminalTypography.field] where they were measured a row lower.
  const LineFieldBox.panel({
    required this.focusNode,
    required this.child,
    super.key,
  }) : _height = panelHeight;

  /// How high the box of a panel is.
  static const double panelHeight = 34;

  static const double _formHeight = 36;

  /// The focus of the field, which the box shows.
  final FocusNode focusNode;

  /// The field.
  final Widget child;

  final double _height;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final inset = metrics.insetIn(_height, size: TerminalTypography.bodyLine);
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
            padding: EdgeInsets.symmetric(vertical: inset),
            child: child,
          ),
        ),
      ),
    );
  }
}
