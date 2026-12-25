import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/filters/clear_filters_button.dart';
import 'package:terminasks/ui/board/filters/filter_button.dart';
import 'package:terminasks/ui/board/filters/filter_words.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/right_cut.dart';
import 'package:terminasks/ui/board/filters/search_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line of the filters: a button for each facet, the search, the button
/// that takes them all away and how many tasks are shown.
///
/// Who uses it gives it the room up to the right side of the window, with no
/// margin there: what does not fit is cut at that side, as in today's app.
class FilterBar extends StatefulWidget {
  /// Creates the line of [filter].
  const FilterBar({
    required this.filter,
    required this.categories,
    required this.countsOf,
    required this.shownCount,
    required this.dayCount,
    required this.openFacet,
    required this.onOpenFacet,
    required this.onToggle,
    required this.onClear,
    required this.onClearAll,
    required this.onSearch,
    required this.onLeaveSearch,
    required this.searchFocus,
    super.key,
  });

  /// What is chosen and looked for.
  final BoardFilter filter;

  /// The categories there are.
  final List<Category> categories;

  /// The tasks each option would bring, asked in [State.build] of the line and
  /// only for the open facet.
  final Map<String, int> Function(FilterFacet facet) countsOf;

  /// How many tasks of the day the filter keeps.
  final int shownCount;

  /// How many tasks the day has.
  final int dayCount;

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

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  static const double _gap = 8;

  // Besides the gap, after the label and before the count.
  static const double _margin = 4;

  // Of each button and of the first line of its list.
  final Map<FilterFacet, ({FocusNode button, FocusNode list})> _focusNodes = {
    for (final facet in FilterFacet.values)
      facet: (button: FocusNode(), list: FocusNode()),
  };

  @override
  void dispose() {
    for (final (:button, :list) in _focusNodes.values) {
      button.dispose();
      list.dispose();
    }
    super.dispose();
  }

  /// As in today's app, it also closes the list that is open.
  void _clearAll() {
    if (widget.openFacet != null) {
      widget.onOpenFacet(null);
    }
    widget.onClearAll();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    final wideGap = SizedBox(width: metrics.snap(_gap + _margin));
    return ClipRect(
      clipper: const RightCut(),
      child: OverflowBox(
        alignment: Alignment.topLeft,
        maxWidth: double.infinity,
        fit: OverflowBoxFit.deferToChild,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FilterWords(
              'filtrar',
              isFaint: true,
              key: ValueKey('filterLabel'),
            ),
            wideGap,
            for (final MapEntry(key: facet, value: nodes)
                in _focusNodes.entries) ...[
              _FacetButton(
                widget,
                facet: facet,
                nodes: nodes,
                counts: widget.openFacet?.facet == facet
                    ? widget.countsOf(facet)
                    : const {},
              ),
              gap,
            ],
            SearchField(
              text: widget.filter.text,
              focusNode: widget.searchFocus,
              onSearch: widget.onSearch,
              onLeave: widget.onLeaveSearch,
            ),
            gap,
            ClearFiltersButton(
              isActive: widget.filter.isActive,
              onClear: _clearAll,
            ),
            if (widget.filter.isActive) ...[
              wideGap,
              FilterWords(
                '${widget.shownCount} de ${widget.dayCount}',
                key: const ValueKey('filterCount'),
              ),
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
    required this.nodes,
    required this.counts,
  });

  final FilterBar bar;
  final FilterFacet facet;

  // Of the button and of the first line of its list.
  final ({FocusNode button, FocusNode list}) nodes;

  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    return FilterButton(
      facet: facet,
      filter: bar.filter,
      categories: bar.categories,
      counts: counts,
      openFacet: bar.openFacet,
      focusNode: nodes.button,
      listFocusNode: nodes.list,
      onOpenFacet: bar.onOpenFacet,
      onToggle: (code) => bar.onToggle(facet, code),
      onClear: () => bar.onClear(facet),
    );
  }
}
