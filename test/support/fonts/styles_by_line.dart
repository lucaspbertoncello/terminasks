import 'package:flutter/painting.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The styles of [typography] on a line of text, by their size and line, as
/// today's app was measured.
Map<String, TextStyle> stylesByLine(TerminalTypography typography) => {
  '13/13': typography.keyName,
  '13/17.55': typography.notice,
  '13/18': typography.block,
  '13/20': typography.small,
  '13/24': typography.spacedSmall,
  '15/24': typography.body,
  '16/20': typography.compactTitle,
  '16/24': typography.title,
  '18/24': typography.figure,
  '22/28': typography.hour,
};

/// Every style of [typography]: those of a line and those of a field.
List<TextStyle> allStyles(TerminalTypography typography) => [
  ...stylesByLine(typography).values,
  typography.field,
  typography.smallField,
];
