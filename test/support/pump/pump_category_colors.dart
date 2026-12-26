import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../input/click_on.dart';
import '../pixels/capture_pixels.dart';
import 'pump_categories_panel.dart';
import 'pump_panel.dart';

final Category _health = Category(
  id: 'h',
  name: 'Saúde',
  color: CategoryColor.green,
);

/// The panel with one category, `Saúde`, which is green.
///
/// Gives back what the panel asks for.
Future<List<String>> pumpHealthColors(
  WidgetTester tester, {
  Tone tone = Tone.dark,
}) async {
  final log = <String>[];
  await pumpPanel(
    tester,
    loggedCategoriesPanel([_health], log: log),
    tone: tone,
  );
  return log;
}

/// The color at [index] of the line of `Saúde`.
Finder healthColor(int index) => rowPart('h', 'color:$index');

/// Clicks the color at [index] and waits for what moves.
Future<void> chooseColor(WidgetTester tester, int index) async {
  await clickOn(tester, healthColor(index));
  await tester.pumpAndSettle();
}

/// The color [away] pixels to the left of the color at [index].
Future<Color> leftOfColor(WidgetTester tester, int index, int away) async {
  final box = tester.getRect(healthColor(index));
  final photo = await capturePixels(tester);
  return photo.at(box.left.round() - away, box.center.dy.round());
}
