import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/domain/version/new_version_text.dart';
import 'package:terminasks/ui/shared/button/bar_button_face.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The button of the status bar that downloads a new version.
class NewVersionButton extends StatelessWidget {
  /// Creates the button of [version].
  const NewVersionButton({
    required this.version,
    required this.onPressed,
    super.key,
  });

  /// The version that there is to download.
  final AppVersion version;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = TerminalTheme.of(context).colors.accent;
    return Pressable(
      key: const ValueKey('newVersion'),
      onPressed: onPressed,
      semanticLabel: newVersionLabel(version),
      cornerRadius: TerminalCorners.block,
      builder: (_, states) => BarButtonFace(
        name: newVersionName(version),
        nameKey: const ValueKey('versionName'),
        ink: accent,
        isLit: states.contains(WidgetState.hovered),
        after: const [_Arrow()],
      ),
    );
  }
}

/// The arrow after the name, one character away from it.
class _Arrow extends StatelessWidget {
  const _Arrow();

  // Today's drawing takes it from another font, which is wider than the Geist
  // Mono: the place has that width.
  static const double _width = 9.5;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final room = metrics.snap(BarButtonFace.height);
    return Padding(
      padding: EdgeInsets.only(
        left: metrics.snap(metrics.smallCharacter),
        top: metrics.snap((room - TerminalTypography.smallLine) / 2),
      ),
      child: SizedBox(
        key: const ValueKey('versionArrow'),
        width: metrics.snap(_width),
        // It changes tone along with the name, which is one text with it.
        child: AnimatedDefaultTextStyle(
          duration: theme.motion.hover,
          curve: theme.motion.soft,
          style: theme.typography.small.copyWith(color: theme.colors.accent),
          child: const Text(
            '↗',
            softWrap: false,
            overflow: TextOverflow.visible,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
