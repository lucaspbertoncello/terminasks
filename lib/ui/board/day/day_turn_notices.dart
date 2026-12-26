import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/board/actions/roll_over.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/shared/motion/is_window_hidden.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Tells what came of the turns of the day: how many tasks went to the late
/// ones, in a toast, or why none did, on the status bar.
///
/// With the window hidden nobody would see it: it waits for the window, and of
/// two turns only the last one is told.
class DayTurnNotices {
  /// Follows the window from now on. When it is seen while a turn
  /// [isTurning], the outcome of that one takes the place of what waits.
  DayTurnNotices(this._ref, {required this.isTurning}) {
    _window = AppLifecycleListener(onShow: _tellWhatWaits);
  }

  final Ref _ref;
  late final AppLifecycleListener _window;

  /// Whether a turn is under way.
  final bool Function() isTurning;

  RollOver? _waiting;

  /// Tells the [outcome] of a turn, or keeps it until the window is seen.
  void tell(RollOver outcome) {
    if (isWindowHidden()) {
      _waiting = outcome;
      return;
    }
    _waiting = null;
    final (:moved, :failure) = outcome;
    if (failure != null) {
      _ref
          .read(statusMessageProvider.notifier)
          .showWhenFree(
            writeFailureText(failure),
            kind: StatusMessageKind.failure,
            duration: failureNotice,
          );
    }
    if (moved.isNotEmpty) {
      _ref.read(toastProvider.notifier).show(rolloverNotice(moved.length));
    }
  }

  /// Lets the window go.
  void dispose() => _window.dispose();

  void _tellWhatWaits() {
    if (_waiting case final outcome? when !isTurning()) {
      tell(outcome);
    }
  }
}
