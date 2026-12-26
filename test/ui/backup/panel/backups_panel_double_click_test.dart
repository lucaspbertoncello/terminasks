import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';

const int _line = 2;
const Duration _betweenClicks = Duration(milliseconds: 100);
const Duration _instant = Duration(milliseconds: 1);
const Duration _wait = Duration(milliseconds: 500);

final Finder _question = copyPart(_line, 'question');

/// Opens the question from the keyboard, with the focus on [answer].
Future<ShownBackups> _askWithKeys(WidgetTester tester, String answer) async {
  final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
  await clickPart(tester, copyPart(_line, 'restore'));
  await answerCopy(tester, _line, 'keep');
  shown.log.clear();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  // Not until it rests: the time would go by.
  await tester.pump();
  if (answer == 'confirm') {
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(hasFocus(tester, copyPart(_line, answer)), isTrue);
  return shown;
}

/// The question opens under the mouse: the second click of two falls on one of
/// its answers.
void main() {
  for (final (where, answer) in [('start', 'confirm'), ('end', 'keep')]) {
    testWidgets('two clicks 5 px from the $where of `restaurar` only open the '
        'question', (tester) async {
      final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
      final button = tester.getRect(copyPart(_line, 'restore'));
      final place = answer == 'confirm'
          ? button.centerLeft + const Offset(5, 0)
          : button.centerRight - const Offset(5, 0);

      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pump(_betweenClicks);
      expect(
        tester.getRect(copyPart(_line, answer)).contains(place),
        isTrue,
        reason: 'the second click falls on `$answer`',
      );
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(shown.log, ['ask']);
      expect(_question, findsOne);
    }, variant: onWindows);
  }

  for (final (answer, asked) in [
    ('confirm', 'restore $yesterdayCopy'),
    ('keep', 'keep'),
  ]) {
    testWidgets('`$answer` answers 500 ms after the question opened, and not '
        'before', (tester) async {
      final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
      final place = tester.getCenter(copyPart(_line, 'restore'));
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pump();
      final button = tester.getCenter(copyPart(_line, answer));

      await tester.pump(_wait - _instant);
      await tester.tapAt(button, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(shown.log, ['ask']);

      await tester.pump(_instant);
      await tester.tapAt(button, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(shown.log, ['ask', asked]);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.keyLabel.trim().isEmpty ? 'Space' : key.keyLabel} on '
          '`$answer` waits the same, and the focus stays there', (
        tester,
      ) async {
        final shown = await _askWithKeys(tester, answer);

        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(shown.log, ['ask']);
        expect(hasFocus(tester, copyPart(_line, answer)), isTrue);

        await tester.pump(_wait);
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(shown.log, ['ask', asked]);
      });
    }
  }

  testWidgets('Esc cancels it at once', (tester) async {
    final shown = await _askWithKeys(tester, 'keep');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(shown.log, ['ask', 'keep']);
    expect(_question, findsNothing);
  });

  testWidgets('each question has its own first instant', (tester) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, copyPart(0, 'restore'));
    await tester.pump(_wait);
    shown.log.clear();
    final place = tester.getCenter(copyPart(_line, 'restore'));

    for (var click = 0; click < 2; click++) {
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pump(_betweenClicks);
    }

    expect(shown.log, ['ask']);
    expect(_question, findsOne);
  });
}
