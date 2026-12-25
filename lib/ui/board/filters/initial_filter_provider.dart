import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_filter.dart';

/// The filter the board opens with. The startup overrides it with the saved
/// one.
final Provider<BoardFilter> initialFilterProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the filter.'),
);
