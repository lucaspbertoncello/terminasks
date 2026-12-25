import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk.dart';

/// Who takes the person from card to card.
final Provider<CursorWalk> cursorWalkProvider = Provider(CursorWalk.new);
