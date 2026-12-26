import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/filters/filter_option_name.dart';
import 'package:terminasks/ui/board/filters/filter_option_row.dart';
import 'package:terminasks/ui/shared/focus/walk_focus.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/popover/list_divider.dart';

/// The lines of the list of a facet: the one of every option, and one for
/// each. The arrows walk them and go around.
class FilterList extends StatefulWidget {
  /// Creates the lines of [facet].
  const FilterList({
    required this.facet,
    required this.categories,
    required this.chosen,
    required this.counts,
    required this.firstFocusNode,
    required this.takesFocus,
    required this.onToggle,
    required this.onClear,
    super.key,
  });

  /// What the list filters by.
  final FilterFacet facet;

  /// The categories there are.
  final List<Category> categories;

  /// The codes that are chosen.
  final Set<String> chosen;

  /// How many tasks each option would bring, by its code.
  final Map<String, int> counts;

  /// The focus of the first line, by which who uses the list goes into it.
  final FocusNode firstFocusNode;

  /// Whether the first line takes the focus, as when a key opened the list.
  final bool takesFocus;

  /// Asks to choose an option, or no longer.
  final ValueChanged<String> onToggle;

  /// Asks to leave nothing chosen.
  final VoidCallback onClear;

  @override
  State<FilterList> createState() => _FilterListState();
}

class _FilterListState extends State<FilterList> {
  // Of the lines after the first one, by the code of the option.
  final Map<String, FocusNode> _focusNodes = {};

  @override
  void initState() {
    super.initState();
    if (widget.takesFocus) {
      // The focus arrives when the line is on the screen.
      widget.firstFocusNode.requestFocus();
    }
  }

  @override
  void didUpdateWidget(FilterList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.takesFocus && !oldWidget.takesFocus) {
      widget.firstFocusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = filterOptions(widget.facet, widget.categories);
    final nodes = [
      widget.firstFocusNode,
      for (final option in options)
        _focusNodes.putIfAbsent(option.code, FocusNode.new),
    ];
    return Semantics(
      container: true,
      label: widget.facet.label,
      child: HearKeys(
        onKey: (event) => walkFocus(nodes, event),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilterOptionRow(
              key: const ValueKey('option:0'),
              name: Text(widget.facet.allLabel, softWrap: false),
              spokenName: widget.facet.allLabel,
              isChosen: widget.chosen.isEmpty,
              focusNode: widget.firstFocusNode,
              onPressed: widget.onClear,
            ),
            const ListDivider(),
            for (final (index, option) in options.indexed)
              FilterOptionRow(
                key: ValueKey('option:${index + 1}'),
                name: FilterOptionName(
                  facet: widget.facet,
                  option: option,
                  categories: widget.categories,
                ),
                spokenName: option.name,
                count: widget.counts[option.code] ?? 0,
                isChosen: widget.chosen.contains(option.code),
                focusNode: nodes[index + 1],
                onPressed: () => widget.onToggle(option.code),
              ),
          ],
        ),
      ),
    );
  }
}
