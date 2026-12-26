import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';

import '../backup/fake_backups.dart';
import '../backup/still_backups.dart';
import 'pump_day.dart';
import 'pump_layers.dart';

/// Shows the whole app with the panel of the copies open and still,
/// over [backups], or in [state] whatever they are.
///
/// Gives the providers of the app.
Future<ProviderContainer> pumpBackupsLayer(
  WidgetTester tester, {
  FakeBackups? backups,
  BackupsState? state,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
}) async {
  final container = await pumpDay(
    tester,
    backups: backups,
    tone: tone,
    physicalSize: physicalSize,
    overrides: [if (state != null) stillBackups(state)],
  );
  layersOf(tester).open(const BackupsLayer());
  await settleLayer(tester);
  return container;
}
