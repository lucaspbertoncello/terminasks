import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/command/command_hints_box.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/ink_columns.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_themed.dart';

/// Shows the suggestions for [text] in the corner of a screen, over the ground
/// of the app, which writes in [behind] each click that it hears.
Future<void> _pump(
  WidgetTester tester,
  String text, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  List<Offset>? behind,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            onPointerDown: (press) => behind?.add(press.position),
            child: ColoredBox(color: clayPalette(tone).bg),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: CommandHintsBox(
              hints: commandHints(text, tone: tone, font: font),
            ),
          ),
        ],
      ),
    ),
    tone: tone,
    font: font,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
  );
}

Finder _row(int index) => find.byKey(ValueKey('row:$index'));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('with nothing to suggest there is no box', (tester) async {
    await _pump(tester, 'zz');

    expect(hintsBox, findsNothing);
    expect(tester.getSize(find.byType(CommandHintsBox)), Size.zero);
  }, variant: onWindows);

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('the box and its lines are on whole pixels at $pixelRatio', (
      tester,
    ) async {
      await _pump(tester, '', pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(hintsBox),
        for (var index = 0; index < 12; index++) tester.getRect(_row(index)),
      ], pixelRatio);
    }, variant: onWindows);
  }

  testWidgets('in a room that is too narrow it takes what there is', (
    tester,
  ) async {
    await _pump(tester, '', physicalSize: const Size(500, 1000));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(hintsBox).width, 500);
  }, variant: onWindows);

  testWidgets('in the widest font, all of it fits over the foot of the '
      'smallest window', (tester) async {
    for (final text in ['', 'fonte ']) {
      await _pump(
        tester,
        text,
        font: AppFont.martian,
        physicalSize: const Size(980, 640),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(hintsBox).width, 620);
      expect(tester.getSize(hintsBox).height, lessThan(640 - 42));
    }
  }, variant: onWindows);

  testWidgets('a name wider than its place breaks only at the space', (
    tester,
  ) async {
    await _pump(tester, 've');
    final name = tester.getRect(
      find.descendant(
        of: _row(0),
        matching: find.byKey(const ValueKey('name')),
      ),
    );
    expect(name.height, 48);

    final photo = await capturePixels(tester);
    final lines = inkColumns(photo, [
      for (final top in [name.top, name.top + 24])
        Rect.fromLTWH(name.left, top, name.width, 24),
    ], ground: photo.at(name.left.round() - 4, name.top.round()));

    // `ver` and, below it, `<quadro|agenda|heatmap>`, at 7,8 px a letter.
    expect(lines.first?.last, inInclusiveRange(2 * 7.8, 3 * 7.8));
    expect(lines.last?.first, lessThan(7.8));
    expect(lines.last?.last, inInclusiveRange(22 * 7.8, 23 * 7.8));
  }, variant: onWindows);

  testWidgets('it takes the mouse, but not beyond itself', (tester) async {
    final behind = <Offset>[];
    await _pump(tester, 'no', behind: behind);
    final box = tester.getRect(hintsBox);
    final outside = [
      box.centerRight + const Offset(1, 0),
      box.bottomCenter + const Offset(0, 1),
    ];

    for (final place in [
      tester.getCenter(_row(0)),
      box.topCenter + const Offset(0, 3),
      box.bottomCenter - const Offset(0, 3),
      ...outside,
    ]) {
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
    }

    expect(behind, outside);
  }, variant: onWindows);

  testWidgets('each line is said at once, the command before what it does', (
    tester,
  ) async {
    await _pump(tester, 'hoj');

    expect(find.semantics.byLabel('hoje\nvolta para hoje'), findsOne);
  }, variant: onWindows);

  for (final tone in Tone.values) {
    testWidgets('it casts a shadow below it, in ${tone.code}', (tester) async {
      await withShadows(() => _pump(tester, 'no', tone: tone));

      final box = tester.getRect(hintsBox);
      final under = (await capturePixels(tester))
          .at(box.center.dx.round(), box.bottom.round() + 1);
      expect(
        under.computeLuminance(),
        lessThan(clayPalette(tone).bg.computeLuminance()),
        reason: colorCode(under),
      );
    }, variant: onWindows);
  }
}
