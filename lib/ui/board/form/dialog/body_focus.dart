import 'package:flutter/widgets.dart';

/// Holds the focus that nobody has after a press in the body of the dialog, for
/// the keys to be of the body: a browser scrolls what was pressed last.
///
/// The focus itself, and not a scope, which would keep Tab inside the body.
class BodyFocus extends StatefulWidget {
  /// Creates the focus around [child].
  const BodyFocus({required this.child, super.key});

  /// The body of the dialog.
  final Widget child;

  @override
  State<BodyFocus> createState() => _BodyFocusState();
}

class _BodyFocusState extends State<BodyFocus> {
  final FocusNode _focus = FocusNode(skipTraversal: true);

  // Whether the last press was here.
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    // What had the focus may only let it go after the press: a list that closes
    // does it when the screen is built again.
    FocusManager.instance.addListener(_take);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_take);
    _focus.dispose();
    super.dispose();
  }

  void _take() {
    if (_isPressed && (_focus.enclosingScope?.hasPrimaryFocus ?? false)) {
      _focus.requestFocus();
    }
  }

  void _hearInside() {
    _isPressed = true;
    _take();
  }

  void _hearOutside() {
    _isPressed = false;
    if (_focus.hasPrimaryFocus) {
      _focus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      onTapInside: (_) => _hearInside(),
      onTapOutside: (_) => _hearOutside(),
      child: Focus(
        focusNode: _focus,
        includeSemantics: false,
        child: widget.child,
      ),
    );
  }
}
