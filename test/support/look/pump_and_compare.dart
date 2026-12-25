import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'look_differences.dart';
import 'pump_look.dart';
import 'today_look.dart';

/// Shows [child] in the place of the part [at] of [look], moved by [shift], and
/// tells what differs in the parts named in [covers]. What [prepare] does, such
/// as moving the mouse, comes before the comparison.
Future<List<String>> pumpAndCompare(
  WidgetTester tester,
  TodayLook look,
  Widget child, {
  required String at,
  required Set<String> covers,
  Offset shift = Offset.zero,
  Tone tone = Tone.dark,
  bool isMotionReduced = false,
  Future<void> Function()? prepare,
}) async {
  final place = look.parts[at]?.rect ?? (throw ArgumentError.value(at, 'at'));
  await pumpLook(
    tester,
    look,
    child,
    at: place.shift(shift),
    tone: tone,
    isMotionReduced: isMotionReduced,
  );
  await prepare?.call();
  return lookDifferences(tester, look, tone: tone, covers: covers.contains);
}
