import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/tasks/sample_draft.dart';

void main() {
  test('onDay changes the day and nothing else', () {
    final draft = sampleDraft();

    final moved = draft.onDay(Day(2026, 12, 28));

    expect(moved.day, Day(2026, 12, 28));
    expect(moved.title, draft.title);
    expect(moved.description, draft.description);
    expect(moved.times, draft.times);
    expect(moved.priority, draft.priority);
    expect(moved.categoryId, draft.categoryId);
  });
}
