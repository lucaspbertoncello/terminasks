import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/domain/categories/next_category_color.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

const String _goneText = 'categoria não encontrada';

/// What a change does to [category], one of the list, beside the [others].
typedef _Change = Future<bool> Function(
  Category category,
  List<Category> others,
);

/// What changes the categories, in the queue of the other writes. What was
/// saved is heard, and what was refused is told on the status bar.
///
/// Each one reads the list from the database when its turn comes, so that two
/// asked in a row do not run over each other.
class CategoryActions {
  /// Creates the actions over the providers of the app.
  const CategoryActions(this._ref);

  final Ref _ref;

  /// Creates the category called [name], at the end of the list and with the
  /// first free color. Gives null when it is refused.
  Future<Category?> create(String name) {
    return _withList(null, (existing) async {
      final problem = categoryNameProblem(name, existing);
      if (problem != null) {
        _tell(problem.text);
        return null;
      }
      final category = Category(
        id: _ref.read(newIdProvider)(),
        name: name,
        color: nextCategoryColor(existing),
      );
      await _ref.read(categoriesRepositoryProvider).add(category);
      _play(AppSound.create);
      return category;
    });
  }

  /// Calls [name] the category with this [id]. Gives false when it is refused
  /// or the category is gone.
  Future<bool> rename(String id, String name) {
    return _change(id, (category, others) async {
      final renamed = Category(id: id, name: name, color: category.color);
      if (renamed == category) {
        return true;
      }
      final problem = categoryNameProblem(name, others);
      if (problem != null) {
        _tell(problem.text);
        return false;
      }
      await _ref.read(categoriesRepositoryProvider).save(renamed);
      _play(AppSound.save);
      return true;
    });
  }

  /// Gives [color] to the category with this [id]. Gives false when it is
  /// refused or the category is gone.
  Future<bool> recolor(String id, CategoryColor color) {
    return _change(id, (category, _) async {
      if (category.color != color) {
        final recolored = Category(id: id, name: category.name, color: color);
        await _ref.read(categoriesRepositoryProvider).save(recolored);
        _play(AppSound.tick);
      }
      return true;
    });
  }

  /// Deletes the category with this [id]. Gives false when it is refused or the
  /// category is gone.
  Future<bool> delete(String id) {
    return _change(id, (_, _) async {
      await _ref.read(categoriesRepositoryProvider).delete(id);
      _play(AppSound.delete);
      return true;
    });
  }

  /// Runs [change] over the category with this [id], or tells that it is gone.
  Future<bool> _change(String id, _Change change) {
    return _withList(false, (existing) async {
      final category = existing.where((one) => one.id == id).firstOrNull;
      if (category == null) {
        _tell(_goneText);
        return false;
      }
      return change(category, [
        for (final one in existing)
          if (one.id != id) one,
      ]);
    });
  }

  /// Runs [write] in the queue, over the list as the database has it then.
  /// Gives [refused] when the database refuses the read or the write.
  Future<T> _withList<T>(
    T refused,
    Future<T> Function(List<Category> existing) write,
  ) async {
    final messages = _ref.read(statusMessageProvider.notifier);
    final categories = _ref.read(categoriesRepositoryProvider);
    try {
      return await _ref
          .read(writeQueueProvider)
          .run(() async => write(await categories.all()));
    } on WriteFailure catch (failure) {
      messages.showFailure(writeFailureText(failure));
      return refused;
    }
  }

  void _play(AppSound sound) => _ref.read(playSoundProvider)(sound);

  void _tell(String why) {
    _ref
        .read(statusMessageProvider.notifier)
        .show(why, kind: StatusMessageKind.failure);
  }
}
