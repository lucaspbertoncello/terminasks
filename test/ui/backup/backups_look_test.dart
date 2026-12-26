import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/expect_copies.dart';
import '../../support/backup/sample_failures.dart';

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('looking reads the folder and sends, and makes no copy', (
    tester,
  ) async {
    final scene = await BackupScene.open();

    await scene.look(tester);

    expectCopies(scene.container, [copyOfYesterday]);
    expect(scene.answers.copies, [copyOfYesterday]);
    expect(scene.folder.written, isEmpty);
    expect(scene.folder.tidied, 0);
    expect(scene.state.isFolderUnreadable, isFalse);
  });

  testWidgets('a folder that cannot be read is known and reported, and what '
      'was known goes up', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    scene.answers.copies.clear();
    scene.folder.readFailsWith = noFolder;

    await scene.look(tester);

    expect(scene.state.isFolderUnreadable, isTrue);
    expectCopies(scene.container, [copyOfToday]);
    expect(scene.errors.errors, [noFolder]);
    expect(scene.told, isEmpty);
    expect(scene.answers.copies, [copyOfToday]);

    scene.folder.readFailsWith = null;
    await scene.look(tester);
    expect(scene.state.isFolderUnreadable, isFalse);
  });

  testWidgets('looking does not change what is wrong with the copy of the '
      'day', (tester) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;
    await scene.run(tester);

    await scene.look(tester);

    expectCopies(scene.container, [
      copyOfYesterday,
    ], problem: BackupProblem.diskFull);
    expect(scene.bucket.calls, hasLength(3));
    scene.container.dispose();
  });
}
