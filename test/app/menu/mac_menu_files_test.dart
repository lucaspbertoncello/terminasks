import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/menu/mac_menu.dart';

import '../../support/smoke/names_in.dart';

const String _menu = 'macos/Runner/Base.lproj/MainMenu.xib';
const String _delegate = 'macos/Runner/AppDelegate.swift';
const String _info = 'macos/Runner/Info.plist';

// What the file calls a line between two items.
const String _line = 'isSeparatorItem';

void main() {
  test('the menu is in Portuguese, with only what the app does', () {
    // An item that opens a menu says its name twice.
    expect(
      namesIn(_menu, r'<menu(?:Item)? (?:key="submenu" )?(?:title=")?([^"=]+)'),
      [
        'Main Menu',
        ...['APP_NAME', 'APP_NAME'],
        ...['Sobre o APP_NAME', _line],
        ...['Serviços', 'Serviços', _line],
        ...['Ocultar APP_NAME', 'Ocultar Outros', 'Mostrar Tudo', _line],
        'Encerrar APP_NAME',
        ...['Editar', 'Editar'],
        ...['Desfazer', 'Refazer', _line],
        ...['Cortar', 'Copiar', 'Colar', 'Selecionar Tudo'],
        ...['Visualizar', 'Visualizar', 'Entrar em Tela Cheia'],
        ...['Janela', 'Janela'],
        ...['Minimizar', 'Zoom', _line, 'Trazer Todas para a Frente'],
      ],
    );
  });

  test('each item of the text has its key and its name for the app', () {
    expect(namesIn(_menu, '<menuItem (.+ identifier=".+") id='), [
      'title="Desfazer" keyEquivalent="z" identifier="undo"',
      'title="Refazer" keyEquivalent="Z" identifier="redo"',
      'title="Cortar" keyEquivalent="x" identifier="cut"',
      'title="Copiar" keyEquivalent="c" identifier="copy"',
      'title="Colar" keyEquivalent="v" identifier="paste"',
      'title="Selecionar Tudo" keyEquivalent="a" identifier="selectAll"',
    ]);
  });

  test('the items that edit the text have the names that the app knows', () {
    expect(
      namesIn(
        _menu,
        r'identifier="(\w+)" id="[^"]+">\s*<connections>\s*'
        '<action selector="editText:" target="-1"',
      ),
      macMenuIntents.keys,
    );
  });

  test('the Mac has the action of the items', () {
    expect(namesIn(_delegate, r'@IBAction func (\w+)\(_ '), ['editText']);
  });

  test('the Mac speaks where the app listens', () {
    final spoken = namesIn(_delegate, r'FlutterMethodChannel\(\s*name: "(.+)"');

    expect(spoken, hasLength(1));
    expect(
      namesIn('lib/app/menu/mac_menu.dart', r"MethodChannel\('(.+)'\)"),
      spoken,
    );
  });

  test('the app listens as soon as it starts', () {
    expect(
      namesIn(
        'lib/main.dart',
        r'ensureInitialized\(\);\s*(listenToMacMenu)\(\);',
      ),
      ['listenToMacMenu'],
    );
  });

  test('what the system adds by itself is in Portuguese too', () {
    expect(
      namesIn(
        _info,
        r'<key>CFBundleDevelopmentRegion</key>\s*<string>(.+)</string>',
      ),
      ['pt_BR'],
    );
    expect(
      namesIn(
        _info,
        r'<key>CFBundleLocalizations</key>\s*<array>\s*([^]*?)\s*</array>',
      ),
      ['<string>pt_BR</string>'],
    );
  });

  test('the window about the app says whose it is', () {
    expect(
      namesIn(
        'macos/Runner/Configs/AppInfo.xcconfig',
        '^PRODUCT_COPYRIGHT = (.+)',
      ),
      ['© 2026 Lucas Bertoncello. MIT License.'],
    );
  });
}
