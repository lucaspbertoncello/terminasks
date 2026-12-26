import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/opacity_around.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_routine_list.dart';

final Color _scrim = clayPalette(Tone.dark).scrim;

Color _ground(WidgetTester tester) => tester.widget<ColoredBox>(backdrop).color;

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  for (final (name, layer, box) in [
    ('help', const HelpLayer(), helpBox),
    ('categories', const CategoriesLayer(), categoriesBox),
    ('fixed tasks', const RoutineListLayer(), routineBox),
  ]) {
    testWidgets('the box of the $name comes from 8 px below in 260 ms, over a '
        'ground that is there at once', (tester) async {
      await pumpDay(tester);
      layersOf(tester).open(layer);
      await tester.pump();
      final start = tester.getRect(box);
      expect(_ground(tester), _scrim);
      expect(opacityAround(tester, box), 0);

      await tester.pump(const Duration(milliseconds: 130));
      final gone = const Cubic(0.16, 1, 0.3, 1).transform(0.5);
      final middle = tester.getRect(box);
      expect(
        opacityAround(tester, box),
        moreOrLessEquals(gone, epsilon: 0.001),
      );
      await tester.pump(const Duration(milliseconds: 120));
      expect(opacityAround(tester, box), lessThan(1));
      await tester.pump(const Duration(milliseconds: 10));
      expect(opacityAround(tester, box), 1);

      final place = tester.getRect(box);
      expect(start.width, moreOrLessEquals(place.width * 0.985, epsilon: 0.01));
      expect(
        start.center.dy - place.center.dy,
        moreOrLessEquals(8, epsilon: 0.01),
      );
      expect(
        middle.center.dy - place.center.dy,
        moreOrLessEquals(8 * (1 - gone), epsilon: 0.01),
      );
    }, variant: onWindows);

    testWidgets('the $name leaves at once, with its ground', (tester) async {
      await pumpDay(tester);
      layersOf(tester).open(layer);
      await settleLayer(tester);

      layersOf(tester).close();
      await tester.pump();

      expect(box, findsNothing);
      expect(backdrop, findsNothing);
    }, variant: onWindows);
  }

  for (final (name, layer, box) in [
    ('form', const TaskFormLayer(NewTaskTarget()), formBox),
    ('help', const HelpLayer(), helpBox),
  ]) {
    testWidgets('with less motion, the $name is in its place at once, and gone '
        'at once', (tester) async {
      _reduceMotion(tester);
      await pumpDay(tester);

      layersOf(tester).open(layer);
      await tester.pump();
      final place = tester.getRect(box);
      expect(opacityAround(tester, box), 1);
      expect(_ground(tester), _scrim);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getRect(box), place);

      layersOf(tester).close();
      await tester.pump();
      expect(box, findsNothing);
      expect(backdrop, findsNothing);
    }, variant: onWindows);
  }
}
