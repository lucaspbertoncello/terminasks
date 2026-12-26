import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import 'drawn_part.dart';
import 'look_differences.dart';
import 'pump_and_compare.dart';
import 'pump_look.dart';
import 'today_look.dart';

void main() {
  final look = TodayLook.read('board');

  Rect placeOf(String path) => look.parts[path]?.rect ?? Rect.zero;

  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    Future<List<String>> differencesOf(
      WidgetTester tester,
      Widget child, {
      required String at,
      required Set<String> covers,
    }) {
      return pumpAndCompare(
        tester,
        look,
        child,
        at: at,
        covers: covers,
        tone: tone,
      );
    }

    group('nothing differs in the ${tone.name}', () {
      testWidgets('button with a key', (tester) async {
        final differences = await differencesOf(
          tester,
          DrawnPart(
            look,
            'newTaskButton',
            tone: tone,
            inside: [DrawnPart(look, 'newTaskButton/key', tone: tone)],
          ),
          at: 'newTaskButton',
          covers: {'newTaskButton', 'newTaskButton/key'},
        );

        expect(differences, isEmpty);
      });

      testWidgets('title with a line across it', (tester) async {
        final differences = await differencesOf(
          tester,
          KeyedSubtree(
            key: const ValueKey('card:run'),
            child: DrawnPart(look, 'card:run/title', tone: tone),
          ),
          at: 'card:run/title',
          covers: {'card:run/title'},
        );

        expect(differences, isEmpty);
      });

      testWidgets('button that is almost transparent', (tester) async {
        final differences = await differencesOf(
          tester,
          Opacity(
            opacity: 0.42,
            child: DrawnPart(
              look,
              'clearFilters',
              tone: tone,
              border: colors.line,
              ground: const Color(0x00000000),
              inside: [
                DrawnPart(
                  look,
                  'clearFilters/key',
                  tone: tone,
                  border: colors.line2,
                  ground: colors.bg2,
                ),
              ],
            ),
          ),
          at: 'clearFilters',
          covers: {'clearFilters', 'clearFilters/key'},
        );

        expect(differences, isEmpty);
      });
    });
  }

  testWidgets('a card and its column have a title each', (tester) async {
    final differences = await pumpAndCompare(
      tester,
      look,
      DrawnPart(
        look,
        'column:todo',
        inside: [
          DrawnPart(look, 'column:todo/title', text: '─ a fazer'),
          DrawnPart(
            look,
            'card:essay',
            inside: [DrawnPart(look, 'card:essay/title')],
          ),
        ],
      ),
      at: 'column:todo',
      covers: {
        'column:todo',
        'column:todo/title',
        'card:essay',
        'card:essay/title',
      },
    );

    expect(differences, isEmpty);
  });

  testWidgets('a part may be in another place, with its points', (
    tester,
  ) async {
    const shift = Offset(-138, 0);
    await pumpLook(
      tester,
      look,
      KeyedSubtree(
        key: const ValueKey('newTaskButton'),
        child: DrawnPart(look, 'newTaskButton/key'),
      ),
      at: placeOf('newTaskButton/key').shift(shift),
      tone: Tone.dark,
    );

    Future<List<String>> differences(Offset Function(String)? shiftOf) {
      return lookDifferences(
        tester,
        look,
        tone: Tone.dark,
        covers: (path) => path == 'newTaskButton/key',
        shiftOf: shiftOf,
      );
    }

    expect(await differences((_) => shift), isEmpty);
    expect(await differences(null), hasLength(1));
  });

  testWidgets('what is out of the key given is not compared', (tester) async {
    await pumpLook(
      tester,
      look,
      Stack(
        children: [
          DrawnPart(look, 'filterLabel'),
          KeyedSubtree(
            key: const ValueKey('panel'),
            child: DrawnPart(look, 'filterLabel'),
          ),
        ],
      ),
      at: placeOf('filterLabel'),
      tone: Tone.dark,
    );

    Future<List<String>> differences(Key? within) {
      return lookDifferences(
        tester,
        look,
        tone: Tone.dark,
        covers: (path) => path == 'filterLabel',
        within: within,
      );
    }

    expect(await differences(null), ['filterLabel: is on the screen 2 times']);
    expect(await differences(const ValueKey('panel')), isEmpty);
  });

  testWidgets('to cover no part is a mistake', (tester) async {
    await pumpLook(
      tester,
      look,
      const SizedBox(),
      at: Rect.zero,
      tone: Tone.dark,
    );

    await expectLater(
      lookDifferences(tester, look, tone: Tone.dark, covers: (_) => false),
      throwsArgumentError,
    );
  });
}
