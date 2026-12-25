import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/pump/pump_gate.dart';

void main() {
  for (final (name, first) in [
    ('the app', readyStartup),
    ('a failure to open', () => failedStartup),
  ]) {
    testWidgets('$name is still when the system asks for less motion', (
      tester,
    ) async {
      await pumpGate(tester, first: first(), asksForLessMotion: () => true);

      final frame = tester.element(find.byType(WindowFrame));
      expect(TerminalTheme.of(frame).motion.isReduced, isTrue);
    });
  }
}
