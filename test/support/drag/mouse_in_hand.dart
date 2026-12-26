import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// The mouse of a test, or a pen, with its button down and something in it.
base class MouseInHand {
  /// Holds the pointer that [press] gave.
  MouseInHand(this.tester, this._mouse);

  /// Presses the button at [place].
  static Future<TestGesture> press(
    WidgetTester tester,
    Offset place, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) {
    return tester.startGesture(place, kind: kind, pointer: _pointer);
  }

  // Beyond the numbers that the tester gives, one after the other, to the other
  // gestures of a whole run: another pointer may be down meanwhile.
  static const int _pointer = 1 << 20;

  /// The test.
  final WidgetTester tester;

  final TestGesture _mouse;

  Offset _place = Offset.zero;
  bool _isDown = true;

  /// Takes the mouse to [place], with what it has.
  Future<void> bringMouseTo(Offset place) async {
    await slipMouseTo(place);
    await tester.pump();
  }

  /// Takes the mouse to [place] before the next frame.
  Future<void> slipMouseTo(Offset place) {
    _place = place;
    return _mouse.moveTo(place);
  }

  /// The system takes the mouse away.
  Future<void> loseMouse() async {
    await _mouse.cancel();
    _isDown = false;
    await tester.pump();
  }

  /// Presses the right button too.
  Future<void> pressRight() async {
    await _mouse.updateWithCustomEvent(
      PointerMoveEvent(
        pointer: _pointer,
        kind: PointerDeviceKind.mouse,
        position: _place,
        buttons: kPrimaryButton | kSecondaryButton,
      ),
    );
    await tester.pump();
  }

  /// Lets the button go, when it is still down.
  Future<void> release() async {
    if (_isDown) {
      await _mouse.up();
      _isDown = false;
    }
  }
}
