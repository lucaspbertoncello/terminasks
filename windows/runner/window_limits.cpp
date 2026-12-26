#include "window_limits.h"

#include <algorithm>
#include <optional>

namespace {

// Neither shows the window nor brings it to the front.
constexpr UINT kOnlyPlace = SWP_NOZORDER | SWP_NOACTIVATE;

// The part of the monitor of |window| that no taskbar covers. |fallback| is the
// flag of MonitorFromWindow for a window that is outside all of them.
std::optional<RECT> GetWorkArea(HWND window, DWORD fallback) {
  MONITORINFO info{};
  info.cbSize = sizeof(info);
  HMONITOR monitor = ::MonitorFromWindow(window, fallback);
  if (!::GetMonitorInfo(monitor, &info)) {
    return std::nullopt;
  }
  return info.rcWork;
}

}  // namespace

void FitWindow(HWND window) {
  std::optional<RECT> work = GetWorkArea(window, MONITOR_DEFAULTTONEAREST);
  RECT saved{};
  RECT app{};
  if (!work || !::GetWindowRect(window, &saved) ||
      !::GetClientRect(window, &app)) {
    return;
  }
  ::MapWindowPoints(window, nullptr, reinterpret_cast<POINT*>(&app), 2);

  // The borders at the sides and at the foot are invisible: a window that
  // touches the edge of the screen has them outside.
  RECT room = *work;
  room.left -= app.left - saved.left;
  room.right += saved.right - app.right;
  room.bottom += saved.bottom - app.bottom;

  // Windows only applies the least size when the window is given a size, even
  // the one it has. In the corner, it does not grow into another monitor, which
  // may have another scale.
  LONG width = std::min(saved.right - saved.left, room.right - room.left);
  LONG height = std::min(saved.bottom - saved.top, room.bottom - room.top);
  ::SetWindowPos(window, nullptr, room.left, room.top, width, height,
                 kOnlyPlace);

  RECT grown{};
  if (!::GetWindowRect(window, &grown)) {
    return;
  }
  LONG last_left = room.right - (grown.right - grown.left);
  LONG last_top = room.bottom - (grown.bottom - grown.top);
  ::SetWindowPos(window, nullptr,
                 std::max(room.left, std::min(saved.left, last_left)),
                 std::max(room.top, std::min(saved.top, last_top)), 0, 0,
                 kOnlyPlace | SWP_NOSIZE);
}

void LimitLeastSize(HWND window, MINMAXINFO* info) {
  POINT& least = info->ptMinTrackSize;
  std::optional<RECT> work = GetWorkArea(window, MONITOR_DEFAULTTONULL);
  if (!work) {
    // On its way back from minimized, the window is still outside all monitors,
    // and the nearest may not be its own. It returns to a size once accepted.
    least = POINT{};
    return;
  }
  least.x = std::min(least.x, work->right - work->left);
  least.y = std::min(least.y, work->bottom - work->top);
}
