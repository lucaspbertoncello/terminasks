import 'package:flutter/rendering.dart';

/// What is painted while [act] runs, in order. Nothing is left watching, also
/// when it fails.
Future<List<RenderObject>> watchPaints(Future<void> Function() act) async {
  final painted = <RenderObject>[];
  debugOnProfilePaint = painted.add;
  try {
    await act();
  } finally {
    debugOnProfilePaint = null;
  }
  return painted;
}
