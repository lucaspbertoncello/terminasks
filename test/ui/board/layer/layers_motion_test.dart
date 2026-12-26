import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/opacity_around.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';

/// How much of the darkness of the ground is there, from 0 to 1.
double _darkness(WidgetTester tester) {
  final color = tester.widget<ColoredBox>(backdrop).color;
  return color.a / clayPalette(Tone.dark).scrim.a;
}

Future<void> _wait(WidgetTester tester, int milliseconds) {
  return tester.pump(Duration(milliseconds: milliseconds));
}

/// Checks how far [box] is below its [place], and how small it is.
void _expectPose(
  Rect box,
  Rect place, {
  required double below,
  required double scale,
}) {
  expect(
    box.center.dy - place.center.dy,
    moreOrLessEquals(below, epsilon: 0.01),
  );
  expect(box.width / place.width, moreOrLessEquals(scale, epsilon: 0.0001));
}

void main() {
  testWidgets('the ground of the form darkens evenly in 260 ms, and clears in '
      '220 ms', (tester) async {
    await pumpDay(tester);
    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump();
    expect(_darkness(tester), 0);
    await _wait(tester, 130);
    expect(_darkness(tester), moreOrLessEquals(0.5, epsilon: 0.001));
    await _wait(tester, 120);
    expect(_darkness(tester), moreOrLessEquals(250 / 260, epsilon: 0.001));
    await _wait(tester, 10);
    expect(_darkness(tester), 1);
    await _wait(tester, 20);

    layersOf(tester).close();
    await tester.pump();
    expect(_darkness(tester), 1);
    await _wait(tester, 110);
    expect(_darkness(tester), moreOrLessEquals(0.5, epsilon: 0.001));
    await _wait(tester, 100);
    expect(_darkness(tester), moreOrLessEquals(10 / 220, epsilon: 0.001));
    // It is over a frame after its last one.
    await _wait(tester, 11);
    await tester.pump();
    expect(backdrop, findsNothing);
    expect(formBox, findsNothing);
  }, variant: onWindows);

  testWidgets('the form comes from 10 px below, a little smaller, in 280 ms', (
    tester,
  ) async {
    await pumpDay(tester);
    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump();
    final start = tester.getRect(formBox);
    expect(opacityAround(tester, formBox), 0);

    // Half the time in, `glide` has little left to go.
    await _wait(tester, 140);
    final left = 1 - const Cubic(0.16, 1, 0.3, 1).transform(0.5);
    final middle = tester.getRect(formBox);
    expect(
      opacityAround(tester, formBox),
      moreOrLessEquals(1 - left, epsilon: 0.001),
    );

    await _wait(tester, 130);
    expect(opacityAround(tester, formBox), lessThan(1));
    await _wait(tester, 10);
    expect(opacityAround(tester, formBox), 1);

    final place = tester.getRect(formBox);
    _expectPose(start, place, below: 10, scale: 0.985);
    _expectPose(middle, place, below: 10 * left, scale: 1 - 0.015 * left);
  }, variant: onWindows);

  testWidgets('the form goes 6 px down, a little smaller, in 170 ms', (
    tester,
  ) async {
    await pumpDay(tester);
    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await settleLayer(tester);
    final place = tester.getRect(formBox);

    layersOf(tester).close();
    await tester.pump();
    expect(opacityAround(tester, formBox), 1);

    // Half the time in, `leave` still has most of the way to go.
    await _wait(tester, 85);
    final gone = const Cubic(0.4, 0, 1, 1).transform(0.5);
    expect(
      opacityAround(tester, formBox),
      moreOrLessEquals(1 - gone, epsilon: 0.001),
    );
    _expectPose(
      tester.getRect(formBox),
      place,
      below: 6 * gone,
      scale: 1 - 0.01 * gone,
    );

    await _wait(tester, 75);
    expect(opacityAround(tester, formBox), greaterThan(0));
    await _wait(tester, 10);
    expect(opacityAround(tester, formBox), 0);
    await settleLayer(tester);
  }, variant: onWindows);

  testWidgets('a form closed while it arrives leaves from where it is', (
    tester,
  ) async {
    await pumpDay(tester);
    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump();
    await _wait(tester, 30);
    final rect = tester.getRect(formBox);
    final opacity = opacityAround(tester, formBox);
    expect(opacity, inExclusiveRange(0, 1));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(tester.getRect(formBox), rect);
    expect(opacityAround(tester, formBox), opacity);
    await settleLayer(tester);
    expect(formBox, findsNothing);
  }, variant: onWindows);
}
