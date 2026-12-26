import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/fakes/fake_link_opener.dart';
import '../../support/input/click_on.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/version/sample_answer.dart';
import '../../support/version/sample_published.dart';

final Finder _button = find.byKey(const ValueKey('newVersion'));
const String _refused = 'não deu para abrir a página da versão';

/// Shows the app of 1.1.0 once it knows that there is the 1.2.0, and returns
/// who opens its links.
Future<FakeLinkOpener> _pumpApp(WidgetTester tester) async {
  await pumpShell(
    tester,
    overrides: [
      appBuildProvider.overrideWithValue(AppBuild.named('1.1.0')),
      readLatestVersionProvider.overrideWithValue(
        () async => publishedSample(),
      ),
    ],
  );
  await waitForDatabase(tester);
  return tester.container().read(fakeLinkOpenerProvider);
}

void main() {
  for (final (system, address) in [
    (TargetPlatform.windows, windowsInstaller),
    (TargetPlatform.linux, linuxInstaller),
    (TargetPlatform.macOS, macosInstaller),
    (TargetPlatform.android, samplePage),
  ]) {
    testWidgets('on ${system.name} a click opens its download', (tester) async {
      final links = await _pumpApp(tester);

      await clickOn(tester, _button);

      expect(links.opened, [address]);
      expect(find.text(_refused), findsNothing);
    }, variant: TargetPlatformVariant.only(system));
  }

  testWidgets('when it does not open, the bar says so as a failure', (
    tester,
  ) async {
    final links = await _pumpApp(tester);
    links.canOpen = false;

    await clickOn(tester, _button);
    await tester.pump();

    expect(styleOf(tester, _refused)?.color, clayPalette(Tone.dark).red);
  });

  testWidgets('a refusal that comes after the bar left the screen is dropped', (
    tester,
  ) async {
    final links = await _pumpApp(tester);
    final answer = Completer<bool>();
    links.held = answer.future;
    await clickOn(tester, _button);

    await tester.pumpWidget(const SizedBox());
    answer.complete(false);
    await tester.pump();

    expect(links.opened, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
