import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/line_focus.dart';

/// The focus of each thing of one line of the copies that the panel may send it
/// to, and of the line.
final class BackupRowFocus extends LineFocus {
  /// The focus of `restaurar`, before the question.
  final FocusNode restore = FocusNode();

  /// The focus of `manter`, in the question.
  final FocusNode keep = FocusNode();

  @override
  void dispose() {
    restore.dispose();
    keep.dispose();
    super.dispose();
  }
}
