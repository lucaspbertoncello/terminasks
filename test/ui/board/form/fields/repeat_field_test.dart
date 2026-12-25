import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/fields/repeat_field.dart';

import '../../../../support/input/click_on.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/input/show_tooltip.dart';
import '../../../../support/pump/pump_themed.dart';

final Finder _days = find.byWidgetPredicate(
  (widget) => switch (widget.key) {
    ValueKey<String>(:final value) => value.startsWith('weekday:'),
    _ => false,
  },
);

Finder _part(String name) => find.byKey(ValueKey(name));

/// Shows the field alone, which changes as the form would, on a Thursday. Gives
/// what it asked, in order.
Future<List<String>> _pumpField(
  WidgetTester tester, {
  RepetitionKind kind = RepetitionKind.none,
}) async {
  final log = <String>[];
  final shown = ValueNotifier(Repetition.none.choosing(kind, weekday: 4));
  addTearDown(shown.dispose);
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: ValueListenableBuilder(
        valueListenable: shown,
        builder: (_, repetition, _) => RepeatField(
          repetition: repetition,
          onChoose: (kind) {
            log.add('repeat ${kind.name}');
            shown.value = shown.value.choosing(kind, weekday: 4);
          },
          onToggle: (weekday) {
            log.add('weekday $weekday');
            shown.value = shown.value.toggled(weekday);
          },
        ),
      ),
    ),
  );
  return log;
}

void main() {
  testWidgets('shows the four choices, in their order, under repetir:', (
    tester,
  ) async {
    await _pumpField(tester);

    final lefts = [
      for (final (name, label) in [
        ('none', 'não repete'),
        ('every', 'todo dia'),
        ('week', 'seg a sex'),
        ('pick', 'escolher dias'),
      ])
        tester
            .getTopLeft(
              find.descendant(
                of: _part('repeat:$name'),
                matching: find.text(label),
              ),
            )
            .dx,
    ];

    expect(find.text('repetir:'), findsOneWidget);
    expect(lefts, [...lefts]..sort());
  });

  testWidgets('a click on a choice tells its kind', (tester) async {
    final log = await _pumpField(tester);

    for (final name in ['every', 'week', 'pick', 'none']) {
      await clickOn(tester, _part('repeat:$name'));
      await tester.pumpAndSettle();
    }

    expect(log, [
      'repeat everyDay',
      'repeat workdays',
      'repeat chosen',
      'repeat none',
    ]);
  });

  testWidgets('Enter and Space choose', (tester) async {
    final log = await _pumpField(tester);

    await pressTab(tester);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);

    expect(log, ['repeat everyDay', 'repeat workdays']);
  });

  testWidgets('the seven days show only with escolher dias, each by its '
      'letter', (tester) async {
    await _pumpField(tester);
    expect(_days, findsNothing);

    await clickOn(tester, _part('repeat:pick'));
    await tester.pumpAndSettle();

    expect(_days, findsNWidgets(7));
    expect(
      [
        for (var day = 1; day <= 7; day++)
          tester
              .widget<Text>(
                find.descendant(
                  of: _part('weekday:$day'),
                  matching: find.byType(Text),
                ),
              )
              .data,
      ],
      ['s', 't', 'q', 'q', 's', 's', 'd'],
    );
  });

  testWidgets('a click on a day tells its weekday', (tester) async {
    final log = await _pumpField(tester, kind: RepetitionKind.chosen);

    await clickOn(tester, _part('weekday:2'));
    await clickOn(tester, _part('weekday:7'));

    expect(log, ['weekday 2', 'weekday 7']);
  });

  testWidgets('a day says its full name when the mouse stops on it', (
    tester,
  ) async {
    await _pumpField(tester, kind: RepetitionKind.chosen);

    await showTooltip(tester, tester.getCenter(_part('weekday:1')));

    expect(find.text('segunda-feira'), findsOneWidget);
  });
}
