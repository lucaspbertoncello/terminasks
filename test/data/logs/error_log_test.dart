import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/logs/error_log.dart';

final DateTime _moment = DateTime(2026, 12, 24, 14, 36, 5, 789);
final StackTrace _stack = StackTrace.fromString('#0 here');
const String _entry = '2026-12-24 14:36:05 · 1.2.0 · StateError\n#0 here\n\n';
const int _limit = 256 * 1024;

void main() {
  late Directory folder;
  late File current;
  late File previous;

  setUp(() {
    final parent = Directory.systemTemp.createTempSync('terminasks-log-');
    addTearDown(() => parent.deleteSync(recursive: true));
    // Not there yet, as in the first opening.
    folder = Directory('${parent.path}/data');
    current = File('${folder.path}/erros.log');
    previous = File('${folder.path}/erros-anterior.log');
  });

  ErrorLog newLog({Directory Function()? at, DateTime Function()? now}) {
    return ErrorLog(
      folder: at ?? () => folder,
      version: '1.2.0',
      now: now ?? () => _moment,
    );
  }

  test('writes the time, the version and the error, in a folder that was not '
      'there', () {
    newLog().write(StateError('secret'), _stack);

    expect(current.readAsStringSync(), _entry);
    expect(previous.existsSync(), isFalse);
  });

  test('writes the library that told of the error', () {
    newLog().write(StateError('secret'), _stack, library: 'widgets');

    expect(
      current.readAsStringSync(),
      '2026-12-24 14:36:05 · 1.2.0 · StateError · widgets\n#0 here\n\n',
    );
  });

  test('each error goes below the ones before, with a time of its own', () {
    var now = _moment;
    final log = newLog(now: () => now)..write(StateError('secret'), _stack);
    now = DateTime(2027, 1, 2, 3, 4, 5);
    log.write(ArgumentError('secret'), null);

    expect(
      current.readAsStringSync(),
      '${_entry}2027-01-02 03:04:05 · 1.2.0 · ArgumentError\n\n',
    );
  });

  test('the same error enters once, whatever the time, the message and the '
      'library', () {
    var now = _moment;
    final log = newLog(now: () => now)..write(StateError('one'), _stack);
    now = now.add(const Duration(minutes: 1));
    log
      ..write(StateError('one'), _stack)
      ..write(StateError('other'), _stack, library: 'riverpod');

    expect(current.readAsStringSync(), _entry);
  });

  test('the same kind of error from another place enters too', () {
    newLog()
      ..write(StateError('secret'), _stack)
      ..write(StateError('secret'), StackTrace.fromString('#0 there'));

    expect(current.readAsStringSync(), contains('#0 here'));
    expect(current.readAsStringSync(), contains('#0 there'));
  });

  test('the same error enters again when the app opens again', () {
    newLog().write(StateError('secret'), _stack);
    newLog().write(StateError('secret'), _stack);

    expect(current.readAsStringSync(), '$_entry$_entry');
  });

  group('with a file near 256 KB', () {
    final entrySize = utf8.encode(_entry).length;

    void fill(int size) {
      folder.createSync();
      current.writeAsStringSync('x' * size);
      previous.writeAsStringSync('older');
    }

    test('what still fits goes in it', () {
      fill(_limit - entrySize);

      newLog().write(StateError('secret'), _stack);

      expect(current.lengthSync(), _limit);
      expect(previous.readAsStringSync(), 'older');
    });

    test('what does not fit starts a new one, and the old one takes the place '
        'of the previous', () {
      fill(_limit - entrySize + 1);

      newLog().write(StateError('secret'), _stack);

      expect(current.readAsStringSync(), _entry);
      expect(previous.readAsStringSync(), 'x' * (_limit - entrySize + 1));
    });
  });

  group('nothing happens, and the next error is still written,', () {
    test('when the system does not say where the folder is', () {
      var isMissing = true;
      final log = newLog(
        at: () => isMissing ? throw StateError('APPDATA is not set') : folder,
      )..write(StateError('secret'), _stack);
      expect(folder.existsSync(), isFalse);

      isMissing = false;
      log.write(StateError('secret'), _stack);
      expect(current.readAsStringSync(), _entry);
    });

    test('when the folder cannot be created', () {
      // A plain file, where the folder would be.
      final file = File(folder.path)..createSync();
      final log = newLog()..write(StateError('secret'), _stack);
      expect(file.lengthSync(), 0);

      file.deleteSync();
      log.write(StateError('secret'), _stack);
      expect(current.readAsStringSync(), _entry);
    });

    test('when the file does not open', () {
      final held = Directory(current.path)..createSync(recursive: true);
      final log = newLog()..write(StateError('secret'), _stack);

      held.deleteSync();
      log.write(StateError('secret'), _stack);
      expect(current.readAsStringSync(), _entry);
    });

    test('when the previous file cannot be replaced', () {
      final held = Directory(previous.path)..createSync(recursive: true);
      final full = 'x' * _limit;
      current.writeAsStringSync(full);
      final log = newLog()..write(StateError('secret'), _stack);
      expect(current.readAsStringSync(), full);

      held.deleteSync();
      log.write(StateError('secret'), _stack);
      expect(current.readAsStringSync(), _entry);
      expect(previous.readAsStringSync(), full);
    });
  });
}
