import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';

String get _saved =>
    'save ${exampleKey.bucket} ${exampleKey.id} ${exampleKey.secret}';

BackupsState get _noKey => drawnBackups('backupsNoKey');

void main() {
  testWidgets('has no field with a key, and `trocar a chave` shows them with '
      'the bucket written', (tester) async {
    await pumpBackupsPanel(tester, drawnBackups('backups'));
    expect(backupsPart('bucketField'), findsNothing);

    await clickPart(tester, backupsPart('change'));

    expect(fieldsOfKey(tester), [drawnBucket, '', '']);
    expect(backupsPart('change'), findsNothing);
    expect(backupsPart('forget'), findsOne);
    expect(backupsPart('cancel'), findsOne);
  });

  testWidgets('without a key there is nothing to give up nor to forget', (
    tester,
  ) async {
    await pumpBackupsPanel(tester, _noKey);

    expect(fieldsOfKey(tester), ['', '', '']);
    expect(backupsPart('cancel'), findsNothing);
    expect(backupsPart('forget'), findsNothing);
    expect(backupsPart('change'), findsNothing);
  });

  testWidgets('the panel that opens again with a key being checked has only '
      'the bucket written', (tester) async {
    await pumpBackupsPanel(
      tester,
      drawnBackups('backups').copyWith(isChecking: true),
    );

    expect(fieldsOfKey(tester), [drawnBucket, '', '']);
  });

  testWidgets('the panel that opens with a key and something wrong has the '
      'fields, and says why', (tester) async {
    await pumpBackupsPanel(
      tester,
      drawnBackups('backups')
          .copyWith(keyProblem: () => (text: 'x', field: null)),
    );

    expect(fieldsOfKey(tester), [drawnBucket, '', '']);
    expect(writtenIn(tester, backupsPart('note')), 'x.');
    expect(backupsPart('forget'), findsOne);
    expect(backupsPart('cancel'), findsOne);
    expect(backupsPart('change'), findsNothing);
  });

  for (final name in ['bucketField', 'keyIdField', 'secretField']) {
    testWidgets('Enter in $name saves what is written', (tester) async {
      final shown = await pumpBackupsPanel(tester, _noKey, isSaved: false);
      await typeKey(tester);
      await focusField(tester, backupsPart(name));

      await pressEnterInField(tester);

      expect(shown.log, [_saved]);
    });
  }

  testWidgets('a key that was not saved stays written', (tester) async {
    final shown = await pumpBackupsPanel(tester, _noKey, isSaved: false);
    await typeKey(tester);

    await clickPart(tester, backupsPart('save'));

    expect(shown.log, [_saved]);
    expect(fieldsOfKey(tester), exampleTexts);
  });

  testWidgets('a key that was accepted leaves the fields, which go away', (
    tester,
  ) async {
    final answer = Completer<bool>();
    final shown = await pumpBackupsPanel(
      tester,
      drawnBackups('backups'),
      save: ({required bucket, required id, required secret}) => answer.future,
    );
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);
    await clickPart(tester, backupsPart('save'));
    expect(fieldsOfKey(tester), exampleTexts);

    answer.complete(true);
    await tester.pumpAndSettle();

    expect(shown.log, [_saved]);
    expect(backupsPart('secretField'), findsNothing);
    expect(backupsPart('change'), findsOne);
  });

  testWidgets('a key that was accepted leaves nothing written, also where the '
      'fields stay', (tester) async {
    await pumpBackupsPanel(tester, _noKey);
    await typeKey(tester);

    await clickPart(tester, backupsPart('save'));

    expect(fieldsOfKey(tester), ['', '', '']);
  });
}
