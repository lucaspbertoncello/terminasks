import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/pixels/capture_pixels.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

/// How far [one] is from [other], over the three channels.
double _farness(Color one, Color other) {
  return (one.r - other.r).abs() +
      (one.g - other.g).abs() +
      (one.b - other.b).abs();
}

/// The name of the ink of [colors] that [painted] is the nearest to. Each
/// system smooths the edge of a line in its own way, so that no pixel is sure
/// to have the whole color.
String _inkOf(Color painted, TerminalColors colors) {
  final inks = {
    'fg': colors.fg,
    'fg2': colors.fg2,
    'fg3': colors.fg3,
    'red': colors.red,
  };
  return inks.keys.reduce(
    (one, other) =>
        _farness(painted, inks[other] ?? painted) <
            _farness(painted, inks[one] ?? painted)
        ? other
        : one,
  );
}

/// The color in the middle of the cross, where its two lines meet.
Future<Color> _cross(WidgetTester tester) async {
  final center = tester.getCenter(find.byType(TerminalGlyph).first);
  final photo = await capturePixels(tester);
  return photo.at(center.dx.toInt() - 1, center.dy.toInt() - 1);
}

/// The color of the letters of [text]: the one that is the farthest from the
/// ground behind them.
Future<Color> _letters(WidgetTester tester, String text) async {
  final area = tester.getRect(find.text(text));
  final photo = await capturePixels(tester);
  final ground = photo.at(area.left.toInt(), area.top.toInt());
  return [
    for (var x = area.left.toInt(); x < area.right; x++)
      for (var y = area.top.toInt(); y < area.bottom; y++) photo.at(x, y),
  ].reduce(
    (one, other) =>
        _farness(other, ground) > _farness(one, ground) ? other : one,
  );
}

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    testWidgets('the cross is drawn in fg3, and in fg under the mouse, in '
        '${tone.code}', (tester) async {
      await pumpTaskForm(tester, tone: tone);
      expect(_inkOf(await _cross(tester), colors), 'fg3');

      await (await addMouse(tester))
          .moveTo(tester.getCenter(formPart('close')));
      await tester.pumpAndSettle();

      expect(_inkOf(await _cross(tester), colors), 'fg');
    }, variant: onWindows);

    testWidgets('excluir is written in fg3, and in red under the mouse, in '
        '${tone.code}', (tester) async {
      await pumpTaskForm(tester, form: essayForm(), tone: tone);
      expect(_inkOf(await _letters(tester, 'excluir'), colors), 'fg3');

      await (await addMouse(tester))
          .moveTo(tester.getCenter(formPart('delete')));
      await tester.pumpAndSettle();

      expect(_inkOf(await _letters(tester, 'excluir'), colors), 'red');
    }, variant: onWindows);
  }
}
