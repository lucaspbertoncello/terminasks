import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

/// Whether what is open covers the window: until it closes, nothing behind it
/// is taken by the mouse, nor gives way to another view.
final Provider<bool> isWindowCoveredProvider = Provider(
  (ref) => ref.watch(openLayerProvider)?.coversWindow ?? false,
);
