import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import '../look/command_scene.dart';
import '../routines/sample_part.dart';
import 'pump_categories_panel.dart';
import 'pump_command_app.dart';
import 'pump_routine_list.dart';

// More routines than the smallest window shows at once.
const int _more = 8;

/// Shows the whole app over the scene of `command_look.json`, with the list of
/// the routines open: the seven of the scene and eight more, which make it
/// longer than the box of the smallest window.
Future<void> pumpLongRoutineList(
  WidgetTester tester, {
  Size physicalSize = const Size(1920, 1080),
}) async {
  final scene = commandScene();
  await pumpCommandApp(
    tester,
    categories: [...scene.categories, blueCategory('c1', 'Jardim')],
    parts: [
      ...scene.parts,
      for (var index = 0; index < _more; index++)
        samplePart(
          id: 'more$index',
          routineId: 'more$index',
          title: 'Outra $index',
        ),
    ],
    physicalSize: physicalSize,
  );
  await openRoutineList(tester);
}
