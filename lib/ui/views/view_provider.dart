import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/day_turn_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

/// What is on screen now: the board or the agenda.
final NotifierProvider<ViewNotifier, AppView> viewProvider = NotifierProvider(
  ViewNotifier.new,
);

/// Changes what is on screen, and remembers it.
///
/// The screen changes at once. When the view cannot be saved, it stays and the
/// status bar says so.
class ViewNotifier extends Notifier<AppView> {
  final SettingSaver _saver = SettingSaver(
    SettingKey.view,
    failureText: 'não consegui salvar a visão',
  );

  @override
  AppView build() => ref.watch(initialViewProvider);

  /// Puts [view] on screen, and says so. What the person was doing in the one
  /// that leaves ends with it.
  ///
  /// It does nothing when [view] is already there, or when something holds the
  /// one that is.
  void show(AppView view) {
    if (view == state || !_mayChange()) {
      return;
    }
    _endWhatIsUnderWay();
    state = view;
    ref.read(playSoundProvider)(AppSound.navigate);
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'ver: ${view.code}',
          kind: StatusMessageKind.success,
          duration: briefNotice,
        );
    unawaited(_saver.save(ref, view.code));
  }

  /// Puts on screen the view after the one that is there, or the one before
  /// when it is not [isForward], going around them.
  void step({required bool isForward}) {
    const views = AppView.values;
    show(views[(state.index + (isForward ? 1 : -1)) % views.length]);
  }

  /// Whether nothing holds the view on screen. All that does is here.
  bool _mayChange() {
    final layer = ref.read(openLayerProvider);
    return ref.read(cardDragProvider) == null &&
        !ref.read(dayTurnProvider) &&
        (layer == null || !layer.coversWindow);
  }

  /// Leaves nothing selected, no list of a filter, no question and no card in
  /// the air. The focus is for the screen, which knows where it is.
  void _endWhatIsUnderWay() {
    ref.read(selectedTaskProvider.notifier).clear();
    ref.read(openFacetProvider.notifier).close();
    if (ref.read(openLayerProvider) is DeleteQuestionLayer) {
      ref.read(openLayerProvider.notifier).finish();
    }
    // The board also does it as it leaves. That is only in the next frame, and
    // a card that landed until then would be selected.
    ref.read(cardFlightsProvider.notifier).dropAll();
    ref.read(taskTripsProvider.notifier).endAll();
  }
}
