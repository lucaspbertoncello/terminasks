import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';

import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_tab.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_failure_copies.dart';
import '../../support/pump/pump_gate.dart';

final Finder _trying = failureButton('tentando abrir…');

/// The button that tries again, while the data load.
void main() {
  late List<Completer<StartupResult>> loads;

  setUp(() => loads = []);

  Future<void> pumpFailure(WidgetTester tester) {
    return pumpGate(
      tester,
      first: failedStartup,
      load: () {
        loads.add(Completer());
        return loads.last.future;
      },
    );
  }

  testWidgets('it says so, with the focus, and neither a click nor a key '
      'loads again', (tester) async {
    await pumpFailure(tester);
    // The click that tries again takes the focus from the button beside it.
    await pressTab(tester);
    expect(hasFocus(tester, failureRestore), isTrue);

    await clickOn(tester, failureRetry);
    await tester.pump();

    expect(failureRetry, findsNothing);
    expect(hasFocus(tester, _trying), isTrue);
    await clickOn(tester, _trying);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(loads, hasLength(1));
    expect(hasFocus(tester, _trying), isTrue);
  }, variant: onWindows);

  testWidgets('once they fail again it is as it was, with the focus', (
    tester,
  ) async {
    await pumpFailure(tester);
    expect(_trying, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(_trying, findsOne);

    loads.single.complete(failedStartup);
    await tester.pumpAndSettle();

    expect(_trying, findsNothing);
    expect(hasFocus(tester, failureRetry), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(loads, hasLength(2));
  }, variant: onWindows);
}
