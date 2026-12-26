import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/ui/heatmap/detail/detail_head.dart';
import 'package:terminasks/ui/heatmap/detail/detail_rows.dart';
import 'package:terminasks/ui/heatmap/detail/detail_section.dart';
import 'package:terminasks/ui/heatmap/detail/detail_stats.dart';
import 'package:terminasks/ui/heatmap/detail/detail_tasks.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The summary of the stretch, below the map: its name, its numbers and what is
/// done in it. It stays in the middle of the room that it is given, and scrolls
/// when it does not fit.
///
/// Another open day or another choice takes it back to the top.
class HeatmapDetail extends StatefulWidget {
  /// Creates the summary of [heatmap].
  const HeatmapDetail({
    required this.heatmap,
    required this.isNarrow,
    required this.onOpenBoard,
    super.key,
  });

  /// What it sums up.
  final Heatmap heatmap;

  /// Whether the window has up to 1100 px: the sections go one below the other.
  final bool isNarrow;

  /// What the button that goes to the board does.
  final VoidCallback onOpenBoard;

  @override
  State<HeatmapDetail> createState() => _HeatmapDetailState();
}

class _HeatmapDetailState extends State<HeatmapDetail> {
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(20, 12, 20, 14);
  static const double _belowHead = 16;

  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(HeatmapDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (before, now) = (oldWidget.heatmap, widget.heatmap);
    final isAnother =
        before.openDay != now.openDay || before.choice != now.choice;
    // The area stays, with the focus of its button: only its place changes.
    if (isAnother && _scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final padding = EdgeInsets.fromLTRB(
      metrics.snap(_padding.left),
      metrics.snap(_padding.top),
      metrics.snap(_padding.right),
      metrics.snap(_padding.bottom),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailHead(heatmap: widget.heatmap, onOpenBoard: widget.onOpenBoard),
        SizedBox(height: metrics.snap(_belowHead)),
        _Sections(heatmap: widget.heatmap, isNarrow: widget.isNarrow),
      ],
    );
    return LayoutBuilder(
      key: const ValueKey('summary'),
      builder: (_, room) => TerminalScrollArea(
        controller: _scroll,
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: max(0, room.maxHeight - padding.vertical),
          ),
          child: WholeMiddle(child: content),
        ),
      ),
    );
  }
}

/// The three sections, side by side, or one below the other in a narrow window.
class _Sections extends StatelessWidget {
  const _Sections({required this.heatmap, required this.isNarrow});

  static const List<double> _shares = [1.15, 1, 1];
  static const double _columnGap = 40;
  static const double _stackGap = 24;

  // What is at the right of a section of a narrow window is this near.
  static const double _narrowBeside = 8;

  final Heatmap heatmap;
  final bool isNarrow;

  @override
  Widget build(BuildContext context) {
    final Heatmap(:stats, :categoryRows, :weekdayRows, :dayTasks) = heatmap;
    final sections = [
      DetailSection(
        index: 0,
        name: 'resumo',
        child: DetailStats(
          stats: stats,
          besideGap: isNarrow ? _narrowBeside : _columnGap,
        ),
      ),
      DetailSection(
        index: 1,
        name: 'por categoria',
        child: DetailRows(rows: categoryRows, keyPrefix: 'categoryRow'),
      ),
      DetailSection(
        index: 2,
        name: dayTasks == null ? 'por dia da semana' : 'tarefas do dia',
        child: dayTasks == null
            ? DetailRows(rows: weekdayRows ?? const [], keyPrefix: 'weekdayRow')
            : DetailTasks(tasks: dayTasks),
      ),
    ];
    if (!isNarrow) {
      return WholeColumns(shares: _shares, gap: _columnGap, children: sections);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TerminalTheme.of(context).metrics.snap(_stackGap),
      children: sections,
    );
  }
}
