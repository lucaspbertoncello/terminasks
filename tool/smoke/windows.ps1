<#
Opens the built app several times, looks at its window and closes it, as a
person would.

Usage: powershell -File tool/smoke/windows.ps1 -Exe <app> -Shots <folder>

It starts by forgetting where the window was left, and expects the app in the
dark. The last time, it writes a task in the database. In a build for tests, whose
version is 0.0.0, nothing of this touches the real data; in one with the number of
a version, it does. The photos go to opened.png, reopened.png and written.png, in
<folder>. What the script saw is written as a notice of the checks, and each thing
that is not as expected as an error.
Exit code: 0 when everything is as expected, 1 otherwise.
#>
param(
  [Parameter(Mandatory = $true)][string]$Exe,
  [Parameter(Mandatory = $true)][string]$Shots
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$ReactLimitMs = 3000
# The least the app is drawn in, and how much more of it is still the least.
$LeastWidth = 980
$LeastHeight = 640
$LeastSlack = 10
$PlacementValue = 'WindowPlacement'
# Where rcNormalPosition starts inside WINDOWPLACEMENT.
$NormalPositionOffset = 28

$script:Failures = 0
$script:Seen = @()

# Opens the app, runs $Look on it, closes it and writes down what was seen.
# $WhileClosing runs on it as soon as it was asked to close.
function Invoke-Opening([string]$Case, [scriptblock]$Look, [scriptblock]$WhileClosing = {}) {
  $app = Open-App $Exe $script:Names.WindowTitle
  try {
    $state = Get-WindowState $app.Window
    $area = Get-WindowArea $app.Window
    $script:Seen += "${Case}: window in $($app.OpenedInMs) ms, $state at $area, app at $(Get-AppArea $app.Window), scale $($app.Scale * 100)%"
    Confirm-AppTop $Case $app
    & $Look $app
    $closing = Close-App $app $WhileClosing
    Confirm-Equal "${Case}, closing" 'exit code 0' "exit code $($closing.Code)"
    $script:Seen += "${Case}: closed in $($closing.ClosedInMs) ms, $($closing.EndingMs) ms of them without a window"
  } finally {
    Stop-App $app.Process
  }
}

function Set-Minimized($App) {
  [void][Smoke.Native]::ShowWindow($App.Window, [Smoke.Native]::Minimize)
  [void](Wait-Until $ReactLimitMs { [Smoke.Native]::IsIconic($App.Window) })
  Confirm-State 'minimizing' $App 'minimized'
}

# Opens the app again while it is minimized: the second one has to end by itself
# and leave the first in front, as it was before being minimized.
function Confirm-SecondOpening($App) {
  $name = $App.Process.ProcessName
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $second = Start-App $Exe
  try {
    [void]$second.WaitForExit($CloseLimitMs)
    $endedIn = $clock.ElapsedMilliseconds
    $found = Get-OpeningState $second
    Confirm-Equal "second opening, after $endedIn ms" 'the app ended with code 0' $found
    # By the path: the other version, which may be open, has the same name.
    Confirm-Equal "processes of $name" '1' @(Get-Process -Name $name | Where-Object { $_.Path -eq $App.Process.Path }).Count
  } finally {
    Stop-App $second
  }
  [void](Wait-Until $ReactLimitMs {
    [Smoke.Native]::GetForegroundWindow() -eq $App.Window -and
      -not [Smoke.Native]::IsIconic($App.Window)
  })
  Confirm-State 'first window after the second opening' $App 'maximized'
  $front = Get-FrontProgram
  Confirm-Equal 'program in front after the second opening' $name $front
  $script:Seen += "second opening: $found in $endedIn ms, $front in front"
}

# Restores the window and asks for a place and a size, in pixels of a screen at
# 100%. Windows may give it another size.
function Move-App($App, [int]$Left, [int]$Top, [int]$Width, [int]$Height) {
  [void][Smoke.Native]::ShowWindow($App.Window, [Smoke.Native]::Restore)
  $x, $y, $w, $h = $Left, $Top, $Width, $Height | ForEach-Object { [int]($_ * $App.Scale) }
  if (-not [Smoke.Native]::MoveWindow($App.Window, $x, $y, $w, $h, $true)) {
    throw (New-Object System.ComponentModel.Win32Exception)
  }
  Confirm-State 'restoring' $App 'normal'
}

# Asks for a window that is too small: the app keeps the least it needs, and not
# much more.
function Confirm-LeastSize($App) {
  Move-App $App 20 30 300 300
  $area = Get-AppArea $App.Window
  $width = ($area.Right - $area.Left) / $App.Scale
  $height = ($area.Bottom - $area.Top) / $App.Scale
  $fits = $width -ge $LeastWidth -and $width -le $LeastWidth + $LeastSlack -and
    $height -ge $LeastHeight -and $height -le $LeastHeight + $LeastSlack
  if (-not $fits) {
    $expected = "${LeastWidth}x$LeastHeight and at most $LeastSlack more"
    Confirm-Equal 'least size of the app' $expected "${width}x$height"
  }
  $script:Seen += "least size: app at $area"
}

# Puts the window in a place of its own and returns where it ended up. All of it
# fits the screen of GitHub, 1024 x 768 with a taskbar, for the photo.
function Move-ToOwnPlace($App) {
  Move-App $App 20 30 1000 660
  return Get-WindowArea $App.Window
}

# Moves the saved place to where there is no monitor.
function Set-MissingMonitor {
  $key = $script:Names.PlacementKey
  $saved = (Get-ItemProperty -Path $key -Name $PlacementValue).$PlacementValue
  $offset = $NormalPositionOffset
  foreach ($side in 9000, 9000, 10000, 9700) {
    [BitConverter]::GetBytes($side).CopyTo($saved, $offset)
    $offset += 4
  }
  Set-ItemProperty -Path $key -Name $PlacementValue -Value $saved
}

function Test-Window {
  if (Test-Path $script:Names.PlacementKey) {
    Remove-Item -Path $script:Names.PlacementKey -Recurse
  }
  Invoke-Opening 'first opening' {
    param($App)
    Confirm-State 'first opening' $App 'maximized'
    Confirm-Photo $App $script:Folder 'opened.png'
    $database = $script:Names.Database
    Confirm-Equal "$database exists" 'True' (Test-Path -LiteralPath $database)
    Set-Minimized $App
    Confirm-SecondOpening $App
  }
  Invoke-Opening 'closed maximized' {
    param($App)
    Confirm-State 'reopening after closing maximized' $App 'maximized'
    Set-Minimized $App
  }
  Invoke-Opening 'closed minimized' {
    param($App)
    Confirm-State 'reopening after closing minimized' $App 'maximized'
    Confirm-LeastSize $App
    $script:OwnPlace = Move-ToOwnPlace $App
  }
  Invoke-Opening 'closed in its own place' {
    param($App)
    Confirm-State 'reopening in its own place' $App 'normal'
    Confirm-Equal 'reopening in its own place' $script:OwnPlace (Get-WindowArea $App.Window)
    Confirm-Photo $App $script:Folder 'reopened.png'
    Set-Minimized $App
  }
  Set-MissingMonitor
  Invoke-Opening 'missing monitor' {
    param($App)
    # It was also closed minimized, this time from its normal size.
    Confirm-State 'missing monitor' $App 'normal'
    Confirm-Reachable $App
  }
}

try {
  # First, to tell what goes wrong in the others.
  . "$PSScriptRoot/confirm.ps1"
  . "$PSScriptRoot/app_names.ps1"
  . "$PSScriptRoot/window_api.ps1"
  . "$PSScriptRoot/app_photo.ps1"
  . "$PSScriptRoot/keyboard.ps1"
  . "$PSScriptRoot/other_version.ps1"
  . "$PSScriptRoot/saved_close.ps1"
  # Per monitor, version 2: sizes and photos come in real pixels.
  [void][Smoke.Native]::SetThreadDpiAwarenessContext([IntPtr]::new(-4))
  $script:Folder = (New-Item -ItemType Directory -Force -Path $Shots).FullName
  $version = (Get-Item -LiteralPath $Exe).VersionInfo.ProductVersion
  $script:Names = Get-AppNames -Version $version
  $script:Seen += "version ${version}: data in $($script:Names.DataFolder)"
  Test-Window
  Test-BesideOtherVersion
  Test-SavedClose
} catch {
  $script:Failures++
  Write-Annotation 'error' "$($_.Exception.Message)`n$($_.ScriptStackTrace)"
}
if ($script:Seen) {
  Write-Annotation 'notice' ($script:Seen -join "`n")
}
if ($script:Failures -gt 0) {
  exit 1
}
exit 0
