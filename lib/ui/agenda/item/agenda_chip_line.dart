import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_extreme_tag.dart';
import 'package:terminasks/ui/agenda/item/agenda_tag_and_title.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box.dart';
import 'package:terminasks/ui/agenda/item/agenda_title.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The box, the tag of an extreme and the title of a chip, in the middle of its
/// height.
class AgendaChipLine extends StatelessWidget {
  /// Creates the line of a chip.
  const AgendaChipLine({
    required this.title,
    required this.semanticLabel,
    required this.ink,
    required this.isDone,
    required this.isExtreme,
    required this.isOverdue,
    required this.isPopping,
    required this.onToggle,
    required this.onOpen,
    this.focusNode,
    super.key,
  });

  static const double _sides = 9;
  static const double _gap = 8;

  /// What the task is called.
  final String title;

  /// What the screen reader says for the title, which opens the task.
  final String semanticLabel;

  /// The color of the chip.
  final Color ink;

  /// Whether the task is done.
  final bool isDone;

  /// Whether it has the tag of an extreme.
  final bool isExtreme;

  /// Whether its deadline went by.
  final bool isOverdue;

  /// Whether the box pops.
  final bool isPopping;

  /// Completes the task, or reopens it.
  final VoidCallback onToggle;

  /// Opens the task.
  final VoidCallback onOpen;

  /// The focus of the title.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return LayoutBuilder(
      builder: (_, constraints) {
        final boxTop = metrics.snap(
          (constraints.maxHeight - AgendaTaskBox.side) / 2,
        );
        return Stack(
          children: [
            Positioned(
              left: metrics.snap(_sides) - metrics.snap(AgendaTaskBox.reach),
              top: boxTop - metrics.snap(AgendaTaskBox.reach),
              width: metrics.snap(AgendaTaskBox.area),
              height: metrics.snap(AgendaTaskBox.area),
              child: AgendaTaskBox(
                title: title,
                ink: ink,
                isDone: isDone,
                isOverdue: isOverdue,
                isPopping: isPopping,
                onPressed: onToggle,
              ),
            ),
            Positioned(
              left: metrics.snap(_sides + AgendaTaskBox.side + _gap),
              right: metrics.snap(_sides),
              top: 0,
              bottom: 0,
              child: _TagAndButton(line: this),
            ),
          ],
        );
      },
    );
  }
}

/// The tag of an extreme and the title, which is the button that opens.
class _TagAndButton extends StatelessWidget {
  const _TagAndButton({required this.line});

  static const double _titleHeight = 26;

  final AgendaChipLine line;

  @override
  Widget build(BuildContext context) {
    final AgendaChipLine(:title, :ink, :isDone) = line;
    final metrics = TerminalTheme.of(context).metrics;
    return AgendaTagAndTitle(
      isCentered: true,
      tag: line.isExtreme
          ? AgendaExtremeTag(key: const ValueKey('extreme'), isDone: isDone)
          : null,
      title: Pressable(
        onPressed: line.onOpen,
        semanticLabel: line.semanticLabel,
        focusNode: line.focusNode,
        hasFocusRing: false,
        builder: (_, _) => SizedBox(
          key: const ValueKey('title'),
          height: metrics.snap(_titleHeight),
          // In the middle on a whole pixel, as the tag is: from a fraction
          // of one, the line across a done title would be spread.
          child: AgendaTagAndTitle(
            isCentered: true,
            title: AgendaTitle(title, ink: ink, isDone: isDone),
          ),
        ),
      ),
    );
  }
}
