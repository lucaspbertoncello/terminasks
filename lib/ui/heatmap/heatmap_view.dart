import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_moves.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_focus_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_pane.dart';
import 'package:terminasks/ui/heatmap/heatmap_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

/// The last map that was read, with the categories there were.
typedef _ShownHeatmap = ({Heatmap heatmap, List<Category> categories});

/// The heatmap of the year of the open day, with what the person does in it.
///
/// While another year does not arrive from the database, and after a failure,
/// the whole of it goes on showing the last map that was read. It still
/// answers, about the day that is open and what is chosen by then.
///
/// It plays what a press does here and nobody else tells: another day, another
/// view and the list that opens are already heard.
class HeatmapView extends ConsumerStatefulWidget {
  /// Creates the heatmap, which fills its room.
  const HeatmapView({super.key});

  @override
  ConsumerState<HeatmapView> createState() => _HeatmapViewState();
}

class _HeatmapViewState extends ConsumerState<HeatmapView> {
  static const double _around = 16;

  /// Null while nothing was read: there is only the bar.
  _ShownHeatmap? _shown;

  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    final heatmap = ref.listenManual(
      heatmapProvider,
      (_, heatmap) => setState(() => _receive(heatmap)),
    );
    _receive(heatmap.read());
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    return Padding(
      padding: EdgeInsets.all(TerminalTheme.of(context).metrics.snap(_around)),
      child: HeatmapPane(
        heatmap: shown?.heatmap,
        year:
            shown?.heatmap.year.year ??
            ref.watch(openDayProvider.select((day) => day.year)),
        choice: shown?.heatmap.choice ?? ref.watch(heatChoiceProvider),
        categories:
            shown?.categories ??
            ref.watch(categoriesProvider).value ??
            const [],
        hasFailed: _hasFailed,
        openFacet: ref.watch(openFacetProvider),
        gridFocusNode: ref.watch(heatmapFocusProvider),
        onOpenFacet: _openFacet,
        onStepYear: _stepYear,
        onMeasure: (measure) =>
            _choose((choice) => choice.chooseMeasure(measure)),
        onUnit: (unit) => _choose((choice) => choice.chooseUnit(unit)),
        onToggleCategory: (code) =>
            _choose((choice) => choice.toggleCategory(code)),
        onClearCategories: () => _choose((choice) => choice.clearCategories()),
        onChooseMonth: _chooseMonth,
        onOpenDay: _openDay,
        onOpenBoard: () => ref.read(viewActionsProvider).show(AppView.board),
      ),
    );
  }

  /// Keeps what arrived. One that is still to come changes nothing.
  void _receive(AsyncValue<Heatmap> arrived) {
    switch (arrived) {
      case AsyncData(value: final heatmap):
        _hasFailed = false;
        _shown = (
          heatmap: heatmap,
          categories: ref.read(categoriesProvider).value ?? const [],
        );
      case AsyncError():
        _hasFailed = true;
      case AsyncLoading():
        break;
    }
  }

  void _openFacet(OpenFacet? facet) {
    final openFacet = ref.read(openFacetProvider.notifier);
    if (facet == null) {
      openFacet.close();
      return;
    }
    openFacet.open(facet.facet, isByKeyboard: facet.isByKeyboard);
  }

  /// Does [change] to what is chosen. It is heard also when nothing changes.
  void _choose(void Function(HeatChoiceNotifier choice) change) {
    change(ref.read(heatChoiceProvider.notifier));
    _tick();
  }

  /// Opens the same day [years] away from the open one, which may already be of
  /// another year than the map. Out of the years there are, it is only heard.
  void _stepYear(int years) {
    final day = ref.read(openDayProvider);
    final there = sameDayInYear(day, year: day.year + years);
    there == null ? _tick() : _openDay(there);
  }

  /// Chooses the month that starts on [first], without leaving the open day
  /// when it is of that month.
  void _chooseMonth(Day first) {
    ref.read(heatChoiceProvider.notifier).chooseUnit(HeatUnit.month);
    final isOpen = ref.read(openDayProvider).monthStart == first;
    isOpen ? _tick() : _openDay(first);
  }

  void _tick() => ref.read(playSoundProvider)(AppSound.tick);

  void _openDay(Day day) => ref.read(openDayProvider.notifier).open(day);
}
