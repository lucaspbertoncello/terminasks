import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../support/oracle/layout_expectations.dart';
import '../../support/pump/pump_bar_part.dart';

const Key _lineKey = ValueKey('line');

final Finder _line = find.byKey(_lineKey);
final Finder _notes = find.byKey(const ValueKey('notesButton'));
final Finder _tone = find.byKey(const ValueKey('toneButton'));

/// A bar [width] wide with a line 26 px high and a message, and the button of
/// the notes unless [hasButton] is false.
Future<void> _pump(
  WidgetTester tester, {
  double width = 1920,
  double pixelRatio = 1,
  bool hasButton = true,
  bool hasLine = true,
}) {
  return pumpBarPart(
    tester,
    Align(
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        width: width,
        child: StatusBar(
          mode: AppMode.command,
          message: const StatusMessage('salvo', kind: StatusMessageKind.info),
          line: hasLine ? const SizedBox(key: _lineKey, height: 26) : null,
          notesButton: hasButton
              ? NotesButton(isOpen: false, hasNotes: true, onPressed: () {})
              : null,
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('the line takes the place of the clock, the message and the '
      'hints, up to the buttons', (tester) async {
    await _pump(tester);

    expect(find.byKey(const ValueKey('clock')), findsNothing);
    expect(find.text('salvo'), findsNothing);
    expect(find.byType(KeyHints), findsNothing);
    final line = tester.getRect(_line);
    // 16, the mode of 75,66 and the gap of 12,48.
    expect(line.left, 104);
    expect(line.top, 1051);
    expect(line.height, 26);
    // The gap of 12,48.
    expect(
      tester.getRect(_notes).left - line.right,
      moreOrLessEquals(12.48, epsilon: 1),
    );
  });

  testWidgets('without the button of the notes it goes up to the switch of the '
      'tone', (tester) async {
    await _pump(tester, hasButton: false);

    expect(
      tester.getRect(_tone).left - tester.getRect(_line).right,
      moreOrLessEquals(12.48, epsilon: 1),
    );
  });

  testWidgets('the mode and the buttons do not move with it', (tester) async {
    await _pump(tester, hasLine: false);
    List<Rect> places() => [
      for (final part in [find.byKey(const ValueKey('mode')), _notes, _tone])
        tester.getRect(part),
    ];
    final before = places();
    expect(find.text('salvo'), findsOne);

    await _pump(tester);

    expect(find.text('salvo'), findsNothing);
    expect(places(), before);
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('the line fills whole pixels at $pixelRatio', (tester) async {
      await _pump(tester, pixelRatio: pixelRatio, width: 1920 / pixelRatio);

      final line = tester.getRect(_line);
      // Its height is its own.
      expectWholePixels([
        Rect.fromLTRB(line.left, line.top, line.right, line.top),
      ], pixelRatio);
    });
  }

  testWidgets('in a bar with no room there is no line, and nothing breaks', (
    tester,
  ) async {
    await _pump(tester, width: 280);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_line).width, 0);
  });
}
