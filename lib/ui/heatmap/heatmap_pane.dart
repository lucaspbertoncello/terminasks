import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/heatmap/detail/heatmap_detail.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_map.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of the heatmap: the bar on top, the map of the year and the summary
/// of the stretch. It takes the size that it is given.
class HeatmapPane extends StatelessWidget {
  /// Creates the box of [heatmap], or one with only the bar when it is null.
  const HeatmapPane({
    required this.heatmap,
    required this.year,
    required this.choice,
    required this.categories,
    required this.hasFailed,
    required this.openFacet,
    required this.gridFocusNode,
    required this.onOpenFacet,
    required this.onStepYear,
    required this.onMeasure,
    required this.onUnit,
    required this.onToggleCategory,
    required this.onClearCategories,
    required this.onChooseMonth,
    required this.onOpenDay,
    required this.onOpenBoard,
    super.key,
  });

  // The box of a window of 1100, the widest that is narrow.
  static const double _widestNarrow = 1068;

  /// What the map and the summary show; null while nothing was read.
  final Heatmap? heatmap;

  /// The year that the bar says.
  final int year;

  /// What the bar shows as chosen.
  final HeatChoice choice;

  /// The categories there are.
  final List<Category> categories;

  /// Whether the last reading failed: the bar says so.
  final bool hasFailed;

  /// The list of options that is open.
  final OpenFacet? openFacet;

  /// The focus of the days.
  final FocusNode gridFocusNode;

  /// Asks for the list to be open, or for none.
  final ValueChanged<OpenFacet?> onOpenFacet;

  /// Asks for the year before, with -1, or the one after, with 1.
  final ValueChanged<int> onStepYear;

  /// Asks to measure something else.
  final ValueChanged<HeatMeasure> onMeasure;

  /// Asks for a click to choose something else.
  final ValueChanged<HeatUnit> onUnit;

  /// Asks for the category of a code to count, or no longer.
  final ValueChanged<String> onToggleCategory;

  /// Asks for every category to count.
  final VoidCallback onClearCategories;

  /// Hears the first day of the month whose name was pressed.
  final ValueChanged<Day> onChooseMonth;

  /// Hears the day that was pressed.
  final ValueChanged<Day> onOpenDay;

  /// What the button that goes to the board does.
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Heatmap',
      child: LayoutBuilder(
        builder: (_, constraints) => Container(
          key: const ValueKey('heatmap'),
          decoration: BoxDecoration(
            border: Border.all(color: colors.line2, width: metrics.hairline),
            borderRadius: BorderRadius.circular(TerminalCorners.panel),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              TerminalCorners.panel - metrics.hairline,
            ),
            child: _PaneParts(
              this,
              isNarrow: constraints.maxWidth <= _widestNarrow,
            ),
          ),
        ),
      ),
    );
  }
}

/// What [pane] has inside, from top to bottom, in the order of the Tab key.
class _PaneParts extends StatelessWidget {
  const _PaneParts(this.pane, {required this.isNarrow});

  final HeatmapPane pane;
  final bool isNarrow;

  @override
  Widget build(BuildContext context) {
    final heatmap = pane.heatmap;
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FocusPlace(
            0,
            child: HeatmapTools(
              year: pane.year,
              choice: pane.choice,
              categories: pane.categories,
              counts: heatmap?.counts ?? const {},
              hasFailed: pane.hasFailed,
              isNarrow: isNarrow,
              openFacet: pane.openFacet,
              onOpenFacet: pane.onOpenFacet,
              onStepYear: pane.onStepYear,
              onMeasure: pane.onMeasure,
              onUnit: pane.onUnit,
              onToggleCategory: pane.onToggleCategory,
              onClearCategories: pane.onClearCategories,
            ),
          ),
          if (heatmap != null) ...[
            FocusPlace(
              1,
              child: HeatmapMap(
                heatmap: heatmap,
                // It only counts for the first one, for which the map is made.
                entersInMotion: true,
                gridFocusNode: pane.gridFocusNode,
                onChooseMonth: pane.onChooseMonth,
                onOpenDay: pane.onOpenDay,
              ),
            ),
            Expanded(
              child: FocusPlace(
                2,
                child: HeatmapDetail(
                  heatmap: heatmap,
                  isNarrow: isNarrow,
                  onOpenBoard: pane.onOpenBoard,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
