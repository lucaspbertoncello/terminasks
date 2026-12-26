import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/sound/recorded_sounds.dart';

const String _news = 'restaurei a cópia';
const String _unknown = 'E187: modo desconhecido: sepia · use claro ou escuro';
const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';
const WriteFailure _refusal = WriteFailure(isDiskFull: false, cause: 'busy');
const Duration _instant = Duration(milliseconds: 1);

StatusMessage _newsOf(StatusMessageKind kind) {
  return StatusMessage(_news, kind: kind);
}

void main() {
  final colors = clayPalette(Tone.dark);

  for (final (kind, color, seconds, asked) in [
    (StatusMessageKind.success, colors.green, 6, <AppSound>[]),
    (StatusMessageKind.failure, colors.red, 7, [AppSound.error]),
  ]) {
    testWidgets('tells the news of a ${kind.name} for $seconds s', (
      tester,
    ) async {
      final sounds = RecordedSounds();
      await pumpShell(
        tester,
        home: AppShell(news: _newsOf(kind)),
        playSound: sounds.play,
      );
      await tester.pump();

      expect(styleOf(tester, _news)?.color, color);
      expect(tester.takeAnnouncements().map((said) => said.message), [_news]);
      expect(sounds.asked, asked);

      await tester.pump(Duration(seconds: seconds) - _instant);
      expect(find.text(_news), findsOneWidget);
      await tester.pump(_instant);
      expect(find.text(_news), findsNothing);
    });
  }

  for (final (what, text, home, stays) in <(String, String, Widget, Duration)>[
    (
      'an unknown tone',
      _unknown,
      AppShell(unknownTone: 'sepia', news: _newsOf(StatusMessageKind.success)),
      const Duration(milliseconds: 2600),
    ),
    (
      'a day that was not turned',
      _refused,
      AppShell(
        rolloverFailure: _refusal,
        news: _newsOf(StatusMessageKind.success),
      ),
      const Duration(seconds: 7),
    ),
  ]) {
    testWidgets('the news come after $what, for the whole time', (
      tester,
    ) async {
      await pumpShell(tester, home: home);
      await tester.pump();
      expect(find.text(text), findsOneWidget);
      expect(find.text(_news), findsNothing);

      await tester.pump(stays);
      expect(find.text(text), findsNothing);
      expect(find.text(_news), findsOneWidget);

      await tester.pump(const Duration(seconds: 6) - _instant);
      expect(find.text(_news), findsOneWidget);
      await tester.pump(_instant);
      expect(find.text(_news), findsNothing);
    });
  }
}
