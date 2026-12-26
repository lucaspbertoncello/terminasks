import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/categories/panel/category_row_focus.dart';
import 'package:terminasks/ui/board/layer/line_focuses.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';

/// The focus of each thing of the panel of the categories, and where it goes
/// when the panel moves it.
final class CategoriesFocus extends LineFocuses<CategoryRowFocus> {
  /// Creates the focus of a panel.
  CategoriesFocus() : super(CategoryRowFocus.new);

  /// The focus of the field of the new category.
  final FocusNode newName = FocusNode();

  /// Who gets the focus when the line of the category [id], one of [before],
  /// goes and [left] are the ones that stay: `excluir` of the next line, or of
  /// the one before when it was the last, or the new category without any.
  FocusNode heirOf(
    String id, {
    required List<Category> before,
    required List<Category> left,
  }) {
    final heir = heirLine(
      id,
      before: [for (final category in before) category.id],
      left: [for (final category in left) category.id],
    );
    return heir == null ? newName : of(heir).delete;
  }

  @override
  void dispose() {
    super.dispose();
    newName.dispose();
  }
}
