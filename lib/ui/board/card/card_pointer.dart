import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/card/double_click.dart';

/// Draws the card, with whether the mouse is over it. Its buttons and its
/// link, which hear each press before it does, tell of theirs to
/// `onPressButton` and `onPressLink`.
typedef CardBuilder = Widget Function({
  required bool isHovered,
  required ValueChanged<PointerDownEvent> onPressButton,
  required ValueChanged<PointerDownEvent> onPressLink,
});

/// What the mouse and a finger do on a card of the board.
class CardPointer extends StatefulWidget {
  /// Creates the area around what [builder] draws.
  const CardPointer({
    required this.onSelect,
    required this.onTap,
    required this.onEdit,
    required this.onGrab,
    required this.builder,
    super.key,
  });

  /// The mouse pressed on the card, also on its buttons, or a finger tapped it
  /// outside of them. A press on its link is of the link alone.
  final VoidCallback onSelect;

  /// A whole click on the card, or a tap of a finger, outside of its buttons.
  final VoidCallback onTap;

  /// Two clicks on the card, outside of its buttons.
  final VoidCallback onEdit;

  /// The card was pressed outside of its buttons, and may be dragged.
  final ValueChanged<PointerDownEvent>? onGrab;

  /// Draws the card.
  final CardBuilder builder;

  @override
  State<CardPointer> createState() => _CardPointerState();
}

class _CardPointerState extends State<CardPointer> {
  final DoubleClick _clicks = DoubleClick();
  bool _isHovered = false;

  // The last press on the box or on the button, which come before the card.
  int? _buttonPointer;

  // The last press on the link.
  int? _linkPointer;

  @override
  void dispose() {
    _clicks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Listener(
        onPointerDown: _press,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: _tap,
          onTapCancel: _clicks.cancel,
          child: widget.builder(
            isHovered: _isHovered,
            onPressButton: (press) => _buttonPointer = press.pointer,
            onPressLink: (press) => _linkPointer = press.pointer,
          ),
        ),
      ),
    );
  }

  /// Hears every press, also the ones on the buttons and on the link.
  void _press(PointerDownEvent event) {
    // Neither selects the card, nor counts for two clicks, nor takes it.
    if (event.pointer == _linkPointer) {
      return;
    }
    if (event.buttons == kPrimaryButton) {
      _clicks.press(event.position);
    }
    // A finger may be about to scroll: it selects when it taps.
    if (event.kind == PointerDeviceKind.mouse) {
      widget.onSelect();
    }
    if (event.pointer != _buttonPointer) {
      widget.onGrab?.call(event);
    }
  }

  void _tap(TapUpDetails details) {
    if (details.kind != PointerDeviceKind.mouse) {
      widget.onSelect();
    }
    widget.onTap();
    if (_clicks.release()) {
      widget.onEdit();
    }
  }
}
