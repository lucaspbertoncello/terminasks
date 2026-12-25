import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/mode_block.dart';

import '../../support/look/pump_and_compare.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';

// The state of today's app in which each mode was measured.
const Map<AppMode, String> _states = {
  AppMode.insert: 'formNew',
  AppMode.help: 'help',
  AppMode.move: 'dragging',
};

void main() {
  for (final tone in Tone.values) {
    for (final MapEntry(key: mode, value: state) in _states.entries) {
      testWidgets('the block says ${mode.label} as today, in ${tone.code}', (
        tester,
      ) async {
        final differences = await pumpAndCompare(
          tester,
          TodayLook.read(state),
          ModeBlock(mode, key: const ValueKey('placed')),
          at: 'mode',
          covers: {'mode'},
          tone: tone,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
