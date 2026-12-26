import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/notes/list_rows.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_notes_list.dart';

Future<void> _focus(WidgetTester tester, String name) async {
  Focus.of(tester.element(find.text(name))).requestFocus();
  await tester.pumpAndSettle();
}

/// The label of what has the focus.
String _focused(WidgetTester tester) {
  return tester
      .getSemantics(
        find.byElementPredicate((element) {
          return element == FocusManager.instance.primaryFocus?.context;
        }),
      )
      .label;
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('the focus shows the buttons too, but the icon of a note does '
      'not change', (tester) async {
    await pumpNotesList(tester);

    await _focus(tester, 'mudança');

    expect(chipLabels(tester), ['excluir']);
    expect(nameInk(tester, 'mudança'), colors.fg);
    expect(iconInk(tester, 'note:moving'), colors.fg3);
    expect(groundOf(tester, listPart('note:moving')), colors.bg3);
  });

  testWidgets('Tab goes from the name of a row to its buttons, and then to '
      'the next row', (tester) async {
    await pumpNotesList(tester);

    final labels = <String>[];
    for (var press = 0; press < 6; press++) {
      await pressTab(tester);
      await tester.pumpAndSettle();
      labels.add(_focused(tester));
    }

    expect(labels, [
      'arquivo',
      'Nova nota em arquivo',
      'Renomear a pasta arquivo',
      'Excluir a pasta arquivo',
      'casa',
      'Nova nota em casa',
    ]);
  });

  testWidgets('Shift+Tab skips the buttons of the row above', (tester) async {
    await pumpNotesList(tester);
    await _focus(tester, 'casa');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressTab(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();

    expect(_focused(tester), 'arquivo');
  });

  testWidgets('the ring of a name goes inside, up to where the buttons begin', (
    tester,
  ) async {
    await pumpNotesList(tester);
    await pressTab(tester);
    await tester.pumpAndSettle();

    final row = tester.getRect(listPart('folder:archive', 'row'));
    final first = tester.getRect(find.byType(SmallButton).first);
    final (top, middle) = (row.top.toInt(), row.center.dy.toInt());
    final (left, end) = (row.left.toInt(), first.left.toInt());
    final photo = await capturePixels(tester);
    // 1 px of ring, 1 px inside the button.
    for (final at in [
      (left + 1, middle),
      (end - 2, middle),
      (left + 40, top + 1),
      (left + 40, row.bottom.toInt() - 2),
    ]) {
      expect(photo.at(at.$1, at.$2), colors.accent, reason: '$at');
    }
    for (final at in [
      (left, middle),
      (left + 2, middle),
      (end - 1, middle),
      (left + 40, top),
      (left + 40, top + 2),
    ]) {
      expect(photo.at(at.$1, at.$2), colors.bg3, reason: '$at');
    }
  });

  testWidgets('a click draws no ring', (tester) async {
    await pumpNotesList(tester);
    await tester.tap(find.text('casa'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    final row = tester.getRect(houseRow);
    final photo = await capturePixels(tester);
    expect(
      photo.at(row.left.toInt() + 1, row.center.dy.toInt()),
      isNot(colors.accent),
    );
  });

  testWidgets('a button of a row has the common ring', (tester) async {
    await pumpNotesList(tester);
    await pressTab(tester);
    await tester.pumpAndSettle();
    await pressTab(tester);
    await tester.pumpAndSettle();

    final chip = tester.getRect(find.byType(SmallButton).first);
    final photo = await capturePixels(tester);
    expect(
      photo.at(chip.left.toInt() - 3, chip.center.dy.toInt()),
      colors.accent,
    );
  });

  testWidgets('the screen reader hears the name of a row, and whether a '
      'folder is open', (tester) async {
    await pumpNotesList(tester, folded: {'trip'});

    for (final (name, isExpanded) in [
      ('casa', true),
      ('viagem de julho', false),
    ]) {
      expect(
        tester.getSemantics(find.text(name)),
        isSemantics(
          label: name,
          isButton: true,
          hasExpandedState: true,
          isExpanded: isExpanded,
        ),
      );
    }
    expect(
      tester.getSemantics(find.text('mudança')),
      isSemantics(label: 'mudança', isButton: true, hasExpandedState: false),
    );
  });

  testWidgets('the screen reader hears of whom each button is', (tester) async {
    await pumpNotesList(tester);
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('mudança')));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byType(SmallButton)),
      isSemantics(label: 'Excluir a nota mudança', isButton: true),
    );
    await mouse.moveTo(tester.getCenter(find.text('casa')));
    await tester.pumpAndSettle();
    final chips = find.byType(SmallButton);
    expect(
      [for (var at = 0; at < 3; at++) tester.getSemantics(chips.at(at)).label],
      ['Nova nota em casa', 'Renomear a pasta casa', 'Excluir a pasta casa'],
    );
  });
}
