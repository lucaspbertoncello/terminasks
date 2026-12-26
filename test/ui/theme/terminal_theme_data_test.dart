import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

void main() {
  test('is equal when the four inputs are equal', () {
    expect(_theme(), _theme());
    expect(_theme().hashCode, _theme().hashCode);
  });

  test('is different when any of the inputs is different', () {
    expect(_theme(tone: Tone.light), isNot(_theme()));
    expect(_theme(font: AppFont.fira), isNot(_theme()));
    expect(_theme(pixelRatio: 1.25), isNot(_theme()));
    expect(_theme(isMotionReduced: true), isNot(_theme()));
  });

  test('takes the colors from the tone', () {
    for (final tone in Tone.values) {
      expect(_theme(tone: tone).tone, tone);
      expect(_theme(tone: tone).colors.bg, clayPalette(tone).bg);
      expect(
        _theme(tone: tone).tints.primaryHover,
        TerminalTints(clayPalette(tone), tone).primaryHover,
      );
    }
  });

  test('writes in the font that it is given', () {
    final theme = _theme(font: AppFont.fira);

    expect(theme.font, AppFont.fira);
    expect(theme.typography.body.fontFamily, 'Fira Code');
  });

  test('takes the metrics from the scale of the screen', () {
    expect(_theme().metrics.hairline, 1);
    expect(_theme(pixelRatio: 1.25).metrics.hairline, 0.8);
  });

  test('takes the durations from the choice of motion', () {
    expect(_theme().motion.hover, isNot(Duration.zero));
    expect(_theme(isMotionReduced: true).motion.hover, Duration.zero);
  });

  test('measures the characters with its own typography', () {
    expect(_theme().typography.small.fontSize, 13);
    expect(_theme().metrics.smallCharacter, closeTo(7.8, 0.05));
  });
}

TerminalThemeData _theme({
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return TerminalThemeData(
    tone: tone,
    font: font,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}
