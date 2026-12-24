<#
Opens the built app, looks at its window and closes it, as a person would.

Usage: powershell -File tool/smoke/windows.ps1 -Exe <app> -Shots <folder>

The photo goes to <folder>\opened.png. What the script saw is written as a
notice of the checks, and each thing that is not as expected as an error.
Exit code: 0 when everything is as expected, 1 otherwise.
#>
param(
  [Parameter(Mandatory = $true)][string]$Exe,
  [Parameter(Mandatory = $true)][string]$Shots
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$WindowTitle = 'terminasks'
$GroundColor = '#1F1E1D'
$OpenLimitMs = 20000
$SettleMs = 2000
$CloseLimitMs = 10000

$script:Failures = 0

Add-Type -AssemblyName System.Drawing
Add-Type -Namespace Smoke -Name Native -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)]
public struct Rect { public int Left, Top, Right, Bottom; }

[DllImport("user32.dll")]
public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);

[DllImport("user32.dll")]
public static extern uint GetDpiForWindow(IntPtr window);

[DllImport("user32.dll", SetLastError = true)]
[return: MarshalAs(UnmanagedType.Bool)]
public static extern bool GetWindowRect(IntPtr window, out Rect area);
'@

function Write-Failure([string]$What, [string]$Expected, [string]$Found) {
  $script:Failures++
  Write-Host "::error::${What}: expected $Expected, found $Found"
}

function Start-App([string]$Path) {
  $info = New-Object System.Diagnostics.ProcessStartInfo
  $info.FileName = (Resolve-Path -LiteralPath $Path).ProviderPath
  # Without the shell in between, Windows does not stop to ask about a program
  # that came from the internet.
  $info.UseShellExecute = $false
  return [System.Diagnostics.Process]::Start($info)
}

# Waits for the visible window with the right title. Returns how many
# milliseconds it took, or -1 when it did not come.
function Wait-Window($App, $Clock) {
  while ($Clock.ElapsedMilliseconds -lt $OpenLimitMs -and -not $App.HasExited) {
    $App.Refresh()
    if ($App.MainWindowTitle -ceq $WindowTitle) {
      return $Clock.ElapsedMilliseconds
    }
    Start-Sleep -Milliseconds 20
  }
  return -1
}

function Get-MissingWindowState($App) {
  if ($App.HasExited) {
    return "the app ended with code $($App.ExitCode)"
  }
  if ($App.MainWindowHandle -eq [IntPtr]::Zero) {
    return 'no visible window'
  }
  return "a window titled '$($App.MainWindowTitle)'"
}

# Photographs the area of the window and returns the color at its center.
function Save-WindowPhoto([IntPtr]$Window, [string]$Path) {
  $area = New-Object Smoke.Native+Rect
  if (-not [Smoke.Native]::GetWindowRect($Window, [ref]$area)) {
    throw (New-Object System.ComponentModel.Win32Exception)
  }
  $width = $area.Right - $area.Left
  $height = $area.Bottom - $area.Top
  $photo = New-Object System.Drawing.Bitmap $width, $height
  try {
    $canvas = [System.Drawing.Graphics]::FromImage($photo)
    try {
      $canvas.CopyFromScreen($area.Left, $area.Top, 0, 0, $photo.Size)
    } finally {
      $canvas.Dispose()
    }
    $photo.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $x = [int][Math]::Floor($width / 2)
    $y = [int][Math]::Floor($height / 2)
    $center = $photo.GetPixel($x, $y)
    return '#{0:X2}{1:X2}{2:X2}' -f $center.R, $center.G, $center.B
  } finally {
    $photo.Dispose()
  }
}

# Closes the app by its window, checks how it ended and returns the summary.
function Close-App($App) {
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $asked = $App.CloseMainWindow()
  if (-not $App.WaitForExit($CloseLimitMs)) {
    $found = "still running (asked to close: $asked)"
    Write-Failure 'closing' "the app to end within $CloseLimitMs ms" $found
    return 'did not close'
  }
  $elapsed = $clock.ElapsedMilliseconds
  if ($App.ExitCode -ne 0) {
    Write-Failure 'closing' 'exit code 0' "exit code $($App.ExitCode)"
  }
  return "closed in $elapsed ms with code $($App.ExitCode)"
}

function Test-OpenAndClose([string]$Folder) {
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $app = Start-App $Exe
  try {
    $openedIn = Wait-Window $app $clock
    if ($openedIn -lt 0) {
      $expected = "a window titled '$WindowTitle' within $OpenLimitMs ms"
      $found = Get-MissingWindowState $app
      Write-Failure 'opening' $expected $found
      return "no window: $found"
    }
    Start-Sleep -Milliseconds $SettleMs
    $app.Refresh()
    if ($app.HasExited) {
      $found = Get-MissingWindowState $app
      Write-Failure 'staying open' 'the app to be running' $found
      return "window in $openedIn ms, then $found"
    }
    $scale = [Smoke.Native]::GetDpiForWindow($app.MainWindowHandle) * 100 / 96
    $photo = Join-Path $Folder 'opened.png'
    $color = Save-WindowPhoto $app.MainWindowHandle $photo
    if ($color -cne $GroundColor) {
      Write-Failure 'color at the center of opened.png' $GroundColor $color
    }
    $closing = Close-App $app
    return "window in $openedIn ms, scale $scale%, center $color, $closing"
  } finally {
    # A living app would hold the output of this script open forever.
    if (-not $app.HasExited) {
      $app.Kill()
    }
    $app.Dispose()
  }
}

# Per monitor, version 2: sizes and photos come in real pixels.
[void][Smoke.Native]::SetThreadDpiAwarenessContext([IntPtr]::new(-4))
$folder = (New-Item -ItemType Directory -Force -Path $Shots).FullName

$summary = Test-OpenAndClose $folder
Write-Host "::notice::$summary"
if ($script:Failures -gt 0) {
  exit 1
}
exit 0
