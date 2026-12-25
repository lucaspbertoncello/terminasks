import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_bar_part.dart';

const List<String> _pieces = [
  'statusBar',
  'mode',
  'clock',
  'toneButton',
  'toneSwitch',
  'toneName',
];

const Widget _bar = Align(
  alignment: Alignment.bottomCenter,
  child: StatusBar(mode: AppMode.normal),
);

void main() {
  for (final tone in Tone.values) {
    testWidgets('each piece is where it is today, in ${tone.code}', (
      tester,
    ) async {
      await pumpBarPart(tester, _bar, tone: tone);

      expectWhereItIsToday(tester, tone, _pieces);
    });

    testWidgets('it has the ground and the line of ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await pumpBarPart(tester, _bar, tone: tone);

      expect(
        _piece('statusBar'),
        paints
          ..rect(color: colors.bg1)
          ..path(
            color: colors.line,
            includes: const [Offset(0.5, 0.5), Offset(1919.5, 0.5)],
            excludes: const [Offset(960, 1.5)],
          ),
      );
    });

    testWidgets('its boxes fill whole pixels at 1.25, in ${tone.code}', (
      tester,
    ) async {
      await pumpBarPart(tester, _bar, tone: tone, pixelRatio: 1.25);

      expectWholePixels([
        tester.getRect(_piece('statusBar')),
        tester.getRect(_piece('mode')),
        tester.getRect(_piece('toneButton')),
        tester.getRect(_piece('toneSwitch')),
      ], 1.25);
    });
  }

  testWidgets('it is 34 px, the line included', (tester) async {
    await pumpBarPart(tester, _bar);

    expect(
      tester.getRect(_piece('statusBar')),
      const Rect.fromLTWH(0, 1046, 1920, 34),
    );
  });

  testWidgets('the message comes 1,6 characters after the clock', (
    tester,
  ) async {
    final container = await pumpBarPart(tester, _bar);

    container.read(statusMessageProvider.notifier).show('salvo');
    await tester.pump();

    final message = tester.getRect(find.text('salvo'));
    final clock = tester.getRect(_piece('clock'));
    expect(message.left - clock.right, moreOrLessEquals(12, epsilon: 0.5));
    expect(message.top, clock.top);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a long message stops before the button, which stays', (
    tester,
  ) async {
    final container = await pumpBarPart(tester, _bar);
    final before = tester.getRect(_piece('toneButton'));
    final long = 'uma mensagem comprida demais ' * 20;

    container
        .read(statusMessageProvider.notifier)
        .show(long, duration: const Duration(hours: 1));
    await tester.pump();

    expect(tester.getRect(_piece('toneButton')), before);
    expect(
      before.left - tester.getRect(find.text(long)).right,
      moreOrLessEquals(12, epsilon: 0.5),
    );
  });

  testWidgets('its ground crosses to the new tone in 300 ms', (tester) async {
    final from = clayPalette(Tone.dark).bg1;
    final to = clayPalette(Tone.light).bg1;
    final container = await pumpBarPart(tester, _bar);

    await container.read(toneProvider.notifier).toggle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(groundOf(tester, _piece('statusBar')), isNot(anyOf(from, to)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(groundOf(tester, _piece('statusBar')), isNot(to));
    await tester.pump(const Duration(milliseconds: 50));
    expect(groundOf(tester, _piece('statusBar')), to);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the whole bar is in the new tone at once when motion is '
      'reduced', (tester) async {
    final to = clayPalette(Tone.light);
    final container = await pumpBarPart(tester, _bar, isMotionReduced: true);

    await container.read(toneProvider.notifier).toggle();
    await tester.pump();

    expect(groundOf(tester, _piece('statusBar')), to.bg1);
    expect(groundOf(tester, _piece('mode')), to.accent);
    expect(styleOf(tester, 'claro')?.color, to.fg2);
    await tester.pump(const Duration(seconds: 2));
  });
}

Finder _piece(String name) => find.byKey(ValueKey(name));
