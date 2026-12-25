import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/pixels/capture_pixels.dart';
import '../../../../support/pixels/compare_colors.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

const double _scale = 1.25;

void main() {
  testWidgets('at 125% the seven days have borders of one pixel', (
    tester,
  ) async {
    await pumpTaskForm(
      tester,
      form: routineForm('gym'),
      pixelRatio: _scale,
      physicalSize: const Size(1920, 1350),
      hasTitleFocus: false,
    );
    final colors = clayPalette(Tone.dark);
    final photo = await capturePixels(tester);

    // Tuesday, Friday, Saturday and Sunday are not marked.
    for (final day in [2, 5, 6, 7]) {
      final rect = tester.getRect(formPart('weekday:$day'));
      final (left, top) = (rect.left * _scale, rect.top * _scale);
      expect(left, moreOrLessEquals(left.roundToDouble(), epsilon: 0.01));
      expect(top, moreOrLessEquals(top.roundToDouble(), epsilon: 0.01));
      // A third of the way, away from the letter and from the corners.
      final x = (left + rect.width * _scale / 3).round();
      // One pixel of the border, and the ground of the box on both sides.
      final line = top.round();
      final ground = photo.at(x, line - 1);
      expect(isCloseColor(ground, colors.line2, 3), isFalse, reason: '$day');
      expect(photo.at(x, line + 1), ground, reason: 'day $day');
      expect(
        isCloseColor(photo.at(x, line), colors.line2, 3),
        isTrue,
        reason: 'day $day is ${colorCode(photo.at(x, line))}',
      );
    }
  });
}
