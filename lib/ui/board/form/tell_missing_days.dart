import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Tells on the status bar that the days to repeat on are to be chosen and none
/// is marked.
void tellMissingDays(Ref ref) {
  ref
      .read(statusMessageProvider.notifier)
      .show(missingDaysText, kind: StatusMessageKind.failure);
}
