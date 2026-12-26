import 'package:flutter/gestures.dart';

/// Hears the presses on the links of a note that is being written, before the
/// field does. A press that it takes changes nothing in the text, wherever it
/// ends, and asks for something only when it is let go over the same link.
class FieldLinkRecognizer extends OneSequenceGestureRecognizer {
  /// Creates the recognizer, which takes nothing until who has it says what is
  /// a press on a link.
  FieldLinkRecognizer({super.debugOwner})
    : super(
        allowedButtonsFilter: (buttons) =>
            buttons == kPrimaryButton || buttons == kSecondaryButton,
      );

  /// The number of the link that a press is for; null when it is for the text.
  int? Function(PointerDownEvent press)? linkOf;

  /// The number of the link at a point of the window, or null.
  int? Function(Offset at)? linkAt;

  /// Hears the link that was clicked.
  void Function(int link)? onOpen;

  /// Hears the link that was clicked with the right button, and where.
  void Function(int link, Offset at)? onMenu;

  ({int link, int buttons})? _pressed;

  @override
  String get debugDescription => 'link of a field';

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _pressed == null &&
      super.isPointerAllowed(event) &&
      linkOf?.call(event) != null;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    if (linkOf?.call(event) case final link?) {
      _pressed = (link: link, buttons: event.buttons);
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void handleEvent(PointerEvent event) {
    final pressed = _pressed;
    if (event is PointerUpEvent &&
        pressed != null &&
        linkAt?.call(event.position) == pressed.link) {
      if (pressed.buttons == kSecondaryButton) {
        onMenu?.call(pressed.link, event.position);
      } else {
        onOpen?.call(pressed.link);
      }
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) => _pressed = null;
}
