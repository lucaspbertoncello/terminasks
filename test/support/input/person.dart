import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pump/pump_layers.dart';

/// A person in front of the whole app, with a mouse and the keyboard. The mouse
/// stays where it was left.
final class Person {
  /// Gives the person the mouse of `addMouse`.
  const Person(this.tester, this._mouse);

  /// The test.
  final WidgetTester tester;

  final TestGesture _mouse;

  /// Takes the mouse to the middle of [part], and waits for what it lights up.
  Future<void> pointAt(Finder part) async {
    await _mouse.moveTo(tester.getCenter(part));
    await tester.pumpAndSettle();
  }

  /// Clicks on the middle of [part], and waits for what it does.
  Future<void> click(Finder part, {int buttons = kPrimaryButton}) {
    return clickAt(tester.getCenter(part), buttons: buttons);
  }

  /// Clicks at [place], and waits for what it does.
  Future<void> clickAt(Offset place, {int buttons = kPrimaryButton}) async {
    await _mouse.moveTo(place);
    // The mouse of a test only presses its left button by itself.
    final press = PointerDownEvent(
      pointer: 1,
      kind: PointerDeviceKind.mouse,
      device: 1,
      position: place,
      buttons: buttons,
    );
    await _mouse.downWithCustomEvent(place, press);
    await _mouse.up();
    await settleLayer(tester);
  }

  /// Presses [key], and waits for what it does.
  Future<void> press(LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settleLayer(tester);
  }

  /// Takes the mouse away from everything.
  Future<void> leave() async {
    await _mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
  }
}
