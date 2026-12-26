import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/line_focus.dart';

/// The focus of the lines of a panel, each one kept by the id of what the line
/// shows.
base class LineFocuses<L extends LineFocus> {
  /// Keeps lines made by [_newLine].
  LineFocuses(this._newLine);

  final L Function() _newLine;
  final Map<String, L> _lines = {};

  /// The focus of the line [id].
  L of(String id) => _lines.putIfAbsent(id, _newLine);

  /// Whether the focus is in the line [id].
  bool isIn(String id) => _lines[id]?.line.hasFocus ?? false;

  /// Whether the focus is in one of the lines.
  bool get isInLines => _lines.values.any((focus) => focus.line.hasFocus);

  /// Lets go of the line [id], which is on the screen until this frame ends.
  void forget(String id) {
    final gone = _lines.remove(id);
    WidgetsBinding.instance.addPostFrameCallback((_) => gone?.dispose());
  }

  /// Lets everything go.
  @mustCallSuper
  void dispose() {
    for (final line in _lines.values) {
      line.dispose();
    }
  }
}
