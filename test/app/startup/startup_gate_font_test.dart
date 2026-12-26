import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/pump/pump_gate.dart';

const String _unknown = 'E186: fonte não encontrada: azul';

/// The font of what is inside the only [T] on the screen.
AppFont _fontOf<T>(WidgetTester tester) {
  return TerminalTheme.of(tester.element(find.byType(T))).font;
}

void main() {
  testWidgets('opens the app in the saved font, and says nothing of it', (
    tester,
  ) async {
    await pumpGate(tester, first: readyStartup(font: AppFont.plex));
    await tester.pump();

    expect(_fontOf<AppShell>(tester), AppFont.plex);
    expect(find.textContaining('fonte'), findsNothing);
  });

  testWidgets('hands the unknown font to the app, which tells it', (
    tester,
  ) async {
    await pumpGate(tester, first: readyStartup(unknownFont: 'azul'));
    await tester.pump();

    expect(find.text(_unknown), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a failure is told in Geist Mono, and trying again opens the '
      'app in the saved font', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(font: AppFont.fira),
    );
    expect(_fontOf<StartupFailureScreen>(tester), AppFont.geist);

    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();

    expect(_fontOf<AppShell>(tester), AppFont.fira);
    expect(tester.container().read(fontProvider), AppFont.fira);
  });

  testWidgets('trying again also tells the unknown font', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(unknownFont: 'azul'),
    );

    await tester.tap(find.text('tentar de novo'));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text(_unknown), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
