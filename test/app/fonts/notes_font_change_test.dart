import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/font/font_provider.dart';

import '../../support/fakes/fake_link_opener.dart';
import '../../support/fonts/load_app_fonts.dart';
import '../../support/input/click_on.dart';
import '../../support/input/write_in_note.dart';
import '../../support/look/written_text.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_note_page.dart';
import '../../support/pump/pump_note_reading.dart';
import '../../support/pump/pump_note_text.dart';
import '../../support/pump/pump_writing.dart';

/// Its letters are wider than those of Geist Mono, and move everything.
const AppFont _other = AppFont.martian;

const String _body = 'primeira linha\nver a [planta]($exampleAddress) da casa';

/// The fonts in which the text of the open note is written.
Set<String?> _fontsOfNote(WidgetTester tester) => {
  for (final run in writtenRuns(tester.element(noteTextPlace)))
    if (!run.isDrawn) run.style.fontFamily,
};

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a note that is read goes to the other font, and a click on its '
      'link still opens it', (tester) async {
    await pumpNoteText(tester, _body);
    expect(_fontsOfNote(tester), {AppFont.geist.label});
    final before = tester.getRect(linkCalled('planta'));

    // The panel has its own keys: the command line opens from the board.
    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapTimeout);
    await runCommand(tester, 'fonte martian');

    expect(_fontsOfNote(tester), {_other.label});
    expect(tester.getRect(linkCalled('planta')).left, greaterThan(before.left));
    await clickOn(tester, linkCalled('planta'));
    expect(tester.container().read(fakeLinkOpenerProvider).opened, [
      exampleAddress,
    ]);
  }, variant: onWindows);

  testWidgets('the caret in the middle of a note that is written stays at the '
      'same letter', (tester) async {
    await pumpWriting(tester, _body);
    // The caret is before the `a` of `casa`.
    final place = noteFieldText(tester).text.indexOf('asa');
    noteFieldText(tester).selection = TextSelection.collapsed(offset: place);
    await tester.pump();

    // While a note is written nothing opens the command line: `:` is a letter.
    await tester.container().read(fontProvider.notifier).use(_other);
    await settleLayer(tester);

    expect(isInField(tester), isTrue);
    expect(_fontsOfNote(tester), {_other.label});
    expect(
      noteFieldText(tester).selection,
      TextSelection.collapsed(offset: place),
    );
    await typeInNote(tester, 'x');
    expect(shownInNote(tester), contains('da cxasa'));
    await letSave(tester);
  }, variant: onWindows);
}
