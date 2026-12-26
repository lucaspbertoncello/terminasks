import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_failure_copies.dart';
import '../../support/pump/pump_themed.dart';

const String _title = 'não consegui abrir os seus dados';
const String _untouched = 'nada foi apagado nem gravado por cima.';
const String _whereItIs = '$_untouched o arquivo está em:';
const String _location = '/home/someone/terminasks/terminasks.sqlite';
const String _reason = 'outro programa está usando o arquivo';

final Finder _close = failureButton('fechar');

StartupFailureScreen _screen({
  String? location = _location,
  String reason = _reason,
  bool isLoading = false,
  VoidCallback onRetry = _ignore,
  VoidCallback onClose = _ignore,
}) {
  return StartupFailureScreen(
    location: location,
    reason: reason,
    isLoading: isLoading,
    onRetry: onRetry,
    onRestore: null,
    onClose: onClose,
  );
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('says what happened, where the file is and why, in '
        '${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpThemed(tester, _screen(), tone: tone);

      for (final (text, size, weight, color) in [
        (_title, 16.0, FontWeight.w600, colors.fg),
        (_whereItIs, 15.0, FontWeight.w400, colors.fg2),
        (_location, 15.0, FontWeight.w400, colors.fg),
        (_reason, 13.0, FontWeight.w400, colors.fg3),
      ]) {
        final style = styleOf(tester, text);
        expect(style?.fontSize, size, reason: text);
        expect(style?.fontWeight, weight, reason: text);
        expect(style?.color, color, reason: text);
      }
    });
  }

  testWidgets(
    'with no path, only says that nothing was lost, and has no way to '
    'the copies',
    (tester) async {
      await pumpThemed(tester, _screen(location: null));

      expect(
        tester.widgetList<Text>(find.byType(Text)).map((text) => text.data),
        [_title, _untouched, _reason, 'tentar de novo', 'fechar'],
      );
    },
  );

  testWidgets('each button calls its own action', (tester) async {
    final pressed = <String>[];
    await pumpThemed(
      tester,
      _screen(
        onRetry: () => pressed.add('retry'),
        onClose: () => pressed.add('close'),
      ),
    );

    await tester.tap(failureRetry, kind: PointerDeviceKind.mouse);
    expect(pressed, ['retry']);
    await tester.tap(_close, kind: PointerDeviceKind.mouse);
    expect(pressed, ['retry', 'close']);
  });

  testWidgets('Enter tries again with no Tab before, and Tab goes to close', (
    tester,
  ) async {
    final pressed = <String>[];
    await pumpThemed(
      tester,
      _screen(
        onRetry: () => pressed.add('retry'),
        onClose: () => pressed.add('close'),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, ['retry']);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, ['retry', 'close']);
  });

  testWidgets('is a block of up to 640 px, in the middle of the window', (
    tester,
  ) async {
    final long = '/home/someone/${'folder/' * 20}terminasks.sqlite';
    await pumpThemed(tester, _screen(location: long));

    final path = tester.getRect(find.text(long));
    expect(path.left, 640);
    expect(path.width, 640);
    expect(path.height, greaterThan(24));
    final top = tester.getRect(find.text(_title)).top;
    final bottom = tester.getRect(_close).bottom;
    expect((top + bottom) / 2, moreOrLessEquals(540, epsilon: 0.5));
  });

  testWidgets('its parts start at the same edge, 16 px from each other', (
    tester,
  ) async {
    await pumpThemed(tester, _screen());

    final title = tester.getRect(find.text(_title));
    final text = tester.getRect(find.text(_whereItIs));
    final path = tester.getRect(find.text(_location));
    final reason = tester.getRect(find.text(_reason));
    final retry = tester.getRect(failureRetry);
    final close = tester.getRect(_close);
    expect({
      title.left,
      text.left,
      path.left,
      reason.left,
      retry.left,
    }, hasLength(1));
    expect(text.top - title.bottom, 16);
    expect(path.top, text.bottom);
    expect(reason.top - path.bottom, 16);
    expect(retry.top - reason.bottom, 16);
    expect(close.left - retry.right, 9);
    expect(close.top, retry.top);
  });

  testWidgets('a long reason stops at six lines and fits the smallest window', (
    tester,
  ) async {
    final reason = 'erro inesperado: ${'uma explicação comprida ' * 40}';
    await pumpThemed(
      tester,
      _screen(location: '/home/${'folder/' * 35}', reason: reason),
      // The smallest window, without the bar at the top.
      physicalSize: const Size(980, 599),
    );

    final paragraph = tester.renderObject<RenderParagraph>(find.text(reason));
    expect(paragraph.size.height, 6 * 20);
    expect(paragraph.overflow, TextOverflow.ellipsis);
    expect(tester.getRect(find.text(_title)).top, greaterThan(0));
    expect(tester.getRect(_close).bottom, lessThan(599));
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('its buttons fill whole pixels at $pixelRatio', (tester) async {
      await pumpThemed(tester, _screen(), pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(failureRetry),
        tester.getRect(_close),
      ], pixelRatio);
    });
  }
}

void _ignore() {}
