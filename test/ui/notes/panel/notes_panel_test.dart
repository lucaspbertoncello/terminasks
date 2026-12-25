import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../../../support/pixels/opacity_around.dart';
import '../../../support/pump/pump_notes.dart';

const Rect _place = Rect.fromLTWH(1440, 41, 480, 1005);

void main() {
  testWidgets('it comes from 24 px to the right in 260 ms, and goes at once', (
    tester,
  ) async {
    final container = await pumpNotes(tester, isOpen: false);
    final panel = container.read(notesPanelProvider.notifier);
    expect(notesPanel, findsNothing);

    panel.open();
    await tester.pump();
    expect(tester.getRect(notesPanel), _place.translate(24, 0));
    expect(opacityAround(tester, notesPanel), 0);

    await tester.pump(const Duration(milliseconds: 130));
    final gone = const Cubic(0.16, 1, 0.3, 1).transform(0.5);
    expect(
      opacityAround(tester, notesPanel),
      moreOrLessEquals(gone, epsilon: 0.001),
    );
    expect(
      tester.getRect(notesPanel).left - _place.left,
      moreOrLessEquals(24 * (1 - gone), epsilon: 0.01),
    );
    await tester.pump(const Duration(milliseconds: 120));
    expect(opacityAround(tester, notesPanel), lessThan(1));
    await tester.pump(const Duration(milliseconds: 10));
    expect(opacityAround(tester, notesPanel), 1);
    expect(tester.getRect(notesPanel), _place);

    panel.close();
    await tester.pump();
    expect(notesPanel, findsNothing);
  });

  testWidgets('with less motion it is in its place at once, and gone at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final container = await pumpNotes(tester, isOpen: false);
    final panel = container.read(notesPanelProvider.notifier);

    panel.open();
    await tester.pump();
    expect(opacityAround(tester, notesPanel), 1);
    expect(tester.getRect(notesPanel), _place);

    panel.close();
    await tester.pump();
    expect(notesPanel, findsNothing);
  });
}
