import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// How long the news stay when they are not a failure.
const Duration newsNotice = Duration(seconds: 6);

/// Tells the person what happened while the data opened: the tone and the font
/// that the app does not know, why the turn of the day moved no task or how
/// many it moved, and the [news].
void tellOpening(
  WidgetRef ref, {
  required String? unknownTone,
  required String? unknownFont,
  required WriteFailure? rolloverFailure,
  required int movedCount,
  required StatusMessage? news,
}) {
  final messages = ref.read(statusMessageProvider.notifier);
  // Each one takes the place of the one before: the bar holds one message, and
  // what is unknown is still there to be told the next time.
  if (unknownTone != null) {
    messages.show(
      unknownToneText(unknownTone),
      kind: StatusMessageKind.failure,
    );
  }
  if (unknownFont != null) {
    messages.show(
      unknownFontText(unknownFont),
      kind: StatusMessageKind.failure,
    );
  }
  if (rolloverFailure != null) {
    messages.showFailure(writeFailureText(rolloverFailure));
  }
  if (movedCount > 0) {
    ref.read(toastProvider.notifier).show(rolloverNotice(movedCount));
  }
  if (news != null) {
    // After what the opening has to tell, and not in its place.
    messages.showWhenFree(
      news.text,
      kind: news.kind,
      duration: news.kind == StatusMessageKind.failure
          ? failureNotice
          : newsNotice,
    );
  }
}
