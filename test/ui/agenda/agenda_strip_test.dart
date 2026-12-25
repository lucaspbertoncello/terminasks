import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_strip.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/pump/pump_themed.dart';
import '../../support/tasks/sample_task.dart';
import '../../support/tasks/untimed.dart';

/// Shows the strip of late tasks, as high as its fullest day, whose Monday has
/// [count] of them, on a screen of [ratio].
Future<void> _pumpFullStrip(WidgetTester tester, int count, double ratio) {
  final metrics = TerminalMetrics(
    pixelRatio: ratio,
    typography: const TerminalTypography(),
  );
  final chips = <AgendaChip>[
    for (var at = 0; at < count; at++)
      (task: untimed(sampleTask(id: 't$at')), outcome: null),
  ];
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 1000,
        height: metrics.snap(stripHeight(count, labelLines: lateLabelLines)),
        child: AgendaStrip(
          label: 'atraso',
          isLate: true,
          chips: [chips, for (var day = 1; day < 7; day++) const []],
          openIndex: -1,
          weights: const [1, 1, 1, 1, 1, 1, 1],
          chipBuilder: (chip, {required isLate}) =>
              SizedBox.expand(key: ValueKey(chip.task.id)),
        ),
      ),
    ),
    physicalSize: const Size(1920, 3000),
    pixelRatio: ratio,
  );
}

void main() {
  for (final ratio in [1.25, 1.5]) {
    for (final count in [22, 40]) {
      testWidgets('at ${ratio * 100}% the last of $count chips stays 6 px '
          'above the line of the strip', (tester) async {
        await _pumpFullStrip(tester, count, ratio);

        final strip = tester.getRect(find.byType(AgendaStrip));
        final last = tester.getRect(find.byKey(ValueKey('t${count - 1}')));
        final line = strip.bottom - 1 / ratio;

        expect(line - last.bottom, closeTo(6, 1));
      });
    }
  }
}
