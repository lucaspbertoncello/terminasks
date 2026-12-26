import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/task_card.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

const String _name = 'Abrir a nota desta tarefa';

Task _noted() => sampleTask().copyWith(noteId: () => 'n1');

/// The card of a task with a note, which writes down in [done] what it asks.
TaskCard _card(List<String> done, {FocusNode? focus}) {
  return testCard(
    _noted(),
    onSelect: () => done.add('select'),
    onEdit: () => done.add('edit'),
    onOpenNote: () => done.add('note'),
    onGrab: (_) => done.add('grab'),
    focusNode: focus,
  );
}

final Finder _link = find.byKey(const ValueKey('note'));

/// The part of the card that has the focus, by its key.
String? _focused() {
  String? part;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((it) {
    if (it.widget.key case ValueKey<String>(:final value)
        when const {'box', 'note', 'move'}.contains(value)) {
      part = value;
    }
    return part == null;
  });
  return part;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('only the card of a task with a note has the link', (
    tester,
  ) async {
    await pumpCards(tester, [testCard(sampleTask())]);
    expect(_link, findsNothing);

    await pumpCards(tester, [testCard(_noted())]);
    expect(_link, findsOneWidget);
    expect(find.text('nota ↗'), findsOneWidget);
  });

  testWidgets('a click on the link asks for the note, and nothing else of the '
      'card', (tester) async {
    final done = <String>[];
    await pumpCards(tester, [_card(done)]);

    await tester.tap(_link, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(done, ['note']);
  });

  testWidgets('a finger on the link asks for the note, and nothing else', (
    tester,
  ) async {
    final done = <String>[];
    await pumpCards(tester, [_card(done)]);

    await tester.tap(_link);
    await tester.pumpAndSettle();

    expect(done, ['note']);
  });

  testWidgets('two clicks on the link open no form', (tester) async {
    final done = <String>[];
    await pumpCards(tester, [_card(done)]);

    for (var click = 0; click < 2; click++) {
      await tester.tap(_link, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();

    expect(done, ['note', 'note']);
  });

  testWidgets('pressing on the link and moving away drags nothing', (
    tester,
  ) async {
    final done = <String>[];
    await pumpCards(tester, [_card(done)]);

    await tester.drag(
      _link,
      const Offset(0, 100),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(done, isEmpty);
  });

  testWidgets('Tab goes from the box to the link, after the description, and '
      'then to the button', (tester) async {
    final done = <String>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpCards(tester, [_card(done, focus: focus)]);
    focus.requestFocus();
    await tester.pump();

    final reached = <String?>[];
    for (var tab = 0; tab < 3; tab++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      reached.add(_focused());
    }

    expect(reached, ['box', 'note', 'move']);
  });

  testWidgets('Enter on the link asks for the note', (tester) async {
    final done = <String>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpCards(tester, [_card(done, focus: focus)]);
    focus.requestFocus();
    await tester.pump();
    for (var tab = 0; tab < 2; tab++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    done.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(done, ['note']);
  });

  testWidgets('the link says what it does, to the mouse that stops on it and '
      'to the screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCards(tester, [testCard(_noted())]);
    expect(find.bySemanticsLabel(_name), findsOneWidget);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_link));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text(_name), findsOneWidget);
    semantics.dispose();
  });
}
