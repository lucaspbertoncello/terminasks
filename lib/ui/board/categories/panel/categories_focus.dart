import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/categories/panel/category_row_focus.dart';
import 'package:terminasks/ui/board/layer/line_focuses.dart';

/// The focus of each thing of the panel of the categories, and where it goes
/// when the panel moves it.
final class CategoriesFocus extends LineFocuses<CategoryRowFocus> {
  /// Creates the focus of a panel.
  CategoriesFocus() : super(CategoryRowFocus.new);

  /// The focus of the field of the new category.
  final FocusNode newName = FocusNode();

  @override
  FocusNode heirNode(CategoryRowFocus line) => line.delete;

  @override
  FocusNode get emptyNode => newName;

  @override
  void dispose() {
    super.dispose();
    newName.dispose();
  }
}
