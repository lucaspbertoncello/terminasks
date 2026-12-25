import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/list/folder_caret.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../../support/pump/pump_notes_list.dart';

final Finder _caret = find.descendant(
  of: find.byKey(const ValueKey('folder:house')),
  matching: find.byKey(const ValueKey('caret')),
);

/// The room that the arrow takes, turned as it is.
Rect _room(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(_caret);
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

double _turns(WidgetTester tester) {
  return tester
      .widget<RotationTransition>(
        find.ancestor(of: _caret, matching: find.byType(RotationTransition)),
      )
      .turns
      .value;
}

void main() {
  testWidgets('points down when open and to the right, 1 px lower, when shut', (
    tester,
  ) async {
    await pumpNotesList(tester);
    expect(_turns(tester), 0.125);
    final open = _room(tester);
    expect(open.width, moreOrLessEquals(6 * sqrt2, epsilon: 0.01));

    await pumpNotesList(tester, folded: {'house'});
    await tester.pumpAndSettle();

    expect(_turns(tester), -0.125);
    expect(_room(tester).top, open.top + 1);
  });

  testWidgets('turns in 200 ms, with the curve of what changes place', (
    tester,
  ) async {
    await pumpNotesList(tester);

    await pumpNotesList(tester, folded: {'house'});
    await tester.pump(const Duration(milliseconds: 100));
    const motion = TerminalMotion(isReduced: false);
    final half = 0.125 - 0.25 * motion.glide.transform(0.5);
    expect(_turns(tester), moreOrLessEquals(half, epsilon: 0.001));
    // The curve arrives early, and just before the end it is not there yet.
    await tester.pump(const Duration(milliseconds: 90));
    expect(_turns(tester), greaterThan(-0.125));
    await tester.pump(const Duration(milliseconds: 10));

    expect(_turns(tester), -0.125);
  });

  testWidgets('turns at once with reduced motion', (tester) async {
    await pumpNotesList(tester, isMotionReduced: true);

    await pumpNotesList(tester, folded: {'house'}, isMotionReduced: true);
    await tester.pump();

    expect(_turns(tester), -0.125);
  });

  testWidgets('is two sides of a square, 1.5 px thick as the browser has it', (
    tester,
  ) async {
    await pumpNotesList(tester);

    final drawing = find.descendant(
      of: find.byType(FolderCaret).first,
      matching: find.byType(CustomPaint),
    );
    expect(tester.getSize(drawing), const Size(6, 6));
    expect(
      drawing,
      paints..path(
        color: clayPalette(Tone.dark).fg3,
        includes: const [Offset(5.5, 1), Offset(1, 5.5), Offset(5.5, 5.5)],
        excludes: const [Offset(4.5, 1), Offset(1, 4.5), Offset(2, 2)],
      ),
    );
  });
}
