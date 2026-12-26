#ifndef RUNNER_WINDOW_LIMITS_H_
#define RUNNER_WINDOW_LIMITS_H_

#include <windows.h>

// Gives |window|, which is still hidden and not maximized, at least its least
// size, and brings what the app draws inside the work area of its monitor. The
// least size is the one that lib/app/window/window_manager_app_window.dart asks
// for.
void FitWindow(HWND window);

// Keeps the least size in |info|, the answer to a WM_GETMINMAXINFO of |window|,
// no bigger than the work area of its monitor. While the window is outside all
// monitors, there is no least size.
void LimitLeastSize(HWND window, MINMAXINFO* info);

#endif  // RUNNER_WINDOW_LIMITS_H_
