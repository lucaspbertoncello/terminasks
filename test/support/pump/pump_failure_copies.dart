import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';

import '../input/click_on.dart';
import 'pump_layers.dart';

/// The button of the screen of the data that did not open that tries again.
final Finder failureRetry = failureButton('tentar de novo');

/// The one that opens the panel of the copies.
final Finder failureRestore = failureButton('restaurar uma cópia');

/// Clicks on [failureRestore] and waits for the panel, if it comes.
Future<void> openFailureCopies(WidgetTester tester) async {
  await clickOn(tester, failureRestore);
  await settleLayer(tester);
}

/// The button of that screen that says [label].
Finder failureButton(String label) =>
    find.widgetWithText(TerminalButton, label);
