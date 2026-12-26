import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/text_field/select_whole_line.dart';

/// Selects all the text of the field in [child] each time Tab brings the focus
/// to it, as a browser does. A field of many lines stays as it is.
///
/// Neither a click nor the code selects it, nor the window that comes back with
/// the focus where it was, also by Alt+Tab.
class SelectOnTab extends StatefulWidget {
  /// Creates it around the field of [focusNode].
  const SelectOnTab({required this.focusNode, required this.child, super.key});

  /// The focus of the field.
  final FocusNode focusNode;

  /// The field.
  final Widget child;

  @override
  State<SelectOnTab> createState() => _SelectOnTabState();
}

class _SelectOnTabState extends State<SelectOnTab> {
  bool _hadFocus = false;

  @override
  void initState() {
    super.initState();
    _hadFocus = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_follow);
  }

  @override
  void didUpdateWidget(SelectOnTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode.removeListener(_follow);
      widget.focusNode.addListener(_follow);
      _hadFocus = widget.focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_follow);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  /// The focus arrives while the key that brought it is still down.
  void _follow() {
    final hasFocus = widget.focusNode.hasFocus;
    final hasCome = hasFocus && !_hadFocus;
    _hadFocus = hasFocus;
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    if (hasCome &&
        pressed.contains(LogicalKeyboardKey.tab) &&
        !hasCommandKey(pressed)) {
      selectWholeLine(widget.focusNode);
    }
  }
}
