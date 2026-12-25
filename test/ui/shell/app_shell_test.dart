import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/board_screen.dart';
import 'package:terminasks/ui/board/board_top_bar.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/board_layers.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_layer.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/notice/toast_stack_view.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/input/press_tone_key.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/pump/pump_toasts.dart';

const String _unknown = 'E187: modo desconhecido: sepia · use claro ou escuro';
const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';
const WriteFailure _refusal = WriteFailure(isDiskFull: false, cause: 'busy');

final Finder _ground = find.byKey(const ValueKey('ground'));
final Finder _titleBar = find.byKey(const ValueKey('titleBar'));

void main() {
  testWidgets('says that the saved tone is unknown for 2,6 s', (tester) async {
    await pumpShell(tester, home: const AppShell(unknownTone: 'sepia'));
    await tester.pump();

    expect(styleOf(tester, _unknown)?.color, clayPalette(Tone.dark).red);
    expect(tester.takeAnnouncements().map((said) => said.message), [_unknown]);

    await tester.pump(const Duration(milliseconds: 2599));
    expect(find.text(_unknown), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_unknown), findsNothing);
  });

  testWidgets('tells once, in a toast, how many tasks the day took', (
    tester,
  ) async {
    const notice = 'virou o dia: 1 tarefa foi para atrasado';
    await pumpShell(tester, home: const AppShell(movedCount: 1));
    await tester.pump();

    expect(toastOf(notice), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(shownToasts, findsNothing);
    expect(tester.takeAnnouncements().map((said) => said.message), [notice]);
  });

  testWidgets('says for 7 s why the day was not turned', (tester) async {
    await pumpShell(tester, home: const AppShell(rolloverFailure: _refusal));
    await tester.pump();

    expect(styleOf(tester, _refused)?.color, clayPalette(Tone.dark).red);
    expect(tester.takeAnnouncements().map((said) => said.message), [_refused]);
    expect(shownToasts, findsNothing);

    await tester.pump(const Duration(milliseconds: 6999));
    expect(find.text(_refused), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_refused), findsNothing);
  });

  testWidgets('a day that was not turned matters more than an unknown tone', (
    tester,
  ) async {
    await pumpShell(
      tester,
      home: const AppShell(unknownTone: 'sepia', rolloverFailure: _refusal),
    );
    await tester.pump();

    expect(find.text(_refused), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('says nothing when there is nothing to tell', (tester) async {
    await pumpShell(tester);
    await tester.pump();

    expect(find.textContaining('modo desconhecido'), findsNothing);
    expect(shownToasts, findsNothing);
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets(
    'the places on the board and on the two bars are known together',
    (tester) async {
      await pumpShell(tester);

      final known = {
        for (final part in [BoardTopBar, BoardScreen, StatusBar])
          MotionPlaces.maybeOf(tester.element(find.byType(part))),
      };
      expect(known, [isNotNull]);
    },
  );

  testWidgets('the block at the foot says the mode of what is open', (
    tester,
  ) async {
    await pumpShell(tester);
    final layers = tester.container().read(openLayerProvider.notifier);
    expect(find.text('NORMAL'), findsOneWidget);

    layers.open(const HelpLayer());
    await tester.pump();
    expect(find.text('AJUDA'), findsOneWidget);

    layers.close();
    await tester.pump();
    expect(find.text('NORMAL'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a toast floats over the foot of the window for 3 s', (
    tester,
  ) async {
    await pumpShell(tester);
    tester.container().read(toastProvider.notifier).show('tarefa criada');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 280));

    expect(tester.getRect(shownToasts).bottom, 1080 - 48);
    expect(tester.getRect(shownToasts).center.dx, closeTo(960, 0.5));

    await tester.pump(const Duration(milliseconds: 2720));
    await tester.pumpAndSettle();
    expect(shownToasts, findsNothing);
  });

  testWidgets('the cards fly under what opens over the board, and the toasts '
      'are above it all', (tester) async {
    await pumpShell(tester);

    final frame = tester.widget<WindowFrame>(find.byType(WindowFrame));
    expect(frame.layers, [
      isA<CardFlightsLayer>(),
      isA<BoardLayers>(),
      isA<ToastStackView>(),
    ]);
  });

  testWidgets('a toast is painted over the window', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpShell(tester);
    tester.container().read(toastProvider.notifier).show('tarefa criada');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 280));

    final toast = tester.getRect(shownToasts);
    final (x, y) = (toast.left.round(), toast.center.dy.round());
    final pixels = await capturePixels(tester);
    expect(pixels.at(x - 1, y), colors.bg);
    expect(pixels.at(x, y), colors.line2);
    expect(pixels.at(x + 4, y), colors.bg1);

    await tester.pump(const Duration(milliseconds: 2720));
    await tester.pumpAndSettle();
  });

  testWidgets('a new tone changes the bar at the top at once and the ground '
      'in 300 ms', (tester) async {
    final from = clayPalette(Tone.dark);
    final to = clayPalette(Tone.light);
    await pumpShell(tester);
    expect(groundOf(tester, _ground), from.bg);

    await pressToneKey(tester);
    await tester.pump();
    expect(groundOf(tester, _titleBar), to.bg1);
    expect(groundOf(tester, _ground), from.bg);

    await tester.pump(const Duration(milliseconds: 150));
    expect(
      groundOf(tester, _ground),
      Color.lerp(from.bg, to.bg, Curves.ease.transform(0.5)),
    );
    await tester.pump(const Duration(milliseconds: 140));
    expect(groundOf(tester, _ground), isNot(to.bg));
    await tester.pump(const Duration(milliseconds: 10));
    expect(groundOf(tester, _ground), to.bg);
    await tester.pump(const Duration(seconds: 2));
  });
}
