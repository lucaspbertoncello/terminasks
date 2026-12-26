import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of a view: its name to the screen reader, a thin border with round
/// corners that cuts what is inside, and the Tab key going through the
/// `FocusPlace`s of it in their order.
class PaneBox extends StatelessWidget {
  /// Creates the box called [label] around [child].
  const PaneBox({
    required this.boxKey,
    required this.label,
    required this.child,
    super.key,
  });

  /// The key of the box itself.
  final Key boxKey;

  /// What the screen reader calls it.
  final String label;

  /// What is in the box, with its places.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Container(
        key: boxKey,
        decoration: BoxDecoration(
          border: Border.all(color: colors.line2, width: metrics.hairline),
          borderRadius: BorderRadius.circular(TerminalCorners.panel),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            TerminalCorners.panel - metrics.hairline,
          ),
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: child,
          ),
        ),
      ),
    );
  }
}
