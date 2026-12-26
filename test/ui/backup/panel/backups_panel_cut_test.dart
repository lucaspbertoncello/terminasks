import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/backup/copy_named.dart';
import '../../../support/backup/drawn_backups.dart';
import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_themed.dart';

const BackupRefusal _refusal = BackupRefusal(RefusalCause.wrongClock);

/// The paragraph that writes in the part [part].
RenderParagraph _paragraph(WidgetTester tester, Finder part) {
  return tester.renderObject<RenderParagraph>(
    find.descendant(of: part, matching: find.byType(RichText), matchRoot: true),
  );
}

/// How wide the whole text of [part] would be, in one line.
double _whole(WidgetTester tester, Finder part) {
  return _paragraph(tester, part).getMaxIntrinsicWidth(double.infinity);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'a bucket of 63 letters is cut in one line, and the screen reader '
    'hears it whole',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final bucket = 'a' * 63;
      await pumpBackupsPanel(
        tester,
        BackupsState(
          bucket: BucketClosed(bucket: bucket, refusal: _refusal),
        ),
      );

      final value = backupsPart('state:1');
      expect(tester.getSize(value).height, TerminalTypography.bodyLine);
      expect(_paragraph(tester, value).didExceedMaxLines, isTrue);
      expect(tester.getSemantics(value).label, contains(bucket));
      semantics.dispose();
    },
  );

  testWidgets('the place of a copy is cut in one line, and the screen reader '
      'hears it whole', (tester) async {
    final semantics = tester.ensureSemantics();
    final before = copyNamed('2026-12-23-094000-antes-de-restaurar.sqlite');
    final state = BackupsState(onDisk: [before]);
    await pumpThemed(
      tester,
      loggedBackupsPanel(state),
      physicalSize: const Size(480, 640),
    );
    await tester.pumpAndSettle();

    final where = copyPart(0, 'where');
    const whole = 'antes de restaurar · só no computador';
    expect(tester.getSize(where).height, TerminalTypography.smallLine);
    expect(_paragraph(tester, where).didExceedMaxLines, isTrue);
    expect(tester.getSemantics(where).label, contains(whole));
    semantics.dispose();
  });

  for (final font in AppFont.values) {
    testWidgets('the columns are counted in letters of the font, in '
        '${font.name}', (tester) async {
      final old = copyNamed('2025-12-23-094000.sqlite');
      await pumpThemed(
        tester,
        loggedBackupsPanel(BackupsState(onDisk: [old], bucket: listed([old]))),
        font: font,
      );
      await tester.pumpAndSettle();
      final letter = characterWidth(TerminalTypography(font: font).body);

      for (final (part, letters) in [
        (backupsPart('stateName:0'), 14),
        (copyPart(0, 'day'), 14),
        (copyPart(0, 'time'), 5),
      ]) {
        final width = tester.getSize(part).width;
        expect(width, moreOrLessEquals((letters * letter).roundToDouble()));
        expect(_whole(tester, part), lessThanOrEqualTo(width + 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
