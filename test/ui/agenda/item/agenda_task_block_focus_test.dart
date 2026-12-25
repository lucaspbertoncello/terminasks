import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/focus_ring.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

/// The color just left of the block, where its ring goes.
Future<Color> _ring(WidgetTester tester) async {
  await tester.pumpAndSettle();
  return (await capturePixels(tester)).at(39, 40 + 42);
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('Tab goes to the block, with its ring, and then to the box', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock());

    await pressTab(tester);
    expect(hasFocus(tester, _part('block:t1')), isTrue);
    expect(await _ring(tester), colors.accent);
    expect(focusRing, findsNothing);

    await pressTab(tester);

    expect(focusRing, findsOneWidget);
    expect(await _ring(tester), colors.bg);
  });

  testWidgets('a click opens without a ring, and the focus stays on the '
      'block', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(tester, sampleBlock(focusNode: focus));

    await clickOn(tester, _part('title'));
    await tester.pump();

    expect(focus.hasPrimaryFocus, isTrue);
    expect(await _ring(tester), colors.bg);
  });

  testWidgets('a click on the box does not give the block the focus', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(tester, sampleBlock(focusNode: focus));

    await clickOn(tester, _part('box'));
    await tester.pump();

    expect(focus.hasFocus, isFalse);
  });

  testWidgets('a click outside takes the focus away', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpAgendaItem(tester, sampleBlock(focusNode: focus));
    focus.requestFocus();
    await tester.pump();

    await tester.tapAt(const Offset(1000, 600));
    await tester.pump();

    expect(focus.hasFocus, isFalse);
  });

  testWidgets('Space and Enter on the block are left to the agenda', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls));
    await pressTab(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(calls, isEmpty);
  });
}
