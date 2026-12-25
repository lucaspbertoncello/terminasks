import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../support/oracle/layout_expectations.dart';
import '../../support/pump/pump_bar_part.dart';

const double _character = 7.8;

final Finder _notes = find.byKey(const ValueKey('notesButton'));
final Finder _tone = find.byKey(const ValueKey('toneButton'));
final Finder _firstHint = find.byKey(const ValueKey('hint:0'));

/// A bar [width] wide that says [message], with the button of the notes unless
/// [hasButton] is false.
Future<void> _pump(
  WidgetTester tester, {
  double width = 1920,
  String? message,
  bool hasButton = true,
  double pixelRatio = 1,
}) {
  return pumpBarPart(
    tester,
    Align(
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        width: width,
        child: StatusBar(
          mode: AppMode.insert,
          message: message == null
              ? null
              : StatusMessage(message, kind: StatusMessageKind.info),
          notesButton: hasButton
              ? NotesButton(isOpen: true, hasNotes: true, onPressed: () {})
              : null,
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('the button of the notes comes 0,4 characters before the switch '
      'of the tone', (tester) async {
    await _pump(tester);

    final (notes, tone) = (tester.getRect(_notes), tester.getRect(_tone));
    expect(
      tone.left - notes.right,
      moreOrLessEquals(0.4 * _character, epsilon: 0.51),
    );
    expect(notes.top, tone.top);
    expect(notes.height, tone.height);
  });

  testWidgets('the hints and the tone stay where they are without it', (
    tester,
  ) async {
    await _pump(tester, hasButton: false);
    final hint = tester.getRect(_firstHint);
    final tone = tester.getRect(_tone);

    await _pump(tester);

    expect(_notes, findsOneWidget);
    expect(tester.getRect(_firstHint), hint);
    expect(tester.getRect(_tone), tone);
  });

  testWidgets('the hints stop before it', (tester) async {
    await _pump(tester, width: 1000);

    expect(
      tester.getRect(_notes).left - tester.getRect(find.byType(KeyHints)).right,
      moreOrLessEquals(1.6 * _character, epsilon: 1),
    );
  });

  testWidgets('in a bar of 980 px a long message is cut before it, and nothing '
      'is over anything', (tester) async {
    final long = 'uma mensagem comprida demais ' * 20;
    await _pump(tester, width: 980, message: long);

    final row = [
      for (final part in [
        find.byKey(const ValueKey('mode')),
        find.byKey(const ValueKey('clock')),
        find.text(long),
        _notes,
        _tone,
      ])
        tester.getRect(part),
    ];
    expect(
      row[3].left - row[2].right,
      moreOrLessEquals(1.6 * _character, epsilon: 1),
    );
    for (var next = 1; next < row.length; next++) {
      expect(row[next].left, greaterThan(row[next - 1].right));
    }
    expect(row.last.right, 980 - 16);
  });

  testWidgets('it fills whole pixels at 1.25', (tester) async {
    await _pump(tester, pixelRatio: 1.25, width: 1536);

    expectWholePixels([tester.getRect(_notes)], 1.25);
  });
}
