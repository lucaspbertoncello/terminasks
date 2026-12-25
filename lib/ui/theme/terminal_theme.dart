import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Hands the theme to every component below it.
///
/// It is also what a text that says nothing of its style takes. That matters
/// even where no text does: a text in several styles asks the one around it
/// how to divide the space of the line, and without an answer its letters
/// would stand 1 px lower.
class TerminalTheme extends StatelessWidget {
  /// Puts [data] within reach of [child].
  const TerminalTheme({required this.data, required this.child, super.key});

  /// The theme that is handed down.
  final TerminalThemeData data;

  /// What is below it.
  final Widget child;

  /// The theme around [context], which is built again when the theme changes.
  ///
  /// Throws a [FlutterError] when there is none.
  static TerminalThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ThemeScope>();
    if (scope == null) {
      throw FlutterError('There is no TerminalTheme above ${context.widget}.');
    }
    return scope.data;
  }

  @override
  Widget build(BuildContext context) {
    return _ThemeScope(
      data: data,
      child: DefaultTextStyle(
        style: data.typography.body.copyWith(color: data.colors.fg),
        child: child,
      ),
    );
  }
}

class _ThemeScope extends InheritedWidget {
  const _ThemeScope({required this.data, required super.child});

  final TerminalThemeData data;

  @override
  bool updateShouldNotify(_ThemeScope oldWidget) => data != oldWidget.data;
}
