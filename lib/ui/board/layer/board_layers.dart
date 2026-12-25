import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/form/task_form_view.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/help_layer_view.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The form and the help over the board, each over its dark ground.
///
/// It fills the window. The calendar is not here: it hangs from the date.
class BoardLayers extends ConsumerStatefulWidget {
  /// Creates the place of what `openLayerProvider` says.
  const BoardLayers({super.key});

  @override
  ConsumerState<BoardLayers> createState() => _BoardLayersState();
}

/// One opening of [layer]: two forms of a new task are not the same.
final class _Shown {
  _Shown(this.layer);

  final BoardLayer layer;
}

class _BoardLayersState extends ConsumerState<BoardLayers> {
  _Shown? _open;

  // The forms on their way out, the first to leave at the bottom.
  final List<_Shown> _leaving = [];

  // Whether the Enter that is down is not for the board.
  bool _isEnterIgnored = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      // The question is at the foot of the window: here, nothing opened.
      openLayerProvider.select(
        (layer) => layer is DeleteQuestionLayer ? null : layer,
      ),
      (from, to) => _change(from, to),
    );
    FocusManager.instance.addEarlyKeyEventHandler(_hearKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_hearKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final shown in [..._leaving, ?_open])
          KeyedSubtree(key: ObjectKey(shown), child: _viewOf(shown)),
      ],
    );
  }

  Widget _viewOf(_Shown shown) {
    return switch (shown.layer) {
      TaskFormLayer(:final taskId) => TaskFormView(
        taskId: taskId,
        isLeaving: shown != _open,
        onClose: () => _close(shown),
        onGone: () => setState(() => _leaving.remove(shown)),
      ),
      HelpLayer() => HelpLayerView(onClose: () => _close(shown)),
      MonthCalendarLayer() || DeleteQuestionLayer() => const SizedBox.shrink(),
    };
  }

  /// Closes [shown], unless it is closed already.
  void _close(_Shown shown) {
    if (shown == _open) {
      ref.read(openLayerProvider.notifier).close();
    }
  }

  void _change(BoardLayer? from, BoardLayer? to) {
    releaseFocus(FocusScope.of(context, createDependency: false));
    if (to case TaskFormLayer(:final taskId)) {
      // What was saved before cannot be saved again, and the form before this
      // one may not have been let go yet.
      ref.invalidate(taskFormProvider(taskId));
    }
    final takesTime =
        TerminalTheme.of(context).motion.backdropOut > Duration.zero;
    final left = _open;
    setState(() {
      // The help goes at once.
      if (left != null && left.layer is TaskFormLayer && takesTime) {
        _leaving.add(left);
      }
      _open = to == null ? null : _Shown(to);
    });
    if (to == null) {
      _giveFocusBack(from);
    }
  }

  /// The calendar gives the focus by itself: it depends on how it closed.
  void _giveFocusBack(BoardLayer? closed) {
    final focus = switch (closed) {
      TaskFormLayer(taskId: null) => ref.read(newTaskFocusProvider),
      TaskFormLayer(:final taskId?) => ref.read(cardFocusProvider(taskId)),
      HelpLayer() => switch (ref.read(selectedCardProvider)) {
        final task? => ref.read(cardFocusProvider(task.id)),
        null => null,
      },
      MonthCalendarLayer() || DeleteQuestionLayer() || null => null,
    };
    if (focus != null) {
      giveFocus(focus);
    }
  }

  /// Ignores an Enter pressed while a form leaves, until it is released: it is
  /// the second one of who saved, and the button that got the focus back would
  /// open another form.
  KeyEventResult _hearKey(KeyEvent event) {
    if (!isEnter(event) || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _isEnterIgnored = _open == null && _leaving.isNotEmpty;
    }
    return _isEnterIgnored ? KeyEventResult.handled : KeyEventResult.ignored;
  }
}
