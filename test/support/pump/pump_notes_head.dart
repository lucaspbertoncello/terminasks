import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';

import '../notes/head_chips.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// A head as wide as the inside of the panel, at the corner of the screen.
Future<void> pumpNotesHead(
  WidgetTester tester, {
  NoteSaveStatus status = NoteSaveStatus.none,
  VoidCallback? onBack,
  VoidCallback? onClose,
  bool hasActions = false,
  double width = 479,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: RepaintBoundary(
          key: capturedKey,
          child: NotesHead(
            title: onBack == null ? 'notas' : 'nota',
            status: status,
            onBack: onBack,
            onClose: onClose ?? () {},
            actions: hasActions ? headChips() : const [],
          ),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}
