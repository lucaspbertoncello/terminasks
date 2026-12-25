import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_bar_part.dart';

Widget _textOf(StatusMessage? message) {
  return Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 200, child: StatusMessageText(message)),
  );
}

void main() {
  testWidgets('writes nothing while there is no message', (tester) async {
    await pumpBarPart(tester, _textOf(null));

    expect(find.byType(RichText), findsNothing);
  });

  for (final tone in Tone.values) {
    testWidgets('each kind has its color, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);

      for (final (kind, color) in [
        (StatusMessageKind.info, colors.fg),
        (StatusMessageKind.success, colors.green),
        (StatusMessageKind.failure, colors.red),
      ]) {
        final message = StatusMessage(kind.name, kind: kind);
        await pumpBarPart(tester, _textOf(message), tone: tone);

        final style = styleOf(tester, kind.name);
        expect(style?.color, color, reason: kind.name);
        expect(style?.fontSize, 13);
      }
    });
  }

  testWidgets('a long one is cut with an ellipsis, on one line', (
    tester,
  ) async {
    final long = 'uma mensagem comprida demais ' * 4;
    final message = StatusMessage(long, kind: StatusMessageKind.info);

    await pumpBarPart(tester, _textOf(message));

    final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
    expect(paragraph.size, const Size(200, 20));
    expect(paragraph.maxLines, 1);
    expect(paragraph.softWrap, isFalse);
    expect(paragraph.overflow, TextOverflow.ellipsis);
  });

  testWidgets('announces nothing itself', (tester) async {
    const message = StatusMessage('modo claro', kind: StatusMessageKind.info);

    await pumpBarPart(tester, _textOf(message));

    expect(find.text('modo claro'), findsOneWidget);
    expect(tester.takeAnnouncements(), isEmpty);
  });
}
