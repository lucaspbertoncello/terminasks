import 'package:flutter/widgets.dart';

/// Lets [child] be seen only in part on the card of a skipped task.
class SkippedFade extends StatelessWidget {
  /// Creates the fade of [child], which is whole unless [isSkipped].
  const SkippedFade({required this.isSkipped, required this.child, super.key});

  static const double _opacity = 0.65;

  /// Whether the task of the card was skipped.
  final bool isSkipped;

  /// What is faded.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // An opacity costs a layer, also when it is of 1.
    return isSkipped ? Opacity(opacity: _opacity, child: child) : child;
  }
}
