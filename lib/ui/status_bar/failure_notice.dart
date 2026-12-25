import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// How long the status bar says why what the person asked was not done: long
/// enough to be read by who was looking elsewhere.
const Duration failureNotice = Duration(seconds: 7);

/// Tells on the status bar what the database did not do.
extension FailureNotice on StatusMessageNotifier {
  /// Shows [text], the reason, as a failure, for [failureNotice].
  void showFailure(String text) {
    show(text, kind: StatusMessageKind.failure, duration: failureNotice);
  }
}
