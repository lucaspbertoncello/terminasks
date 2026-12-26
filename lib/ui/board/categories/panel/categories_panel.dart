import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/panel/category_row.dart';
import 'package:terminasks/ui/board/categories/panel/category_row_focus.dart';
import 'package:terminasks/ui/board/categories/panel/new_category_row.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The panel where the categories are renamed, recolored, deleted and created.
/// It reads no provider: who uses it does what it asks for.
class CategoriesPanel extends StatefulWidget {
  /// Creates the panel of [categories].
  const CategoriesPanel({
    required this.categories,
    required this.onCreate,
    required this.onRename,
    required this.onRecolor,
    required this.onAsk,
    required this.onDelete,
    super.key,
  });

  /// The categories, in the order of the list.
  final List<Category> categories;

  /// Creates a category; false when it was refused.
  final Future<bool> Function(String name) onCreate;

  /// Gives the category [id] a new name; false when it was refused.
  final Future<bool> Function(String id, String name) onRename;

  /// Gives the category [id] another color.
  final void Function(String id, CategoryColor color) onRecolor;

  /// Whether the category [id] is used. The question shows when it answers.
  final Future<bool> Function(String id) onAsk;

  /// Deletes the category [id]; false when it was refused.
  final Future<bool> Function(String id) onDelete;

  @override
  State<CategoriesPanel> createState() => _CategoriesPanelState();
}

class _CategoriesPanelState extends State<CategoriesPanel> {
  static const double _width = 660;

  // Between two lines, and after the last one.
  static const double _rowGap = 8;
  static const double _listGap = 14;

  final Map<String, CategoryRowFocus> _rows = {};
  final FocusNode _newName = FocusNode();

  // The only question that may be open.
  ({String id, bool isUsed})? _question;

  @override
  void didUpdateWidget(CategoriesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = {for (final category in widget.categories) category.id};
    for (final id in _rows.keys.toList()) {
      if (ids.contains(id)) {
        continue;
      }
      final gone = _rows.remove(id);
      // Its line is still on the screen until this frame ends.
      WidgetsBinding.instance.addPostFrameCallback((_) => gone?.dispose());
    }
  }

  @override
  void dispose() {
    for (final row in _rows.values) {
      row.dispose();
    }
    _newName.dispose();
    super.dispose();
  }

  Future<void> _ask(String id) async {
    final isUsed = await widget.onAsk(id);
    if (mounted) {
      setState(() => _question = (id: id, isUsed: isUsed));
    }
  }

  Future<void> _delete(String id) async {
    await widget.onDelete(id);
    if (mounted && _question?.id == id) {
      setState(() => _question = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return PanelBox(
      boxKey: const ValueKey('categories'),
      title: 'categorias',
      width: _width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.categories.isEmpty)
            Text(
              'nenhuma categoria ainda. crie a primeira abaixo.',
              key: const ValueKey('empty'),
              style: typography.body.copyWith(color: colors.fg3),
            )
          else
            Column(
              spacing: metrics.snap(_rowGap),
              children: [
                for (final category in widget.categories)
                  CategoryRow(
                    key: ValueKey('category:${category.id}'),
                    category: category,
                    focus: _rows.putIfAbsent(category.id, CategoryRowFocus.new),
                    isUsed: _question?.id == category.id
                        ? _question?.isUsed
                        : null,
                    onRename: (name) => widget.onRename(category.id, name),
                    onRecolor: (color) => widget.onRecolor(category.id, color),
                    onAsk: () => _ask(category.id),
                    onDelete: () => _delete(category.id),
                    onKeep: () => setState(() => _question = null),
                  ),
              ],
            ),
          SizedBox(height: metrics.snap(_listGap)),
          NewCategoryRow(focusNode: _newName, onCreate: widget.onCreate),
        ],
      ),
    );
  }
}
