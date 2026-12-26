import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/empty_column_note.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/pump/pump_themed.dart';

/// The lines that Chrome makes of each text in a note this wide, with the style
/// of today's app.
const Map<int, List<String>> _chromeLines = {
  // The narrowest column.
  230: [
    '~ nada atrasado. o que|vencer sem ser feito|chega aqui no dia|seguinte.',
    '~ nada planejado. aperte|n para criar.',
    '~ arraste para cá, ou|shift + → numa tarefa.',
    '~ o que você concluir|aparece aqui.',
    '~ nada aqui com|esse filtro.',
    '~ não deu para ler as|tarefas agora.',
  ],
  // Three columns in the smallest window.
  287: [
    '~ nada atrasado. o que vencer|sem ser feito chega aqui no|dia seguinte.',
    '~ nada planejado. aperte n|para criar.',
    '~ arraste para cá, ou shift + →|numa tarefa.',
    '~ o que você concluir|aparece aqui.',
    '~ nada aqui com esse filtro.',
    '~ não deu para ler as|tarefas agora.',
  ],
  442: [
    '~ nada atrasado. o que vencer sem ser feito|chega aqui no dia seguinte.',
    '~ nada planejado. aperte n para criar.',
    '~ arraste para cá, ou shift + → numa tarefa.',
    '~ o que você concluir aparece aqui.',
    '~ nada aqui com esse filtro.',
    '~ não deu para ler as tarefas agora.',
  ],
};

void main() {
  setUpAll(loadAppFonts);

  final texts = [
    for (final status in TaskStatus.values)
      emptyColumnText(status, isFiltered: false),
    emptyColumnText(TaskStatus.todo, isFiltered: true),
    readFailureText,
  ];

  for (final MapEntry(key: width, value: lines) in _chromeLines.entries) {
    testWidgets('in $width px, its lines break as in the app of today', (
      tester,
    ) async {
      final found = <String>[];
      for (final text in texts) {
        await pumpThemed(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width.toDouble(),
              child: EmptyColumnNote(text),
            ),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.byType(RichText),
        );
        final written = paragraph.text.toPlainText();
        found.add(written.replaceAll('\n', '|'));
        // None of them is broken again by the drawing.
        expect(
          tester.getSize(find.byType(EmptyColumnNote)),
          Size(width.toDouble(), 4 + 24.0 * written.split('\n').length),
          reason: text,
        );
      }

      expect(found, lines);
    });
  }

  for (final font in AppFont.values) {
    testWidgets('the arrow makes no line higher, in ${font.name}', (
      tester,
    ) async {
      final text = emptyColumnText(TaskStatus.doing, isFiltered: false);
      // In one line, and broken after the arrow.
      for (final (width, lines) in [(600.0, 1), (330.0, 2)]) {
        await pumpThemed(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: EmptyColumnNote(text)),
          ),
          font: font,
        );

        expect(
          tester.getSize(find.byType(EmptyColumnNote)).height,
          4 + 24.0 * lines,
        );
      }
    });
  }

  testWidgets('the screen reader hears only what it says', (tester) async {
    await pumpThemed(tester, const EmptyColumnNote(readFailureText));

    expect(find.semantics.byLabel(readFailureText), findsOne);
  });
}
