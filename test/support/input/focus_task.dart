import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';

/// Gives the focus to the task [id], as the keys do.
Future<void> focusTask(WidgetTester tester, String id) async {
  tester.container().read(cardFocusProvider(id)).requestQuietly();
  await tester.pump();
}
