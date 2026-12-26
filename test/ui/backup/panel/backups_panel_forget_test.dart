import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/look/written_pieces.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';

void main() {
  testWidgets('while a key is checked, guardar and cancelar are faint and do '
      'not answer, and esquecer does', (tester) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);
    shown.state.value = shown.state.value.copyWith(isChecking: true);
    await tester.pumpAndSettle();

    await clickPart(tester, backupsPart('save'));
    await clickPart(tester, backupsPart('cancel'));
    await focusField(tester, backupsPart('secretField'));
    await pressEnterInField(tester);

    expect(shown.log, isEmpty);
    expect(fieldsOfKey(tester), exampleTexts);
    for (final name in ['save', 'cancel']) {
      expect(
        tester.getSemantics(backupsPart(name)),
        isSemantics(isButton: true, isEnabled: false),
        reason: name,
      );
    }
    expect(writtenIn(tester, backupsPart('note')), 'conferindo no S3…');

    await clickPart(tester, backupsPart('forget'));

    expect(shown.log, ['forget']);
  });

  testWidgets('cancelar gives up, and what was typed is gone', (tester) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);

    await clickPart(tester, backupsPart('cancel'));

    expect(shown.log, ['give up']);
    expect(backupsPart('secretField'), findsNothing);

    await clickPart(tester, backupsPart('change'));

    expect(fieldsOfKey(tester), [drawnBucket, '', '']);
  });

  testWidgets('esquecer empties the fields once the key is gone, and they stay '
      'on the screen', (tester) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);

    await clickPart(tester, backupsPart('forget'));
    shown.state.value = shown.state.value.copyWith(
      bucket: const BucketWithoutKey(),
    );
    await tester.pumpAndSettle();

    expect(shown.log, ['forget']);
    expect(fieldsOfKey(tester), ['', '', '']);
    expect(backupsPart('forget'), findsNothing);
  });

  for (final (name, born) in [
    (
      'something wrong',
      drawnBackups(
        'backups',
      ).copyWith(keyProblem: () => (text: 'x', field: BucketKeyField.secret)),
    ),
    ('a key on its way', drawnBackups('backups').copyWith(isChecking: true)),
  ]) {
    testWidgets('esquecer keeps the fields that $name had opened', (
      tester,
    ) async {
      final shown = await pumpBackupsPanel(tester, born);
      await typeKey(tester);

      await clickPart(tester, backupsPart('forget'));
      // What is published before the vault answers, and then what it says.
      shown.state.value = shown.state.value.copyWith(
        isChecking: false,
        keyProblem: () => null,
      );
      await tester.pumpAndSettle();

      expect(fieldsOfKey(tester), exampleTexts);
      expect(backupsPart('change'), findsNothing);

      shown.state.value = shown.state.value.copyWith(
        keyProblem: () => (text: 'y', field: null),
      );
      await tester.pumpAndSettle();

      expect(fieldsOfKey(tester), exampleTexts);
    });
  }

  testWidgets('what was typed does not come back with Ctrl+Z after the key is '
      'forgotten', (tester) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);
    // What is typed goes to the history a while later.
    await tester.pump(const Duration(seconds: 1));
    await clickPart(tester, backupsPart('forget'));
    shown.state.value = shown.state.value.copyWith(
      bucket: const BucketWithoutKey(),
    );
    await tester.pumpAndSettle();

    for (final name in ['bucketField', 'keyIdField', 'secretField']) {
      await focusField(tester, backupsPart(name));
      await pressWithControl(tester, LogicalKeyboardKey.keyZ);
      await tester.pumpAndSettle();
    }

    expect(fieldsOfKey(tester), ['', '', '']);
  });

  testWidgets('a key that the vault did not let go keeps what is typed, and '
      'says why', (tester) async {
    const why = 'não consegui tirar do cofre do sistema';
    final shown = await pumpBackupsPanel(
      tester,
      drawnBackups('backups'),
      forget: () async => false,
    );
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);

    await clickPart(tester, backupsPart('forget'));
    shown.state.value = shown.state.value.copyWith(
      keyProblem: () => (text: why, field: null),
    );
    await tester.pumpAndSettle();

    expect(fieldsOfKey(tester), exampleTexts);
    expect(
      [
        for (final (text, color, _) in writtenPieces(
          tester,
          backupsPart('note'),
        ))
          (text, color),
      ],
      [('$why.', clayPalette(Tone.dark).red)],
    );
  });
}
