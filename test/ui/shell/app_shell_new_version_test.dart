import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/version/fake_version_question.dart';
import '../../support/version/sample_published.dart';

const String _said = 'saiu a versão 1.2.0: o mapa de calor do ano';
const String _news = 'os dados sumiram';
const Duration _instant = Duration(milliseconds: 1);

final Finder _button = find.byKey(const ValueKey('newVersion'));

Future<void> _pump(
  WidgetTester tester,
  AppShell shell,
  FakeVersionQuestion question,
) async {
  await pumpShell(
    tester,
    home: shell,
    overrides: [
      appBuildProvider.overrideWithValue(AppBuild.named('1.1.0')),
      readLatestVersionProvider.overrideWithValue(question.ask),
    ],
  );
  await tester.pump();
}

void main() {
  testWidgets('tells the new version for 6 s, as something to know', (
    tester,
  ) async {
    var told = 0;
    final question = FakeVersionQuestion.answered(publishedSample());

    await _pump(tester, AppShell(onVersionTold: () => told++), question);

    expect(styleOf(tester, _said)?.color, clayPalette(Tone.dark).fg);
    expect(told, 1);
    await tester.pump(const Duration(seconds: 6) - _instant);
    expect(find.text(_said), findsOneWidget);
    await tester.pump(_instant);
    expect(find.text(_said), findsNothing);
    expect(_button, findsOneWidget);
  });

  testWidgets('it waits for the news, even with the answer already there, and '
      'is only told once it is on the bar', (tester) async {
    var told = 0;

    await _pump(
      tester,
      AppShell(
        news: const StatusMessage(_news, kind: StatusMessageKind.failure),
        onVersionTold: () => told++,
      ),
      FakeVersionQuestion.answered(publishedSample()),
    );

    expect(find.text(_news), findsOneWidget);
    expect(find.text(_said), findsNothing);
    expect(told, 0);
    await tester.pump(const Duration(seconds: 7));
    expect(find.text(_news), findsNothing);
    expect(find.text(_said), findsOneWidget);
    expect(told, 1);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('already said in this opening, only the button is there', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppShell(),
      FakeVersionQuestion.answered(publishedSample()),
    );

    expect(_button, findsOneWidget);
    expect(find.text(_said), findsNothing);
  });

  testWidgets('without a new version there is nothing, and nothing was told', (
    tester,
  ) async {
    var told = 0;

    await _pump(
      tester,
      AppShell(onVersionTold: () => told++),
      FakeVersionQuestion.answered(null),
    );

    expect(_button, findsNothing);
    expect(find.byKey(const ValueKey('message')), findsNothing);
    expect(told, 0);
  });
}
