import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_switcher.dart';

import '../../support/look/pump_and_compare.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_view_switcher.dart';

const Set<String> _parts = {
  'views',
  'views/view:status',
  'views/view:agenda',
  'views/view:heatmap',
  'views/indicator',
};

TodayLook _look(String state) {
  return TodayLook.read(state, file: 'agenda_look.json');
}

void main() {
  for (final tone in Tone.values) {
    for (final state in ['agenda', 'agendaSmallest']) {
      testWidgets('is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final differences = await pumpAndCompare(
          tester,
          _look(state),
          ViewSwitcher(shown: AppView.agenda, onShow: (_) {}),
          at: 'views',
          covers: _parts,
          tone: tone,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }

  // The comparison with today's app lets 1 px pass.
  testWidgets('leaves 2 px between the options', (tester) async {
    await pumpViewSwitcher(tester);

    final board = tester.getRect(viewOption(AppView.board));
    final agenda = tester.getRect(viewOption(AppView.agenda));
    final heatmap = tester.getRect(viewOption(AppView.heatmap));

    expect(agenda.left - board.right, moreOrLessEquals(2, epsilon: 0.01));
    expect(heatmap.left - agenda.right, moreOrLessEquals(2, epsilon: 0.01));
  });

  testWidgets('every part of the switcher was compared', (tester) async {
    for (final state in ['agenda', 'agendaSmallest']) {
      final parts = _look(state).parts.keys;

      expect(parts.where((path) => path.startsWith('views')), _parts);
    }
  });
}
