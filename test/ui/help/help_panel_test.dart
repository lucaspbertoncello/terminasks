import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/help/help_panel.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';

import '../../support/input/turn_wheel.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pump/pump_help.dart';

int _capsOf(int line) {
  return find
      .descendant(of: helpPart('line:$line'), matching: find.byType(KeyCap))
      .evaluate()
      .length;
}

void main() {
  testWidgets('it is read as a dialog named Atalhos, with each line in one '
      'piece', (tester) async {
    await pumpHelp(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Atalhos')),
      isSemantics(label: 'Atalhos', role: SemanticsRole.dialog),
    );
    expect(find.bySemanticsLabel(RegExp('^t\nvoltar para hoje')), findsOne);
    expect(find.bySemanticsLabel(RegExp('^:nova\ncriar uma tarefa')), findsOne);
    expect(find.bySemanticsLabel('esc fecha'), findsOne);
  });

  testWidgets('each key has its own cap, and `1 a 7` only one', (tester) async {
    await pumpHelp(tester);

    expect(_capsOf(0), 4);
    expect(_capsOf(10), 1);
    expect(find.text('1 a 7'), findsOne);
  });

  testWidgets('in a narrow window it stays 16 px from each side', (
    tester,
  ) async {
    await pumpHelp(tester, physicalSize: const Size(600, 900));

    final box = tester.getRect(helpPart());
    expect((box.left, box.right), (16, 584));
    expect(tester.takeException(), isNull);
  });

  testWidgets('in a low window it takes 86% of the height and scrolls', (
    tester,
  ) async {
    await pumpHelp(tester, physicalSize: const Size(1000, 400));

    final box = tester.getRect(helpPart());
    expect(box.height, 344);
    expect(tester.getRect(helpPart('line:37')).bottom, greaterThan(box.bottom));

    await turnWheel(tester, box.center, const Offset(0, 2000));
    await tester.pumpAndSettle();

    expect(tester.getRect(helpPart('line:37')).bottom, lessThan(box.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('in a window of 1920 x 1080 all its lines fit, with no '
      'scrollbar', (tester) async {
    await pumpHelp(tester);

    final box = tester.getRect(helpPart());
    expect(tester.getRect(helpPart('line:37')).bottom, lessThan(box.bottom));
    expect(tester.getSize(helpPart('scrollbar')).isEmpty, isTrue);
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('its box and its caps are on whole pixels at $pixelRatio', (
      tester,
    ) async {
      await pumpHelp(tester, pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(helpPart()),
        for (final element in find.byType(KeyCap).evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ], pixelRatio);
    });
  }

  testWidgets('it takes the whole room it is given', (tester) async {
    await pumpHelp(tester);

    expect(tester.getSize(find.byType(HelpPanel)), const Size(1920, 1080));
    expect(tester.getRect(helpPart()).center, const Offset(960, 540));
  });
}
