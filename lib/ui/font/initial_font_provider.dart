import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/app_font.dart';

/// The font the app opens in. The startup overrides it with the saved one.
final Provider<AppFont> initialFontProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the font.'),
);
