import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/note_box_area.dart';
import 'package:terminasks/ui/notes/text/note_link_area.dart';
import 'package:terminasks/ui/notes/text/note_link_painter.dart';
import 'package:terminasks/ui/notes/text/note_reading.dart';
import 'package:terminasks/ui/notes/text/note_reading_line.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/shown_lines.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The room of [pumpNoteReading], at the corner of the screen: the one of the
/// text of a note in a panel of 480 px.
const Size readingRoom = Size(479, 600);

/// What a `NoteReading` asked of who uses it.
final class ReadingCalls {
  /// The lines whose box was turned.
  final List<int> toggled = [];

  /// The numbers of the links that were opened.
  final List<int> opened = [];

  /// Where the menu of a link was asked for.
  final List<LinkPlace> menus = [];

  /// The lines that were clicked to be written, or null for the end.
  final List<int?> edited = [];
}

/// The reading of [body], in an area that scrolls as the one of the page, and
/// that writes down in [calls] what is asked.
Widget readingOf(
  String body, {
  ReadingCalls? calls,
  ScrollController? controller,
}) {
  final heard = calls ?? ReadingCalls();
  return TerminalScrollArea(
    controller: controller,
    keepsBarRoom: true,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: readingRoom.height),
      child: NoteReading(
        body: body,
        onToggle: heard.toggled.add,
        onOpenLink: heard.opened.add,
        onLinkMenu: heard.menus.add,
        onEdit: heard.edited.add,
      ),
    ),
  );
}

/// Shows [readingOf] alone in [readingRoom], ready to be captured.
Future<void> pumpNoteReading(
  WidgetTester tester,
  String body, {
  ReadingCalls? calls,
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: Align(
        alignment: Alignment.topLeft,
        child: ColoredBox(
          color: clayPalette(tone).bg1,
          child: SizedBox.fromSize(
            size: readingRoom,
            child: readingOf(body, calls: calls),
          ),
        ),
      ),
    ),
    tone: tone,
    font: font,
    physicalSize: const Size(600, 700) * pixelRatio,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}

/// The link whose word is [word].
Finder linkCalled(String word) {
  return find.byWidgetPredicate(
    (widget) => widget is NoteLinkArea && widget.word == word,
  );
}

/// What draws the link whose word is [word].
NoteLinkPainter linkPainter(WidgetTester tester, String word) {
  final drawings = find.descendant(
    of: linkCalled(word),
    matching: find.byType(CustomPaint),
  );
  return [
    for (final drawing in tester.widgetList<CustomPaint>(drawings))
      if (drawing.painter case final NoteLinkPainter painter) painter,
  ].single;
}

/// The box of the line number [line] of the note, from 0.
Finder boxOfLine(int line) {
  return find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is NoteReadingLine && widget.index == line,
    ),
    matching: find.byType(NoteBoxArea),
  );
}

/// The middle of the unit [unit] of the line number [line] of the note.
Offset letterAt(WidgetTester tester, int line, int unit) {
  return unitsAt(shownTexts(tester)[line], unit, unit + 1).single.center;
}

/// The color of the unit [unit] of the line number [line] of the note.
Color? inkAt(WidgetTester tester, int line, int unit) {
  final span = shownTexts(
    tester,
  )[line].text.getSpanForPosition(TextPosition(offset: unit));
  return span?.style?.color;
}
