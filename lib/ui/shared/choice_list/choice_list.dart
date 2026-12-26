import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/choice_list/choice_create_line.dart';
import 'package:terminasks/ui/shared/choice_list/choice_list_room.dart';
import 'package:terminasks/ui/shared/choice_list/choice_row.dart';
import 'package:terminasks/ui/shared/choice_list/create_row.dart';
import 'package:terminasks/ui/shared/focus/walk_focus.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/popover/list_divider.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Choices of which one is chosen, in a list that opens: the inside of a
/// popover with no padding.
///
/// It takes the focus, to the chosen one, as it appears. The arrows walk the
/// lines and go around, without choosing; Enter, Space or a click choose. It
/// asks to be closed and leaves the focus to who uses it.
class ChoiceList extends StatefulWidget {
  /// Creates the list of [choices], with [chosen] marked.
  const ChoiceList({
    required this.choices,
    required this.chosen,
    required this.onChoose,
    required this.onClose,
    required this.maxWidth,
    this.create,
    super.key,
  });

  /// What can be chosen, in order. The value null is a choice like any other.
  /// The folder of one is written before its label.
  final List<({String? value, String? folder, String label})> choices;

  /// The last line, under a divider, which creates instead of choosing.
  final ({String label, bool isChosen, VoidCallback onPressed})? create;

  /// The value of the one that is chosen.
  final String? chosen;

  /// Hears the value that is chosen, also when it is the same as before.
  final ValueChanged<String?> onChoose;

  /// Hears Tab, which closes the list. Esc is of the popover around it.
  final VoidCallback onClose;

  /// The most it is wide, inside the border. Until there, it is as wide as its
  /// longest line.
  final double maxWidth;

  @override
  State<ChoiceList> createState() => _ChoiceListState();
}

class _ChoiceListState extends State<ChoiceList> {
  // With the border around it.
  static const double _maxHeight = 260;
  static const double _padding = 4;

  // Of each line, by its value.
  final Map<String?, FocusNode> _focusNodes = {};
  final FocusNode _createFocus = FocusNode();

  bool get _isCreateChosen => widget.create?.isChosen ?? false;

  ScrollController? _scroll;

  @override
  void initState() {
    super.initState();
    // The focus arrives when the line is on the screen.
    (_isCreateChosen ? _createFocus : _focusOf(widget.chosen)).requestFocus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll ??= ScrollController(initialScrollOffset: _offsetOfChosen());
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    _createFocus.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  FocusNode _focusOf(String? value) {
    return _focusNodes.putIfAbsent(value, FocusNode.new);
  }

  double get _room {
    final metrics = TerminalTheme.of(context).metrics;
    return metrics.snap(_maxHeight) - 2 * metrics.hairline;
  }

  /// How far the list is scrolled for the chosen line to be in sight.
  double _offsetOfChosen() {
    final metrics = TerminalTheme.of(context).metrics;
    final index = widget.choices.indexWhere((it) => it.value == widget.chosen);
    final row = ChoiceRow.heightIn(metrics);
    final below = _isCreateChosen
        ? widget.choices.length * row +
              ListDivider.heightIn(metrics) +
              CreateRow.heightIn(metrics)
        : (index + 1) * row;
    return max(0, below + 2 * metrics.snap(_padding) - _room);
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return HearKeys(
      onKey: _hear,
      child: ChoiceListRoom(
        maxWidth: widget.maxWidth,
        maxHeight: _room,
        child: TerminalScrollArea(
          controller: _scroll,
          padding: EdgeInsets.all(metrics.snap(_padding)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _lines(),
          ),
        ),
      ),
    );
  }

  List<Widget> _lines() {
    return [
      for (final (index, (:value, :folder, :label)) in widget.choices.indexed)
        ChoiceRow(
          key: ValueKey('option:$index'),
          folder: folder,
          folderRoom: widget.maxWidth / 2,
          label: label,
          isChosen: value == widget.chosen,
          focusNode: _focusOf(value),
          onPressed: () => widget.onChoose(value),
        ),
      if (widget.create case (
        :final label,
        :final isChosen,
        :final onPressed,
      )) ...[
        const ListDivider(),
        ChoiceCreateLine(
          key: const ValueKey('create'),
          label: label,
          isChosen: isChosen,
          focusNode: _createFocus,
          onPressed: onPressed,
        ),
      ],
    ];
  }

  KeyEventResult _hear(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.tab || event is KeyUpEvent) {
      return walkFocus([
        for (final choice in widget.choices) _focusOf(choice.value),
        if (widget.create != null) _createFocus,
      ], event);
    }
    // A held key is used and does nothing.
    if (event is KeyDownEvent) {
      widget.onClose();
    }
    return KeyEventResult.handled;
  }
}
