import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_app.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_task_form.dart';
import '../../../support/pump/pump_until_done.dart';

/// The app with the form of the whole of the routine of the plants, asking
/// what `parar de repetir` asks.
Future<ProviderContainer> _ask(WidgetTester tester) async {
  final container = await pumpCommandApp(tester);
  layersOf(tester).open(const TaskFormLayer(RoutineTarget('plants')));
  await settleLayer(tester);
  await clickOnForm(tester, 'delete');
  return container;
}

/// The last day of each part of the routine of the plants.
Future<List<Day?>> _ends(WidgetTester tester, ProviderContainer container) {
  return pumpUntilDone(tester, () async {
    final routines = container.read(routinesRepositoryProvider);
    final parts = await routines.partsOf('plants');
    return [for (final part in parts) part.untilDay];
  });
}

Finder _says(String name, String label) {
  return find.descendant(of: formPart(name), matching: find.text(label));
}

void main() {
  testWidgets('the form of a whole routine stops it instead of deleting a '
      'day, and asks with two answers', (tester) async {
    final container = await pumpCommandApp(tester);
    layersOf(tester).open(const TaskFormLayer(RoutineTarget('plants')));
    await settleLayer(tester);
    expect(_says('delete', 'parar de repetir'), findsOne);
    expect(find.text('excluir'), findsNothing);

    await clickOnForm(tester, 'delete');

    expect(find.text('Parar de repetir?'), findsOne);
    expect(_says('deleteStop', 'parar'), findsOne);
    expect(_says('deleteKeep', 'manter'), findsOne);
    expect(formPart('deleteDay'), findsNothing);
    expect(formPart('cancel'), findsNothing);
    expect(formPart('submit'), findsNothing);
    expect(hasFocus(tester, formPart('deleteStop')), isTrue);
    expect(await _ends(tester, container), [null]);
  }, variant: onWindows);

  testWidgets('parar stops the routine and closes the form', (tester) async {
    final container = await _ask(tester);
    expect(_says('deleteStop', 'parar'), findsOne);

    await clickOnForm(tester, 'deleteStop');
    await settleLayer(tester);

    expect(tester.takeException(), isNull);
    expect(formBox, findsNothing);
    expect(container.read(openLayerProvider), isNull);
    expect(await _ends(tester, container), [Day(2026, 12, 23)]);
  }, variant: onWindows);

  testWidgets('manter leaves the routine as it is and brings the other '
      'buttons back', (tester) async {
    final container = await _ask(tester);

    await clickOnForm(tester, 'deleteKeep');

    expect(formPart('deleteQuestion'), findsNothing);
    expect(formPart('cancel'), findsOne);
    expect(_says('submit', 'salvar em todos'), findsOne);
    expect(hasFocus(tester, formPart('delete')), isTrue);
    expect(await _ends(tester, container), [null]);
  }, variant: onWindows);
}
