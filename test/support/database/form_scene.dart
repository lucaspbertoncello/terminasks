import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import 'actions_scene.dart';
import 'board_container.dart';

/// The form of a task open over a board that has loaded.
final class FormScene {
  FormScene._(this.board, this._target, this._screen);

  /// Opens the form of [target], a new task when it is not given, over a board
  /// with [tasks], some of them [removed] from their day, and the routines
  /// that have [parts]. The [categories] take the place of the five of a new
  /// database, and [openDay] the place of today. The notes of [book] are saved
  /// ahead of the tasks, and [beforeOpening] is done on the board, which has
  /// loaded unless [awaitsBoard] is false.
  static Future<FormScene> of(
    List<Task> tasks, {
    TaskFormTarget target = const NewTaskTarget(),
    List<RoutinePart> parts = const [],
    Set<String> removed = const {},
    List<Category>? categories,
    Day? openDay,
    NoteBook? book,
    bool awaitsBoard = true,
    Future<void> Function(ProviderContainer board)? beforeOpening,
    List<Override> overrides = const [],
  }) async {
    final board = await ActionsScene.of(
      tasks,
      parts: parts,
      removed: removed,
      categories: categories,
      book: book,
      overrides: overrides,
    );
    final container = board.container;
    if (openDay != null) {
      container.read(openDayProvider.notifier).open(openDay);
    }
    if (awaitsBoard) {
      await boardLoaded(container);
    }
    await beforeOpening?.call(container);
    final screen = container.listen(taskFormProvider(target), (_, _) {});
    return FormScene._(board, target, screen);
  }

  /// The board under the form.
  final ActionsScene board;

  final TaskFormTarget _target;
  final ProviderSubscription<TaskFormState> _screen;

  /// What the form shows.
  TaskFormState get state => _screen.read();

  /// What the person may do in the form.
  TaskFormNotifier get form =>
      board.container.read(taskFormProvider(_target).notifier);

  /// Every category the board knows.
  List<Category> get categories =>
      board.container.read(categoriesProvider).value ?? const [];

  /// Closes the form, and with it lets its state go.
  void close() => _screen.close();

  /// Does [act] behind another write, and closes the form and lets its state go
  /// before that write ends. Gives how [act] ended.
  Future<T> closeDuring<T>(Future<T> Function() act) async {
    final ahead = Completer<void>();
    unawaited(board.container.read(writeQueueProvider).run(() => ahead.future));
    final ended = act();
    close();
    await pumpEventQueue();
    expect(board.container.read(taskFormProvider(_target).exists), isFalse);
    ahead.complete();
    return ended;
  }
}
