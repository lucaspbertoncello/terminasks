import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';

SemanticsFinder _named(String label) => find.semantics.byLabel(label);

/// What the screen reader finds with nothing open: a part of the bar at the
/// top, one of the board and one of the window.
const List<String> _behind = ['Dias da semana', 'Resumo do dia', 'minimizar'];

void main() {
  for (final (layer, name) in [
    (const TaskFormLayer(NewTaskTarget()), 'Nova tarefa'),
    (const HelpLayer(), 'Atalhos'),
    (const CategoriesLayer(), 'Categorias'),
    (const RoutineListLayer(), 'Tarefas fixas'),
    (const BackupsLayer(), 'Cópias de segurança'),
  ]) {
    testWidgets('with $name open, the screen reader finds nothing behind it', (
      tester,
    ) async {
      await pumpDay(tester);
      for (final part in _behind) {
        expect(_named(part), findsOne);
      }

      layersOf(tester).open(layer);
      await settleLayer(tester);
      expect(_named(name), findsOne);
      for (final part in _behind) {
        expect(_named(part), findsNothing);
      }

      layersOf(tester).close();
      await tester.pump();
      expect(_named(name), findsNothing);
      for (final part in _behind) {
        expect(_named(part), findsOne);
      }
      await settleLayer(tester);
    }, variant: onWindows);
  }

  testWidgets('the list of a filter leaves the screen when a form opens, and '
      'the title gets the focus', (tester) async {
    final container = await pumpDay(tester);
    container
        .read(openFacetProvider.notifier)
        .open(FilterFacet.priority, isByKeyboard: true);
    await settleLayer(tester);
    expect(filterOption(0), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await settleLayer(tester);

    expect(filterOption(0), findsNothing);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
  }, variant: onWindows);

  testWidgets('Tab goes around inside the form', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await clickOn(tester, formPart('titleField'));

    // More than what the form has.
    for (var press = 0; press < 40; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocus(tester, formBox), isTrue, reason: 'Tab $press');
    }
  }, variant: onWindows);
}
