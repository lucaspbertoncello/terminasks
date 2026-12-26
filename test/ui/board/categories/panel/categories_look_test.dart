import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/look/command_scene.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/pump_look.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';

final CommandScene _scene = commandScene();

Future<TodayLook> _pump(
  WidgetTester tester,
  String state,
  List<Category> categories, {
  required Tone tone,
  bool isUsed = true,
}) async {
  final look = TodayLook.read(state, file: 'command_look.json');
  await pumpLook(
    tester,
    look,
    loggedCategoriesPanel(categories, ask: (_) async => isUsed),
    at: Offset.zero & look.window,
    tone: tone,
    fills: true,
  );
  return look;
}

/// What differs in the panel, but for its bar, which is measured with the
/// border of the box and here stays inside it.
Future<List<String>> _differences(
  WidgetTester tester,
  TodayLook look,
  Tone tone, {
  bool Function(String path)? covers,
}) {
  return lookDifferences(
    tester,
    look,
    tone: tone,
    covers: (path) =>
        path.startsWith('categories') &&
        path != 'categories/scrollbar' &&
        (covers?.call(path) ?? true),
  );
}

/// Clicks `excluir` of [id] with a mouse that stays there, over `manter`.
Future<void> _ask(WidgetTester tester, String id) async {
  final mouse = await addMouse(tester);
  final button = tester.getCenter(rowPart(id, 'delete'));
  await mouse.moveTo(button);
  await mouse.down(button);
  await mouse.up();
  await tester.pumpAndSettle();
}

void main() {
  final categories = _scene.categories;
  final withUnused = [...categories, _scene.unused];

  for (final tone in Tone.values) {
    for (final (state, list, field) in [
      ('categories', categories, 'name'),
      ('categoriesSmallest', [...categories, ..._scene.many], 'name'),
      ('categoriesEmpty', <Category>[], 'field'),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await _pump(tester, state, list, tone: tone);

        await focusField(
          tester,
          field == 'name' ? rowPart('cli', 'name') : panelPart(field),
        );

        expect(await _differences(tester, look, tone), isEmpty);
      }, variant: onWindows);
    }

    for (final (state, id, isUsed) in [
      ('categoriesAsk', 'pes', true),
      ('categoriesAskUnused', 'home', false),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await _pump(
          tester,
          state,
          withUnused,
          tone: tone,
          isUsed: isUsed,
        );

        await _ask(tester, id);

        expect(await _differences(tester, look, tone), isEmpty);
      }, variant: onWindows);
    }

    testWidgets('its buttons are as today under the mouse, in ${tone.code}', (
      tester,
    ) async {
      final look = await _pump(
        tester,
        'categoriesHover',
        categories,
        tone: tone,
      );
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(rowPart('est', 'delete')));
      await tester.pumpAndSettle();
      final atDelete = await _differences(
        tester,
        look,
        tone,
        covers: (path) => path != 'categories/create',
      );
      await mouse.moveTo(tester.getCenter(panelPart('create')));
      await tester.pumpAndSettle();
      final atCreate = await _differences(
        tester,
        look,
        tone,
        covers: (path) => path == 'categories/create',
      );

      expect([...atDelete, ...atCreate], isEmpty);
    }, variant: onWindows);
  }
}
