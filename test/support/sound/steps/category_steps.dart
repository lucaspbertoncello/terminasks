import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';

import '../../input/field_gestures.dart';
import '../../pump/pump_categories_panel.dart';
import '../../pump/pump_layers.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `panels` that are of the categories, in an order in
/// which each one begins where the one before it ended.
final MomentSteps categoryStepsInARow = {
  'categoriesRenameSame': const MomentStep(
    pressEnterInField,
    before: openCategories,
  ),
  'categoriesRenameEmpty': MomentStep(
    pressEnterInField,
    before: _write(_study, ''),
  ),
  'categoriesRenameTaken': MomentStep(
    pressEnterInField,
    before: _write(_study, 'Pessoal'),
  ),
  'categoriesRename': MomentStep(
    pressEnterInField,
    before: _write(_study, 'Escola'),
  ),
  'categoriesColor': MomentStep(click(rowPart('est', 'color:2'))),
  'categoriesCreateEmpty': MomentStep(click(panelPart('create'))),
  'categoriesCreate': MomentStep(
    pressEnterInField,
    before: _write(panelPart('field'), 'Casa'),
  ),
  'categoriesAsk': MomentStep(click(rowPart('est', 'delete'))),
  'categoriesKeep': MomentStep(click(rowPart('est', 'keep'))),
  'categoriesDelete': MomentStep(
    click(rowPart('est', 'confirm')),
    before: click(rowPart('est', 'delete')),
  ),
  'categoriesClose': MomentStep(pressKey(LogicalKeyboardKey.escape)),
};

final Finder _study = rowPart('est', 'name');

/// Opens the panel of the categories, which no key does.
Future<void> openCategories(WidgetTester tester) async {
  layersOf(tester).open(const CategoriesLayer());
  await settleLayer(tester);
}

MomentAct _write(Finder field, String text) {
  return (tester) => writeIn(tester, field, text);
}
