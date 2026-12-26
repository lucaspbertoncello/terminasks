import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/is_window_covered_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/shell/dragging_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Changes what is on screen, and remembers it.
///
/// The screen changes at once. When the view cannot be saved, it stays and the
/// status bar says so.
class ViewActions {
  /// Creates the actions over the providers of the app.
  ViewActions(this._ref);

  final Ref _ref;

  final SettingSaver _saver = SettingSaver(
    SettingKey.view,
    failureText: 'não consegui salvar a visão',
  );

  /// Puts [view] on screen, and says so. What the person was doing in the one
  /// that leaves ends with it.
  ///
  /// It does nothing when [view] is already there, or when something holds the
  /// one that is.
  void show(AppView view) {
    if (view == _ref.read(viewProvider) || !_mayChange()) {
      return;
    }
    _endWhatIsUnderWay();
    _ref.read(viewProvider.notifier).put(view);
    _ref.read(playSoundProvider)(AppSound.navigate);
    _ref
        .read(statusMessageProvider.notifier)
        .show(
          'ver: ${view.code}',
          kind: StatusMessageKind.success,
          duration: briefNotice,
        );
    unawaited(_saver.save(_ref, view.code));
  }

  /// Puts on screen the view after the one that is there, or the one before
  /// when it is not [isForward], going around them.
  void step({required bool isForward}) {
    const views = AppView.values;
    final shown = _ref.read(viewProvider).index;
    show(views[(shown + (isForward ? 1 : -1)) % views.length]);
  }

  /// Whether nothing holds the view on screen. All that does is here.
  bool _mayChange() {
    return !_ref.read(draggingProvider) &&
        !_ref.read(dayTurningProvider) &&
        !_ref.read(isWindowCoveredProvider);
  }

  /// Leaves nothing selected, no list of a filter, no question and no card in
  /// the air. The focus is for the screen, which knows where it is.
  void _endWhatIsUnderWay() {
    _ref.read(selectedTaskProvider.notifier).clear();
    _ref.read(openFacetProvider.notifier).close();
    if (_ref.read(openLayerProvider) is DeleteQuestionLayer) {
      _ref.read(openLayerProvider.notifier).finish();
    }
    // The board also does it as it leaves. That is only in the next frame, and
    // a card that landed until then would be selected.
    _ref.read(cardFlightsProvider.notifier).dropAll();
    _ref.read(taskTripsProvider.notifier).endAll();
  }
}
