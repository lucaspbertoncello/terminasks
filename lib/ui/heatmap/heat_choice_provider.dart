import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/heatmap/initial_heat_choice_provider.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';

/// What is chosen in the heatmap: what the color measures, what a click chooses
/// and the categories that count.
///
/// It may still have a category that is gone: the map leaves it out.
final NotifierProvider<HeatChoiceNotifier, HeatChoice> heatChoiceProvider =
    NotifierProvider(HeatChoiceNotifier.new);

/// Changes the choice of the heatmap and remembers it, each part apart.
///
/// It changes at once, and what is already chosen is not saved again. A part
/// that cannot be saved stays, and the status bar says so.
class HeatChoiceNotifier extends Notifier<HeatChoice> {
  final SettingSaver _measureSaver = SettingSaver(
    SettingKey.heatMeasure,
    failureText: 'não consegui salvar a medida',
  );
  final SettingSaver _unitSaver = SettingSaver(
    SettingKey.heatUnit,
    failureText: 'não consegui salvar a seleção',
  );
  final SettingSaver _categoriesSaver = SettingSaver(
    SettingKey.heatCategories,
    failureText: 'não consegui salvar as categorias',
  );

  @override
  HeatChoice build() => ref.watch(initialHeatChoiceProvider);

  /// Makes the color of a day tell [measure].
  void chooseMeasure(HeatMeasure measure) {
    _change(state.copyWith(measure: measure), _measureSaver, measure.code);
  }

  /// Makes a click choose [unit].
  void chooseUnit(HeatUnit unit) {
    _change(state.copyWith(unit: unit), _unitSaver, unit.code);
  }

  /// Counts the category of [code], or no longer when it was chosen.
  void toggleCategory(String code) {
    _filterBy(state.filter.toggled(FilterFacet.category, code));
  }

  /// Counts every category.
  void clearCategories() {
    _filterBy(state.filter.cleared(FilterFacet.category));
  }

  void _filterBy(BoardFilter filter) {
    _change(
      state.copyWith(filter: filter),
      _categoriesSaver,
      saveFilter(filter),
    );
  }

  void _change(HeatChoice choice, SettingSaver saver, String saved) {
    if (choice == state) {
      return;
    }
    state = choice;
    unawaited(saver.save(ref, saved));
  }
}
