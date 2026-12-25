import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import '../oracle/oracle_file.dart';
import 'heatmap_state.dart';
import 'look_part.dart';

final Map<String, Object?> _states =
    (readOracleFile('heatmap_look.json') as Map<String, Object?>)['states']
        as Map<String, Object?>;

// What today's app writes in a part, without what is in the parts inside it.
String? _written(LookPart? part) => part?.own ?? part?.text;

void main() {
  test('there are 31 states, and all of them load', () {
    expect(_states, hasLength(31));
    for (final name in _states.keys) {
      expect(heatmapState(name).look.parts, isNotEmpty, reason: name);
    }
  });

  test('a state brings its window, its scroll and its categories', () {
    final state = heatmapState('heatmapSmallestScrolled');

    expect(state.window, const Size(980, 640));
    expect(state.scroll, 442);
    expect(state.categories, hasLength(5));
  });

  test('the empty data has no task', () {
    final state = heatmapState('heatmapEmpty');

    expect(state.heatmap.counts, isEmpty);
    expect(state.heatmap.categoryRows, isEmpty);
  });

  test('the long names are the ones of the file', () {
    final state = heatmapState('heatmapLongNames');

    expect(state.categories.first.name, 'Clientes e fornecedores');
    expect(state.heatmap.choice.filter.isActive, isTrue);
  });

  test('the map of each state has the title and the numbers that were '
      'measured', () {
    var measured = 0;
    for (final name in _states.keys) {
      final (:look, :heatmap, window: _, categories: _, scroll: _) =
          heatmapState(name);
      final title = look.parts['title'];
      if (title == null) {
        continue;
      }
      measured++;
      expect(_written(title), endsWith(heatmap.title), reason: name);
      expect(
        look.parts.containsKey('title/today'),
        heatmap.saysToday,
        reason: name,
      );
      // The smallest window has some of the numbers out of sight.
      for (final (index, stat) in heatmap.stats.indexed) {
        final part = 'stat:$index';
        if (!look.parts.containsKey(part)) {
          continue;
        }
        final reason = '$name, $part';
        expect(_written(look.parts['$part/name']), stat.name, reason: reason);
        // A window of little height has some names with no value in sight.
        final value = look.parts['$part/value'];
        if (value == null) {
          continue;
        }
        // The text of the value brings the small text after it, which is not
        // always measured apart.
        expect(_written(value), stat.value, reason: reason);
        expect(value.text, '${stat.value}${stat.note ?? ''}', reason: reason);
      }
      expect(
        look.parts.containsKey('stat:${heatmap.stats.length}'),
        isFalse,
        reason: name,
      );
    }
    expect(measured, 20);
  });
}
