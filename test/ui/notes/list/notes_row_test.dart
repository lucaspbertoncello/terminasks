import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/fakes/fake_notes_list_actions.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/notes/list_rows.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_notes_list.dart';

/// What is keyed [key] in the line of the folder, not in one of its notes.
Finder _inHouseRow(String key) {
  return find.descendant(of: houseRow, matching: listPart(key));
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('a click on a note opens it', (tester) async {
    final actions = FakeNotesListActions();
    await pumpNotesList(tester, actions: actions);

    await tester.tap(find.text('mudança'), kind: PointerDeviceKind.mouse);

    expect(actions.calls, ['openNote moving']);
  });

  testWidgets('a click on a folder shuts or opens it', (tester) async {
    final actions = FakeNotesListActions();
    await pumpNotesList(tester, actions: actions);

    await tester.tap(find.text('casa'), kind: PointerDeviceKind.mouse);

    expect(actions.calls, ['toggleFolder house']);
  });

  testWidgets('at rest a row has no buttons, but its date or count', (
    tester,
  ) async {
    await pumpNotesList(tester);

    expect(find.byType(NotesChip), findsNothing);
    expect(find.text('hoje'), findsOneWidget);
    expect(_inHouseRow('side'), findsOneWidget);
    expect(groundOf(tester, listPart('folder:house', 'row'))?.a ?? 0, 0);
    expect(nameInk(tester, 'mudança'), colors.fg2);
    expect(nameInk(tester, 'casa'), colors.fg);
    expect(iconInk(tester, 'note:moving'), colors.fg3);
    expect(
      tester.widget<TerminalGlyph>(_inHouseRow('icon')).color,
      colors.accent,
    );
  });

  testWidgets('a folder under the mouse shows its buttons in the place of '
      'the count', (tester) async {
    final actions = FakeNotesListActions();
    await pumpNotesList(tester, actions: actions);
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('casa')));
    await tester.pumpAndSettle();

    expect(chipLabels(tester), ['+ nota', 'renomear', 'excluir']);
    expect(_inHouseRow('side'), findsNothing);
    expect(groundOf(tester, houseRow), colors.bg3);
    final row = tester.getRect(houseRow);
    final chips = [
      for (var at = 0; at < 3; at++)
        tester.getRect(find.byType(NotesChip).at(at)),
    ];
    expect(chips[2].right, row.right - 6);
    expect(chips[1].right, chips[2].left - 4);
    expect(chips[0].right, chips[1].left - 4);
    expect(chips[0].center.dy, row.center.dy);

    for (final label in ['+ nota', 'renomear', 'excluir']) {
      await tester.tap(find.text(label), kind: PointerDeviceKind.mouse);
      await tester.pump();
    }
    expect(actions.calls, [
      'addNote house',
      'ask name of house',
      'ask about folder house',
    ]);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(find.byType(NotesChip), findsNothing);
    expect(_inHouseRow('side'), findsOneWidget);
    expect(groundOf(tester, houseRow)?.a ?? 0, 0);
  });

  testWidgets('a note under the mouse shows the button that deletes it, and '
      'lights name and icon', (tester) async {
    final actions = FakeNotesListActions();
    await pumpNotesList(tester, actions: actions);
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('mudança')));
    await tester.pumpAndSettle();

    expect(chipLabels(tester), ['excluir']);
    expect(find.text('hoje'), findsNothing);
    expect(nameInk(tester, 'mudança'), colors.fg);
    expect(iconInk(tester, 'note:moving'), colors.fg2);
    await tester.tap(find.text('excluir'), kind: PointerDeviceKind.mouse);
    expect(actions.calls, ['ask about note moving']);
  });

  testWidgets('the button that deletes a folder is red under the mouse', (
    tester,
  ) async {
    await pumpNotesList(tester);
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('casa')));
    await tester.pumpAndSettle();

    await mouse.moveTo(tester.getCenter(find.text('excluir')));
    await tester.pumpAndSettle();

    expect(borderOf(tester, listPart('action:delete')), colors.red);
    expect(styleOf(tester, 'excluir')?.color, colors.red);
  });

  testWidgets('the drawing of a note lights up in 120 ms', (tester) async {
    await pumpNotesList(tester);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(find.text('mudança')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(iconInk(tester, 'note:moving'), isNot(colors.fg2));
    await tester.pump(const Duration(milliseconds: 50));
    expect(iconInk(tester, 'note:moving'), isNot(colors.fg2));
    await tester.pump(const Duration(milliseconds: 10));

    expect(iconInk(tester, 'note:moving'), colors.fg2);
  });

  testWidgets('the ground of a row comes in 120 ms', (tester) async {
    await pumpNotesList(tester);
    final mouse = await addMouse(tester);
    Color? ground() {
      final box = tester.renderObject<RenderDecoratedBox>(
        find
            .descendant(of: houseRow, matching: find.byType(DecoratedBox))
            .first,
      );
      return (box.decoration as BoxDecoration).color;
    }

    await mouse.moveTo(tester.getCenter(find.text('casa')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(ground(), isNot(colors.bg3));
    await tester.pump(const Duration(milliseconds: 50));
    expect(ground(), isNot(colors.bg3));
    await tester.pump(const Duration(milliseconds: 10));

    expect(ground(), colors.bg3);
  });

  testWidgets('the buttons fill whole pixels at 1.25', (tester) async {
    await pumpNotesList(tester, pixelRatio: 1.25);
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('casa')));
    await tester.pumpAndSettle();

    for (var at = 0; at < 3; at++) {
      final chip = tester.getRect(find.byType(NotesChip).at(at));
      for (final side in [chip.left, chip.top, chip.right, chip.bottom]) {
        expect(
          side * 1.25,
          moreOrLessEquals((side * 1.25).roundToDouble(), epsilon: 0.02),
        );
      }
    }
  });
}
