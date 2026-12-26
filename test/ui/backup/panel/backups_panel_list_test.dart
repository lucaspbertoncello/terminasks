import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/field_gestures.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_panel.dart';

/// Shows the panel with the question of the line [index] open.
Future<ShownBackups> _asked(WidgetTester tester, int index) async {
  final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
  await clickPart(tester, copyPart(index, 'restore'));
  return shown;
}

/// The state of the drawn panel with only [onDisk] on the computer and nothing
/// in the bucket.
BackupsState _onlyHere(BackupsState state, List<int> lines) {
  return state.copyWith(
    onDisk: [for (final line in lines) drawnOnDisk[line]],
    bucket: listed(const []),
  );
}

void main() {
  testWidgets('each restaurar says which copy it is of', (tester) async {
    final semantics = tester.ensureSemantics();

    await pumpBackupsPanel(tester, drawnBackups('backups'));

    for (final (index, label) in [
      (0, 'restaurar a cópia de hoje, 08:12'),
      (3, 'restaurar a cópia de ter 22/12, 08:31'),
    ]) {
      expect(
        tester.getSemantics(copyPart(index, 'restore')),
        isSemantics(label: label, isButton: true),
      );
    }
    semantics.dispose();
  });

  testWidgets('restaurar asks first, with the focus on manter, and opens one '
      'question at a time', (tester) async {
    final shown = await _asked(tester, 2);

    expect(shown.log, ['ask']);
    expect(
      writtenIn(tester, copyPart(2, 'question')),
      'trocar tudo? o de agora fica na listatrocarmanter',
    );
    expect(hasFocus(tester, copyPart(2, 'keep')), isTrue);
    expect(copyPart(2, 'where'), findsNothing);

    await clickPart(tester, copyPart(0, 'restore'));

    expect(copyPart(2, 'question'), findsNothing);
    expect(copyPart(0, 'question'), findsOne);
  });

  testWidgets('manter closes the question, and the focus goes back to its '
      'restaurar', (tester) async {
    final shown = await _asked(tester, 2);

    await answerCopy(tester, 2, 'keep');

    expect(shown.log, ['ask', 'keep']);
    expect(copyPart(2, 'question'), findsNothing);
    expect(hasFocus(tester, copyPart(2, 'restore')), isTrue);
  });

  testWidgets('trocar asks to restore that copy, and closes the question', (
    tester,
  ) async {
    final shown = await _asked(tester, 4);

    await answerCopy(tester, 4, 'confirm');

    expect(shown.log, ['ask', 'restore $mondayCopy']);
    expect(copyPart(4, 'question'), findsNothing);
  });

  testWidgets('Esc with a question cancels only the question, also after a '
      'click on the title and on a blank of the box', (tester) async {
    final above = <LogicalKeyboardKey>[];
    await pumpPanel(
      tester,
      Focus(
        canRequestFocus: false,
        onKeyEvent: (_, event) {
          // As the layer of a panel, which closes on the key going down.
          if (event is KeyDownEvent) {
            above.add(event.logicalKey);
          }
          return KeyEventResult.ignored;
        },
        child: loggedBackupsPanel(drawnBackups('backups'), log: []),
      ),
    );
    await tester.pumpAndSettle();
    await clickPart(tester, copyPart(2, 'restore'));
    await clickPart(tester, backupsPart('title'));
    final box = tester.getRect(backupsBox);
    await tester.tapAt(box.bottomLeft + const Offset(8, -8));
    await tester.pumpAndSettle();
    expect(copyPart(2, 'question'), findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(copyPart(2, 'question'), findsNothing);
    expect(above, isNot(contains(LogicalKeyboardKey.escape)));
    expect(hasFocus(tester, copyPart(2, 'restore')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);

    expect(above, contains(LogicalKeyboardKey.escape));
  });

  testWidgets('Esc on the question is heard as manter', (tester) async {
    final shown = await _asked(tester, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(shown.log, ['ask', 'keep']);
  });

  testWidgets('while a copy comes, its line has no button and the others do '
      'not answer', (tester) async {
    final shown = await pumpBackupsPanel(
      tester,
      drawnBackups('backupsFetching'),
    );

    expect(writtenIn(tester, copyPart(4, 'where')), 'buscando a cópia…');
    expect(copyPart(4, 'restore'), findsNothing);

    await clickPart(tester, copyPart(0, 'restore'));

    expect(shown.log, isEmpty);
    expect(copyPart(0, 'question'), findsNothing);
  });

  testWidgets('a copy that leaves the list takes its question along, and the '
      'focus goes to the next line', (tester) async {
    final shown = await _asked(tester, 1);

    shown.state.value = _onlyHere(shown.state.value, [0, 2, 3]);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('question')), findsNothing);
    expect(hasFocus(tester, copyPart(1, 'restore')), isTrue);
  });

  testWidgets('the question stays with its copy when a line above leaves', (
    tester,
  ) async {
    final shown = await _asked(tester, 2);

    shown.state.value = _onlyHere(shown.state.value, [2, 3]);
    await tester.pumpAndSettle();

    expect(copyPart(0, 'question'), findsOne);
    expect(hasFocus(tester, copyPart(0, 'keep')), isTrue);
  });
}
