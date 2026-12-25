import 'package:flutter/scheduler.dart';

/// Runs something right before the next frame is built, once, however many
/// times it is asked for until then: what lasted less than a frame was never
/// seen, and nothing moves from it.
class BeforeFrame {
  /// Creates it for [_run], which finds the window as it was last drawn.
  BeforeFrame(this._run);

  final VoidCallback _run;
  int? _request;

  /// Asks for the run. It is at once when the frame is already being built, or
  /// when none comes because the window is hidden.
  void ask() {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks ||
        !scheduler.framesEnabled) {
      cancel();
      _run();
      return;
    }
    _request ??= scheduler.scheduleFrameCallback((_) {
      _request = null;
      _run();
    });
  }

  /// Gives up on the run that was asked for.
  void cancel() {
    if (_request case final request?) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(request);
      _request = null;
    }
  }
}
