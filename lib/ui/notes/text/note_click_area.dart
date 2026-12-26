import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_line_area.dart';
import 'package:terminasks/ui/shared/pressable/tap_inside.dart';

/// Hears the clicks of a note that is read, but for the ones on a link or on a
/// box. The screen reader has the lines, and nothing to press here.
class NoteClickArea extends StatefulWidget {
  /// Creates it around the lines, which are [child].
  const NoteClickArea({required this.onEdit, required this.child, super.key});

  /// Called with the line in whose letters the mouse went down and came up; or
  /// with none, when it did so in the void or went from one to another.
  final void Function(int? line) onEdit;

  /// The lines of the note, and the void around them.
  final Widget child;

  @override
  State<NoteClickArea> createState() => _NoteClickAreaState();
}

class _NoteClickAreaState extends State<NoteClickArea> {
  int? _pressed;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.text,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {TapGestureRecognizer: _click},
        child: widget.child,
      ),
    );
  }

  GestureRecognizerFactory get _click => tapInside(
    context,
    onTapDown: (details) => _pressed = _lineAt(details.globalPosition),
    (details) {
      final line = _lineAt(details.globalPosition);
      widget.onEdit(line == _pressed ? line : null);
    },
  );

  int? _lineAt(Offset position) {
    final box = context.findRenderObject();
    return box is RenderBox ? NoteLineArea.lineAt(box, position) : null;
  }
}
