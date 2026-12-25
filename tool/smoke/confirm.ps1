<#
What windows.ps1 uses to say what it saw and to compare it with what it expected.
Each thing that is not as expected is counted in $script:Failures, of windows.ps1.
It needs window_api.ps1.

Usage: . "$PSScriptRoot/confirm.ps1"
#>

$TopBarHeight = 40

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

# The title bar of the system is gone: the app starts where the window does or,
# maximized, where the work area does.
function Confirm-AppTop([string]$Case, $App) {
  $area = Get-AppArea $App.Window
  $window = Get-WindowArea $App.Window
  if ((Get-WindowState $App.Window) -ceq 'maximized') {
    Confirm-Equal "${Case}, top of the app" (Get-WorkArea $window).Top $area.Top
  } elseif ([Math]::Abs($area.Top - $window.Top) -gt 1) {
    Confirm-Equal "${Case}, top of the app" "at most 1 px from $($window.Top)" $area.Top
  }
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
