import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../support/pump/pump_bar_part.dart';

final Finder _firstHint = find.byKey(const ValueKey('hint:0'));
final Finder _toneButton = find.byKey(const ValueKey('toneButton'));

/// Between the parts of the bar.
const double _gap = 1.6 * 7.8;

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

    final clock = tester.getRect(find.byKey(const ValueKey('clock')));
    expect(
      tester.getRect(_firstHint).left - clock.right,
      moreOrLessEquals(2 * _gap, epsilon: 1),
    );
  });

  testWidgets('a message pushes the hints to the right', (tester) async {
    await _pump(tester, message: 'cancelado');

    final message = tester.getRect(find.text('cancelado'));
    expect(
      tester.getRect(_firstHint).left - message.right,
      moreOrLessEquals(_gap, epsilon: 1),
    );
  });

  testWidgets('the hints stop before the button of the tone', (tester) async {
    await _pump(tester, width: 1000);

    expect(
      tester.getRect(_toneButton).left -
          tester.getRect(find.byType(KeyHints)).right,
      moreOrLessEquals(_gap, epsilon: 1),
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
