import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/version/new_version_text.dart';
import 'package:terminasks/ui/board/board_screen.dart';
import 'package:terminasks/ui/board/board_top_bar.dart';
import 'package:terminasks/ui/board/day/day_turn_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_layer.dart';
import 'package:terminasks/ui/board/focus/focus_selected_card.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/board_layers.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_layer.dart';
import 'package:terminasks/ui/notes/panel/notes_panel.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/notice/toast_stack_view.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/shared/tooltip/quiet_tooltips.dart';
import 'package:terminasks/ui/shell/close_guard.dart';
import 'package:terminasks/ui/shell/dragging_provider.dart';
import 'package:terminasks/ui/shell/shell_keys.dart';
import 'package:terminasks/ui/shell/status_bar_view.dart';
import 'package:terminasks/ui/shell/window_cursor_layer.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/version/new_version_provider.dart';

/// The app once its data opened: the board in the frame of the window, the
/// status bar, the keys and the notices that float over everything. What fails
/// is also heard. It does not end before saving.
class AppShell extends ConsumerStatefulWidget {
  /// Creates the shell, which tells once what happened while the data opened.
  const AppShell({
    this.unknownTone,
    this.unknownFont,
    this.movedCount = 0,
    this.rolloverFailure,
    this.news,
    this.onVersionTold,
    super.key,
  });

  /// What was saved as the tone, when the app does not know it.
  final String? unknownTone;

  /// What was saved as the font, when the app does not know it.
  final String? unknownFont;

  /// How many tasks the turn of the day took to the late ones.
  final int movedCount;

  /// Why the turn of the day moved no task, when it had some to move.
  final WriteFailure? rolloverFailure;

  /// What else happened before the app opened, when there is something to tell.
  final StatusMessage? news;

  /// What to call once the new version is on the status bar. Null when this
  /// opening of the app already told it, or has nobody to keep that it did.
  final VoidCallback? onVersionTold;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

/// How long the news stay when they are not a failure.
const Duration _newsNotice = Duration(seconds: 6);

class _AppShellState extends ConsumerState<AppShell> {
  // The failures that were heard. One that another cut short comes back to the
  // bar, and is not new.
  final Expando<bool> _heard = Expando();

  // What the bar was asked to say of the new version.
  String? _versionNews;

  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(statusMessageProvider, (_, message) => _hear(message))
      ..listenManual(openLayerProvider, (_, layer) => _coverBar(layer))
      // The day turns for as long as the shell is on the screen.
      ..listenManual(dayTurnProvider, (_, _) {})
      ..read(dayTurnProvider).follow();
    // A provider cannot change while the screen is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _tellOpening());
  }

  @override
  Widget build(BuildContext context) {
    return QuietTooltips(
      isQuiet: ref.watch(draggingProvider),
      child: const CloseGuard(
        child: ShellKeys(
          child: WindowCursorLayer(
            child: MotionPlaces(
              child: WindowFrame(
                titleContent: BoardTopBar(),
                body: BoardScreen(),
                side: NotesPanel(giveFocusBack: focusSelectedCard),
                footer: StatusBarView(),
                // The cards go over the board and the bars, and under what
                // opens.
                layers: [
                  CardFlightsLayer(),
                  CardDragLayer(),
                  BoardLayers(),
                  ToastStackView(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// What waits its turn does not pass unseen under a layer that takes the
  /// place of the messages.
  void _coverBar(BoardLayer? layer) {
    final messages = ref.read(statusMessageProvider.notifier);
    if (layer?.coversMessages ?? false) {
      messages.cover();
    } else {
      messages.uncover();
    }
  }

  void _hear(StatusMessage? message) {
    if (message == null) {
      return;
    }
    // While it waits for its turn, data that load again take it away: it is
    // only told once it is on the bar.
    if (message.text == _versionNews) {
      widget.onVersionTold?.call();
    }
    if (message.kind != StatusMessageKind.failure || _heard[message] != null) {
      return;
    }
    _heard[message] = true;
    ref.read(playSoundProvider)(AppSound.error);
  }

  void _tellOpening() {
    if (!mounted) {
      return;
    }
    final messages = ref.read(statusMessageProvider.notifier);
    if (widget.unknownTone case final unknownTone?) {
      messages.show(
        unknownToneText(unknownTone),
        kind: StatusMessageKind.failure,
      );
    }
    // Each one takes the place of the one before: the bar holds one message, and
    // what is unknown is still there to be told the next time.
    if (widget.unknownFont case final unknownFont?) {
      messages.show(
        unknownFontText(unknownFont),
        kind: StatusMessageKind.failure,
      );
    }
    if (widget.rolloverFailure case final failure?) {
      messages.showFailure(writeFailureText(failure));
    }
    if (widget.movedCount > 0) {
      ref.read(toastProvider.notifier).show(rolloverNotice(widget.movedCount));
    }
    if (widget.news case StatusMessage(:final text, :final kind)) {
      // After what the opening has to tell, and not in its place.
      messages.showWhenFree(
        text,
        kind: kind,
        duration: kind == StatusMessageKind.failure
            ? failureNotice
            : _newsNotice,
      );
    }
    _tellNewVersion();
  }

  /// Heard only after the news: the bar gives the turns in the order in which
  /// they are asked for.
  void _tellNewVersion() {
    if (widget.onVersionTold == null) {
      return;
    }
    ref.listenManual(newVersionProvider, fireImmediately: true, (_, asked) {
      if (asked.value case final published?) {
        final news = _versionNews = newVersionText(published);
        ref
            .read(statusMessageProvider.notifier)
            .showWhenFree(news, duration: _newsNotice);
      }
    });
  }
}
