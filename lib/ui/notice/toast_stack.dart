import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notice/toast_box.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The notices that float over the app, one above the other, near the foot of
/// the window. It fills the window and lets every click through.
///
/// It does not tell them to the screen reader: who shows a toast does.
class ToastStack extends StatefulWidget {
  /// Creates the stack of [toasts].
  const ToastStack({required this.toasts, super.key});

  /// What is on the screen, the oldest first.
  final List<Toast> toasts;

  @override
  State<ToastStack> createState() => _ToastStackState();
}

class _ToastStackState extends State<ToastStack> {
  // Also the ones that left the list and are still on their way out.
  late List<Toast> _shown = widget.toasts;

  @override
  void didUpdateWidget(ToastStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final leavesAtOnce = TerminalTheme.of(context).motion.toastOut == .zero;
    _shown = [
      for (final toast in _shown)
        if (!leavesAtOnce || widget.toasts.contains(toast)) toast,
      for (final toast in widget.toasts)
        if (!_shown.contains(toast)) toast,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomMultiChildLayout(
        delegate: _ToastPlaces([
          for (final toast in _shown) toast.id,
        ], TerminalTheme.of(context).metrics),
        children: [
          for (final toast in _shown)
            LayoutId(
              key: ValueKey(toast.id),
              id: toast.id,
              child: ToastBox(
                toast.text,
                isLeaving: !widget.toasts.contains(toast),
                onGone: () =>
                    setState(() => _shown = [..._shown]..remove(toast)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Puts each toast in the middle of the width, on whole pixels, and the newest
/// one at the bottom.
class _ToastPlaces extends MultiChildLayoutDelegate {
  _ToastPlaces(this._ids, this._metrics);

  // From the foot of the window, between two toasts, and the least from each
  // side of the window.
  static const double _foot = 48;
  static const double _gap = 8;
  static const double _side = 16;

  final List<int> _ids;
  final TerminalMetrics _metrics;

  @override
  void performLayout(Size size) {
    final room = BoxConstraints(maxWidth: size.width - 2 * _side);
    var bottom = size.height - _metrics.snap(_foot);
    for (final id in _ids.reversed) {
      final toast = layoutChild(id, room);
      final left = _metrics.snap((size.width - toast.width) / 2);
      positionChild(id, Offset(left, bottom - toast.height));
      bottom -= toast.height + _metrics.snap(_gap);
    }
  }

  @override
  bool shouldRelayout(_ToastPlaces oldDelegate) => true;
}
