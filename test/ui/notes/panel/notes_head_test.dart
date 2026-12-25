import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_notes_head.dart';

final Finder _head = find.byType(NotesHead);
final Finder _heading = find.byKey(const ValueKey('heading'));
final Finder _back = find.byKey(const ValueKey('back'));
final Finder _close = find.byKey(const ValueKey('close'));
final Finder _state = find.byKey(const ValueKey('state'));

/// The label of what has the focus.
String _focused(WidgetTester tester) {
  return tester
      .getSemantics(
        find.byElementPredicate((element) {
          return element == FocusManager.instance.primaryFocus?.context;
        }),
      )
      .label;
}

void main() {
  testWidgets('is 48 px high, with a line below it', (tester) async {
    await pumpNotesHead(tester);

    expect(tester.getSize(_head), const Size(479, 48));
    final photo = await capturePixels(tester);
    expect(photo.at(100, 47), clayPalette(Tone.dark).line);
    expect(photo.at(100, 46).a, 0);
  });

  testWidgets('the dash before the title is faint and regular', (tester) async {
    await pumpNotesHead(tester);

    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: _heading, matching: find.byType(RichText)),
    );
    final dash = paragraph.text.getSpanForPosition(
      const TextPosition(offset: 0),
    );
    expect(dash?.toPlainText(), '─ ');
    expect(dash?.style?.color, clayPalette(Tone.dark).line2);
    expect(dash?.style?.fontWeight, FontWeight.w400);
    expect(
      tester.getSemantics(_heading),
      isSemantics(label: 'notas', isHeader: true),
    );
  });

  testWidgets('without a way back there is no button for it', (tester) async {
    await pumpNotesHead(tester);

    expect(_back, findsNothing);
    expect(tester.getRect(_heading).left, 16);
  });

  testWidgets('the way back comes first, 10 px from the side', (tester) async {
    var backs = 0;
    await pumpNotesHead(tester, onBack: () => backs++);

    expect(tester.getRect(_back), const Rect.fromLTWH(10, 10, 28, 28));
    expect(tester.getRect(_heading).left, 48);
    expect(
      tester.getSemantics(_back),
      isSemantics(label: 'Voltar à lista', isButton: true),
    );
    await tester.tap(_back, kind: PointerDeviceKind.mouse);
    expect(backs, 1);
  });

  testWidgets('× closes the panel, 8 px from the side', (tester) async {
    var closes = 0;
    await pumpNotesHead(tester, onClose: () => closes++);

    expect(tester.getRect(_close), const Rect.fromLTWH(443, 10, 28, 28));
    expect(
      tester.getSemantics(_close),
      isSemantics(label: 'Fechar as notas', isButton: true),
    );
    await tester.tap(_close, kind: PointerDeviceKind.mouse);
    expect(closes, 1);
  });

  testWidgets('the buttons keep 6 px between them and 10 from ×', (
    tester,
  ) async {
    await pumpNotesHead(tester, hasActions: true);

    final note = tester.getRect(find.byKey(const ValueKey('newNote')));
    final folder = tester.getRect(find.byKey(const ValueKey('newFolder')));
    expect(folder.left - note.right, 6);
    expect(tester.getRect(_close).left - folder.right, 10);
  });

  testWidgets('Tab goes from the way back to the buttons and to ×', (
    tester,
  ) async {
    await pumpNotesHead(tester, onBack: () {}, hasActions: true);

    final labels = <String>[];
    for (var press = 0; press < 4; press++) {
      await pressTab(tester);
      labels.add(_focused(tester));
    }

    expect(labels, ['Voltar à lista', '+ nota', '+ pasta', 'Fechar as notas']);
  });

  testWidgets('its boxes fill whole pixels at 1.25', (tester) async {
    await pumpNotesHead(
      tester,
      onBack: () {},
      status: NoteSaveStatus.editing,
      width: 480,
      pixelRatio: 1.25,
    );

    expectWholePixels([
      for (final part in [_head, _back, _heading, _state, _close])
        tester.getRect(part),
    ], 1.25);
  });

  testWidgets('Enter on × closes', (tester) async {
    var closes = 0;
    await pumpNotesHead(tester, onClose: () => closes++);

    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(closes, 1);
  });
}
