import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What the board shows of a day.
final NotifierProvider<BoardFilterNotifier, BoardFilter> boardFilterProvider =
    NotifierProvider(BoardFilterNotifier.new);

/// Changes the filter and remembers what is chosen in it.
///
/// The screen changes at once. When the choices cannot be saved, the filter
/// stays and the status bar says so.
class BoardFilterNotifier extends Notifier<BoardFilter> {
  final SettingSaver _saver = SettingSaver(
    SettingKey.boardFilter,
    failureText: 'não consegui salvar os filtros',
  );

  /// Runs again each time the categories change, to forget the chosen ones that
  /// are gone. Whoever watches never sees the filter with one of them.
  @override
  BoardFilter build() {
    final initial = ref.watch(initialFilterProvider);
    final categories = ref.watch(categoriesProvider);
    final filter = stateOrNull ?? initial;
    if (categories is! AsyncData<List<Category>>) {
      return filter;
    }
    final kept = filter.onlyWith(categoryIds(categories.value));
    if (kept != filter) {
      unawaited(_save(kept));
    }
    return kept;
  }

  /// Chooses the option [code] of [facet], or no longer when it was chosen.
  void toggle(FilterFacet facet, String code) {
    _change(state.toggled(facet, code));
    ref.read(playSoundProvider)(AppSound.tick);
  }

  /// Leaves nothing chosen in [facet].
  void clear(FilterFacet facet) {
    _change(state.cleared(facet));
    ref.read(playSoundProvider)(AppSound.tick);
  }

  /// Leaves nothing chosen and no words to look for, and says so. It does
  /// nothing when the filter already keeps every task.
  void clearAll() {
    if (!state.isActive) {
      return;
    }
    _change(BoardFilter.empty);
    ref.read(playSoundProvider)(AppSound.close);
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'filtros limpos',
          kind: StatusMessageKind.success,
          duration: briefNotice,
        );
  }

  /// Looks for the words of [text], which are not saved.
  void search(String text) => state = state.withText(text);

  void _change(BoardFilter filter) {
    state = filter;
    unawaited(_save(filter));
  }

  Future<void> _save(BoardFilter filter) {
    return _saver.save(ref, saveFilter(filter));
  }
}
