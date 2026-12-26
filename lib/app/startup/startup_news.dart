import 'package:terminasks/app/startup/startup_restore.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

/// What the app says once [opened] is on the screen, after [restored] when a
/// copy was asked for; null when there is nothing to tell.
///
/// Data that were gone matter more than the swap, which may only say that they
/// are as they were.
StatusMessage? startupNews(
  StartupReady opened, {
  required StartupRestore? restored,
}) {
  return opened.hasLostData
      ? const StatusMessage(lostDataText, kind: StatusMessageKind.failure)
      : restored?.news(today: opened.today);
}
