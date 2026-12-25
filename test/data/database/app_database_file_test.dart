import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_file.dart';

void main() {
  String pathOn(String operatingSystem, Map<String, String> environment) {
    return appDatabaseFile(
      operatingSystem: operatingSystem,
      environment: environment,
      folderName: 'chosen',
    ).path;
  }

  Matcher throwsStateErrorNaming(String variable) {
    return throwsA(
      isA<StateError>().having(
        (error) => error.message,
        'message',
        contains(variable),
      ),
    );
  }

  test('on Windows it is in APPDATA', () {
    expect(
      pathOn('windows', {'APPDATA': r'C:\Users\ana\AppData\Roaming'}),
      r'C:\Users\ana\AppData\Roaming\chosen\terminasks.sqlite',
    );
  });

  test('on Linux it is in XDG_DATA_HOME', () {
    expect(
      pathOn('linux', {'XDG_DATA_HOME': '/data/ana', 'HOME': '/home/ana'}),
      '/data/ana/chosen/terminasks.sqlite',
    );
  });

  // The rule of the XDG specification: only an absolute path counts.
  for (final (name, environment) in [
    ('without', {'HOME': '/home/ana'}),
    ('with an empty', {'XDG_DATA_HOME': '', 'HOME': '/home/ana'}),
    ('with a relative', {'XDG_DATA_HOME': 'data', 'HOME': '/home/ana'}),
  ]) {
    test('on Linux $name XDG_DATA_HOME it is in HOME', () {
      expect(
        pathOn('linux', environment),
        '/home/ana/.local/share/chosen/terminasks.sqlite',
      );
    });
  }

  test('on macOS it is in Application Support', () {
    expect(
      pathOn('macos', {'HOME': '/Users/ana'}),
      '/Users/ana/Library/Application Support/chosen/terminasks.sqlite',
    );
  });

  for (final (operatingSystem, variable) in [
    ('windows', 'APPDATA'),
    ('linux', 'HOME'),
    ('macos', 'HOME'),
  ]) {
    test('on $operatingSystem it needs $variable', () {
      expect(
        () => pathOn(operatingSystem, {}),
        throwsStateErrorNaming(variable),
      );
      expect(
        () => pathOn(operatingSystem, {variable: ''}),
        throwsStateErrorNaming(variable),
      );
    });
  }

  test('refuses a system the app does not run on', () {
    expect(() => pathOn('android', {'HOME': '/'}), throwsUnsupportedError);
  });
}
