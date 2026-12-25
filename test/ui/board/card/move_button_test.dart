import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/move_button.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/show_tooltip.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _button = find.byType(MoveButton);
final Finder _arrow = find.byType(TerminalGlyph);
final _colors = clayPalette(Tone.dark);

void main() {
  for (final (to, name) in [
    (TaskStatus.doing, 'iniciar'),
    (TaskStatus.done, 'concluir'),
  ]) {
    testWidgets('the one that goes to ${to.label} says $name, and only the '
        'arrow when narrow', (tester) async {
      await _pump(tester, to: to);
      expect(find.text(name), findsOneWidget);
      expect(_arrow, findsOneWidget);

      await _pump(tester, to: to, isNarrow: true);
      expect(find.text(name), findsNothing);
      expect(_arrow, findsOneWidget);
      expect(tester.getSize(_button), const Size(27, 28));
      expect(_arrowOf(tester).shape, TerminalGlyphShape.forward);
    });
  }

  for (final to in [TaskStatus.doing, TaskStatus.done]) {
    testWidgets('its tooltip tells the key: ${to.label}', (tester) async {
      await _pump(tester, to: to);

      await showTooltip(tester, tester.getCenter(_button));

      expect(find.text('mover para ${to.label} (shift + →)'), findsOneWidget);
    });
  }

  testWidgets('it has corners of 4, which the focus ring follows', (
    tester,
  ) async {
    await _pump(tester);

    final box = tester.widget<DecoratedBox>(
      find.descendant(of: _button, matching: find.byType(DecoratedBox)),
    );
    expect(
      (box.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(4),
    );
    expect(tester.widget<Pressable>(find.byType(Pressable)).cornerRadius, 4);
  });

  testWidgets('under the mouse it takes the accent in 140 ms and the arrow '
      'goes 3 px in 200', (tester) async {
    await _pump(tester);
    final start = tester.getTopLeft(_arrow);
    final size = tester.getSize(_button);
    expect(groundOf(tester, _button), isNull);

    await (await addMouse(tester)).moveTo(tester.getCenter(_button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final onTheWay = tester.getTopLeft(_arrow).dx - start.dx;
    expect(onTheWay, inExclusiveRange(1.5, 3));
    expect(groundOf(tester, _button), isNot(_colors.accent));

    await tester.pump(const Duration(milliseconds: 81));
    expect(groundOf(tester, _button), _colors.accent);
    expect(styleOf(tester, 'iniciar')!.color, _colors.onAccent);
    expect(_arrowOf(tester).color, _colors.onAccent);
    expect(tester.getTopLeft(_arrow).dx - start.dx, lessThan(3));

    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(_arrow) - start, const Offset(3, 0));
    expect(tester.getSize(_button), size);
  });

  testWidgets('with reduced motion it changes at once', (tester) async {
    await _pump(tester, isMotionReduced: true);
    final start = tester.getTopLeft(_arrow);

    await (await addMouse(tester)).moveTo(tester.getCenter(_button));
    await tester.pump();

    expect(groundOf(tester, _button), _colors.accent);
    expect(tester.getTopLeft(_arrow) - start, const Offset(3, 0));
  });
}

GlyphPainter _arrowOf(WidgetTester tester) {
  final drawing = tester.widget<CustomPaint>(
    find.descendant(of: _arrow, matching: find.byType(CustomPaint)),
  );
  return drawing.painter! as GlyphPainter;
}

/// Shows the button in the middle of the screen, away from the mouse.
Future<void> _pump(
  WidgetTester tester, {
  TaskStatus to = TaskStatus.doing,
  bool isNarrow = false,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    Align(
      child: MoveButton(to: to, isNarrow: isNarrow, onPressed: () {}),
    ),
    physicalSize: const Size(401, 400),
    isMotionReduced: isMotionReduced,
  );
}
