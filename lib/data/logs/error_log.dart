import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:terminasks/data/logs/error_entry.dart';

const String _fileName = 'erros.log';
const String _previousFileName = 'erros-anterior.log';

/// The most the file has, in bytes.
const int _sizeLimit = 256 * 1024;

/// The file of what nobody expected, beside the data.
///
/// It has the kind, the code and the path in the code of each error, and never
/// its message. The same error enters once for each opening of the app.
final class ErrorLog {
  /// Creates the log of the app in this `version`, in the folder that `folder`
  /// gives, with `now` as its clock.
  ///
  /// The folder may throw: there is no log then.
  ErrorLog({required this._folder, required this._version, required this._now});

  final Directory Function() _folder;
  final String _version;
  final DateTime Function() _now;
  final Set<String> _written = {};

  /// Writes [error] with its [stack] and the [library] that told of it.
  ///
  /// It is on the disk when this returns: the app may be about to fall. It
  /// never throws.
  void write(Object error, StackTrace? stack, {String? library}) {
    try {
      // Without the library: Riverpod tells Flutter, in its own name, of the
      // same error that it tells its observers.
      final identity = errorEntry(error, stack);
      if (_written.contains(identity)) {
        return;
      }
      _append(
        '${_time()} · $_version · '
        '${errorEntry(error, stack, library: library)}\n\n',
      );
      _written.add(identity);
    } on Object {
      // There is nowhere to tell that the log itself failed, and an error in
      // here would take the place of the one that matters.
    }
  }

  void _append(String text) {
    final folder = _folder()..createSync(recursive: true);
    final file = File(p.join(folder.path, _fileName));
    if (file.existsSync() &&
        file.lengthSync() + utf8.encode(text).length > _sizeLimit) {
      file.renameSync(p.join(folder.path, _previousFileName));
    }
    file.writeAsStringSync(text, mode: FileMode.append, flush: true);
  }

  /// The clock of the computer, as `2026-12-24 14:36:05`.
  String _time() => '${_now()}'.split('.').first;
}
