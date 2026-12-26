import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/shell/finish_writes.dart';

import '../../support/notes/note_writes_scene.dart';
import '../../support/pump/pump_until_done.dart';

void main() {
  testWidgets('with nothing ever saved, it ends at once and starts '
      'nothing', (tester) async {
    final container = ProviderContainer.test();

    await pumpUntilDone(tester, () => finishWrites(container));

    expect(container.read(writeQueueProvider.exists), isFalse);
    expect(container.read(noteWritesProvider.exists), isFalse);
  });

  testWidgets('waits for the last write, and for 2 s at most', (tester) async {
    final container = ProviderContainer.test();
    final queue = container.read(writeQueueProvider);
    var ends = 0;
    final write = Completer<void>();
    unawaited(queue.run(() => write.future));
    unawaited(finishWrites(container).then((_) => ends++));
    await tester.pump(const Duration(milliseconds: 500));
    expect(ends, 0);
    write.complete();
    await tester.pump();
    expect(ends, 1);

    unawaited(queue.run(() => Completer<void>().future));
    unawaited(finishWrites(container).then((_) => ends++));
    await tester.pump(const Duration(milliseconds: 1999));
    expect(ends, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(ends, 2);
  });

  testWidgets('what was just written in a note is saved too, with no queue '
      'before it', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.writes.change('gifts', body: 'um livro');
    expect(scene.container.read(writeQueueProvider.exists), isFalse);

    await pumpUntilDone(tester, () => finishWrites(scene.container));

    expect(scene.writes.waiting('gifts'), isNull);
    expect((await scene.saved('gifts')).body, 'um livro');
  });
}
