import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:terminasks/data/logs/report_error_provider.dart';

/// How a stack names a place in the code of the app.
const String _ownCode = 'package:terminasks/';

/// Tells of each provider that fails, which is how a read that failed ends.
final class ProviderFailures extends ProviderObserver {
  /// Creates the observer, which tells `report`.
  const ProviderFailures(this._report);

  final ReportError _report;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    // The failure of another provider, which was told when that one failed.
    if (error is! ProviderException) {
      _report(error, _named(context.provider.runtimeType, stackTrace));
    }
  }

  /// The [stack], below the kind of the [provider] when it never goes through
  /// the app: a read that the database refuses starts and ends inside drift,
  /// and every one of them would look the same.
  ///
  /// Only the kind: the name of a provider has what was asked of it.
  StackTrace _named(Type provider, StackTrace stack) {
    final path = '$stack';
    return path.contains(_ownCode)
        ? stack
        : StackTrace.fromString('$provider\n$path');
  }
}
