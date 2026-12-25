import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../input/click_on.dart';
import 'pump_cards.dart';
import 'pump_columns.dart';
import 'pump_day.dart';

/// The dark ground behind the form and the help.
final Finder backdrop = find.byKey(const ValueKey('backdrop'));

/// The box of the form of a task.
final Finder formBox = find.byKey(const ValueKey('form'));

/// The box of the help.
final Finder helpBox = find.byKey(const ValueKey('help'));

/// The button that opens the form of a new task.
final Finder newTaskButton = find.byKey(const ValueKey('newTaskButton'));

/// A point of the dark ground, away from the boxes and from the bar at the top.
const Offset besideTheBox = Offset(200, 900);

/// Who opens and closes the layers of the app on the screen.
OpenLayerNotifier layersOf(WidgetTester tester) {
  return tester.container().read(openLayerProvider.notifier);
}

/// Lets the database answer, and then what opened or closed over the board end
/// its movement.
Future<void> settleLayer(WidgetTester tester) async {
  await waitForDatabase(tester);
  await tester.pump(const Duration(seconds: 1));
  await waitForDatabase(tester);
}

/// Clicks on the button of a new task, and waits for the form.
Future<void> openNewTask(WidgetTester tester) async {
  await clickOn(tester, newTaskButton);
  await settleLayer(tester);
}

/// Clicks twice on the card of the task [id], and waits for its form.
Future<void> openTask(WidgetTester tester, String id) async {
  await clickOn(tester, cardPart(id, 'title'));
  await clickOn(tester, cardPart(id, 'title'));
  await settleLayer(tester);
}

/// Writes [text] where the focus is, as the keyboard does.
Future<void> writeText(WidgetTester tester, String text) async {
  tester.testTextInput.enterText(text);
  await tester.pump();
}

/// The titles of the cards on the screen, only those of [status] when it is
/// given.
List<String> cardTitles(WidgetTester tester, {TaskStatus? status}) {
  final titles = find.byType(TitleText);
  final shown = tester.widgetList<TitleText>(
    status == null
        ? titles
        : find.descendant(of: columnOf(status), matching: titles),
  );
  return [for (final title in shown) title.text];
}
