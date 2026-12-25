import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

import '../../../support/pump/pump_fuse.dart';

const Duration _step = Duration(milliseconds: 40);

final _colors = clayPalette(Tone.dark);

void main() {
  testWidgets('the spark goes whole, 72%, 45% and 72%, 40 ms each', (
    tester,
  ) async {
    await pumpFuse(tester, fuseAt(9, 30));

    final seen = [fuseColor(tester, fuseSpark)];
    for (var step = 1; step <= 8; step++) {
      await tester.pump(_step);
      seen.add(fuseColor(tester, fuseSpark));
    }

    expect(seen, [
      for (final share in [1.0, 0.72, 0.45, 0.72, 1.0, 0.72, 0.45, 0.72, 1.0])
        fadeColor(_colors.spark, share),
    ]);
  });

  testWidgets('with reduced motion the spark is whole and nothing waits', (
    tester,
  ) async {
    await pumpFuse(tester, fuseAt(9, 30), isMotionReduced: true);

    expect(await _isStill(tester), isTrue);
    expect(fuseColor(tester, fuseSpark), _colors.spark);
  });

  testWidgets('the spark stops when the fuse burns out, and starts again', (
    tester,
  ) async {
    await pumpFuse(tester, fuseAt(9, 59));
    await tester.pump(_step);
    await pumpFuse(tester, fuseAt(10, 0));
    expect(fuseSpark, findsNothing);
    expect(await _isStill(tester), isTrue);

    await pumpFuse(tester, fuseAt(9, 30));
    expect(fuseColor(tester, fuseSpark), _colors.spark);
    await tester.pump(_step);
    expect(fuseColor(tester, fuseSpark), fadeColor(_colors.spark, 0.72));
  });

  testWidgets('the spark rests while the window is hidden', (tester) async {
    await pumpFuse(tester, fuseAt(9, 30));
    await tester.pump(_step);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.binding.delayed(_step * 5);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(fuseColor(tester, fuseSpark), _colors.spark);

    await tester.pump(_step);
    expect(fuseColor(tester, fuseSpark), fadeColor(_colors.spark, 0.72));
  });

  testWidgets('only the spark is painted again when it blinks', (tester) async {
    await pumpFuse(tester, fuseAt(9, 30));

    final painted = await _repaintsIn(tester, _step);

    final spark = tester.renderObject(fuseSpark);
    expect(painted, isNotEmpty);
    for (final drawing in painted) {
      expect(_isInside(drawing, spark), isTrue, reason: '$drawing');
    }
  });
}

/// Whether nothing asks for another frame in the time of a few steps.
Future<bool> _isStill(WidgetTester tester) async {
  await tester.pump();
  await tester.binding.delayed(_step * 3);
  return !tester.binding.hasScheduledFrame;
}

/// What is painted again in the next [time].
Future<List<RenderObject>> _repaintsIn(
  WidgetTester tester,
  Duration time,
) async {
  final painted = <RenderObject>[];
  debugOnProfilePaint = painted.add;
  await tester.pump(time);
  debugOnProfilePaint = null;
  return painted;
}

/// Whether [drawing] is [part], something in it or the boundary around it.
bool _isInside(RenderObject drawing, RenderObject part) {
  if (drawing is RenderRepaintBoundary) {
    return part.parent == drawing;
  }
  for (RenderObject? at = drawing; at != null; at = at.parent) {
    if (at == part) {
      return true;
    }
  }
  return false;
}
