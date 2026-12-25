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

// The block takes a quarter of the bar: from 20 to 70 with nothing scrolled.
const Offset _onBlock = Offset(234, 45);
const Offset _onRail = Offset(234, 200);

// The same block, in the bar below.
const Offset _onBlockBelow = Offset(60, 214);

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  Future<void> show(WidgetTester tester, {Axis axis = Axis.vertical}) {
    return pumpScrollArea(
      tester,
      length: 800,
      axis: axis,
      controller: controller,
    );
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

  for (final (kind, color, name) in [
    (PointerDeviceKind.mouse, _colors.fg2, 'the mouse leaves it lit'),
    (PointerDeviceKind.touch, _colors.fg3, 'a finger does not'),
  ]) {
    testWidgets('after a drag, $name', (tester) async {
      await show(tester);

      await tester.dragFrom(_onBlock, const Offset(0, 30), kind: kind);
      await tester.pump();

      expect(controller.offset, 120);
      expect(await _blockColor(tester, 75), color);
    }, variant: onWindows);
  }
}

/// The color of the block of the bar at the row [y].
Future<Color> _blockColor(WidgetTester tester, int y) async {
  return (await capturePixels(tester)).at(233, y);
}
