import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'framed_card.dart';

/// The thickness of the ring of an item of the agenda, outside of it.
const double _ring = 1;

/// Whether the ring of what is selected is at the four sides of [item], of the
/// agenda, once what moves there stops. The screen is as in [isFramedAt].
Future<bool> isRinged(
  WidgetTester tester,
  Finder item, {
  Tone tone = Tone.dark,
}) async {
  // What moves only starts to count its time in the first frame.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  return isFramedAt(tester, tester.getRect(item).inflate(_ring), tone: tone);
}
