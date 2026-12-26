import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onConfirm,
  VoidCallback? onKeep,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: NotesQuestion(
        id: 'gifts',
        text: 'excluir a nota?',
        onConfirm: onConfirm ?? () {},
        onKeep: onKeep ?? () {},
      ),
    ),
  );
}

void main() {
  testWidgets('asks in one line, with its two answers beside it', (
    tester,
  ) async {
    await _pump(tester);

    expect(tester.getSize(find.byType(NotesQuestion)).height, 24);
    final text = tester.getRect(find.text('excluir a nota?'));
    final chips = tester.widgetList<SmallButton>(find.byType(SmallButton));
    expect(
      [for (final chip in chips) (chip.label, chip.kind)],
      [('excluir', SmallButtonKind.confirm), ('manter', SmallButtonKind.plain)],
    );
    final confirm = tester.getRect(find.byType(SmallButton).first);
    final keep = tester.getRect(find.byType(SmallButton).last);
    expect(text.left, 10);
    expect(confirm.left, moreOrLessEquals(text.right + 6, epsilon: 0.5));
    expect(keep.left, confirm.right + 6);
    expect(tester.getRect(find.byType(NotesQuestion)).right, keep.right + 6);
    final style = styleOf(tester, 'excluir a nota?');
    expect(style?.fontSize, 13);
    expect(style?.color, clayPalette(Tone.dark).fg2);
  });

  testWidgets('each answer is heard by itself', (tester) async {
    final heard = <String>[];
    await _pump(
      tester,
      onConfirm: () => heard.add('excluir'),
      onKeep: () => heard.add('manter'),
    );

    await tester.tap(find.text('excluir'), kind: PointerDeviceKind.mouse);
    await tester.tap(find.text('manter'), kind: PointerDeviceKind.mouse);

    expect(heard, ['excluir', 'manter']);
  });
}
