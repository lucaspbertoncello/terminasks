import 'package:flutter/widgets.dart';

/// Builds again with whether the focus of [focusNode] is to be shown: it is
/// there and the last input was a key.
class KeyboardFocusBuilder extends StatefulWidget {
  /// Watches [focusNode], which another widget holds.
  const KeyboardFocusBuilder({
    required this.focusNode,
    required this.builder,
    this.isWithin = false,
    super.key,
  });

  /// The focus that is watched.
  final FocusNode focusNode;

  /// Draws with what is known of the focus.
  final Widget Function(BuildContext context, {required bool isShown}) builder;

  /// Whether the focus on something inside the node counts too.
  final bool isWithin;

  @override
  State<KeyboardFocusBuilder> createState() => _KeyboardFocusBuilderState();
}

class _KeyboardFocusBuilderState extends State<KeyboardFocusBuilder> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_update);
    FocusManager.instance.addHighlightModeListener(_updateMode);
  }

  @override
  void didUpdateWidget(KeyboardFocusBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode.removeListener(_update);
      widget.focusNode.addListener(_update);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_update);
    FocusManager.instance.removeHighlightModeListener(_updateMode);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = widget.focusNode;
    final isFocused = widget.isWithin ? node.hasFocus : node.hasPrimaryFocus;
    final mode = FocusManager.instance.highlightMode;
    return widget.builder(
      context,
      isShown: isFocused && mode == FocusHighlightMode.traditional,
    );
  }

  void _update() => setState(() {});

  void _updateMode(FocusHighlightMode mode) => _update();
}
