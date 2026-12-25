import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';

/// How a task without a category is called.
const String noCategoryName = 'nenhuma';

/// What the list of categories offers for the text that was typed: the ones
/// that have it, whether the task may have none, and the name of the one that
/// can be created, when no other has it.
typedef CategoryChoices = ({
  List<Category> matches,
  bool hasNone,
  String? newName,
});

/// Looks for [typed] in the names of [categories], whatever the accents and the
/// case. With nothing typed, every one matches and the task may have none.
CategoryChoices categoryChoices(String typed, List<Category> categories) {
  final looked = categoryKey(typed);
  if (looked.isEmpty) {
    return (matches: categories, hasNone: true, newName: null);
  }
  final keys = [
    for (final category in categories)
      (category: category, key: categoryKey(category.name)),
  ];
  return (
    matches: [
      for (final (:category, :key) in keys)
        if (key.contains(looked)) category,
    ],
    hasNone: false,
    newName: keys.any((other) => other.key == looked) ? null : typed.trim(),
  );
}
