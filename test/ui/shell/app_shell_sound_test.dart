import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/input/press_character.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';
const StatusMessageKind _failure = StatusMessageKind.failure;

StatusMessageNotifier _messages(WidgetTester tester) {
  return tester.container().read(statusMessageProvider.notifier);
}

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  Future<void> pump(WidgetTester tester, {Widget home = const AppShell()}) {
    return pumpShell(tester, home: home, playSound: sounds.play);
  }

  testWidgets('a failure on the status bar is heard, and leaves in silence', (
    tester,
  ) async {
    await pump(tester);

    _messages(tester).showFailure(_refused);
    expect(sounds.asked, [AppSound.error]);

    await tester.pump(failureNotice);
    expect(find.text(_refused), findsNothing);
    expect(sounds.asked, [AppSound.error]);
  });

  testWidgets('the same failure twice in a row is heard twice', (tester) async {
    await pump(tester);

    _messages(tester)
      ..showFailure(_refused)
      ..showFailure(_refused);

    expect(sounds.asked, [AppSound.error, AppSound.error]);
    await tester.pump(failureNotice);
  });

  testWidgets('what is not a failure is silent', (tester) async {
    await pump(tester);

    _messages(tester)
      ..show('cancelado')
      ..show('tarefa excluída', kind: StatusMessageKind.success);

    expect(sounds.asked, isEmpty);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a failure that was cut short, and comes back after another '
      'one, is heard only the first time', (tester) async {
    await pump(tester);
    _messages(tester)
      ..showWhenFree('a cópia não saiu', kind: _failure)
      ..showFailure(_refused);
    await tester.pump();
    expect(find.text('a cópia não saiu'), findsNothing);
    expect(sounds.asked, [AppSound.error, AppSound.error]);

    await tester.pump(failureNotice);

    expect(find.text('a cópia não saiu'), findsOneWidget);
    expect(sounds.asked, [AppSound.error, AppSound.error]);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a failure that waits for its turn is heard when it shows', (
    tester,
  ) async {
    await pump(tester);

    _messages(tester)
      ..show('cancelado')
      ..showWhenFree('a cópia não saiu', kind: _failure);
    expect(sounds.asked, isEmpty);

    await tester.pump(const Duration(milliseconds: 2600));
    expect(sounds.asked, [AppSound.error]);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the question of whether to delete a task is no failure', (
    tester,
  ) async {
    await pump(tester);

    layersOf(tester).open(DeleteQuestionLayer(sampleTask()));
    await tester.pump();

    expect(sounds.asked, [AppSound.open]);
  });

  testWidgets('a tone that the app does not know is heard as it opens', (
    tester,
  ) async {
    await pump(tester, home: const AppShell(unknownTone: 'sepia'));
    await tester.pump();

    expect(sounds.asked, [AppSound.error]);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the sound that was turned off and could not be saved is off '
      'also for that failure', (tester) async {
    await pump(tester);
    final settings = tester.container().read(settingsRepositoryProvider);
    expect(settings, isA<FakeSettingsRepository>());
    (settings as FakeSettingsRepository).failure = Exception('disk full');

    await pressCharacter(tester, 'm');
    await tester.pump();

    expect(find.text('não consegui salvar o som'), findsOneWidget);
    expect(sounds.asked, isEmpty);
    await tester.pump(const Duration(seconds: 3));
  });
}
