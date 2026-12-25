import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_measures.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The tag of an extreme, when there is one, and the title in what is left of
/// the width. In a box that is too narrow, the tag goes past it and the title
/// gets nothing, as in a browser; what holds this cuts it.
class AgendaTagAndTitle extends StatelessWidget {
  /// Creates the line of [tag] and [title].
  const AgendaTagAndTitle({
    required this.title,
    this.tag,
    this.isCentered = false,
    super.key,
  });

  /// The `!extreme`, or null when the task is not one.
  final Widget? tag;

  /// The title, which takes the width that is left.
  final Widget title;

  /// Whether each one is in the middle of the height, and not at the top.
  final bool isCentered;

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _TagThenTitle(
        metrics: TerminalTheme.of(context).metrics,
        isCentered: isCentered,
      ),
      children: [
        if (tag case final tag?) LayoutId(id: _Part.tag, child: tag),
        LayoutId(id: _Part.title, child: title),
      ],
    );
  }
}

enum _Part { tag, title }

class _TagThenTitle extends MultiChildLayoutDelegate {
  _TagThenTitle({required this.metrics, required this.isCentered});

  final TerminalMetrics metrics;
  final bool isCentered;

  @override
  void performLayout(Size size) {
    var left = 0.0;
    if (hasChild(_Part.tag)) {
      final tag = layoutChild(_Part.tag, const BoxConstraints());
      positionChild(_Part.tag, Offset(0, _topOf(tag, size)));
      left = tag.width + metrics.snap(agendaGap);
    }
    final width = max<double>(0, size.width - left);
    final title = layoutChild(
      _Part.title,
      BoxConstraints(minWidth: width, maxWidth: width),
    );
    positionChild(_Part.title, Offset(left, _topOf(title, size)));
  }

  double _topOf(Size child, Size size) {
    return isCentered ? metrics.snap((size.height - child.height) / 2) : 0;
  }

  @override
  bool shouldRelayout(_TagThenTitle oldDelegate) {
    return metrics != oldDelegate.metrics ||
        isCentered != oldDelegate.isCentered;
  }
}
