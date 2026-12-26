import 'package:flutter_test/flutter_test.dart';

import '../input/has_focus.dart';
import '../pump/pump_backups_panel.dart';

// The ring and what is between it and what it goes around.
const double _ring = 3;

/// Expects [part] to have the focus, and to be seen whole in the box of the
/// panel of the copies, with the ring around it.
void expectFocusInSight(WidgetTester tester, Finder part) {
  expect(hasFocus(tester, part), isTrue, reason: '$part');
  final box = tester.getRect(backupsBox).deflate(1);
  final seen = tester.getRect(part).inflate(_ring);
  expect(box.expandToInclude(seen), box, reason: '$part');
}
