import 'package:flutter/widgets.dart';

/// Keeps the tooltips inside [child] from being seen while it [isQuiet]: the
/// mouse that stops on something then is not asking what that does.
class QuietTooltips extends InheritedWidget {
  /// Creates it around [child].
  const QuietTooltips({required this.isQuiet, required super.child, super.key});

  /// Whether none is seen.
  final bool isQuiet;

  /// Whether the tooltips around [context] are not to be seen now.
  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<QuietTooltips>()
            ?.isQuiet ??
        false;
  }

  @override
  bool updateShouldNotify(QuietTooltips oldWidget) {
    return isQuiet != oldWidget.isQuiet;
  }
}
