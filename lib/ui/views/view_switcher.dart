import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The buttons that choose what the app shows, one for each view, with a marker
/// that slides to the one on the screen.
class ViewSwitcher extends StatelessWidget {
  /// Creates the switcher with [shown] marked.
  const ViewSwitcher({required this.shown, required this.onShow, super.key});

  static const double _height = 36;
  static const double _optionHeight = 28;

  // Inside the border.
  static const double _padding = 3;

  // Between two options.
  static const double _gap = 2;

  // At each side of the name of a view.
  static const double _side = 14;

  /// The view on the screen.
  final AppView shown;

  /// Asks for a view, also for the one that is shown.
  final ValueChanged<AppView> onShow;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final (colors, metrics) = (theme.colors, theme.metrics);
    final (places, width) = _placesOf(metrics);
    final height = metrics.snap(_height);
    final optionHeight = metrics.snap(_optionHeight);
    final top = metrics.snap((height - optionHeight) / 2);
    final marked = places[shown.index];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Visualização',
      child: SizedBox(
        key: const ValueKey('views'),
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: colors.line, width: metrics.hairline),
            borderRadius: BorderRadius.circular(TerminalCorners.panel),
          ),
          child: Stack(
            children: [
              _Marker(
                left: marked.left,
                width: marked.width,
                top: top,
                height: optionHeight,
              ),
              for (final view in AppView.values)
                Positioned(
                  left: places[view.index].left,
                  width: places[view.index].width,
                  top: top,
                  height: optionHeight,
                  child: _Option(
                    view,
                    isShown: view == shown,
                    onPressed: () => onShow(view),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Where each option is from the left side of the box, and how wide the box
  /// is. As in the week strip, the places are counted in exact pixels, and only
  /// then is each side moved to a whole one.
  static (List<({double left, double width})>, double) _placesOf(
    TerminalMetrics metrics,
  ) {
    var end = metrics.hairline + _padding;
    final places = <({double left, double width})>[];
    for (final view in AppView.values) {
      final start = places.isEmpty ? end : end + _gap;
      end = start + 2 * _side + view.label.length * metrics.bodyCharacter;
      final left = metrics.snap(start);
      places.add((left: left, width: metrics.snap(end) - left));
    }
    return (places, metrics.snap(end + _padding + metrics.hairline));
  }
}

/// The ground behind the view that is shown, which slides to another one.
class _Marker extends StatelessWidget {
  const _Marker({
    required this.left,
    required this.width,
    required this.top,
    required this.height,
  });

  final double left;
  final double width;
  final double top;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return AnimatedPositioned(
      duration: theme.motion.viewSlide,
      curve: theme.motion.glide,
      left: left,
      width: width,
      top: top,
      height: height,
      child: DecoratedBox(
        key: const ValueKey('indicator'),
        decoration: BoxDecoration(
          color: theme.colors.bg3,
          borderRadius: BorderRadius.circular(TerminalCorners.control),
        ),
      ),
    );
  }
}

/// The button of one view. Only its ink changes slowly, as in today's app.
class _Option extends StatelessWidget {
  const _Option(this.view, {required this.isShown, required this.onPressed});

  final AppView view;
  final bool isShown;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final (colors, metrics) = (theme.colors, theme.metrics);
    return KeyedSubtree(
      key: ValueKey('view:${view.code}'),
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: view.label,
        isToggled: isShown,
        cornerRadius: TerminalCorners.control,
        builder: (_, states) => AnimatedDefaultTextStyle(
          duration: theme.motion.dayHover,
          curve: theme.motion.soft,
          style: theme.typography.body.copyWith(
            color: isShown || states.contains(WidgetState.hovered)
                ? colors.fg
                : colors.fg3,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: metrics.snap(ViewSwitcher._side),
              top: metrics.snap(
                (ViewSwitcher._optionHeight - TerminalTypography.bodyLine) / 2,
              ),
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: WholeWidth(
                child: Text(
                  view.label,
                  softWrap: false,
                  style: TextStyle(
                    fontWeight: isShown ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
