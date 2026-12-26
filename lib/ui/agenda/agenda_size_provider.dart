import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// How big the hours and the days of the agenda are now.
final NotifierProvider<AgendaSizeNotifier, AgendaSize> agendaSizeProvider =
    NotifierProvider(AgendaSizeNotifier.new);

/// Changes the size of the agenda and remembers it, the hours and the days
/// apart.
///
/// It changes at once, and what changed is saved: right away or, between
/// [holdSaves] and [releaseSaves], at the end. A size that cannot be saved stays,
/// and the status bar says so: [taller] and [restore] save it also when nothing
/// changes, for who asks again. It does nothing when the app is gone.
class AgendaSizeNotifier extends Notifier<AgendaSize> {
  static const int _step = 6;
  static const String _failureText = 'não consegui salvar o tamanho da agenda';

  final SettingSaver _heightSaver = SettingSaver(
    SettingKey.agendaRowHeight,
    failureText: _failureText,
  );
  final SettingSaver _widthsSaver = SettingSaver(
    SettingKey.agendaDayWidth,
    failureText: _failureText,
  );

  // The size when the saves began to wait. Null: each change is saved.
  AgendaSize? _held;

  @override
  AgendaSize build() => ref.watch(initialAgendaSizeProvider);

  /// Makes each hour [height] pixels tall, as near as it may be.
  void setHourHeight(double height) {
    _change((size) => size.withHourHeight(height));
  }

  /// Makes each hour [steps] steps of 6 px taller, or shorter when negative. It
  /// is heard also when there is no more to grow.
  void taller(int steps) {
    _change(
      (size) =>
          size.withHourHeight((size.hourHeight + steps * _step).toDouble()),
      asked: {SettingKey.agendaRowHeight},
    );
    ref.read(playSoundProvider)(AppSound.tick);
  }

  /// Makes the seven days, from Monday, as wide as [pixels].
  void setDayWidths(List<double> pixels) {
    _change((size) => size.withDayWidths(pixels));
  }

  /// Goes back to the standard size, which is heard, and says so.
  void restore() {
    _change(
      (_) => AgendaSize.standard,
      asked: {SettingKey.agendaRowHeight, SettingKey.agendaDayWidth},
    );
    ref.read(playSoundProvider)(AppSound.tick);
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'agenda: tamanho padrão',
          kind: StatusMessageKind.success,
          duration: briefNotice,
        );
  }

  /// Saves nothing more until [releaseSaves]: a drag begins.
  void holdSaves() => _held = state;

  /// The drag is over: saves what changed since [holdSaves] if it [hasChanged],
  /// and otherwise goes back to the size of then, which is saved. Gives whether
  /// the size is another one: past its limits a drag does not change it.
  bool releaseSaves({required bool hasChanged}) {
    final before = _held;
    if (before == null) {
      return false;
    }
    _held = null;
    if (hasChanged) {
      _saveSince(before);
    } else {
      state = before;
    }
    return state != before;
  }

  /// Changes the size, and saves what changed and what was [asked] for.
  void _change(
    AgendaSize Function(AgendaSize size) sizeFrom, {
    Set<SettingKey> asked = const {},
  }) {
    if (!ref.mounted) {
      return;
    }
    final before = state;
    state = sizeFrom(before);
    if (_held == null) {
      _saveSince(before, asked: asked);
    }
  }

  void _saveSince(AgendaSize before, {Set<SettingKey> asked = const {}}) {
    if (asked.contains(SettingKey.agendaRowHeight) ||
        state.savedHourHeight != before.savedHourHeight) {
      unawaited(_heightSaver.save(ref, state.savedHourHeight));
    }
    if (asked.contains(SettingKey.agendaDayWidth) ||
        state.savedDayWidths != before.savedDayWidths) {
      unawaited(_widthsSaver.save(ref, state.savedDayWidths));
    }
  }
}
