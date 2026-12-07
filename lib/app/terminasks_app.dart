import 'package:flutter/widgets.dart';

/// The root of the app: opens the window on an empty shell.
///
/// Screens, theme and state are wired here as they are built.
class TerminasksApp extends StatelessWidget {
  /// Creates the root of the app.
  const TerminasksApp({super.key});

  /// Identifies the empty shell in tests.
  static const Key shellKey = Key('terminasks-shell');

  // Placeholder until the theme exists; every color then comes from it.
  static const Color _ground = Color(0xFF1F1E1D);

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'terminasks',
      color: _ground,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return const ColoredBox(key: shellKey, color: _ground);
      },
    );
  }
}
