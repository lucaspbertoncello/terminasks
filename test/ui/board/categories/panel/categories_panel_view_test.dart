import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/look/command_scene.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_layer.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_layers.dart';
import '../../../../support/pump/pump_until_done.dart';
import '../../../../support/sound/recorded_sounds.dart';

const String _usedText = 'tem tarefas; ficam sem categoria.';

Future<void> _click(WidgetTester tester, Finder part) async {
  await clickPart(tester, part);
  await settleLayer(tester);
}

void main() {
  final scene = commandScene();
  final withUnused = [...scene.categories, scene.unused];

  testWidgets('what the panel asks for is saved and shows in it', (
    tester,
  ) async {
    await pumpCategoriesLayer(tester, categories: withUnused);

    await writeIn(tester, rowPart('home', 'name'), 'Quintal');
    await _click(tester, rowPart('home', 'color:5'));
    await writeIn(tester, panelPart('field'), 'Rua');
    await _click(tester, panelPart('create'));
    await _click(tester, rowPart('cli', 'delete'));
    await _click(tester, rowPart('cli', 'confirm'));

    final saved = await categoriesInDatabase(tester);
    expect(
      [for (final category in saved) category.name],
      ['Trabalho', 'Estudo', 'Saúde', 'Pessoal', 'Quintal', 'Rua'],
    );
    expect(saved[4].color, CategoryColor.red);
    expect(textIn(tester, rowPart(saved.last.id, 'name')), 'Rua');
    expect(textIn(tester, panelPart('field')), isEmpty);
    expect(panelPart('category:cli'), findsNothing);
    expect(hasFocus(tester, rowPart('tra', 'delete')), isTrue);
  }, variant: onWindows);

  testWidgets('a name that changed and a click on a color of another line are '
      'both saved', (tester) async {
    await pumpCategoriesLayer(tester);
    await writeIn(tester, rowPart('est', 'name'), 'Escola');

    await _click(tester, rowPart('tra', 'color:5'));

    final saved = await categoriesInDatabase(tester);
    expect(
      [
        for (final category in saved)
          if (category.id == 'est' || category.id == 'tra')
            (category.name, category.color),
      ],
      [('Trabalho', CategoryColor.red), ('Escola', CategoryColor.violet)],
    );
  }, variant: onWindows);

  testWidgets('a refused name is told on the status bar, and the saved one is '
      'back with the focus', (tester) async {
    final container = await pumpCategoriesLayer(tester);
    await writeIn(tester, rowPart('est', 'name'), 'saude');

    await pressEnterInField(tester);
    await settleLayer(tester);

    expect(
      container.read(statusMessageProvider)?.text,
      'já existe uma categoria com esse nome',
    );
    expect(textIn(tester, rowPart('est', 'name')), 'Estudo');
    expect(hasFocus(tester, rowPart('est', 'name')), isTrue);
  }, variant: onWindows);

  for (final (what, id, isBroken, question) in [
    ('a category that has tasks', 'pes', false, _usedText),
    ('one that has none', 'home', false, 'excluir?'),
    ('one of which nobody can tell', 'home', true, _usedText),
  ]) {
    testWidgets('`excluir` of $what opens "$question" with one sound', (
      tester,
    ) async {
      final sounds = RecordedSounds();
      final container = await pumpCategoriesLayer(
        tester,
        categories: withUnused,
        playSound: sounds.play,
      );
      if (isBroken) {
        final database = container.read(appDatabaseProvider);
        await pumpUntilDone(tester, () async {
          await database.customStatement('ALTER TABLE tasks RENAME TO lost');
          return true;
        });
      }
      sounds.clear();

      await _click(tester, rowPart(id, 'delete'));

      expect(find.text(question), findsOne);
      expect(sounds.asked, [AppSound.open]);
      expect(container.read(statusMessageProvider), isNull);
    }, variant: onWindows);
  }

  testWidgets('the screen reader hears which category each `excluir` is of', (
    tester,
  ) async {
    await pumpCategoriesLayer(tester);

    for (final category in scene.categories) {
      expect(find.bySemanticsLabel('Excluir ${category.name}'), findsOne);
    }
  }, variant: onWindows);
}
