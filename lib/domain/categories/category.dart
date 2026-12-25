import 'package:terminasks/domain/categories/category_color.dart';

/// A subject that tasks are sorted by.
final class Category {
  /// Creates the category, with no space at the ends of [name].
  factory Category({
    required String id,
    required String name,
    required CategoryColor color,
  }) {
    return Category._(id, name.trim(), color);
  }

  const Category._(this.id, this.name, this.color);

  /// What tells this category from the others, and never changes.
  final String id;

  /// The name, as it was written.
  final String name;

  /// The color of its tag.
  final CategoryColor color;

  @override
  bool operator ==(Object other) =>
      other is Category &&
      other.id == id &&
      other.name == name &&
      other.color == color;

  @override
  int get hashCode => Object.hash(id, name, color);

  @override
  String toString() => 'Category($id, $name, ${color.code})';
}
