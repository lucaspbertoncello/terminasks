import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';

import '../../../support/backup/day_copies.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';

const String _coming = 'buscando a cópia…';

/// Asks for the copy that is only in the bucket, which stays on its way until
/// what this gives ends.
Future<Completer<void>> _startToFetch(
  WidgetTester tester,
  BackupsViewScene scene,
) async {
  final held = scene.backups.answers.heldCopies[copyOfYesterday] = Completer();
  await swapCopy(tester, 1);
  expect(writtenIn(tester, copyPart(1, 'where')), _coming);
  await clickPart(tester, backupsPart('change'));
  return held;
}

/// The line of a copy that comes from a bucket whose key leaves meanwhile.
void main() {
  for (final (what, change) in [
    (
      'forgotten',
      (WidgetTester tester) => clickPart(tester, backupsPart('forget')),
    ),
    (
      'changed',
      (WidgetTester tester) async {
        await typeKey(tester);
        await writeInField(tester, 'bucketField', otherKey.bucket);
        await clickPart(tester, backupsPart('save'));
      },
    ),
  ]) {
    testWidgets('with the key $what it stays while the copy comes, and then '
        'says why it was not restored', (tester) async {
      final scene = await BackupsViewScene.pumpWithKey(tester);
      final held = await _startToFetch(tester, scene);
      scene.backups.answers.copyFailsWith[copyOfYesterday] =
          const BucketUnreachable();

      await change(tester);
      expect(writtenIn(tester, copyPart(1, 'where')), _coming);

      held.complete();
      await tester.pumpAndSettle();
      expect(
        writtenIn(tester, copyPart(1, 'where')),
        'sem resposta do S3 agora',
      );
    });
  }

  testWidgets('asked for again with no key, it says that the copy is not there '
      'any more, with the focus on its `restaurar`', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    final held = await _startToFetch(tester, scene);
    scene.backups.answers.copyFailsWith[copyOfYesterday] =
        const BucketUnreachable();
    await clickPart(tester, backupsPart('forget'));
    held.complete();
    await tester.pumpAndSettle();

    await swapCopy(tester, 1);

    expect(
      writtenIn(tester, copyPart(1, 'where')),
      'esta cópia não está mais lá',
    );
    expect(hasFocus(tester, copyPart(1, 'restore')), isTrue);
  });
}
