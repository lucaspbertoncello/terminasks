import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Tells the drag of a card from a click on it: it begins when the mouse or a
/// pen, with only the main button down, is more than 5 px from the press.
///
/// A finger and two fingers on a trackpad scroll, and never drag.
class CardDragRecognizer extends PanGestureRecognizer {
  /// Creates it. It tells [onStart] where the press was, [onMove] each place
  /// since, the first one too, and then either [onDrop], when the button is
  /// released, or [onCancel], when anything else ends the drag.
  CardDragRecognizer({
    required ValueChanged<Offset> onStart,
    required ValueChanged<Offset> onMove,
    required VoidCallback onDrop,
    required VoidCallback onCancel,
  }) : super(
         supportedDevices: const {
           PointerDeviceKind.mouse,
           PointerDeviceKind.stylus,
           PointerDeviceKind.invertedStylus,
         },
         allowedButtonsFilter: (buttons) => buttons == kPrimaryButton,
       ) {
    // Otherwise a press with nobody else after it is already a drag.
    onlyAcceptDragOnThreshold = true;
    this.onStart = (_) {
      onStart(_press);
      onMove(_last.position);
    };
    onUpdate = (details) => onMove(details.globalPosition);
    // Flutter also ends here a drag that the system or another button broke.
    onEnd = (_) => _last is PointerUpEvent ? onDrop() : onCancel();
  }

  static const double _slack = 5;

  Offset _press = Offset.zero;
  late PointerEvent _last;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _press = event.position;
    _last = event;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    _last = event;
    super.handleEvent(event);
  }

  /// In a straight line: what Flutter counts is the whole way, and a hand that
  /// trembles in its place would drag.
  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) {
    return (_last.position - _press).distance > _slack;
  }
}
