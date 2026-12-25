import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/logs/report_errors.dart';
import 'package:terminasks/data/logs/error_log.dart';

import '../../support/oracle/measured_moment.dart';

final StackTrace _stack = StackTrace.fromString('#0 here');

void main() {
  late Directory folder;
  late List<FlutterErrorDetails> console;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-report-');
    addTearDown(() => folder.deleteSync(recursive: true));
    final onFlutterError = FlutterError.onError;
    final present = FlutterError.presentError;
    final onDartError = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = onFlutterError;
      FlutterError.presentError = present;
      PlatformDispatcher.instance.onError = onDartError;
    });
    console = [];
    FlutterError.presentError = console.add;
  });

  void listen({Directory Function()? at}) {
    reportErrorsTo(
      ErrorLog(
        folder: at ?? () => folder,
        version: 'teste',
        now: () => measuredMoment,
      ),
    );
  }

  String? written() {
    final file = File('${folder.path}/erros.log');
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  /// Whether the error that nobody handled ends there, for Dart.
  bool? tellDart(Object error) {
    return PlatformDispatcher.instance.onError?.call(error, _stack);
  }

  test('what Flutter tells goes to the file and to the console', () {
    listen();
    final details = FlutterErrorDetails(
      exception: StateError('secret'),
      stack: _stack,
      library: 'widgets library',
    );

    FlutterError.reportError(details);

    expect(
      written(),
      '2026-12-24 14:36:00 · teste · StateError · widgets library\n'
      '#0 here\n\n',
    );
    expect(console, [same(details)]);
  });

  test('what Dart tells goes to the file, and on to the console', () {
    listen();

    expect(tellDart(StateError('secret')), isFalse);

    expect(written(), '2026-12-24 14:36:00 · teste · StateError\n#0 here\n\n');
  });

  test('with no file to write in, the console still gets both', () {
    listen(at: () => throw StateError('APPDATA is not set'));
    final details = FlutterErrorDetails(exception: StateError('secret'));

    FlutterError.reportError(details);

    expect(console, [same(details)]);
    expect(tellDart(StateError('secret')), isFalse);
    expect(written(), isNull);
  });

  test('the failure of a provider, already told by it, goes only to the '
      'console', () {
    listen();
    final failure = _providerFailure();
    final details = FlutterErrorDetails(exception: failure, stack: _stack);

    FlutterError.reportError(details);

    expect(console, [same(details)]);
    expect(tellDart(failure), isFalse);
    expect(written(), isNull);
  });
}

/// What Riverpod throws to who reads a provider that failed.
ProviderException _providerFailure() {
  final failing = Provider<int>((ref) => throw StateError('secret'));
  try {
    ProviderContainer.test().read(failing);
  } on ProviderException catch (failure) {
    return failure;
  }
  throw StateError('The provider did not fail.');
}
