import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/filters/clear_filters_button.dart';
import 'package:terminasks/ui/board/filters/filter_button.dart';
import 'package:terminasks/ui/board/filters/filter_scroller.dart';
import 'package:terminasks/ui/board/filters/filter_words.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/search_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line of the filters: a button for each facet, the search, the button
/// that takes them all away and how many tasks are shown.
///
/// In a room that is narrower than what it holds, it is cut at the right side
/// and scrolls sideways.
class FilterBar extends StatefulWidget {
  /// Creates the line of [filter].
  const FilterBar({
    required this.filter,
    required this.categories,
    required this.counts,
    required this.count,
    required this.openFacet,
    required this.onOpenFacet,
    required this.onToggle,
    required this.onClear,
    required this.onClearAll,
    required this.onSearch,
    required this.onLeaveSearch,
    required this.searchFocus,
    required this.categoryListFocus,
    super.key,
  });

  /// What is chosen and looked for.
  final BoardFilter filter;

  /// The categories there are.
  final List<Category> categories;

  /// The tasks that each option of the open list would bring, by its code.
  final Map<String, int> counts;

  /// How many tasks the filter keeps, in words, or null until the day is read.
  final String? count;

  /// The list that is open, and whether it takes the focus.
  final OpenFacet? openFacet;

  /// Asks for a list to be open, or for none.
  final ValueChanged<OpenFacet?> onOpenFacet;

  /// Asks to choose an option of a facet, or no longer.
  final void Function(FilterFacet facet, String code) onToggle;

  /// Asks to leave nothing chosen in a facet.
  final ValueChanged<FilterFacet> onClear;

  /// Asks to take every filter away.
  final VoidCallback onClearAll;

  /// Asks to look for other words.
  final ValueChanged<String> onSearch;

  /// Tells that Enter left the search.
  final VoidCallback onLeaveSearch;

  /// The focus of the search field.
  final FocusNode searchFocus;

  /// The focus of the first line of the list of the categories.
  final FocusNode categoryListFocus;

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  static const double _gap = 8;

  // Besides the gap, after the label and before the count.
  static const double _margin = 4;

  final Map<FilterFacet, FocusNode> _buttonFocus = {
    for (final facet in FilterFacet.values) facet: FocusNode(),
  };

  // Of the first line of each list but the one of the categories.
  final Map<FilterFacet, FocusNode> _listFocus = {
    for (final facet in FilterFacet.values)
      if (facet != FilterFacet.category) facet: FocusNode(),
  };

  @override
  void dispose() {
    for (final node in [..._buttonFocus.values, ..._listFocus.values]) {
      node.dispose();
    }
    super.dispose();
  }

  void _closeList() {
    if (widget.openFacet != null) {
      widget.onOpenFacet(null);
    }
  }

  /// As in today's app, it also closes the list that is open.
  void _clearAll() {
    _closeList();
    widget.onClearAll();
  }

  @override
  Widget build(BuildContext context) {
    final FilterBar(:filter, :count) = widget;
    final metrics = TerminalTheme.of(context).metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    final wideGap = SizedBox(width: metrics.snap(_gap + _margin));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'filtros',
      child: FilterScroller(
        onUserScroll: _closeList,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FilterWords(
              'filtrar',
              isFaint: true,
              key: ValueKey('filterLabel'),
            ),
            wideGap,
            for (final MapEntry(key: facet, value: focus)
                in _buttonFocus.entries) ...[
              _FacetButton(
                widget,
                facet: facet,
                focus: focus,
                listFocus: _listFocus[facet] ?? widget.categoryListFocus,
              ),
              gap,
            ],
            SearchField(
              text: filter.text,
              focusNode: widget.searchFocus,
              onSearch: widget.onSearch,
              onLeave: widget.onLeaveSearch,
            ),
            gap,
            ClearFiltersButton(isActive: filter.isActive, onClear: _clearAll),
            if (filter.isActive && count != null) ...[
              wideGap,
              FilterWords(count, key: const ValueKey('filterCount')),
            ],
          ],
        ),
      ),
    );
  }
}

/// The button of one facet, with what the line knows about it.
class _FacetButton extends StatelessWidget {
  const _FacetButton(
    this.bar, {
    required this.facet,
    required this.focus,
    required this.listFocus,
  });

  final FilterBar bar;
  final FilterFacet facet;
  final FocusNode focus;

  // Of the first line of its list.
  final FocusNode listFocus;

  @override
  Widget build(BuildContext context) {
    return FilterButton(
      facet: facet,
      filter: bar.filter,
      categories: bar.categories,
      counts: bar.counts,
      openFacet: bar.openFacet,
      focusNode: focus,
      listFocusNode: listFocus,
      onOpenFacet: bar.onOpenFacet,
      onToggle: (code) => bar.onToggle(facet, code),
      onClear: () => bar.onClear(facet),
    );
  }
}
