import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../pump/pump_themed.dart';
import 'written_text.dart';

const Key _part = ValueKey('part');
const Color _red = Color(0xFFFF0000);
const Color _blue = Color(0xFF0000FF);

void main() {
  testWidgets('each stretch has the style it inherits', (tester) async {
    final runs = await _runsIn(
      tester,
      const DefaultTextStyle(
        style: TextStyle(fontSize: 13, color: _red),
        child: Text.rich(
          TextSpan(
            text: 'um ',
            children: [
              TextSpan(
                text: 'dois',
                style: TextStyle(color: _blue),
              ),
            ],
          ),
        ),
      ),
    );

    expect(runs.map((run) => run.text), ['um ', 'dois']);
    expect(runs.map((run) => run.start), [0, 3]);
    expect(runs.map((run) => run.style.color), [_red, _blue]);
    expect(runs.map((run) => run.style.fontSize), [13, 13]);
  });

  testWidgets('a component in the middle of a text takes one place', (
    tester,
  ) async {
    final runs = await _runsIn(
      tester,
      const Text.rich(
        TextSpan(
          children: [
            WidgetSpan(child: SizedBox.square(dimension: 4)),
            TextSpan(text: 'depois'),
          ],
        ),
      ),
    );

    expect(runs.single.start, 1);
  });

  testWidgets('what is in a field counts, and what is offstage does not', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'digitado');
    addTearDown(controller.dispose);
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    final runs = await _runsIn(
      tester,
      Column(
        children: [
          const Offstage(child: Text('fora')),
          EditableText(
            controller: controller,
            focusNode: focusNode,
            style: const TextStyle(fontSize: 13, color: _red),
            cursorColor: _blue,
            backgroundCursorColor: _blue,
          ),
        ],
      ),
    );

    expect(runs.single.text, 'digitado');
    expect(runs.single.style.color, _red);
  });

  testWidgets('a title counts whole, also when not all of it is shown', (
    tester,
  ) async {
    final runs = await _runsIn(
      tester,
      const TitleText(
        'comprar pão e leite',
        style: TextStyle(fontSize: 13, color: _red),
        maxLines: 1,
      ),
      width: 100,
    );

    expect(runs.single.text, 'comprar pão e leite');
    expect(runs.single.start, 0);
    expect(runs.single.style.fontSize, 13);
    expect(runs.single.style.color, _red);
  });

  testWidgets('a glyph counts as the letter it stands for, in its color, and '
      'the loop as none', (tester) async {
    final runs = await _runsIn(
      tester,
      const Column(
        children: [
          TerminalGlyph(TerminalGlyphShape.check, color: _red),
          TerminalGlyph(TerminalGlyphShape.loop, color: _blue),
        ],
      ),
    );

    expect(runs.map((run) => run.text), ['✓', '']);
    expect(runs.map((run) => run.style.color), [_red, _blue]);
    expect(runs.every((run) => run.isDrawn), isTrue);
  });

  testWidgets('a text is cut out of its stretches, whatever the spaces', (
    tester,
  ) async {
    final runs = await _runsIn(
      tester,
      const Text.rich(
        TextSpan(
          text: 'ab c',
          children: [TextSpan(text: ' de')],
        ),
      ),
    );

    final cut = cutText(runs, 'b cd');

    expect(cut.map((run) => run.text), ['b c', 'd']);
    expect(cut.map((run) => run.start), [1, 5]);
    expect(cutText(runs, 'x'), isEmpty);
    expect(cutText(runs, ' '), isEmpty);
  });
}

Future<List<WrittenRun>> _runsIn(
  WidgetTester tester,
  Widget child, {
  double width = 1920,
}) async {
  await pumpThemed(
    tester,
    KeyedSubtree(key: _part, child: child),
    physicalSize: Size(width, 1080),
  );
  return writtenRuns(tester.element(find.byKey(_part)));
}
