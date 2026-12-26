import 'package:flutter/widgets.dart';

/// Gives what [builder] draws the focus of a grid: [focusNode], or one of its
/// own.
class WithGridFocus extends StatefulWidget {
  /// Creates it around what [builder] draws.
  const WithGridFocus({required this.builder, this.focusNode, super.key});

  /// The focus of who has one.
  final FocusNode? focusNode;

  /// What is drawn with the focus.
  final Widget Function(FocusNode focusNode) builder;

  @override
  State<WithGridFocus> createState() => _WithGridFocusState();
}

class _WithGridFocusState extends State<WithGridFocus> {
  final FocusNode _own = FocusNode();

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(widget.focusNode ?? _own);
  }
}
