import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/version/app_build.dart';

import '../support/backup/day_copies.dart';
import '../support/fakes/fake_backup_folder.dart';
import '../support/fakes/recorded_errors.dart';
import '../support/oracle/measured_moment.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_gate.dart';
import '../support/pump/pump_restore.dart';
import '../support/version/fake_version_question.dart';
import '../support/version/sample_published.dart';

const String _said = 'saiu a versão 1.2.0: o mapa de calor do ano';
const Duration _notice = Duration(seconds: 6);

final Finder _button = find.byKey(const ValueKey('newVersion'));
final String _restored = restoredText(
  copyOfYesterday,
  today: Day.of(measuredMoment),
);

/// Opens the app of 1.1.0 over [first], which asks [question] and loads new data
/// when it is asked to.
Future<void> _pumpApp(
  WidgetTester tester,
  FakeVersionQuestion question, {
  StartupResult? first,
  RecordedErrors? errors,
  AppBuild? appBuild,
}) async {
  await pumpGate(
    tester,
    first: first ?? readyStartup(backups: FakeBackupFolder()),
    load: () async => readyStartup(),
    errors: errors,
    appBuild: appBuild ?? AppBuild.named('1.1.0'),
    readLatestVersion: question.ask,
  );
  await waitForDatabase(tester);
}

void main() {
  testWidgets('the app is on the screen before the answer, and the button and '
      'the message come with it', (tester) async {
    final question = FakeVersionQuestion();
    await _pumpApp(tester, question);
    expect(find.byKey(const ValueKey('statusBar')), findsOneWidget);
    expect(_button, findsNothing);
    expect(question.asks, 1);

    question.answer(publishedSample());
    await waitForDatabase(tester);

    expect(_button, findsOneWidget);
    expect(find.text(_said), findsOneWidget);
    await tester.pump(_notice);
  });

  testWidgets('a build for tests never asks', (tester) async {
    final question = FakeVersionQuestion.answered(publishedSample());

    await _pumpApp(tester, question, appBuild: const AppBuild.test());

    expect(question.asks, 0);
    expect(_button, findsNothing);
    expect(find.text(_said), findsNothing);
  });

  testWidgets('without an answer nothing is shown, and nothing is reported', (
    tester,
  ) async {
    final errors = RecordedErrors();

    await _pumpApp(tester, FakeVersionQuestion.answered(null), errors: errors);

    expect(_button, findsNothing);
    expect(find.byKey(const ValueKey('message')), findsNothing);
    expect(errors.errors, isEmpty);
  });

  testWidgets('a copy restored with the app open asks no more and says it no '
      'more', (tester) async {
    final question = FakeVersionQuestion.answered(publishedSample());
    await _pumpApp(tester, question);
    expect(find.text(_said), findsOneWidget);
    await tester.pump(_notice);

    await pumpRestored(tester, copyOfYesterday);
    expect(find.text(_restored), findsOneWidget);
    await tester.pump(_notice);

    expect(find.text(_said), findsNothing);
    expect(_button, findsOneWidget);
    expect(question.asks, 1);
  });

  testWidgets('one that still waited for the bar when a copy was restored is '
      'told after the news of the restore', (tester) async {
    final question = FakeVersionQuestion.answered(publishedSample());
    await _pumpApp(
      tester,
      question,
      first: readyStartup(backups: FakeBackupFolder(), hasLostData: true),
    );
    expect(find.text(_said), findsNothing);

    await pumpRestored(tester, copyOfYesterday);
    expect(find.text(_restored), findsOneWidget);
    await tester.pump(_notice);

    expect(find.text(_said), findsOneWidget);
    await tester.pump(_notice);
  });

  testWidgets('an answer that comes after that restore is still told, once', (
    tester,
  ) async {
    final question = FakeVersionQuestion();
    await _pumpApp(tester, question);
    await pumpRestored(tester, copyOfYesterday);
    await tester.pump(_notice);

    question.answer(publishedSample());
    await waitForDatabase(tester);

    expect(find.text(_said), findsOneWidget);
    expect(question.asks, 1);
    await tester.pump(_notice);
  });

  testWidgets('the screen of the data that did not open asks nothing; after a '
      'copy restored there, the message follows that of the restore', (
    tester,
  ) async {
    final question = FakeVersionQuestion.answered(publishedSample());
    await _pumpApp(tester, question, first: failedStartup);
    expect(question.asks, 0);

    await pumpRestored(tester, copyOfYesterday);

    expect(question.asks, 1);
    expect(find.text(_restored), findsOneWidget);
    expect(find.text(_said), findsNothing);
    await tester.pump(_notice);
    expect(find.text(_said), findsOneWidget);
    await tester.pump(_notice);
  });
}
