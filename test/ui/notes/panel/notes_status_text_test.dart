import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/panel/notes_status_text.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _status = find.byType(NotesStatusText);

Future<void> _pumpStatus(
  WidgetTester tester,
  NoteSaveStatus status, {
  Tone tone = Tone.dark,
}) {
  return pumpThemed(
    tester,
    Align(alignment: Alignment.topLeft, child: NotesStatusText(status)),
    tone: tone,
  );
}

void main() {
  testWidgets('with nothing to say it takes no room', (tester) async {
    await _pumpStatus(tester, NoteSaveStatus.none);

    expect(tester.getSize(_status), Size.zero);
    expect(find.byType(Text), findsNothing);
  });

  for (final tone in Tone.values) {
    testWidgets('is small and faint, and red on a failure, in ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await _pumpStatus(tester, NoteSaveStatus.saved, tone: tone);
      expect(styleOf(tester, 'salvo')?.color, colors.fg3);
      expect(styleOf(tester, 'salvo')?.fontSize, 13);
      expect(tester.getSize(_status).height, 24);

      await _pumpStatus(tester, NoteSaveStatus.failed, tone: tone);
      expect(styleOf(tester, NoteSaveStatus.failed.text)?.color, colors.red);
    });
  }

  for (final status in NoteSaveStatus.values) {
    final isCut = status == NoteSaveStatus.failed;
    testWidgets('${status.name} has ${isCut ? 'the whole' : 'no'} text in a '
        'tooltip', (tester) async {
      await _pumpStatus(tester, status);

      expect(
        tester
            .widgetList<TerminalTooltip>(find.byType(TerminalTooltip))
            .map((tooltip) => tooltip.text),
        [if (isCut) status.text],
      );
    });
  }

  // A live region says nothing on the desktop: whoever changes the status
  // announces it, and what draws it does not.
  testWidgets('it is read as any text, with no live region', (tester) async {
    await _pumpStatus(tester, NoteSaveStatus.editing);

    expect(
      tester.getSemantics(find.text('editando…')),
      isSemantics(label: 'editando…', isLiveRegion: false),
    );
  });
}
