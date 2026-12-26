import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';

import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/look/command_scene.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_living_panel.dart';

const Size _smallest = Size(980, 640);

void _expectWhole(WidgetTester tester, Finder part) {
  final area = tester.getRect(find.byType(TerminalScrollArea));
  final box = tester.getRect(part);
  // The ring of a field takes 3 px more.
  expect(box.top, greaterThanOrEqualTo(area.top + 3));
  expect(box.bottom, lessThanOrEqualTo(area.bottom - 3));
}

void main() {
  final scene = commandScene();
  final many = [...scene.categories, ...scene.many];

  testWidgets('in the smallest window, the field of the new category is still '
      'whole after another one comes in above it', (tester) async {
    final list = await pumpLivingPanel(
      tester,
      categories: many,
      physicalSize: _smallest,
    );
    await focusField(tester, panelPart('field'));
    _expectWhole(tester, panelPart('field'));

    list.put(blueCategory('new', 'Quintal'));
    await tester.pumpAndSettle();

    expect(hasFocus(tester, panelPart('field')), isTrue);
    _expectWhole(tester, panelPart('field'));
  }, variant: onWindows);

  testWidgets('`manter` of a line that the box cuts shows whole', (
    tester,
  ) async {
    await pumpLivingPanel(tester, categories: many, physicalSize: _smallest);
    final id = many.last.id;
    final area = tester.getRect(find.byType(TerminalScrollArea));
    final scroll = tester.widget<SingleChildScrollView>(
      find.ancestor(
        of: panelPart('category:$id'),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    final button = tester.getCenter(rowPart(id, 'delete'));
    scroll.controller?.jumpTo(button.dy - area.bottom + 4);
    await tester.pumpAndSettle();

    await tester.tapAt(
      Offset(button.dx, area.bottom - 6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(hasFocus(tester, rowPart(id, 'keep')), isTrue);
    _expectWhole(tester, rowPart(id, 'keep'));
  }, variant: onWindows);
}
