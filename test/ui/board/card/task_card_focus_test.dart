import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final place in [
    Offset.zero,
    const Offset(700, 612),
    const Offset(3, -40),
  ]) {
    testWidgets('Tab goes to the card, its box, its button and the next card, '
        'at $place', (tester) async {
      await pumpThemed(
        tester,
        Stack(
          children: [
            Positioned(
              left: place.dx,
              top: place.dy,
              width: 434,
              child: testCard(
                sampleTask(id: 'a').copyWith(description: 'No mercado.'),
              ),
            ),
            // Starts higher than the buttons of the first one.
            Positioned(
              left: place.dx + 450,
              top: place.dy + 5,
              width: 434,
              child: testCard(sampleTask(id: 'b')),
            ),
          ],
        ),
      );

      final reached = <String>[];
      for (var tabs = 0; tabs < 6; tabs++) {
        await pressTab(tester);
        reached.add(_focused());
      }

      expect(reached, [
        for (final id in ['a', 'b']) ...['card:$id', '$id/box', '$id/move'],
      ]);
    });
  }

  testWidgets('reaching the card, its box or its button selects it', (
    tester,
  ) async {
    var selects = 0;
    await pumpCards(tester, [
      testCard(sampleTask(), onSelect: () => selects++),
    ]);

    for (var tabs = 1; tabs <= 3; tabs++) {
      await pressTab(tester);

      expect(selects, tabs);
    }
  });

  testWidgets('leaving the card does not select it', (tester) async {
    var selects = 0;
    await pumpCards(tester, [
      testCard(sampleTask(id: 'a'), onSelect: () => selects++),
      testCard(sampleTask(id: 'b')),
    ]);
    for (var tabs = 0; tabs < 3; tabs++) {
      await pressTab(tester);
    }
    selects = 0;

    await pressTab(tester);

    expect(_focused(), 'card:b');
    expect(selects, 0);
  });

  for (final (name, place, tabs) in [
    ('the card', 'card:b', 3),
    ('its box', 'b/box', 4),
  ]) {
    testWidgets('a card that leaves with the focus on $name gives it to the '
        'window, and selects no other', (tester) async {
      final selected = <String>[];
      final keys = <String?>[];
      Future<void> show(List<String> ids) => pumpCards(tester, [
        FocusScope(
          autofocus: true,
          onKeyEvent: (_, event) {
            if (event is KeyDownEvent) {
              keys.add(event.character);
            }
            return KeyEventResult.ignored;
          },
          child: Column(
            children: [
              for (final id in ids)
                testCard(
                  sampleTask(id: id),
                  key: ValueKey(id),
                  onSelect: () => selected.add(id),
                ),
            ],
          ),
        ),
      ]);
      await show(['a', 'b']);
      await clickOn(tester, cardPart('a', 'title'));
      await tester.pump();
      // By the keyboard: a click on the second card would make Flutter forget
      // that the first one had the focus.
      for (var tab = 0; tab < tabs; tab++) {
        await pressTab(tester);
      }
      expect(_focused(), place);
      selected.clear();

      await show(['a']);
      await tester.pump();

      expect(selected, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
      expect(keys.last, 'c');
    });
  }

  testWidgets('the card draws no ring, and its buttons do', (tester) async {
    await pumpCards(tester, [testCard(sampleTask())]);
    final accent = clayPalette(Tone.dark).accent;
    // Nothing else in this card has the accent.
    Future<bool> hasRing() async {
      final photo = await capturePixels(tester);
      return Iterable<int>.generate(440).any((x) {
        return photo.column(x).take(100).contains(accent);
      });
    }

    await pressTab(tester);
    expect(_focused(), 'card:t1');
    expect(await hasRing(), isFalse);

    await pressTab(tester);
    expect(await hasRing(), isTrue);
  });

  testWidgets('it may take another focus node, and go back to its own', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpCards(tester, [testCard(sampleTask())]);
    await pumpCards(tester, [testCard(sampleTask(), focusNode: node)]);
    node.requestFocus();
    await tester.pump();
    expect(_focused(), 'card:t1');

    await pumpCards(tester, [testCard(sampleTask())]);
    await tester.pump();
    await tester.tapAt(const Offset(900, 600));
    await pressTab(tester);

    expect(_focused(), 'card:t1');
    expect(node.hasFocus, isFalse);
  });

  testWidgets('a done task has no button to move on', (tester) async {
    final task = sampleTask().copyWith(status: TaskStatus.done);
    await pumpCards(tester, [testCard(task)]);

    expect(cardPart('t1', 'box'), findsOneWidget);
    expect(cardPart('t1', 'move'), findsNothing);
  });
}

/// What has the focus: `card:a`, or `a/box` and `a/move` inside it.
String _focused() {
  final names = <String>[];
  FocusManager.instance.primaryFocus!.context!.visitAncestorElements((at) {
    if (at.widget.key case ValueKey<String>(:final value)) {
      names.add(value);
    }
    return names.isEmpty || !names.last.startsWith('card:');
  });
  return names.length == 1
      ? names.single
      : '${names.last.substring('card:'.length)}/${names.first}';
}
