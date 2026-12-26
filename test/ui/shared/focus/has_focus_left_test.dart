import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/focus/has_focus_left.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  late FocusNode watched;
  late FocusNode inside;
  late FocusNode other;

  Future<void> pump(WidgetTester tester) async {
    watched = FocusNode();
    inside = FocusNode();
    other = FocusNode();
    for (final node in [watched, inside, other]) {
      addTearDown(node.dispose);
    }
    await pumpThemed(
      tester,
      Column(
        children: [
          Focus(
            focusNode: watched,
            child: Focus(focusNode: inside, child: const SizedBox()),
          ),
          Focus(focusNode: other, child: const SizedBox()),
        ],
      ),
    );
  }

  Future<void> focus(WidgetTester tester, FocusNode node) async {
    node.requestFocus();
    await tester.pump();
  }

  testWidgets('it has not left while it is on the node or inside it', (
    tester,
  ) async {
    await pump(tester);
    await focus(tester, watched);
    expect(hasFocusLeft(watched), isFalse);

    await focus(tester, inside);
    expect(hasFocusLeft(watched), isFalse);
  });

  testWidgets('it has left once the person takes it somewhere else', (
    tester,
  ) async {
    await pump(tester);

    await focus(tester, other);

    expect(hasFocusLeft(watched), isTrue);
  });

  testWidgets('it has not left while another window has the keyboard, and the '
      'root holds it', (tester) async {
    await pump(tester);
    await focus(tester, watched);

    FocusManager.instance.rootScope.requestScopeFocus();
    await tester.pump();

    expect(watched.hasFocus, isFalse);
    expect(hasFocusLeft(watched), isFalse);
  });
}
