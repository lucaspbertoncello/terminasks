import 'dart:ui';

import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/due_text.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

/// The colors of a card, which tell how its task stands before the deadline.
final class TaskCardColors {
  /// The ones of a task that stands as [_kind], among [_colors].
  const TaskCardColors(this._colors, this._kind);

  final TerminalColors _colors;
  final DueKind _kind;

  bool get _isDone => _kind == DueKind.done;
  bool get _isSkipped => _kind == DueKind.skipped;
  bool get _isPast => _kind == DueKind.late || _kind == DueKind.over;

  /// The title.
  Color get title {
    return switch (_kind) {
      DueKind.done => _colors.fg3,
      DueKind.skipped => _colors.fg2,
      _ => _colors.fg,
    };
  }

  /// The description, without the mark before it.
  Color get description => _isDone ? _colors.fg3 : _colors.fg2;

  /// The box: under the mouse, only one that tells nothing changes.
  Color box({required bool isHovered}) {
    if (_isDone) {
      return _colors.green;
    }
    if (_isPast) {
      return _colors.red;
    }
    return isHovered && !_isSkipped ? _colors.fg : _colors.fg3;
  }

  /// A part of the due line.
  Color due(DueTextKind part) {
    return switch (part) {
      DueTextKind.overtime => _colors.red,
      DueTextKind.countdown => _colors.fg,
      _ when _isPast => _colors.red,
      DueTextKind.relative => _colors.fg3,
      DueTextKind.plain => _isDone || _isSkipped ? _colors.fg3 : _colors.fg2,
    };
  }
}
