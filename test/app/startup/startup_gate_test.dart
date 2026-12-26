import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/input/press_tab.dart';
import '../../support/input/press_tone_key.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pump/pump_gate.dart';

final Finder _retry = find.text('tentar de novo');

void main() {
  testWidgets('a failure is told inside the frame of the window, in the dark', (
    tester,
  ) async {
    await pumpGate(tester, first: failedStartup);

    final screen = find.descendant(
      of: find.byType(WindowFrame),
      matching: find.byType(StartupFailureScreen),
    );
    expect(screen, findsOneWidget);
    expect(find.text('here/terminasks.sqlite'), findsOneWidget);
    expect(find.text('outro programa está usando o arquivo'), findsOneWidget);
    expect(find.byKey(const ValueKey('titleBar')), findsOneWidget);
    expect(find.byKey(const ValueKey('statusBar')), findsNothing);
    expect(
      groundOf(tester, find.byKey(const ValueKey('ground'))),
      clayPalette(Tone.dark).bg,
    );
  });

  testWidgets('opens the app in the saved tone', (tester) async {
    await pumpGate(tester, first: readyStartup(tone: Tone.light));

    expect(find.byType(StartupFailureScreen), findsNothing);
    final shell = tester.element(find.byType(AppShell));
    expect(TerminalTheme.of(shell).tone, Tone.light);
  });

  testWidgets('hands the unknown tone to the app, which tells it', (
    tester,
  ) async {
    await pumpGate(tester, first: readyStartup(unknownTone: 'sepia'));
    await tester.pump();

    expect(
      find.text('E187: modo desconhecido: sepia · use claro ou escuro'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('trying again opens the app, with its keys', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(),
    );

    // The button has the focus since the screen appeared.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(StartupFailureScreen), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);

    expect(await pressToneKey(tester), isTrue);
    expect(tester.container().read(toneProvider), Tone.light);
    await tester.pumpAndSettle();
    expect(find.text('modo claro'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('trying again opens the app in the saved tone', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(tone: Tone.light),
    );

    await tester.tap(_retry);
    await tester.pumpAndSettle();

    final shell = tester.element(find.byType(AppShell));
    expect(TerminalTheme.of(shell).tone, Tone.light);
  });

  testWidgets('trying again may fail for another reason, and again be tried', (
    tester,
  ) async {
    final results = [
      const StartupFailed(backups: null, reason: 'outro motivo'),
      readyStartup(),
    ];
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => results.removeAt(0),
    );

    await tester.tap(_retry);
    await tester.pumpAndSettle();
    expect(find.text('outro motivo'), findsOneWidget);
    expect(find.text('here/terminasks.sqlite'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('another click while it loads is ignored', (tester) async {
    final loads = <Completer<StartupResult>>[];
    await pumpGate(
      tester,
      first: failedStartup,
      load: () {
        loads.add(Completer());
        return loads.last.future;
      },
    );

    await tester.tap(_retry);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('tentando abrir…'));
    await tester.pump();
    expect(loads, hasLength(1));
    expect(find.byType(StartupFailureScreen), findsOneWidget);

    // Once it is over, trying again works.
    loads.last.complete(failedStartup);
    await tester.pumpAndSettle();
    await tester.tap(_retry);
    expect(loads, hasLength(2));
  });

  testWidgets('the keyboard still reaches the buttons after a click outside '
      'them', (tester) async {
    var loads = 0;
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async {
        loads++;
        return failedStartup;
      },
    );

    await tester.tapAt(const Offset(100, 900));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(loads, 0);

    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(loads, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('fechar closes the window', (tester) async {
    final window = await pumpGate(tester, first: failedStartup);

    await tester.tap(find.text('fechar'));

    expect(window.calls, ['close']);
  });

  testWidgets('a provider that fails is not tried again by itself', (
    tester,
  ) async {
    await pumpGate(tester, first: readyStartup());

    final retry = tester.container().retry;
    expect(retry, isNotNull);
    expect(retry?.call(0, Exception('no disk')), isNull);
  });
}
