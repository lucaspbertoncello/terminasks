import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/column_heading.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('its ground changes with the tone, together with the ground of '
      'the app', (tester) async {
    Future<void> show(Tone tone) => pumpThemed(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: ColumnHeading(status: TaskStatus.todo, count: 2),
        ),
      ),
      tone: tone,
    );
    await show(Tone.dark);

    await show(Tone.light);
    await tester.pump(const Duration(milliseconds: 150));

    final halfway = Color.lerp(
      clayPalette(Tone.dark).bg,
      clayPalette(Tone.light).bg,
      Curves.ease.transform(0.5),
    );
    for (final part in ['title', 'count']) {
      expect(groundOf(tester, find.byKey(ValueKey(part))), halfway);
    }
  });
}
