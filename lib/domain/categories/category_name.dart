import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';

/// The most that the `length` of a name may be.
const int maxCategoryNameLength = 24;

/// Why a category may not have a name.
enum CategoryNameProblem {
  /// Nothing but spaces.
  empty(text: 'dê um nome à categoria'),

  /// Longer than [maxCategoryNameLength].
  tooLong(text: 'use até $maxCategoryNameLength letras'),

  /// Another category has it, whatever its accents and case.
  taken(text: 'já existe uma categoria com esse nome');

  const CategoryNameProblem({required this.text});

  /// What the screen tells.
  final String text;
}

/// Why a new category may not be called [name] beside the [existing] ones, or
/// null when it may.
CategoryNameProblem? categoryNameProblem(
  String name,
  Iterable<Category> existing,
) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return CategoryNameProblem.empty;
  }
  if (trimmed.length > maxCategoryNameLength) {
    return CategoryNameProblem.tooLong;
  }
  final key = categoryKey(trimmed);
  final isTaken = existing.any((other) => categoryKey(other.name) == key);
  return isTaken ? CategoryNameProblem.taken : null;
}

/// The form of [name] that no two categories share, as `sao joao`.
String categoryKey(String name) => plainText(name);

final RegExp _spaces = RegExp(r'\s+');

/// How [name] is written on a tag, as `+são-joão`.
String categoryTag(String name) {
  return '+${name.toLowerCase().trim().replaceAll(_spaces, '-')}';
}
