@Tags(['portrait'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/input/click_and_stay.dart';
import '../../support/look/command_scene.dart';
import '../../support/pixels/save_portrait.dart';
import '../../support/pixels/with_shadows.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_board.dart';
import '../../support/pump/pump_categories_panel.dart';
import '../../support/pump/pump_command_app.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_routine_list.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final tone in Tone.values) {
    testWidgets('draws the panel of the categories with its question in '
        '${tone.code}', (tester) async {
      final scene = commandScene();
      await withShadows(() async {
        await pumpCommandApp(
          tester,
          categories: [...scene.categories, scene.unused],
          tone: tone,
        );
        await runCommand(tester, 'categorias');
        await clickAndStay(tester, rowPart('pes', 'delete'));

        await savePortrait(tester, 'categories_ask_${tone.code}');
      });
    }, variant: onWindows);

    testWidgets('draws the list of the fixed tasks with its question in '
        '${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpCommandApp(tester, tone: tone);
        await runCommand(tester, 'fixas');
        await clickAndStay(tester, routinePart('gym', 'stop'));

        await savePortrait(tester, 'routines_ask_${tone.code}');
      });
    }, variant: onWindows);

    testWidgets('draws the command line with its suggestions in '
        '${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpCommandApp(tester, tone: tone);
        await writeCommand(tester, '');
        await tester.pump();

        await savePortrait(tester, 'command_${tone.code}');
      });
    }, variant: onWindows);

    for (final font in [AppFont.plex, AppFont.ubuntu, AppFont.martian]) {
      testWidgets('draws the board in ${font.code}, in ${tone.code}', (
        tester,
      ) async {
        await withShadows(() async {
          await pumpBoard(tester, 'board', tone: tone, font: font);

          await savePortrait(tester, 'board_${font.code}_${tone.code}');
        });
      }, variant: onWindows);
    }
  }
}
