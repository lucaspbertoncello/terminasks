#ifndef RUNNER_WINDOW_PLACEMENT_H_
#define RUNNER_WINDOW_PLACEMENT_H_

#include <windows.h>

// Puts |window|, which is still hidden, where it was when the app was last
// closed. Returns the command for its first ShowWindow: maximized when it was
// closed that way, even if minimized afterwards, or when nothing was saved.
int RestoreWindowPlacement(HWND window);

// Saves where |window| is, for the next time the app opens.
void SaveWindowPlacement(HWND window);

#endif  // RUNNER_WINDOW_PLACEMENT_H_
