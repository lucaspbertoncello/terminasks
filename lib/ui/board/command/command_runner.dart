import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/command/command_request.dart';
import 'package:terminasks/domain/command/read_command.dart';
import 'package:terminasks/domain/settings/scheme_name.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/command/create_from_command.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/sound/sound_actions_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

/// Does what was typed in the command line. What a key also does is asked of the
/// same provider.
class CommandRunner {
  /// Creates the runner over the providers of the app.
  const CommandRunner(this._ref);

  static const Duration _schemeNotice = Duration(milliseconds: 1600);

  final Ref _ref;

  /// Does what [text] asks for, or tells why not. Ends when it is saved.
  Future<void> run(String text) async {
    switch (_read(text)) {
      case null:
        return;
      case RefusedRequest(:final text):
        _messages.show(text, kind: StatusMessageKind.failure);
      case AddTaskRequest(:final draft):
        await createFromCommand(_ref, draft);
      case OpenDayRequest(:final day):
        _ref.read(openDayProvider.notifier).open(day);
      case ViewRequest(:final view):
        _show(view);
      case NotesRequest():
        _ref.read(notesPanelProvider.notifier).toggle();
      case CategoriesRequest():
        _open(const CategoriesLayer());
      case RoutinesRequest():
        _open(const RoutineListLayer());
      case BackupsRequest():
        _open(const BackupsLayer());
      case HelpRequest():
        _open(const HelpLayer());
      case SchemeRequest(:final isNamed):
        _tellScheme(isNamed: isNamed);
      case FontRequest(:final font):
        final next = font ?? _ref.read(fontProvider).next;
        await _ref.read(fontProvider.notifier).use(next);
      case ToneRequest(:final tone):
        final tones = _ref.read(toneProvider.notifier);
        await (tone == null ? tones.toggle() : tones.use(tone));
      case SoundRequest(:final isOn):
        final sound = _ref.read(soundActionsProvider);
        await (isOn == null ? sound.toggle() : sound.turn(isOn: isOn));
    }
  }

  /// Reads [text] with the day it is, the open day and the categories of now,
  /// not of when the line opened. Until the categories arrive, there are none.
  CommandRequest? _read(String text) {
    return readCommand(
      text,
      openDay: _ref.read(openDayProvider),
      today: _ref.read(todayProvider),
      categories: switch (_ref.read(categoriesProvider)) {
        AsyncData(:final value) => value,
        _ => const [],
      },
    );
  }

  StatusMessageNotifier get _messages {
    return _ref.read(statusMessageProvider.notifier);
  }

  void _open(BoardLayer layer) {
    _ref.read(openLayerProvider.notifier).open(layer);
  }

  void _show(AppView? view) {
    final views = _ref.read(viewActionsProvider);
    view == null ? views.step(isForward: true) : views.show(view);
  }

  /// There is one palette: naming it is choosing it again.
  void _tellScheme({required bool isNamed}) {
    if (!isNamed) {
      _messages.show(
        'tema: $schemeName · é o único por enquanto',
        kind: StatusMessageKind.success,
      );
      return;
    }
    _ref.read(playSoundProvider)(AppSound.tick);
    _messages.show(
      'tema: $schemeName',
      kind: StatusMessageKind.success,
      duration: _schemeNotice,
    );
  }
}
