import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/toggle_box.dart';
import 'package:terminasks/domain/notes/lines/writing_lines.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';
import 'package:terminasks/ui/notes/text/kept_lines.dart';
import 'package:terminasks/ui/notes/text/note_line_span.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/text_areas/struck_stretches.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The text of an open note, with the addresses put away: each one is a
/// character of its own, drawn as an arrow.
class NoteTextController extends TextEditingController {
  /// Creates the text of [body], with the caret at its start: without a valid
  /// selection there would be nothing to undo.
  NoteTextController(String body) : this._(body, LinkMarks(body));

  NoteTextController._(String body, this.marks)
    : super.fromValue(
        TextEditingValue(
          text: foldLinks(body, marks),
          selection: const TextSelection.collapsed(offset: 0),
        ),
      );

  /// The address behind each mark of the text.
  final LinkMarks marks;

  // The selection of each text when it gave place to another, by the hash of
  // the text: there may be thousands of them, each one as long as a note.
  final Map<int, TextSelection> _left = {};

  // Only the lines that change are read and drawn again: a note may have
  // hundreds of them.
  final KeptLines<NoteLine> _readLines = KeptLines();
  final KeptLines<TextSpan> _drawnLines = KeptLines();
  ({String text, List<NoteLine> lines})? _read;
  ({String text, List<LinkInNote> links})? _found;
  ({String text, TerminalThemeData theme, TextSpan span})? _drawn;

  /// The text as it is saved, with each address written in full.
  String get body => unfoldLinks(text, marks);

  /// The lines of the text, as they are written.
  List<NoteLine> get lines {
    final read = _read;
    if (read != null && read.text == text) {
      return read.lines;
    }
    final lines = _readLines.of(text, _lineOf);
    _read = (text: text, lines: lines);
    return lines;
  }

  /// The links of the text, put away or written in full, in order.
  List<LinkInNote> get links {
    final found = _found;
    if (found != null && found.text == text) {
      return found.links;
    }
    final links = linksInNote(text, marks);
    _found = (text: text, links: links);
    return links;
  }

  /// What was selected in this text when it last gave place to another. Null
  /// when it never did.
  TextSelection? get lastSelection {
    final selection = _left[text.hashCode];
    return selection == null || selection.end > text.length ? null : selection;
  }

  @override
  set value(TextEditingValue newValue) {
    if (newValue.text != text) {
      _left[text.hashCode] = selection;
    }
    super.value = newValue;
  }

  /// Puts away every address, also the one in which the caret still is: the
  /// person leaves the field. For who saves the note this changes nothing.
  void foldAll() {
    final folded = foldLinks(body, marks);
    if (folded != text) {
      final caret = min(selection.extentOffset, folded.length);
      value = TextEditingValue(
        text: folded,
        selection: TextSelection.collapsed(offset: caret),
      );
    }
  }

  /// Turns the box of the line number [line], from 0. False when there is none.
  /// The caret goes to that line, for undo to show it.
  bool toggleLine(int line) {
    final turned = toggleBox(text, line);
    if (turned == null) {
      return false;
    }
    placeCaret(line: line);
    value = value.copyWith(text: turned, composing: TextRange.empty);
    return true;
  }

  /// Takes the caret to the end of the line number [line], from 0; without it,
  /// to the end of the text.
  void placeCaret({int? line}) {
    final before = line == null
        ? text
        : text.split('\n').take(line + 1).join('\n');
    selection = TextSelection.collapsed(offset: before.length);
  }

  /// The text as it looks in [theme], with the lines across what is done.
  TextSpan drawnIn(TerminalThemeData theme) {
    final drawn = _drawn;
    if (drawn != null && drawn.text == text && drawn.theme == theme) {
      return drawn.span;
    }
    if (drawn?.theme != theme) {
      _drawnLines.clear();
    }
    final style = NoteTextStyle(theme);
    final spans = _drawnLines.of(
      text,
      (line) => noteLineSpan(_lineOf(line), style),
    );
    final span = TextSpan(
      style: style.text,
      children: [
        for (final (index, line) in spans.indexed) ...[
          if (index > 0) const TextSpan(text: '\n'),
          line,
        ],
      ],
    );
    _drawn = (text: text, theme: theme, span: span);
    return span;
  }

  // What is being composed is not underlined: it looks as the rest.
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) => withoutLines(drawnIn(TerminalTheme.of(context)));

  NoteLine _lineOf(String line) => writingLines(line, marks).single;
}
