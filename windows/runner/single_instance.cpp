#include "single_instance.h"

#include <windows.h>

#include "app_names.h"

namespace {

// The class that win32_window.cpp registers for the window.
constexpr wchar_t kWindowClassName[] = L"FLUTTER_RUNNER_WIN32_WINDOW";

}  // namespace

bool ShowRunningInstance() {
  // The handle is left open on purpose: Windows closes it when the process
  // ends, and until then no other process may open the app.
  ::CreateMutexW(nullptr, FALSE, kInstanceName);
  const DWORD error = ::GetLastError();
  // An app that is open as administrator denies the access to this one.
  if (error != ERROR_ALREADY_EXISTS && error != ERROR_ACCESS_DENIED) {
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
