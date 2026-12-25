import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/category_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/pump/pump_until_done.dart';

const String _gone = 'categoria não encontrada';
const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

typedef _Act = Future<Object?> Function(ActionsScene scene);

final Map<String, _Act> _changes = {
  'create': (scene) => categoryActions(scene).create('Jardim'),
  'rename': (scene) => categoryActions(scene).rename('sau', 'Jardim'),
  'recolor': (scene) {
    return categoryActions(scene).recolor('sau', CategoryColor.red);
  },
  'delete': (scene) => categoryActions(scene).delete('sau'),
};

/// Does [act] and checks that it gives [result], tells [text] as a failure for
/// [time] and, unless [before] left no list to read, changes no category.
Future<void> _expectRefused(
  WidgetTester tester, {
  required _Act act,
  required Object? result,
  required String text,
  required Duration time,
  Future<void> Function(ActionsScene scene)? before,
  bool isListReadable = true,
}) async {
  final scene = await pumpUntilDone(tester, categoryScene);
  if (before != null) {
    await pumpUntilDone(tester, () => before(scene));
  }

  final given = await pumpUntilDone(tester, () => act(scene));

  expect(given, result);
  if (isListReadable) {
    final saved = await pumpUntilDone(tester, () => savedCategories(scene));
    expect(saved, [house, health]);
  }
  expect(scene.message?.text, text);
  expect(scene.message?.kind, StatusMessageKind.failure);
  await tester.pump(time - const Duration(milliseconds: 1));
  expect(scene.message, isNotNull);
  await tester.pump(const Duration(milliseconds: 1));
  expect(scene.message, isNull);
}

void main() {
  const brief = Duration(milliseconds: 2600);
  const long = Duration(seconds: 7);

  for (final (what, name, text) in [
    ('a new one with no name', '  ', 'dê um nome à categoria'),
    ('a new one of 25 letters', 'a' * 25, 'use até 24 letras'),
    ('a new one as another', 'saude', 'já existe uma categoria com esse nome'),
  ]) {
    testWidgets('$what is refused', (tester) async {
      await _expectRefused(
        tester,
        act: (scene) => categoryActions(scene).create(name),
        result: null,
        text: text,
        time: brief,
      );
    });
  }

  for (final (what, name, text) in [
    ('no name', '  ', 'dê um nome à categoria'),
    ('a name of 25 letters', 'a' * 25, 'use até 24 letras'),
    ('the name of another', 'cása', 'já existe uma categoria com esse nome'),
  ]) {
    testWidgets('renaming to $what is refused', (tester) async {
      await _expectRefused(
        tester,
        act: (scene) => categoryActions(scene).rename('sau', name),
        result: false,
        text: text,
        time: brief,
      );
    });
  }

  for (final (what, act) in <(String, _Act)>[
    // Gone is told before what is wrong with the name.
    ('rename', (scene) => categoryActions(scene).rename('gone', '')),
    (
      'recolor',
      (scene) => categoryActions(scene).recolor('gone', CategoryColor.red),
    ),
    ('delete', (scene) => categoryActions(scene).delete('gone')),
  ]) {
    testWidgets('$what of one that is not there is refused', (tester) async {
      await _expectRefused(
        tester,
        act: act,
        result: false,
        text: _gone,
        time: brief,
      );
    });
  }

  testWidgets('the second delete in a row finds nothing', (tester) async {
    final scene = await pumpUntilDone(tester, categoryScene);
    final actions = categoryActions(scene);

    final deleted = await pumpUntilDone(
      tester,
      () => Future.wait([actions.delete('sau'), actions.delete('sau')]),
    );

    expect(deleted, [true, false]);
    expect(scene.message?.text, _gone);
    await tester.pump(brief);
  });

  for (final MapEntry(key: what, value: act) in _changes.entries) {
    final result = what == 'create' ? null : false;

    testWidgets('$what that the database refuses is told for 7 s', (
      tester,
    ) async {
      await _expectRefused(
        tester,
        before: (scene) => refuseWrites(scene.database, 'categories'),
        act: act,
        result: result,
        text: _refused,
        time: long,
      );
    });

    testWidgets('$what with a list that cannot be read is a refusal of the '
        'database', (tester) async {
      await _expectRefused(
        tester,
        before: (scene) => scene.database.customStatement(
          'ALTER TABLE categories RENAME TO lost',
        ),
        isListReadable: false,
        act: act,
        result: result,
        text: _refused,
        time: long,
      );
    });
  }
}
