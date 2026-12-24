#include "single_instance.h"

#include <windows.h>

namespace {

// One per user session: each person signed in to the computer has their own.
constexpr wchar_t kMutexName[] = L"Local\\dev.terminasks.terminasks";

// The class that win32_window.cpp registers for the window.
constexpr wchar_t kWindowClassName[] = L"FLUTTER_RUNNER_WIN32_WINDOW";

}  // namespace

bool ShowRunningInstance() {
  // The handle is left open on purpose: Windows closes it when the process
  // ends, and until then no other process may open the app.
  ::CreateMutexW(nullptr, FALSE, kMutexName);
  if (::GetLastError() != ERROR_ALREADY_EXISTS) {
    return false;
  }

  HWND window = ::FindWindowW(kWindowClassName, kWindowTitle);
  if (window != nullptr) {
    if (::IsIconic(window)) {
      ::ShowWindow(window, SW_RESTORE);
    }
    ::SetForegroundWindow(window);
  }
  return true;
}
