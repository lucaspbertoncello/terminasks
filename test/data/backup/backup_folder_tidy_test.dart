import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';

/// The name of the common copy of this [day] of December.
String _common(int day) => '2026-12-${'$day'.padLeft(2, '0')}-081200.sqlite';

/// The name of the copy made before a restore on this [day] of December.
String _beforeRestore(int day) {
  return '2026-12-${'$day'.padLeft(2, '0')}-094000-antes-de-restaurar.sqlite';
}

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  test('without the folder, does nothing', () async {
    await place.folder.tidy();

    expect(place.copies.existsSync(), isFalse);
  });

  test('deletes the expired copies of each kind, with their '
      'journals', () async {
    final kept = [
      for (var day = 2; day <= 15; day++) ...[
        _common(day),
        _beforeRestore(day),
      ],
      '${_beforeRestore(2)}-journal',
    ];
    place.leave([
      ...kept,
      _common(1),
      _beforeRestore(1),
      '${_beforeRestore(1)}-journal',
    ]);

    await place.folder.tidy();

    expect(place.names, unorderedEquals(kept));
  });

  test('deletes what a power cut left half done', () async {
    place.leave([
      _common(24),
      '${_common(24)}-journal',
      '${_common(25)}.parcial',
      '${_common(25)}.parcial-journal',
      '${_common(23)}-journal',
    ]);

    await place.folder.tidy();

    expect(
      place.names,
      unorderedEquals([_common(24), '${_common(24)}-journal']),
    );
  });

  test('leaves alone what is not of the copies', () async {
    final others = ['fotos.zip', 'terminasks.sqlite', 'outro.sqlite-journal'];
    place.leave(others);
    final folder = '${_common(1)}.parcial';
    Directory('${place.copies.path}/$folder').createSync();

    await place.folder.tidy();

    expect(place.names, unorderedEquals([...others, folder]));
  });

  test('leaves the copy that is being written, and deletes the other half '
      'ones', () async {
    place.leave(['${_common(23)}.parcial']);

    await place.folder.put(copyNamed(_common(24)), (target) async {
      await target.writeAsString('half');
      await File('${target.path}-journal').writeAsString('undo');
      await place.folder.tidy();
      expect(
        place.names,
        unorderedEquals([
          '${_common(24)}.parcial',
          '${_common(24)}.parcial-journal',
        ]),
      );
    });

    expect(place.names, [_common(24)]);
  });

  test('a copy that ended is no longer being written', () async {
    await place.folder.put(
      copyNamed(_common(24)),
      (target) => target.writeAsString('whole'),
    );
    place.leave(['${_common(24)}.parcial']);

    await place.folder.tidy();

    expect(place.names, [_common(24)]);
  });

  test('what does not let itself be deleted stays for the next time, with its '
      'journal', () async {
    final kept = [for (var day = 3; day <= 16; day++) _common(day)];
    place.leave([
      ...kept,
      _common(1),
      _common(2),
      '${_common(2)}-journal',
      '${_common(20)}.parcial',
    ]);
    final held = place.file(_common(2)).openSync();
    addTearDown(held.closeSync);

    await place.folder.tidy();

    expect(
      place.names,
      unorderedEquals([...kept, _common(2), '${_common(2)}-journal']),
    );
  }, skip: Platform.isWindows ? null : 'only Windows holds an open file');
}
