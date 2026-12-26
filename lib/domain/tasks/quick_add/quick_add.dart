import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';
import 'package:terminasks/domain/shared/words/words_of.dart';
import 'package:terminasks/domain/tasks/quick_add/quick_times.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// What a line of text gives: a task, or why there is none.
sealed class QuickAdd {
  /// What every answer is.
  const QuickAdd();
}

/// The task that a line tells.
final class QuickTask extends QuickAdd {
  /// The task of [draft].
  const QuickTask(this.draft);

  /// What the line tells of the task.
  final TaskDraft draft;
}

/// Why a line gives no task.
final class QuickProblem extends QuickAdd {
  /// The problem that [text] tells.
  const QuickProblem(this.text);

  /// What the screen tells.
  final String text;
}

/// What the screen tells when a line has no word for a title.
const String missingTitleText = 'falta o título';

const String _longTitleText = 'use até $maxTaskTitleLength letras no título';

/// Reads [text] as a task of [day]. A word that starts with `+`, `!` or `@`
/// chooses the category, the priority or the hours; the others are the title.
///
/// The first wrong mark ends the reading. With no mark, the task has the first
/// of the [categories], medium priority and any time of the day.
QuickAdd readQuickAdd(
  String text, {
  required Day day,
  required List<Category> categories,
}) {
  final reading = _Reading(categories);
  for (final word in wordsOf(text)) {
    final problem = reading.take(word);
    if (problem != null) {
      return QuickProblem(problem);
    }
  }
  final title = reading.titleWords.join(' ');
  if (title.isEmpty) {
    return const QuickProblem(missingTitleText);
  }
  if (title.length > maxTaskTitleLength) {
    return const QuickProblem(_longTitleText);
  }
  return QuickTask(
    TaskDraft(
      title: title,
      description: '',
      day: day,
      times: reading.times,
      priority: reading.priority,
      categoryId: reading.categoryId,
      note: null,
    ),
  );
}

// What the words read so far tell of the task.
final class _Reading {
  _Reading(this.categories) : categoryId = categories.firstOrNull?.id;

  final List<Category> categories;
  final List<String> titleWords = [];
  String? categoryId;
  TaskPriority priority = TaskPriority.medium;
  TaskTimes times = TaskTimes.anyTime;

  // The problem of the word, or null when it was taken. A sign that stands
  // alone is a word of the title.
  String? take(String word) {
    final typed = word.substring(1);
    switch (word[0]) {
      case '+' when typed.isNotEmpty:
        final category = _categoryStartingWith(typed, categories);
        categoryId = category?.id;
        return category == null ? 'categoria não encontrada: $word' : null;
      case '!' when typed.isNotEmpty:
        final named = _priorityNamed(typed);
        priority = named ?? priority;
        return named == null ? 'prioridade inválida: $word' : null;
      case '@' when typed.isNotEmpty:
        final read = readQuickTimes(typed);
        times = read ?? times;
        return read == null ? 'horário inválido: $word' : null;
      default:
        titleWords.add(word);
        return null;
    }
  }
}

Category? _categoryStartingWith(String typed, List<Category> categories) {
  final start = plainText(typed);
  return categories
      .where((category) => plainText(category.name).startsWith(start))
      .firstOrNull;
}

// A priority answers to its name, to the first letter of it and to its level.
TaskPriority? _priorityNamed(String typed) {
  final written = plainText(typed);
  return TaskPriority.values.where((priority) {
    final name = plainText(priority.label);
    return [name, name[0], '${priority.level}'].contains(written);
  }).firstOrNull;
}
