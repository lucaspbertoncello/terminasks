import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_notes_head.dart';

final Finder _heading = find.byKey(const ValueKey('heading'));
final Finder _close = find.byKey(const ValueKey('close'));
final Finder _state = find.byKey(const ValueKey('state'));

void main() {
  testWidgets('what is said of saving ends 10 px before ×', (tester) async {
    await pumpNotesHead(tester, onBack: () {}, status: NoteSaveStatus.saved);

    expect(find.text('salvo'), findsOneWidget);
    expect(tester.getRect(_close).left - tester.getRect(_state).right, 10);
  });

  for (final (where, onBack, hasActions) in [
    ('in the note', () {}, false),
    ('beside the buttons of the list', null, true),
  ]) {
    testWidgets('a long warning is cut, and pushes nothing, $where', (
      tester,
    ) async {
      await pumpNotesHead(tester, onBack: onBack, hasActions: hasActions);
      final heading = tester.getRect(_heading);
      final close = tester.getRect(_close);

      await pumpNotesHead(
        tester,
        onBack: onBack,
        hasActions: hasActions,
        status: NoteSaveStatus.failed,
      );

      final text = NoteSaveStatus.failed.text;
      final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(styleOf(tester, text)?.color, clayPalette(Tone.dark).red);
      expect(tester.getRect(_heading), heading);
      expect(tester.getRect(_close), close);
      expect(tester.getRect(_state).left, greaterThanOrEqualTo(heading.right));

      await showTooltip(tester, tester.getCenter(_state));
      expect(find.text(text), findsNWidgets(2));
    });
  }
}
