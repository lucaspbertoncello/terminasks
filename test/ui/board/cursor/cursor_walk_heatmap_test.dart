import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/heatmap/heat_moves.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../../support/database/board_container.dart';

void main() {
  test('on the heatmap, which has no card, the walk goes from day to '
      'day', () async {
    final container = await boardContainer();
    container.read(viewProvider.notifier).put(AppView.heatmap);
    final day = container.read(openDayProvider);

    container.read(cursorWalkProvider).walk(CursorMove.right);

    expect(container.read(openDayProvider), heatMove(day, columns: 1));
  });
}
