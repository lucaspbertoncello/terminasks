import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/line_focus.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';

/// The focus of the lines of a panel, each one kept by the id of what the line
/// shows, and where it goes when a line leaves.
abstract base class LineFocuses<L extends LineFocus> {
  /// Keeps lines made by [_newLine].
  LineFocuses(this._newLine);

  final L Function() _newLine;
  final Map<String, L> _lines = {};

  /// Who gets the focus in [line], when it takes it from a line that leaves.
  @protected
  FocusNode heirNode(L line);

  /// Who gets the focus when no line is left.
  @protected
  FocusNode get emptyNode;

  /// The focus of the line [id].
  L of(String id) => _lines.putIfAbsent(id, _newLine);

  /// Whether the focus is in the line [id].
  bool isIn(String id) => _lines[id]?.line.hasFocus ?? false;

  /// Whether the focus is in one of the lines.
  bool get isInLines => _lines.values.any((focus) => focus.line.hasFocus);

  /// Who gets the focus when the line [id], one of [before], goes and [left]
  /// are the ones that stay: the next line, or the one before when it was the
  /// last, or [emptyNode] without any.
  FocusNode heirOf(
    String id, {
    required List<String> before,
    required List<String> left,
  }) {
    final heir = heirLine(id, before: before, left: left);
    return heir == null ? emptyNode : heirNode(of(heir));
  }

  /// Lets go of the lines of [before] that are not [left], passing the focus
  /// of each one to its heir, and gives the question that stays of the line
  /// that was [asked].
  String? followLines({
    required List<String> before,
    required List<String> left,
    required String? asked,
  }) {
    var question = asked;
    for (final id in before) {
      if (left.contains(id)) {
        continue;
      }
      passFocusOfLine(
        isInLine: isIn(id),
        isAsked: question == id,
        findHeir: () => heirOf(id, before: before, left: left),
      );
      if (question == id) {
        question = null;
      }
      forget(id);
    }
    return question;
  }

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
