import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/board/filters/filter_button.dart';
import 'package:terminasks/ui/board/filters/filter_button_place.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_legend.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_options.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools_layout.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_year.dart';
import 'package:terminasks/ui/shared/bar_text/bar_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The bar at the top of the heatmap: the year, what the color measures, what a
/// click chooses, the categories that count and the legend of the colors.
class HeatmapTools extends StatefulWidget {
  /// Creates the bar of [year], with [choice] in it.
  const HeatmapTools({
    required this.year,
    required this.choice,
    required this.categories,
    required this.counts,
    required this.hasFailed,
    required this.isNarrow,
    required this.openFacet,
    required this.onOpenFacet,
    required this.onStepYear,
    required this.onMeasure,
    required this.onUnit,
    required this.onToggleCategory,
    required this.onClearCategories,
    super.key,
  });

  /// The year of the map on the screen.
  final int year;

  /// What is chosen.
  final HeatChoice choice;

  /// The categories there are.
  final List<Category> categories;

  /// How many are done in the year by the code of each category; empty while
  /// nothing was read.
  final Map<String, int> counts;

  /// Whether the reading of the tasks failed: the bar says so.
  final bool hasFailed;

  /// Whether the window has up to 1100 px.
  final bool isNarrow;

  /// The list of options that is open.
  final OpenFacet? openFacet;

  /// Asks for the list to be open, or for none.
  final ValueChanged<OpenFacet?> onOpenFacet;

  /// Asks for the year before, with -1, or the one after, with 1.
  final ValueChanged<int> onStepYear;

  /// Asks to measure something else.
  final ValueChanged<HeatMeasure> onMeasure;

  /// Asks for a click to choose another stretch.
  final ValueChanged<HeatUnit> onUnit;

  /// Asks to count a category, or no longer.
  final ValueChanged<String> onToggleCategory;

  /// Asks to count every category.
  final VoidCallback onClearCategories;

  @override
  State<HeatmapTools> createState() => _HeatmapToolsState();
}

class _HeatmapToolsState extends State<HeatmapTools> {
  // Of the button of the categories and of the first line of its list.
  final FocusNode _buttonFocus = FocusNode();
  final FocusNode _listFocus = FocusNode();

  @override
  void dispose() {
    _buttonFocus.dispose();
    _listFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final HeatmapTools(:choice) = widget;
    return Container(
      key: const ValueKey('tools'),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: HeatmapToolsLayout(
        isNarrow: widget.isNarrow,
        children: [
          HeatmapYear(year: widget.year, onStep: widget.onStepYear),
          HeatmapOptions(
            name: 'medir',
            partName: 'measure',
            values: HeatMeasure.values,
            codeOf: (measure) => measure.code,
            labelOf: (measure) => measure.label,
            chosen: choice.measure,
            onChoose: widget.onMeasure,
          ),
          HeatmapOptions(
            name: 'selecionar',
            partName: 'unit',
            values: HeatUnit.values,
            codeOf: (unit) => unit.code,
            labelOf: (unit) => unit.label,
            chosen: choice.unit,
            onChoose: widget.onUnit,
          ),
          FilterButton(
            place: FilterButtonPlace.heatmap,
            facet: FilterFacet.category,
            filter: choice.filter,
            categories: widget.categories,
            counts: widget.counts,
            openFacet: widget.openFacet,
            focusNode: _buttonFocus,
            listFocusNode: _listFocus,
            onOpenFacet: widget.onOpenFacet,
            onToggle: widget.onToggleCategory,
            onClear: widget.onClearCategories,
          ),
          if (widget.hasFailed) const _Failure() else const HeatmapLegend(),
        ],
      ),
    );
  }
}

/// That the tasks could not be read, in the place of the legend.
class _Failure extends StatelessWidget {
  const _Failure();

  @override
  Widget build(BuildContext context) {
    return BarText(
      readFailureText,
      key: const ValueKey('failure'),
      color: TerminalTheme.of(context).colors.red,
    );
  }
}
