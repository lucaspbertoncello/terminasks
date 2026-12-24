import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Hands the theme to every component below it.
class TerminalTheme extends InheritedWidget {
  /// Puts [data] within reach of [child].
  const TerminalTheme({required this.data, required super.child, super.key});

  /// The theme that is handed down.
  final TerminalThemeData data;

  /// The theme around [context], which is built again when the theme changes.
  ///
  /// Throws a [FlutterError] when there is none.
  static TerminalThemeData of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<TerminalTheme>();
    if (theme == null) {
      throw FlutterError('There is no TerminalTheme above ${context.widget}.');
    }
    return theme.data;
  }

  @override
  bool updateShouldNotify(TerminalTheme oldWidget) => data != oldWidget.data;
}
