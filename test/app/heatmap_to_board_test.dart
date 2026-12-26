import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/heatmap/heatmap_keys.dart';
import '../support/input/is_with_frame.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_layers.dart';
import '../support/sound/recorded_sounds.dart';

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  for (final (name, press) in [
    presses(LogicalKeyboardKey.enter),
    writes('e'),
  ]) {
    for (final isOnDays in [false, true]) {
      testWidgets('$name goes to the board, on the open day, with the focus on '
          '${isOnDays ? 'the days' : 'nothing'}', (tester) async {
        final container = await pumpMapOn(tester, mapWednesday, sounds: sounds);
        if (isOnDays) {
          await clickOnDay(tester, mapWednesday);
          expect(isOnMap(tester), isTrue);
        }

        await press(tester);
        await settleLayer(tester);

        expect(container.read(viewProvider), AppView.board);
        expect(openDayOf(tester), mapWednesday);
        expect(container.read(selectedTaskProvider), isNull);
        expect(container.read(openLayerProvider), isNull);
        expect(isWithFrame(), isTrue);
        expect(sounds.asked, [AppSound.navigate]);
      }, variant: onWindows);
    }
  }

  testWidgets('Enter held down goes to the board and does nothing in '
      'it', (tester) async {
    const enter = LogicalKeyboardKey.enter;
    final container = await pumpMapOn(tester, mapWednesday, sounds: sounds);

    await tester.sendKeyDownEvent(enter);
    for (var repeat = 0; repeat < 3; repeat++) {
      await tester.pump(const Duration(milliseconds: 33));
      await tester.sendKeyRepeatEvent(enter);
    }
    await tester.sendKeyUpEvent(enter);
    await settleLayer(tester);

    expect(container.read(viewProvider), AppView.board);
    expect(container.read(openLayerProvider), isNull);
    expect(sounds.asked, [AppSound.navigate]);
  }, variant: onWindows);
}
