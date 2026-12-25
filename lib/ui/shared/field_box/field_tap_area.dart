import 'package:flutter/widgets.dart';

/// The whole box of a text field, as part of the field: the mouse writes over
/// all of it, and a press on it does not take the focus away.
class FieldTapArea extends StatelessWidget {
  /// Creates the area around [child] for the field of [focusNode].
  const FieldTapArea({required this.focusNode, required this.child, super.key});

  /// The focus of the field, which a click gives.
  final FocusNode focusNode;

  /// The box of the field.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: focusNode.requestFocus,
          child: child,
        ),
      ),
    );
  }
}
