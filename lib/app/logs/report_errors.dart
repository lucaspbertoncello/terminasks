import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:terminasks/data/logs/error_log.dart';

/// Writes in [log] what Flutter and Dart say that nobody handled. All of it
/// still goes to the console.
void reportErrorsTo(ErrorLog log) {
  void write(Object error, StackTrace? stack, {String? library}) {
    // The failure of a provider, which its observer already told.
    if (error is! ProviderException) {
      log.write(error, stack, library: library);
    }
  }

  FlutterError.onError = (details) {
    write(details.exception, details.stack, library: details.library);
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    write(error, stackTrace);
    // Not handled here: it goes on to the console.
    return false;
  };
}
