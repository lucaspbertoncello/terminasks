import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_scroll_area.dart';

final TerminalColors _colors = clayPalette(Tone.dark);

/// The block takes a quarter of the bar: from 20 to 70 with nothing scrolled.
const double _length = 800;
const Offset _onBlock = Offset(234, 45);
const Offset _onRail = Offset(234, 200);

/// The same block, in the bar below.
const Offset _onBlockBelow = Offset(60, 214);

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  Future<void> show(WidgetTester tester, {Axis axis = Axis.vertical}) {
    return pumpScrollArea(
      tester,
      length: _length,
      axis: axis,
      controller: controller,
    );
  }

  for (final axis in Axis.values) {
    testWidgets('it is a rail of 1 px and a block of 5, along ${axis.name}', (
      tester,
    ) async {
      await show(tester, axis: axis);

      final photo = await capturePixels(tester);
      List<Color> across(int along) => [
        for (var at = 0; at < 11; at++)
          axis == Axis.vertical
              ? photo.at(229 + at, 20 + along)
              : photo.at(40 + along, 209 + at),
      ];
      final TerminalColors(:bg, :line2, :fg3) = _colors;
      final rail = [for (var at = 0; at < 11; at++) at == 5 ? line2 : bg];
      final block = [
        for (var at = 0; at < 11; at++) at >= 3 && at < 8 ? fg3 : bg,
      ];
      expect([0, 2, 47, 199].map(across), everyElement(rail));
      expect([3, 46].map(across), everyElement(block));
    }, variant: onWindows);
  }

  for (final (axis, onBlock, onRail) in const [
    (Axis.vertical, _onBlock, _onRail),
    (Axis.horizontal, _onBlockBelow, Offset(220, 214)),
  ]) {
    testWidgets('the block lights up under the mouse, and not the rail, along '
        '${axis.name}', (tester) async {
      await show(tester, axis: axis);
      final mouse = await addMouse(tester);
      Future<Color> color() async =>
          (await capturePixels(tester))
              .at(onBlock.dx.toInt(), onBlock.dy.toInt());

      await mouse.moveTo(onBlock);
      await tester.pump();
      expect(await color(), _colors.fg2);

      await mouse.moveTo(onRail);
      await tester.pump();
      expect(await color(), _colors.fg3);

      await mouse.moveTo(onBlock);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(await color(), _colors.fg3);
    }, variant: onWindows);
  }

  testWidgets('the block that scrolls away from the mouse goes out', (
    tester,
  ) async {
    await show(tester);
    final mouse = await addMouse(tester);
    await mouse.moveTo(_onBlock);
    await tester.pump();

    controller.jumpTo(600);
    await tester.pump();

    expect(await _blockColor(tester, 195), _colors.fg3);
  }, variant: onWindows);

  testWidgets('dragging the block scrolls in proportion, in the accent', (
    tester,
  ) async {
    await show(tester);
    final mouse = await addMouse(tester);

    await mouse.down(_onBlock);
    await tester.pump();
    expect(await _blockColor(tester, 45), _colors.accent);

    // The way of the block is 150 px, and the one of the content, 600.
    await mouse.moveTo(_onBlock + const Offset(0, 30));
    await tester.pump();
    expect(controller.offset, 120);
    expect(await _blockColor(tester, 75), _colors.accent);

    // Away from the bar, it is still dragged.
    await mouse.moveTo(const Offset(20, 55));
    await tester.pump();
    expect(controller.offset, 40);

    await mouse.moveTo(const Offset(20, 390));
    await tester.pump();
    expect(controller.offset, 600);

    await mouse.up();
    await tester.pump();
    expect(await _blockColor(tester, 195), _colors.fg3);
  }, variant: onWindows);

  testWidgets('the block is let go when nothing was dragged', (tester) async {
    await show(tester);

    await tester.tapAt(_onBlock, kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(controller.offset, 0);
    expect(await _blockColor(tester, 45), _colors.fg3);
  }, variant: onWindows);

  testWidgets('the block below is dragged sideways', (tester) async {
    await show(tester, axis: Axis.horizontal);

    await tester.dragFrom(
      _onBlockBelow,
      const Offset(30, 0),
      kind: PointerDeviceKind.mouse,
    );

    expect(controller.offset, 120);
  }, variant: onWindows);

  testWidgets('a click on the rail goes one screen to that side', (
    tester,
  ) async {
    await show(tester);

    await tester.tapAt(_onRail, kind: PointerDeviceKind.mouse);
    expect(controller.offset, 200);
    await tester.tapAt(_onRail, kind: PointerDeviceKind.mouse);
    await tester.tapAt(_onRail, kind: PointerDeviceKind.mouse);
    expect(controller.offset, 600);

    await tester.tapAt(_onBlock, kind: PointerDeviceKind.mouse);
    expect(controller.offset, 400);
  }, variant: onWindows);

  testWidgets('the other button of the mouse does nothing', (tester) async {
    await show(tester);

    await tester.tapAt(
      _onRail,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );

    expect(controller.offset, 0);
  }, variant: onWindows);

  testWidgets('the screen reader scrolls the content, and not the bar', (
    tester,
  ) async {
    await show(tester);

    final scrollers = find.semantics.byPredicate(
      (node) => node.getSemanticsData().actions != 0,
    );
    expect(scrollers, findsOne);
    expect(scrollers.evaluate().single.rect.size, const Size(189, 200));
  });
}

/// The color of the block of the bar at the row [y].
Future<Color> _blockColor(WidgetTester tester, int y) async {
  return (await capturePixels(tester)).at(233, y);
}
