import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/click_and_stay.dart';
import '../../../../support/look/command_scene.dart';
import '../../../../support/look/command_states.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_command_app.dart';
import '../../../../support/pump/pump_command_line.dart';

// The bar of the panel, which is left out of the state that has it.
const Map<String, String> _bar = {
  'categories/scrollbar':
      'today measures it with the border of the box, and here it stays inside '
      'it: categories_scrollbar_test.dart checks its place and its pixels',
};

/// The categories of the app in [state].
List<Category> _categoriesOf(String state) {
  final scene = commandScene();
  return switch (state) {
    'categoriesAsk' ||
    'categoriesAskUnused' => [...scene.categories, scene.unused],
    'categoriesEmpty' => const [],
    'categoriesSmallest' => [...scene.categories, ...scene.many],
    _ => scene.categories,
  };
}

void main() {
  for (final tone in Tone.values) {
    for (final state in categoryStates) {
      testWidgets('$state, reached by its command, is all as today, in '
          '${tone.code}', (tester) async {
        final look = TodayLook.read(state, file: 'command_look.json');
        await pumpCommandApp(
          tester,
          categories: _categoriesOf(state),
          tone: tone,
          physicalSize: look.window,
        );

        await runCommand(tester, 'categorias');

        Future<List<String>> differences(bool Function(String) covers) {
          return lookDifferences(tester, look, tone: tone, covers: covers);
        }

        final asked = switch (state) {
          'categoriesAsk' => 'pes',
          'categoriesAskUnused' => 'home',
          _ => null,
        };
        if (asked != null) {
          await clickAndStay(tester, rowPart(asked, 'delete'));
        }
        if (state != 'categoriesHover') {
          final except = state == 'categoriesSmallest' ? _bar : null;
          expect(await differences(allBut(look, except ?? const {})), isEmpty);
          return;
        }
        // One button at a time is under the mouse.
        final mouse = await addMouse(tester);
        await mouse.moveTo(tester.getCenter(rowPart('est', 'delete')));
        await tester.pumpAndSettle();
        final atDelete = await differences(
          (path) => path != 'categories/create',
        );
        await mouse.moveTo(tester.getCenter(panelPart('create')));
        await tester.pumpAndSettle();
        final atCreate = await differences(
          (path) => path == 'categories/create',
        );
        expect([...atDelete, ...atCreate], isEmpty);
      }, variant: onWindows);
    }
  }
}
