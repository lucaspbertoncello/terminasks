import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/drag/mouse_drag_recognizer.dart';

import '../../../support/pump/pump_themed.dart';

const Offset _start = Offset(100, 100);

/// Shows a room that writes down what the drag tells: `start` and where, each
/// `move`, `drop`, `cancel` and, when it was no drag, `tap`.
Future<List<String>> _pumpRoom(WidgetTester tester) async {
  final told = <String>[];
  final drag = MouseDragRecognizer(
    onStart: (press) => told.add('start $press'),
    onMove: (place) => told.add('move $place'),
    onDrop: () => told.add('drop'),
    onCancel: () => told.add('cancel'),
  );
  addTearDown(drag.dispose);
  await pumpThemed(
    tester,
    Listener(
      onPointerDown: drag.addPointer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => told.add('tap'),
      ),
    ),
  );
  return told;
}

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.stylus]) {
    testWidgets('the ${kind.name} drags after more than 5 px from the press, '
        'and tells where it was pressed and where it is', (tester) async {
      final told = await _pumpRoom(tester);
      final hand = await tester.startGesture(_start, kind: kind);

      await hand.moveTo(_start + const Offset(5, 0));
      expect(told, isEmpty);
      await hand.moveTo(_start + const Offset(6, 0));
      expect(told, ['start $_start', 'move ${_start + const Offset(6, 0)}']);
      await hand.moveTo(_start + const Offset(9, 4));
      expect(told.last, 'move ${_start + const Offset(9, 4)}');
      await hand.up();

      expect(told, hasLength(4));
      expect(told.last, 'drop');
    });
  }

  testWidgets('4 px, back and 4 px again is still a click', (tester) async {
    final told = await _pumpRoom(tester);
    final mouse = await tester.startGesture(
      _start,
      kind: PointerDeviceKind.mouse,
    );

    for (final way in const [Offset(4, 0), Offset.zero, Offset(-4, 0)]) {
      await mouse.moveTo(_start + way);
    }
    await mouse.up();

    expect(told, ['tap']);
  });

  testWidgets('a finger does not drag', (tester) async {
    final told = await _pumpRoom(tester);

    await tester.dragFrom(_start, const Offset(60, 0));

    expect(told, isEmpty);
  });

  testWidgets('the other button of the mouse does not drag', (tester) async {
    final told = await _pumpRoom(tester);

    await tester.dragFrom(
      _start,
      const Offset(60, 0),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );

    expect(told, isEmpty);
  });

  testWidgets('a pointer that the system takes away cancels', (tester) async {
    final told = await _pumpRoom(tester);
    final mouse = await tester.startGesture(
      _start,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(40, 0));

    await mouse.cancel();

    expect(told.last, 'cancel');
    expect(told, isNot(contains('drop')));
  });

  testWidgets('another button in the middle cancels, once', (tester) async {
    final told = await _pumpRoom(tester);
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.down(_start));
    await tester.sendEventToBinding(mouse.move(_start + const Offset(40, 0)));

    await tester.sendEventToBinding(
      mouse.move(
        _start + const Offset(40, 0),
        buttons: kPrimaryButton | kSecondaryButton,
      ),
    );
    await tester.sendEventToBinding(
      mouse.move(_start + const Offset(80, 0), buttons: kPrimaryButton),
    );
    await tester.sendEventToBinding(mouse.up());

    expect(told.last, 'cancel');
    expect(told.where((what) => what == 'cancel'), hasLength(1));
    expect(told, isNot(contains('drop')));
  });
}
