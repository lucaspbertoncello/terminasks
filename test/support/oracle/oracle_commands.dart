import 'package:terminasks/domain/categories/category.dart';

import 'oracle_categories.dart';
import 'oracle_file.dart';
import 'oracle_tasks.dart';

/// A line of text that today's app read, with the categories it had then. The
/// answer is the text of the error, or the title, the hours, the priority and
/// the category of the task.
typedef OracleQuickLine = ({
  String text,
  List<Category> categories,
  Object answer,
});

/// The lines of `command_rules.json` that today's app read as a task.
List<OracleQuickLine> oracleQuickLines() {
  final file = readOracleFile('command_rules.json') as Map<String, Object?>;
  final categories = oracleCategories(file['categories']);
  return [
    for (final entry in oracleEntries(file['quickTasks']))
      (
        text: entry['text'] as String,
        categories: entry['hasNoCategories'] == true ? const [] : categories,
        answer: entry['error'] as String? ?? _task(entry['draft']),
      ),
  ];
}

/// The fonts of today's app, in its order: what is typed for each one, and its
/// name.
List<({String code, String name})> oracleFonts() {
  final file = readOracleFile('command_rules.json') as Map<String, Object?>;
  return [
    for (final entry in oracleEntries(file['fonts']))
      (code: entry['code'] as String, name: entry['name'] as String),
  ];
}

Object _task(Object? json) {
  final fields = json as Map<String, Object?>;
  return (
    title: fields['title'] as String,
    start: oracleTime(fields['startTime']),
    end: oracleTime(fields['endTime']),
    priority: oraclePriority(fields['priority']),
    categoryId: fields['categoryId'] as String?,
  );
}
