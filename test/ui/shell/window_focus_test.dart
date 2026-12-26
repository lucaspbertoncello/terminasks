import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shell/window_focus.dart';

import '../../support/platform/on_windows.dart';
import '../../support/platform/window_visibility.dart';

/// A window with something [aside] and a [layer], which holds two more. The
/// ones that are not in [shown] are not on the screen.
final class _Scene {
  final FocusScopeNode frame = FocusScopeNode(debugLabel: 'frame');
  final FocusScopeNode layer = FocusScopeNode(debugLabel: 'layer');
  final FocusNode aside = FocusNode(debugLabel: 'aside');
  final FocusNode first = FocusNode(debugLabel: 'first');
  final FocusNode second = FocusNode(debugLabel: 'second');

  late final ValueNotifier<Set<FocusNode>> shown = ValueNotifier({
    aside,
    layer,
    first,
    second,
  });

  /// The names of who got the focus, in order.
  final List<String?> heard = [];

  static Future<_Scene> pump(WidgetTester tester) async {
    // In a test, the focus only follows the window after it is asked to.
    FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
    final scene = _Scene();
    final windowFocus = WindowFocus()..start();
    void hear() {
      scene.heard.add(FocusManager.instance.primaryFocus?.debugLabel);
    }

    FocusManager.instance.addListener(hear);
    addTearDown(() {
      FocusManager.instance.removeListener(hear);
      windowFocus.dispose();
      for (final node in [
        scene.aside,
        scene.first,
        scene.second,
        scene.layer,
        scene.frame,
      ]) {
        node.dispose();
      }
      scene.shown.dispose();
    });
    await tester.pumpWidget(
      ValueListenableBuilder(
        valueListenable: scene.shown,
        builder: (_, shown, _) => FocusScope(
          node: scene.frame,
          child: Column(
            children: [
              if (shown.contains(scene.aside)) _leaf(scene.aside),
              if (shown.contains(scene.layer))
                FocusScope(
                  node: scene.layer,
                  child: Column(
                    children: [
                      if (shown.contains(scene.first)) _leaf(scene.first),
                      if (shown.contains(scene.second)) _leaf(scene.second),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return scene;
  }

  /// Gives the focus to each of [nodes], one after the other.
  Future<void> visit(WidgetTester tester, List<FocusNode> nodes) async {
    for (final node in nodes) {
      node.requestFocus();
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);
    }
  }

  /// Takes [node] from the screen in the next frame.
  void take(FocusNode node) => shown.value = {...shown.value}..remove(node);
}

Widget _leaf(FocusNode node) {
  return Focus(
    key: ValueKey(node),
    focusNode: node,
    child: const SizedBox.square(dimension: 10),
  );
}

/// Brings the window back, and expects only [node] to hear of the focus.
Future<void> _expectBackTo(
  WidgetTester tester,
  _Scene scene,
  FocusNode node,
) async {
  scene.heard.clear();
  showWindow(tester);
  await tester.pump();
  await tester.pump();
  expect(scene.heard, [node.debugLabel]);
}

void main() {
  testWidgets('who had the focus and left what is open over the window leaves '
      'it with that, whose keys go on', (tester) async {
    final scene = await _Scene.pump(tester);
    final _Scene(:layer, :aside, :first, :second) = scene;
    await scene.visit(tester, [aside, first, second]);

    await loseWindow(tester);
    scene.take(second);
    await tester.pump();

    await _expectBackTo(tester, scene, layer);
  }, variant: onWindows);

  testWidgets('who left with all that was open over the window leaves the '
      'focus with the frame, each time that the window is back', (
    tester,
  ) async {
    final scene = await _Scene.pump(tester);
    final _Scene(:frame, :layer, :aside, :first) = scene;
    await scene.visit(tester, [aside, first]);

    await loseWindow(tester);
    scene.take(layer);
    await tester.pump();
    await _expectBackTo(tester, scene, frame);

    await loseWindow(tester);
    await _expectBackTo(tester, scene, frame);
  }, variant: onWindows);

  testWidgets('nor does what is still open over the window get the focus of '
      'who left from beside it', (tester) async {
    final scene = await _Scene.pump(tester);
    final _Scene(:frame, :aside, :first) = scene;
    await scene.visit(tester, [first, aside]);

    await loseWindow(tester);
    scene.take(aside);
    await tester.pump();
    await _expectBackTo(tester, scene, frame);

    await loseWindow(tester);
    await _expectBackTo(tester, scene, frame);
  }, variant: onWindows);

  testWidgets('who only leaves in the first frame of a window that was hidden '
      'does not leave the focus with who had it before', (tester) async {
    final scene = await _Scene.pump(tester);
    final _Scene(:first, :second) = scene;
    await scene.visit(tester, [first, second]);

    hideWindow(tester);
    await tester.pump();
    scene.take(second);
    await tester.pump();
    expect(second.parent, isNotNull);
    scene.heard.clear();
    showWindow(tester);
    await tester.pump();
    await tester.pump();

    expect(scene.heard, ['second', 'layer']);
  }, variant: onWindows);

  testWidgets('who may not have the focus any more is as who left, and so is '
      'what is around it', (tester) async {
    final scene = await _Scene.pump(tester);
    final _Scene(:frame, :layer, :first, :second) = scene;
    await scene.visit(tester, [first, second]);

    await loseWindow(tester);
    second.canRequestFocus = false;
    await tester.pump();
    await _expectBackTo(tester, scene, layer);

    await loseWindow(tester);
    layer.canRequestFocus = false;
    await tester.pump();
    await _expectBackTo(tester, scene, frame);
  }, variant: onWindows);
}
