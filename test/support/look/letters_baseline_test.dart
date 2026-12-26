import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../pixels/capture_pixels.dart';
import '../pump/pump_themed.dart';
import 'letters_baseline.dart';
import 'written_text.dart';

final TerminalTypography _typography = TerminalTypography(font: AppFont.geist);

void main() {
  testWidgets('is the row under the letters, wherever their text is', (
    tester,
  ) async {
    const text = Text('Correr no parque');

    expect(await _rowOf(tester, text), 17);
    expect(
      await _rowOf(
        tester,
        const Padding(padding: EdgeInsets.only(top: 5), child: text),
      ),
      22,
    );
  });

  testWidgets('is that of the first line', (tester) async {
    expect(await _rowOf(tester, const Text('Correr\nno parque')), 17);
  });

  testWidgets('is read in small letters, in a title and in a field', (
    tester,
  ) async {
    final style = _typography.title.copyWith(color: clayPalette(Tone.dark).fg);
    final controller = TextEditingController(text: 'parque');
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    expect(await _rowOf(tester, Text('parque', style: _typography.small)), 14);
    expect(await _rowOf(tester, TitleText('parque', style: style)), 17);
    expect(
      await _rowOf(
        tester,
        EditableText(
          controller: controller,
          focusNode: focusNode,
          style: style,
          cursorColor: clayPalette(Tone.dark).accent,
          backgroundCursorColor: clayPalette(Tone.dark).accent,
        ),
      ),
      17,
    );
  });

  testWidgets('is not known when no row loses more ink than the others', (
    tester,
  ) async {
    // A line in the middle, and then ink that falls the same on every row.
    expect(await _rowOf(tester, const Text('─')), isNull);
    expect(
      await _rowOf(
        tester,
        const CustomPaint(
          foregroundPainter: _Stairs(),
          child: Text('passo', style: TextStyle(color: Color(0x00000000))),
        ),
      ),
      isNull,
    );
  });

  testWidgets('is not known when something hides the foot of the letters', (
    tester,
  ) async {
    expect(
      await _rowOf(
        tester,
        const ClipRect(
          child: SizedBox(
            height: 15,
            child: OverflowBox(maxHeight: 24, child: Text('parque')),
          ),
        ),
      ),
      isNull,
    );
  });
}

/// The row on which the letters of [child] stand, at the top of a small screen.
Future<int?> _rowOf(WidgetTester tester, Widget child) async {
  await pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 200, child: child),
      ),
    ),
    physicalSize: const Size(200, 80),
  );
  final photo = await capturePixels(tester);
  return lettersBaseline(
    photo,
    writtenRuns(tester.element(find.byType(Align))).first,
  );
}

/// Each row has one pixel less than the one above it.
class _Stairs extends CustomPainter {
  const _Stairs();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = clayPalette(Tone.dark).fg;
    for (var row = 0; row < size.height; row++) {
      canvas.drawRect(
        Rect.fromLTWH(0, row.toDouble(), size.height - row, 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Stairs old) => false;
}
