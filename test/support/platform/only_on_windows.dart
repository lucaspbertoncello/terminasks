import 'dart:io';

/// Why a test that reads the edge of the letters is skipped in this system, or
/// null when it is not: each system draws that edge in its own way, and today's
/// app was only measured on Windows.
final String? onlyOnWindows = Platform.isWindows
    ? null
    : 'the edge of the letters was only measured on Windows';
