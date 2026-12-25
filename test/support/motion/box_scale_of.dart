import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pump/pump_cards.dart';

/// How large the box of the card of the task [id] is seen, beside its size in
/// the layout.
double boxScaleOf(WidgetTester tester, String id) {
  final box = find.descendant(
    of: cardPart(id, 'box'),
    matching: find.byType(Text),
  );
  return tester.getRect(box).width / tester.getSize(box).width;
}
