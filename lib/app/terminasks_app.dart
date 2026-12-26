import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/app/motion/system_motion_provider.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/shared/keys/app_shortcuts.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

/// The root of the screen: the theme, which follows the tone, the scale of the
/// screen and the choice of the person about motion.
class TerminasksApp extends ConsumerStatefulWidget {
  /// Creates the root around [home].
  const TerminasksApp({required this.home, super.key});

  /// What fills the window.
  final Widget home;

  @override
  ConsumerState<TerminasksApp> createState() => _TerminasksAppState();
}

class _TerminasksAppState extends ConsumerState<TerminasksApp> {
  // Whether the next frame is the first one in another font.
  bool _isFontNew = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(fontProvider, (_, _) => _takeFont());
  }

  /// Every letter changes its size in a single frame, and nothing slides to its
  /// new place in it: only that frame has no motion.
  void _takeFont() {
    setState(() => _isFontNew = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _isFontNew = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tone = ref.watch(toneProvider);
    final font = ref.watch(fontProvider);
    final isLessMotionAsked = ref.watch(systemMotionProvider);
    return WidgetsApp(
      title: 'terminasks',
      color: clayPalette(tone).bg,
      debugShowCheckedModeBanner: false,
      shortcuts: appShortcuts(),
      // The sizes are part of the design, in whole pixels: the scale of the
      // screen is what enlarges them.
      builder: (context, _) => MediaQuery.withNoTextScaling(
        child: TerminalTheme(
          data: TerminalThemeData(
            tone: tone,
            font: font,
            pixelRatio: MediaQuery.devicePixelRatioOf(context),
            // Flutter does not tell what Windows asks.
            isMotionReduced:
                _isFontNew ||
                isLessMotionAsked ||
                MediaQuery.disableAnimationsOf(context),
          ),
          child: widget.home,
        ),
      ),
    );
  }
}
