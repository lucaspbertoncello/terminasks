import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/fields/category_field.dart';
import 'package:terminasks/ui/board/form/pickers/form_picker.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';

/// The category under its name.
class CategoryColumn extends StatelessWidget {
  /// Creates the field of [category] under its name.
  const CategoryColumn({
    required this.category,
    required this.categories,
    required this.changes,
    required this.isOpen,
    required this.onShow,
    super.key,
  });

  /// The category of the form; null when the task has none.
  final Category? category;

  /// Every category.
  final List<Category> categories;

  /// Who the field tells what the person does.
  final TaskFormChanges changes;

  /// Whether the list is open.
  final bool isOpen;

  /// Asks for a picker to be open, or to close.
  final ShowFormPicker onShow;

  @override
  Widget build(BuildContext context) {
    return FormLabel(
      'categoria:',
      labelKey: const ValueKey('label:7'),
      child: CategoryField(
        key: const ValueKey('categoryField'),
        category: category,
        categories: categories,
        isOpen: isOpen,
        onShow: ({required isOpen}) =>
            onShow(FormPicker.category, isOpen: isOpen),
        onCategory: changes.setCategory,
        onCreate: changes.createCategory,
      ),
    );
  }
}
