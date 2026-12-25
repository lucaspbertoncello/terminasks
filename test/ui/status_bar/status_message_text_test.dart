import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_bar_part.dart';

/// Longer than any of these tests.
const Duration _long = Duration(hours: 1);

const Widget _text = Align(
  alignment: Alignment.topLeft,
  child: SizedBox(width: 200, child: StatusMessageText()),
);

void main() {
  testWidgets('writes nothing while there is no message', (tester) async {
    await pumpBarPart(tester, _text);

    expect(find.byType(RichText), findsNothing);
    expect(tester.takeAnnouncements(), isEmpty);
  });

  for (final tone in Tone.values) {
    testWidgets('each kind has its color, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      final container = await pumpBarPart(tester, _text, tone: tone);
      final messages = container.read(statusMessageProvider.notifier);

      for (final (kind, color) in [
        (StatusMessageKind.info, colors.fg),
        (StatusMessageKind.success, colors.green),
        (StatusMessageKind.failure, colors.red),
      ]) {
        messages.show(kind.name, kind: kind, duration: _long);
        await tester.pump();

        final style = styleOf(tester, kind.name);
        expect(style?.color, color, reason: kind.name);
        expect(style?.fontSize, 13);
      }
    });
  }

  testWidgets('a long one is cut with an ellipsis, on one line', (
    tester,
  ) async {
    final container = await pumpBarPart(tester, _text);
    final long = 'uma mensagem comprida demais ' * 4;

    container.read(statusMessageProvider.notifier).show(long, duration: _long);
    await tester.pump();

    final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
    expect(paragraph.size, const Size(200, 20));
    expect(paragraph.maxLines, 1);
    expect(paragraph.softWrap, isFalse);
    expect(paragraph.overflow, TextOverflow.ellipsis);
  });

  testWidgets('draws each message as it comes and goes, and announces '
      'nothing itself', (tester) async {
    final container = await pumpBarPart(tester, _text);
    final messages = container.read(statusMessageProvider.notifier);

    for (final text in ['modo claro', 'modo escuro']) {
      messages.show(text);
      // The one of the provider.
      expect(tester.takeAnnouncements(), hasLength(1));
      await tester.pump();

      expect(find.text(text), findsOneWidget);
      expect(tester.takeAnnouncements(), isEmpty);
    }

    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(RichText), findsNothing);
  });
}
