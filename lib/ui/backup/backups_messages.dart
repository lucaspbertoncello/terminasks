import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Says on the status bar what happens to the copies by itself. It waits for
/// the message that is there to leave.
final class BackupsMessages {
  /// Creates who says it, with nothing said since the app opened.
  BackupsMessages(this._ref);

  static const Duration _noKeyNotice = Duration(seconds: 6);

  final Ref _ref;
  final Set<String> _told = {};

  /// Says [text], a failure and its reason, once for each opening of the app.
  void tellFailure(String text) {
    if (_told.add(text)) {
      _ref
          .read(statusMessageProvider.notifier)
          .showWhenFree(
            text,
            kind: StatusMessageKind.failure,
            duration: failureNotice,
          );
    }
  }

  /// Says that the copy that was just made stays only in this computer.
  void tellNoKey() {
    _ref
        .read(statusMessageProvider.notifier)
        .showWhenFree(noBucketKeyText, duration: _noKeyNotice);
  }
}
