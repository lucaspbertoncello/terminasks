<#
Opens the built app several times, looks at its window and closes it, as a
person would.

Usage: powershell -File tool/smoke/windows.ps1 -Exe <app> -Shots <folder>

It starts by forgetting where this person left the window. The photos go to
<folder>\opened.png and <folder>\reopened.png. What the script saw is written as
a notice of the checks, and each thing that is not as expected as an error.
Exit code: 0 when everything is as expected, 1 otherwise.
#>
param(
  [Parameter(Mandatory = $true)][string]$Exe,
  [Parameter(Mandatory = $true)][string]$Shots
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$GroundColor = '#1F1E1D'
$TopBarHeight = 40
$ReactLimitMs = 3000
$PlacementKey = 'HKCU:\Software\terminasks'
$PlacementValue = 'WindowPlacement'
# Where rcNormalPosition starts inside WINDOWPLACEMENT.
$NormalPositionOffset = 28

$script:Failures = 0
$script:Seen = @()

# An annotation is a single line. The percent sign goes first: it starts the
# codes of the other two.
function Write-Annotation([string]$Kind, [string]$Text) {
  $line = $Text.Replace('%', '%25').Replace("`r", '%0D').Replace("`n", '%0A')
  Write-Host "::${Kind}::$line"
}

function Confirm-Equal([string]$What, [string]$Expected, [string]$Found) {
  if ($Found -cne $Expected) {
    $script:Failures++
    Write-Annotation 'error' "${What}: expected $Expected, found $Found"
  }
}

function Confirm-State([string]$What, $App, [string]$Expected) {
  Confirm-Equal $What $Expected (Get-WindowState $App.Window)
}

function Confirm-Photo($App, [string]$Name) {
  $color = Save-WindowPhoto $App.Window (Join-Path $script:Folder $Name)
  Confirm-Equal "color at the center of $Name" $GroundColor $color
}

# Opens the app, runs $Look on it, closes it and writes down what was seen.
function Invoke-Opening([string]$Case, [scriptblock]$Look) {
  $app = Open-App $Exe
  try {
    $state = Get-WindowState $app.Window
    $area = Get-WindowArea $app.Window
    $script:Seen += "${Case}: window in $($app.OpenedInMs) ms, $state at $area, scale $($app.Scale * 100)%"
    & $Look $app
    $closing = Close-App $app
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

# The name of the program whose window is in front of the others.
function Get-FrontProgram {
  $front = [Smoke.Native]::GetForegroundWindow()
  $owner = Get-Process | Where-Object { $_.MainWindowHandle -eq $front }
  if ($front -eq [IntPtr]::Zero -or -not $owner) {
    return "window $front"
  }
  return @($owner)[0].ProcessName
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
    Confirm-Equal "processes of $name" '1' @(Get-Process -Name $name).Count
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

# Puts the window in a place of its own and returns where it ended up.
function Move-ToOwnPlace($App) {
  [void][Smoke.Native]::ShowWindow($App.Window, [Smoke.Native]::Restore)
  $left, $top, $width, $height = 120, 90, 1000, 700 | ForEach-Object { [int]($_ * $App.Scale) }
  if (-not [Smoke.Native]::MoveWindow($App.Window, $left, $top, $width, $height, $true)) {
    throw (New-Object System.ComponentModel.Win32Exception)
  }
  Confirm-State 'restoring' $App 'normal'
  return Get-WindowArea $App.Window
}

# Moves the saved place to where there is no monitor.
function Set-MissingMonitor {
  $saved = (Get-ItemProperty -Path $PlacementKey -Name $PlacementValue).$PlacementValue
  $offset = $NormalPositionOffset
  foreach ($side in 9000, 9000, 10000, 9700) {
    [BitConverter]::GetBytes($side).CopyTo($saved, $offset)
    $offset += 4
  }
  Set-ItemProperty -Path $PlacementKey -Name $PlacementValue -Value $saved
}

# The window has to cross the work area of a monitor, with the whole height of
# its top bar inside: that is what the person grabs to move it.
function Confirm-Reachable($App) {
  $area = Get-WindowArea $App.Window
  $work = Get-WorkArea $area
  $barEnd = $area.Top + $TopBarHeight * $App.Scale
  $crosses = $area.Left -lt $work.Right -and $area.Right -gt $work.Left
  if (-not $crosses -or $area.Top -lt $work.Top -or $barEnd -gt $work.Bottom) {
    Confirm-Equal 'missing monitor' "the top bar inside $work" "the window at $area"
  }
}

function Test-Window {
  if (Test-Path $PlacementKey) {
    Remove-Item -Path $PlacementKey -Recurse
  }
  Invoke-Opening 'first opening' {
    param($App)
    Confirm-State 'first opening' $App 'maximized'
    Confirm-Photo $App 'opened.png'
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
    $script:OwnPlace = Move-ToOwnPlace $App
  }
  Invoke-Opening 'closed in its own place' {
    param($App)
    Confirm-State 'reopening in its own place' $App 'normal'
    Confirm-Equal 'reopening in its own place' $script:OwnPlace (Get-WindowArea $App.Window)
    Confirm-Photo $App 'reopened.png'
  }
  Set-MissingMonitor
  Invoke-Opening 'missing monitor' {
    param($App)
    Confirm-State 'missing monitor' $App 'normal'
    Confirm-Reachable $App
  }
}

try {
  . "$PSScriptRoot/window_api.ps1"
  # Per monitor, version 2: sizes and photos come in real pixels.
  [void][Smoke.Native]::SetThreadDpiAwarenessContext([IntPtr]::new(-4))
  $script:Folder = (New-Item -ItemType Directory -Force -Path $Shots).FullName
  Test-Window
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
