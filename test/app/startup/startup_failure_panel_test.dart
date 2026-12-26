import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';

import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_tab.dart';
import '../../support/platform/on_windows.dart';
import '../../support/platform/window_button_finder.dart';
import '../../support/pump/pump_backups_panel.dart';
import '../../support/pump/pump_failure_copies.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_layers.dart';

/// The panel of the copies over the screen of the data that did not open.
void main() {
  testWidgets('with no place of the data, there is no way to the copies', (
    tester,
  ) async {
    await pumpGate(
      tester,
      first: const StartupFailed(backups: null, reason: 'x'),
    );

    expect(failureRetry, findsOne);
    expect(failureRestore, findsNothing);
  }, variant: onWindows);

  testWidgets('it opens with the copies of the folder, and with no key the '
      'focus goes to the bucket', (tester) async {
    await pumpGate(tester, first: failedStartup);

    await openFailureCopies(tester);

    expect(writtenIn(tester, backupsPart('state:0')), 'hoje, 08:12');
    expect(hasFocus(tester, backupsPart('bucketField')), isTrue);
  }, variant: onWindows);

  for (final (name, close) in [
    (
      'Esc',
      (WidgetTester tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    ),
    (
      'a click on the ground',
      (WidgetTester tester) =>
          tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse),
    ),
  ]) {
    testWidgets('$name closes it, and the focus goes to the button that opened '
        'it', (tester) async {
      await pumpGate(tester, first: failedStartup);
      await openFailureCopies(tester);

      await close(tester);
      await settleLayer(tester);
      expect(backupsBox, findsNothing);
      expect(hasFocus(tester, failureRestore), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleLayer(tester);
      expect(backupsBox, findsOne);
      expect(hasFocus(tester, backupsBox), isTrue);
    }, variant: onWindows);
  }

  testWidgets('Tab goes around inside it, also after a click on the bar of the '
      'window', (tester) async {
    await pumpGate(tester, first: failedStartup);
    await openFailureCopies(tester);
    await tester.tapAt(const Offset(960, 20), kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapTimeout);

    // More than what the panel has.
    for (var press = 0; press < 12; press++) {
      await pressTab(tester);
      expect(hasFocus(tester, backupsBox), isTrue, reason: 'Tab $press');
    }
  }, variant: onWindows);

  testWidgets('what is behind it takes no click and is not read', (
    tester,
  ) async {
    var loads = 0;
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async {
        loads++;
        return failedStartup;
      },
    );
    final retry = find.semantics.byLabel('tentar de novo');
    expect(retry, findsOne);
    await openFailureCopies(tester);

    expect(find.semantics.byLabel('Cópias de segurança'), findsOne);
    expect(retry, findsNothing);
    await clickOn(tester, failureRetry);
    await settleLayer(tester);
    expect(loads, 0);
  }, variant: onWindows);

  testWidgets('the window still moves by its bar, and its buttons work', (
    tester,
  ) async {
    final window = await pumpGate(tester, first: failedStartup);
    await openFailureCopies(tester);

    await tester.dragFrom(
      const Offset(960, 20),
      const Offset(30, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(kDoubleTapTimeout);
    for (final button in ['minimizar', 'maximizar', 'fechar']) {
      await clickOn(tester, windowButton(button));
    }

    expect(window.calls, [
      'startDragging',
      'minimize',
      'toggleMaximized',
      'close',
    ]);
    expect(backupsBox, findsOne);
  }, variant: onWindows);

  testWidgets('while the data load again it does not open, nor when they fail '
      'once more', (tester) async {
    final loads = <Completer<StartupResult>>[];
    await pumpGate(
      tester,
      first: failedStartup,
      load: () {
        loads.add(Completer());
        return loads.last.future;
      },
    );
    await clickOn(tester, failureRetry);
    await tester.pump();

    await openFailureCopies(tester);
    expect(backupsBox, findsNothing);

    loads.single.complete(failedStartup);
    await settleLayer(tester);
    expect(backupsBox, findsNothing);

    await openFailureCopies(tester);
    expect(backupsBox, findsOne);
  }, variant: onWindows);
}
