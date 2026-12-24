import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/window/app_window.dart';

/// The window of the app. The startup overrides it with the one it opened.
final Provider<AppWindow> appWindowProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the window.'),
);
