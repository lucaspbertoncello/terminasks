import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/line_focus.dart';

/// The focus of each thing of one line of the routines that the list may send
/// it to, and of the line.
final class RoutineRowFocus extends LineFocus {
  /// The focus of `parar`, before the question.
  final FocusNode stop = FocusNode();

  /// The focus of `manter`, in the question.
  final FocusNode keep = FocusNode();

  @override
  void dispose() {
    stop.dispose();
    keep.dispose();
    super.dispose();
  }
}
