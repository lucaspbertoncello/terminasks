#ifndef RUNNER_APP_NAMES_H_
#define RUNNER_APP_NAMES_H_

// The names by which Windows knows the app. A build for tests, whose version is
// 0.0.0, has names of its own: it opens beside the published app and touches
// nothing of it. tool/smoke/app_names.ps1 repeats them, and
// tool/release/windows/terminasks.iss the title and kInstanceName.
//
// The folder of the data has its own rule, in Dart
// (lib/domain/version/app_build.dart). The two agree on a version of three
// numbers, as 1.2.0, the only kind to publish. With something after them, as in
// 1.2.0-beta, the names here are the published ones and the folder is the one
// for tests.
//
// kWindowTitle: the title of the window, by which a second opening of the app
// finds the first one.
// kInstanceName: what keeps the app from opening twice. One per user session:
// each person signed in to the computer has their own.
// kRegistryKey: where the place of the window is kept.

// In an #if, what is not defined is zero: with no version, it is for tests.
#if FLUTTER_VERSION_MAJOR == 0 && FLUTTER_VERSION_MINOR == 0 && \
    FLUTTER_VERSION_PATCH == 0

inline constexpr wchar_t kWindowTitle[] = L"terminasks (teste)";
inline constexpr wchar_t kInstanceName[] =
    L"Local\\dev.terminasks.terminasks.teste";
inline constexpr wchar_t kRegistryKey[] = L"Software\\terminasks-teste";

#else

inline constexpr wchar_t kWindowTitle[] = L"terminasks";
inline constexpr wchar_t kInstanceName[] = L"Local\\dev.terminasks.terminasks";
inline constexpr wchar_t kRegistryKey[] = L"Software\\terminasks";

#endif

#endif  // RUNNER_APP_NAMES_H_
