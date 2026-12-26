import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs [act] and calls [beforeRename] with the two paths of each file that is
/// about to get another name. What it throws is thrown in the place of the
/// change, which is then not made.
///
/// Only the files that [act] itself creates are watched.
Future<T> watchRenames<T>(
  Future<T> Function() act, {
  required void Function(String from, String to) beforeRename,
}) {
  return IOOverrides.runZoned(
    act,
    createFile: (path) => _WatchedFile(
      // Out of here, or it would ask for a watched file again.
      Zone.root.run(() => File(path)),
      beforeRename,
    ),
  );
}

/// A file of the disk that says when it is about to change its name.
final class _WatchedFile extends Fake implements File {
  _WatchedFile(this._file, this._beforeRename);

  final File _file;
  final void Function(String from, String to) _beforeRename;

  @override
  String get path => _file.path;

  @override
  Directory get parent => _file.parent;

  @override
  Future<bool> exists() => _file.exists();

  @override
  Stream<List<int>> openRead([int? start, int? end]) {
    return _file.openRead(start, end);
  }

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) {
    return _file.open(mode: mode);
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) => _file.delete();

  @override
  Future<File> rename(String newPath) async {
    _beforeRename(path, newPath);
    return _file.rename(newPath);
  }
}
