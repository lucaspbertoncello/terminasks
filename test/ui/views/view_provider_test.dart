import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/database/board_with_settings.dart';
import '../../support/sound/recorded_sounds.dart';

void main() {
  test('the app opens on the board', () {
    expect(ProviderContainer.test().read(viewProvider), AppView.board);
  });

  test('the app opens on the view that the startup gives', () {
    final container = ProviderContainer.test(
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );

    expect(container.read(viewProvider), AppView.agenda);
  });

  test('put changes the view, and nothing else', () async {
    final sounds = RecordedSounds();
    final (container, settings) = await boardWithSettings(
      playSound: sounds.play,
    );
    container.read(selectedTaskProvider.notifier).select('t1');

    container.read(viewProvider.notifier).put(AppView.agenda);
    await pumpEventQueue();

    expect(container.read(viewProvider), AppView.agenda);
    expect(container.read(selectedTaskProvider), 't1');
    expect(sounds.asked, isEmpty);
    expect(container.read(statusMessageProvider), isNull);
    expect(settings.written, isEmpty);
  });
}
