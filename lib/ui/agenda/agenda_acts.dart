import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/reveal_in_agenda.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// What a click does in the agenda. Nothing in the week answers while another
/// one is to come, nor while a block is dragged.
class AgendaActs {
  /// Creates what is done with the providers of [_ref].
  const AgendaActs(this._ref, {required this.isWaiting});

  final WidgetRef _ref;

  /// Tells whether another week was opened, and is still to come.
  final bool Function() isWaiting;

  bool get _isDeaf => isWaiting() || _ref.read(agendaDragProvider) != null;

  /// Selects the task [id].
  void select(String id) {
    if (!_isDeaf) {
      _ref.read(selectedTaskProvider.notifier).select(id);
    }
  }

  /// Opens [day].
  void openDay(Day day) {
    if (!_isDeaf) {
      _ref.read(openDayProvider.notifier).open(day);
    }
  }

  /// Goes back to the standard size.
  void restoreSize() {
    _ref.read(playSoundProvider)(AppSound.tick);
    _ref.read(agendaSizeProvider.notifier).restore();
  }

  /// Completes the task [id], or reopens it.
  void toggle(String id) {
    if (!_isDeaf) {
      unawaited(_ref.read(taskActionsProvider).toggle(id));
    }
  }

  /// Selects the task [id], shows where it is and opens its form.
  void open(String id) {
    if (_isDeaf) {
      return;
    }
    _ref.read(selectedTaskProvider.notifier).select(id);
    revealInAgenda(_ref.read(cardFocusProvider(id)));
    _ref.read(openLayerProvider.notifier).open(TaskFormLayer(TaskTarget(id)));
  }
}
