import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'import_circles.dart';
import 'read_imports.dart';

/// The circles that the app has. Who makes a new one cuts it, and does not
/// write it here.
const List<Set<String>> _known = [
  // Stays: drift writes the classes of the rows in the file of the database.
  {
    'lib/data/categories/category_rows.dart',
    'lib/data/database/app_database.dart',
  },
  // The others are to be cut, and leave the list then.
  {
    'lib/ui/agenda/drag/agenda_drag_provider.dart',
    'lib/ui/board/actions/change_on_trip.dart',
    'lib/ui/board/actions/deselect_deleted.dart',
    'lib/ui/board/actions/lands_in_agenda.dart',
    'lib/ui/board/actions/save_on_trip.dart',
    'lib/ui/board/actions/task_actions.dart',
    'lib/ui/board/actions/task_actions_provider.dart',
    'lib/ui/board/actions/task_landing.dart',
    'lib/ui/board/day/day_turn_provider.dart',
    'lib/ui/board/layer/open_layer_provider.dart',
    'lib/ui/board/selection/arriving_card_provider.dart',
    'lib/ui/shell/dragging_provider.dart',
    'lib/ui/views/view_provider.dart',
  },
  {'lib/ui/agenda/agenda_body.dart', 'lib/ui/agenda/agenda_pane.dart'},
  {
    'lib/ui/agenda/item/agenda_block_face.dart',
    'lib/ui/agenda/item/agenda_task_block.dart',
  },
  {
    'lib/ui/sound/play_sound_provider.dart',
    'lib/ui/sound/sound_on_provider.dart',
  },
];

/// The imports of a small project: each file, by its name, and the names of what
/// it imports.
Map<String, List<String>> _imports(Map<String, List<String>> names) {
  return {
    for (final MapEntry(key: file, value: imported) in names.entries)
      'lib/$file.dart': [
        'package:flutter/widgets.dart',
        for (final name in imported) 'package:terminasks/$name.dart',
      ],
  };
}

void main() {
  group('importCircles finds', () {
    test('two files that import each other', () {
      final imports = _imports({
        'b': ['a'],
        'a': ['b'],
        'c': ['a'],
      });

      expect(importCircles(imports), [
        ['lib/a.dart', 'lib/b.dart'],
      ]);
    });

    test('three files, by the one that closes the way', () {
      final imports = _imports({
        'a': ['b'],
        'b': ['c', 'd'],
        'c': ['a'],
        'd': [],
      });

      expect(importCircles(imports), [
        ['lib/a.dart', 'lib/b.dart', 'lib/c.dart'],
      ]);
    });

    test('two circles apart, though one reaches the other', () {
      final imports = _imports({
        'a': ['b'],
        'b': ['a', 'c'],
        'c': ['d'],
        'd': ['c'],
      });

      expect(importCircles(imports), [
        ['lib/a.dart', 'lib/b.dart'],
        ['lib/c.dart', 'lib/d.dart'],
      ]);
    });

    test('a file that imports itself', () {
      expect(
        importCircles(
          _imports({
            'a': ['a'],
          }),
        ),
        [
          ['lib/a.dart'],
        ],
      );
    });
  });

  group('importCircles finds none', () {
    test('in a chain', () {
      final imports = _imports({
        'a': ['b'],
        'b': ['c'],
        'c': [],
      });

      expect(importCircles(imports), isEmpty);
    });

    test('where two ways lead to the same file', () {
      final imports = _imports({
        'a': ['b', 'c'],
        'b': ['d'],
        'c': ['d'],
        'd': [],
      });

      expect(importCircles(imports), isEmpty);
    });
  });

  group('the files in lib/', () {
    final circles = importCircles(readImports(Directory.current.path));

    test('make no new circle', () {
      final fresh = circles.where(
        (circle) => !_known.any((known) => known.containsAll(circle)),
      );

      expect(
        fresh,
        isEmpty,
        reason:
            'These files need each other. Take apart what many read from who '
            'changes it, or give from outside what the lower one looks for.',
      );
    });

    test('still make each circle of the list', () {
      final gone = _known.where((known) => !circles.any(known.containsAll));

      expect(gone, isEmpty, reason: 'It was cut: take it out of the list.');
    });
  });
}
