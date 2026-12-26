import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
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
  child: StatusBar(
    mode: AppMode.normal,
    message: null,
    notesButton: stillNotesButton,
  ),
);

Widget _barSaying(String text) {
  return Align(
    alignment: Alignment.bottomCenter,
    child: StatusBar(
      mode: AppMode.normal,
      message: StatusMessage(text, kind: StatusMessageKind.info),
      notesButton: stillNotesButton,
    ),
  );
}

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

  testWidgets('the clock starts where the exact widths before it end', (
    tester,
  ) async {
    await pumpBarPart(tester, _bar);

    // 16, the mode of 70,2 and the gap of 12,48. Rounded one by one, 98.
    expect(tester.getRect(_piece('clock')).left, 99);
  });

  testWidgets('the message comes 1,6 characters after the clock', (
    tester,
  ) async {
    await pumpBarPart(tester, _barSaying('salvo'));

    final message = tester.getRect(find.text('salvo'));
    final clock = tester.getRect(_piece('clock'));
    // The clock ends in 223,48, and the message starts in 235,96.
    expect(message.left, 236);
    expect(message.top, clock.top);
  });

  testWidgets('a long message stops before the button, which stays', (
    tester,
  ) async {
    await pumpBarPart(tester, _bar);
    final before = tester.getRect(_piece('notesButton'));
    final long = 'uma mensagem comprida demais ' * 20;

    await pumpBarPart(tester, _barSaying(long));

    expect(tester.getRect(_piece('notesButton')), before);
    // The gap of 12,48, more what the button was moved to be on a whole pixel,
    // less what the start was.
    expect(
      before.left - tester.getRect(find.text(long)).right,
      moreOrLessEquals(12.84, epsilon: 0.01),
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
