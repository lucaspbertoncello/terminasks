import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';

import 'pump_categories_panel.dart';
import 'pump_panel.dart';

/// Shows a panel whose list follows what it asks for, as the one of the app
/// does: it starts with [categories], and gives back the list, which the test
/// may change too.
///
/// With [isListLate], the panel hears the answer to a deletion before the list
/// changes, and otherwise after it. A deletion is refused when [isAccepted] is
/// false, and changes nothing.
Future<ValueNotifier<List<Category>>> pumpLivingPanel(
  WidgetTester tester, {
  required List<Category> categories,
  bool isListLate = false,
  bool isAccepted = true,
  Size physicalSize = const Size(1920, 1080),
}) async {
  final list = ValueNotifier(categories);
  addTearDown(list.dispose);

  Future<bool> delete(String id) async {
    if (!isAccepted) {
      return false;
    }
    if (isListLate) {
      Future.delayed(const Duration(milliseconds: 20), () => list.drop(id));
    } else {
      list.drop(id);
      // The screen follows the list before the answer comes.
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    return true;
  }

  await pumpPanel(
    tester,
    ValueListenableBuilder(
      valueListenable: list,
      builder: (_, shown, _) => loggedCategoriesPanel(shown, delete: delete),
    ),
    physicalSize: physicalSize,
  );
  await tester.pumpAndSettle();
  return list;
}

/// Changes the list of a panel from outside of it.
extension ChangeCategories on ValueNotifier<List<Category>> {
  /// Takes the category [id] out.
  void drop(String id) {
    value = [
      for (final category in value)
        if (category.id != id) category,
    ];
  }

  /// Puts [category] at the end.
  void put(Category category) => value = [...value, category];
}
