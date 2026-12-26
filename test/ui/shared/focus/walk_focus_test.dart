import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/focus/walk_focus.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';

import '../../../support/pump/pump_themed.dart';

const double _height = 30;

/// Shows [count] lines in a room for three, and gives the focus to the one that
/// is [first].
Future<List<FocusNode>> _pumpLines(
  WidgetTester tester, {
  int count = 6,
  int first = 0,
}) async {
  final nodes = [for (var i = 0; i < count; i++) FocusNode()];
  for (final node in nodes) {
    addTearDown(node.dispose);
  }
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: 3 * _height,
        child: SingleChildScrollView(
          child: HearKeys(
            onKey: (event) => walkFocus(nodes, event),
            child: Column(
              children: [
                for (final node in nodes)
                  Focus(
                    focusNode: node,
                    child: const SizedBox(width: 100, height: _height),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  nodes[first].requestFocus();
  await tester.pump();
  return nodes;
}

int _focused(List<FocusNode> nodes) {
  return nodes.indexWhere((node) => node.hasPrimaryFocus);
}

/// Where the line with the focus is, from the top of the room.
double _topOfFocused(List<FocusNode> nodes) => nodes[_focused(nodes)].rect.top;

void main() {
  testWidgets('the arrows go to the next one and to the one before, and '
      'around', (tester) async {
    final nodes = await _pumpLines(tester, count: 3);
    final visited = <int>[];

    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      visited.add(_focused(nodes));
    }

    expect(visited, [1, 2, 0, 2, 1]);
  });

  testWidgets('a held arrow goes on', (tester) async {
    final nodes = await _pumpLines(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_focused(nodes), 2);

    // Letting it go moves nothing.
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_focused(nodes), 2);
  });

  testWidgets('the one it gets to is brought whole into sight', (tester) async {
    final nodes = await _pumpLines(tester);

    // The last one, from the first.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_focused(nodes), 5);
    expect(_topOfFocused(nodes), 2 * _height);

    // Up to the first one that is out of sight.
    for (var press = 0; press < 3; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
    }
    expect(_focused(nodes), 2);
    expect(_topOfFocused(nodes), 0);
  });

  testWidgets('any other key goes on, and an arrow too when the focus is in '
      'none of them', (tester) async {
    final nodes = await _pumpLines(tester);
    const down = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.arrowDown,
      logicalKey: LogicalKeyboardKey.arrowDown,
      timeStamp: Duration.zero,
    );
    const enter = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.enter,
      logicalKey: LogicalKeyboardKey.enter,
      timeStamp: Duration.zero,
    );
    expect(walkFocus(nodes, enter), KeyEventResult.ignored);
    expect(walkFocus(nodes.sublist(1), down), KeyEventResult.ignored);

    expect(walkFocus(nodes, down), KeyEventResult.handled);
  });
}
