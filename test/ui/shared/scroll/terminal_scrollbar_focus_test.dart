import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_pressables.dart';
import '../../../support/pump/pump_scroll_area.dart';

void main() {
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  for (final (name, place) in const [
    ('block', Offset(234, 45)),
    ('rail', Offset(234, 200)),
  ]) {
    testWidgets('a press on the $name takes the focus from nobody', (
      tester,
    ) async {
      await pumpScrollArea(
        tester,
        length: 800,
        content: testPressable(focusNode: focus),
      );
      focus.requestFocus();
      await tester.pump();
      var changes = 0;
      focus.addListener(() => changes++);

      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pump();

      expect(focus.hasPrimaryFocus, isTrue);
      expect(changes, 0);
    }, variant: onWindows);
  }

  testWidgets('a field goes on being written while its bar is used', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await pumpScrollArea(
      tester,
      length: 800,
      content: TerminalTextField(
        controller: text,
        focusNode: focus,
        semanticLabel: 'nota',
        style: TerminalTypography(font: AppFont.geist).body,
        isMultiline: true,
      ),
    );
    focus.requestFocus();
    await tester.pump();

    await tester.dragFrom(
      const Offset(234, 45),
      const Offset(0, 30),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(focus.hasPrimaryFocus, isTrue);
    expect(tester.testTextInput.hasAnyClients, isTrue);
  }, variant: onWindows);

  testWidgets('with the focus nowhere, a press gives it to nobody', (
    tester,
  ) async {
    await pumpScrollArea(
      tester,
      length: 800,
      content: testPressable(focusNode: focus),
    );
    focus.requestFocus();
    await tester.pump();
    focus.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
    await tester.pump();

    await tester.tapAt(const Offset(234, 45), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(focus.hasFocus, isFalse);
  }, variant: onWindows);
}
