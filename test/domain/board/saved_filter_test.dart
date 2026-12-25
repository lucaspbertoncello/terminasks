import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';

void main() {
  final filter = BoardFilter.empty
      .toggled(FilterFacet.category, 'c1')
      .toggled(FilterFacet.category, noCategoryCode)
      .toggled(FilterFacet.priority, '4')
      .toggled(FilterFacet.shift, 'evening')
      .toggled(FilterFacet.status, 'late');

  test('a saved filter comes back without its text', () {
    final saved = saveFilter(filter.withText('plantas'));

    expect(filterFromSaved(saved), filter);
    expect(saved, isNot(contains('plantas')));
  });

  for (final saved in [
    null,
    '',
    '{',
    '[]',
    '"category"',
    '{"category": 3}',
    '{"priority": ["9"]}',
    '{"shift": ["manha"], "status": [2], "other": ["x"]}',
  ]) {
    test('$saved is forgotten', () {
      expect(filterFromSaved(saved), BoardFilter.empty);
    });
  }

  test('what is good stays beside what is not', () {
    const saved =
        '{"category": 3, "priority": ["9", "4", "4", null], "status": ["done"]}';

    expect(
      filterFromSaved(saved),
      BoardFilter.empty
          .toggled(FilterFacet.priority, '4')
          .toggled(FilterFacet.status, 'done'),
    );
  });
}
