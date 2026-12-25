import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box_face.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of a block or of a chip, which completes the task or reopens it.
///
/// It is [area] wide and high, with the box itself [reach] in from its left and
/// its top, on a whole pixel.
class AgendaTaskBox extends StatefulWidget {
  /// Creates the box of the task called [title].
  const AgendaTaskBox({
    required this.title,
    required this.ink,
    required this.isDone,
    required this.isOverdue,
    required this.onPressed,
    this.isPopping = false,
    super.key,
  });

  /// The side of the box itself.
  static const double side = 13;

  /// How far what can be clicked goes beyond the box, at each side.
  static const double reach = 7;

  /// The side of the whole component.
  static const double area = side + 2 * reach;

  /// The title of the task, which the screen reader says.
  final String title;

  /// The color of the item.
  final Color ink;

  /// Whether the task is done.
  final bool isDone;

  /// Whether its deadline went by.
  final bool isOverdue;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  /// The box pops when this turns true, also when it is born with it.
  final bool isPopping;

  @override
  State<AgendaTaskBox> createState() => _AgendaTaskBoxState();
}

class _AgendaTaskBoxState extends State<AgendaTaskBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _isBorn = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pop.duration = TerminalTheme.of(context).motion.checkPop;
    if (!_isBorn && widget.isPopping) {
      _pop.forward(from: 0);
    }
    _isBorn = true;
  }

  @override
  void didUpdateWidget(AgendaTaskBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPopping && !oldWidget.isPopping) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.isDone ? 'Reabrir' : 'Concluir';
    // Not in the middle: what is left there is half of a pixel on some screens,
    // which would spread the border of the box.
    final inset = TerminalTheme.of(context).metrics.snap(AgendaTaskBox.reach);
    return Pressable(
      onPressed: widget.onPressed,
      semanticLabel: '$label: ${widget.title}',
      isToggled: widget.isDone,
      hasFocusRing: false,
      builder: (_, states) => Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.only(left: inset, top: inset),
          child: _PoppingBox(box: widget, pop: _pop, states: states),
        ),
      ),
    );
  }
}

/// The box with what grows it: the pop and the mouse. The ring of the keyboard
/// goes around it.
class _PoppingBox extends StatelessWidget {
  const _PoppingBox({
    required this.box,
    required this.pop,
    required this.states,
  });

  static const double _popScale = 1.4;
  static const double _hoverScale = 1.08;

  final AgendaTaskBox box;
  final Animation<double> pop;
  final Set<WidgetState> states;

  double _popped(Curve curve) {
    return Tween<double>(
      begin: _popScale,
      end: 1,
    ).transform(curve.transform(pop.value));
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:metrics, :motion) = theme;
    final isHovered = states.contains(WidgetState.hovered);
    final ring = states.contains(WidgetState.focused)
        ? FocusRingPainter(theme, cornerRadius: AgendaTaskBoxFace.radius)
        : null;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isHovered ? _hoverScale : 1),
      duration: motion.hover,
      curve: motion.soft,
      builder: (_, underMouse, child) => ListenableBuilder(
        listenable: pop,
        // While the pop runs it is the only scale, as in a browser.
        builder: (_, child) => Transform.scale(
          scale: pop.value < 1 ? _popped(motion.back) : underMouse,
          child: child,
        ),
        child: child,
      ),
      child: CustomPaint(
        key: const ValueKey('box'),
        foregroundPainter: ring,
        child: SizedBox.square(
          dimension: metrics.snap(AgendaTaskBox.side),
          child: AgendaTaskBoxFace(
            ink: box.ink,
            isDone: box.isDone,
            isOverdue: box.isOverdue,
            isHovered: isHovered,
          ),
        ),
      ),
    );
  }
}
