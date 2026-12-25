import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/pixels/capture_pixels.dart';

const Color _black = Color(0xFF000000);
const Color _red = Color(0xFFFF0000);
const String _title = 'Fechar o orçamento da reforma da cozinha';
const List<double> _widths = [60, 118, 164, 283, 600];

final TextStyle _style = const TerminalTypography().title.copyWith(
  color: _black,
);

void main() {
  for (final (name, title) in [
    ('of a card', TitleText(_title, style: _style)),
    (
      'of a block',
      TitleText(_title, style: _style, maxLines: 3, splitsWords: false),
    ),
  ]) {
    testWidgets('the height of a title $name is known without drawing it', (
      tester,
    ) async {
      final drawn = <double>[];
      for (final width in _widths) {
        await tester.pumpWidget(_in(width, title));
        drawn.add(tester.getSize(_text).height);
      }

      final box = tester.renderObject<RenderBox>(_text);
      for (final (index, width) in _widths.indexed) {
        final height = drawn[index];
        expect(
          box.getDryLayout(BoxConstraints(maxWidth: width)),
          Size(width, height),
        );
        expect(box.getMinIntrinsicHeight(width), height, reason: '$width');
        expect(box.getMaxIntrinsicHeight(width), height, reason: '$width');
      }
      expect(drawn.toSet(), hasLength(greaterThan(2)));
    });
  }

  for (final (name, style) in [
    ('color', _style.copyWith(color: _red)),
    ('line across it', _style.copyWith(decoration: TextDecoration.lineThrough)),
  ]) {
    testWidgets('another $name only paints the title again', (tester) async {
      await tester.pumpWidget(_in(118, TitleText(_title, style: _style)));

      await tester.pumpWidget(
        _in(118, TitleText(_title, style: style)),
        phase: EnginePhase.build,
      );

      final box = tester.renderObject(_text);
      expect(box.debugNeedsLayout, isFalse);
      expect(box.debugNeedsPaint, isTrue);
      tester.binding.scheduleFrame();
      await tester.pump();
      await _expectSameAsNew(tester, TitleText(_title, style: style));
    });
  }

  for (final (name, title) in [
    ('text', TitleText('Pagar o cartão da loja', style: _style)),
    ('size', TitleText(_title, style: _style.copyWith(fontSize: 10))),
    ('number of lines', TitleText(_title, style: _style, maxLines: 2)),
    ('way of cutting', TitleText(_title, style: _style, splitsWords: false)),
  ]) {
    testWidgets('another $name breaks the title again', (tester) async {
      await tester.pumpWidget(_in(60, TitleText(_title, style: _style)));
      await tester.pumpWidget(_in(60, title));

      await _expectSameAsNew(tester, title, width: 60);
    });
  }

  testWidgets('another width does not measure the letters again', (
    tester,
  ) async {
    var count = 0;
    final scaler = _CountingScaler(() => count++);
    Widget titleIn(double width) => MediaQuery(
      data: MediaQueryData(textScaler: scaler),
      child: _in(width, TitleText('Pagar o cartão', style: _style)),
    );
    await tester.pumpWidget(titleIn(200));
    // The engine asks how large the letters are each time it writes them.
    final before = count;
    expect(before, isPositive);

    // The title has one line in all of them, so it is not even written again.
    await tester.pumpWidget(titleIn(210));
    final box = tester.renderObject<RenderBox>(_text);
    expect(box.size.width, 210);
    for (final width in _widths) {
      box.getMaxIntrinsicHeight(width);
    }

    expect(count, before);
  });
}

final Finder _text = find.byType(TitleText);

Widget _in(double width, Widget title) {
  return RepaintBoundary(
    key: capturedKey,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: title),
    ),
  );
}

/// Expects the screen to look as if [title] had been there from the start.
Future<void> _expectSameAsNew(
  WidgetTester tester,
  TitleText title, {
  double width = 118,
}) async {
  final changed = await capturePng(tester);
  await tester.pumpWidget(const SizedBox());

  await tester.pumpWidget(_in(width, title));

  expect(changed, await capturePng(tester));
}

/// Leaves the text as it is, and tells [_onAsked] each time it is asked.
class _CountingScaler extends TextScaler {
  const _CountingScaler(this._onAsked);

  final VoidCallback _onAsked;

  @override
  double get textScaleFactor => 1;

  @override
  double scale(double fontSize) {
    _onAsked();
    return fontSize;
  }
}
