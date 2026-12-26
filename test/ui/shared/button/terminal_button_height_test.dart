import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';

import '../../../support/pump/pump_themed.dart';

Future<void> _pump(WidgetTester tester, {double? height}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: height == null
          ? TerminalButton(label: 'abrir', keyName: 'enter', onPressed: () {})
          : TerminalButton(
              label: 'abrir',
              keyName: 'enter',
              height: height,
              onPressed: () {},
            ),
    ),
  );
}

Rect _cap(WidgetTester tester) =>
    tester.getRect(find.byKey(const ValueKey('key')));

void main() {
  testWidgets('a button is 30 px high when nothing is said', (tester) async {
    await _pump(tester);

    expect(tester.getSize(find.byType(TerminalButton)).height, 30);
  });

  testWidgets('a lower button keeps its label and its key in the middle', (
    tester,
  ) async {
    await _pump(tester, height: 28);

    expect(tester.getSize(find.byType(TerminalButton)).height, 28);
    expect(tester.getRect(find.text('abrir')).top, 2);
    expect(_cap(tester).top, 4);
    expect(_cap(tester).bottom, 24);
  });
}
