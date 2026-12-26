import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

// The description, the day, the two hours, the five stretches, the four
// choices of repetir and the priority.
const int _tabsToPriority = 15;

Future<ShownTaskForm> _pumpOnPriority(WidgetTester tester) async {
  final shown = await pumpTaskForm(tester);
  for (var press = 0; press < _tabsToPriority; press++) {
    await pressTab(tester);
  }
  shown.log.clear();
  return shown;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// What is written before the name of the option [name], and in which color.
(String?, Color?) _mark(WidgetTester tester, String name) {
  final words = tester.widget<Text>(
    find.descendant(of: formPart(name), matching: find.byType(Text)),
  );
  final mark = (words.textSpan! as TextSpan).children!.first as TextSpan;
  return (mark.text, mark.style?.color);
}

void main() {
  testWidgets('a click chooses it', (tester) async {
    final shown = await pumpTaskForm(tester);

    await tester.tap(formPart('priority:2'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(shown.log, ['priority high']);
  }, variant: onWindows);

  for (final (name, index) in [('another one', 2), ('the chosen one', 1)]) {
    testWidgets('a click on $name gives it the focus, as in a browser, and '
        'Enter saves from there', (tester) async {
      final shown = await pumpTaskForm(tester);

      await tester.tap(
        formPart('priority:$index'),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(hasFocus(tester, formPart('priority:$index')), isTrue);
      await _press(tester, LogicalKeyboardKey.enter);

      expect(shown.log.last, 'save');
    }, variant: onWindows);
  }

  testWidgets('a click on an empty spot takes the focus away, and the arrows '
      'no longer change the choice', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await tester.tap(formPart('priority:2'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    shown.log.clear();

    await tester.tapAt(
      Offset(
        tester.getCenter(formPart('form')).dx,
        tester.getCenter(formPart('cancel')).dy,
      ),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(hasFocus(tester, formPart('priority:2')), isFalse);
    await _press(tester, LogicalKeyboardKey.arrowDown);

    expect(shown.log, isEmpty);
  }, variant: onWindows);

  testWidgets('after a click on a ready-made stretch, Enter does not save from '
      'the priority', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await tester.tap(formPart('priority:2'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.tap(formPart('preset:0'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    await _press(tester, LogicalKeyboardKey.enter);

    expect(shown.log, ['priority high', 'preset any']);
  }, variant: onWindows);

  for (final tone in Tone.values) {
    testWidgets('the mark of the chosen one is in accent, and the others in '
        'fg3, in ${tone.name}', (tester) async {
      await pumpTaskForm(tester, tone: tone);
      final palette = clayPalette(tone);

      expect(_mark(tester, 'priority:1'), ('(•) ', palette.accent));
      expect(_mark(tester, 'priority:0'), ('( ) ', palette.fg3));
    }, variant: onWindows);
  }

  testWidgets('it is one stop of Tab, on the chosen one', (tester) async {
    await _pumpOnPriority(tester);

    expect(hasFocus(tester, formPart('priority:1')), isTrue);
    await pressTab(tester);
    expect(hasFocus(tester, formPart('categoryField')), isTrue);
  }, variant: onWindows);

  testWidgets('the arrows change the choice and go around', (tester) async {
    final shown = await _pumpOnPriority(tester);

    for (final (key, chosen) in [
      (LogicalKeyboardKey.arrowRight, TaskPriority.high),
      (LogicalKeyboardKey.arrowDown, TaskPriority.extreme),
      (LogicalKeyboardKey.arrowRight, TaskPriority.low),
      (LogicalKeyboardKey.arrowLeft, TaskPriority.extreme),
      (LogicalKeyboardKey.arrowUp, TaskPriority.high),
    ]) {
      await _press(tester, key);

      expect(shown.form.value.priority, chosen, reason: key.keyLabel);
      expect(
        hasFocus(tester, formPart('priority:${chosen.index}')),
        isTrue,
        reason: key.keyLabel,
      );
    }
  }, variant: onWindows);

  testWidgets('the focus of the keyboard has a ring of 1.5 px, 3 px away', (
    tester,
  ) async {
    await _pumpOnPriority(tester);
    final accent = clayPalette(Tone.dark).accent;
    final size = tester.getSize(formPart('priority:1'));
    final ring = RRect.fromLTRBR(
      -3,
      -3,
      size.width + 3,
      size.height + 3,
      const Radius.circular(6),
    );

    expect(
      find.descendant(
        of: formPart('priority:1'),
        matching: find.byType(CustomPaint),
        matchRoot: true,
      ),
      paints..drrect(outer: ring.inflate(1), inner: ring, color: accent),
    );
  }, variant: onWindows);
}
