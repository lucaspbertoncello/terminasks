#include "window_placement.h"

namespace {

constexpr wchar_t kRegistryKey[] = L"Software\\terminasks";
constexpr wchar_t kRegistryValue[] = L"WindowPlacement";

}  // namespace

int RestoreWindowPlacement(HWND window) {
  WINDOWPLACEMENT placement{};
  DWORD size = sizeof(placement);
  LSTATUS result = ::RegGetValueW(HKEY_CURRENT_USER, kRegistryKey,
                                  kRegistryValue, RRF_RT_REG_BINARY, nullptr,
                                  &placement, &size);
  if (result != ERROR_SUCCESS || size != sizeof(placement)) {
    return SW_SHOWMAXIMIZED;
  }

  // Windows does fill in this flag for a window that was minimized while
  // maximized, although the page of GetWindowPlacement says it is always zero.
  bool maximized = placement.showCmd == SW_SHOWMAXIMIZED ||
                   (placement.showCmd == SW_SHOWMINIMIZED &&
                    (placement.flags & WPF_RESTORETOMAXIMIZED) != 0);

  // Twice: moving to a monitor of another scale also resizes the window, and
  // the second call, already on that monitor, gives it the exact size.
  placement.showCmd = SW_HIDE;
  ::SetWindowPlacement(window, &placement);
  ::SetWindowPlacement(window, &placement);

  return maximized ? SW_SHOWMAXIMIZED : SW_SHOWNORMAL;
}

void SaveWindowPlacement(HWND window) {
  WINDOWPLACEMENT placement{};
  placement.length = sizeof(placement);
  if (!::GetWindowPlacement(window, &placement)) {
    return;
  }
  // If this fails, the next opening uses the place saved before, or none.
  ::RegSetKeyValueW(HKEY_CURRENT_USER, kRegistryKey, kRegistryValue, REG_BINARY,
                    &placement, sizeof(placement));
}
