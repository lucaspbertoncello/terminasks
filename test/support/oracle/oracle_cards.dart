import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/due_text.dart';
import 'package:terminasks/domain/tasks/task.dart';

import 'oracle_categories.dart';
import 'oracle_file.dart';
import 'oracle_tasks.dart';

/// What today's app shows of a fuse.
typedef OracleFuse = ({double left, bool isLit, bool isOver, String? text});

/// A card of today's app: the task, its category and the moment, and what is
/// expected of them.
typedef OracleCard = ({
  DateTime now,
  Task task,
  Category? category,
  DueKind kind,
  String mark,
  List<DueText> due,
  String label,
  OracleFuse? fuse,
});

/// The cards of today's app, in the order of the file.
List<OracleCard> oracleCards() {
  final file = _cardTexts();
  final categories = oracleCategories(file['categories']);
  return [
    for (final entry in oracleEntries(file['cards'])) _card(entry, categories),
  ];
}

/// The fuse of the task from 14:00 to 15:00 of 24/12/2026, and what is read
/// aloud of it, at each of the recorded moments.
List<({DateTime now, OracleFuse fuse, String spoken})> oracleFuseSeconds() {
  return [
    for (final entry in oracleEntries(_cardTexts()['fuseSeconds']))
      (
        now: DateTime.parse(entry['now'] as String),
        fuse: _fuse(entry),
        spoken: entry['spoken'] as String,
      ),
  ];
}

Map<String, Object?> _cardTexts() {
  return readOracleFile('card_texts.json') as Map<String, Object?>;
}

OracleCard _card(Map<String, Object?> entry, List<Category> categories) {
  final task = oracleTask(entry['task']);
  final fuse = entry['fuse'];
  return (
    now: DateTime.parse(entry['now'] as String),
    task: task,
    category: categories
        .where((category) => category.id == task.categoryId)
        .firstOrNull,
    kind: DueKind.values.byName(entry['kind'] as String),
    mark: entry['mark'] as String,
    due: [
      for (final part in oracleEntries(entry['due']))
        (
          text: part['text'] as String,
          kind: DueTextKind.values.byName(part['kind'] as String),
        ),
    ],
    label: entry['label'] as String,
    fuse: fuse == null ? null : _fuse(fuse as Map<String, Object?>),
  );
}

OracleFuse _fuse(Map<String, Object?> fields) {
  return (
    left: (fields['left'] as num).toDouble(),
    isLit: fields['isLit'] as bool,
    isOver: fields['isOver'] as bool,
    text: fields['text'] as String?,
  );
}
