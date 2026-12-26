import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/input/field_gestures.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_categories_panel.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/category_steps.dart';
import '../../support/sound/test_moments.dart';

void main() {
  testMomentsInARow('panels', categoryStepsInARow);

  // What was not measured.
  for (final (name, leave, heard) in <(String, MomentAct, List<AppSound>)>[
    ('Tab', pressKey(LogicalKeyboardKey.tab), [AppSound.save]),
    (
      'a click on a color of another line',
      click(rowPart('tra', 'color:5')),
      [AppSound.save, AppSound.tick],
    ),
    (
      'Esc',
      pressKey(LogicalKeyboardKey.escape),
      [AppSound.close, AppSound.save],
    ),
    (
      'a click on the ground',
      (tester) => tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse),
      [AppSound.close, AppSound.save],
    ),
  ]) {
    testWidgets('a name that changed is heard when it is left by $name', (
      tester,
    ) async {
      final sounds = RecordedSounds();
      await openToday(tester, sounds);
      await openCategories(tester);
      await writeIn(tester, rowPart('est', 'name'), 'Escola');
      sounds.clear();

      await leave(tester);
      await waitUntilStill(tester);

      expect(sounds.asked, heard);
    }, variant: onWindows);
  }
}
