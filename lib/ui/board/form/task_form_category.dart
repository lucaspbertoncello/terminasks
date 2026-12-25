import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/domain/categories/next_category_color.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Creates the category called [name], with the next color, and gives it; null
/// when it is refused, and the status bar says why.
Future<Category?> createFormCategory(Ref ref, String name) async {
  final messages = ref.read(statusMessageProvider.notifier);
  final existing = ref.read(categoriesProvider).value ?? const [];
  final problem = categoryNameProblem(name, existing);
  if (problem != null) {
    messages.show(problem.text, kind: StatusMessageKind.failure);
    return null;
  }
  final category = Category(
    id: ref.read(newIdProvider)(),
    name: name,
    color: nextCategoryColor(existing),
  );
  final categories = ref.read(categoriesRepositoryProvider);
  final failure = await writeInQueue(ref, () => categories.add(category));
  if (failure != null) {
    messages.showFailure(writeFailureText(failure));
    return null;
  }
  return category;
}
