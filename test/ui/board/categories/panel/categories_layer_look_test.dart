import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/look/command_scene.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_layer.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_layers.dart';

void main() {
  final scene = commandScene();
  final withUnused = [...scene.categories, scene.unused];

  for (final tone in Tone.values) {
    for (final (state, categories, asked)
        in <(String, List<Category>, String?)>[
          ('categories', scene.categories, null),
          ('categoriesAsk', withUnused, 'pes'),
          ('categoriesAskUnused', withUnused, 'home'),
          ('categoriesEmpty', const [], null),
          ('categoriesSmallest', [...scene.categories, ...scene.many], null),
        ]) {
      // The test of the panel alone sees what is in the box.
      testWidgets('$state over the board has the ground, the box and the mode '
          'of today, in ${tone.code}', (tester) async {
        final look = TodayLook.read(state, file: 'command_look.json');
        await pumpCategoriesLayer(
          tester,
          categories: categories,
          tone: tone,
          physicalSize: look.window,
        );
        if (asked != null) {
          await clickPart(tester, rowPart(asked, 'delete'));
          await settleLayer(tester);
        }

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: const {'backdrop', 'categories', 'mode'}.contains,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
