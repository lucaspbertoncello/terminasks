import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../support/pixels/color_slack.dart';

/// What was measured on today's app, in the dark tone and in the light one.
typedef _Measured = ({int dark, int light});

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);
    final agenda = TerminalTints(colors, tone).agenda;

    void expectColor(Color color, _Measured today) {
      final value = tone == Tone.dark ? today.dark : today.light;
      expect(color, isSameColorAs(Color(value), threshold: colorSlack));
    }

    group('in the ${tone.name} tone', () {
      test('the ground of an item is a share of its color', () {
        expectColor(
          agenda.ground(colors.violet, isHovered: false, isDone: false),
          (dark: 0xFF36333D, light: 0xFFDEDCF0),
        );
        expectColor(
          agenda.ground(colors.pink, isHovered: true, isDone: false),
          (dark: 0xFF4F3C44, light: 0xFFECC8D4),
        );
        expectColor(
          agenda.ground(colors.green, isHovered: true, isDone: true),
          (dark: 0xFF272A26, light: 0xFFEAEFE6),
        );
      });

      test('the one that moves is over the ground of a card', () {
        expectColor(agenda.movingGround(colors.pink), (
          dark: 0xFF604A52,
          light: 0xFFEDC5D6,
        ));
      });

      test('the title and the box take a hint of the color', () {
        expectColor(agenda.title(colors.violet), (
          dark: 0xFFE9E4EF,
          light: 0xFF2B283C,
        ));
        expectColor(agenda.boxBorder(colors.violet, isDone: false), (
          dark: 0xFFAFA3CF,
          light: 0xFF685DA6,
        ));
        expectColor(agenda.boxBorder(colors.pink, isDone: true), (
          dark: 0xFFD79DB6,
          light: 0xFFA25076,
        ));
      });

      test('the line across a done title lets 55% be seen', () {
        expect(
          agenda.struckLine,
          isSameColorAs(colors.fg3.withValues(alpha: 0.55)),
        );
      });

      test('the grip is 60% of the color', () {
        expect(
          agenda.grip(colors.violet),
          mixColors(colors.violet, 0.6, colors.fg3),
        );
      });

      test('the ground of a plate tells what became of the task', () {
        const today = <AgendaOutcome, (_Measured, _Measured)>{
          AgendaOutcome.done: (
            (dark: 0xFF313730, light: 0xFFD7E3D5),
            (dark: 0xFF3C473C, light: 0xFFC3D6C3),
          ),
          AgendaOutcome.late: (
            (dark: 0xFF40302F, light: 0xFFF4D7D2),
            (dark: 0xFF533A3A, light: 0xFFF0C4BF),
          ),
          AgendaOutcome.skipped: (
            (dark: 0xFF2D2C2A, light: 0xFFE7E6E2),
            (dark: 0xFF383734, light: 0xFFDBD9D5),
          ),
        };
        for (final MapEntry(key: outcome, value: (rest, under))
            in today.entries) {
          expectColor(agenda.plateGround(outcome, isHovered: false), rest);
          expectColor(agenda.plateGround(outcome, isHovered: true), under);
        }
      });

      test('the drawing of a plate is of its color', () {
        expect(
          agenda.plateInk(AgendaOutcome.done),
          mixColors(colors.green, 0.85, colors.fg),
        );
        expect(
          agenda.plateInk(AgendaOutcome.late),
          mixColors(colors.red, 0.88, colors.fg),
        );
        expect(agenda.plateInk(AgendaOutcome.skipped), colors.fg3);
      });
    });
  }
}
