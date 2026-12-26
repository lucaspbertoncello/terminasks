import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/is_window_covered_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/tasks/day_marks_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/board/week/week_strip.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the board puts in the bar at the top: the week, the button of today and
/// the one of a new task. The window is dragged by what is empty.
class BoardTopBar extends ConsumerWidget {
  /// Creates the parts, spread over the width they are given.
  const BoardTopBar({super.key});

  // The least between the week and the buttons, in characters.
  static const double _weekGap = 2;

  static const double _buttonTop = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = TerminalTheme.of(context).metrics;
    return IgnorePointer(
      // Under the dark ground, it only moves the window.
      ignoring: ref.watch(isWindowCoveredProvider),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: _Week()),
          SizedBox(width: metrics.snap(_weekGap * metrics.bodyCharacter)),
          Padding(
            padding: EdgeInsets.only(top: metrics.snap(_buttonTop)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: metrics.snap(metrics.bodyCharacter),
              children: [
                TerminalButton(
                  key: const ValueKey('todayButton'),
                  label: 'hoje',
                  keyName: 't',
                  onPressed: () => ref
                      .read(openDayProvider.notifier)
                      .open(ref.read(todayProvider)),
                ),
                TerminalButton(
                  key: const ValueKey('newTaskButton'),
                  label: '+ nova tarefa',
                  keyName: 'n',
                  kind: TerminalButtonKind.primary,
                  focusNode: ref.watch(newTaskFocusProvider),
                  onPressed: () => ref
                      .read(openLayerProvider.notifier)
                      .open(const TaskFormLayer(NewTaskTarget())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The days of the open week, without their names when they do not fit whole.
/// When not even so they do, they scroll.
class _Week extends ConsumerWidget {
  const _Week();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = TerminalTheme.of(context).metrics;
    final openDay = ref.watch(openDayProvider);
    final today = ref.watch(todayProvider);
    final marks = ref.watch(dayMarksProvider);
    final pulse = ref.watch(dayPulseProvider);
    final wholeWidth = WeekStrip.width(
      metrics,
      hasToday: openDay.weekStart == today.weekStart,
      isCompact: false,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Dias da semana',
      child: LayoutBuilder(
        builder: (_, room) => Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.only(
              top: metrics.snap((metrics.titleBar - WeekLayout.height) / 2),
            ),
            child: WeekStrip(
              openDay: openDay,
              today: today,
              marks: marks,
              pulse: pulse,
              isTurning: ref.watch(dayTurningProvider),
              isCompact: wholeWidth > room.maxWidth,
              maxWidth: room.maxWidth,
              onOpen: (day) => ref.read(openDayProvider.notifier).open(day),
            ),
          ),
        ),
      ),
    );
  }
}
