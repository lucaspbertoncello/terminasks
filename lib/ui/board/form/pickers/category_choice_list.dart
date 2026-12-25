import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_choices.dart';
import 'package:terminasks/ui/board/form/pickers/category_choice_row.dart';
import 'package:terminasks/ui/board/form/pickers/category_create_row.dart';
import 'package:terminasks/ui/board/form/pickers/category_line.dart';
import 'package:terminasks/ui/shared/popover/list_divider.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The lines of what the search of the categories found, one of them marked.
class CategoryChoiceList extends StatefulWidget {
  /// Creates the lines of [choices].
  const CategoryChoiceList({
    required this.choices,
    required this.inUse,
    required this.marked,
    required this.followsMark,
    required this.onMark,
    required this.onPress,
    super.key,
  });

  /// What there is to choose.
  final CategoryChoices choices;

  /// The category of the task; null when it has none.
  final Category? inUse;

  /// The marked line, from the first one.
  final int marked;

  /// Whether the list scrolls to the marked line. It does not for the mouse,
  /// which marks what is under it: the list would run from it.
  final bool followsMark;

  /// Asks to mark a line.
  final ValueChanged<int> onMark;

  /// Hears the line that is pressed.
  final ValueChanged<int> onPress;

  @override
  State<CategoryChoiceList> createState() => _CategoryChoiceListState();
}

class _CategoryChoiceListState extends State<CategoryChoiceList> {
  static const double _maxHeight = 238;

  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(CategoryChoiceList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.followsMark &&
        (widget.marked != oldWidget.marked ||
            widget.choices != oldWidget.choices)) {
      // The list only knows how long it is after it is laid out.
      WidgetsBinding.instance.addPostFrameCallback((_) => _bringIntoView());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  TerminalMetrics get _metrics => TerminalTheme.of(context).metrics;

  int get _named {
    final (:matches, :hasNone, newName: _) = widget.choices;
    return matches.length + (hasNone ? 1 : 0);
  }

  bool get _hasDivider => widget.choices.newName != null && _named > 0;

  double get _length {
    final lines = _named + (widget.choices.newName == null ? 0 : 1);
    return lines * CategoryLine.heightIn(_metrics) +
        (_hasDivider ? ListDivider.heightIn(_metrics) : 0);
  }

  void _bringIntoView() {
    if (!mounted || !_scroll.hasClients) {
      return;
    }
    final isNew = widget.marked == _named;
    final height = CategoryLine.heightIn(_metrics);
    final top =
        widget.marked * height +
        (isNew && _hasDivider ? ListDivider.heightIn(_metrics) : 0);
    final position = _scroll.position;
    final least = top + height - position.viewportDimension;
    final target = max(min(least, top), min(top, _scroll.offset));
    if (target != _scroll.offset) {
      _scroll.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (:matches, :hasNone, :newName) = widget.choices;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Categorias',
      child: SizedBox(
        height: min(_metrics.snap(_maxHeight), _length),
        child: TerminalScrollArea(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, category) in [
                ...matches,
                if (hasNone) null,
              ].indexed)
                CategoryChoiceRow(
                  category,
                  key: ValueKey('row:$index'),
                  isInUse: category?.id == widget.inUse?.id,
                  isMarked: index == widget.marked,
                  onMark: () => widget.onMark(index),
                  onPressed: () => widget.onPress(index),
                ),
              if (_hasDivider) const ListDivider(),
              if (newName != null)
                CategoryCreateRow(
                  newName,
                  key: const ValueKey('create'),
                  isMarked: widget.marked == _named,
                  onMark: () => widget.onMark(_named),
                  onPressed: () => widget.onPress(_named),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
