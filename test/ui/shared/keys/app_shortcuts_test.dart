import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/app_shortcuts.dart';

import '../../../support/platform/run_on.dart';

final Set<LogicalKeyboardKey> _arrows = {
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
};

void main() {
  for (final platform in const [
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  ]) {
    test('on ${platform.name}, the four arrows do nothing, alone or with '
        '${platform == TargetPlatform.macOS ? 'Command' : 'Ctrl'}, and every '
        'other shortcut is the one of Flutter', () {
      runOn(platform);
      final usual = WidgetsApp.defaultShortcuts;

      final ours = appShortcuts();

      expect(ours.keys, usual.keys);
      final changed = {
        for (final MapEntry(:key, :value) in ours.entries)
          if (value != usual[key]) key: value,
      };
      expect(changed.values, everyElement(isA<DoNothingIntent>()));
      final activators = changed.keys.cast<SingleActivator>();
      final isMac = platform == TargetPlatform.macOS;
      expect(activators, hasLength(2 * _arrows.length));
      for (final isHeld in [false, true]) {
        expect({
          for (final SingleActivator(:trigger, :control, :meta) in activators)
            if ((isMac ? meta : control) == isHeld) trigger,
        }, _arrows);
      }
      expect(
        activators.where((it) => it.alt || it.shift || (isMac && it.control)),
        isEmpty,
      );
      expect(ours.values, isNot(contains(isA<DirectionalFocusIntent>())));
      expect(
        {
          for (final MapEntry(:key, :value) in ours.entries)
            if (value is ScrollIntent) (key as SingleActivator).trigger,
        },
        {LogicalKeyboardKey.pageUp, LogicalKeyboardKey.pageDown},
      );
    });
  }
}
