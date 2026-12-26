import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/smoke/names_in.dart';

/// The color as the scripts write it: `#262624`.
String _written(Color color) {
  final numbers = color.toARGB32().toRadixString(16).toUpperCase();
  return '#${numbers.substring(2)}';
}

void main() {
  const linux = 'tool/smoke/linux_app.sh';
  const mac = 'tool/smoke/macos_app.sh';
  const windows = 'tool/smoke/app_photo.ps1';

  test('the scripts look for the colors of the dark palette', () {
    final colors = clayPalette(Tone.dark);
    final bar = _written(colors.bg1);
    final ground = _written(colors.bg);

    expect(namesIn(linux, "SIDE_COLORS='(.+)'"), ['$bar $ground $bar']);
    expect(namesIn(mac, "BAR_COLOR='(.+)'"), [bar]);
    expect(namesIn(mac, "GROUND_COLOR='(.+)'"), [ground]);
    expect(namesIn(windows, r"^\$BarColor = '(.+)'"), [bar]);
    expect(namesIn(windows, r"^\$GroundColor = '(.+)'"), [ground]);
  });

  test('the script of Linux looks for the least size that the app asks', () {
    const native = 'linux/runner/my_application.cc';
    final [width] = namesIn(native, r'kLeastWidth = (\d+);');
    final [height] = namesIn(native, r'kLeastHeight = (\d+);');

    expect(namesIn(linux, "LEAST_SIZE='(.+)'"), ['$width by $height']);
  });
}
