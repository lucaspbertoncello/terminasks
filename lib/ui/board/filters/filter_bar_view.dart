import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/filter_count_text.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/category_list_focus_provider.dart';
import 'package:terminasks/ui/board/filters/filter_bar.dart';
import 'package:terminasks/ui/board/filters/filter_counts_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';

/// The line of the filters of the board. It tells the screen reader how many
/// tasks are shown, each time that changes.
class FilterBarView extends ConsumerStatefulWidget {
  /// Creates the line, which fills the room that it is given.
  const FilterBarView({required this.onLeaveSearch, super.key});

  /// Tells that Enter left the search.
  final VoidCallback onLeaveSearch;

  @override
  ConsumerState<FilterBarView> createState() => _FilterBarViewState();
}

class _FilterBarViewState extends ConsumerState<FilterBarView> {
  // What the line counted the last time the day was read, or null with no
  // filter.
  String? _count;

  // What is there when the app opens is not news.
  bool _wasRead = false;

  // Only for what the person does: the build watches the filter.
  BoardFilterNotifier get _filter => ref.read(boardFilterProvider.notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      boardProvider,
      (_, board) => _tellCount(board.value),
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(boardProvider).value;
    final open = ref.watch(openFacetProvider);
    final counts = open == null
        ? const <String, int>{}
        : ref.watch(filterCountsProvider(open.facet));
    return FilterBar(
      filter: ref.watch(boardFilterProvider),
      categories: ref.watch(categoriesProvider).value ?? const [],
      counts: counts,
      count: board == null ? null : _countOf(board),
      openFacet: open,
      onOpenFacet: _open,
      onToggle: (facet, code) => _filter.toggle(facet, code),
      onClear: (facet) => _filter.clear(facet),
      onClearAll: () => _filter.clearAll(),
      onSearch: (text) => _filter.search(text),
      onLeaveSearch: widget.onLeaveSearch,
      searchFocus: ref.watch(searchFocusProvider),
      categoryListFocus: ref.watch(categoryListFocusProvider),
    );
  }

  void _open(OpenFacet? facet) {
    final openFacet = ref.read(openFacetProvider.notifier);
    if (facet == null) {
      openFacet.close();
      return;
    }
    openFacet.open(facet.facet, isByKeyboard: facet.isByKeyboard);
  }

  void _tellCount(BoardView? board) {
    if (board == null) {
      return;
    }
    final count = board.isFiltered ? _countOf(board) : null;
    if (_wasRead && count != null && count != _count) {
      ref.read(announceProvider)(count);
    }
    _wasRead = true;
    _count = count;
  }

  String _countOf(BoardView board) {
    return filterCountText(shown: board.shownCount, total: board.dayCount);
  }
}
