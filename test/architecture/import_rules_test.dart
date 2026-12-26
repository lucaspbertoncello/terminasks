import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'import_rules.dart';

/// What each file may not import, one case for each prohibition.
const Map<String, List<String>> _forbidden = {
  'lib/domain/tasks/task.dart': [
    'package:flutter/widgets.dart',
    'package:flutter_riverpod/flutter_riverpod.dart',
    'package:drift/drift.dart',
    'package:sqlite3/sqlite3.dart',
    'package:riverpod/riverpod.dart',
    'dart:ui',
    'dart:io',
    'dart:ffi',
    'package:terminasks/data/tasks/task_repository.dart',
    'package:terminasks/ui/tasks/task_card.dart',
    'package:terminasks/app/terminasks_app.dart',
  ],
  'lib/data/tasks/task_repository.dart': [
    'package:terminasks/ui/tasks/task_card.dart',
    'package:terminasks/app/terminasks_app.dart',
    'package:flutter/foundation.dart',
  ],
  'lib/ui/tasks/task_card.dart': [
    'package:terminasks/app/terminasks_app.dart',
    'package:drift/drift.dart',
    'package:sqlite3/sqlite3.dart',
    'dart:io',
    'dart:ffi',
    'package:window_manager/window_manager.dart',
    'package:win32/win32.dart',
    'package:url_launcher/url_launcher.dart',
    'package:terminasks/data/tasks/task_repository.dart',
    'package:terminasks/data/tasks/tasks_provider_row.dart',
    'package:terminasks/data/database/app_database_provider.dart',
  ],
  'lib/app/terminasks_app.dart': [
    'package:flutter/material.dart',
    'package:flutter/cupertino.dart',
    'package:material_ui/material_ui.dart',
    'package:cupertino_ui/cupertino_ui.dart',
    'package:window_manager/window_manager.dart',
    'package:win32/win32.dart',
    'package:url_launcher/url_launcher.dart',
    'package:url_launcher_windows/url_launcher_windows.dart',
    '../ui/tasks/task_card.dart',
  ],
  'lib/app/windows_only/sound_voices.dart': ['package:win32/win32.dart'],
  'lib/app/sound/my_windows_sound.dart': ['package:win32/win32.dart'],
  'lib/ui/sound/windows_sound.dart': ['package:win32/win32.dart'],
  'lib/data/sound/windows_sound.dart': ['package:win32/win32.dart'],
  'lib/main.dart': ['package:flutter/material.dart', 'app/terminasks_app.dart'],
};

/// What each file may import, although it looks like something forbidden.
const Map<String, List<String>> _allowed = {
  'lib/domain/tasks/task.dart': [
    'dart:math',
    'package:terminasks/domain/tasks/task_state.dart',
  ],
  'lib/data/tasks/task_repository.dart': [
    'package:flutter_riverpod/flutter_riverpod.dart',
    'package:drift/drift.dart',
    'package:sqlite3/sqlite3.dart',
    'dart:io',
    'package:terminasks/domain/tasks/task.dart',
  ],
  'lib/ui/tasks/task_card.dart': [
    'package:flutter/widgets.dart',
    'dart:ui',
    'package:terminasks/domain/tasks/task.dart',
    'package:terminasks/data/tasks/tasks_provider.dart',
    'package:terminasks/data/settings/settings_repository_provider.dart',
  ],
  'lib/app/terminasks_app.dart': [
    'package:terminasks/ui/tasks/task_card.dart',
    'package:terminasks/data/tasks/task_repository.dart',
  ],
  'lib/app/window/window_manager_app_window.dart': [
    'package:window_manager/window_manager.dart',
  ],
  'lib/app/links/open_with_system.dart': [
    'package:url_launcher/url_launcher.dart',
  ],
  'lib/app/sound/windows_sound_device.dart': ['package:win32/win32.dart'],
  'lib/app/windows_vault.dart': ['package:win32/win32.dart'],
};

void main() {
  group('importViolations refuses', () {
    for (final MapEntry(key: from, value: imports) in _forbidden.entries) {
      for (final import in imports) {
        test('$import in $from', () {
          expect(importViolations(from, [import]), [
            allOf(contains(from), contains(import)),
          ]);
        });
      }
    }

    test('only the forbidden ones of a list', () {
      final violations = importViolations('lib/domain/tasks/task.dart', [
        'dart:math',
        'dart:io',
        'package:terminasks/domain/tasks/task_state.dart',
        'dart:ui',
      ]);

      expect(violations, [contains('dart:io'), contains('dart:ui')]);
    });
  });

  group('importViolations accepts', () {
    for (final MapEntry(key: from, value: imports) in _allowed.entries) {
      for (final import in imports) {
        test('$import in $from', () {
          expect(importViolations(from, [import]), isEmpty);
        });
      }
    }
  });

  group('violationsInProject', () {
    late Directory project;

    setUp(() {
      project = Directory.systemTemp.createTempSync('terminasks-imports-');
    });
    tearDown(() => project.deleteSync(recursive: true));

    void write(String path, String source) {
      File('${project.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
    }

    test('finds an import and an export at any depth', () {
      write('lib/domain/tasks/task.dart', "import 'dart:io';\n");
      write(
        'lib/data/tasks/a/b.dart',
        'export "package:flutter/widgets.dart";',
      );

      expect(
        violationsInProject(project.path),
        unorderedEquals([
          allOf(contains('lib/domain/tasks/task.dart'), contains('dart:io')),
          allOf(
            contains('lib/data/tasks/a/b.dart'),
            contains('package:flutter/widgets.dart'),
          ),
        ]),
      );
    });

    test('finds every address of a conditional import', () {
      write(
        'lib/domain/tasks/task.dart',
        "import 'dart:math'\n"
            "    if (dart.library.io) 'dart:io'\n"
            "    if (dart.library.ui) 'dart:ui' as other;\n",
      );

      expect(violationsInProject(project.path), [
        contains('dart:io'),
        contains('dart:ui'),
      ]);
    });

    test('ignores text that is not an import', () {
      write(
        'lib/domain/tasks/task.dart',
        "import 'dart:math' show max;\n"
            "// import 'dart:io';\n"
            "/// Never import 'dart:ui' here.\n"
            "const String name = 'dart:ffi';\n",
      );
      write('lib/domain/README.md', "import 'dart:io';\n");

      expect(violationsInProject(project.path), isEmpty);
    });
  });

  test('the code in lib/ follows the rules', () {
    expect(File('lib/main.dart').existsSync(), isTrue);
    expect(violationsInProject(Directory.current.path), isEmpty);
  });
}
