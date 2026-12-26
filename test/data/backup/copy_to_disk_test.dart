import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/copy_to_disk.dart';

import '../../support/backup/data_folder.dart';

void main() {
  late File source;
  late File target;

  setUp(() {
    final folder = newDataFolder();
    source = File('${folder.path}/source')..writeAsStringSync('the copy');
    target = File('${folder.path}/target');
  });

  test('leaves only what the source has', () async {
    target.writeAsStringSync('something longer than the copy');

    await copyToDisk(source, target);

    expect(target.readAsStringSync(), 'the copy');
    expect(source.readAsStringSync(), 'the copy');
  });

  test('waits until all of it is on the disk before it lets the file '
      'go', () async {
    final written = _WatchedTarget(target);

    await copyToDisk(source, written);

    expect(written.asked, ['write', 'flush', 'close']);
  });
}

/// A file of the disk that keeps what was asked of it, once it was done.
final class _WatchedTarget extends Fake implements File {
  _WatchedTarget(this._file);

  final File _file;

  final List<String> asked = [];

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) async {
    return _WatchedAccess(await _file.open(mode: mode), asked);
  }
}

final class _WatchedAccess extends Fake implements RandomAccessFile {
  _WatchedAccess(this._opened, this._asked);

  final RandomAccessFile _opened;
  final List<String> _asked;

  @override
  Future<RandomAccessFile> writeFrom(
    List<int> buffer, [
    int start = 0,
    int? end,
  ]) async {
    await _opened.writeFrom(buffer, start, end);
    _asked.add('write');
    return this;
  }

  @override
  Future<RandomAccessFile> flush() async {
    await _opened.flush();
    _asked.add('flush');
    return this;
  }

  @override
  Future<void> close() async {
    await _opened.close();
    _asked.add('close');
  }
}
