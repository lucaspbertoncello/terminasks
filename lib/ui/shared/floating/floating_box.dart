import 'package:flutter/painting.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of what floats over the app, such as a list or a notice: its ground
/// and its border, with corners of [radius] and the [shadow] it casts, if any.
BoxDecoration floatingBox(
  TerminalThemeData theme, {
  required double radius,
  BoxShadow? shadow,
}) {
  final TerminalThemeData(:colors, :metrics) = theme;
  return BoxDecoration(
    color: colors.bg1,
    border: Border.all(color: colors.line2, width: metrics.hairline),
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [?shadow],
  );
}
