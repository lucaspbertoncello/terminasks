import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// What tells the letters of a line from the void around them.
typedef _LineMark = ({int noteLine});

/// Under the letters of a line of a note, tells who asks which line it is.
class NoteLineArea extends StatelessWidget {
  /// Creates the area of the line number [line], from 0.
  const NoteLineArea(this.line, {super.key});

  /// The number of the line in the note.
  final int line;

  /// The line whose letters are at [position] of the window, among the ones in
  /// [box]. Null when there is none.
  static int? lineAt(RenderBox box, Offset position) {
    final found = BoxHitTestResult();
    box.hitTest(found, position: box.globalToLocal(position));
    return found.path
        .map((entry) => entry.target)
        .whereType<RenderMetaData>()
        .map((target) => target.metaData)
        .whereType<_LineMark>()
        .firstOrNull
        ?.noteLine;
  }

  @override
  Widget build(BuildContext context) {
    return MetaData(
      metaData: (noteLine: line),
      behavior: HitTestBehavior.opaque,
      child: const SizedBox.expand(),
    );
  }
}
