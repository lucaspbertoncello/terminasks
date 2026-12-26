import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/focus_ring.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/look/written_pieces.dart';
import '../../../support/pump/pump_themed.dart';

const Key _box = ValueKey('box');

Future<void> _pump(
  WidgetTester tester, {
  double height = 100,
  Size physicalSize = const Size(1920, 1080),
  FocusNode? focusNode,
}) {
  return pumpThemed(
    tester,
    PanelBox(
      boxKey: _box,
      title: 'tarefas fixas',
      width: 700,
      focusNode: focusNode,
      child: SizedBox(key: const ValueKey('child'), height: height),
    ),
    physicalSize: physicalSize,
  );
}

Finder _part(String name) => find.byKey(ValueKey(name));

void main() {
  testWidgets('its title is a faint dash before the name, and `esc fecha` at '
      'the other end', (tester) async {
    await _pump(tester);
    final colors = clayPalette(Tone.dark);

    expect(writtenPieces(tester, _part('title')), [
      ('─ ', colors.fg3, FontWeight.w400),
      ('tarefas fixas', colors.fg, FontWeight.w600),
    ]);
    expect(writtenPieces(tester, _part('close')), [
      ('esc fecha', colors.fg3, FontWeight.w400),
    ]);
  });

  testWidgets('it is read as a dialog with its name, with a capital letter', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Tarefas fixas')),
      isSemantics(label: 'Tarefas fixas', role: SemanticsRole.dialog),
    );
    expect(find.bySemanticsLabel('esc fecha'), findsOne);
    // The written title would be the name a second time, with its dash.
    expect(find.bySemanticsLabel(RegExp('─')), findsNothing);
  });

  testWidgets('it is as wide as asked, in the middle, and 16 px from each side '
      'of a narrow window', (tester) async {
    await _pump(tester);
    final wide = tester.getRect(find.byKey(_box));
    await _pump(tester, physicalSize: const Size(600, 900));
    final narrow = tester.getRect(find.byKey(_box));

    expect((wide.width, wide.center), (700, const Offset(960, 540)));
    expect((narrow.left, narrow.right), (16, 584));
  });

  testWidgets('past 86% of the height, all of it scrolls, with the title', (
    tester,
  ) async {
    await _pump(tester, height: 600, physicalSize: const Size(1000, 400));
    final box = tester.getRect(find.byKey(_box));
    final title = tester.getRect(_part('title'));

    await turnWheel(tester, box.center, const Offset(0, 500));
    await tester.pumpAndSettle();

    expect(box.height, 344);
    expect(tester.getRect(_part('title')).top, lessThan(box.top));
    expect(title.top, greaterThan(box.top));
    expect(tester.getRect(_part('child')).bottom, lessThan(box.bottom));
  });

  testWidgets('the box takes the focus when it is given, without a ring', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _pump(tester, focusNode: focus);

    focus.requestFocus();
    await tester.pump();

    expect(focus.hasPrimaryFocus, isTrue);
    expect(focusRing, findsNothing);
  });
}
