import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/views/app_view.dart';

/// The view the app opens on: the board, unless the startup says another.
final Provider<AppView> initialViewProvider = Provider((ref) => AppView.board);
