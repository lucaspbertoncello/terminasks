<#
What the scripts of this folder use to open, measure and close the app: the calls
to Windows and the functions around them. It checks nothing: when the app cannot be opened
or closed, or Windows refuses a call, it throws.

Usage: . "$PSScriptRoot/window_api.ps1"
#>

$OpenLimitMs = 20000
$SettleMs = 2000
$CloseLimitMs = 10000
$PollMs = 10

Add-Type -Namespace Smoke -Name Native -MemberDefinition @'
public const int Minimize = 6;
public const int Restore = 9;
public const uint NearestMonitor = 2;

[StructLayout(LayoutKind.Sequential)]
public struct Rect {
  public int Left, Top, Right, Bottom;
  public override string ToString() {
    return Left + "," + Top + " " + (Right - Left) + "x" + (Bottom - Top);
  }
}

[StructLayout(LayoutKind.Sequential)]
public struct Point { public int X, Y; }

[StructLayout(LayoutKind.Sequential)]
public struct MonitorInfo { public int Size; public Rect Full, Work; public uint Flags; }

[DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
[DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr window);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr window);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr window);
[DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr window);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr window, int command);
[DllImport("user32.dll", SetLastError = true)]
public static extern bool MoveWindow(IntPtr window, int x, int y, int width, int height, bool repaint);
[DllImport("user32.dll", SetLastError = true)]
public static extern bool GetWindowRect(IntPtr window, out Rect area);
[DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr window, out Rect area);
[DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr window, ref Point corner);
[DllImport("user32.dll")] public static extern IntPtr MonitorFromRect(ref Rect area, uint fallback);
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern bool GetMonitorInfo(IntPtr monitor, ref MonitorInfo info);
'@

# Asks again and again until the answer is yes. Returns false when time is up.
function Wait-Until([int]$LimitMs, [scriptblock]$Condition) {
  $waiting = [System.Diagnostics.Stopwatch]::StartNew()
  while (-not (& $Condition)) {
    if ($waiting.ElapsedMilliseconds -ge $LimitMs) {
      return $false
    }
    Start-Sleep -Milliseconds $PollMs
  }
  return $true
}

function Start-App([string]$Path) {
  $info = New-Object System.Diagnostics.ProcessStartInfo
  $info.FileName = (Resolve-Path -LiteralPath $Path).ProviderPath
  # Without the shell in between, Windows does not stop to ask about a program
  # that came from the internet.
  $info.UseShellExecute = $false
  return [System.Diagnostics.Process]::Start($info)
}

# Ends the app if it is still alive: it would hold the output of the script open
# forever.
function Stop-App([System.Diagnostics.Process]$Process) {
  if (-not $Process.HasExited) {
    $Process.Kill()
    [void]$Process.WaitForExit($CloseLimitMs)
  }
  $Process.Dispose()
}

function Get-OpeningState([System.Diagnostics.Process]$Process) {
  if ($Process.HasExited) {
    return "the app ended with code $($Process.ExitCode)"
  }
  $Process.Refresh()
  if ($Process.MainWindowHandle -eq [IntPtr]::Zero) {
    return 'no visible window'
  }
  return "a window titled '$($Process.MainWindowTitle)'"
}

# Opens the app and waits for its window, titled $Title. Returns the process, the
# window, how long it took to appear and the scale of the screen it is on.
function Open-App([string]$Path, [string]$Title) {
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $process = Start-App $Path
  try {
    $wanted = "a window titled '$Title'"
    [void](Wait-Until $OpenLimitMs {
      $process.HasExited -or (Get-OpeningState $process) -ceq $wanted
    })
    $openedIn = $clock.ElapsedMilliseconds
    $found = Get-OpeningState $process
    if ($found -cne $wanted) {
      throw "opening: expected $wanted within $OpenLimitMs ms, found $found"
    }
    Start-Sleep -Milliseconds $SettleMs
    $found = Get-OpeningState $process
    if ($found -cne $wanted) {
      throw "staying open: expected $wanted, found $found"
    }
    $window = $process.MainWindowHandle
    $scale = [Smoke.Native]::GetDpiForWindow($window) / 96
    return @{ Process = $process; Window = $window; OpenedInMs = $openedIn; Scale = $scale }
  } catch {
    Stop-App $process
    throw
  }
}

# Closes the app by its window, as a person would, and runs $Meanwhile on it as
# soon as it was asked. Returns the exit code, how long it all took and how much
# of it came after the window was gone.
function Close-App($App, [scriptblock]$Meanwhile) {
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $asked = $App.Process.CloseMainWindow()
  & $Meanwhile $App
  [void](Wait-Until $CloseLimitMs { -not [Smoke.Native]::IsWindowVisible($App.Window) })
  $goneIn = $clock.ElapsedMilliseconds
  if (-not $App.Process.WaitForExit([Math]::Max(0, $CloseLimitMs - $goneIn))) {
    throw "closing: expected the app to end within $CloseLimitMs ms, found it running (asked to close: $asked)"
  }
  $closedIn = $clock.ElapsedMilliseconds
  return @{ Code = $App.Process.ExitCode; ClosedInMs = $closedIn; EndingMs = $closedIn - $goneIn }
}

function Get-WindowState([IntPtr]$Window) {
  if ([Smoke.Native]::IsIconic($Window)) {
    return 'minimized'
  }
  if ([Smoke.Native]::IsZoomed($Window)) {
    return 'maximized'
  }
  return 'normal'
}

function Get-WindowArea([IntPtr]$Window) {
  $area = New-Object Smoke.Native+Rect
  if (-not [Smoke.Native]::GetWindowRect($Window, [ref]$area)) {
    throw (New-Object System.ComponentModel.Win32Exception)
  }
  return $area
}

# The part of the monitor closest to $Area that no taskbar covers.
function Get-WorkArea($Area) {
  $monitor = [Smoke.Native]::MonitorFromRect([ref]$Area, [Smoke.Native]::NearestMonitor)
  $info = New-Object Smoke.Native+MonitorInfo
  $info.Size = [System.Runtime.InteropServices.Marshal]::SizeOf($info)
  if (-not [Smoke.Native]::GetMonitorInfo($monitor, [ref]$info)) {
    throw "no monitor close to $Area"
  }
  return $info.Work
}

# The part of the window that the app draws, in pixels of the screen.
function Get-AppArea([IntPtr]$Window) {
  $area = New-Object Smoke.Native+Rect
  $corner = New-Object Smoke.Native+Point
  if (-not [Smoke.Native]::GetClientRect($Window, [ref]$area) -or
      -not [Smoke.Native]::ClientToScreen($Window, [ref]$corner)) {
    throw "no app area in window $Window"
  }
  # It comes measured from its own corner.
  $area.Left = $corner.X
  $area.Top = $corner.Y
  $area.Right += $corner.X
  $area.Bottom += $corner.Y
  return $area
}

# The name of the program whose window is in front of the others.
function Get-FrontProgram {
  $front = [Smoke.Native]::GetForegroundWindow()
  $owner = Get-Process | Where-Object { $_.MainWindowHandle -eq $front }
  if ($front -eq [IntPtr]::Zero -or -not $owner) {
    return "window $front"
  }
  return @($owner)[0].ProcessName
}
