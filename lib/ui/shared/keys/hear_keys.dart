import 'package:flutter/widgets.dart';

/// Hears the keys of what is inside, which has the focus, before who is around
/// it. It takes no focus and says nothing to the screen reader.
class HearKeys extends StatelessWidget {
  /// Creates the listener around [child].
  const HearKeys({required this.onKey, required this.child, super.key});

  /// Answers each key, and whether it goes on to who is around.
  final KeyEventResult Function(KeyEvent event) onKey;

  /// What the keys are heard from.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => onKey(event),
      child: child,
    );
  }
}
