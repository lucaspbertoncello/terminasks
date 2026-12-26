import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/panel/categories_focus.dart';
import 'package:terminasks/ui/board/categories/panel/category_row.dart';
import 'package:terminasks/ui/board/categories/panel/new_category_row.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';
import 'package:terminasks/ui/shared/focus/focus_in_sight.dart';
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

  final CategoriesFocus _focus = CategoriesFocus();

  // The only question that may be open.
  ({String id, bool isUsed})? _question;

  // The last category asked about, until it is known whether it is used.
  String? _asked;

  // The categories that are being deleted.
  final Set<String> _deleting = {};

  @override
  void initState() {
    super.initState();
    // The focus arrives when the field is on the screen.
    final first = widget.categories.firstOrNull;
    (first == null ? _focus.newName : _focus.of(first.id).name).requestFocus();
  }

  @override
  void didUpdateWidget(CategoriesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final CategoriesPanel(categories: before) = oldWidget;
    final left = widget.categories;
    if (_focus.newName.hasFocus && left.length != before.length) {
      keepInSight(_focus.newName);
    }
    for (final Category(:id) in before) {
      if (left.any((category) => category.id == id)) {
        continue;
      }
      _passFocusOf(id, () => _focus.heirOf(id, before: before, left: left));
      if (_question?.id == id) {
        _question = null;
      }
      _focus.forget(id);
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _ask(String id) async {
    if (_asked == id) {
      return;
    }
    _asked = id;
    final isUsed = await widget.onAsk(id);
    // Another one was asked about later, or this one was answered already.
    if (!mounted || _asked != id) {
      return;
    }
    _asked = null;
    if (widget.categories.any((category) => category.id == id)) {
      setState(() => _question = (id: id, isUsed: isUsed));
      giveFocusInSight(_focus.of(id).keep);
    }
  }

  void _keep(String id) {
    setState(() => _question = null);
    giveFocusInSight(_focus.of(id).delete);
  }

  Future<void> _delete(String id) async {
    // A second click before the answer asks nothing more.
    if (!_deleting.add(id)) {
      return;
    }
    final isDeleted = await widget.onDelete(id);
    _deleting.remove(id);
    // The line may be gone by now, and its question with it.
    if (!mounted || _question?.id != id) {
      return;
    }
    final categories = widget.categories;
    _passFocusOf(
      id,
      () => isDeleted
          ? _focus.heirOf(id, before: categories, left: categories)
          : _focus.of(id).delete,
    );
    setState(() => _question = null);
  }

  /// Gives the focus of the line [id] to who [findHeir] finds, unless it is
  /// somewhere else by now.
  void _passFocusOf(String id, FocusNode Function() findHeir) {
    passFocusOfLine(
      isInLine: _focus.isIn(id),
      isAsked: _question?.id == id,
      findHeir: findHeir,
    );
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
                    focus: _focus.of(category.id),
                    isUsed: _question?.id == category.id
                        ? _question?.isUsed
                        : null,
                    onRename: (name) => widget.onRename(category.id, name),
                    onRecolor: (color) => widget.onRecolor(category.id, color),
                    onAsk: () => _ask(category.id),
                    onDelete: () => _delete(category.id),
                    onKeep: () => _keep(category.id),
                  ),
              ],
            ),
          SizedBox(height: metrics.snap(_listGap)),
          NewCategoryRow(focusNode: _focus.newName, onCreate: widget.onCreate),
        ],
      ),
    );
  }
}
