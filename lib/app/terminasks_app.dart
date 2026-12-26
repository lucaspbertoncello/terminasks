import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/app/motion/system_motion_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

/// The root of the screen: the theme, which follows the tone, the scale of the
/// screen and the choice of the person about motion.
class TerminasksApp extends ConsumerWidget {
  /// Creates the root around [home].
  const TerminasksApp({required this.home, super.key});

  /// What fills the window.
  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tone = ref.watch(toneProvider);
    final isLessMotionAsked = ref.watch(systemMotionProvider);
    return WidgetsApp(
      title: 'terminasks',
      color: clayPalette(tone).bg,
      debugShowCheckedModeBanner: false,
      // The sizes are part of the design, in whole pixels: the scale of the
      // screen is what enlarges them.
      builder: (context, _) => MediaQuery.withNoTextScaling(
        child: TerminalTheme(
          data: TerminalThemeData(
            tone: tone,
            font: AppFont.geist,
            pixelRatio: MediaQuery.devicePixelRatioOf(context),
            // Flutter does not tell what Windows asks.
            isMotionReduced:
                isLessMotionAsked || MediaQuery.disableAnimationsOf(context),
          ),
          child: home,
        ),
      ),
    );
  }
}
