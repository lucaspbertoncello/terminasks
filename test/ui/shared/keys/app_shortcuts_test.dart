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
    test('on ${platform.name}, the four arrows do nothing, and every other '
        'shortcut is the one of Flutter', () {
      runOn(platform);
      final usual = WidgetsApp.defaultShortcuts;

      final ours = appShortcuts();

      expect(ours.keys, usual.keys);
      final changed = {
        for (final MapEntry(:key, :value) in ours.entries)
          if (value != usual[key]) key: value,
      };
      expect(changed.values, everyElement(isA<DoNothingIntent>()));
      expect(changed.keys, everyElement(isA<SingleActivator>()));
      expect({
        for (final key in changed.keys) (key as SingleActivator).trigger,
      }, _arrows);
      expect(ours.values, isNot(contains(isA<DirectionalFocusIntent>())));
    });
  }
}
