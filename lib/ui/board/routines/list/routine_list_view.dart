import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/actions/routine_actions_provider.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/routines/list/listed_routines_provider.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_panel.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The list of the routines over the board, with the ones in the database.
class RoutineListView extends ConsumerWidget {
  /// Creates the list.
  const RoutineListView({required this.onClose, super.key});

  /// Asks to close it.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(routineActionsProvider);
    return LayerFrame(
      arrival: TerminalTheme.of(context).motion.helpIn,
      way: LayerFrame.panelWay,
      onClose: onClose,
      onKey: (_) => KeyEventResult.ignored,
      child: RoutineListPanel(
        routines: ref.watch(listedRoutinesProvider),
        categories: ref.watch(categoriesProvider).value ?? const [],
        today: ref.watch(todayProvider),
        onEdit: (id) => _openForm(ref, RoutineTarget(id)),
        onAsk: () => ref.read(playSoundProvider)(AppSound.open),
        onKeep: () => ref.read(playSoundProvider)(AppSound.close),
        onStop: actions.stopFromList,
        onNew: () => _openForm(ref, const NewTaskTarget(isRepeated: true)),
      ),
    );
  }

  /// Gives the place of the list to the form of [target], which alone is heard.
  /// While the day turns no form opens, and the list stays.
  void _openForm(WidgetRef ref, TaskFormTarget target) {
    ref.read(openLayerProvider.notifier).open(TaskFormLayer(target));
  }
}
