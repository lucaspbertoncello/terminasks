import 'package:flutter/widgets.dart';

/// What the screen reader hears of a control that is pressed: its name, what
/// it is and how it is, and nothing of what is drawn inside [child].
class PressableSemantics extends StatelessWidget {
  /// Creates what is heard of the control around [child].
  const PressableSemantics({
    required this.label,
    required this.onTap,
    required this.child,
    this.isToggled,
    this.isExpanded,
    this.isChosen,
    this.isLink = false,
    super.key,
  });

  /// The only name that is said.
  final String label;

  /// What the control does; null says that it is disabled.
  final VoidCallback? onTap;

  /// Whether what it switches is on; null when it is not a toggle.
  final bool? isToggled;

  /// Whether what it opens is open; null when it opens nothing.
  final bool? isExpanded;

  /// Whether it is the chosen one of a group in which only one is; null when it
  /// is not one of such a group.
  final bool? isChosen;

  /// Whether it is a link, and not a button.
  final bool isLink;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      // Windows reads a button that is also a toggle, or one of a group, as a
      // plain button.
      button: isToggled == null && isChosen == null && !isLink,
      link: isLink,
      toggled: isToggled,
      checked: isChosen,
      inMutuallyExclusiveGroup: isChosen == null ? null : true,
      expanded: isExpanded,
      enabled: onTap != null,
      onTap: onTap,
      child: child,
    );
  }
}
