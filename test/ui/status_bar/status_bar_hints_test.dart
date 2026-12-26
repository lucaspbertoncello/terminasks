import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../support/pump/pump_bar_part.dart';

final Finder _firstHint = find.byKey(const ValueKey('hint:0'));
final Finder _notesButton = find.byKey(const ValueKey('notesButton'));

Future<void> _pump(
  WidgetTester tester, {
  String? message,
  double width = 1920,
}) {
  return pumpBarPart(
    tester,
    Align(
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        width: width,
        child: StatusBar(
          mode: AppMode.normal,
          message: message == null
              ? null
              : StatusMessage(message, kind: StatusMessageKind.info),
          notesButton: stillNotesButton,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('with no message the hints keep the two gaps after the clock', (
    tester,
  ) async {
    await _pump(tester);

    // The clock ends in 223,48, and each gap is of 12,48.
    expect(tester.getRect(_firstHint).left, 248);
  });

  testWidgets('each hint is painted where the exact widths before it end', (
    tester,
  ) async {
    await _pump(tester);

    // Today the first three are in 248,41, 340,81 and 463,63.
    final starts = [
      for (var index = 0; index < 3; index++)
        tester.getRect(find.byKey(ValueKey('hint:$index'))).left,
    ];
    expect(starts, [248, 341, 464]);
  });

  testWidgets('a message pushes the hints to the right', (tester) async {
    await _pump(tester, message: 'cancelado');

    // The message goes from 235,96 to 306,16, and the gap is of 12,48.
    expect(tester.getRect(_firstHint).left, 319);
  });

  testWidgets('the hints stop before the button of the notes', (tester) async {
    await _pump(tester, width: 1000);

    expect(
      tester.getRect(_notesButton).left -
          tester.getRect(find.byType(KeyHints)).right,
      // The gap of 12,48, from a whole pixel to another.
      moreOrLessEquals(13, epsilon: 0.01),
    );
  });

  testWidgets('a message that takes the whole room leaves none to the hints', (
    tester,
  ) async {
    await _pump(tester, message: 'uma mensagem comprida demais ' * 20);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(KeyHints)).width, 0);
  });

  testWidgets('a bar of up to 980 px has no hints', (tester) async {
    await _pump(tester, width: 980);
    expect(find.byType(KeyHints), findsNothing);

    await _pump(tester, width: 981);
    expect(find.byType(KeyHints), findsOneWidget);
  });
}
