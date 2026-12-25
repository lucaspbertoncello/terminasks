import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_filter_bar.dart';

final Finder _search = filterPart('search');
final Finder _editable = find.byType(EditableText);

String _written(WidgetTester tester) {
  return tester.widget<EditableText>(_editable).controller.text;
}

Future<ShownFilterBar> _pumpWriting(WidgetTester tester, String text) async {
  final shown = await pumpFilterBar(tester);
  await clickOn(tester, _search);
  await tester.enterText(_editable, text);
  await tester.pump();
  return shown;
}

void main() {
  testWidgets('a click anywhere in the box writes there', (tester) async {
    final shown = await pumpFilterBar(tester);
    final box = tester.getRect(_search);

    for (final at in [
      tester.getCenter(find.byType(KeyCap).first),
      box.topLeft + const Offset(3, 3),
      box.bottomRight - const Offset(3, 3),
      tester.getCenter(_editable),
    ]) {
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(shown.search.hasFocus, isTrue, reason: 'at $at');

      await tester.tapAt(const Offset(900, 900), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(shown.search.hasFocus, isFalse);
    }
  }, variant: onWindows);

  testWidgets('a click in the box keeps the focus of the field', (
    tester,
  ) async {
    final shown = await _pumpWriting(tester, 'pão');

    await tester.tapAt(
      tester.getTopLeft(_search) + const Offset(3, 3),
      kind: PointerDeviceKind.mouse,
    );

    // Not even between the press and the next frame.
    expect(shown.search.hasFocus, isTrue);
    await tester.pump();
    expect(shown.search.hasFocus, isTrue);
  }, variant: onWindows);

  testWidgets('the mouse writes over the whole box', (tester) async {
    await pumpFilterBar(tester);
    final box = tester.getRect(_search);
    final mouse = await addMouse(tester);

    for (final at in [
      box.topLeft + const Offset(3, 3),
      tester.getCenter(find.byType(KeyCap).first),
      tester.getCenter(_editable),
    ]) {
      await mouse.moveTo(at);
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.text,
        reason: 'at $at',
      );
    }
  }, variant: onWindows);

  testWidgets('each letter is looked for', (tester) async {
    final shown = await _pumpWriting(tester, 'p');

    await tester.enterText(_editable, 'pa');

    expect(shown.asks, ['search p', 'search pa']);
  }, variant: onWindows);

  testWidgets('Esc clears what is written and lets the field go', (
    tester,
  ) async {
    final shown = await _pumpWriting(tester, 'pia');

    final isUsed = await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(isUsed, isTrue);
    expect(_written(tester), isEmpty);
    expect(shown.asks, ['search pia', 'search ']);
    expect(shown.search.hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('Esc on an empty field only lets it go', (tester) async {
    final shown = await pumpFilterBar(tester);
    await clickOn(tester, _search);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(shown.asks, isEmpty);
    expect(shown.search.hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('Enter lets the field go and keeps what is written', (
    tester,
  ) async {
    final shown = await _pumpWriting(tester, 'pia');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(shown.asks, ['search pia', 'leave search']);
    expect(_written(tester), 'pia');
    expect(shown.search.hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('shows the text that changes from outside', (tester) async {
    final shown = await _pumpWriting(tester, 'pia');

    shown.filter.value = BoardFilter.empty;
    await tester.pump();
    expect(_written(tester), isEmpty);
    expect(find.text('buscar'), findsOneWidget);

    shown.filter.value = BoardFilter.empty.withText('ceia');
    await tester.pump();
    expect(_written(tester), 'ceia');
  }, variant: onWindows);

  testWidgets('starts with the text of the filter', (tester) async {
    await pumpFilterBar(tester, filter: BoardFilter.empty.withText('ceia'));

    expect(_written(tester), 'ceia');
    expect(styleOf(tester, '/')?.color, clayPalette(Tone.dark).fg2);
  }, variant: onWindows);

  testWidgets('has a border of the accent and a ring around it while the '
      'field has the focus', (tester) async {
    final shown = await pumpFilterBar(tester);
    final colors = clayPalette(Tone.dark);
    final box = tester.getRect(_search);
    Future<List<Color>> across() async {
      final photo = await capturePixels(tester);
      final row = box.center.dy.round();
      return [
        // Far out, in the ring, on the border and inside.
        for (final x in [-5, -2, 0, 4]) photo.at(box.left.round() + x, row),
      ];
    }

    final [_, ringless, line, ground] = await across();
    expect(isCloseColor(ringless, colors.bg, 1), isTrue);
    expect(isCloseColor(line, colors.line, 1), isTrue);
    expect(isCloseColor(ground, colors.bg, 1), isTrue);

    shown.search.requestFocus();
    await tester.pumpAndSettle();

    final [outside, ring, border, inside] = await across();
    final tinted = Color.alphaBlend(fadeColor(colors.accent, 0.18), colors.bg);
    expect(isCloseColor(outside, colors.bg, 1), isTrue);
    expect(isCloseColor(ring, tinted, 1), isTrue);
    expect(isCloseColor(border, colors.accent, 1), isTrue);
    // The ring does not tint what is inside.
    expect(isCloseColor(inside, colors.bg, 1), isTrue);
  }, variant: onWindows);

  testWidgets('is a text field for the screen reader, which does not hear the '
      'key', (tester) async {
    await pumpFilterBar(tester);

    expect(
      tester.getSemantics(_editable),
      isSemantics(label: 'buscar nas tarefas do dia', isTextField: true),
    );
    expect(find.semantics.byLabel('/'), findsNothing);
  }, variant: onWindows);
}
