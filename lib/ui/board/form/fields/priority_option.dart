import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// One priority of the form, inside the radio group of the choice.
class PriorityOption extends StatelessWidget {
  /// Creates the option of [priority].
  const PriorityOption(this.priority, {required this.focusNode, super.key});

  static const double _inset = 2;

  // At each side of the block of the extreme one.
  static const double _blockSide = 6;

  static const double _ringGap = 3;
  static const double _ringRadius = 3;

  /// The priority.
  final TaskPriority priority;

  /// The focus of the radio button.
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    // A browser gives the focus to the radio button that is clicked, also to
    // the chosen one; after the press, when a field has let the focus go.
    return Listener(
      onPointerUp: (_) => focusNode.requestFocus(),
      child: MergeSemantics(
        child: Semantics(
          label: priority.label,
          child: RawRadio<TaskPriority>(
            value: priority,
            mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
            toggleable: false,
            focusNode: focusNode,
            autofocus: false,
            groupRegistry: RadioGroup.maybeOf<TaskPriority>(context),
            enabled: true,
            builder: (_, radio) => _Face(priority, states: radio.states),
          ),
        ),
      ),
    );
  }
}

/// What an option draws.
class _Face extends StatelessWidget {
  const _Face(this.priority, {required this.states});

  final TaskPriority priority;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final isBlock =
        states.contains(WidgetState.selected) &&
        priority == TaskPriority.extreme;
    final ring = states.contains(WidgetState.focused)
        ? FocusRingPainter(
            theme,
            cornerRadius: PriorityOption._ringRadius,
            gap: PriorityOption._ringGap,
          )
        : null;
    // The whole of it takes the click, not only the letters.
    return MetaData(
      behavior: HitTestBehavior.opaque,
      child: CustomPaint(
        foregroundPainter: ring,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isBlock ? theme.colors.hot : null,
            borderRadius: BorderRadius.circular(TerminalCorners.tag),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isBlock ? metrics.snap(PriorityOption._blockSide) : 0,
              vertical: metrics.snap(PriorityOption._inset),
            ),
            child: ExcludeSemantics(
              child: _Words(
                priority.label,
                isChosen: states.contains(WidgetState.selected),
                isBlock: isBlock,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The mark of an option and its name.
class _Words extends StatelessWidget {
  const _Words(this.name, {required this.isChosen, required this.isBlock});

  final String name;
  final bool isChosen;

  /// Whether the whole of it is on the ground of the extreme priority.
  final bool isBlock;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    final ink = isChosen ? colors.fg : colors.fg2;
    final (mark, markInk) = isChosen
        ? ('(•) ', colors.accent)
        : ('( ) ', colors.fg3);
    return WholeWidth(
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: mark,
              style: TextStyle(color: isBlock ? null : markInk),
            ),
            TextSpan(text: name),
          ],
        ),
        softWrap: false,
        style: typography.body.copyWith(
          color: isBlock ? colors.onHot : ink,
          fontWeight: isBlock ? FontWeight.w700 : null,
        ),
      ),
    );
  }
}
