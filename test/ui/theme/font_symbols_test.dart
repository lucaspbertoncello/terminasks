import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/board/form/dialog/form_head.dart';
import 'package:terminasks/ui/notes/panel/notes_heading.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/fonts/letters_row.dart';
import '../../support/fonts/load_app_fonts.dart';
import '../../support/fonts/styles_by_line.dart';
import '../../support/pixels/ink.dart';
import '../../support/pixels/text_baselines.dart';
import '../../support/pump/pump_themed.dart';

const String _symbols = '↗ ← → ↑ ↓ ─ × ‹ › … · •';
const TextStyle _noInk = TextStyle(color: Color(0x00000000));

// What the files of each font do not have, among the symbols of the app.
const Map<AppFont, String> _lacking = {
  AppFont.roboto: '↗←→↑↓─',
  AppFont.space: '─',
  AppFont.ubuntu: '↗←→↑↓',
  AppFont.martian: '↗─',
};

/// How wide [symbol] is in [style], and the ink that it takes, at 60 px.
Future<(double, int)> _drawn(String symbol, TextStyle style) async {
  final large = style.copyWith(fontSize: 60);
  final painter = TextPainter(
    text: TextSpan(text: symbol, style: large),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return (width, await inkAsWritten(symbol, large));
}

/// How high the line of [text] is, and the row on which its letters stand.
Future<List<num>> _lineOf(TextSpan text, {StrutStyle? strut}) async {
  final painter = TextPainter(
    text: text,
    strutStyle: strut,
    textDirection: TextDirection.ltr,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return [height, ...await spanBaselines(text, strut: strut)];
}

/// An `H` in [style] and, with it, the symbols that some fonts lack. They are
/// not painted: only the letter says where the line put it.
TextSpan _besideSymbols(TextStyle style) {
  return TextSpan(
    text: 'H ',
    style: style,
    children: const [TextSpan(text: _symbols, style: _noInk)],
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    group(font.name, () {
      late TerminalTypography typography;
      setUp(() => typography = TerminalTypography(font: font));

      test('what it lacks comes from Geist Mono, in every style', () {
        final others = font == AppFont.geist ? null : [AppFont.geist.label];

        for (final style in allStyles(typography)) {
          expect(style.fontFamilyFallback, others, reason: '$style');
        }
      });

      for (final symbol in (_lacking[font] ?? '').split('')) {
        test('$symbol is the one of Geist Mono', () async {
          final (width, ink) = await _drawn(symbol, typography.body);
          final (geistWidth, geistInk) = await _drawn(
            symbol,
            TerminalTypography(font: AppFont.geist).body,
          );

          expect(width, moreOrLessEquals(geistWidth, epsilon: 0.01));
          // The place of the line may move the edge of the symbol.
          expect(ink / geistInk, moreOrLessEquals(1, epsilon: 0.02));
        });
      }

      test('a symbol moves nothing in a line of small text', () async {
        final small = typography.small;

        expect(
          await _lineOf(_besideSymbols(small)),
          await _lineOf(TextSpan(text: 'H', style: small)),
        );
      });

      test('a symbol moves nothing in a line of body text held by its '
          'strut', () async {
        final body = typography.body;

        expect(
          await _lineOf(
            _besideSymbols(body),
            strut: StrutStyle.fromTextStyle(body, forceStrutHeight: true),
          ),
          await _lineOf(TextSpan(text: 'H', style: body)),
        );
      });

      testWidgets('the letters of a key stand where today has them, and its '
          'arrows make it no taller', (tester) async {
        await pumpThemed(
          tester,
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [KeyCap('x'), KeyCap('←→')],
          ),
          font: font,
        );

        final letter = tester.getRect(find.text('x'));
        final arrows = tester.getRect(find.text('←→'));
        expect((arrows.top, arrows.height), (letter.top, letter.height));
        // Inside the border of 1 px, 2 px down.
        expect(lettersRow(tester, find.text('x'), font), 1 + 2 + 11);
      });

      testWidgets('the dash of a title does not make it higher', (
        tester,
      ) async {
        for (final titled in [
          FormHead(isNew: true, isRoutine: false, onClose: () {}),
          const PanelBox(
            boxKey: ValueKey('box'),
            title: 'atalhos',
            width: 740,
            child: SizedBox(),
          ),
          const Align(
            alignment: Alignment.topLeft,
            child: NotesHeading('notas', key: ValueKey('title')),
          ),
        ]) {
          await pumpThemed(tester, titled, font: font);

          final title = find.byKey(const ValueKey('title'));
          expect(tester.getSize(title).height, TerminalTypography.bodyLine);
        }
      });
    });
  }
}
