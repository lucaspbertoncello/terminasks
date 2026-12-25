import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/pump/pump_until_done.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

/// The five of a new database take blue, cyan, violet, green and pink.
final Category _garden = Category(
  id: 'new',
  name: 'Jardim',
  color: CategoryColor.yellow,
);

Future<FormScene> _open() {
  return FormScene.of(
    [],
    overrides: [newIdProvider.overrideWithValue(() => 'new')],
  );
}

void main() {
  test('createCategory saves it with the next color and chooses it, after the '
      'writes before', () async {
    final scene = await _open();
    final before = scene.state.category;
    final ahead = Completer<void>();
    unawaited(
      scene.board.container.read(writeQueueProvider).run(() => ahead.future),
    );

    final created = scene.form.createCategory(' Jardim ');
    await pumpEventQueue();
    expect(scene.categories, hasLength(5));
    expect(scene.state.category, before);
    ahead.complete();

    expect(await created, isTrue);
    expect(scene.state.category, _garden);
    await pumpEventQueue();
    expect(scene.categories.last, _garden);
    expect(scene.board.message, isNull);
  });

  test('two categories asked in a row do not run over each other', () async {
    var made = 0;
    final scene = await FormScene.of(
      [],
      overrides: [newIdProvider.overrideWithValue(() => 'new${++made}')],
    );

    final created = await Future.wait([
      scene.form.createCategory('Jardim'),
      scene.form.createCategory('jardim'),
    ]);

    expect(created, [true, false]);
    expect(scene.board.message?.text, 'já existe uma categoria com esse nome');
  });

  for (final (name, text) in [
    ('  ', 'dê um nome à categoria'),
    ('a' * 25, 'use até 24 letras'),
    ('SAUDE', 'já existe uma categoria com esse nome'),
  ]) {
    testWidgets('the name "$name" is refused on the status bar for '
        '2,6 s', (tester) async {
      final scene = await pumpUntilDone(tester, _open);
      final before = scene.state;

      final isCreated = await pumpUntilDone(
        tester,
        () => scene.form.createCategory(name),
      );

      expect(isCreated, isFalse);
      expect(scene.state, before);
      expect(scene.categories, hasLength(5));
      expect(scene.board.message?.text, text);
      expect(scene.board.message?.kind, StatusMessageKind.failure);
      await tester.pump(const Duration(milliseconds: 2599));
      expect(scene.board.message, isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(scene.board.message, isNull);
    });
  }

  testWidgets('a category that the database refuses is told on the status bar '
      'for 7 s', (tester) async {
    final scene = await pumpUntilDone(tester, _open);
    final before = scene.state;
    await pumpUntilDone(
      tester,
      () => refuseWrites(scene.board.database, 'categories'),
    );

    final isCreated = await pumpUntilDone(
      tester,
      () => scene.form.createCategory('Jardim'),
    );

    expect(isCreated, isFalse);
    expect(scene.state, before);
    expect(scene.board.message?.text, _refused);
    expect(scene.board.message?.kind, StatusMessageKind.failure);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(scene.board.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.board.message, isNull);
  });

  test('a category is saved even when the form closes before', () async {
    final scene = await _open();

    final isCreated = await scene.closeDuring(
      () => scene.form.createCategory('Jardim'),
    );
    await pumpEventQueue();

    expect(isCreated, isTrue);
    expect(scene.categories.last, _garden);
  });
}
