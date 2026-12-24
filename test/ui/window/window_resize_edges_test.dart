import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/window/app_window.dart';
import 'package:terminasks/ui/window/window_resize_edges.dart';

import '../../support/fake_app_window.dart';
import '../../support/pressable_subject.dart';

/// Two far points of each strip of 6 px, on a screen of 1920 x 1080.
const Map<WindowEdge, List<Offset>> _strips = {
  WindowEdge.top: [Offset(6.5, 0.5), Offset(1913.5, 5.5)],
  WindowEdge.topLeft: [Offset(0.5, 0.5), Offset(5.5, 5.5)],
  WindowEdge.topRight: [Offset(1914.5, 5.5), Offset(1919.5, 0.5)],
  WindowEdge.left: [Offset(0.5, 6.5), Offset(5.5, 1073.5)],
  WindowEdge.right: [Offset(1914.5, 6.5), Offset(1919.5, 1073.5)],
  WindowEdge.bottom: [Offset(6.5, 1074.5), Offset(1913.5, 1079.5)],
  WindowEdge.bottomLeft: [Offset(0.5, 1079.5), Offset(5.5, 1074.5)],
  WindowEdge.bottomRight: [Offset(1914.5, 1074.5), Offset(1919.5, 1079.5)],
};

/// Just inside the strips, where the app is.
const List<Offset> _inside = [
  Offset(6.5, 6.5),
  Offset(1913.5, 6.5),
  Offset(6.5, 1073.5),
  Offset(1913.5, 1073.5),
];

const Map<WindowEdge, MouseCursor> _cursors = {
  WindowEdge.top: SystemMouseCursors.resizeUp,
  WindowEdge.topLeft: SystemMouseCursors.resizeUpLeft,
  WindowEdge.topRight: SystemMouseCursors.resizeUpRight,
  WindowEdge.left: SystemMouseCursors.resizeLeft,
  WindowEdge.right: SystemMouseCursors.resizeRight,
  WindowEdge.bottom: SystemMouseCursors.resizeDown,
  WindowEdge.bottomLeft: SystemMouseCursors.resizeDownLeft,
  WindowEdge.bottomRight: SystemMouseCursors.resizeDownRight,
};

void main() {
  testWidgets('on Linux the eight edges resize, and nothing else does', (
    tester,
  ) async {
    final window = await pumpInWindow(tester, const WindowResizeEdges());

    for (final MapEntry(key: edge, value: points) in _strips.entries) {
      for (final point in points) {
        expect(await _dragAt(tester, window, point), [
          'startResizing ${edge.name}',
        ], reason: '$point');
      }
    }
    for (final point in _inside) {
      expect(await _dragAt(tester, window, point), isEmpty, reason: '$point');
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('on Windows only the three of the top are ours', (tester) async {
    final window = await pumpInWindow(tester, const WindowResizeEdges());

    final resized = <String>[
      for (final points in _strips.values)
        ...await _dragAt(tester, window, points.first),
    ];

    expect(resized, [
      'startResizing top',
      'startResizing topLeft',
      'startResizing topRight',
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('on the Mac there is none', (tester) async {
    final window = await pumpInWindow(tester, const WindowResizeEdges());

    for (final points in _strips.values) {
      expect(await _dragAt(tester, window, points.first), isEmpty);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a maximized window has none, and they come back', (
    tester,
  ) async {
    final window = await pumpInWindow(tester, const WindowResizeEdges());

    window.isMaximized.value = true;
    await tester.pump();
    for (final points in _strips.values) {
      expect(await _dragAt(tester, window, points.first), isEmpty);
    }

    window.isMaximized.value = false;
    await tester.pump();
    expect(await _dragAt(tester, window, const Offset(960, 3)), [
      'startResizing top',
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('the strips grow to a whole pixel on a screen at 1.25', (
    tester,
  ) async {
    final window = await pumpInWindow(
      tester,
      const WindowResizeEdges(),
      pixelRatio: 1.25,
    );

    // 6 px are 7.5 physical ones there, which become 8: 6.4 px.
    expect(await _dragAt(tester, window, const Offset(768, 6.3)), [
      'startResizing top',
    ]);
    expect(await _dragAt(tester, window, const Offset(768, 6.5)), isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('scrolling over the top with two fingers does nothing', (
    tester,
  ) async {
    final window = await pumpInWindow(tester, const WindowResizeEdges());
    const top = Offset(960, 3);

    final fingers = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );
    await fingers.panZoomStart(top);
    await fingers.panZoomUpdate(top, pan: const Offset(0, 60));
    await fingers.panZoomEnd();

    expect(window.calls, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('each edge shows the cursor of its direction', (tester) async {
    await pumpInWindow(tester, const WindowResizeEdges());
    final mouse = await addMouse(tester);

    for (final MapEntry(key: edge, value: points) in _strips.entries) {
      await mouse.moveTo(points.first);
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        _cursors[edge],
        reason: edge.name,
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('what is under the middle still gets the click', (tester) async {
    var clicks = 0;
    await pumpInWindow(
      tester,
      Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => clicks++,
            ),
          ),
          const Positioned.fill(child: WindowResizeEdges()),
        ],
      ),
    );

    await tester.tapAt(const Offset(960, 540), kind: PointerDeviceKind.mouse);

    expect(clicks, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('the screen reader does not see them', (tester) async {
    await pumpInWindow(tester, const WindowResizeEdges());

    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().actions != 0,
      ),
      findsNothing,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}

/// What [window] is asked when the mouse is dragged from [start].
Future<List<String>> _dragAt(
  WidgetTester tester,
  FakeAppWindow window,
  Offset start,
) async {
  window.calls.clear();
  await tester.dragFrom(
    start,
    const Offset(30, 30),
    kind: PointerDeviceKind.mouse,
  );
  return [...window.calls];
}
